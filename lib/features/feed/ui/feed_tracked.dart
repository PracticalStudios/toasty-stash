import 'package:flutter/widgets.dart';

/// Registers a card's element for visibility measuring while it is built.
class FeedTracked extends StatefulWidget {
  const FeedTracked({
    super.key,
    required this.itemKey,
    required this.index,
    required this.register,
    required this.unregister,
    required this.child,
  });

  final String itemKey;

  /// The card's index in the list as of its last build.
  final int index;
  final void Function(String key, int index, BuildContext context) register;
  final void Function(String key, BuildContext context) unregister;
  final Widget child;

  @override
  State<FeedTracked> createState() => FeedTrackedState();
}

class FeedTrackedState extends State<FeedTracked> {
  @override
  void initState() {
    super.initState();
    widget.register(widget.itemKey, widget.index, context);
  }

  @override
  void didUpdateWidget(FeedTracked oldWidget) {
    super.didUpdateWidget(oldWidget);
    final FeedTracked old = oldWidget;
    if (old.itemKey != widget.itemKey) {
      old.unregister(old.itemKey, context);
      widget.register(widget.itemKey, widget.index, context);
    } else if (old.index != widget.index) {
      // Head cards dropped (B2-4) or a card hidden: same card, new place.
      widget.register(widget.itemKey, widget.index, context);
    }
  }

  @override
  void dispose() {
    widget.unregister(widget.itemKey, context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
