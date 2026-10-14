import 'package:flutter/material.dart';

/// The body of the shared Edit pickers (tags, performers, studios, …):
/// [header] (chosen chips, a legend), the [search] field, [middle] rows
/// (Create "…"), the [results] and an optional [footer] of actions.
///
/// Normally only the results scroll and the rest stays in place. When the
/// window is too short for that (OC130: a small phone with the keyboard up
/// and large text), the search field stays pinned on top and everything
/// else, the actions included, scrolls with the results, so nothing
/// overflows and every part stays reachable.
class PickerLayout extends StatelessWidget {
  const PickerLayout({
    super.key,
    required this.header,
    required this.search,
    required this.middle,
    required this.results,
    this.footer,
  });

  final List<Widget> header;
  final Widget search;
  final List<Widget> middle;

  /// Builds the results. With `inline` true they sit inside the shared
  /// scroll view, so they must not scroll on their own.
  final Widget Function(bool inline) results;
  final Widget? footer;

  /// Below this height (in logical pixels at 100 % text, scaled with the
  /// text size) the fixed parts may not fit next to a usable list.
  static const double shortBelow = 200;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) {
      final bool short =
          box.hasBoundedHeight &&
          box.maxHeight < MediaQuery.textScalerOf(context).scale(shortBelow);
      if (!short) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ...header,
            search,
            ...middle,
            Flexible(child: results(false)),
            ?footer,
          ],
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          search,
          Flexible(
            child: ListView(
              key: const ValueKey<String>('edit-picker-short-scroll'),
              shrinkWrap: true,
              children: <Widget>[...header, ...middle, results(true), ?footer],
            ),
          ),
        ],
      );
    },
  );
}
