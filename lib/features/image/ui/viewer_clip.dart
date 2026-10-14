import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../player/domain/stream_fallback.dart'
    show quietRetryDelay, quietRetryLimit;
import '../../player/domain/stream_selection.dart' show PlaybackSource;
import '../../player/service/player_providers.dart';
import '../../player/service/player_service.dart';

/// What a clip reports to the viewer (slideshow timing).
enum ViewerClipEvent {
  /// Playback started: the slideshow waits for the clip.
  playing,

  /// Playback reached the end (only reported when not looping).
  ended,

  /// The clip can't play.
  failed,
}

/// A video clip of the image viewer (fork `ImagePage` clip player), played
/// through the session's [PlayerService] and media relay: it starts on its
/// own, loops while [loop] is on (no slideshow; fork `REPEAT_MODE_ONE`),
/// and reports its end when the slideshow runs. [poster] shows until the
/// first frame and while it can't play; while it loads the shared buffering
/// ring shows after 300 ms, and the first frame crossfades in over the
/// poster (O-F25). The player is created when the clip becomes the page on
/// screen and released when it leaves.
///
/// D199: a clip that can't play never shows a failure. It keeps the loading
/// look and opens again quietly with a fresh player (5, 15, 30, 60 s, then
/// every 60 s, at most [quietRetryLimit] times, the shared schedule); the
/// look stays after the cap. `failed` is reported once per failure streak
/// (again after a `playing`), so the slideshow moves on.
class ViewerClip extends ConsumerStatefulWidget {
  const ViewerClip({
    super.key,
    required this.id,
    required this.url,
    required this.poster,
    this.loop = true,
    this.onEvent,
  });

  final String id;
  final String? url;
  final Widget poster;

  final bool loop;
  final ValueChanged<ViewerClipEvent>? onEvent;

  @override
  ConsumerState<ViewerClip> createState() => _ViewerClipState();
}

class _ViewerClipState extends ConsumerState<ViewerClip> {
  PlayerService? _player;
  bool _failedReported = false;
  Timer? _retryTimer;
  int _retries = 0;
  bool _started = false;
  bool _endReported = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    final String? url = widget.url;
    if (url == null || url.isEmpty) return _fail();
    final PlayerService Function()? create;
    try {
      create = await ref.read(playerServiceFactoryProvider.future);
    } catch (_) {
      return _fail();
    }
    if (!mounted) return;
    if (create == null) return _fail();
    final PlayerService p = create();
    _player = p;
    if (mounted) setState(() {});
    p.state.addListener(_onState);
    final Result<PlaybackSource> r = await p.open(
      PlayerOpenRequest.directUrl(id: 'image-${widget.id}', url: url),
    );
    if (!mounted || !identical(_player, p)) return;
    if (r case Err<PlaybackSource>(failure: final Failure f)
        when f is! CancelledFailure) {
      _fail();
    }
  }

  void _fail() {
    if (!mounted || _retryTimer != null) return;
    final PlayerService? p = _player;
    _player = null;
    if (p != null) {
      p.state.removeListener(_onState);
      unawaited(p.dispose());
    }
    setState(() => _started = false);
    if (!_failedReported) {
      _failedReported = true;
      widget.onEvent?.call(ViewerClipEvent.failed);
    }
    if (_retries >= quietRetryLimit) return;
    _retryTimer = Timer(quietRetryDelay(_retries), () {
      _retryTimer = null;
      if (!mounted) return;
      _retries++;
      unawaited(_open());
    });
  }

  void _onState() {
    final PlayerService? p = _player;
    if (p == null || !mounted) return;
    final PlayerSnapshot s = p.state.value;
    if (s.status == PlayerStatus.failed) return _fail();
    if (s.playing && !_started) {
      _retries = 0;
      setState(() => _started = true);
      // A failure after this play reports `failed` again (once per
      // failure streak), so a slideshow holding for this clip moves on.
      _failedReported = false;
      widget.onEvent?.call(ViewerClipEvent.playing);
    }
    if (s.playing) _endReported = false;
    if (s.completed && !_endReported) {
      _endReported = true;
      if (widget.loop) {
        unawaited(_restart(p));
      } else {
        widget.onEvent?.call(ViewerClipEvent.ended);
      }
    }
  }

  Future<void> _restart(PlayerService p) async {
    await p.seekTo(Duration.zero);
    await p.play();
  }

  @override
  void didUpdateWidget(ViewerClip old) {
    super.didUpdateWidget(old);
    // Looping switched back on at the end (slideshow stopped): play again.
    final PlayerService? p = _player;
    if (p != null && widget.loop && !old.loop && p.state.value.completed) {
      unawaited(_restart(p));
    }
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    final PlayerService? p = _player;
    _player = null;
    if (p != null) {
      p.state.removeListener(_onState);
      unawaited(p.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PlayerService? p = _player;
    return Stack(
      key: const ValueKey<String>('viewer-clip-player'),
      fit: StackFit.expand,
      children: <Widget>[
        if (p != null)
          Center(
            child: ValueListenableBuilder<PlayerSnapshot>(
              valueListenable: p.state,
              builder: (BuildContext context, PlayerSnapshot s, Widget? v) {
                final Size size = s.size;
                if (size.isEmpty) return const SizedBox.shrink();
                return AspectRatio(
                  aspectRatio: size.width / size.height,
                  child: v,
                );
              },
              child: p.buildSurface(),
            ),
          ),
        // The poster until the first frame, then a crossfade (O-F25).
        IgnorePointer(
          child: AnimatedOpacity(
            key: const ValueKey<String>('viewer-clip-poster'),
            opacity: !_started ? 1 : 0,
            duration: StashMotion.of(context, StashTokens.durPosterFade),
            curve: StashTokens.easeSheet,
            child: widget.poster,
          ),
        ),
        if (p != null)
          Center(
            child: ValueListenableBuilder<PlayerSnapshot>(
              valueListenable: p.state,
              builder: (BuildContext context, PlayerSnapshot s, Widget? _) =>
                  BufferingIndicator(
                    key: const ValueKey<String>('viewer-clip-buffering'),
                    active: !_started || s.buffering,
                    semanticLabel: AppLocalizations.of(context).playerBuffering,
                  ),
            ),
          )
        else
          Center(
            child: BufferingIndicator(
              key: const ValueKey<String>('viewer-clip-buffering'),
              active: true,
              semanticLabel: AppLocalizations.of(context).playerBuffering,
            ),
          ),
      ],
    );
  }
}
