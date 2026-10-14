import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../ui/foundation/motion.dart';
import '../theme/tokens.dart';

/// D91.P2: bridge the D48 one-frame navigator teardown with pixels only.
/// The old routes, restoration buckets and semantics are never retained.
class ServerSwitchCrossfade extends StatefulWidget {
  const ServerSwitchCrossfade({
    super.key,
    required this.serverId,
    required this.resetting,
    required this.child,
  });

  final String serverId;
  final bool resetting;
  final Widget child;

  @override
  State<ServerSwitchCrossfade> createState() => _ServerSwitchCrossfadeState();
}

class _ServerSwitchCrossfadeState extends State<ServerSwitchCrossfade>
    with SingleTickerProviderStateMixin {
  final GlobalKey _boundary = GlobalKey();
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: StashTokens.durFade,
    value: 1,
  )..addStatusListener(_finished);
  ui.Image? _previous;

  void _discard() {
    _previous?.dispose();
    _previous = null;
  }

  void _finished(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        !widget.resetting &&
        _previous != null) {
      setState(_discard);
    }
  }

  @override
  void didUpdateWidget(ServerSwitchCrossfade oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool reduced = StashMotion.reduced(context);
    if (oldWidget.serverId != widget.serverId) {
      _fade.stop();
      final RenderObject? render = _boundary.currentContext?.findRenderObject();
      // Capture the last painted frame before the live navigator is removed.
      // Use the painted layer even when a new server has scheduled a repaint.
      // Capturing the composite also preserves a rapid switch mid-crossfade.
      if (render is _ServerFrameBoundary) {
        final ui.Image? picture = render.snapshot(
          MediaQuery.devicePixelRatioOf(context),
        );
        if (picture != null) {
          _discard();
          _previous = picture;
        }
      }
      _fade.value = reduced ? 1 : 0;
    }
    if (reduced) {
      _fade.stop();
      if (!widget.resetting) _discard();
      _fade.value = 1;
      return;
    }
    if (!widget.resetting && _fade.value < 1) {
      _fade.forward();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (StashMotion.reduced(context)) {
      _fade.stop();
      if (!widget.resetting) _discard();
      _fade.value = 1;
    }
  }

  @override
  void dispose() {
    _discard();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ServerFrame(
      key: _boundary,
      child: AnimatedBuilder(
        animation: _fade,
        child: widget.resetting ? const SizedBox.expand() : widget.child,
        builder: (BuildContext context, Widget? child) => Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (_previous != null)
              IgnorePointer(
                child: ExcludeSemantics(
                  child: RawImage(image: _previous, fit: BoxFit.fill),
                ),
              ),
            Opacity(
              key: const ValueKey<String>('server-switch-live'),
              opacity: StashMotion.reduced(context) ? 1 : _fade.value,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _ServerFrame extends RepaintBoundary {
  const _ServerFrame({required super.key, required super.child});

  @override
  _ServerFrameBoundary createRenderObject(BuildContext context) =>
      _ServerFrameBoundary();
}

class _ServerFrameBoundary extends RenderRepaintBoundary {
  /// The last painted composite, even if a rebuild has scheduled a repaint.
  ui.Image? snapshot(double pixelRatio) {
    final ContainerLayer? painted = layer;
    if (!hasSize || painted is! OffsetLayer) return null;
    return painted.toImageSync(Offset.zero & size, pixelRatio: pixelRatio);
  }
}
