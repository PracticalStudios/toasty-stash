import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/theme_math.dart';
import '../../../app/theme/theme_swatches.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';

/// Screen-reader name of a picker swatch (OC194 F7): the color's name for
/// the ten [stashAccentSwatches], its hex code for any other color.
String swatchName(AppLocalizations l, Color c) => switch (colorHex(c)) {
  '#1D9BF0' => l.settingsColorBlue,
  '#7C4DFF' => l.settingsColorViolet,
  '#B388FF' => l.settingsColorLavender,
  '#F91880' => l.settingsColorPink,
  '#FF7A45' => l.settingsColorOrange,
  '#F5A623' => l.settingsColorAmber,
  '#E6C229' => l.settingsColorYellow,
  '#5BD17A' => l.settingsColorGreen,
  '#14B8A6' => l.settingsColorTeal,
  '#90A4AE' => l.settingsColorSlate,
  _ => colorHex(c),
};

/// A real color picker (D96.3B): accent swatches, hue / saturation /
/// lightness sliders and a hex code field, all showing the same color.
/// [onChanged] fires on every change with an opaque color.
class ColorPickerPanel extends StatefulWidget {
  const ColorPickerPanel({
    super.key,
    required this.color,
    required this.onChanged,
    this.hexKey = const ValueKey<String>('color-hex-input'),
    this.swatchKeyPrefix = 'color-swatch-',
  });

  final Color color;
  final ValueChanged<Color> onChanged;

  /// Key of the hex code field.
  final Key hexKey;

  /// Swatches are keyed `<prefix><RRGGBB>` (upper case, no `#`).
  final String swatchKeyPrefix;

  @override
  State<ColorPickerPanel> createState() => _ColorPickerPanelState();
}

class _ColorPickerPanelState extends State<ColorPickerPanel> {
  late HSLColor _hsl = HSLColor.fromColor(widget.color);
  late final TextEditingController _hex = TextEditingController(
    text: colorHex(widget.color),
  );
  final FocusNode _hexFocus = FocusNode();
  bool _hexInvalid = false;

  @override
  void didUpdateWidget(ColorPickerPanel old) {
    super.didUpdateWidget(old);
    if (widget.color != _hsl.toColor() && widget.color != old.color) {
      _hsl = HSLColor.fromColor(widget.color);
      _syncHex();
    }
  }

  @override
  void dispose() {
    _hex.dispose();
    _hexFocus.dispose();
    super.dispose();
  }

  void _syncHex() {
    if (!_hexFocus.hasFocus) {
      _hex.text = colorHex(_hsl.toColor());
      _hexInvalid = false;
    }
  }

  void _set(HSLColor hsl) {
    setState(() {
      _hsl = hsl;
      _syncHex();
    });
    widget.onChanged(hsl.toColor());
  }

  void _typed(String text) {
    final Color? c = colorFromHex(text);
    setState(() => _hexInvalid = c == null);
    if (c == null) return;
    setState(() => _hsl = HSLColor.fromColor(c));
    widget.onChanged(c);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Color current = _hsl.toColor();
    HSLColor at(double h, double s, double lt) =>
        HSLColor.fromAHSL(1, h, s, lt);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: StashTokens.space2,
          runSpacing: StashTokens.space2,
          children: <Widget>[
            for (final Color s in stashAccentSwatches)
              Semantics(
                button: true,
                selected: s == current,
                label: '${swatchName(l, s)}, ${colorHex(s)}',
                // 48 dp touch target around the 36 dp dot (OC194 F7).
                child: InkResponse(
                  key: ValueKey<String>(
                    '${widget.swatchKeyPrefix}${colorHex(s).substring(1)}',
                  ),
                  onTap: () => _set(HSLColor.fromColor(s)),
                  radius: 24,
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: s,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: s == current ? p.textPrimary : p.outline,
                            width: s == current ? 3 : 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: StashTokens.space3),
        _GradientSlider(
          sliderKey: const ValueKey<String>('color-hue'),
          label: l.settingsColorHue,
          valueLabel: (double v) => '${v.round()}°',
          value: _hsl.hue,
          max: 360,
          stops: <Color>[
            for (int i = 0; i <= 6; i++) at(i * 60.0, 1, .5).toColor(),
          ],
          thumb: current,
          onChanged: (double v) => _set(_hsl.withHue(v)),
        ),
        _GradientSlider(
          sliderKey: const ValueKey<String>('color-saturation'),
          label: l.settingsColorSaturation,
          valueLabel: (double v) => '${(v * 100).round()}%',
          value: _hsl.saturation,
          max: 1,
          stops: <Color>[
            at(_hsl.hue, 0, _hsl.lightness).toColor(),
            at(_hsl.hue, 1, _hsl.lightness).toColor(),
          ],
          thumb: current,
          onChanged: (double v) => _set(_hsl.withSaturation(v)),
        ),
        _GradientSlider(
          sliderKey: const ValueKey<String>('color-lightness'),
          label: l.settingsColorLightness,
          valueLabel: (double v) => '${(v * 100).round()}%',
          value: _hsl.lightness,
          max: 1,
          stops: <Color>[
            at(_hsl.hue, _hsl.saturation, 0).toColor(),
            at(_hsl.hue, _hsl.saturation, .5).toColor(),
            at(_hsl.hue, _hsl.saturation, 1).toColor(),
          ],
          thumb: current,
          onChanged: (double v) => _set(_hsl.withLightness(v)),
        ),
        const SizedBox(height: StashTokens.space2),
        TextField(
          key: widget.hexKey,
          controller: _hex,
          focusNode: _hexFocus,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l.settingsAccentHexLabel,
            hintText: l.settingsAccentHexHint,
            errorText: _hexInvalid ? l.settingsAccentHexInvalid : null,
            errorMaxLines: 3,
          ),
          onChanged: _typed,
        ),
      ],
    );
  }
}

/// A slider drawn over a gradient of the colors it will pick.
class _GradientSlider extends StatelessWidget {
  const _GradientSlider({
    required this.sliderKey,
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.max,
    required this.stops,
    required this.thumb,
    required this.onChanged,
  });

  final Key sliderKey;
  final String label;

  /// The value in words for screen readers ("120°", "40%"); the slider
  /// reads name plus value, not just its name (OC194 F7).
  final String Function(double) valueLabel;
  final double value;
  final double max;
  final List<Color> stops;
  final Color thumb;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: p.textMuted),
        ),
        SizedBox(
          height: 32,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: stops),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: p.outline),
                  ),
                ),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 12,
                  activeTrackColor: Colors.transparent,
                  inactiveTrackColor: Colors.transparent,
                  thumbColor: thumb,
                  overlayColor: thumb.withValues(alpha: .16),
                ),
                child: Slider(
                  key: sliderKey,
                  value: value.clamp(0, max).toDouble(),
                  max: max,
                  semanticFormatterCallback: (double v) =>
                      '$label ${valueLabel(v)}',
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A dialog with a [ColorPickerPanel]; returns the picked color, or null
/// when cancelled.
Future<Color?> showColorPickerDialog(
  BuildContext context, {
  required String title,
  required Color initial,
}) => showDialog<Color>(
  context: context,
  builder: (BuildContext c) =>
      _ColorPickerDialog(title: title, initial: initial),
);

class _ColorPickerDialog extends StatefulWidget {
  const _ColorPickerDialog({required this.title, required this.initial});
  final String title;
  final Color initial;

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late Color _color = widget.initial;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return AlertDialog(
      title: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _color,
              shape: BoxShape.circle,
              border: Border.all(color: StashPalette.of(context).outline),
            ),
          ),
          const SizedBox(width: StashTokens.space3),
          Expanded(child: Text(widget.title)),
        ],
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 320,
          child: ColorPickerPanel(
            color: _color,
            hexKey: const ValueKey<String>('accent-hex-input'),
            swatchKeyPrefix: 'accent-swatch-',
            onChanged: (Color c) => setState(() => _color = c),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.settingsCancel),
        ),
        FilledButton(
          key: const ValueKey<String>('accent-hex-ok'),
          onPressed: () => Navigator.of(context).pop(_color),
          child: Text(l.settingsOk),
        ),
      ],
    );
  }
}
