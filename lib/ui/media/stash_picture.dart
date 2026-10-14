import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../core/image_view_tracking.dart';
import '../states/load_reveal.dart';

/// What a [StashPicture] is doing (media rework R4): [loading]; [retrying]
/// (a failure happened and it waits to ask again: still the loading look,
/// D150; a viewer page shows its spinner then); a frame [shown]; or the
/// file confirmed [gone] (still the loading look; only consumers such as
/// the slideshow use it).
enum PictureStatus { loading, retrying, shown, gone }

/// The one widget that shows a server picture (media rework R4,
/// `.planning/flutter/MEDIA-REWORK-DESIGN.md`).
///
/// * **Want** (R1): it claims [image] for as long as it shows it (an
///   [ImageViewTracker]); the claim's want rides on the provider it
///   resolves, so its decode stops only with the picture's last claim, and
///   a decode it gave up before painting is handed back as abandoned.
/// * **No failure look** (D144 / D150): after any error it keeps the
///   loading look ([failure], else [frameBuilder]'s not-yet-painted look,
///   else nothing). Never text, never a glyph.
/// * The failure look stays while a re-request is in flight; only a
///   painted frame or another picture (not just another decode size of the
///   same picture) ends it (review r1 P2-1).
/// * **Quiet re-requests**: a cancelled decode is asked for again on the
///   next frame (once; a second cancel in a row backs off; a cancel ending
///   an attempt that ran [StashPicture.ownBackoff]'s first wait or longer
///   counts as a first one again); a failure the
///   loader tracks waits for the loader's retry signal (its lanes, server
///   back, resume, retry-now); a failure the loader never saw (thrown while
///   resolving) backs off on its own (1, 2, 4, 8, 16, 30 s). Nothing is
///   asked for while [TickerMode] is off (a covered route); what came due
///   meanwhile goes at once when it is back on.
/// * A re-request evicts the failed decode and rebuilds the inner [Image]
///   under a new key (claim identity + attempt), so Flutter resolves anew
///   and a deferred scroll-aware resolve of an old provider ends with its
///   old element (R1 (3)).
/// * **Gapless across pictures** ([gaplessPlayback]): when [image] changes
///   to another picture after the old one painted, the old one (bare, from
///   the cache) stays under the new one until it paints.
///
/// * **Appear together** (D172 Q2 B): inside a holding [LoadReveal] the
///   picture counts as loading until its first frame paints, so the row
///   it belongs to can appear as a unit (within the reveal's 0.5 s cap).
///
/// Memory: one [Image] element and at most one timer per failing picture.
class StashPicture extends StatefulWidget {
  const StashPicture({
    super.key,
    required this.image,
    this.fit,
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.filterQuality = FilterQuality.medium,
    this.opacity,
    this.gaplessPlayback = true,
    this.frameBuilder,
    this.failure,
    this.onStatus,
  });

  final ImageProvider<Object> image;
  final BoxFit? fit;
  final AlignmentGeometry alignment;
  final double? width;
  final double? height;
  final FilterQuality filterQuality;
  final Animation<double>? opacity;
  final bool gaplessPlayback;

  /// As [Image.frameBuilder]; it also draws the loading look (`frame` null,
  /// `sync` false) after a failure unless [failure] is given.
  final ImageFrameBuilder? frameBuilder;

  /// The look after a failure, when it differs from the loading look (a
  /// performer circle shows initials while loading, the breathing fill
  /// once it failed: D150.1).
  final WidgetBuilder? failure;

  /// Hears every status change (after the frame it happened in).
  final ValueChanged<PictureStatus>? onStatus;

  /// Waits of the widget's own backoff (failures the loader never saw,
  /// repeated cancels); the last one repeats.
  static const List<Duration> ownBackoff = <Duration>[
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 4),
    Duration(seconds: 8),
    Duration(seconds: 16),
    Duration(seconds: 30),
  ];

  @override
  State<StashPicture> createState() => _StashPictureState();
}

class _StashPictureState extends State<StashPicture> {
  final ImageViewTracker _view = ImageViewTracker();

  /// The provider the current attempt resolves (the claim's want on it).
  ImageProvider<Object>? _resolved;
  int _attempt = 0;
  bool _painted = false;

  /// The current attempt failed and waits to be asked for again (cleared
  /// when the re-request goes out).
  bool _failed = false;

  /// Draw the failure look: set by a failure, kept through re-requests and
  /// decode-size, loader and freshness changes of the same picture (same
  /// URL), cleared only by a painted frame or another picture (review r1
  /// P2-1, D150.1).
  bool _showFailure = false;

  /// The attempt whose error was already sorted (the error builder runs on
  /// every rebuild while the error stands).
  int _sortedAttempt = -1;
  PictureStatus _status = PictureStatus.loading;

  /// Consecutive cancels and own-backoff steps since the last frame.
  int _cancels = 0;
  int _backoff = 0;
  Timer? _timer;

  /// The attempt whose start [_startedAt] (frame time) records.
  int _startedAttempt = -1;
  Duration _startedAt = Duration.zero;

  /// A re-request came due while [TickerMode] was off.
  bool _due = false;
  bool _active = true;

  /// The picture shown before [StashPicture.image] changed to another
  /// picture (a new claim, so a new inner element): drawn under the new one
  /// until it paints, when [StashPicture.gaplessPlayback] (the scrub layer,
  /// a poster swap). Bare: it is in the image cache, nothing is fetched.
  ImageProvider<Object>? _previous;
  ValueListenable<int>? _signal;

  /// The holding [LoadReveal] this picture's row waits in (D172), until
  /// the first frame paints.
  RevealMember? _reveal;
  bool _revealAsked = false;

  @override
  void initState() {
    super.initState();
    _claim(abandoned: null);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_revealAsked) {
      _revealAsked = true;
      _reveal = RevealHold.holdingOf(context)?.register(context);
    }
    final bool active = TickerMode.valuesOf(context).enabled;
    if (active == _active) return;
    _active = active;
    if (active && _due) {
      _due = false;
      // A build is coming (the dependency changed); ask after it.
      WidgetsBinding.instance.addPostFrameCallback((_) => _reRequest());
    }
  }

  @override
  void didUpdateWidget(StashPicture old) {
    super.didUpdateWidget(old);
    if (old.image != widget.image) {
      // Every per-picture field starts over (review r1 P1-1): a failure of
      // the old provider must not stop the new one from being sorted and
      // asked for again.
      final Object? oldClaim = _view.claim;
      final bool wasPainted = _painted;
      final ImageProvider<Object>? previous = _resolved;
      final bool errored = !_painted && _sortedAttempt == _attempt;
      _claim(abandoned: _painted ? null : previous);
      if (widget.gaplessPlayback &&
          wasPainted &&
          previous != null &&
          !identical(oldClaim, _view.claim)) {
        _previous = bareImage(previous);
      }
      if (errored) {
        // The inner Image still holds the old provider's error (a provider
        // change under the same key keeps it): a fresh key resolves the new
        // provider clean, and the failed decode leaves the image cache.
        _attempt++;
        if (previous != null) {
          unawaited(previous.evict().catchError((Object _) => false));
        }
      }
      if (_baseOf(old.image) != _baseOf(widget.image)) _showFailure = false;
      _sortedAttempt = -1;
      _startedAttempt = -1;
      _painted = false;
      _failed = false;
      _due = false;
      _cancels = 0;
      _backoff = 0;
      _timer?.cancel();
      _timer = null;
      _setStatus(PictureStatus.loading);
    }
  }

  /// The picture under any [ResizeImage]s, by its identity (its URL for a
  /// session picture, D150.1): another decode size, loader generation or
  /// freshness version of the same picture keeps the failure look.
  static Object _baseOf(ImageProvider<Object> image) {
    ImageProvider<Object> p = image;
    while (p is ResizeImage) {
      p = p.imageProvider;
    }
    return p is IdentifiedImage ? (p as IdentifiedImage).pictureIdentity : p;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _signal?.removeListener(_onSignal);
    _view.end(_painted ? null : _resolved);
    _reveal?.leave();
    super.dispose();
  }

  /// (Re)claims [StashPicture.image] and follows the claim's retry signal.
  void _claim({required ImageProvider<Object>? abandoned}) {
    _view.begin(widget.image, abandoned: abandoned);
    final ValueListenable<int>? signal = _view.claim?.retrySignal;
    if (!identical(signal, _signal)) {
      _signal?.removeListener(_onSignal);
      _signal = signal?..addListener(_onSignal);
    }
  }

  void _onSignal() {
    // Only a picture that failed asks again; one still loading (a held
    // slow-lane request) is released by the loader itself.
    if (!mounted || _painted || !_failed) return;
    _ask();
  }

  /// Asks for the picture again now, or when [TickerMode] is back on.
  void _ask() {
    if (!_active) {
      _due = true;
      return;
    }
    _reRequest();
  }

  void _reRequest() {
    if (!mounted || _painted) return;
    _timer?.cancel();
    final ImageProvider<Object>? old = _resolved;
    if (old != null) unawaited(old.evict().catchError((Object _) => false));
    setState(() {
      _attempt++;
      _failed = false; // the failure look (_showFailure) stays until a frame
    });
    _setStatus(PictureStatus.loading);
  }

  void _setStatus(PictureStatus s) {
    if (s == _status) return;
    _status = s;
    final ValueChanged<PictureStatus>? report = widget.onStatus;
    if (report == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _status == s) report(s);
    });
  }

  /// [error] reached the inner image (inside a build): sorted after it.
  void _onError(Object error) {
    if (_painted || _sortedAttempt == _attempt) return;
    _sortedAttempt = _attempt;
    _failed = true;
    _showFailure = true;
    final ImageProvider<Object>? key = _resolved;
    final ImageViewClaim? claim = _view.claim;
    final PictureFailure kind = claim == null || key == null
        ? PictureFailure
              .dead // not a session picture: nothing to retry
        : claim.failure(error, key);
    if (kind != PictureFailure.gone) _setStatus(PictureStatus.retrying);
    switch (kind) {
      case PictureFailure.cancelled:
        // A cancel ending an attempt that ran a while is not "in a row"
        // with an earlier one (review r1 P3-1).
        final Duration ran = _now() - _startedAt;
        if (_startedAttempt == _attempt &&
            ran >= StashPicture.ownBackoff.first) {
          _cancels = 0;
        }
        if (_cancels++ == 0) {
          // Nothing wanted it for a moment: ask again on the next frame.
          WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
        } else {
          _backOff();
        }
      case PictureFailure.retrySoon:
        _cancels = 0;
        _backOff();
      case PictureFailure.gone:
        _cancels = 0;
        _setStatus(PictureStatus.gone);
      case PictureFailure.dead:
      case PictureFailure.retryLater:
        _cancels = 0;
        break; // the loader's signal (or a new provider) brings it back
    }
  }

  /// The current frame's time (builds and error sorting run in frames).
  static Duration _now() =>
      SchedulerBinding.instance.currentSystemFrameTimeStamp;

  void _backOff() {
    final List<Duration> s = StashPicture.ownBackoff;
    final Duration wait = s[_backoff.clamp(0, s.length - 1)];
    _backoff++;
    _timer?.cancel();
    _timer = Timer(wait, () {
      _timer = null;
      if (mounted) _ask();
    });
  }

  Widget _failureLook(BuildContext context) {
    final WidgetBuilder? failure = widget.failure;
    if (failure != null) return failure(context);
    final ImageFrameBuilder? frame = widget.frameBuilder;
    if (frame != null) {
      return frame(context, const SizedBox.shrink(), null, false);
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final ImageProvider<Object> resolved = _resolved = _view.attach(
      widget.image,
    );
    if (_startedAttempt != _attempt) {
      _startedAttempt = _attempt;
      _startedAt = _now();
    }
    final ImageFrameBuilder? frame = widget.frameBuilder;
    final Widget current = Image(
      key: ValueKey<(Object?, int)>((_view.claim, _attempt)),
      image: resolved,
      fit: widget.fit,
      alignment: widget.alignment,
      width: widget.width,
      height: widget.height,
      filterQuality: widget.filterQuality,
      opacity: widget.opacity,
      gaplessPlayback: widget.gaplessPlayback,
      excludeFromSemantics: true,
      frameBuilder: (BuildContext c, Widget child, int? f, bool sync) {
        if (sync || f != null) {
          if (!_painted) {
            _painted = true;
            _reveal?.ready();
            _reveal = null;
            _failed = false;
            _showFailure = false;
            _cancels = 0;
            _backoff = 0;
            _timer?.cancel();
            _setStatus(PictureStatus.shown);
            if (_previous != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && _painted) setState(() => _previous = null);
              });
            }
          }
        } else if (_showFailure) {
          return _failureLook(c);
        }
        return frame == null ? child : frame(c, child, f, sync);
      },
      errorBuilder: (BuildContext c, Object error, StackTrace? _) {
        _onError(error);
        return _failureLook(c);
      },
    );
    final ImageProvider<Object>? previous = _previous;
    if (previous == null) return current;
    // Gapless across pictures: the previous one stays under the new one
    // until the new one paints (then it goes, after that frame). Both get
    // this widget's own constraints (passthrough), so with no width/height
    // they fill a tight box as a lone Image would, not their natural size
    // (r1 P2-1: a 200x100 cover shrank to the 1x1 picture's size).
    return Stack(
      fit: StackFit.passthrough,
      alignment: widget.alignment,
      children: <Widget>[
        Image(
          key: const ValueKey<String>('stash-picture-previous'),
          image: previous,
          fit: widget.fit,
          alignment: widget.alignment,
          width: widget.width,
          height: widget.height,
          filterQuality: widget.filterQuality,
          opacity: widget.opacity,
          excludeFromSemantics: true,
          frameBuilder: frame,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
        current,
      ],
    );
  }
}
