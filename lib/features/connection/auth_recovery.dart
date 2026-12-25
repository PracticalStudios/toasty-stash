import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/session/session_providers.dart';
import '../../core/result.dart';
import '../../data/connection/stash_server.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/ui.dart';
import 'connection_routes.dart';
import 'setup/setup_messages.dart';

/// Contextual sign-in recovery (FEATURE-PARITY A11, engineering item E13):
/// when the server rejects the saved key mid-session, every place that
/// shows the failure offers one action — open the edit-server screen for
/// the active server — instead of a plain "Retry".
///
/// Pieces, for any screen:
/// * [isAuthRecoveryFailure] — whether a failure needs this recovery;
/// * [AuthRecoveryBlock] — the full state block with that action;
/// * [authRecoveryProvider] — the app-wide "sign in again" state the shell
///   shows as a banner; screens report into it with
///   [AuthRecoveryController.report];
/// * [openEditActiveServer] — the action itself.

/// True for failures that new credentials can fix: the key was rejected
/// (401) or lacks permission (403), a reverse proxy in front of the
/// server refused (D115: its settings are in the same edit flow), or the
/// server's certificate changed (D246 Q5 A: the certificate step).
bool isAuthRecoveryFailure(Failure failure) =>
    failure is AuthFailure ||
    failure is ForbiddenFailure ||
    failure is ProxyFailure ||
    failure is CertificateChangedFailure;

/// Opens the edit-server flow for the active server on its credentials
/// step (O-F6), or the server chooser when no server is active. With
/// [proxy] it opens on the address step with Advanced open, where the
/// proxy settings are (D246 Q1 A). With [certificate] it checks the
/// server at once, which shows the certificate step with the new
/// fingerprint (D246 Q5 A); nothing is trusted without the user's tap.
void openEditActiveServer(
  BuildContext context,
  WidgetRef ref, {
  bool proxy = false,
  bool certificate = false,
}) {
  final StashServer? server = ref.read(activeServerProvider);
  context.push(
    server == null
        ? ConnectionRoutes.servers
        : certificate
        ? ConnectionRoutes.reviewCertificate(server.id)
        : ConnectionRoutes.editServer(server.id, signIn: !proxy, proxy: proxy),
  );
}

/// The recovery [failure] needs from the edit flow.
void openRecoveryFor(BuildContext context, WidgetRef ref, Failure failure) =>
    openEditActiveServer(
      context,
      ref,
      proxy: failure is ProxyFailure,
      // A refusal by Stash's network rules is checked again at once too:
      // the check names the fix, or succeeds once it is made.
      certificate:
          failure is CertificateChangedFailure ||
          failure is StashBlockedFailure,
    );

/// Retry for an unread saved sign-in (D223): reads it again (reopening the
/// session when it answers); when it still can't be read, a short toast
/// says so. Returns whether it was read.
Future<bool> retryUnreadSignIn(BuildContext context, WidgetRef ref) async {
  final bool ok = await ref.read(retryCredentialReadProvider)();
  if (!ok && context.mounted) {
    showStashToast(
      context,
      message: AppLocalizations.of(context).credentialsUnreadBanner,
    );
  }
  return ok;
}

/// The active server's sign-in was rejected mid-session; null when fine.
/// Cleared automatically when the user switches servers or saves new
/// credentials (both rebuild this provider).
class AuthRecoveryController extends Notifier<Failure?> {
  @override
  Failure? build() {
    ref.watch(activeServerProvider);
    ref.watch(credentialsRevisionProvider);
    return null;
  }

  /// Records [failure] when it is a sign-in failure; other failures are
  /// ignored. Returns whether it was recorded.
  bool report(Failure failure) {
    if (!isAuthRecoveryFailure(failure)) return false;
    if (state.runtimeType != failure.runtimeType) state = failure;
    return true;
  }

  /// The user dismissed the banner.
  void clear() => state = null;
}

final NotifierProvider<AuthRecoveryController, Failure?> authRecoveryProvider =
    NotifierProvider<AuthRecoveryController, Failure?>(
      AuthRecoveryController.new,
    );

/// Error state block for a sign-in failure: explains that the server
/// rejected the saved sign-in and offers "Edit server". Also reports the
/// failure to [authRecoveryProvider] so the shell banner appears.
class AuthRecoveryBlock extends ConsumerStatefulWidget {
  const AuthRecoveryBlock({
    super.key,
    required this.failure,
    this.compact = false,
  });

  /// An [AuthFailure], [ForbiddenFailure], [ProxyFailure] or
  /// [CertificateChangedFailure].
  final Failure failure;
  final bool compact;

  @override
  ConsumerState<AuthRecoveryBlock> createState() => _AuthRecoveryBlockState();
}

class _AuthRecoveryBlockState extends ConsumerState<AuthRecoveryBlock> {
  /// A Retry of an unread sign-in is running: its button is off.
  bool _retrying = false;

  Future<void> _retry() async {
    setState(() => _retrying = true);
    await retryUnreadSignIn(context, ref);
    if (mounted) setState(() => _retrying = false);
  }

  @override
  void initState() {
    super.initState();
    _report();
  }

  @override
  void didUpdateWidget(AuthRecoveryBlock old) {
    super.didUpdateWidget(old);
    if (old.failure != widget.failure) _report();
  }

  // Provider state may not change during build; report after the frame.
  void _report() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) ref.read(authRecoveryProvider.notifier).report(widget.failure);
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    // D246 Q5 A: a changed certificate is the real cause even when the
    // saved sign-in was not read (D223): nothing was sent past the
    // handshake.
    if (widget.failure is CertificateChangedFailure) {
      return KeyedSubtree(
        key: const ValueKey<String>('certificate-changed-block'),
        child: StateBlock(
          kind: StateBlockKind.error,
          icon: Icons.gpp_maybe_outlined,
          title: l.certificateChangedTitle,
          message: l.certificateChangedBody,
          actionLabel: l.certificateChangedAction,
          actionIcon: Icons.verified_user_outlined,
          onAction: () => openRecoveryFor(context, ref, widget.failure),
          compact: widget.compact,
        ),
      );
    }
    final Failure failure = widget.failure;
    if (failure is StashBlockedFailure) {
      return KeyedSubtree(
        key: const ValueKey<String>('stash-blocked-block'),
        child: StateBlock(
          kind: StateBlockKind.error,
          icon: Icons.gpp_maybe_outlined,
          title: stashBlockedTitle(l, failure),
          message: stashBlockedText(l, failure),
          actionLabel: l.authRecoveryAction,
          actionIcon: Icons.key_rounded,
          onAction: () => openRecoveryFor(context, ref, failure),
          compact: widget.compact,
        ),
      );
    }
    if (ref.watch(credentialsUnreadProvider)) {
      return _unreadBlock(context, l);
    }
    final bool forbidden = widget.failure is ForbiddenFailure;
    final bool proxy = widget.failure is ProxyFailure;
    return KeyedSubtree(
      key: const ValueKey<String>('auth-recovery-block'),
      child: StateBlock(
        kind: StateBlockKind.error,
        icon: proxy ? Icons.shield_outlined : Icons.lock_outline_rounded,
        title: proxy
            ? l.authRecoveryProxyTitle
            : forbidden
            ? l.authRecoveryForbiddenTitle
            : l.authRecoveryTitle,
        message: proxy
            ? l.authRecoveryProxyBody
            : forbidden
            ? l.authRecoveryForbiddenBody
            : l.authRecoveryBody,
        actionLabel: l.authRecoveryAction,
        actionIcon: Icons.key_rounded,
        onAction: () => openEditActiveServer(context, ref, proxy: proxy),
        compact: widget.compact,
      ),
    );
  }

  // D223: the sign-in was never read, so it was not rejected. Retry re-reads;
  // "Edit server" stays reachable, second.
  Widget _unreadBlock(BuildContext context, AppLocalizations l) {
    return KeyedSubtree(
      key: const ValueKey<String>('credentials-unread-block'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          StateBlock(
            kind: StateBlockKind.error,
            icon: Icons.lock_outline_rounded,
            title: l.credentialsUnreadTitle,
            message: l.credentialsUnreadBody,
            actionLabel: l.credentialsUnreadRetry,
            onAction: _retrying ? null : _retry,
            compact: widget.compact,
          ),
          StashButton(
            label: l.authRecoveryAction,
            onPressed: () => openEditActiveServer(context, ref),
            size: StashButtonSize.small,
            variant: StashButtonVariant.text,
          ),
        ],
      ),
    );
  }
}
