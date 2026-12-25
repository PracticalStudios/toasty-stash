import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/address_in_use.dart' show addressInUseProvider;
import '../../app/session/session_providers.dart';
import '../../app/theme/tokens.dart';
import '../../core/result.dart';
import '../../data/connection/local_network.dart';
import '../../data/connection/network_scanner.dart';
import '../../data/connection/stash_server.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/ui.dart';
import '../browse/ui/browse_sheet.dart';
import 'landing/landing_services.dart';
import 'landing/scan_panel.dart';
import 'landing/status_line.dart' show shortAddress;
import 'moved_server_recovery_widgets.dart' show MovedServerOfferLine;

/// "Find my server" (D59.14): opens the LAN scan that used to live on the
/// removed "server not answering" screen. It runs in an anchored window
/// (D60.5), shows progress there, and offers "Use new address" (D57.9)
/// for a Stash the saved sign-in has proven to be the same one; a scan
/// that finds nothing shows one quiet line.
Future<void> showFindMyServer(
  BuildContext context, {
  required StashServer server,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.serversFind,
    body: (BuildContext _) => FindMyServerPanel(server: server),
  );
}

/// The scan and the moved-server offer, in the anchored window's body.
///
/// Same tap-to-check rule as the automatic recovery (D89.4 A, D106.3):
/// the scan is keyless (TCP knock, keyless version check, keyless
/// `/login` read), so no request of the scan carries the saved key.
/// Password-protected Stash servers are listed by address. Tapping one
/// only names it ("Check with your saved sign-in"); the saved key is read
/// and sent only when that button is tapped, to that one address, never
/// over http to a host found on https, and never again to a host whose key
/// was refused. A pinned self-signed server is checked the same way, over
/// its pinned certificate. An open Stash involves no key: a tap offers
/// "Use new address" (which saves without the key) as before.
class FindMyServerPanel extends ConsumerStatefulWidget {
  const FindMyServerPanel({super.key, required this.server});

  final StashServer server;

  @override
  ConsumerState<FindMyServerPanel> createState() => _FindMyServerPanelState();
}

/// Where the tap on "Check with your saved sign-in" has got to.
enum _Check { idle, checking, verified, failed, refused }

/// Why a check could not prove the hit: no key stored, the phone left the
/// /24 the hit was found on, an http hit against a saved https server, or
/// a request that timed out or answered unreadably. None of these is proof
/// that the host is not the saved server; [_Fail.refused] (a real 401/403
/// after the key was sent) is, and it blocks the host.
enum _Fail { noKey, networkChanged, scheme, noAnswer, refused }

String _failText(AppLocalizations l, _Fail f) => switch (f) {
  _Fail.noKey => l.findCheckNoSavedKey,
  _Fail.networkChanged => l.findCheckWifiChanged,
  _Fail.scheme => l.findCheckNoDowngrade,
  _Fail.noAnswer => l.findCheckNoAnswer,
  _Fail.refused => l.movedRecoverNotYours,
};

class _FindMyServerPanelState extends ConsumerState<FindMyServerPanel> {
  LandingServices? _services;
  LocalNetworkInfo? _net;
  bool _ready = false;

  /// The row the user tapped (nothing is sent by the tap itself).
  ScanHit? _picked;
  _Check _check = _Check.idle;

  /// Why the last check could not prove the hit (null while idle or after
  /// a verified check).
  _Fail? _fail;

  /// Hosts whose check ended in a real key refusal: they never receive the
  /// key again while this window is open. A check that could not be made
  /// (no key, Wi-Fi changed, timeout) does not block its host.
  final Set<String> _refusedHosts = <String>{};

  bool _saving = false;

  /// Inline note under "Use new address" (save failed, or the address was
  /// refused because it would downgrade https to http).
  String? _saveNote;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final LandingServices services = ref.read(landingServicesProvider);
    final LocalNetworkInfo net = await services.network.read();
    if (!mounted) return;
    // The saved key is deliberately not read here: it is read only at the
    // tap on "Check with your saved sign-in" and never handed to the scan.
    setState(() {
      _services = services;
      _net = net;
      _ready = true;
    });
  }

  /// A row was tapped: names the address; nothing is sent.
  void _pick(ScanHit hit) {
    final bool refused = _refusedHosts.contains(hit.address.canonical);
    setState(() {
      _picked = hit;
      _fail = refused ? _Fail.refused : null;
      _saveNote = null;
      _check = refused ? _Check.refused : _Check.idle;
    });
  }

  /// Back from a card to the results list, which stayed mounted (P2-5).
  void _back() {
    setState(() {
      _picked = null;
      _check = _Check.idle;
      _fail = null;
      _saveNote = null;
    });
  }

  /// The user tapped "Check with your saved sign-in" (or "Try again") on
  /// [hit]: the saved key is sent now, to this one address only.
  Future<void> _checkSignIn(ScanHit hit) async {
    final String host = hit.address.canonical;
    if (_check == _Check.checking ||
        _check == _Check.verified ||
        _refusedHosts.contains(host)) {
      return;
    }
    setState(() {
      _check = _Check.checking;
      _fail = null;
    });
    final ({ScanHit? proven, _Fail? fail}) r = await _verify(hit);
    if (!mounted) return;
    // Superseded (row changed while checking): drop the answer.
    if (_picked?.address.canonical != host || _check != _Check.checking) {
      return;
    }
    if (r.proven != null) {
      setState(() {
        _check = _Check.verified;
        _picked = r.proven;
      });
      return;
    }
    // Only a real key refusal is proof that the host is not the saved
    // server; then, and only then, it is blocked for this window (P2-1).
    final bool refused = r.fail == _Fail.refused;
    if (refused) _refusedHosts.add(host);
    setState(() {
      _check = refused ? _Check.refused : _Check.failed;
      _fail = r.fail;
    });
  }

  /// Tries the saved key at [hit], and only at [hit]. Every refusal where
  /// nothing is sent happens here: no key is stored, the phone is no longer
  /// on the /24 the hit was found on (Wi-Fi changed), or the saved https
  /// server is offered an http address. A locked hit is checked with its
  /// key; a self-signed hit only through the saved server's pin. A timeout,
  /// an unreadable answer or a missing response all come back as
  /// [_Fail.noAnswer]; only a real key refusal comes back as
  /// [_Fail.refused].
  Future<({ScanHit? proven, _Fail? fail})> _verify(ScanHit hit) async {
    final LandingServices? services = _services;
    final bool pinnedOwnCert =
        hit.ownCertificate && widget.server.trustedCertSha256 != null;
    if (services == null ||
        !hit.address.isPrivate ||
        (!hit.locked && !pinnedOwnCert)) {
      return (proven: null, fail: _Fail.noAnswer);
    }
    if (widget.server.address.isHttps && !hit.address.isHttps) {
      return (proven: null, fail: _Fail.scheme);
    }
    final LocalNetworkInfo net = await services.network.read();
    if (!mounted || !canScanOn(net)) {
      return (proven: null, fail: _Fail.networkChanged);
    }
    final String? prefix = net.prefix;
    if (prefix == null || !hit.address.base.host.startsWith(prefix)) {
      return (proven: null, fail: _Fail.networkChanged);
    }
    // Rule B: never the key to an address marked "not this server".
    if (!await ref
        .read(addressInUseProvider.notifier)
        .mayReceiveKey(widget.server, hit.address.canonical, userTyped: true)) {
      return (proven: null, fail: _Fail.refused);
    }
    if (!mounted) return (proven: null, fail: _Fail.noAnswer);
    final String? key =
        (await ref.read(credentialStoreProvider).readApiKey(widget.server.id))
            .valueOrNull;
    if (!mounted) return (proven: null, fail: _Fail.noAnswer);
    if (key == null || key.isEmpty) return (proven: null, fail: _Fail.noKey);
    final ScanHit? proven = await services.identifier.identify(
      hit.address.base.host,
      hit.address.base.port,
      savedApiKey: key,
      trustedCertSha256: widget.server.trustedCertSha256,
      https: hit.address.isHttps,
    );
    if (!mounted || proven == null) {
      return (proven: null, fail: _Fail.noAnswer);
    }
    final bool proved =
        proven.savedSignInWorks &&
        proven.address.canonical == hit.address.canonical &&
        (hit.locked ? proven.locked : proven.ownCertificate);
    if (!proved) {
      return (
        proven: null,
        fail: proven.savedSignInRefused ? _Fail.refused : _Fail.noAnswer,
      );
    }
    return (proven: proven, fail: null);
  }

  Future<void> _useNew(ScanHit hit) async {
    final AppLocalizations l = AppLocalizations.of(context);
    // No downgrade: an http address never replaces a saved https server
    // (P1-1). The check already refuses it before the key; this covers the
    // open and own-certificate hits, which are offered without a check.
    if (widget.server.address.isHttps && !hit.address.isHttps) {
      setState(() => _saveNote = l.findCheckNoDowngrade);
      return;
    }
    setState(() {
      _saving = true;
      _saveNote = null;
    });
    // Only a hit whose check proved the key over the saved server moves it
    // over: a locked one, or a pinned self-signed one whose pin held. The
    // key only ever travelled over that pinned certificate (P1-A). An open
    // or unverified hit proved nothing, so it is saved without the key (the
    // user signs in again if needed).
    final Result<StashServer> saved = await ref
        .read(serversProvider.notifier)
        .save(
          address: hit.address,
          name: widget.server.name,
          replacingId: widget.server.id,
          keepExistingKey: _check == _Check.verified && hit.savedSignInWorks,
          trustedCertSha256: widget.server.trustedCertSha256,
        );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saveNote = saved is Err<StashServer> ? l.startUseNewFailed : null;
    });
  }

  /// Keeps the saved address and adds the found one as another way in
  /// (multi-address). Offered only after the saved sign-in proved the hit,
  /// so the key is the one shared key and the host is this server.
  Future<void> _addAsAddress(ScanHit hit) async {
    final AppLocalizations l = AppLocalizations.of(context);
    if (widget.server.address.isHttps && !hit.address.isHttps) {
      setState(() => _saveNote = l.findCheckNoDowngrade);
      return;
    }
    setState(() {
      _saving = true;
      _saveNote = null;
    });
    final Result<StashServer> saved = await ref
        .read(serversProvider.notifier)
        .addAddress(
          widget.server.id,
          ServerAddressEntry(
            baseUrl: hit.address.canonical,
            trustedCertSha256: hit.address.isHttps && hit.ownCertificate
                ? widget.server.trustedCertSha256
                : null,
          ),
          // The pair is confirmed only on the /24 the scan
          // (and the check) ran on.
          confirmOnlyOnPrefix: _net?.prefix ?? '',
        );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saveNote = saved is Err<StashServer> ? l.startUseNewFailed : null;
    });
    if (saved.isOk) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    if (!_ready) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: StashTokens.space5),
        child: Center(child: StashSpinner()),
      );
    }
    // The results list stays mounted offstage behind any card, so Back
    // returns to the same results instead of starting a new scan (P2-5).
    final Widget panel = ScanPanel(
      services: _services!,
      net: _net!,
      trustedCertSha256: widget.server.trustedCertSha256,
      emptyMessage: l.serversFindNotFound,
      onPick: _pick,
    );
    final ScanHit? picked = _picked;
    // A password-protected Stash, and a pinned self-signed one, is offered
    // only once its check verified; an open one needs no key and goes
    // straight to the card.
    final bool needsCheck =
        picked != null &&
        (picked.locked ||
            (picked.ownCertificate && widget.server.trustedCertSha256 != null));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Offstage hides the results from painting and taps, and
        // ExcludeFocus also keeps keyboard/D-pad focus off the hidden rows
        // (P2-A).
        ExcludeFocus(
          excluding: picked != null,
          child: Offstage(offstage: picked != null, child: panel),
        ),
        if (picked != null)
          needsCheck && _check != _Check.verified
              ? _lockedCard(l, picked)
              : _movedCard(l, picked),
      ],
    );
  }

  /// A password-protected (or pinned self-signed) Stash: the address
  /// first, then the check.
  Widget _lockedCard(AppLocalizations l, ScanHit hit) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final String at = shortAddress(hit.address);
    if (_check == _Check.checking) {
      return Row(
        children: <Widget>[
          const StashSpinner(),
          const SizedBox(width: StashTokens.space3),
          Expanded(
            child: Text(
              l.movedRecoverChecking(at),
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
          ),
        ],
      );
    }
    final bool refused = _check == _Check.refused;
    final bool failed = _check == _Check.failed;
    // Try again cannot change an https->http refusal: it fails the same way
    // every time (P2-C). A failure that proved nothing gets a neutral Back,
    // not "Not my Stash" (P2-B).
    final bool canRetry = failed && _fail != _Fail.scheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l.startMovedAtPlain(at),
          style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: StashTokens.space1),
        Text(
          _fail == null ? l.movedRecoverOneNote : _failText(l, _fail!),
          style: text.bodyMedium?.copyWith(
            color: refused ? p.dangerInk : p.textMuted,
          ),
        ),
        const SizedBox(height: StashTokens.space4),
        Align(
          alignment: Alignment.centerLeft,
          child: refused
              ? StashButton(
                  key: MovedServerOfferLine.notMineKey,
                  label: l.startNotMine,
                  onPressed: _back,
                )
              : Wrap(
                  spacing: StashTokens.space2,
                  runSpacing: StashTokens.space2,
                  children: <Widget>[
                    if (canRetry)
                      StashButton(
                        key: const ValueKey<String>('find-check-retry'),
                        label: l.connectionActionRetry,
                        variant: StashButtonVariant.filled,
                        onPressed: () => unawaited(_checkSignIn(hit)),
                      )
                    else if (!failed)
                      StashButton(
                        key: MovedServerOfferLine.checkNowKey,
                        label: l.movedRecoverCheckSignIn,
                        variant: StashButtonVariant.filled,
                        onPressed: () => unawaited(_checkSignIn(hit)),
                      ),
                    StashButton(
                      key: const ValueKey<String>('find-back'),
                      label: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed: _back,
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _movedCard(AppLocalizations l, ScanHit hit) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final String at = shortAddress(hit.address);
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
                    hit.version == null
                        ? l.startMovedAtPlain(at)
                        : l.startMovedAt(hit.version!, at),
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (hit.savedSignInWorks)
                    Text(
                      l.startMovedExplain(shortAddress(widget.server.address)),
                      style: text.bodyMedium?.copyWith(color: p.textMuted),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (_saveNote != null)
          Padding(
            padding: const EdgeInsets.only(top: StashTokens.space3),
            child: Text(
              _saveNote!,
              style: text.bodyMedium?.copyWith(color: p.dangerInk),
            ),
          ),
        const SizedBox(height: StashTokens.space4),
        Wrap(
          spacing: StashTokens.space2,
          runSpacing: StashTokens.space2,
          children: <Widget>[
            StashButton(
              key: const ValueKey<String>('start-use-new'),
              label: l.startUseNewAddress,
              variant: StashButtonVariant.filled,
              loading: _saving,
              onPressed: _saving ? null : () => unawaited(_useNew(hit)),
            ),
            if (_check == _Check.verified && hit.savedSignInWorks)
              StashButton(
                key: const ValueKey<String>('start-add-address'),
                label: l.startAddAsAddress,
                onPressed: _saving ? null : () => unawaited(_addAsAddress(hit)),
              ),
            StashButton(
              key: const ValueKey<String>('start-not-mine'),
              label: l.startNotMine,
              onPressed: _saving ? null : _back,
            ),
          ],
        ),
      ],
    );
  }
}
