import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// The compact favorite pill beside a channel page's name (D59.6), in
/// YouTube's Subscribe proportions: [height] tall in a 48 dp target,
/// [padding] at the sides. Not a favorite: the neutral high-contrast fill
/// (light, dark text, outlined heart), the one strong control of the
/// header. A favorite: the quiet raised surface, a filled heart in the
/// like colour and "Favorited". [iconOnly] keeps the heart alone in a
/// [height] circle when the label would crowd the name (large text).
class EntityFavoritePill extends StatelessWidget {
  const EntityFavoritePill({
    super.key,
    required this.favorite,
    required this.onChanged,
    this.iconOnly = false,
  });

  final bool favorite;

  /// Null: writes are off (the pill shows dimmed and does nothing).
  final ValueChanged<bool>? onChanged;
  final bool iconOnly;

  /// Visible height (YouTube's Subscribe pill).
  static const double height = StashTokens.buttonHeightSm;

  /// Side padding of the labelled pill.
  static const double padding = 14;

  /// Heart size.
  static const double iconSize = 18;

  /// Gap between the heart and the label.
  static const double gap = 6;

  /// Most of the name line the labelled pill may take (about 118 dp of
  /// 358 at 100% text on a 390 dp phone; at 200% it drops to the heart).
  static const double maxShare = 0.5;

  /// Text scale above which a phone shows the heart alone.
  static const double maxLabelScale = 1.5;

  /// Room (dp) from which the label stays at any text scale (tablets).
  static const double wideLabelWidth = 320;

  static const Key semanticsKey = ValueKey<String>('entity-favorite');
  static const Key pillKey = ValueKey<String>('entity-favorite-pill');
  static const Key labelKey = ValueKey<String>('entity-favorite-label');

  static const TextStyle _label = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  /// The label style on [context]'s font.
  static TextStyle _styleOf(BuildContext context) =>
      DefaultTextStyle.of(context).style.merge(_label);

  /// Whether the labelled pill fits in [maxWidth] at [context]'s text
  /// scale, measured with the longer of its two labels so the pill never
  /// changes form on a tap.
  static bool fitsLabel(BuildContext context, double maxWidth) {
    final AppLocalizations l = AppLocalizations.of(context);
    double widest = 0;
    for (final String s in <String>[l.entityFavorite, l.entityFavorited]) {
      final TextPainter tp = TextPainter(
        text: TextSpan(text: s, style: _styleOf(context)),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, tp.width);
      tp.dispose();
    }
    // From 150% text on a phone the label would make the pill taller than
    // a compact control; the heart alone keeps it 36 dp there.
    final bool large =
        MediaQuery.textScalerOf(context).scale(_label.fontSize!) >
            _label.fontSize! * maxLabelScale &&
        maxWidth < wideLabelWidth;
    return !large && widest + padding * 2 + iconSize + gap <= maxWidth;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Color bg = favorite ? p.raised : p.inverseSurface;
    final Color fg = favorite ? p.textPrimary : p.onInverseSurface;
    final ValueChanged<bool>? tap = onChanged;
    final Duration d = StashMotion.of(context, StashTokens.durFade);
    // 36 dp while the label's line fits; it grows with large text so the
    // label is never clipped (the tablet keeps the label at 200%).
    final double h = iconOnly
        ? height
        : math.max(
            height,
            MediaQuery.textScalerOf(context).scale(_label.fontSize!) *
                    _label.height! +
                StashTokens.space2,
          );
    final Widget heart = Icon(
      favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      size: iconSize,
      color: favorite ? p.like : fg,
    );
    return Semantics(
      key: semanticsKey,
      button: true,
      toggled: favorite,
      enabled: tap != null,
      label: l.entityFavorite,
      onTap: tap == null ? null : () => tap(!favorite),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: StashTokens.minTouchTarget,
          minWidth: StashTokens.minTouchTarget,
        ),
        child: InkWell(
          onTap: tap == null ? null : () => tap(!favorite),
          customBorder: const StadiumBorder(),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              key: pillKey,
              duration: d,
              curve: StashTokens.easeSheet,
              height: h,
              constraints: BoxConstraints(minWidth: h),
              padding: EdgeInsets.symmetric(horizontal: iconOnly ? 0 : padding),
              decoration: ShapeDecoration(
                color: tap == null ? bg.withValues(alpha: 0.5) : bg,
                shape: const StadiumBorder(),
              ),
              child: iconOnly
                  ? Center(child: heart)
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        heart,
                        const SizedBox(width: gap),
                        Text(
                          favorite ? l.entityFavorited : l.entityFavorite,
                          key: labelKey,
                          maxLines: 1,
                          softWrap: false,
                          style: _styleOf(context).copyWith(color: fg),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
