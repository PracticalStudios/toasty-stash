part of 'player_stage.dart';

/// Rebuilds [builder] only when [select] of the player state changes, and
/// only while [active] (an inactive one keeps its last frame and catches
/// up when it is built again).
class SnapshotSelect<T> extends StatefulWidget {
  const SnapshotSelect({
    super.key,
    required this.listenable,
    required this.select,
    required this.builder,
    this.active = true,
  });

  final ValueListenable<PlayerSnapshot> listenable;
  final T Function(PlayerSnapshot s) select;
  final Widget Function(BuildContext context, T value) builder;
  final bool active;

  @override
  State<SnapshotSelect<T>> createState() => _SnapshotSelectState<T>();
}

class _SnapshotSelectState<T> extends State<SnapshotSelect<T>> {
  late T _value = widget.select(widget.listenable.value);

  @override
  void initState() {
    super.initState();
    widget.listenable.addListener(_changed);
  }

  @override
  void didUpdateWidget(SnapshotSelect<T> old) {
    super.didUpdateWidget(old);
    if (!identical(old.listenable, widget.listenable)) {
      old.listenable.removeListener(_changed);
      widget.listenable.addListener(_changed);
    }
    _value = widget.select(widget.listenable.value);
  }

  void _changed() {
    if (!widget.active) return;
    final T next = widget.select(widget.listenable.value);
    if (next != _value) setState(() => _value = next);
  }

  @override
  void dispose() {
    widget.listenable.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _value);
}
