import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/connection/tls_trust.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// A self-signed certificate's facts (A5): the warning, the server, the
/// SHA-256 fingerprint (selectable, to compare with the server's), subject,
/// issuer and validity.
class CertificateDetails extends StatelessWidget {
  const CertificateDetails({super.key, required this.certificate});

  final CertificateInfo certificate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final DateFormat dates = DateFormat.yMMMd(l.localeName);
    final DateTime? from = certificate.validFrom;
    final DateTime? until = certificate.validUntil;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          color: theme.colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(StashTokens.space4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.warning_amber_outlined,
                  color: theme.colorScheme.onErrorContainer,
                ),
                const SizedBox(width: StashTokens.space3),
                Expanded(
                  child: Text(
                    l.trustWarning,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: StashTokens.space4),
        _Fact(
          label: l.trustServerLabel,
          value: '${certificate.host}:${certificate.port}',
        ),
        _Fact(
          key: const ValueKey<String>('trust-fingerprint'),
          label: l.trustFingerprintLabel,
          value: certificate.sha256Fingerprint,
          selectable: true,
        ),
        if (certificate.subject.isNotEmpty)
          _Fact(label: l.trustSubjectLabel, value: certificate.subject),
        if (certificate.issuer.isNotEmpty)
          _Fact(label: l.trustIssuerLabel, value: certificate.issuer),
        if (from != null && until != null)
          _Fact(
            label: l.trustValidityLabel,
            value: l.trustValidityRange(
              dates.format(from),
              dates.format(until),
            ),
            spoken: l.spokenRange(
              dates.format(from),
              dates.format(until),
            ),
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    super.key,
    required this.label,
    required this.value,
    this.selectable = false,
    this.spoken,
  });

  final String label;
  final String value;

  /// What a screen reader says for [value] when it differs (D240).
  final String? spoken;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: StashTokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: text.labelMedium),
          const SizedBox(height: StashTokens.space1),
          if (selectable)
            SelectableText(value, style: text.bodyMedium)
          else if (spoken != null)
            Spoken(label: spoken!, child: Text(value, style: text.bodyMedium))
          else
            Text(value, style: text.bodyMedium),
        ],
      ),
    );
  }
}
