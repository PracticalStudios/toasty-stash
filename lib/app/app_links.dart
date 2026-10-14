import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../ui/ui.dart' show showStashToast;

/// External addresses the About and Support pages open (D101). The owner
/// supplies the real values; until then each keeps the `YOUR-` placeholder
/// and its row stays hidden, so no dead link ships.
// TODO(owner supplies): replace the two support placeholders.
const String patreonUrl = 'https://www.patreon.com/YOUR-PAGE';
const String buyMeACoffeeUrl = 'https://buymeacoffee.com/YOUR-NAME';

/// The project's public repository, as `owner/name` (D226). This ONE value
/// feeds the source and issue links below and the in-app updater's
/// `releases/latest` address (D103). A value that carries `YOUR-` hides the
/// About "Check for updates" row and both link rows.
const String releasesRepo = 'Unstable-Enjoyer/Toasty-Stash';
const String sourceCodeUrl = 'https://github.com/$releasesRepo';
const String reportIssueUrl = 'https://github.com/$releasesRepo/issues';

/// A value that still carries the shipped `YOUR-` placeholder.
bool isPlaceholderLink(String url) => url.contains('YOUR-');

/// True once both support addresses are real. The About "Support the app"
/// row is hidden until then (D101 Q1 A).
bool get supportLinksConfigured =>
    !isPlaceholderLink(patreonUrl) && !isPlaceholderLink(buyMeACoffeeUrl);

/// The platform channel (MainActivity, `toasty.stash/network`) that
/// opens an external address in the user's browser.
const MethodChannel openUrlChannel = MethodChannel('toasty.stash/network');

/// Opens [url] outside the app.
///
/// Asks the platform to start the browser with the address (an
/// `ACTION_VIEW` intent, Android side); nothing is fetched by the app
/// itself. When no browser can take it (or there is no platform channel, as
/// in host tests) this falls back to copying the address and showing the
/// app's copy toast. The rows that call it are hidden while an address is a
/// placeholder, so this stays dormant until the owner supplies one.
Future<void> openExternalLink(BuildContext context, String url) async {
  final AppLocalizations l = AppLocalizations.of(context);
  bool opened = false;
  try {
    opened =
        await openUrlChannel.invokeMethod<bool>('openUrl', <String, Object?>{
          'url': url,
        }) ??
        false;
  } on MissingPluginException {
    opened = false;
  } on PlatformException {
    opened = false;
  }
  if (opened) return;
  await Clipboard.setData(ClipboardData(text: url));
  if (context.mounted) {
    showStashToast(context, message: l.settingsCopied);
  }
}
