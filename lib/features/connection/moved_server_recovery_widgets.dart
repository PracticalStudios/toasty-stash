import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/tokens.dart';
import '../../data/connection/network_scanner.dart';
import '../../data/connection/stash_server.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/ui.dart';
import '../browse/ui/browse_sheet.dart';
import 'landing/status_line.dart' show shortAddress;
import 'moved_server_recovery.dart';

/// The quiet moved-server line (`Your Stash may have moved · Check`,
/// or `N Stash servers answered · Check`), in the "Learning paused ·
/// Resume" quiet-line style. Nothing when no Stash answered elsewhere.
/// Shown on Home under the header; the Home root also keeps
/// [movedServerRecoveryProvider] alive while signed in (a lazy Riverpod
/// notifier would otherwise never start its connectivity listener).
///
/// Check itself sends nothing: it opens the "Find my server" window,
/// which names the address first (one candidate: the address and a "Check
/// with your saved sign-in" button; several: the list). The saved key
/// goes only on the next tap, to the one address it names.
class MovedServerOfferLine extends ConsumerWidget {
  const MovedServerOfferLine({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  static const Key lineKey = ValueKey<String>('moved-recover-line');
  static const Key checkKey = ValueKey<String>('moved-recover-check');
  static const Key dismissKey = ValueKey<String>('moved-recover-dismiss');

  /// "Check with your saved sign-in" in the window (one candidate): the
  /// tap that sends the key, after the address is on screen.
  static const Key checkNowKey = ValueKey<String>('moved-recover-check-now');

  /// "Use new address" in the window (it moves the saved server).
  static const Key switchKey = ValueKey<String>('moved-recover-switch');

  /// "Not my Stash" in the window.
  static const Key notMineKey = ValueKey<String>('moved-recover-not-mine');

  /// One row of the list when several Stash servers answered.
  static const String candidateKeyPrefix = 'moved-recover-candidate-';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MovedServerOffer? offer = ref.watch(
      movedServerRecoveryProvider.select(
        (MovedServerRecoveryState s) => s.offer,
      ),
    );
    if (offer == null) return const SizedBox.shrink();
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final MovedServerRecovery notifier = ref.read(
      movedServerRecoveryProvider.notifier,
    );
    final int n = offer.candidates.length;
    return Padding(
      key: lineKey,
      padding: padding,
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Row(
          children: <Widget>[
            Icon(
              Icons.radar_rounded,
              size: StashTokens.iconSm,
              color: p.textMuted,
            ),
            const SizedBox(width: StashTokens.space2),
            Expanded(
              child: Text(
                n == 1 ? l.movedRecoverMaybe : l.movedRecoverMany(n),
                style: t.bodySmall?.copyWith(color: p.textMuted),
              ),
            ),
            TextButton(
              key: checkKey,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: StashTokens.space2,
                ),
                foregroundColor: p.accentText,
              ),
              onPressed: () {
                // The tap only opens the window, which names the address
                // first. Nothing is sent here, with one candidate or
                // several (P1-1): the key goes with the next tap, on the
                // address or its "Check with your saved sign-in" button.
                unawaited(
                  showBrowseSheet<void>(
                    context,
                    title: l.serversFind,
                    body: (BuildContext _) => const MovedServerCheckPanel(),
                  ).then((_) => notifier.windowClosed()),
                );
              },
              child: Text(l.movedRecoverCheck),
            ),
            StashIconButton(
              key: dismissKey,
              icon: Icons.close_rounded,
              semanticLabel: MaterialLocalizations.of(context)
                  .closeButtonTooltip,
              onPressed: notifier.dismiss,
            ),
          ],
        ),
      ),
    );
  }
}

/// The "Find my server" window body behind Check: the candidate list
/// (several answered), "Checking <address> with your saved sign-in…",
/// then either the same-Stash card (Use new address / Not my Stash) or
/// "That isn't your Stash". Everything here reads
/// [movedServerRecoveryProvider]; only [MovedServerRecovery.check] ever
/// sends the key.
class MovedServerCheckPanel extends ConsumerWidget {
  const MovedServerCheckPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MovedServerRecoveryState s = ref.watch(movedServerRecoveryProvider);
    final MovedServerOffer? offer = s.offer;
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final MovedServerRecovery notifier = ref.read(
      movedServerRecoveryProvider.notifier,
    );
    if (offer == null) {
      // Switched, dismissed or every address ruled out: nothing left.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Navigator.of(context).maybePop();
      });
      return const SizedBox.shrink();
    }
    final ScanHit? target = s.target;
    switch (s.phase) {
      case MovedCheckPhase.checking:
        return Row(
          children: <Widget>[
            const StashSpinner(),
            const SizedBox(width: StashTokens.space3),
            Expanded(
              child: Text(
                l.movedRecoverChecking(shortAddress(target!.address)),
                style: text.bodyMedium?.copyWith(color: p.textMuted),
              ),
            ),
          ],
        );
      case MovedCheckPhase.verified:
        return _verifiedCard(context, ref, l, offer.server, target!);
      case MovedCheckPhase.failed:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l.startMovedAtPlain(shortAddress(target!.address)),
              style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: StashTokens.space1),
            Text(
              l.movedRecoverNotYours,
              style: text.bodyMedium?.copyWith(color: p.dangerInk),
            ),
            const SizedBox(height: StashTokens.space4),
            Align(
              alignment: Alignment.centerLeft,
              child: StashButton(
                key: MovedServerOfferLine.notMineKey,
                label: l.startNotMine,
                onPressed: notifier.rejectTarget,
              ),
            ),
          ],
        );
      case MovedCheckPhase.idle:
        if (offer.candidates.length == 1) {
          // One candidate: the window names the address and waits. The
          // key goes only on the tap of this button (P1-1).
          final ScanHit only = offer.hit;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l.startMovedAtPlain(shortAddress(only.address)),
                style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: StashTokens.space1),
              Text(
                l.movedRecoverOneNote,
                style: text.bodyMedium?.copyWith(color: p.textMuted),
              ),
              const SizedBox(height: StashTokens.space4),
              Align(
                alignment: Alignment.centerLeft,
                child: StashButton(
                  key: MovedServerOfferLine.checkNowKey,
                  label: l.movedRecoverCheckSignIn,
                  variant: StashButtonVariant.filled,
                  onPressed: () => unawaited(notifier.check(only)),
                ),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l.movedRecoverPick,
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
            const SizedBox(height: StashTokens.space2),
            for (final ScanHit h in offer.candidates)
              ListTile(
                key: ValueKey<String>(
                  '${MovedServerOfferLine.candidateKeyPrefix}${h.address.canonical}',
                ),
                contentPadding: EdgeInsets.zero,
                minTileHeight: 48,
                leading: Icon(Icons.radar_rounded, color: p.textMuted),
                title: Text(l.startMovedAtPlain(shortAddress(h.address))),
                onTap: () => unawaited(notifier.check(h)),
              ),
          ],
        );
    }
  }

  Widget _verifiedCard(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    StashServer saved,
    ScanHit hit,
  ) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final MovedServerRecovery notifier = ref.read(
      movedServerRecoveryProvider.notifier,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(Icons.check_rounded, color: p.action),
            const SizedBox(width: StashTokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l.startMovedAtPlain(shortAddress(hit.address)),
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    l.startMovedExplain(shortAddress(saved.address)),
                    style: text.bodyMedium?.copyWith(color: p.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: StashTokens.space4),
        Wrap(
          spacing: StashTokens.space2,
          runSpacing: StashTokens.space2,
          children: <Widget>[
            StashButton(
              key: MovedServerOfferLine.switchKey,
              label: l.startUseNewAddress,
              variant: StashButtonVariant.filled,
              onPressed: () => unawaited(notifier.useNewAddress()),
            ),
            StashButton(
              key: MovedServerOfferLine.notMineKey,
              label: l.startNotMine,
              onPressed: notifier.rejectTarget,
            ),
          ],
        ),
      ],
    );
  }
}
