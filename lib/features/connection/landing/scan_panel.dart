import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/connection/local_network.dart';
import '../../../data/connection/network_scanner.dart';
import '../../../data/connection/server_address.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_sheet.dart';
import 'landing_services.dart';
import 'status_line.dart' show shortAddress;

/// The words for one scan hit ("Stash v0.31.1 · open").
String scanHitDetail(AppLocalizations l, ScanHit h) {
  if (h.locked) return l.scanLocked;
  if (h.ownCertificate) return l.scanOwnCert;
  final String? v = h.version;
  return v == null ? l.scanOpenPlain : l.scanOpen(v);
}

/// "Find on my network" (D51.1, D85.4): runs the /24 scan on ports 9999,
/// 9998 and 7777 (plus [extraPort] from "Try another port") and lists
/// each Stash as a tappable card the moment it is found. The scan stops
/// when the panel closes. The scan is keyless (D106.3): no saved key is
/// ever handed to it.
class ScanPanel extends StatefulWidget {
  const ScanPanel({
    super.key,
    required this.services,
    required this.net,
    required this.onPick,
    this.trustedCertSha256,
    this.savedAddress,
    this.onFound,
    this.emptyMessage,
    this.onWhere,
    this.compact = false,
    this.onNote,
  });

  final LandingServices services;
  final LocalNetworkInfo net;
  final ValueChanged<ScanHit> onPick;

  /// The saved server's pinned certificate, if any: an https hit is
  /// only recognised through it (or the system trust).
  final String? trustedCertSha256;

  /// The saved server being looked for; a 100.x address adds the
  /// Tailscale hint when nothing is found on the LAN.
  final ServerAddress? savedAddress;

  /// Each hit as it comes in.
  final ValueChanged<ScanHit>? onFound;

  /// A finished scan that found nothing shows this single quiet line
  /// instead of the summary and help (D59.14, Settings > Servers).
  final String? emptyMessage;

  /// "Where's my address?" help under a finished scan (first run).
  final VoidCallback? onWhere;

  /// D157: the automatic page scan shows only its looking line and hits.
  /// Full controls and progress remain in the user-started scan sheet.
  final bool compact;
  final ValueChanged<String?>? onNote;

  @override
  State<ScanPanel> createState() => _ScanPanelState();
}

class _ScanPanelState extends State<ScanPanel> {
  StreamSubscription<ScanProgress>? _sub;
  ScanProgress? _progress;
  List<int> _ports = NetworkScanner.defaultPorts;

  bool _customOpen = false;
  int? _extraPort;
  String? _portError;
  late final TextEditingController _portCtl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    _portCtl.dispose();
    super.dispose();
  }

  void _start() {
    final String? prefix = widget.net.prefix;
    unawaited(_sub?.cancel());
    _sub = null;
    if (!canScanOn(widget.net) || prefix == null) return;
    setState(() {
      _progress = null;
      _ports = <int>[
        ...NetworkScanner.defaultPorts,
        if (_extraPort case final int custom) custom,
      ];
    });
    _sub = widget.services
        .scanner(
          trustedCertSha256: widget.trustedCertSha256,
          extraPort: _extraPort,
        )
        .scan(prefix, skipHost: widget.net.ipv4)
        .listen((ScanProgress p) {
          if (!mounted) return;
          final int before = _progress?.hits.length ?? 0;
          setState(() => _progress = p);
          final AppLocalizations l = AppLocalizations.of(context);
          widget.onNote?.call(
            p.blocked
                ? l.scanBlocked
                : _showTailscaleHint(p.hits, p.done)
                ? l.scanTailscaleHint
                : null,
          );
          for (final ScanHit h in p.hits.skip(before)) {
            widget.onFound?.call(h);
          }
        });
  }

  void _submitCustomPort() {
    final int? port = int.tryParse(_portCtl.text.trim());
    if (port == null || port < 1 || port > 65535) {
      setState(
        () => _portError = AppLocalizations.of(context).scanCustomPortInvalid,
      );
      return;
    }
    setState(() {
      _extraPort = port;
      _portError = null;
      _customOpen = false;
    });
    _start();
  }

  /// One-line Tailscale hint (D85.4): the device has a 100.x address, or
  /// the saved server is 100.x, and nothing was found on the LAN.
  /// Tailnets are never scanned — type the address instead.
  bool _showTailscaleHint(List<ScanHit> hits, bool done) {
    if (!done || hits.isNotEmpty) return false;
    if (widget.net.hasTailscale) return true;
    final ServerAddress? saved = widget.savedAddress;
    return saved != null && LocalNetwork.isTailscaleAddress(saved.base.host);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    if (!canScanOn(widget.net)) {
      if (widget.compact) return const SizedBox.shrink();
      return _Note(
        key: const ValueKey<String>('scan-no-wifi'),
        icon: Icons.wifi_off_rounded,
        text: l.scanNoWifi,
      );
    }
    final ScanProgress? s = _progress;
    if (s != null && s.blocked) {
      if (widget.compact) return const SizedBox.shrink();
      return _Note(
        key: const ValueKey<String>('scan-blocked'),
        icon: Icons.block_rounded,
        text: l.scanBlocked,
      );
    }
    final bool done = s?.done ?? false;
    final List<ScanHit> hits = s?.hits ?? const <ScanHit>[];
    final bool tailscale = _showTailscaleHint(hits, done);
    if (widget.compact) {
      if (done && hits.isEmpty) return const SizedBox.shrink();
      return Column(
        key: const ValueKey<String>('scan-panel'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (hits.isNotEmpty)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.only(bottom: StashTokens.space2),
                child: Text(
                  l.scanFoundCount(hits.length),
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ),
            )
          else
            Row(
              children: <Widget>[
                const StashSpinner(size: 16),
                const SizedBox(width: StashTokens.space3),
                Expanded(
                  child: Text(
                    l.scanSearching,
                    style: text.bodyMedium?.copyWith(color: p.textMuted),
                  ),
                ),
              ],
            ),
          for (final ScanHit hit in hits)
            _HitCard(hit: hit, onTap: () => widget.onPick(hit)),
        ],
      );
    }

    // D59.14: Settings > Servers wants no summary, just one quiet line.
    if (widget.emptyMessage != null && done && hits.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Semantics(
            container: true,
            liveRegion: true,
            child: Text(
              widget.emptyMessage!,
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
          ),
          if (tailscale) _tailscaleHint(context),
          const SizedBox(height: StashTokens.space2),
          _foot(context),
        ],
      );
    }
    return Column(
      key: const ValueKey<String>('scan-panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          container: true,
          liveRegion: done,
          child: Row(
            children: <Widget>[
              // The mock's radar (§11): accent while looking, muted once
              // settled. Progress itself is the bar below.
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: StashTokens.space3,
                ),
                child: Icon(
                  Icons.radar_rounded,
                  size: StashTokens.iconSm,
                  color: done ? p.textMuted : p.action,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      done ? l.scanFoundCount(hits.length) : l.scanSearching,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (s != null)
                      Text(
                        _ports.length > 1
                            ? l.scanProgressPorts(
                                s.checked,
                                s.total,
                                _ports.join(', '),
                              )
                            : l.scanProgress(s.checked, s.total),
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: StashTokens.space2),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            minHeight: 4,
            value: s == null || s.total == 0 ? 0 : s.checked / s.total,
            backgroundColor: p.raised,
          ),
        ),
        const SizedBox(height: StashTokens.space3),
        for (final ScanHit hit in hits)
          _HitCard(hit: hit, onTap: () => widget.onPick(hit)),
        if (done && hits.isEmpty)
          Text(
            l.scanNoneHelp,
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
        if (tailscale) _tailscaleHint(context),
        if (done) _foot(context),
      ],
    );
  }

  /// Look again, "Try another port" and the where-to-find help.
  Widget _foot(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Wrap(
          spacing: StashTokens.space2,
          runSpacing: StashTokens.space2,
          children: <Widget>[
            TextButton.icon(
              key: const ValueKey<String>('scan-again'),
              onPressed: _start,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l.scanLookAgain),
            ),
            TextButton.icon(
              key: const ValueKey<String>('scan-custom-toggle'),
              onPressed: () => setState(() {
                _customOpen = !_customOpen;
                _portError = null;
              }),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                _extraPort == null
                    ? l.scanCustomPort
                    : l.scanCustomPortActive('$_extraPort'),
              ),
            ),
            if (widget.onWhere != null)
              TextButton.icon(
                key: const ValueKey<String>('scan-where'),
                onPressed: widget.onWhere,
                icon: const Icon(Icons.help_outline_rounded),
                label: Text(l.landingWhereToFind),
              ),
          ],
        ),
        if (_customOpen) ...<Widget>[
          const SizedBox(height: StashTokens.space2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: TextField(
                  key: const ValueKey<String>('scan-custom-port'),
                  controller: _portCtl,
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    labelText: l.scanCustomPortLabel,
                    errorText: _portError,
                  ),
                  onSubmitted: (_) => _submitCustomPort(),
                ),
              ),
              const SizedBox(width: StashTokens.space2),
              StashButton(
                key: const ValueKey<String>('scan-custom-go'),
                label: l.scanCustomPortGo,
                variant: StashButtonVariant.filled,
                onPressed: _submitCustomPort,
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _tailscaleHint(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return Padding(
      key: const ValueKey<String>('scan-tailscale-hint'),
      padding: const EdgeInsets.only(top: StashTokens.space2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.vpn_lock_rounded,
            size: StashTokens.iconSm,
            color: p.textMuted,
          ),
          const SizedBox(width: StashTokens.space2),
          Expanded(
            child: Text(
              l.scanTailscaleHint,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: p.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

/// One found server (D85.4 §11): a tappable card with the address, the
/// version and whether it is open or password-protected. The circle
/// shows the host's last octet (mockups/decisions/d84-batch.html §11).
class _HitCard extends StatelessWidget {
  const _HitCard({required this.hit, required this.onTap});

  final ScanHit hit;
  final VoidCallback onTap;

  /// The circle and the gap after it, the same in both layouts.
  static const double _circleWidth = 40;
  static const double _circleGap = StashTokens.space4;

  /// The Connect pill's padding.
  static const double _pillPadH = StashTokens.space3;
  static const double _pillPadV = StashTokens.space1 + 2;

  /// The narrowest the address column may be while the pill stays beside
  /// it. Shorter than this (200 % text in the scan window) the pill wraps
  /// under the text instead of squeezing the address to nothing.
  static const double _minTextWidth = 72;

  /// Painted width of the Connect pill at the current text scale.
  static double _pillWidth(
    BuildContext context,
    String label,
    TextStyle? style,
  ) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final double width = painter.width;
    painter.dispose();
    return width + _pillPadH * 2;
  }

  static String circleLabel(ServerAddress address) {
    final String host = address.base.host;
    final Match? m = RegExp(r'(\d+)$').firstMatch(host);
    if (m != null) return m[1]!;
    final String t = host.trim();
    if (t.isEmpty) return '?';
    return String.fromCharCode(t.runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final String address = shortAddress(hit.address);
    final String detail = scanHitDetail(l, hit);
    // The mock's finished state (§11) highlights the one open Stash
    // with a "Connect" pill; locked and own-certificate rows keep the
    // chevron.
    final bool highlight =
        hit.version != null && !hit.locked && !hit.ownCertificate;
    final TextStyle? pillStyle = text.labelLarge?.copyWith(
      color: p.onAction,
      fontWeight: FontWeight.w700,
    );
    final Widget mark = highlight
        ? Container(
            key: ValueKey<String>('scan-connect-${hit.address.canonical}'),
            padding: const EdgeInsets.symmetric(
              horizontal: _pillPadH,
              vertical: _pillPadV,
            ),
            decoration: BoxDecoration(
              color: p.action,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              l.landingConnect,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: pillStyle,
            ),
          )
        : Icon(Icons.chevron_right_rounded, color: p.textMuted);
    return Semantics(
      container: true,
      button: true,
      label: l.scanRowSemantic(address, detail),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: StashTokens.space2),
        child: Material(
          color: highlight ? p.actionSoft : p.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(StashTokens.radiusMd),
            side: highlight ? BorderSide(color: p.action) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey<String>('scan-hit-${hit.address.canonical}'),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  StashTokens.space3,
                  StashTokens.space2,
                  StashTokens.space2,
                  StashTokens.space2,
                ),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints room) {
                    // Beside the address while the text column keeps a
                    // readable width; under it when the pill would eat
                    // the row (200 % text), so the Row never overflows.
                    final double beside =
                        _circleWidth +
                        _circleGap +
                        _pillWidth(context, l.landingConnect, pillStyle);
                    final bool under =
                        highlight && room.maxWidth < beside + _minTextWidth;
                    return Row(
                      children: <Widget>[
                        Container(
                          width: _circleWidth,
                          height: _circleWidth,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: p.raised,
                            shape: BoxShape.circle,
                          ),
                          child: ExcludeSemantics(
                            child: Text(
                              circleLabel(hit.address),
                              textScaler: TextScaler.noScaling,
                              style: text.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: _circleGap),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyLarge,
                              ),
                              Text(
                                detail,
                                style: text.bodySmall?.copyWith(
                                  color: p.textMuted,
                                ),
                              ),
                              if (under) ...<Widget>[
                                const SizedBox(height: StashTokens.space2),
                                mark,
                              ],
                            ],
                          ),
                        ),
                        if (!under) mark,
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: StashPalette.of(context).textPrimary),
        const SizedBox(width: StashTokens.space3),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    ),
  );
}

/// The scan in an anchored window (D60.5), hanging from [anchor] when
/// given; a tap on a hit closes it and hands the hit to [onPick].
Future<void> showNetworkScan(
  BuildContext context, {
  required LandingServices services,
  required LocalNetworkInfo net,
  required ValueChanged<ScanHit> onPick,
  ServerAddress? savedAddress,
  BuildContext? anchor,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.scanTitle,
    anchor: anchor,
    body: (BuildContext sheet) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space5,
        StashTokens.space2,
        StashTokens.space5,
        StashTokens.space5,
      ),
      child: ScanPanel(
        services: services,
        net: net,
        savedAddress: savedAddress,
        onPick: (ScanHit h) {
          Navigator.of(sheet).pop();
          onPick(h);
        },
      ),
    ),
  );
}
