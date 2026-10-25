import 'package:flutter/material.dart';

/// Chooses between a window's usual layout and its one-scroll layout by
/// the height it is given: below [below] dp it shows [compact] (header,
/// body and footer scrolling as one piece, instead of overflowing), with
/// more room [framed]. Both are built from the same widgets, with the body
/// held by a GlobalKey, so crossing the height moves the body without
/// losing its state.
class StashWindowCompact extends StatelessWidget {
  const StashWindowCompact({
    super.key,
    required this.framed,
    required this.compact,
    required this.below,
  });

  /// Height (dp) under which a menu or dialog window scrolls as one piece.
  static const double tinyHeight = 140;

  final Widget framed;
  final Widget compact;
  final double below;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) =>
          box.hasBoundedHeight && box.maxHeight < below ? compact : framed,
    );
  }
}
