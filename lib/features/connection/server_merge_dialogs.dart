import 'package:flutter/material.dart';

import '../../app/session/server_merge.dart' show MergeOutcome;
import '../../core/result.dart';
import '../../l10n/app_localizations.dart';

/// "Merge these two servers?" when an address proved to be a second saved
/// server (multi-address). One dialog, two answers; merging is the default
/// because the identity proof was strong. Returns true only for an explicit
/// "Merge servers" (a dismissed dialog merges nothing).
Future<bool> showMergeOffer(
  BuildContext context, {
  required String name,
  required String into,
  required String address,
}) async {
  final bool? yes = await showDialog<bool>(
    context: context,
    builder: (BuildContext c) {
      final AppLocalizations l = AppLocalizations.of(c);
      return AlertDialog(
        key: const ValueKey<String>('merge-offer'),
        scrollable: true,
        title: Text(l.sameServerFoundTitle(name)),
        content: Text(l.srvMergeFoundBody(address, name, into)),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('merge-keep-both'),
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(l.srvMergeKeepBoth),
          ),
          FilledButton(
            key: const ValueKey<String>('merge-go'),
            autofocus: true,
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(l.srvMergeAction),
          ),
        ],
      );
    },
  );
  return yes ?? false;
}

/// Runs a merge ([run]) inside a dialog: progress while it works (it cannot
/// be dismissed then), the result after it, with Close. Returns true when
/// the merge finished. A failed or interrupted merge says that the app
/// continues it at the next start.
Future<bool> showServerMergeRun(
  BuildContext context, {
  required String mergedName,
  required String intoName,
  required Future<Result<MergeOutcome>> Function() run,
}) async {
  final bool? done = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext c) => _MergeRunDialog(
      mergedName: mergedName,
      intoName: intoName,
      run: run,
    ),
  );
  return done ?? false;
}

class _MergeRunDialog extends StatefulWidget {
  const _MergeRunDialog({
    required this.mergedName,
    required this.intoName,
    required this.run,
  });

  final String mergedName;
  final String intoName;
  final Future<Result<MergeOutcome>> Function() run;

  @override
  State<_MergeRunDialog> createState() => _MergeRunDialogState();
}

class _MergeRunDialogState extends State<_MergeRunDialog> {
  /// Null while running, then whether the merge finished.
  bool? _ok;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    bool ok;
    try {
      // initState runs inside the build: the run changes providers (it holds
      // the Feed files first), which is not allowed there. Start it in a
      // microtask, after the build ended (round 3b).
      await Future<void>.value();
      ok = (await widget.run()).isOk;
    } catch (_) {
      ok = false;
    }
    if (mounted) setState(() => _ok = ok);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool? ok = _ok;
    return PopScope(
      canPop: ok != null,
      child: AlertDialog(
        key: const ValueKey<String>('merge-run'),
        scrollable: true,
        title: Text(switch (ok) {
          null => l.srvMergeRunningTitle,
          true => l.srvMergeDoneTitle,
          false => l.srvMergeFailedTitle,
        }),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(switch (ok) {
              null => l.srvMergeRunningBody(widget.mergedName, widget.intoName),
              true => l.srvMergeDoneBody(widget.intoName),
              false => l.srvMergeFailedBody,
            }),
            if (ok == null) ...<Widget>[
              const SizedBox(height: 16),
              const LinearProgressIndicator(
                key: ValueKey<String>('merge-progress'),
              ),
            ],
          ],
        ),
        actions: <Widget>[
          if (ok != null)
            FilledButton(
              key: const ValueKey<String>('merge-close'),
              autofocus: true,
              onPressed: () => Navigator.of(context).pop(ok),
              child: Text(l.srvMergeClose),
            ),
        ],
      ),
    );
  }
}
