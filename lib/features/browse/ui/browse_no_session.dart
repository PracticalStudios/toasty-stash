import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../model/browse_kind.dart';
import 'browse_strings.dart';

/// A Browse list page with no server session yet: the session spinner
/// while the session opens (D172 Q4 C: it waits 0.3 s, then stays at
/// least 0.5 s), else the "no server" state.
class BrowseNoSession extends ConsumerWidget {
  const BrowseNoSession({super.key, required this.kind});

  final BrowseKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AsyncValue<ServerSession?> session = ref.watch(
      serverSessionProvider,
    );
    return Scaffold(
      appBar: AppBar(title: Text(BrowseStrings.kindPlural(l, kind))),
      body: SpinnerGate(
        loading: session.isLoading,
        // D182 Q2 A: the spinner and "no server" crossfade.
        swap: true,
        spinner: Center(
          child: Semantics(
            label: l.browseSessionLoading,
            child: const StashSpinner(),
          ),
        ),
        builder: (BuildContext context) => StateBlock(
          kind: StateBlockKind.empty,
          icon: Icons.dns_outlined,
          title: l.browseNoServerTitle,
          message: l.browseNoServerBody,
        ),
      ),
    );
  }
}
