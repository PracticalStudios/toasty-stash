import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/connection/connection_tester.dart';
import '../../../data/connection/server_address.dart';
import '../../../data/connection/server_probe.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../setup/setup_messages.dart';
import '../setup/setup_state.dart';
import 'live_check.dart';

/// How a status line reads (landing round 2 `.st`): every state has its
/// own icon and words, never colour alone.
enum StatusTone { ok, busy, neutral, warn, error }

/// A one-tap fix under a status line.
class StatusFix {
  const StatusFix({
    required this.label,
    required this.onPressed,
    this.icon,
    this.semanticLabel,
    this.key,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final String? semanticLabel;
  final Key? key;
}

/// What one status line shows.
class StatusLineData {
  const StatusLineData({
    required this.tone,
    required this.icon,
    required this.title,
    this.body,
    this.extra,
    this.fixes = const <StatusFix>[],
    this.announce = true,
  });

  final StatusTone tone;
  final IconData icon;
  final String title;
  final String? body;

  /// A second detail line (the other-range explanation).
  final String? extra;
  final List<StatusFix> fixes;

  /// TalkBack reads it (a settled answer, never a keystroke's).
  final bool announce;
}

/// The actions the connect screen offers as fixes.
class StatusActions {
  const StatusActions({
    required this.onRetry,
    required this.onFind,
    required this.onWhere,
    required this.onTry,
    required this.onWifi,
    this.onUseHttps,
    this.onProxyHow,
  });

  final VoidCallback onRetry;
  final VoidCallback onFind;
  final VoidCallback onWhere;
  final ValueChanged<String> onTry;
  final VoidCallback onWifi;
  final VoidCallback? onUseHttps;

  /// Opens the "let the app through" note for login-page proxies (D115).
  final VoidCallback? onProxyHow;
}

/// Status line under the address field: icon, words, optional fixes.
class StatusLine extends StatelessWidget {
  const StatusLine({super.key, required this.data});

  final StatusLineData data;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final Color iconColor = switch (data.tone) {
      StatusTone.ok || StatusTone.busy => p.action,
      StatusTone.neutral => p.textTertiary,
      StatusTone.warn => p.textPrimary,
      StatusTone.error => p.dangerInk,
    };
    final Widget icon = data.tone == StatusTone.busy
        ? const StashSpinner(size: StashTokens.iconSm, strokeWidth: 2)
        : Icon(data.icon, size: StashTokens.iconMd, color: iconColor);
    const double indent = StashTokens.iconMd + StashTokens.space3;
    // APPU-7: above a Try again button the words do not say it again.
    final bool retry = data.fixes.any(
      (StatusFix f) => f.label == AppLocalizations.of(context).connectionActionRetry,
    );
    String said(String line) => retry
        ? line.replaceFirst(
            ' ${AppLocalizations.of(context).connectionActionRetry}.',
            '',
          )
        : line;
    return Semantics(
      container: true,
      liveRegion: data.announce,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: StashTokens.iconMd,
                height: StashTokens.iconMd,
                child: Center(child: ExcludeSemantics(child: icon)),
              ),
              const SizedBox(width: StashTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      said(data.title),
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: data.tone == StatusTone.error
                            ? p.dangerInk
                            : p.textPrimary,
                      ),
                    ),
                    for (final String? line in <String?>[data.body, data.extra])
                      if (line != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: StashTokens.space1 / 2,
                          ),
                          child: Text(
                            said(line),
                            style: text.bodyMedium?.copyWith(
                              color: p.textMuted,
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ),
          if (data.fixes.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: indent,
                top: StashTokens.space3,
              ),
              child: Wrap(
                spacing: StashTokens.space2,
                runSpacing: StashTokens.space2,
                children: <Widget>[
                  for (final StatusFix f in data.fixes)
                    StashButton(
                      key: f.key,
                      label: f.label,
                      icon: f.icon,
                      semanticLabel: f.semanticLabel,
                      size: StashButtonSize.small,
                      onPressed: f.onPressed,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String _using(AppLocalizations l, LiveFound f) {
  final String address = f.found.address.display;
  final String? dropped = f.clean.droppedPath;
  if (dropped == null) return l.landingStatusUsing(address);
  final String shown = dropped.length > 28
      ? '${dropped.substring(0, 26)}…'
      : dropped;
  return l.landingStatusUsingDropped(address, shown);
}

List<StatusFix> _nothingFixes(
  AppLocalizations l,
  StatusActions a,
  String? suggestion,
) => <StatusFix>[
  if (suggestion != null)
    StatusFix(
      key: const ValueKey<String>('landing-fix-try'),
      label: l.landingFixTry(suggestion),
      semanticLabel: l.landingFixTrySemantic(suggestion),
      onPressed: () => a.onTry(suggestion),
    ),
  StatusFix(
    key: const ValueKey<String>('landing-fix-find'),
    label: l.landingFixFind,
    semanticLabel: l.landingFixFindSemantic,
    icon: Icons.radar_rounded,
    onPressed: a.onFind,
  ),
  StatusFix(
    key: const ValueKey<String>('landing-fix-retry'),
    label: l.connectionActionRetry,
    icon: Icons.refresh_rounded,
    onPressed: a.onRetry,
  ),
];

List<StatusFix> _offWifiFixes(AppLocalizations l, StatusActions a) =>
    <StatusFix>[
      StatusFix(
        key: const ValueKey<String>('landing-fix-wifi'),
        label: l.landingFixWifi,
        icon: Icons.wifi_rounded,
        onPressed: a.onWifi,
      ),
      StatusFix(
        key: const ValueKey<String>('landing-fix-retry'),
        label: l.connectionActionRetry,
        icon: Icons.refresh_rounded,
        onPressed: a.onRetry,
      ),
    ];

List<StatusFix> _notStashFixes(AppLocalizations l, StatusActions a) =>
    <StatusFix>[
      StatusFix(
        key: const ValueKey<String>('landing-fix-find'),
        label: l.landingFindOnNetwork,
        icon: Icons.radar_rounded,
        onPressed: a.onFind,
      ),
      StatusFix(
        key: const ValueKey<String>('landing-fix-where'),
        label: l.landingWhereToFind,
        onPressed: a.onWhere,
      ),
    ];

String? _subnetLine(AppLocalizations l, String? suggestion) {
  if (suggestion == null) return null;
  final Match? m = RegExp(r'^(\d+\.\d+\.\d+\.)').firstMatch(suggestion);
  return m == null ? null : l.landingStatusNothingSubnet(m[1]!);
}

/// The status line for the live check's [s].
StatusLineData statusForLive(
  AppLocalizations l,
  LiveStatus s,
  StatusActions a,
) => switch (s) {
  LiveHelp() => StatusLineData(
    tone: StatusTone.neutral,
    icon: Icons.info_outline_rounded,
    title: l.landingStatusHelpLine,
    body: l.landingStatusHelpBody,
    announce: false,
  ),
  LiveReady(:final clean) => StatusLineData(
    tone: StatusTone.neutral,
    icon: Icons.info_outline_rounded,
    title: l.landingStatusReadyLine(clean.host),
    body: clean.portMissing && clean.schemeMissing
        ? l.landingStatusReadyBoth
        : clean.portMissing
        ? l.landingStatusReadyPort
        : clean.schemeMissing
        ? l.landingStatusReadyScheme
        : l.landingStatusReadyExact,
    announce: false,
  ),
  LiveSearching(:final clean) => StatusLineData(
    tone: StatusTone.busy,
    icon: Icons.search_rounded,
    title: l.landingStatusSearchingLine,
    body: l.landingStatusSearchingBody(clean.host, '${clean.port ?? 9999}'),
    announce: false,
  ),
  LiveRejected(:final problem) => StatusLineData(
    tone: StatusTone.warn,
    icon: Icons.warning_amber_rounded,
    title: cleanProblemText(l, problem),
  ),
  LiveWarning(:final clean) => StatusLineData(
    tone: StatusTone.warn,
    icon: Icons.warning_amber_rounded,
    title: cleanWarningText(l, clean.warning!),
  ),
  final LiveFound f => _found(l, f),
  // D246 Q2: a redirect to https, or no Stash at the root, named before
  // Connect too; Connect then offers the fix.
  LiveNotStash(
    outcome: ProbeNotStash(
      result: ConnectionSslRequired(redirectTo: final ServerAddress target),
    ),
  ) =>
    StatusLineData(
      tone: StatusTone.warn,
      icon: Icons.https_outlined,
      title: l.setupRedirectsHttpsTitle,
      body: l.setupRedirectsHttpsBody(target.display),
    ),
  LiveNotStash(
    outcome: ProbeNotStash(
      result: ConnectionError(failure: StashNotFoundAtRootFailure()),
    ),
    router: false,
  ) =>
    StatusLineData(
      tone: StatusTone.warn,
      icon: Icons.warning_amber_rounded,
      title: l.connectionErrorNotStash,
      body: l.setupStashNotFoundFolder,
    ),
  LiveNotStash(:final clean, :final router) => StatusLineData(
    tone: StatusTone.warn,
    icon: Icons.warning_amber_rounded,
    title: l.landingStatusNotStashLine,
    body: router
        ? l.landingStatusNotStashRouter(clean.host)
        : l.landingStatusNotStashPort,
    fixes: _notStashFixes(l, a),
  ),
  LiveNothing(:final clean, :final suggestion) => StatusLineData(
    tone: StatusTone.warn,
    icon: Icons.wifi_off_rounded,
    title: l.landingStatusNothingLine(clean.host),
    body: l.landingStatusNothingBody,
    extra: _subnetLine(l, suggestion),
    fixes: _nothingFixes(l, a, suggestion),
  ),
  LiveOffNetwork() => StatusLineData(
    tone: StatusTone.warn,
    icon: Icons.signal_cellular_alt_rounded,
    title: l.landingStatusOffWifiLine,
    body: l.landingStatusOffWifiBody,
    fixes: _offWifiFixes(l, a),
  ),
};

StatusLineData _found(AppLocalizations l, LiveFound f) {
  final ProbeFound found = f.found;
  final String? v = found.version;
  return switch (found.result) {
    ConnectionError(failure: final ProxyFailure proxy) => StatusLineData(
      tone: StatusTone.warn,
      icon: Icons.shield_outlined,
      title: l.landingStatusProxyLine,
      body: proxyFailureText(l, proxy),
    ),
    ConnectionError(failure: final StashBlockedFailure f) => StatusLineData(
      tone: StatusTone.warn,
      icon: Icons.warning_amber_rounded,
      title: stashBlockedTitle(l, f),
      body: stashBlockedText(l, f),
    ),
    ConnectionAuthRequired() => StatusLineData(
      tone: StatusTone.ok,
      icon: Icons.lock_outline_rounded,
      title: l.landingStatusLockedLine,
      body: _using(l, f),
    ),
    ConnectionSelfSignedCertRequired() => StatusLineData(
      tone: StatusTone.ok,
      icon: Icons.verified_user_outlined,
      title: l.landingStatusOwnCertLine,
      body: l.landingStatusOwnCertBody,
    ),
    ConnectionUnsupportedVersion(:final serverVersion) =>
      StatusLineData(
        tone: StatusTone.error,
        icon: Icons.error_outline_rounded,
        title: v == null || v.trim().isEmpty
            ? l.landingStatusFoundPlainLine
            : l.landingStatusFoundLine(v),
        body: unreadableVersionText(l, serverVersion),
      ),
    _ => StatusLineData(
      tone: StatusTone.ok,
      icon: Icons.check_rounded,
      title: v == null || v.trim().isEmpty
          ? l.landingStatusFoundPlainLine
          : l.landingStatusFoundLine(v),
      body: _using(l, f),
    ),
  };
}

/// The status line for a problem the Connect check reported.
StatusLineData statusForProblem(
  AppLocalizations l,
  SetupProblem p,
  StatusActions a,
) => switch (p) {
  NothingAnsweredProblem(offLocalNetwork: true) => StatusLineData(
    tone: StatusTone.warn,
    icon: Icons.signal_cellular_alt_rounded,
    title: l.landingStatusOffWifiLine,
    body: l.landingStatusOffWifiBody,
    fixes: _offWifiFixes(l, a),
  ),
  NothingAnsweredProblem(:final host, :final suggestion) => StatusLineData(
    tone: StatusTone.warn,
    icon: Icons.wifi_off_rounded,
    title: l.landingStatusNothingLine(host),
    body: setupProblemText(l, p),
    extra: _subnetLine(l, suggestion),
    fixes: _nothingFixes(l, a, suggestion),
  ),
  NotStashProblem(:final router, :final noStashAtRoot) => StatusLineData(
    tone: StatusTone.warn,
    icon: Icons.warning_amber_rounded,
    // D246 Q2 A: the folder case (404 at a root address, not a router)
    // uses the approved headline; the router text keeps the old one.
    title: noStashAtRoot && !router
        ? l.connectionErrorNotStash
        : l.landingStatusNotStashLine,
    body: setupProblemText(l, p),
    // D246 Q2: the fix is the folder in the address; Try again only.
    fixes: noStashAtRoot && !router
        ? const <StatusFix>[]
        : _notStashFixes(l, a),
  ),
  ConnectionProblem(failure: StashNotFoundAtRootFailure()) => StatusLineData(
    tone: StatusTone.error,
    icon: Icons.error_outline_rounded,
    title: l.connectionErrorNotStash,
    body: l.setupStashNotFoundFolder,
  ),
  ConnectionProblem(failure: final StashBlockedFailure f) => StatusLineData(
    tone: StatusTone.error,
    icon: Icons.error_outline_rounded,
    title: stashBlockedTitle(l, f),
    body: stashBlockedText(l, f),
  ),
  CleanAddressProblem() => StatusLineData(
    tone: StatusTone.warn,
    icon: Icons.warning_amber_rounded,
    title: setupProblemText(l, p),
  ),
  ProxyProblem(:final failure) => StatusLineData(
    tone: StatusTone.error,
    icon: Icons.shield_outlined,
    title: l.landingStatusProxyLine,
    body: setupProblemText(l, p),
    fixes: <StatusFix>[
      if (a.onProxyHow != null &&
          (failure.kind == ProxyRefusal.loginPage ||
              failure.kind == ProxyRefusal.blocked))
        StatusFix(
          key: const ValueKey<String>('proxy-how'),
          label: l.proxyHowLink,
          icon: Icons.help_outline_rounded,
          onPressed: a.onProxyHow!,
        ),
    ],
  ),
  SslRequiredProblem(:final redirectTo) => StatusLineData(
    tone: StatusTone.error,
    icon: Icons.https_outlined,
    title: setupProblemText(l, p),
    body: redirectTo == null
        ? null
        : l.setupRedirectsHttpsBody(redirectTo.display),
    fixes: <StatusFix>[
      if (a.onUseHttps != null)
        StatusFix(
          key: const ValueKey<String>('setup-use-https'),
          label: l.connectionActionUseHttps,
          icon: Icons.https_outlined,
          onPressed: a.onUseHttps!,
        ),
    ],
  ),
  _ => StatusLineData(
    tone: StatusTone.error,
    icon: Icons.error_outline_rounded,
    title: setupProblemText(l, p),
  ),
};

/// `192.168.1.20:9999` for a status line or row.
String shortAddress(ServerAddress a) =>
    a.display.replaceFirst(RegExp(r'^https?://'), '');

/// D157 Q1 A: on the minimal page ready, searching and found answers are
/// one line; warnings keep their title and one reason, trimmed like a
/// failed Connect (Q2 Y). The empty-field help is a plain muted line drawn
/// by the page itself, not a status line.
StatusLineData minimalStatusForLive(
  AppLocalizations l,
  LiveStatus s,
  StatusActions a,
) {
  final StatusLineData full = statusForLive(l, s, a);
  switch (s) {
    case LiveReady():
      return StatusLineData(
        tone: full.tone,
        icon: full.icon,
        title: full.title,
        announce: false,
      );
    case LiveSearching():
      // "Trying 192.168.1.20 on port 9999" says both what and where.
      return StatusLineData(
        tone: full.tone,
        icon: full.icon,
        title: full.body ?? full.title,
        announce: false,
      );
    case final LiveFound f
        when f.found.result is! ConnectionUnsupportedVersion &&
            f.found.result is! ConnectionSelfSignedCertRequired:
      // Keeps the path-cleaning note ("…, ignored /scenes…") when a path
      // was dropped, so the user still sees what was cleaned.
      final String address = f.clean.droppedPath == null
          ? shortAddress(f.found.address)
          : _using(l, f);
      return StatusLineData(
        tone: full.tone,
        icon: full.icon,
        title: '${full.title} · $address',
      );
    case LiveNothing(:final suggestion):
      return _calm(l, full, a, subnetFrom: suggestion);
    case LiveNotStash():
      return _calm(l, full, a, retry: false);
    default:
      return full;
  }
}

/// D157 Q2 Y: a failed Connect gives one calm answer: the same icon and
/// headline, one reason (the other-range sentence replaces the generic one
/// when it applies), the one fix that matches plus Try again, and no red.
/// Every other fix is in More options.
StatusLineData minimalStatusForProblem(
  AppLocalizations l,
  SetupProblem problem,
  StatusActions actions,
) {
  final StatusLineData full = statusForProblem(l, problem, actions);
  final StatusLineData calm = _calm(
    l,
    full,
    actions,
    subnetFrom: problem is NothingAnsweredProblem && !problem.offLocalNetwork
        ? problem.suggestion
        : null,
    // A malformed or empty address needs typing, not another try.
    retry: problem is! CleanAddressProblem,
  );
  // D246 Q3 A: the one line saying where the address's sign-in went
  // (owner approved under D157 Q2).
  if (problem case ProxyProblem(movedSignIn: _?)) {
    return StatusLineData(
      tone: calm.tone,
      icon: calm.icon,
      title: calm.title,
      body: calm.body,
      extra: l.proxySignInMovedFromAddress,
      fixes: calm.fixes,
      announce: calm.announce,
    );
  }
  return calm;
}

StatusLineData _calm(
  AppLocalizations l,
  StatusLineData full,
  StatusActions a, {
  String? subnetFrom,
  bool retry = true,
}) {
  const ValueKey<String> retryKey = ValueKey<String>('landing-fix-retry');
  final StatusFix? fix = full.fixes
      .where(
        (StatusFix f) =>
            f.key != retryKey &&
            f.key != const ValueKey<String>('landing-fix-where'),
      )
      .firstOrNull;
  final Match? subnet = subnetFrom == null
      ? null
      : RegExp(r'^(\d+\.\d+\.\d+\.)').firstMatch(subnetFrom);
  return StatusLineData(
    tone: full.tone == StatusTone.error ? StatusTone.warn : full.tone,
    icon: full.icon,
    title: full.title,
    body: subnet != null ? l.landingMinimalSubnet(subnet[1]!) : full.body,
    fixes: <StatusFix>[
      ?fix,
      if (retry)
        StatusFix(
          key: retryKey,
          label: l.connectionActionRetry,
          icon: Icons.refresh_rounded,
          onPressed: a.onRetry,
        ),
    ],
    announce: full.announce,
  );
}
