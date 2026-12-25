import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/connection/server_address.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// The in-app brand mark (D136: the Toasty Stash cardboard toaster,
/// Caramel & Charcoal), small and flat. Decorative: TalkBack skips it.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/brand/logo.png',
    width: size,
    height: size,
    excludeFromSemantics: true,
    filterQuality: FilterQuality.medium,
  );
}

/// A server's initial in a flat circle (D51.1: no server icon, no box).
/// Decorative; the row around it carries the name.
class InitialCircle extends StatelessWidget {
  const InitialCircle({
    super.key,
    required this.name,
    this.size = 40,
    this.active = false,
  });

  final String name;
  final double size;

  /// Accent fill for the active or just-connected server.
  final bool active;

  static String initialOf(String name) {
    final String t = name.trim();
    if (t.isEmpty) return '?';
    return String.fromCharCode(t.runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? p.action : p.raised,
          shape: BoxShape.circle,
        ),
        child: Text(
          initialOf(name),
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: active ? p.onAction : p.textPrimary,
            fontSize: size * 0.42,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// The drawn browser address bar of the where-to-find help: the part to
/// type is underlined.
class AddressBarSketch extends StatelessWidget {
  const AddressBarSketch({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space4,
        vertical: StashTokens.space2,
      ),
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(22),
      ),
      alignment: AlignmentDirectional.centerStart,
      child: Text.rich(
        TextSpan(
          children: <InlineSpan>[
            TextSpan(
              text: l.landingWhereBarAddress,
              style: TextStyle(
                color: p.textPrimary,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
                decorationColor: p.action,
                decorationThickness: 2,
              ),
            ),
            TextSpan(text: l.landingWhereBarPath),
          ],
        ),
        style: text.bodyMedium?.copyWith(color: p.textMuted),
      ),
    );
  }
}

/// The three where-to-find steps with the sketch (tablet column and the
/// phone's help sheet).
class WhereToFindSteps extends StatelessWidget {
  const WhereToFindSteps({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle? muted = text.bodyMedium?.copyWith(
      color: StashPalette.of(context).textMuted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          container: true,
          header: true,
          child: Text(
            l.landingWhereTitle,
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(height: StashTokens.space3),
        Text(l.landingWhereStep1, style: muted),
        const SizedBox(height: StashTokens.space2),
        Text(l.landingWhereStep2, style: muted),
        const SizedBox(height: StashTokens.space2),
        const AddressBarSketch(),
        const SizedBox(height: StashTokens.space2),
        Text(l.landingWhereStep3, style: muted),
      ],
    );
  }
}

/// "Where do I find the address?" on a phone.
Future<void> showWhereToFind(BuildContext context) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (BuildContext c) => AlertDialog(
      content: const SingleChildScrollView(child: WhereToFindSteps()),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('landing-where-close'),
          onPressed: () => Navigator.of(c).pop(),
          child: Text(l.landingWhereClose),
        ),
      ],
    ),
  );
}

/// The address collapsed to one line with "Change" (variant A: sign-in and
/// trust open in place under it).
class AddressSummary extends StatelessWidget {
  const AddressSummary({
    super.key,
    required this.address,
    required this.title,
    required this.icon,
    this.onChange,
  });

  final ServerAddress address;
  final String title;
  final IconData icon;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      key: const ValueKey<String>('landing-summary'),
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsetsDirectional.fromSTEB(
        StashTokens.space4,
        StashTokens.space2,
        StashTokens.space1,
        StashTokens.space2,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(StashTokens.space2),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        runSpacing: StashTokens.space1,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, color: p.action, size: StashTokens.iconMd),
              const SizedBox(width: StashTokens.space3),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      address.display,
                      style: text.bodySmall?.copyWith(color: p.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (onChange != null)
            TextButton(
              key: const ValueKey<String>('landing-change'),
              onPressed: onChange,
              child: Semantics(
                label: l.landingChangeSemantic,
                excludeSemantics: true,
                child: Text(l.landingChange),
              ),
            ),
        ],
      ),
    );
  }
}

/// A quiet link-style action (scan, where-to-find).
class LandingLink extends StatelessWidget {
  const LandingLink({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.buttonKey,
    this.anchorKey,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  /// Keys on the button itself (not the full-width row): [buttonKey] for
  /// finding and tapping it, [anchorKey] so a window can hang from the
  /// visible control.
  final Key? buttonKey;
  final GlobalKey? anchorKey;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: KeyedSubtree(
      key: anchorKey,
      child: TextButton.icon(
        key: buttonKey,
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: StashTokens.space2),
          foregroundColor: StashPalette.of(context).accentText,
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: StashTokens.iconSm),
        label: Text(label),
      ),
    ),
  );
}
