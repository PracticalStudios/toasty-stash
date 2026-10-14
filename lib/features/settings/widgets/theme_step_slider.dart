import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/theme_scrub.dart';
import '../../../app/theme/tokens.dart';

/// A stepped slider row of Appearance and the theme editor: title, the
/// current step in words, the slider, and optional end labels (D96 depth
/// sliders, D101 warmth and text contrast). Steps are 0..[max].
class ThemeStepSlider extends StatelessWidget {
  const ThemeStepSlider({
    super.key,
    required this.sliderKey,
    required this.title,
    required this.valueText,
    required this.value,
    required this.max,
    required this.onChanged,
    this.onChangeEnd,
    this.subtitle,
    this.startLabel,
    this.endLabel,
  });

  /// Key of the [Slider] itself.
  final Key sliderKey;
  final String title;

  /// The chosen step in words ("Step 3 of 9", "Neutral").
  final String valueText;
  final String? subtitle;
  final int value;
  final int max;

  /// Null greys the slider out (Navy and Stash classic have no depth).
  final ValueChanged<int>? onChanged;
  final ValueChanged<int>? onChangeEnd;
  final String? startLabel;
  final String? endLabel;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final ValueChanged<int>? change = onChanged;
    final ValueChanged<int>? end = onChangeEnd;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space3,
        StashTokens.space4,
        StashTokens.space1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(title, style: t.bodyLarge)),
              Text(
                valueText,
                style: t.bodyMedium?.copyWith(color: p.textMuted),
              ),
            ],
          ),
          if (subtitle case final String s)
            Text(s, style: t.bodySmall?.copyWith(color: p.textMuted)),
          Slider(
            key: sliderKey,
            value: value.clamp(0, max).toDouble(),
            max: max.toDouble(),
            divisions: max,
            label: valueText,
            semanticFormatterCallback: (double v) => '$title, $valueText',
            onChanged: change == null ? null : (double v) => change(v.round()),
            // P2-9: no whole-app theme lerp while the thumb is held.
            onChangeStart: change == null
                ? null
                : (_) => themeSliderDragging.value = true,
            onChangeEnd: (double v) {
              themeSliderDragging.value = false;
              end?.call(v.round());
            },
          ),
          if (startLabel != null || endLabel != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  startLabel ?? '',
                  style: t.labelSmall?.copyWith(color: p.textMuted),
                ),
                Text(
                  endLabel ?? '',
                  style: t.labelSmall?.copyWith(color: p.textMuted),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
