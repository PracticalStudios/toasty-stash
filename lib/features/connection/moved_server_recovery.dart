import 'dart:async';
import 'dart:io' show InternetAddress, InternetAddressType;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/address_in_use.dart' show addressInUseProvider;
import '../../app/session/session_providers.dart';
import '../../core/offline/connectivity.dart';
import '../../core/result.dart';
import '../../data/connection/connection_tester.dart';
import '../../data/connection/local_network.dart';
import '../../data/connection/moved_server_fingerprint.dart';
import '../../data/connection/network_scanner.dart';
import '../../data/connection/server_address.dart';
import '../../data/connection/stash_server.dart';
import 'landing/landing_services.dart';

export 'moved_server_recovery_widgets.dart';

/// A password-protected Stash answered at another address than the
/// saved server (D89.4 A). Nothing secret has been sent to any of
/// [candidates]: the quiet scan is keyless. The saved key is sent only
/// after the user taps Check on one of them ([MovedServerRecovery.check]).
class MovedServerOffer {
  const MovedServerOffer({required this.server, required this.candidates});

  final StashServer server;

  /// Locked Stash hosts found keyless, in discovery order (never empty).
  final List<ScanHit> candidates;

  /// The first candidate.
  ScanHit get hit => candidates.first;
}

/// Where the user's tap on Check has got to.
enum MovedCheckPhase {
  /// No check started (the quiet line only).
  idle,

  /// The saved key is being tried at [MovedServerRecoveryState.target].
  checking,

  /// The saved key proved [MovedServerRecoveryState.target] is the same
  /// Stash (version and scene count): "Use new address" may be offered.
  verified,

  /// The key or the identity did not hold at the target.
  failed,
}

class MovedServerRecoveryState {
  const MovedServerRecoveryState({
    this.scanning = false,
    this.offer,
    this.phase = MovedCheckPhase.idle,
    this.target,
  });

  final bool scanning;
  final MovedServerOffer? offer;
  final MovedCheckPhase phase;

  /// The candidate the user tapped to check (null while [phase] is idle).
  final ScanHit? target;

  MovedServerRecoveryState copyWith({
    bool? scanning,
    MovedServerOffer? offer,
    bool clearOffer = false,
    MovedCheckPhase? phase,
    ScanHit? target,
    bool clearTarget = false,
  }) => MovedServerRecoveryState(
    scanning: scanning ?? this.scanning,
    offer: clearOffer ? null : (offer ?? this.offer),
    phase: clearOffer ? MovedCheckPhase.idle : (phase ?? this.phase),
    target: (clearOffer || clearTarget) ? null : (target ?? this.target),
  );
}

/// Automatic moved-server recovery (D85.4 §11+, made safe by D89.4 A,
/// "tap to check"): when the saved server stops answering, the app scans
/// once quietly on the LAN, **without the saved key**. If a password-
/// protected Stash answers elsewhere, a quiet line says
/// `Your Stash may have moved · Check`. Only the user's tap on Check
/// sends the saved key, to that one address; if it proves to be the same
/// Stash the window offers "Use new address" / "Not my Stash".
///
/// Key rules:
/// * the quiet scan never sends the key (review r2 S1: on a foreign
///   Wi-Fi in the same address range nothing secret leaves without a
///   tap);
/// * the key goes only to the one address tapped, only if it is a
///   password-protected Stash on a private address (never an open one:
///   it would accept any key), only on the same Wi-Fi /24 as at the
///   scan and as remembered from the last success, never https -> http;
/// * identity needs the remembered version AND a known, equal scene
///   count. A missing count on either side is never a match (S2), and a
///   server with no remembered count is never scanned.
///
/// Quiet means: at most one scan per outage, Wi-Fi/Ethernet only, no
/// progress UI, no message when nothing is found (D57.7-8: no
/// connectivity-lost messages of any kind). Recognition only runs for an
/// `http://` private-IPv4 saved host on the phone's own /24 (hostnames,
/// public addresses and `https://` servers never auto-scan; the manual
/// "Find my server" covers those). [MovedServerOfferLine] shows the line
/// where a quiet line fits (Home).
class MovedServerRecovery extends Notifier<MovedServerRecoveryState> {
  /// Off (owner, 2026-09-29): switched off until the feature's review
  /// reaches 10/10 (REVIEW-LEDGER row 8). Tap to check (D89.4 A) stays
  /// built; set to true to switch it back on.
  static bool enabled = false;

  StreamSubscription<ScanProgress>? _sub;

  /// Bumped per quiet scan; late events from a superseded scan are
  /// dropped. (Never `await` a scan subscription's `cancel()`: it can
  /// stay pending once its stream already closed, which would stall the
  /// next scan before it subscribes.)
  int _generation = 0;

  /// Outage already scanned (`serverId@canonical`); at most one quiet
  /// scan per outage.
  String? _scannedOutage;

  @override
  MovedServerRecoveryState build() {
    if (!enabled) return const MovedServerRecoveryState();
    ref.onDispose(() {
      // A scan finishing after dispose must never publish (P1-2/P2-6).
      _generation++;
      _cancelScan();
      _resumeListener?.dispose();
      _resumeListener = null;
    });
    _armResumeRefresh();
    ref.listen<StashServer?>(activeServerProvider, (
      StashServer? before,
      StashServer? now,
    ) {
      // The server switched or its address changed: a stale offer is
      // gone, and so is a scan still running for the old server (P1-2).
      if (now?.id != before?.id ||
          now?.address.canonical != before?.address.canonical) {
        _reset();
      }
      // The old server is gone from the saved list (deleted, or replaced
      // by "Use new address"): forget what was remembered about it
      // (P2-3). A plain switch to another saved server keeps it.
      if (before != null &&
          before.id != now?.id &&
          ref.read(serversProvider).value?.registry.byId(before.id) == null) {
        unawaited(
          ref.read(movedServerFingerprintStoreProvider).clear(before.id),
        );
      }
      // A (new) server while online: remember where and what it is, so
      // a later outage can be recognised as the same Stash.
      if (now != null &&
          ref.read(connectivityProvider) == ConnectivityState.online) {
        unawaited(_snapshot(now));
      }
    });
    ref.listen<ConnectivityState>(connectivityProvider, (
      ConnectivityState? before,
      ConnectivityState now,
    ) {
      final StashServer? current = ref.read(activeServerProvider);
      if (now == ConnectivityState.online) {
        _scannedOutage = null;
        // Back online: a scan still running is cancelled and can never
        // publish an offer afterwards (P1-2).
        _reset();
        if (current != null) unawaited(_snapshot(current));
      } else if (now == ConnectivityState.offline &&
          before != ConnectivityState.offline &&
          current != null) {
        unawaited(_scanOnce(current));
      }
    });
    // Already online with a server (the usual case when the signed-in
    // shell starts listening): arm the memory now.
    final StashServer? current = ref.read(activeServerProvider);
    if (current != null &&
        ref.read(connectivityProvider) == ConnectivityState.online) {
      unawaited(_snapshot(current));
    }
    // Fresh (and after a server switch): no scan, no offer. Later
    // updates come through the listeners above, so this never wipes an
    // offer for the current server.
    return const MovedServerRecoveryState();
  }

  /// Hosts whose check ended "not your Stash" during this outage: they
  /// never receive the key again (P2-2). Cleared with every reset.
  final Set<String> _failedHosts = <String>{};

  /// Completes the running scan's wait, so a cancelled scan never leaves
  /// a future pending (P2-6).
  Completer<void>? _scanDone;

  AppLifecycleListener? _resumeListener;

  /// Cancels the running scan (if any) and releases whoever waits for it.
  /// Never awaits the subscription's `cancel()`.
  void _cancelScan() {
    final StreamSubscription<ScanProgress>? sub = _sub;
    _sub = null;
    if (sub != null) unawaited(sub.cancel());
    final Completer<void>? done = _scanDone;
    _scanDone = null;
    if (done != null && !done.isCompleted) done.complete();
  }

  /// The recovery state is over (server back online, another server, a
  /// changed address): drop any offer, cancel the scan and invalidate
  /// every step of a scan still in its set-up awaits.
  void _reset() {
    _generation++;
    _cancelScan();
    _failedHosts.clear();
    if (ref.mounted) state = const MovedServerRecoveryState();
  }

  /// Refreshes the remembered version and count when the app comes back
  /// to the foreground while online (P2-3): a library that grew while the
  /// app stayed open would otherwise never match at the next outage.
  void _armResumeRefresh() {
    try {
      _resumeListener = AppLifecycleListener(
        onResume: () {
          final StashServer? current = ref.read(activeServerProvider);
          if (ref.mounted &&
              current != null &&
              ref.read(connectivityProvider) == ConnectivityState.online) {
            unawaited(_snapshot(current));
          }
        },
      );
    } catch (_) {
      // No widgets binding (a plain unit test): nothing to refresh on.
      _resumeListener = null;
    }
  }

  /// Remembers [server]'s network and identity after a success: the
  /// Wi-Fi /24, the version the saved key proves, and the stats scene
  /// count. Only ever talks to the saved server itself — the address
  /// the app already sends the key to — and only on confirmed
  /// Wi-Fi/Ethernet, so a host test (transport unknown) runs no I/O
  /// here at all. Overwrites only on a proven success, never on a
  /// failure, so a stale memory beats no memory.
  Future<void> _snapshot(StashServer server) async {
    final LandingServices services = ref.read(landingServicesProvider);
    final LocalNetworkInfo net = await services.network.read();
    if (!ref.mounted) return;
    if (!canScanOn(net)) return;
    final String? prefix = net.prefix;
    if (prefix == null) return;
    // Rule B: a multi-address server sends the key only where the
    // session would (never to a marked or ineligible address). A one-address
    // server is as before.
    if (server.persisted.more.isNotEmpty &&
        !await ref
            .read(addressInUseProvider.notifier)
            .mayReceiveKey(server, server.baseUrl)) {
      return;
    }
    if (!ref.mounted) return;
    final String? key =
        (await ref.read(credentialStoreProvider).readApiKey(server.id))
            .valueOrNull;
    if (!ref.mounted || key == null || key.isEmpty) return;
    final ConnectionResult r = await services.identifier.tester.test(
      address: server.address,
      apiKey: key,
      trustedCertSha256: server.trustedCertSha256,
      timeout: const Duration(seconds: 4),
    );
    if (!ref.mounted) return;
    if (r is! ConnectionSuccess) return;
    final String? version = r.version.version;
    if (version == null || version.isEmpty) return;
    final int? scenes = await services.identifier.statsSceneCount(
      server.address,
      key,
      trustedCertSha256: server.trustedCertSha256,
      timeout: const Duration(seconds: 4),
    );
    if (!ref.mounted) return;
    final MovedServerFingerprintStore store = ref.read(
      movedServerFingerprintStoreProvider,
    );
    // S2: a failed or slow stats query must never wipe a known count.
    final int? count = scenes ?? (await store.read(server.id))?.sceneCount;
    if (!ref.mounted) return;
    await store.write(
      server.id,
      MovedServerFingerprint(
        prefix: prefix,
        version: version,
        sceneCount: count,
      ),
    );
  }

  /// Whether an automatic scan may even look for [saved]: only an
  /// `http://` private-IPv4 literal. Hostnames, public addresses and
  /// `https://` servers never auto-scan.
  bool _autoScannable(ServerAddress saved) =>
      !saved.isHttps && _isPrivateIpv4(saved.base.host);

  Future<void> _scanOnce(StashServer server) async {
    final String outage = '${server.id}@${server.address.canonical}';
    if (_scannedOutage == outage || !ref.mounted) return;
    _scannedOutage = outage;
    // A reset (online again, another server) bumps the generation: every
    // await below is followed by a check against this one (P1-2).
    final int startGen = _generation;
    bool stale() => !ref.mounted || startGen != _generation;
    state = state.copyWith(scanning: true);
    void stop() {
      if (!stale()) state = state.copyWith(scanning: false);
    }

    final ServerAddress saved = server.address;
    if (!_autoScannable(saved)) {
      stop();
      return;
    }
    final LandingServices services = ref.read(landingServicesProvider);
    final LocalNetworkInfo net = await services.network.read();
    if (stale()) return;
    if (!canScanOn(net)) {
      stop();
      return;
    }
    final String? prefix = net.prefix;
    // The saved host must be on this Wi-Fi's own /24: a foreign
    // network knocks nothing and sends no key anywhere.
    if (prefix == null || !saved.base.host.startsWith(prefix)) {
      stop();
      return;
    }
    // ...and it must be the subnet remembered from the last successful
    // connection.
    final MovedServerFingerprint? fp = await ref
        .read(movedServerFingerprintStoreProvider)
        .read(server.id);
    if (stale()) return;
    // S2: with no remembered scene count nothing found could ever be
    // proven, so nothing is scanned or offered (manual "Find my server"
    // still works).
    if (fp == null || fp.prefix != prefix || fp.sceneCount == null) {
      stop();
      return;
    }
    // Without a saved key there is nothing to check a candidate with.
    // (Only looked at; the key is never handed to the scan.)
    final String? key =
        (await ref.read(credentialStoreProvider).readApiKey(server.id))
            .valueOrNull;
    if (stale()) return;
    if (key == null || key.isEmpty) {
      stop();
      return;
    }
    _cancelScan();
    final int gen = ++_generation;
    final Completer<void> done = Completer<void>();
    _scanDone = done;
    // Candidates in discovery order. Keyless: identity is proven only
    // after the user taps Check ([check]).
    final List<ScanHit> candidates = <ScanHit>[];
    final StreamSubscription<ScanProgress> sub = services
        // No savedApiKey: the quiet scan never sends the key (D89.4 A).
        .scanner(trustedCertSha256: server.trustedCertSha256)
        .scan(prefix, skipHost: net.ipv4)
        .listen((ScanProgress p) {
          if (p.done && !done.isCompleted) done.complete();
          if (!ref.mounted || gen != _generation) return;
          for (final ScanHit h in p.hits) {
            // A password-protected Stash at another address; only the
            // same scheme and host kind can ever be offered (no
            // https -> http downgrade). An open Stash proves nothing
            // and is never offered.
            if (h.locked &&
                h.address.isPrivate &&
                h.address.canonical != saved.canonical &&
                _offerEligible(saved, h) &&
                candidates.every(
                  (ScanHit c) => c.address.canonical != h.address.canonical,
                )) {
              candidates.add(h);
            }
          }
        });
    _sub = sub;
    await done.future;
    // Cancelled (reset, superseded, disposed) or a newer scan: publish
    // nothing (P1-2).
    final bool current =
        identical(_sub, sub) && gen == _generation && ref.mounted;
    if (identical(_sub, sub)) {
      _sub = null;
      _scanDone = null;
    }
    if (!current) return;
    if (ref.mounted && gen == _generation) {
      state = candidates.isEmpty
          ? state.copyWith(scanning: false)
          : state.copyWith(
              scanning: false,
              offer: MovedServerOffer(
                server: server,
                candidates: List<ScanHit>.unmodifiable(candidates),
              ),
            );
    }
  }

  /// The user tapped Check on [hit]: the saved key is sent now, to this
  /// one address only. Runs [_verify]; on success the state is
  /// [MovedCheckPhase.verified] and "Use new address" may follow.
  Future<void> check(ScanHit hit) async {
    final MovedServerOffer? offer = state.offer;
    // One check at a time, and none after a verdict: a failed host stays
    // failed until the offer itself is gone (P2-2).
    if (offer == null ||
        state.phase == MovedCheckPhase.checking ||
        state.phase == MovedCheckPhase.failed ||
        state.phase == MovedCheckPhase.verified) {
      return;
    }
    final ScanHit? listed = _listed(offer, hit);
    if (listed == null ||
        !_offerEligible(offer.server.address, listed) ||
        _failedHosts.contains(listed.address.canonical)) {
      return;
    }
    state = state.copyWith(phase: MovedCheckPhase.checking, target: listed);
    final ScanHit? proven = await _verify(offer.server, listed);
    if (!ref.mounted) return;
    // Superseded (dismissed, new outage, another tap): drop the answer.
    if (state.offer != offer ||
        state.phase != MovedCheckPhase.checking ||
        state.target?.address.canonical != listed.address.canonical) {
      return;
    }
    // From here on this host never receives the key again this outage.
    if (proven == null) _failedHosts.add(listed.address.canonical);
    state = state.copyWith(
      phase: proven == null ? MovedCheckPhase.failed : MovedCheckPhase.verified,
      target: proven ?? listed,
    );
  }

  /// The window behind Check was closed (button, back or scrim). A failed
  /// check is over: its address is dropped from the candidates, so closing
  /// the window by any route never leaves it to be tapped again (P2-2).
  void windowClosed() {
    if (state.phase == MovedCheckPhase.failed) rejectTarget();
  }

  static ScanHit? _listed(MovedServerOffer offer, ScanHit hit) {
    for (final ScanHit c in offer.candidates) {
      if (c.address.canonical == hit.address.canonical) return c;
    }
    return null;
  }

  /// Tries the saved key at [hit] and proves identity: the same Stash
  /// means the key works, the version equals the remembered one and the
  /// scene count is known and equal (null never matches, S2). Re-checks
  /// the network first, so the key can never follow a tap made on
  /// another Wi-Fi: the phone must still be on the /24 the candidate was
  /// found on and the one remembered from the last success. Returns the
  /// proven hit, or null.
  Future<ScanHit?> _verify(StashServer server, ScanHit hit) async {
    final LandingServices services = ref.read(landingServicesProvider);
    final LocalNetworkInfo net = await services.network.read();
    if (!ref.mounted || !canScanOn(net)) return null;
    final String? prefix = net.prefix;
    if (prefix == null ||
        !hit.address.base.host.startsWith(prefix) ||
        !server.address.base.host.startsWith(prefix)) {
      return null;
    }
    final MovedServerFingerprint? fp = await ref
        .read(movedServerFingerprintStoreProvider)
        .read(server.id);
    if (!ref.mounted) return null;
    if (fp == null || fp.prefix != prefix || fp.sceneCount == null) {
      return null;
    }
    // Rule B: the key goes to no address marked
    // "not this server" for this server.
    if (!await ref
        .read(addressInUseProvider.notifier)
        .mayReceiveKey(server, hit.address.canonical, userTyped: true)) {
      return null;
    }
    if (!ref.mounted) return null;
    final String? key =
        (await ref.read(credentialStoreProvider).readApiKey(server.id))
            .valueOrNull;
    if (!ref.mounted || key == null || key.isEmpty) return null;
    // identify() sends the key only to a private-address host that
    // answers as a locked Stash with Stash's own /login page.
    final ScanHit? proven = await services.identifier.identify(
      hit.address.base.host,
      hit.address.base.port,
      savedApiKey: key,
      trustedCertSha256: server.trustedCertSha256,
      https: hit.address.isHttps,
    );
    if (!ref.mounted || proven == null) return null;
    if (!proven.locked ||
        !proven.savedSignInWorks ||
        proven.address.canonical != hit.address.canonical ||
        !_offerEligible(server.address, proven) ||
        proven.savedVersion != fp.version) {
      return null;
    }
    final int? scenes = await services.identifier.statsSceneCount(
      proven.address,
      key,
      trustedCertSha256: server.trustedCertSha256,
      timeout: const Duration(seconds: 4),
    );
    if (!ref.mounted) return null;
    if (scenes == null || scenes != fp.sceneCount) return null;
    return proven;
  }

  /// "Use new address": only after the key proved the target
  /// ([MovedCheckPhase.verified]). The new address becomes the saved
  /// server; its key moves over (same as in "Find my server"). Never
  /// downgrades: a hit whose scheme or host kind differs from the saved
  /// server's is refused (the scan gates already enforce this; the
  /// check here is the belt and braces).
  Future<bool> useNewAddress() async {
    final MovedServerOffer? offer = state.offer;
    final ScanHit? target = state.target;
    if (offer == null ||
        target == null ||
        state.phase != MovedCheckPhase.verified) {
      return false;
    }
    final ServerAddress savedAddress = offer.server.address;
    final ServerAddress nextAddress = target.address;
    if (nextAddress.base.scheme != savedAddress.base.scheme ||
        _hostKind(nextAddress.base.host) != _hostKind(savedAddress.base.host)) {
      return false;
    }
    state = state.copyWith(scanning: true);
    // What the old address proved carries over to the new one, so the next
    // outage can be recognised at once (P2-3).
    final MovedServerFingerprintStore store = ref.read(
      movedServerFingerprintStoreProvider,
    );
    final MovedServerFingerprint? carried = await store.read(offer.server.id);
    final Result<StashServer> saved = await ref
        .read(serversProvider.notifier)
        .save(
          address: target.address,
          name: offer.server.name,
          replacingId: offer.server.id,
          keepExistingKey: true,
          trustedCertSha256: offer.server.trustedCertSha256,
        );
    if (!ref.mounted) return saved.isOk;
    if (saved.isOk) {
      final StashServer now = saved.valueOrNull!;
      if (now.id != offer.server.id) {
        unawaited(store.clear(offer.server.id));
        if (carried != null) unawaited(store.write(now.id, carried));
      }
      _scannedOutage = '${now.id}@${now.address.canonical}';
      state = const MovedServerRecoveryState();
    } else {
      state = state.copyWith(scanning: false);
    }
    return saved.isOk;
  }

  /// "Not my Stash" (or a failed check): this address is dropped from
  /// the candidates; with none left the offer is gone for this outage.
  void rejectTarget() {
    final MovedServerOffer? offer = state.offer;
    final ScanHit? target = state.target;
    if (offer == null || target == null) return;
    _failedHosts.add(target.address.canonical);
    final List<ScanHit> rest = offer.candidates
        .where((ScanHit c) => c.address.canonical != target.address.canonical)
        .toList(growable: false);
    if (rest.isEmpty) {
      state = state.copyWith(clearOffer: true, scanning: false);
      return;
    }
    state = MovedServerRecoveryState(
      offer: MovedServerOffer(server: offer.server, candidates: rest),
    );
  }

  /// Not now: never offered again for this outage.
  void dismiss() {
    state = state.copyWith(clearOffer: true, scanning: false);
  }
}

/// Whether [host] is an IPv4 literal on the local network.
bool _isPrivateIpv4(String host) {
  final InternetAddress? ip = InternetAddress.tryParse(host);
  return ip != null &&
      ip.type == InternetAddressType.IPv4 &&
      isPrivateHost(host);
}

/// Coarse host kind for the no-downgrade check: an offer only ever
/// replaces a private IPv4 literal with another one.
String _hostKind(String host) {
  if (_isPrivateIpv4(host)) return 'private-v4';
  final InternetAddress? ip = InternetAddress.tryParse(host);
  if (ip != null) {
    return ip.type == InternetAddressType.IPv4 ? 'public-v4' : 'v6';
  }
  if (host == 'localhost' ||
      host.endsWith('.localhost') ||
      host.endsWith('.local')) {
    return 'local-name';
  }
  return 'hostname';
}

/// Only the same scheme and host kind can ever be offered: a saved
/// `https://` server is never offered an `http://` hit, and a hostname
/// or public server is never replaced by a LAN IP.
bool _offerEligible(ServerAddress saved, ScanHit hit) =>
    hit.address.base.scheme == saved.base.scheme &&
    _hostKind(hit.address.base.host) == _hostKind(saved.base.host);

final NotifierProvider<MovedServerRecovery, MovedServerRecoveryState>
movedServerRecoveryProvider =
    NotifierProvider<MovedServerRecovery, MovedServerRecoveryState>(
      MovedServerRecovery.new,
    );
