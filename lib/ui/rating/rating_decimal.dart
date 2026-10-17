import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/empty_value.dart';

/// Decimal rating (Stash rating system "decimal": 0.0–10.0 in 0.1 steps
/// on the 0–100 `rating100` scale, the web UI's number field).
///
/// Display: a star glyph and the number ("7.5"; "–" when unrated). Edit
/// ([onChanged] set): the whole control is one 48 dp button that opens a
/// dialog with a slider (0.1 steps), Clear, Cancel and Save; screen
/// readers also get increase / decrease by 0.1 on the control itself.
/// Zero means "no rating".
class RatingDecimal extends StatelessWidget {
  const RatingDecimal({
    super.key,
    required this.rating100,
    required this.semanticLabel,
    required this.valueLabelBuilder,
    required this.strings,
    this.onChanged,
    this.size = StashTokens.iconSm,
    this.enabled = true,
    this.numberColor,
  });

  final int? rating100;
  final String semanticLabel;
  final String Function(int rating100) valueLabelBuilder;
  final RatingDecimalStrings strings;
  final ValueChanged<int>? onChanged;
  final double size;
  final bool enabled;

  /// Colour of the number; the palette's primary text by default.
  final Color? numberColor;

  /// "7.5", or "None" for no rating.
  static String text(int rating100) =>
      rating100 <= 0 ? emptyValueText : (rating100 / 10).toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final int value = (rating100 ?? 0).clamp(0, 100);
    final bool editable = onChanged != null && enabled;
    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          value > 0 ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: value > 0 ? p.star : p.starEmpty,
        ),
        const SizedBox(width: StashTokens.space1),
        Text(
          text(value),
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: numberColor ?? p.textPrimary),
        ),
      ],
    );
    if (onChanged == null) {
      return Semantics(
        label: semanticLabel,
        value: valueLabelBuilder(value),
        excludeSemantics: true,
        child: row,
      );
    }
    final int up = (value + 1).clamp(0, 100);
    final int down = (value - 1).clamp(0, 100);
    return Semantics(
      container: true,
      button: true,
      slider: true,
      enabled: editable,
      label: semanticLabel,
      value: valueLabelBuilder(value),
      hint: strings.editHint,
      increasedValue: valueLabelBuilder(up),
      decreasedValue: valueLabelBuilder(down),
      onIncrease: editable && up != value ? () => onChanged!(up) : null,
      onDecrease: editable && down != value ? () => onChanged!(down) : null,
      onTap: editable ? () => _edit(context, value) : null,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : StashTokens.disabledOpacity,
        child: InkWell(
          borderRadius: BorderRadius.circular(StashTokens.radiusSm),
          onTap: editable ? () => _edit(context, value) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: StashTokens.minTouchTarget,
              minWidth: StashTokens.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space2,
              ),
              child: Center(widthFactor: 1, child: row),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, int value) async {
    final int? picked = await showDialog<int>(
      context: context,
      builder: (BuildContext c) =>
          _DecimalDialog(initial: value, strings: strings),
    );
    if (picked != null && picked != value) onChanged?.call(picked);
  }
}

/// Caller texts of [RatingDecimal] (the app's localizations).
@immutable
class RatingDecimalStrings {
  const RatingDecimalStrings({
    required this.title,
    required this.clear,
    required this.cancel,
    required this.save,
    required this.editHint,
  });

  final String title;
  final String clear;
  final String cancel;
  final String save;
  final String editHint;
}

class _DecimalDialog extends StatefulWidget {
  const _DecimalDialog({required this.initial, required this.strings});
  final int initial;
  final RatingDecimalStrings strings;

  @override
  State<_DecimalDialog> createState() => _DecimalDialogState();
}

class _DecimalDialogState extends State<_DecimalDialog> {
  late int _v = widget.initial;

  @override
  Widget build(BuildContext context) {
    final RatingDecimalStrings s = widget.strings;
    return AlertDialog(
      key: const ValueKey<String>('rating-decimal-dialog'),
      title: Text(s.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            RatingDecimal.text(_v),
            key: const ValueKey<String>('rating-decimal-value'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Slider(
            key: const ValueKey<String>('rating-decimal-slider'),
            value: _v.toDouble(),
            max: 100,
            divisions: 100,
            label: RatingDecimal.text(_v),
            onChanged: (double x) => setState(() => _v = x.round()),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('rating-decimal-clear'),
          onPressed: () => Navigator.of(context).pop(0),
          child: Text(s.clear),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        TextButton(
          key: const ValueKey<String>('rating-decimal-save'),
          onPressed: () => Navigator.of(context).pop(_v),
          child: Text(s.save),
        ),
      ],
    );
  }
}
