import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../ui/ui.dart' show showStashToast;

/// External address the About and Support pages open (D101): the project's
/// Patreon page. A value that keeps the `YOUR-` placeholder hides its row,
/// so no dead link ships.
const String patreonUrl = 'https://www.patreon.com/c/toastystash';

/// The project's public repository, as `owner/name` (D226). This ONE value
/// feeds the source and issue links below and the in-app updater's
/// `releases/latest` address (D103). A value that carries `YOUR-` hides the
/// About "Check for updates" row and both link rows.
const String releasesRepo = 'PracticalStudios/Toasty-Stash';
const String sourceCodeUrl = 'https://github.com/$releasesRepo';
const String reportIssueUrl = 'https://github.com/$releasesRepo/issues';

/// A value that still carries the shipped `YOUR-` placeholder.
bool isPlaceholderLink(String url) => url.contains('YOUR-');

/// True once the Patreon address is real. The About "Support the app" row is
/// hidden until then (D101 Q1 A).
bool get supportLinksConfigured => !isPlaceholderLink(patreonUrl);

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
/// placeholder, so a dead link never ships.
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
