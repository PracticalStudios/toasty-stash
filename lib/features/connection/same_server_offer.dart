import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// "Same server as X?" after a server was added that proved to be a saved
/// one (multi-address, A7). One dialog, two answers; adding it as another
/// address of the saved server is the first and default answer, because
/// the identity proof was strong. Returns true for "Add as address", false
/// for "Keep as new server" (and for a dismissed dialog: nothing is merged
/// without a yes).
Future<bool> showSameServerOffer(
  BuildContext context, {
  required String name,
  required String address,
}) async {
  final bool? yes = await showDialog<bool>(
    context: context,
    builder: (BuildContext c) {
      final AppLocalizations l = AppLocalizations.of(c);
      return AlertDialog(
        key: const ValueKey<String>('same-server-offer'),
        // Long text at large font sizes scrolls instead of overflowing.
        scrollable: true,
        title: Text(l.sameServerFoundTitle(name)),
        content: Text(l.sameServerFoundBody(address, name)),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('same-server-keep'),
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(l.sameServerKeepSeparate),
          ),
          FilledButton(
            key: const ValueKey<String>('same-server-add'),
            autofocus: true,
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(l.sameServerAddAddress),
          ),
        ],
      );
    },
  );
  return yes ?? false;
}

/// "Is this the same server?" when nothing could be compared (an empty or
/// unreadable library): the app shows what it knows, the scene count
/// ([sceneCount] null: could not be read), and the default answer is No.
/// [partly]: the proof matched, but only part of what was remembered and
/// nothing else backs it (the identity check is not strong); the
/// same question, default No. Returns true only for an explicit "Yes, same
/// server".
Future<bool> showSameServerQuestion(
  BuildContext context, {
  required String name,
  required String address,
  required int? sceneCount,
  bool partly = false,
}) async {
  final bool? yes = await showDialog<bool>(
    context: context,
    builder: (BuildContext c) {
      final AppLocalizations l = AppLocalizations.of(c);
      return AlertDialog(
        key: const ValueKey<String>('same-server-question'),
        scrollable: true,
        title: Text(l.sameServerTitle),
        content: Text(
          partly
              ? l.sameServerBodyPartly(address, name)
              : sceneCount == null
              ? l.sameServerBodyUnread(address, name)
              : l.sameServerBody(address, sceneCount, name),
        ),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('same-server-yes'),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(l.sameServerYes),
          ),
          FilledButton(
            key: const ValueKey<String>('same-server-no'),
            autofocus: true,
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(l.sameServerNo),
          ),
        ],
      );
    },
  );
  return yes ?? false;
}
