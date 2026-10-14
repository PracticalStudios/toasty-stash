import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/connection/tls_trust.dart';
import '../../../l10n/app_localizations.dart';
import 'certificate_details.dart';
import 'setup_step_page.dart';

/// The automatic check, with progress. Back cancels it.
class SetupCheckingStep extends StatelessWidget {
  const SetupCheckingStep({super.key, required this.address});

  final String address;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return SetupStepPage(
      key: const ValueKey<String>('setup-checking'),
      icon: Icons.wifi_tethering_rounded,
      title: l.setupCheckingTitle,
      help: l.setupCheckingHelp(address),
      children: <Widget>[
        Semantics(
          label: l.connectionTesting,
          child: const LinearProgressIndicator(),
        ),
      ],
    );
  }
}

/// Plain `http://` to a host outside the local network (E12): shown only
/// then, with the warning, the explicit opt-in, and the way to https.
class SetupUnencryptedStep extends StatelessWidget {
  const SetupUnencryptedStep({
    super.key,
    required this.allowed,
    required this.onAllowedChanged,
    required this.onNext,
    required this.onUseHttps,
    required this.focusNode,
    this.problem,
  });

  final bool allowed;
  final ValueChanged<bool> onAllowedChanged;
  final VoidCallback onNext;
  final VoidCallback onUseHttps;
  final FocusNode focusNode;
  final String? problem;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return SetupStepPage(
      icon: Icons.no_encryption_gmailerrorred_outlined,
      title: l.setupUnencryptedTitle,
      help: l.connectionUnencryptedPublicWarning,
      problem: problem,
      primaryLabel: l.setupNext,
      primaryKey: const ValueKey<String>('setup-next'),
      onPrimary: onNext,
      secondaryLabel: l.setupUseHttps,
      secondaryKey: const ValueKey<String>('setup-use-https'),
      onSecondary: onUseHttps,
      enterFocusNode: focusNode,
      children: <Widget>[
        SetupWarningLine(
          key: const ValueKey<String>('connection-unencrypted-warning'),
          icon: Icons.no_encryption_gmailerrorred_outlined,
          text: allowed
              ? l.connectionUnencryptedAllowedWarning
              : l.connectionUnencryptedPublicWarning,
        ),
        CheckboxListTile(
          key: const ValueKey<String>('connection-allow-unencrypted'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: allowed,
          onChanged: (bool? v) => onAllowedChanged(v ?? false),
          title: Text(l.connectionAllowUnencrypted),
        ),
      ],
    );
  }
}

/// Self-signed certificate (A5, D51.1): in plain words under the address
/// summary, the fingerprint and the other facts under "Details"; trust it
/// for this server only (same pinning as before), or not now.
class SetupCertificateStep extends StatelessWidget {
  const SetupCertificateStep({
    super.key,
    required this.certificate,
    required this.onTrust,
    required this.onDecline,
    required this.focusNode,
    this.summary,
  });

  final CertificateInfo certificate;
  final VoidCallback onTrust;
  final VoidCallback onDecline;
  final FocusNode focusNode;

  /// The address, collapsed, with "Change".
  final Widget? summary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return SetupStepPage(
      icon: summary == null ? Icons.verified_user_outlined : null,
      leading: summary,
      title: l.landingTrustTitle,
      help: l.landingTrustBody,
      primaryLabel: l.landingTrustAccept,
      primaryKey: const ValueKey<String>('trust-accept'),
      onPrimary: onTrust,
      secondaryLabel: l.landingTrustNotNow,
      secondaryKey: const ValueKey<String>('trust-cancel'),
      onSecondary: onDecline,
      enterFocusNode: focusNode,
      children: <Widget>[
        Material(
          color: p.surface,
          borderRadius: BorderRadius.circular(StashTokens.space3),
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            key: const ValueKey<String>('trust-details'),
            title: Text(l.landingTrustDetails),
            subtitle: Text(
              '${certificate.host} · SHA-256',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: p.textMuted),
            ),
            shape: const Border(),
            collapsedShape: const Border(),
            childrenPadding: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              0,
              StashTokens.space4,
              StashTokens.space4,
            ),
            children: <Widget>[CertificateDetails(certificate: certificate)],
          ),
        ),
      ],
    );
  }
}
