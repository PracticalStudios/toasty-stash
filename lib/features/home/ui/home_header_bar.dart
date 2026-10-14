import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart' show StashPalette;
import '../../../app/theme/tokens.dart';
import '../../../ui/buttons/stash_icon_button.dart';
import 'toasty_mark.dart';

/// The compact Home header above its section chips (D142): the Toasty
/// logo in full colour at the top-left (start) corner and Search at the
/// right (end) corner (D149). Tapping the logo scrolls the shown list to
/// the top without refreshing it (D142). Home only: Feed has no logo
/// (D148).
class HomeHeaderBar extends StatelessWidget {
  const HomeHeaderBar({
    super.key,
    required this.searchLabel,
    required this.logoLabel,
    required this.onSearch,
    required this.onLogoTap,
  });

  static const double height = StashTokens.minTouchTarget;
  static const Key searchButtonKey = ValueKey<String>('home-search');
  static const Key logoButtonKey = ValueKey<String>('home-header-logo');

  /// The logo's drawn height (D177: about YouTube's logo height).
  static const double markHeight = 20;

  /// D177: the logo sits a smidge farther from the edge than the video
  /// cards, which start at [StashTokens.contentGutter] (16 dp on phones,
  /// 24 dp on wide layouts).
  static const double edgeExtra = StashTokens.space1;

  /// The distance from the screen edge to the drawn art's left edge,
  /// which is also the distance of Search's drawn right edge from the
  /// right edge: the Home list's card inset for [width] plus [edgeExtra].
  static double edgeInsetFor(double width) =>
      StashTokens.contentGutter(width) + edgeExtra;
  static const Key markKey = ValueKey<String>('home-header-mark');

  /// The Search glyph (Material `search_rounded`, drawn at
  /// [StashTokens.iconSm]) has 84.25/512 of empty space to the right of
  /// its ink inside its square.
  static const double searchGlyphRightGap = StashTokens.iconSm * 84.25 / 512;

  /// How far the 48 dp Search target is pushed in from the right edge so
  /// the glyph's ink ends [edgeInsetFor] from it.
  static double searchEndPaddingFor(double width) =>
      edgeInsetFor(width) -
      (StashTokens.minTouchTarget - StashTokens.iconSm) / 2 -
      searchGlyphRightGap;

  final String searchLabel;
  final String logoLabel;
  final VoidCallback onSearch;
  final VoidCallback onLogoTap;

  @override
  Widget build(BuildContext context) {
    final StashPalette palette = StashPalette.of(context);
    final double width = MediaQuery.sizeOf(context).width;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.wall,
        border: Border(bottom: BorderSide(color: palette.outline)),
      ),
      child: SizedBox(
        height: height,
        child: Row(
          children: <Widget>[
            // D149: logo in the start corner (left in LTR, right in RTL).
            // The 48 dp tap target starts at the screen edge; the vector
            // art's left edge sits [edgeInsetFor] from it (D177).
            Semantics(
              key: logoButtonKey,
              button: true,
              label: logoLabel,
              onTap: onLogoTap,
              excludeSemantics: true,
              child: InkWell(
                onTap: onLogoTap,
                borderRadius: BorderRadius.circular(StashTokens.space2),
                child: SizedBox(
                  // 48 dp, or wider when the art (inset + width) needs it.
                  width: math.max(
                    StashTokens.minTouchTarget,
                    edgeInsetFor(width) + ToastyMark.widthFor(markHeight),
                  ),
                  height: StashTokens.minTouchTarget,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: edgeInsetFor(width),
                      ),
                      // D149: full colour, D177: drawn as a vector.
                      child: const ToastyMark(key: markKey, height: markHeight),
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),
            // D177: Search's drawn right edge mirrors the logo's left edge.
            Padding(
              padding: EdgeInsetsDirectional.only(
                end: searchEndPaddingFor(width),
              ),
              child: StashIconButton(
                key: searchButtonKey,
                icon: Icons.search_rounded,
                semanticLabel: searchLabel,
                onPressed: onSearch,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
