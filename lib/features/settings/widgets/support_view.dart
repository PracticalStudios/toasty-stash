import 'package:flutter/material.dart';

import '../../../app/app_links.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// Readable form width (ADAPTIVE-LAYOUT-SPEC §3: forms ~640).
const double _supportMaxWidth = 640;

/// Support page (D101 Q2 B): the thank-you line, the two support buttons
/// (both leave the app for the phone's browser) and what the money pays for.
///
/// Reached from Settings › About › "Support the app" (D101 Q1 A); nothing
/// nudges anywhere else (D101 Q3 A).
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextStyle? hero = theme.textTheme.headlineSmall;
    final TextStyle? body = theme.textTheme.bodyLarge;
    final TextStyle? muted = theme.textTheme.bodyMedium?.copyWith(
      color: p.textMuted,
    );
    final TextStyle? note = theme.textTheme.bodySmall?.copyWith(
      color: p.textMuted,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.supportTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space4,
            vertical: StashTokens.space4,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _supportMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(l.supportHero, textAlign: TextAlign.center, style: hero),
                  const SizedBox(height: StashTokens.space3),
                  Text('${l.supportThanks} ${l.supportThanksCta}', style: body),
                  const SizedBox(height: StashTokens.space4),
                  StashButton(
                    key: const ValueKey<String>('support-patreon'),
                    label: l.supportPatreonButton,
                    icon: Icons.open_in_new,
                    variant: StashButtonVariant.filled,
                    expand: true,
                    onPressed: () => openExternalLink(context, patreonUrl),
                  ),
                  const SizedBox(height: StashTokens.space2),
                  StashButton(
                    key: const ValueKey<String>('support-coffee'),
                    label: l.supportCoffeeButton,
                    icon: Icons.open_in_new,
                    variant: StashButtonVariant.outline,
                    expand: true,
                    onPressed: () => openExternalLink(context, buyMeACoffeeUrl),
                  ),
                  const SizedBox(height: StashTokens.space2),
                  Text(
                    l.supportBrowserNote,
                    textAlign: TextAlign.center,
                    style: note,
                  ),
                  const SizedBox(height: StashTokens.space5),
                  Text(l.supportPaysTitle, style: muted),
                  const SizedBox(height: StashTokens.space2),
                  Text(l.supportPaysBody, style: muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
