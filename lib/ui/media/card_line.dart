import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';

/// The one line under a card's title (D28.1): [lead] (names or a count)
/// shrinks with an ellipsis, then "+[more]", then [value], which is never
/// cut. When [value] (with "+N") is wider than the whole line, the lead
/// and "+N" give way and the value scales down to fit rather than being
/// cut. No dot separators.
class CardLine extends StatelessWidget {
  const CardLine({
    super.key,
    required this.style,
    this.lead,
    this.more = 0,
    this.value,
  });

  final String? lead;

  /// Performers beyond the two named ("+N"); 0 shows nothing.
  final int more;
  final String? value;
  final TextStyle style;

  /// The value's style: figures of equal width, so values line up.
  TextStyle get _valueStyle => style.copyWith(
    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
  );

  double _width(BuildContext context, String s, TextStyle style) {
    final TextPainter tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final double w = tp.width.ceilToDouble();
    tp.dispose();
    return w;
  }

  @override
  Widget build(BuildContext context) {
    final String? moreText = more > 0 ? '+$more' : null;
    final String? v = value == null || value!.isEmpty ? null : value;
    final String? l = lead == null || lead!.isEmpty ? null : lead;
    final Widget? leadText = l == null
        ? null
        : Text(
            l,
            key: const ValueKey<String>('media-card-line-lead'),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: style,
          );
    if (moreText == null && v == null) {
      // Keeps the line's height when there is nothing to show.
      return leadText ?? Text('', maxLines: 1, style: style);
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        const double gap = StashTokens.cardLinePartGap;
        // Every part after the lead has a gap before it.
        final double fixed =
            (moreText == null ? 0 : gap + _width(context, moreText, style)) +
            (v == null ? 0 : gap + _width(context, v, _valueStyle));
        final bool roomy = fixed <= c.maxWidth;
        Widget valueText(String s) => Text(
          s,
          key: const ValueKey<String>('media-card-sort-value'),
          maxLines: 1,
          softWrap: false,
          style: _valueStyle,
        );
        if (!roomy) {
          // Too narrow even for the value: it alone, scaled, never cut.
          return Row(
            children: <Widget>[
              Expanded(
                child: v == null
                    ? leadText ?? const SizedBox.shrink()
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: valueText(v),
                      ),
              ),
            ],
          );
        }
        return Row(
          children: <Widget>[
            Expanded(child: leadText ?? const SizedBox.shrink()),
            if (moreText != null) ...<Widget>[
              const SizedBox(width: gap),
              Text(
                moreText,
                key: const ValueKey<String>('media-card-line-more'),
                maxLines: 1,
                softWrap: false,
                style: style,
              ),
            ],
            if (v != null) ...<Widget>[
              const SizedBox(width: gap),
              valueText(v),
            ],
          ],
        );
      },
    );
  }
}
