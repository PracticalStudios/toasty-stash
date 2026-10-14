import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Applies a 4×5 color [matrix] to [child], or nothing when it is null.
/// Unlike `ColorFiltered`, the widget stays the same either way (the image
/// below keeps its state when a filter is switched on or off) and costs no
/// extra layer while no filter is set.
class MaybeColorFiltered extends SingleChildRenderObjectWidget {
  const MaybeColorFiltered({super.key, required this.matrix, super.child});

  final List<double>? matrix;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMaybeColorFiltered(matrix);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderMaybeColorFiltered).matrix = matrix;
}

class _RenderMaybeColorFiltered extends RenderProxyBox {
  _RenderMaybeColorFiltered(this._matrix);

  List<double>? _matrix;

  set matrix(List<double>? value) {
    if (listEquals(value, _matrix)) return;
    final bool wasOn = _matrix != null;
    _matrix = value;
    if (wasOn != (value != null)) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => _matrix != null;

  @override
  void paint(PaintingContext context, Offset offset) {
    final List<double>? m = _matrix;
    if (m == null) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushColorFilter(
      offset,
      ColorFilter.matrix(m),
      super.paint,
      oldLayer: layer as ColorFilterLayer?,
    );
  }
}
