import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../service/player_service.dart';

/// A preview's video output mounted UNDER its poster (the card or wall
/// thumbnail), which is uncovered only once the output really shows a
/// picture (black-blips report fix #1). Used by the wall tiles and the
/// Home/Browse card previews.
///
/// The reveal needs the output already mounted and painted for at least
/// one frame while the player is ready, sized, playing and not buffering,
/// and then a real picture on it: the service's first-frame signal
/// ([PlayerSnapshot.firstFrame], `first_frame_signal.dart`; blips level 1)
/// decides alone when the service gives one, however long that takes. A
/// service without it (null: simple test fakes) keeps the estimate: the
/// playback position moves FORWARD from where it was first seen. The
/// reveal then waits one more frame. Ready, a size, a start position or a
/// timer alone never uncover the output.
/// A new native player (instance or init count), a failure, a stop or a
/// lost size covers it again; a failed preview simply keeps its poster
/// (D150: no error UI).
///
/// Cost: O(1) state and work per snapshot; it rebuilds only when the
/// cover, the native player or the aspect ratio changes, not on position
/// ticks.
class PreviewVideoCover extends StatefulWidget {
  const PreviewVideoCover({
    super.key,
    required this.service,
    required this.poster,
    required this.videoBuilder,
  });

  /// The preview player of this tile/card, or null when it is not playing.
  final PlayerService? service;
  final Widget poster;

  /// The output (wraps `service.buildSurface()`); built whenever [service]
  /// is set, under the poster until the reveal.
  final Widget Function(PlayerService service, PlayerSnapshot snapshot)
  videoBuilder;

  /// Key of the poster's opacity layer (opacity 1 = covered).
  static const Key coverKey = ValueKey<String>('preview-video-cover');

  @override
  State<PreviewVideoCover> createState() => _PreviewVideoCoverState();
}

class _PreviewVideoCoverState extends State<PreviewVideoCover> {
  /// Bumped on every re-arm; stale frame callbacks see a different value.
  int _epoch = 0;
  int _instance = 0;
  int _init = 0;

  /// The output of the current native player has been built and painted.
  bool _painted = false;

  /// Position first seen while playing with the output painted.
  Duration? _from;
  bool _pending = false;
  bool _shown = false;
  double _aspect = 0;

  PlayerSnapshot get _snapshot =>
      widget.service?.state.value ?? const PlayerSnapshot();

  @override
  void initState() {
    super.initState();
    widget.service?.state.addListener(_changed);
    _arm();
  }

  @override
  void didUpdateWidget(PreviewVideoCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.service, widget.service)) {
      oldWidget.service?.state.removeListener(_changed);
      widget.service?.state.addListener(_changed);
      _arm();
    }
  }

  @override
  void dispose() {
    ++_epoch;
    widget.service?.state.removeListener(_changed);
    super.dispose();
  }

  static bool _ready(PlayerSnapshot s) =>
      s.isReady && !s.size.isEmpty && s.failure == null;

  static bool _running(PlayerSnapshot s) =>
      _ready(s) && s.playing && !s.buffering;

  /// Covers the output and waits for it to be painted again (new service
  /// or native player). Called from init/update (a build follows) or from
  /// [_changed] inside setState.
  void _arm() {
    final PlayerSnapshot s = _snapshot;
    final int epoch = ++_epoch;
    _instance = s.instanceId;
    _init = s.initCount;
    _aspect = s.aspectRatio;
    _painted = false;
    _pending = false;
    _from = null;
    _shown = false;
    if (widget.service == null) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || epoch != _epoch) return;
      _painted = true;
      _reveal(_snapshot);
    });
  }

  /// The service says a real picture is on the output; without the
  /// signal, the position moved on from [_from] (which it then follows).
  bool _hasPicture(PlayerSnapshot s) {
    final bool? frame = s.firstFrame;
    if (frame != null) return frame;
    final Duration? from = _from;
    if (from != null && s.position > from) return true;
    _from = s.position;
    return false;
  }

  void _changed() {
    final PlayerSnapshot s = _snapshot;
    if (s.instanceId != _instance || s.initCount != _init) {
      setState(_arm);
      return;
    }
    final bool aspect = s.aspectRatio != _aspect;
    _aspect = s.aspectRatio;
    if (!_ready(s)) {
      // Failed, stopped or lost its size: the poster comes back.
      final bool was = _shown;
      _shown = false;
      _pending = false;
      _from = null;
      if (was || aspect) setState(() {});
      return;
    }
    if (aspect) setState(() {});
    _reveal(s);
  }

  void _reveal(PlayerSnapshot s) {
    if (_shown || !_painted || _pending) return;
    if (!_running(s)) {
      _from = null;
      return;
    }
    if (!_hasPicture(s)) return;
    // A picture is on the output, which is on screen: reveal after the
    // frame that composites it.
    _pending = true;
    final int epoch = _epoch;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || epoch != _epoch) return;
      _pending = false;
      final PlayerSnapshot now = _snapshot;
      if (_running(now) && now.firstFrame != false) {
        setState(() => _shown = true);
      }
    });
    SchedulerBinding.instance.scheduleFrame();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: <Widget>[
      if (widget.service case final PlayerService service)
        widget.videoBuilder(service, _snapshot),
      Opacity(
        key: PreviewVideoCover.coverKey,
        opacity: _shown ? 0 : 1,
        child: widget.poster,
      ),
    ],
  );
}
