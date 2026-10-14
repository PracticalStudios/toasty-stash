/// The scene rating control in the server's rating system (R22, H12;
/// the web UI's `RatingSystem`): stars at the configured precision
/// (whole, half, quarter or tenth) or a 0.0–10.0 decimal. Used by the
/// scene page, the player's Details and (R24, H12) every other rating
/// control: performer, studio, group, gallery and image pages, the image
/// viewer, the card menu's Rate window and the editors' rating field.
///
/// D153 / D164.5: the scale and step follow the server (Q1 C; unknown =
/// whole stars), the number sits next to the stars (Q2 A), sliding across
/// the stars sets the value (Q3 A) and sliding to the far start clears it
/// (Q4 A). Decimal servers keep their number and dialog (Q1 C card).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_capabilities.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'scene_format.dart';

RatingPrecision ratingPrecisionOf(StarPrecision p) => switch (p) {
  StarPrecision.full => RatingPrecision.full,
  StarPrecision.half => RatingPrecision.half,
  StarPrecision.quarter => RatingPrecision.quarter,
  StarPrecision.tenth => RatingPrecision.tenth,
};

class SceneRatingInput extends ConsumerWidget {
  const SceneRatingInput({
    super.key,
    required this.controlKey,
    required this.rating100,
    this.onChanged,
    this.enabled = true,
    this.size = StashTokens.iconMd,
    this.semanticLabel,
    this.numberColor,
  });

  /// Key of the inner control (tests find the stars or number by it).
  final Key controlKey;
  final int? rating100;
  final ValueChanged<int>? onChanged;
  final bool enabled;
  final double size;

  /// Announced name; "Rating" by default.
  final String? semanticLabel;

  /// Colour of the number next to the stars (glass surfaces pass the
  /// media ink); primary text by default.
  final Color? numberColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final RatingSystem system = ref.watch(ratingSystemProvider);
    if (system.type == RatingSystemType.decimal) {
      return RatingDecimal(
        key: controlKey,
        rating100: rating100,
        semanticLabel: semanticLabel ?? l.sceneRating,
        valueLabelBuilder: (int v) => v <= 0
            ? l.sceneRatingNone
            : l.sceneRatingDecimalValue(RatingDecimal.text(v)),
        strings: RatingDecimalStrings(
          title: l.ratingDecimalEditTitle,
          clear: l.ratingDecimalClear,
          cancel: l.ratingDecimalCancel,
          save: l.ratingDecimalSave,
          editHint: l.ratingDecimalEditHint,
        ),
        onChanged: onChanged,
        enabled: enabled,
        size: size,
        numberColor: numberColor,
      );
    }
    return RatingStars(
      key: controlKey,
      rating100: rating100,
      semanticLabel: semanticLabel ?? l.sceneRating,
      valueLabelBuilder: (int v) => SceneFormat.ratingValue(l, v),
      precision: ratingPrecisionOf(system.starPrecision),
      onChanged: onChanged,
      enabled: enabled,
      size: size,
      numberColor: numberColor,
    );
  }
}
