import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';

/// Measures chip labels as their [Text] lays them out: the chip's text
/// style, the text scale and the bold-text setting, rounded up so a chip
/// is never counted narrower than it is drawn.
class ChipTextMeasure {
  ChipTextMeasure(BuildContext context, TextStyle chipStyle)
    : _direction = Directionality.of(context),
      _scaler = MediaQuery.textScalerOf(context),
      _locale = Localizations.maybeLocaleOf(context),
      _style = _effective(context, chipStyle);

  final TextDirection _direction;
  final TextScaler _scaler;
  final Locale? _locale;
  final TextStyle _style;

  static TextStyle _effective(BuildContext context, TextStyle chipStyle) {
    TextStyle style = DefaultTextStyle.of(context).style.merge(chipStyle);
    if (MediaQuery.boldTextOf(context)) {
      style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    return style;
  }

  /// How far the text scale stretches an inline widget (a chip's cross
  /// and its gap, in a [WidgetSpan]) in a label of this style: Flutter
  /// scales inline widgets by the same factor as the text, so the scale
  /// of the label's font size. 1 when the style has no font size.
  double get inlineScale {
    final double? size = _style.fontSize;
    if (size == null || size <= 0) return 1;
    return _scaler.scale(size) / size;
  }

  double text(String text) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: text, style: _style),
      textDirection: _direction,
      textScaler: _scaler,
      locale: _locale,
      maxLines: 1,
    )..layout();
    final double width = painter.width;
    painter.dispose();
    return width.ceilToDouble() + 1;
  }
}

/// How many of [count] chips, in order, stay on [maxLines] lines of a
/// [Wrap] [width] wide with [spacing] between chips, when the rest need a
/// "+N more" chip after them. All [count] when they fit as they are; 0
/// when not even one fits beside the "+N more" chip.
///
/// [chipWidth] gives chip i's width and [moreWidth] the width of the
/// "+N more" chip for [hidden] chips left out. Only the chips that could
/// share the lines are measured.
int chipsShownInLines({
  required int count,
  required double width,
  required double spacing,
  required int maxLines,
  required double Function(int index) chipWidth,
  required double Function(int hidden) moreWidth,
}) {
  // No more than this many chips can share the lines (each is at least
  // one touch target wide), so the rest is never measured.
  final int cap =
      (maxLines *
              (width + spacing) /
              (StashTokens.minTouchTarget + spacing))
          .floor()
          .clamp(1, count);
  final List<double> widths = <double>[
    for (int i = 0; i < cap; i++) chipWidth(i).clamp(0, width).toDouble(),
  ];
  if (cap == count && _linesOf(widths, width, spacing) <= maxLines) {
    return count;
  }
  for (int k = cap < count ? cap : cap - 1; k > 0; k--) {
    final double more = moreWidth(count - k);
    if (_linesOf(<double>[...widths.take(k), more], width, spacing) <=
        maxLines) {
      return k;
    }
  }
  return 0;
}

/// Lines a [Wrap] of this width needs for children [widths] wide.
int _linesOf(List<double> widths, double width, double spacing) {
  int lines = 0;
  double run = 0;
  for (final double w in widths) {
    if (lines == 0 || run + spacing + w > width) {
      lines++;
      run = w;
    } else {
      run += spacing + w;
    }
  }
  return lines;
}
