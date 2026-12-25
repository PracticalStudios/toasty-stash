import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/playback_activity.dart';
import '../../core/result.dart';
import '../../data/connection/address_probe.dart';
import '../../data/connection/address_ranking.dart';
import '../../data/connection/connection_tester.dart';
import '../../data/connection/credential_store.dart';
import '../../data/connection/local_network.dart';
import '../../data/connection/network_events.dart';
import '../../data/connection/proxy_settings.dart';
import '../../data/connection/server_address.dart';
import '../../data/connection/server_registry.dart';
import '../../data/connection/stash_server.dart';
import 'server_identity.dart'
    show
        IdentityCheck,
        IdentityVerdict,
        ServerIdentityTarget,
        checkSameServer;
import 'session_providers.dart'
    show connectionTesterProvider, credentialStoreProvider, serversProvider;

/// What the app remembers about which address of a server worked, per
/// server id (multi-address, A5). Light preferences under `servers/<id>/`,
/// so the server's delete and the merge engine treat them like the rest.
///
/// - [lastGood]: the address that last won a probe; the ranking prefers it.
/// - [confirmed]: (address origin, phone /24) pairs where the address was
///   proven to be this server. Only a confirmed pair lets a private address
///   receive the API key on its own (spec 2.3, key safety): a private
///   address such as `192.168.1.20` can exist on a stranger's Wi-Fi.
class AddressMemory {
  AddressMemory({
    Future<SharedPreferences> Function()? preferences,
    DateTime Function()? now,
  })  : _preferences = preferences ?? SharedPreferences.getInstance,
        _now = now ?? DateTime.now;

  final Future<SharedPreferences> Function() _preferences;
  final DateTime Function() _now;

  /// How long a "not this server" mark lives: a mark is a
  /// guard, not a verdict; the address may be this server again (a router
  /// gave the IP back). It also ends when the address is proven again.
  static const Duration excludedLife = Duration(days: 30);

  static String lastGoodKey(String serverId) =>
      '${ServerRegistry.serverPrefix(serverId)}addr.lastGood';
  static String confirmedKey(String serverId) =>
      '${ServerRegistry.serverPrefix(serverId)}addr.confirmed';

  /// Addresses a post-connect identity check marked "not this server". Kept on
  /// disk so a background run (a fresh container) honours them too; cleared
  /// when the address is proven again.
  static String excludedKey(String serverId) =>
      '${ServerRegistry.serverPrefix(serverId)}addr.excluded';

  /// When each mark was written (`<url>|<epoch ms>` entries).
  static String excludedAtKey(String serverId) =>
      '${ServerRegistry.serverPrefix(serverId)}addr.excludedAt';

  /// Reads the preferences from disk again. A background isolate keeps its
  /// own cache, which does not see the app's later writes.
  Future<void> reload() async {
    try {
      await (await _preferences()).reload();
    } catch (_) {
      // Reads then use whatever the cache holds.
    }
  }

  /// The pair text kept for [origin] on the phone's [prefix] (`192.168.1.`).
  static String pairOf(String origin, String prefix) => '$origin|$prefix';

  Future<String?> lastGood(String serverId) async {
    try {
      return (await _preferences()).getString(lastGoodKey(serverId));
    } catch (_) {
      return null;
    }
  }

  Future<void> setLastGood(String serverId, String baseUrl) async {
    try {
      final SharedPreferences prefs = await _preferences();
      if (prefs.getString(lastGoodKey(serverId)) == baseUrl) return;
      await prefs.setString(lastGoodKey(serverId), baseUrl);
    } catch (_) {
      // Only a ranking hint.
    }
  }

  Future<Set<String>> confirmed(String serverId) async {
    try {
      return (await _preferences())
              .getStringList(confirmedKey(serverId))
              ?.toSet() ??
          <String>{};
    } catch (_) {
      return <String>{};
    }
  }

  Map<String, int> _stamps(SharedPreferences prefs, String serverId) {
    final Map<String, int> out = <String, int>{};
    for (final String e
        in prefs.getStringList(excludedAtKey(serverId)) ?? const <String>[]) {
      final int cut = e.lastIndexOf('|');
      if (cut <= 0) continue;
      final int? ms = int.tryParse(e.substring(cut + 1));
      if (ms != null) out[e.substring(0, cut)] = ms;
    }
    return out;
  }

  Future<void> _writeStamps(
    SharedPreferences prefs,
    String serverId,
    Map<String, int> stamps,
  ) async {
    if (stamps.isEmpty) {
      await prefs.remove(excludedAtKey(serverId));
      return;
    }
    await prefs.setStringList(excludedAtKey(serverId), <String>[
      for (final MapEntry<String, int> e in stamps.entries)
        '${e.key}|${e.value}',
    ]);
  }

  /// The addresses marked "not this server" for [serverId] that have not
  /// expired ([excludedLife]). Expired marks are removed. A mark with no
  /// time (it cannot be written any more: [markExcluded] writes the time
  /// first) gets its time now, so it ends too. Null when the preferences
  /// could not be read.
  Future<Set<String>?> excludedOrNull(String serverId) async {
    try {
      final SharedPreferences prefs = await _preferences();
      final List<String> all =
          prefs.getStringList(excludedKey(serverId)) ?? const <String>[];
      if (all.isEmpty) return <String>{};
      final Map<String, int> stamps = _stamps(prefs, serverId);
      final int limit = _now().subtract(excludedLife).millisecondsSinceEpoch;
      final Set<String> live = <String>{};
      final List<String> expired = <String>[];
      bool untimed = false;
      for (final String u in all) {
        final int? at = stamps[u];
        if (at != null && at < limit) {
          expired.add(u);
        } else {
          live.add(u);
          if (at == null) {
            stamps[u] = _now().millisecondsSinceEpoch;
            untimed = true;
          }
        }
      }
      if (untimed) await _writeStamps(prefs, serverId, stamps);
      for (final String u in expired) {
        await clearExcluded(serverId, u);
      }
      return live;
    } catch (_) {
      return null;
    }
  }

  Future<Set<String>> excluded(String serverId) async =>
      await excludedOrNull(serverId) ?? <String>{};

  /// Marks [baseUrl]. The time is written FIRST and the
  /// mark second, so a kill in between leaves only a time (harmless), never
  /// a mark without one.
  Future<void> markExcluded(String serverId, String baseUrl) async {
    try {
      final SharedPreferences prefs = await _preferences();
      // The mark's life starts (again) now.
      await _writeStamps(
        prefs,
        serverId,
        _stamps(prefs, serverId)..[baseUrl] = _now().millisecondsSinceEpoch,
      );
      final List<String> now =
          prefs.getStringList(excludedKey(serverId)) ?? <String>[];
      if (!now.contains(baseUrl)) {
        await prefs.setStringList(excludedKey(serverId), <String>[
          ...now,
          baseUrl,
        ]);
      }
    } catch (_) {
      // The in-memory mark still holds for this run.
    }
  }

  Future<void> clearExcluded(String serverId, String baseUrl) async {
    try {
      final SharedPreferences prefs = await _preferences();
      final List<String> now =
          prefs.getStringList(excludedKey(serverId)) ?? <String>[];
      if (!now.contains(baseUrl)) return;
      final List<String> next = <String>[
        for (final String u in now)
          if (u != baseUrl) u,
      ];
      if (next.isEmpty) {
        await prefs.remove(excludedKey(serverId));
      } else {
        await prefs.setStringList(excludedKey(serverId), next);
      }
      await _writeStamps(
        prefs,
        serverId,
        _stamps(prefs, serverId)..remove(baseUrl),
      );
    } catch (_) {
      // Stays marked: the safe side.
    }
  }

  Future<void> confirm(String serverId, String origin, String prefix) async {
    try {
      final SharedPreferences prefs = await _preferences();
      final List<String> now =
          prefs.getStringList(confirmedKey(serverId)) ?? <String>[];
      final String pair = pairOf(origin, prefix);
      if (now.contains(pair)) return;
      await prefs.setStringList(confirmedKey(serverId), <String>[...now, pair]);
    } catch (_) {
      // Not confirmed: the address is then tried only after a tap.
    }
  }
}

final Provider<AddressMemory> addressMemoryProvider =
    Provider<AddressMemory>((Ref ref) => AddressMemory());

/// Reads the phone's network (overridable in tests).
final Provider<Future<LocalNetworkInfo> Function()> localNetworkReadProvider =
    Provider<Future<LocalNetworkInfo> Function()>(
        (Ref ref) => LocalNetwork().read);

/// The stream of network changes (one instance; listened to only while a
/// session of a multi-address server is open).
final Provider<NetworkEvents> networkEventsProvider = Provider<NetworkEvents>(
  (Ref ref) => NetworkEvents(read: ref.watch(localNetworkReadProvider)),
);

/// Whether a video plays (overridable in tests): an address switch waits
/// for it (spec 2.3).
final Provider<PlaybackActivity> playbackActivityProvider =
    Provider<PlaybackActivity>((Ref ref) => playbackActivity);

/// App lifecycle changes, for the resume trigger.
final Provider<Stream<AppLifecycleState> Function()> addressLifecycleProvider =
    Provider<Stream<AppLifecycleState> Function()>(
        (Ref ref) => appLifecycleStates);

/// The one-address probe: the `version` read without a key. [certFor] gives
/// an address's pinned self-signed certificate.
final Provider<AddressProbeFn Function(String? Function(RankedAddress))>
    addressProbeProvider =
    Provider<AddressProbeFn Function(String? Function(RankedAddress))>(
  (Ref ref) {
    final ConnectionTester tester = ref.watch(connectionTesterProvider);
    return (String? Function(RankedAddress) certFor) =>
        testerAddressProbe(tester, trustedCertFor: certFor);
  },
);

/// Builds the staggered racer around a probe (tests pass their own timers).
final Provider<AddressProber Function(AddressProbeFn)> addressProberProvider =
    Provider<AddressProber Function(AddressProbeFn)>(
  (Ref ref) =>
      (AddressProbeFn probe) => AddressProber(probe: probe),
);

/// The addresses of [server] that may be tried with the key now.
///
/// The primary address is always eligible (it is what the app always used).
/// An extra address that is a private (LAN) one needs a confirmed (address,
/// phone /24) pair; addresses marked "not this server" are left out.
List<String> eligibleAddresses(
  StashServer server, {
  required LocalNetworkInfo net,
  required Set<String> confirmed,
  Set<String> excluded = const <String>{},
}) {
  final List<ServerAddressEntry> all = server.allAddresses;
  final List<String> out = <String>[];
  for (int i = 0; i < all.length; i++) {
    final String url = all[i].baseUrl;
    if (i > 0) {
      if (excluded.contains(url)) continue;
      if (addressKindOf(url) == AddressKind.lan) {
        final String? prefix = net.prefix;
        // The transport decides, as in the ranking: no LAN extra on
        // cellular or no network, whatever address is still read.
        if (net.transport == NetworkTransport.cellular ||
            net.transport == NetworkTransport.none ||
            prefix == null ||
            !confirmed.contains(AddressMemory.pairOf(
                ServerAddress.tryParse(url)!.origin, prefix))) {
          continue;
        }
      }
    }
    out.add(url);
  }
  return out;
}

/// Which address each multi-address server is reached at right now (server
/// id to base URL). A server with only one address never appears here.
///
/// Changes only when the address in use really changes, so a re-probe that
/// keeps the address rebuilds nothing.
class AddressInUse extends Notifier<Map<String, String>> {
  final Map<String, AddressRace> _races = <String, AddressRace>{};
  final Map<String, Future<String>> _inFlight = <String, Future<String>>{};
  final Map<String, Set<String>> _excluded = <String, Set<String>>{};

  /// The "not this server" marks read from disk (the foreground
  /// honours them too), replaced on every [_loadMarks].
  final Map<String, Set<String>> _diskMarks = <String, Set<String>>{};

  /// Marked addresses whose keyless re-proof already ran in this run.
  final Set<String> _reproved = <String>{};

  /// Per server: the number of the newest resolve. Only that one may start
  /// a race or change the state; an older one stops at its next step.
  final Map<String, int> _generation = <String, int>{};

  @override
  Map<String, String> build() {
    ref.onDispose(() {
      for (final AddressRace race in _races.values) {
        race.cancel();
      }
      _races.clear();
    });
    return const <String, String>{};
  }

  /// The address in use for [serverId], when it is still one of its
  /// addresses and not marked "not this server".
  String? current(StashServer server) {
    final String? url = state[server.id];
    if (url == null) return null;
    if (_markedFor(server.persisted, url)) return null;
    return server.allAddresses.any((ServerAddressEntry e) => e.baseUrl == url)
        ? url
        : null;
  }

  /// [current] for a session that opens now: the remembered address
  /// is kept only while it is still allowed here. A private (LAN) extra
  /// needs its confirmed (address, phone /24) pair on the network the phone
  /// is on now, which can have changed since it was remembered (another
  /// server was open, no listener ran). Else null: the caller resolves, and
  /// the key goes only to a ranked, eligible address. A public or Tailscale
  /// address is kept only while it ranks first ([_bestHere]); a private one
  /// only while it is on the phone's /24 or no public or Tailscale address
  /// is eligible here ([_lanBeatenHere]). Both read the network and the
  /// preferences.
  Future<String?> currentEligible(StashServer server) async {
    await _loadMarks(server.persisted.id);
    if (!ref.mounted) return null;
    final String? url = current(server);
    if (url == null) return null;
    if (!await isEligibleNow(server, url)) return null;
    // A remembered public or Tailscale address is kept only
    // while no other address ranks above it here (a confirmed home address
    // on the phone's /24 does).
    if (addressKindOf(url) != AddressKind.lan &&
        !await _bestHere(server.persisted, url)) {
      return null;
    }
    // A remembered private address that is not on the
    // phone's /24 (a home address on a foreign Wi-Fi) is kept only while no
    // public or Tailscale address of the server is eligible here.
    if (addressKindOf(url) == AddressKind.lan &&
        await _lanBeatenHere(server.persisted, url)) {
      return null;
    }
    // The state may have moved during the reads above.
    return current(server) == url ? url : null;
  }

  /// Whether [url], one of [server]'s addresses, may receive the key on the
  /// network the phone is on now (an address switch
  /// waits for playback only while the old address still passes this).
  /// A public or Tailscale address needs only the marks (read from disk). A
  /// private (LAN) address must pass the transport rule (never on cellular or
  /// no network); an extra also needs its confirmed pair on the phone's /24 and
  /// no "not this server" mark. The primary is exempt from the pair rule.
  Future<bool> isEligibleNow(StashServer server, String url) async {
    final StashServer persisted = server.persisted;
    await _loadMarks(persisted.id);
    if (!ref.mounted) return false;
    if (_markedFor(persisted, url)) return false;
    if (addressKindOf(url) != AddressKind.lan) return true;
    LocalNetworkInfo net;
    try {
      net = await ref.read(localNetworkReadProvider)();
    } catch (_) {
      net = LocalNetworkInfo.unknown;
    }
    if (!ref.mounted) return false;
    if (url == persisted.primaryAddress) {
      return net.transport != NetworkTransport.cellular &&
          net.transport != NetworkTransport.none;
    }
    final Set<String> confirmed = await ref
        .read(addressMemoryProvider)
        .confirmed(persisted.id);
    if (!ref.mounted) return false;
    return eligibleAddresses(
      persisted,
      net: net,
      confirmed: confirmed,
      excluded: _excludedOf(persisted),
    ).contains(url);
  }

  /// Servers whose marks could not be read from disk and were never loaded
  /// before: the key is withheld from
  /// them until a read succeeds (fail closed).
  final Set<String> _marksUnread = <String>{};

  /// Whether [url] carries a mark that counts for [persisted]. The primary
  /// address is never marked: a mark left on an
  /// address that became the primary is ignored, so it cannot lock it out.
  /// Marks that could not be read count as a mark on every
  /// address but the primary (fail closed; the primary is never blocked).
  bool _markedFor(StashServer persisted, String url) =>
      url != persisted.primaryAddress &&
      (_marksUnread.contains(persisted.id) ||
          _marksOf(persisted.id).contains(url));

  /// The addresses left out of ranking and racing for [persisted]: its marks,
  /// or, while they are unread, every address but the primary.
  Set<String> _excludedOf(StashServer persisted) =>
      !_marksUnread.contains(persisted.id)
      ? _marksOf(persisted.id)
      : <String>{
          ..._marksOf(persisted.id),
          for (final ServerAddressEntry e in persisted.allAddresses)
            if (e.baseUrl != persisted.primaryAddress) e.baseUrl,
        };

  /// This run's marks plus the ones read from disk by the last
  /// [_loadMarks].
  Set<String> _marksOf(String serverId) => <String>{
    ...?_excluded[serverId],
    ...?_diskMarks[serverId],
  };

  /// Reads the persisted marks of [serverId] (the
  /// foreground skips a marked address too, also after a restart or after
  /// an address was added or removed). Expired marks are gone
  /// ([AddressMemory]).
  Future<void> _loadMarks(String serverId) async {
    final Set<String>? disk =
        await ref.read(addressMemoryProvider).excludedOrNull(serverId);
    if (!ref.mounted) return;
    // A read that failed keeps the marks loaded before
    // (the safe side), it does not replace them with none.
    if (disk != null) {
      _diskMarks[serverId] = disk;
      _marksUnread.remove(serverId);
    } else if (!_diskMarks.containsKey(serverId)) {
      _marksUnread.add(serverId);
    }
  }

  /// RULE B: the one place that decides whether [server]'s key
  /// (and the proxy headers that can carry credentials) may be sent to
  /// [url]. Never to an address marked "not this server", in this run or on
  /// disk. For an address the server lists, the network rules of
  /// [isEligibleNow] apply too (no private address without its confirmed
  /// pair on this /24, none on cellular or no network). [userTyped]: the
  /// address was typed or picked by the user for this server just now (the
  /// add and edit windows, the scan): only the mark decides, so a listed
  /// address can be checked again on a new network. Every path that attaches
  /// the key calls this: the session, the add and edit proofs, the worker,
  /// sign-out. A proof of a marked address is made without the key.
  Future<bool> mayReceiveKey(
    StashServer server,
    String url, {
    bool userTyped = false,
  }) async {
    final StashServer persisted = server.persisted;
    if (url == persisted.primaryAddress && userTyped) return true;
    // Fail closed: marks that cannot be read are not "no marks".
    // The primary is never blocked by this.
    await _loadMarks(persisted.id);
    if (!ref.mounted ||
        (_marksUnread.contains(persisted.id) &&
            url != persisted.primaryAddress)) {
      return false;
    }
    if (userTyped ||
        !persisted.allAddresses.any(
          (ServerAddressEntry e) => e.baseUrl == url,
        )) {
      return !await isMarked(
        persisted.id,
        url,
        primaryAddress: persisted.primaryAddress,
      );
    }
    return isEligibleNow(persisted, url);
  }

  /// Whether [url] is marked "not this server" for [serverId], in this run
  /// or on disk (the holder checks use this).
  ///
  /// With [primaryAddress] (the server's own), a mark on
  /// the primary does not count, as in [mayReceiveKey] and [current].
  Future<bool> isMarked(
    String serverId,
    String url, {
    String? primaryAddress,
  }) async {
    await _loadMarks(serverId);
    return ref.mounted &&
        url != primaryAddress &&
        _marksOf(serverId).contains(url);
  }

  /// Ends the "not this server" mark of [url] (it was proven this server
  /// again, or saved again): this run's and the one on disk.
  Future<void> unmark(String serverId, String url) async {
    _excluded[serverId]?.remove(url);
    _diskMarks[serverId]?.remove(url);
    await ref.read(addressMemoryProvider).clearExcluded(serverId, url);
    if (ref.mounted) ref.read(marksRevisionProvider.notifier).bump();
  }

  /// Whether the private [url] is off the phone's /24 while an eligible public
  /// or Tailscale address exists on this network.
  Future<bool> _lanBeatenHere(StashServer persisted, String url) async {
    LocalNetworkInfo net;
    try {
      net = await ref.read(localNetworkReadProvider)();
    } catch (_) {
      net = LocalNetworkInfo.unknown;
    }
    if (!ref.mounted) return true;
    final ServerAddress? a = ServerAddress.tryParse(url);
    final String? prefix = net.prefix;
    if (a != null && prefix != null && a.base.host.startsWith(prefix)) {
      return false;
    }
    final Set<String> confirmed =
        await ref.read(addressMemoryProvider).confirmed(persisted.id);
    if (!ref.mounted) return true;
    return eligibleAddresses(
      persisted,
      net: net,
      confirmed: confirmed,
      excluded: _excludedOf(persisted),
    ).any((String u) => addressKindOf(u) != AddressKind.lan);
  }

  /// Whether no other eligible address ranks above [url] on this network.
  Future<bool> _bestHere(StashServer persisted, String url) async {
    LocalNetworkInfo net;
    try {
      net = await ref.read(localNetworkReadProvider)();
    } catch (_) {
      net = LocalNetworkInfo.unknown;
    }
    if (!ref.mounted) return false;
    final AddressMemory memory = ref.read(addressMemoryProvider);
    final Set<String> confirmed = await memory.confirmed(persisted.id);
    final String? lastGood = await memory.lastGood(persisted.id);
    if (!ref.mounted) return false;
    final List<RankedAddress> ranked = rankAddresses(
      eligibleAddresses(
        persisted,
        net: net,
        confirmed: confirmed,
        excluded: _excludedOf(persisted),
      ),
      net: net,
      lastGood: lastGood,
    );
    return ranked.isEmpty || ranked.first.baseUrl == url;
  }

  /// The mark rule: a marked address gets no
  /// key. It may still be asked WITHOUT the key and without proxy
  /// settings (they can carry credentials): the identity probe needs
  /// neither. A strong "same" ends the mark. Once per address per run, off
  /// the resolve's path.
  void _reproveMarked(StashServer server) {
    for (final String url in _marksOf(server.id)) {
      if (url == server.persisted.primaryAddress) continue;
      if (!_reproved.add('${server.id}|$url')) continue;
      unawaited(_reproveWithoutKey(server, url));
    }
  }

  Future<void> _reproveWithoutKey(StashServer server, String url) async {
    try {
      final ServerAddressEntry? entry = server.allAddresses
          .where((ServerAddressEntry e) => e.baseUrl == url)
          .firstOrNull;
      final ServerAddress? address = ServerAddress.tryParse(url);
      if (entry == null || address == null) return;
      final IdentityCheck check = await checkSameServer(
        ref,
        server.id,
        ServerIdentityTarget(
          address: address,
          trustedCertSha256: address.isHttps ? entry.trustedCertSha256 : null,
        ),
      );
      if (!ref.mounted) return;
      if (check.verdict == IdentityVerdict.same && check.isStrong) {
        await unmark(server.id, url);
        // The address may be the better one again; the
        // session moves to it when it ranks first.
        if (ref.mounted) unawaited(resolve(server, restart: true));
      }
    } catch (_) {
      // Stays marked.
    }
  }

  /// Whether [url] is marked "not this server" for [serverId] (this run's marks
  /// and the ones last read from disk, without reading again). No caller in
  /// lib; kept for tests. A mark on a server's primary is ignored by the
  /// readers ([_markedFor]), and [_reproveMarked] skips it, so a stale one is
  /// never cleared, only ignored.
  bool isExcluded(String serverId, String url) =>
      _marksOf(serverId).contains(url);

  /// Marks [url] as "not this server" for this run (a post-connect identity
  /// check said so). The primary address cannot be marked.
  void exclude(StashServer server, String url) {
    if (url == server.primaryAddress) return;
    (_excluded[server.id] ??= <String>{}).add(url);
    // Kept on disk too, for a background run.
    unawaited(
      ref.read(addressMemoryProvider).markExcluded(server.id, url).then((_) {
        if (ref.mounted) ref.read(marksRevisionProvider.notifier).bump();
      }),
    );
  }

  /// Forgets what this run knows of [serverId] (its address in use, its
  /// "not this server" marks held in memory, a running race): the server was
  /// deleted, or one of its addresses was added or removed. The marks on disk
  /// stay until they end ([unmark], expiry); the next read loads them again.
  void forget(String serverId) {
    _generation[serverId] = (_generation[serverId] ?? 0) + 1;
    _races.remove(serverId)?.cancel();
    _inFlight.remove(serverId);
    _excluded.remove(serverId);
    _diskMarks.remove(serverId);
    _marksUnread.remove(serverId);
    if (state.containsKey(serverId)) {
      state = <String, String>{...state}..remove(serverId);
    }
  }

  /// Picks the address for [server]: ranks the eligible addresses and
  /// races them (staggered). Returns the address to use; the state changes
  /// only when it differs from the one in use. When nothing answers, the
  /// address in use stays while it is still eligible here, else the best
  /// ranked address for this network, else the primary.
  ///
  /// A call while another is running joins it, unless [restart] (a network
  /// change): then the running one is superseded (its race cancelled) and a
  /// new one starts.
  Future<String> resolve(StashServer server, {bool restart = false}) {
    final StashServer persisted = server.persisted;
    final String id = persisted.id;
    final Future<String>? running = _inFlight[id];
    if (running != null && !restart) return running;
    _races.remove(id)?.cancel();
    final int generation = (_generation[id] ?? 0) + 1;
    _generation[id] = generation;
    late final Future<String> run;
    run = _resolve(persisted, generation).whenComplete(() {
      if (identical(_inFlight[id], run)) _inFlight.remove(id);
    });
    _inFlight[id] = run;
    return run;
  }

  bool _superseded(String serverId, int generation) =>
      !ref.mounted || _generation[serverId] != generation;

  /// What a superseded resolve returns: the newer run's answer.
  Future<String> _newer(StashServer server) {
    if (!ref.mounted) return Future<String>.value(server.primaryAddress);
    return _inFlight[server.id] ??
        Future<String>.value(current(server) ?? server.primaryAddress);
  }

  Future<String> _resolve(StashServer server, int generation) async {
    LocalNetworkInfo net;
    try {
      net = await ref.read(localNetworkReadProvider)();
    } catch (_) {
      net = LocalNetworkInfo.unknown;
    }
    if (_superseded(server.id, generation)) return _newer(server);
    final AddressMemory memory = ref.read(addressMemoryProvider);
    // The foreground skips an address marked on disk too.
    await _loadMarks(server.id);
    final Set<String> confirmed = await memory.confirmed(server.id);
    final String? lastGood = await memory.lastGood(server.id);
    if (_superseded(server.id, generation)) return _newer(server);
    _reproveMarked(server);
    final List<RankedAddress> ranked = rankAddresses(
      eligibleAddresses(
        server,
        net: net,
        confirmed: confirmed,
        excluded: _excludedOf(server),
      ),
      net: net,
      lastGood: lastGood,
    );
    // Without an answer, the address in use stays only
    // while it is still eligible on this network; else the best address for
    // this network (never a LAN address on mobile data, never one marked
    // "not this server"), and the primary only when nothing is eligible.
    final String? now = current(server);
    final String fallback =
        now != null && ranked.any((RankedAddress r) => r.baseUrl == now)
        ? now
        : ranked.isNotEmpty
        ? ranked.first.baseUrl
        : server.primaryAddress;
    String picked = fallback;
    bool answered = false;
    if (ranked.length == 1) {
      // Nothing to choose between: no probe, no request.
      picked = ranked.first.baseUrl;
      answered = true;
    } else if (ranked.length > 1 && net.transport != NetworkTransport.none) {
      // No network at all: nothing can answer, so no race and no
      // wait; the session opens at once (cached reads, offline state).
      final AddressProbeFn probe = _probeFor(server);
      final AddressRace race = ref.read(addressProberProvider)(probe).race(
        ranked,
      );
      _races[server.id] = race;
      final AddressRaceResult result = await race.result;
      if (identical(_races[server.id], race)) _races.remove(server.id);
      if (_superseded(server.id, generation)) return _newer(server);
      final RankedAddress? winner = result.winner;
      if (winner != null) {
        picked = winner.baseUrl;
        answered = true;
      }
    }
    if (_superseded(server.id, generation)) return _newer(server);
    if (state[server.id] != picked) {
      state = <String, String>{...state, server.id: picked};
    }
    if (answered) unawaited(memory.setLastGood(server.id, picked));
    return picked;
  }

  /// The race's probe: the plain one, except that an address with its own
  /// reverse-proxy settings is asked with its headers, as the session will
  /// ask it. Each address's settings are read side by side with the
  /// race; a probe waits only for its own (the session reads the same
  /// cached values right after).
  AddressProbeFn _probeFor(StashServer server) {
    final Map<String, String?> certs = <String, String?>{
      for (final ServerAddressEntry e in server.allAddresses)
        e.baseUrl: e.trustedCertSha256,
    };
    String? certFor(RankedAddress a) => certs[a.baseUrl];
    final AddressProbeFn plain = ref.read(addressProbeProvider)(certFor);
    final CredentialStore store = ref.read(credentialStoreProvider);
    final ConnectionTester tester = ref.read(connectionTesterProvider);
    final Map<String, Future<ProxyHeaders>> headers =
        <String, Future<ProxyHeaders>>{};
    final List<ServerAddressEntry> all = server.allAddresses;
    for (int i = 0; i < all.length; i++) {
      final ServerAddress? a = ServerAddress.tryParse(all[i].baseUrl);
      if (a == null) continue;
      // Rule B: a marked address is asked without proxy headers
      // (they can carry credentials), as the plain probe asks.
      if (_markedFor(server, all[i].baseUrl)) continue;
      final Future<Result<ProxySettings>> read = i == 0
          ? store.readProxySettings(server.id)
          : store.readAddressProxySettings(server.id, a.id);
      headers[all[i].baseUrl] = read
          .then(
            (Result<ProxySettings> r) => ProxyHeaders.forServer(
              a,
              r.valueOrNull ?? ProxySettings.none,
            ),
          )
          .catchError((Object _) => ProxyHeaders.none);
    }
    return (RankedAddress address, Duration timeout, Future<void> abort) async {
      final ProxyHeaders h =
          await (headers[address.baseUrl] ??
              Future<ProxyHeaders>.value(ProxyHeaders.none));
      if (h.isEmpty) return plain(address, timeout, abort);
      return testerAddressProbe(
        tester.withProxy(h),
        trustedCertFor: certFor,
      )(address, timeout, abort);
    };
  }
}

final NotifierProvider<AddressInUse, Map<String, String>> addressInUseProvider =
    NotifierProvider<AddressInUse, Map<String, String>>(AddressInUse.new);

/// Counts every change of the "not this server" marks,
/// so [addressMarksProvider] reads again at once: the "Not used" line goes
/// the moment its mark ends.
class MarksRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final NotifierProvider<MarksRevision, int> marksRevisionProvider =
    NotifierProvider<MarksRevision, int>(MarksRevision.new);

/// The addresses of a server (by id) marked "not this server" now (the address
/// list says so). Read again when the address in use or the server list
/// changes.
final addressMarksProvider =
    FutureProvider.family<Set<String>, String>((Ref ref, String serverId) {
      ref.watch(addressInUseProvider);
      ref.watch(marksRevisionProvider);
      ref.watch(serversProvider);
      return ref.read(addressMemoryProvider).excluded(serverId);
    });

/// The phone's /24 now (null when unknown): captured when a proof is
/// answered, for [confirmAddressHere]'s `onlyOnPrefix`.
Future<String?> phonePrefixNow(Ref ref) async {
  try {
    return (await ref.read(localNetworkReadProvider)()).prefix;
  } catch (_) {
    return null;
  }
}

/// Remembers that [baseUrl] was proven to be [serverId] on the network the
/// phone is on now (a private address only counts there). Public and
/// Tailscale addresses need no such step.
///
/// [onlyOnPrefix]: the phone's /24 when the proof ran; when the
/// phone is on another one now, nothing is confirmed, since the proof said
/// nothing about this network.
Future<void> confirmAddressHere(
  Ref ref,
  String serverId,
  String baseUrl, {
  String? onlyOnPrefix,
}) async {
  final ServerAddress? a = ServerAddress.tryParse(baseUrl);
  if (a == null || addressKindOf(baseUrl) != AddressKind.lan) return;
  LocalNetworkInfo net;
  try {
    net = await ref.read(localNetworkReadProvider)();
  } catch (_) {
    return;
  }
  final String? prefix = net.prefix;
  if (prefix == null) return;
  if (onlyOnPrefix != null && onlyOnPrefix != prefix) return;
  await ref.read(addressMemoryProvider).confirm(serverId, a.origin, prefix);
}
