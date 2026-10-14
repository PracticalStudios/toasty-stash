import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/motion.dart';
import '../foundation/pressable.dart';

/// One option of a [StashSegmented].
class StashSegment<T> {
  const StashSegment({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
    this.key,
  });

  final T value;
  final String label;
  final IconData? icon;
  final String? semanticLabel;

  /// Key of the segment's own button (tests find one option by it).
  final Key? key;
}

/// Segmented switch (prototype `.segmented`) — Browse grid/list/wall view
/// switch, sort direction, and similar single-choice sets.
///
/// Active segment: stronger fill + primary text + weight change; inactive:
/// muted text. Announced as mutually exclusive selectable buttons.
/// States: default, pressed, focused, hovered, selected, disabled
/// ([onChanged] null).
///
/// The selected fill sits [segmentInset] inside the rounded track on every
/// side (D71.3): the vertical inset comes from the 48 dp pressable target
/// around the 40 dp pill, so the track adds the same inset at its start and
/// end. The first and last segments give up that much of their own
/// horizontal padding, so the track keeps the width it had without the
/// inset — the control never grows.
class StashSegmented<T> extends StatelessWidget {
  const StashSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<StashSegment<T>> segments;
  final T selected;
  final ValueChanged<T>? onChanged;

  /// Even inset of the selected pill inside the track: half the slack the
  /// 48 dp pressable target leaves around the 40 dp pill, so the fill
  /// clears the track border by the same amount on all four sides.
  static const double segmentInset =
      (StashTokens.minTouchTarget - StashTokens.buttonHeight) / 2;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme texts = Theme.of(context).textTheme;
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusMd),
    );
    TextStyle styleOf(int i) =>
        (texts.labelMedium ?? const TextStyle()).copyWith(
          color: segments[i].value == selected ? p.textPrimary : p.textMuted,
          fontWeight: segments[i].value == selected
              ? FontWeight.w600
              : FontWeight.w500,
        );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        // dd-r1 F8: labels that would be cut (large text, a narrow window)
        // give way to their icons; the label stays the announced name.
        final bool iconsOnly =
            box.hasBoundedWidth &&
            segments.every((StashSegment<T> s) => s.icon != null) &&
            _naturalWidth(context, styleOf) > box.maxWidth + 0.5;
        return _track(context, p, radius, styleOf, iconsOnly);
      },
    );
  }

  /// Width of the track with every label whole (the selected weight, the
  /// wider one, for all). The segments share the track's room evenly (each
  /// is a loose [Flexible]), so the widest one, times their number, counts
  /// when it is more than their sum: otherwise a long label is cut while
  /// the sum still fits (D140: "Grid / List / Wall" at 200 % text).
  double _naturalWidth(BuildContext context, TextStyle Function(int) styleOf) {
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    double sum = 0;
    double widest = 0;
    for (int i = 0; i < segments.length; i++) {
      double w = 0;
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: segments[i].label,
          style: DefaultTextStyle.of(context).style
              .merge(styleOf(i))
              .copyWith(fontWeight: FontWeight.w600),
        ),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      w += tp.width + 2 * StashTokens.space3;
      if (segments[i].icon != null) {
        // The icon and its gap are a WidgetSpan in the label's Text.rich,
        // so they grow with the text scale too (D140: at 200 % the old sum
        // missed them and the labels were cut to "…").
        w += scaler.scale(StashTokens.iconXs + StashTokens.space1);
      }
      tp.dispose();
      sum += w;
      if (w > widest) widest = w;
    }
    // An even share is what the track holds less its insets (the edge
    // segments' padding gives those back, so this errs towards icons).
    final double shared = widest * segments.length + 2 * segmentInset;
    return (shared > sum ? shared : sum) + 2;
  }

  Widget _track(
    BuildContext context,
    StashPalette p,
    BorderRadius radius,
    TextStyle Function(int) styleOf,
    bool iconsOnly,
  ) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: p.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: segmentInset),
        child: Row(
          // Icons only: the segments share the whole track, so the pill
          // keeps its even inset (D71.3).
          mainAxisSize: iconsOnly ? MainAxisSize.max : MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < segments.length; i++)
              Flexible(
                fit: iconsOnly ? FlexFit.tight : FlexFit.loose,
                child: Semantics(
                  inMutuallyExclusiveGroup: true,
                  child: StashPressable(
                    key: segments[i].key,
                    onTap: onChanged == null
                        ? null
                        : () => onChanged!(segments[i].value),
                    selected: segments[i].value == selected,
                    semanticLabel:
                        segments[i].semanticLabel ?? segments[i].label,
                    excludeSemantics: true,
                    pressScale: StashTokens.pressScaleCard,
                    borderRadius: radius,
                    child: AnimatedContainer(
                      duration: StashMotion.of(context, StashTokens.durState),
                      curve: StashTokens.easeSheet,
                      width: iconsOnly ? double.infinity : null,
                      constraints: const BoxConstraints(
                        minHeight: StashTokens.buttonHeight,
                      ),
                      padding: EdgeInsetsDirectional.only(
                        start: i == 0
                            ? StashTokens.space3 - segmentInset
                            : StashTokens.space3,
                        end: i == segments.length - 1
                            ? StashTokens.space3 - segmentInset
                            : StashTokens.space3,
                      ),
                      decoration: BoxDecoration(
                        color: segments[i].value == selected
                            ? p.fillStrong
                            : Colors.transparent,
                        borderRadius: radius,
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Text.rich(
                          TextSpan(
                            children: <InlineSpan>[
                              if (segments[i].icon != null)
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: Padding(
                                    padding: EdgeInsetsDirectional.only(
                                      end: iconsOnly ? 0 : StashTokens.space1,
                                    ),
                                    child: Icon(
                                      segments[i].icon,
                                      size: StashTokens.iconXs,
                                      color: segments[i].value == selected
                                          ? p.textPrimary
                                          : p.textMuted,
                                    ),
                                  ),
                                ),
                              if (!iconsOnly) TextSpan(text: segments[i].label),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: styleOf(i),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
