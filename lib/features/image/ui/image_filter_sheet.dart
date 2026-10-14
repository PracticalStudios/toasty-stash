import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/image_color_filter.dart';
import '../state/image_filter_controller.dart';

/// Color filters of the image on screen (fork `ImageFilterDialog` /
/// `ImageFilterSliders`): brightness, contrast, saturation, red, green and
/// blue, 0–200 %, applied live; "Save for this image", "Save for this
/// gallery" (when the viewer shows a gallery) and "Reset". A short set of
/// options, so an anchored window at the Filters control (D60.5, no
/// drawers); outside it stays clear, so the image stays in view while the
/// sliders move.
Future<void> showImageFilterSheet(
  BuildContext context, {
  required ImageFilterController filters,
}) => showStashWindow<void>(
  context,
  kind: StashWindowKind.menu,
  label: AppLocalizations.of(context).imageFilters,
  maxWidth: _maxWidth,
  builder: (BuildContext _) => _FilterSheet(filters: filters),
);

const double _maxWidth = 400;
const double _labelWidth = 84;
const double _valueWidth = 52;

class _FilterSheet extends StatelessWidget {
  const _FilterSheet({required this.filters});

  final ImageFilterController filters;

  Future<void> _save(BuildContext context, Future<bool> Function() save) async {
    final String saved = AppLocalizations.of(context).imageFilterSaved;
    final bool ok = await save();
    if (ok && context.mounted) showStashToast(context, message: saved);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: filters,
      builder: (BuildContext context, _) {
        final ImageColorFilter f = filters.current;
        Widget row(
          String key,
          String label,
          int value,
          ImageColorFilter Function(int v) change, {
          Color? color,
        }) => _SliderRow(
          key: ValueKey<String>('image-filter-$key'),
          label: label,
          value: value,
          valueText: l.imageFilterPercent(value),
          color: color,
          onChanged: (int v) => filters.update(change(v)),
        );

        return ListView(
          key: const ValueKey<String>('image-filter-sheet'),
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space3,
            StashTokens.space3,
            StashTokens.space3,
          ),
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(l.imageFilters, style: t.titleMedium),
            ),
            const SizedBox(height: StashTokens.space2),
            row(
              'brightness',
              l.imageFilterBrightness,
              f.brightness,
              (int v) => f.copyWith(brightness: v),
            ),
            row(
              'contrast',
              l.imageFilterContrast,
              f.contrast,
              (int v) => f.copyWith(contrast: v),
            ),
            row(
              'saturation',
              l.imageFilterSaturation,
              f.saturation,
              (int v) => f.copyWith(saturation: v),
            ),
            row(
              'red',
              l.imageFilterRed,
              f.red,
              (int v) => f.copyWith(red: v),
              color: const Color(0xCCFF3B30),
            ),
            row(
              'green',
              l.imageFilterGreen,
              f.green,
              (int v) => f.copyWith(green: v),
              color: const Color(0xCC34C759),
            ),
            row(
              'blue',
              l.imageFilterBlue,
              f.blue,
              (int v) => f.copyWith(blue: v),
              color: const Color(0xCC0A84FF),
            ),
            const SizedBox(height: StashTokens.space3),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: StashTokens.space2,
              runSpacing: StashTokens.space2,
              children: <Widget>[
                StashButton(
                  key: const ValueKey<String>('image-filter-save-image'),
                  label: l.imageFilterSaveImage,
                  variant: StashButtonVariant.filled,
                  size: StashButtonSize.small,
                  onPressed: () => _save(context, filters.saveImage),
                ),
                if (filters.galleryId != null)
                  StashButton(
                    key: const ValueKey<String>('image-filter-save-gallery'),
                    label: l.imageFilterSaveGallery,
                    size: StashButtonSize.small,
                    onPressed: () => _save(context, filters.saveGallery),
                  ),
                StashButton(
                  key: const ValueKey<String>('image-filter-reset'),
                  label: l.imageFilterReset,
                  variant: StashButtonVariant.text,
                  size: StashButtonSize.small,
                  onPressed: f.hasEffect ? filters.reset : null,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Label, 0–200 slider, value (fork `SliderBarRow`).
class _SliderRow extends StatelessWidget {
  const _SliderRow({
    super.key,
    required this.label,
    required this.value,
    required this.valueText,
    required this.onChanged,
    this.color,
  });

  final String label;
  final int value;
  final String valueText;
  final ValueChanged<int> onChanged;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        SizedBox(
          width: _labelWidth,
          child: Text(label, style: t.bodyMedium),
        ),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: ImageColorFilter.min.toDouble(),
            max: ImageColorFilter.max.toDouble(),
            divisions: ImageColorFilter.max - ImageColorFilter.min,
            activeColor: color,
            label: valueText,
            semanticFormatterCallback: (double _) => valueText,
            onChanged: (double v) => onChanged(v.round()),
          ),
        ),
        SizedBox(
          width: _valueWidth,
          child: Text(
            valueText,
            textAlign: TextAlign.end,
            style: t.bodySmall?.copyWith(
              color: StashPalette.of(context).textMuted,
            ),
          ),
        ),
      ],
    );
  }
}
