import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart'
    show AppLifecycleState, VoidCallback, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/logging.dart';
import '../../core/offline/connectivity.dart';
import '../../core/playback_activity.dart' show PlaybackActivity;
import '../../core/result.dart';
import '../../data/connection/connection_tester.dart';
import '../../data/connection/network_events.dart' show NetworkChange;
import '../../data/connection/credential_store.dart';
import '../../data/connection/login_service.dart';
import '../../data/connection/proxy_settings.dart';
import '../../data/connection/server_address.dart';
import '../../data/connection/server_registry.dart';
import '../../data/connection/stash_server.dart';
import '../../data/connection/subscription_probe.dart';
import '../../data/connection/tls_trust.dart';
import '../../data/graphql/schema_probe.dart' show SchemaProbeResult;
import '../../data/graphql/schema_snapshot_store.dart';
import '../../data/local/json_snapshot_store.dart'
    show
        JsonSnapshotStore,
        forgetSignInSnapshots,
        libraryCountsSnapshotName,
        queueSnapshotWrite,
        ratingSystemSnapshotName;
import '../../data/models/server_info.dart';
import '../../features/browse/state/library_counts.dart'
    show LibraryBooksMemory, libraryBooksMemoryProvider, libraryCountsProvider;
import '../../features/feed/state/feed_pending_queues.dart'
    show FeedPendingQueues, feedPendingQueuesProvider;
import 'address_adding.dart' show AddressProof, mayMergeServers, proveAddress;
import 'address_in_use.dart';
import 'feed_index_wipe.dart' show wipeServerFeedIndex;
import 'image_providers.dart' show wipeServerImages;
import 'video_start_providers.dart' show wipeServerVideoStarts;
import 'server_capabilities.dart';
import 'server_identity.dart'
    show
        ServerIdentity,
        IdentityCheck,
        IdentityVerdict,
        ServerIdentityTarget,
        checkSameServer,
        provenSameServer,
        rememberServerIdentity;
import 'server_merge.dart'
    show MergeOutcome, ServerMerger, serverMergerProvider, startupMergeResumeProvider;
import 'server_merge_run.dart' show mergeSavedServers;
import 'server_run.dart';
import 'server_session.dart';
import 'server_wipe.dart' show finishServerWipes, wipeBeforeAddingBack;
import 'snapshot_providers.dart' show jsonSnapshotStoreProvider;

// ---------------------------------------------------------------------------
// Services (overridable with fakes in tests — ADR-02).
// ---------------------------------------------------------------------------

/// The redacting logger (SECURITY-PRIVACY §3). Defaults to the app-wide
/// instance; override it to capture or silence logs.
final Provider<RedactingLogger> loggerProvider =
    Provider<RedactingLogger>((Ref ref) => logger);

final Provider<ServerRegistry> serverRegistryProvider =
    Provider<ServerRegistry>((Ref ref) => ServerRegistry());

final Provider<CredentialStore> credentialStoreProvider =
    Provider<CredentialStore>(
      // D129: one secure-storage read per key per process.
      (Ref ref) => CachingCredentialStore(SecureCredentialStore()),
    );

final Provider<ServerHttpClientFactory> serverHttpClientFactoryProvider =
    Provider<ServerHttpClientFactory>((Ref ref) => createServerHttpClient);

final Provider<ConnectionTester> connectionTesterProvider =
    Provider<ConnectionTester>((Ref ref) => ConnectionTester(
        httpClientFactory: ref.watch(serverHttpClientFactoryProvider)));

final Provider<LoginService> loginServiceProvider = Provider<LoginService>(
    (Ref ref) => LoginService(
        httpClientFactory: ref.watch(serverHttpClientFactoryProvider)));

final Provider<SubscriptionProbe> subscriptionProbeProvider =
    Provider<SubscriptionProbe>(
        (Ref ref) => const WebSocketSubscriptionProbe());

// ---------------------------------------------------------------------------
// Configured servers.
// ---------------------------------------------------------------------------

/// Configured servers plus the failure of the last load, if any.
class ServersState {
  const ServersState(this.registry, {this.loadFailure});
  final ServerRegistryState registry;
  final Failure? loadFailure;

  List<StashServer> get servers => registry.servers;
  StashServer? get active => registry.active;
}

/// Owns the server list and the active-server choice (A1, A12).
class ServersController extends AsyncNotifier<ServersState> {
  ServerRegistry get _registry => ref.read(serverRegistryProvider);
  CredentialStore get _credentials => ref.read(credentialStoreProvider);

  /// The start sweep of wiped servers while it runs (D221): a save waits
  /// for it ([wipeBeforeAddingBack]).
  Future<void>? _sweep;

  @override
  Future<ServersState> build() async {
    // Multi-address: a merge of two saved servers that an earlier run did
    // not finish ends first (once per app start), so the list read below
    // and every session after it see the merged result.
    await ref.read(startupMergeResumeProvider.future);
    final Result<ServerRegistryState> loaded = await _registry.load();
    if (loaded case Ok<ServerRegistryState>(:final value)) {
      // D221: what servers deleted with their data may have left behind
      // (a late write, an app killed half way) goes now.
      final Future<void> sweep = finishServerWipes(ref, _registry, value)
          .catchError((Object _) {});
      _sweep = sweep;
      unawaited(sweep.whenComplete(() {
        if (identical(_sweep, sweep)) _sweep = null;
      }));
    }
    return switch (loaded) {
      Ok<ServerRegistryState>(:final value) => ServersState(value),
      Err<ServerRegistryState>(:final failure) =>
        ServersState(ServerRegistryState.empty, loadFailure: failure),
    };
  }

  /// Saves a tested server and its API key, then makes it active.
  /// [replacingId] is the edited server's old id; when the address changed
  /// the old entry and its secrets are removed.
  ///
  /// [proxy] (D115) replaces the reverse-proxy settings; null keeps them.
  /// Kept settings follow an edited address only while its origin
  /// (scheme, host, port) stays the same: they are never sent anywhere
  /// else without the user entering them again.
  Future<Result<StashServer>> save({
    required ServerAddress address,
    required String name,
    String? apiKey,
    bool keepExistingKey = false,
    String? trustedCertSha256,
    String? replacingId,
    ProxySettings? proxy,
  }) async {
    // Multi-address: saving the same server again (a rename, a new key)
    // keeps its id and its extra addresses, also when its id is not the
    // hash of its primary address any more (an edited primary that was
    // proven the same server keeps the id, below).
    final ServerRegistryState? listed = state.value?.registry;
    final StashServer? replaced =
        replacingId == null ? null : listed?.byId(replacingId);
    final StashServer? existing = replaced?.primaryAddress == address.canonical
        ? replaced
        : listed?.servers
              .where((StashServer s) => s.primaryAddress == address.canonical)
              .firstOrNull;
    // An address another saved server already has is never taken over by a
    // save, before anything is written: an edit would
    // overwrite that entry and its key, an add would make a second entry of
    // one address. The screens offer the merge first. Saving the same
    // server again at its own primary address (an add of a saved address,
    // a rename, a new key) stays as it was.
    final StashServer? holder = listed?.servers
        .where(
          (StashServer s) =>
              s.id != replacingId &&
              s.allAddresses.any(
                (ServerAddressEntry e) => e.baseUrl == address.canonical,
              ),
        )
        .firstOrNull;
    if (holder != null &&
        !(replacingId == null && holder.primaryAddress == address.canonical)) {
      return Err(AddressSavedElsewhereFailure(holder.name));
    }
    // A server added at an address whose id another saved server holds (its
    // first address was edited and it kept its id) gets the next free id.
    // The entry being replaced counts too (D222): an unproven edit back to
    // the address whose hash is this server's id must not take that id and,
    // with it, the old id's settings, Feed files and queues without proof.
    String newId = address.id;
    for (int v = 2; existing == null && listed?.byId(newId) != null; v++) {
      newId = address.idVariant(v);
    }
    StashServer server = StashServer(
      id: existing?.id ?? newId,
      baseUrl: address.canonical,
      name: name.trim().isEmpty ? address.display : name.trim(),
      trustedCertSha256: trustedCertSha256,
      more: existing?.more ?? const <ServerAddressEntry>[],
    );
    // The key the user typed for this edit (not the
    // saved one read below).
    final String? typedKey = apiKey;
    if (replacingId != null && replacingId != server.id && keepExistingKey) {
      final Result<String?> old = await _credentials.readApiKey(replacingId);
      // A failed or timed-out read is not "no key": stop before anything
      // is deleted or purged, so the stored key survives.
      if (old case Err<String?>(:final failure)) return Err(failure);
      apiKey = old.valueOrNull;
      keepExistingKey = false;
    }
    // Kept proxy settings are read before anything is written: a failed or
    // timed-out read is not "none", and the purge below would lose them.
    ProxySettings? proxyToWrite = proxy;
    if (proxy == null && replacingId != null && replacingId != server.id) {
      final StashServer? old = state.value?.registry.byId(replacingId);
      if (old != null && old.address.origin == address.origin) {
        final Result<ProxySettings> kept =
            await _credentials.readProxySettings(replacingId);
        if (kept case Err<ProxySettings>(:final failure)) return Err(failure);
        proxyToWrite = kept.valueOrNull;
      } else {
        proxyToWrite = ProxySettings.none;
      }
    }
    // An extra address made the primary brings its own proxy
    // settings when none were entered (read before anything is written).
    ProxySettings? promotedProxy;
    ProxySettings? demotedProxy;
    String? promotedAddressId;
    if (replaced != null &&
        replacingId != server.id &&
        replaced.more.any(
          (ServerAddressEntry e) => e.baseUrl == address.canonical,
        )) {
      // The extra's own settings are read only when none
      // were passed (null = nothing retyped; an empty value = cleared).
      if (proxy == null) {
        final Result<ProxySettings> own = await _credentials
            .readAddressProxySettings(replacingId!, address.id);
        if (own case Err<ProxySettings>(:final failure)) return Err(failure);
        promotedProxy = own.valueOrNull ?? ProxySettings.none;
      }
      // The old primary stays as an extra, with its own
      // proxy settings (read now, written under its address id below).
      // Read whenever the typed address is
      // one of the server's own extras, also with proxy values typed for
      // the promoted one.
      final Result<ProxySettings> oldPrimary =
          await _credentials.readProxySettings(replacingId!);
      if (oldPrimary case Err<ProxySettings>(:final failure)) {
        return Err(failure);
      }
      demotedProxy = oldPrimary.valueOrNull ?? ProxySettings.none;
    }
    // D222 + multi-address (spec 2.1): an edited primary address keeps the
    // server's id, and with it its settings, Feed files and queued Feed /
    // For you actions, only when the new address is proven to be the same
    // Stash, proven before anything is written (a proof that fails in any
    // way is "not the same": then the new address is a new server and the
    // old id's data does not follow, as before). Not when the address is
    // already another saved server's (that is a merge, offered by the
    // screen).
    // Rule B: an address marked "not this server" is proven
    // without the key and the proxy settings, as in the add window.
    final bool proofKeyless =
        replaced != null &&
        replacingId != server.id &&
        !await ref
            .read(addressInUseProvider.notifier)
            .mayReceiveKey(replaced, address.canonical, userTyped: true);
    bool promotedFromExtra = false;
    final bool proofAsked =
        replaced != null &&
        replacingId != server.id &&
        (existing == null || existing.id == replacingId);
    // A marked address is proven without the SAVED key
    // and proxy, but with what the user typed for this edit: that was sent
    // to this address by the check already. (The edit screen never puts
    // saved proxy values into a marked address's [proxy].)
    final bool proven =
        proofAsked &&
        await _provesSame(
          replacingId!,
          server,
          apiKey: proofKeyless
              ? ((typedKey?.isEmpty ?? true) ? null : typedKey)
              : apiKey,
          proxy: proofKeyless
              ? (proxy ?? ProxySettings.none)
              : (promotedProxy ?? proxyToWrite ?? ProxySettings.none),
        );
    // A marked extra of the edited server that
    // could not be proven is not saved as a second server (the old key would
    // follow it, or the old server's data would be purged for a proof that
    // may only have lacked the key). Nothing is written.
    if (proofAsked &&
        !proven &&
        proofKeyless &&
        replaced.more.any(
          (ServerAddressEntry e) => e.baseUrl == address.canonical,
        )) {
      // The key is asked for only when none was
      // typed; with a typed key the proof simply failed.
      return (typedKey?.isEmpty ?? true)
          ? const Err(AddressKeyNeededFailure())
          : const Err(AddressNotProvenFailure());
    }
    // Any other marked address (a removed
    // extra whose mark stayed on disk, or one the user removed first) that
    // could not be proven is saved as a new server with ONLY what the user
    // typed: the old key and the old proxy never follow it. (Refusing here
    // would block a legitimate edit that points the server at a different
    // Stash.)
    if (proofAsked && !proven && proofKeyless) {
      apiKey = (typedKey?.isEmpty ?? true) ? null : typedKey;
      proxyToWrite = proxy ?? ProxySettings.none;
    }
    if (proven) {
      promotedFromExtra = replaced.more.any(
        (ServerAddressEntry e) => e.baseUrl == address.canonical,
      );
      if (promotedProxy != null) proxyToWrite = promotedProxy;
      // The promoted extra's own settings entry ends in every
      // promotion (its settings sit under the primary's key now, or were
      // replaced by what the user typed).
      if (promotedFromExtra) promotedAddressId = address.id;
      server = StashServer(
        id: replacingId,
        baseUrl: address.canonical,
        name: server.name,
        trustedCertSha256: trustedCertSha256,
        // The edit replaces the primary address; the others stay. An extra
        // made the primary leaves the old primary behind as an extra.
        more: <ServerAddressEntry>[
          if (promotedFromExtra)
            ServerAddressEntry(
              baseUrl: replaced.baseUrl,
              trustedCertSha256: replaced.trustedCertSha256,
            ),
          for (final ServerAddressEntry e in replaced.more)
            if (e.baseUrl != address.canonical) e,
        ],
      );
    }
    // D221: added back after a delete with its local data: whatever a late
    // write left of it is wiped first. After the reads above (a failed read
    // stops the save with the server still listed as wiped), before the
    // first write. A server that stays listed is not "added back".
    if (replacingId != server.id) {
      final Result<void> fresh = await wipeBeforeAddingBack(
        ref,
        _registry,
        server.id,
        sweep: _sweep,
      );
      if (fresh case Err<void>(:final failure)) return Err(failure);
    }
    // Adding a saved server again (its own primary address) with
    // no key typed keeps the key it has; only an edit that clears the key
    // (replacingId set) removes it.
    if (replacingId == null &&
        existing != null &&
        existing.id == server.id &&
        (apiKey == null || apiKey.isEmpty)) {
      keepExistingKey = true;
    }
    // The same for a server whose saved entry could not be read.
    if (replacingId == null &&
        existing == null &&
        (apiKey == null || apiKey.isEmpty) &&
        await _registry.leftOut(server.id)) {
      keepExistingKey = true;
    }
    if (!keepExistingKey) {
      final Result<void> keyResult = apiKey == null || apiKey.isEmpty
          ? await _credentials.deleteApiKey(server.id)
          : await _credentials.writeApiKey(server.id, apiKey);
      if (keyResult case Err<void>(:final failure)) return Err(failure);
    }
    if (proxyToWrite != null) {
      final Result<void> proxyResult =
          await _credentials.writeProxySettings(server.id, proxyToWrite);
      if (proxyResult case Err<void>(:final failure)) return Err(failure);
    }
    // The demoted old primary keeps its proxy under its
    // address id; a failed write stops the save before the registry changes.
    if (promotedAddressId != null &&
        demotedProxy != null &&
        demotedProxy.isNotEmpty) {
      final Result<void> demoted = await _credentials
          .writeAddressProxySettings(
            server.id,
            replaced!.address.id,
            demotedProxy,
          );
      if (demoted case Err<void>(:final failure)) return Err(failure);
    }
    // Added (again): its library book takes answers once more.
    ref.read(libraryBooksMemoryProvider).unforget(server.id);
    // And its Feed queues take entries again (empty: cleared on delete).
    ref.read(feedPendingQueuesProvider).unforget(server.id);
    Result<ServerRegistryState> saved = await _registry.upsert(server);
    if (saved case Err<ServerRegistryState>(:final failure)) {
      return Err(failure);
    }
    if (promotedAddressId != null) {
      // Its settings now sit under the primary's key.
      await _credentials.writeAddressProxySettings(
        server.id,
        promotedAddressId,
        ProxySettings.none,
      );
    }
    // A strong proof ends the
    // "not this server" mark of the proven address in every path (a promoted
    // extra, or an edit to a removed extra whose mark stayed on disk), so it
    // is never locked out and a later demotion never makes it a marked extra.
    if (proven) {
      await ref
          .read(addressInUseProvider.notifier)
          .unmark(server.id, address.canonical);
    }
    // An edited server's addresses changed: what this run knew of them goes.
    if (replacingId != null) {
      ref.read(addressInUseProvider.notifier).forget(replacingId);
    }
    if (replacingId != null && replacingId != server.id) {
      final FeedPendingQueues queues = ref.read(feedPendingQueuesProvider);
      // Not proven the same (a proven one kept its id): the old address's
      // Feed queues go as on [delete] (A10), refused before its Feed is
      // torn down, dropped once it is removed.
      queues.forget(replacingId);
      // Started now, waited for before the old server is removed (a wait
      // here would hold up the purge below).
      final ServerMerger merger = ref.read(serverMergerProvider);
      final bool dropFirst = merger.mergeMayBeInvolved;
      final Future<void> journalDropped = merger.dropJournalFor(replacingId);
      if (dropFirst) await journalDropped;
      await _credentials.purgeServer(replacingId);
      await journalDropped;
      saved = await _registry.remove(replacingId);
      if (saved.isOk) {
        queues.clearServer(replacingId);
      } else {
        queues.unforget(replacingId);
        if (queues.hasAny(replacingId)) queues.onQueued?.call();
      }
    }
    saved = await _registry.setActive(server.id);
    return _apply(saved).map((_) => server);
  }

  /// D222: whether [next] is proven to be the Stash that was [oldId],
  /// asked with the key and proxy settings this save gives [next] (the
  /// values in hand, not a re-read of storage). The remembered identity
  /// stays with the id, which a proven edit keeps.
  ///
  /// "Same" is the same database: a restored copy of that database at the
  /// new address counts as the same Stash (its ids name the same items, so
  /// the queued actions mean the same there). See [ServerIdentity].
  Future<bool> _provesSame(
    String oldId,
    StashServer next, {
    required String? apiKey,
    required ProxySettings proxy,
  }) async {
    final ServerIdentityTarget target = ServerIdentityTarget(
      address: next.address,
      apiKey: apiKey,
      proxyHeaders: ProxyHeaders.forServer(next.address, proxy),
      trustedCertSha256: next.trustedCertSha256,
    );
    return provenSameServer(ref, oldId, target);
  }

  /// Merges the saved server [mergedId] into [survivorId] (multi-address):
  /// call it only after the identity proof said "same server" (or the user
  /// said yes to "Same server?" for an unknown one). The Feed of both is
  /// closed first, the list is read again after (also on a failure), and an
  /// interrupted merge continues at the next start. See
  /// [mergeSavedServers].
  ///
  /// [provenAddress] is the address the identity proof (or the user's yes)
  /// just reached. After the merge, that address is confirmed on
  /// the network the phone was on when the merge was asked (and still is),
  /// the same rule [addAddress] uses; without it a merged LAN address would
  /// never be used (an extra LAN address needs a confirmed pair) and the
  /// app would stay on Tailscale at home. The merged server's own primary
  /// is not confirmed: this flow never proved it here.
  Future<Result<MergeOutcome>> mergeInto(
    String survivorId,
    String mergedId, {
    String? provenAddress,
    String? proofPrefix,
    // RULE A at the door. A merge runs only when
    // both servers have a strong "same" proof at the address; a missing
    // proof is not one.
    required AddressProof? survivorProof,
    required AddressProof? mergedProof,
  }) async {
    if (survivorProof == null ||
        mergedProof == null ||
        !mayMergeServers(survivorProof, mergedProof)) {
      return const Err(UnknownFailure('The servers are not proven the same'));
    }
    // D221: the start sweep ends first, as for a delete.
    final Future<void>? sweep = _sweep;
    if (sweep != null) await sweep;
    // The proof was answered on this network; the pair is confirmed
    // only for the address the proof reached (the merged server's own
    // primary was never proven from here: spec 2.3), and only on the /24 the
    // proof ran on (the proof's own prefix when given; ""
    // means the network changed while it ran, so nothing is confirmed).
    final String? prefixNow = proofPrefix ??
        (provenAddress == null ? null : await phonePrefixNow(ref));
    // The pair is written BEFORE the merge starts. The merge
    // refreshes the server list, which can rebuild the session before a
    // later write; and a merge the app is killed in is finished by the
    // start-up resume, which knows nothing of the proof. A pair for an
    // address the survivor does not list yet is never used (only listed
    // addresses are ranked), and an address that is added later is proven
    // again by its own flow.
    if (provenAddress != null && prefixNow != null) {
      await confirmAddressHere(
        ref,
        survivorId,
        provenAddress,
        onlyOnPrefix: prefixNow,
      );
    }
    final Result<MergeOutcome> result = await mergeSavedServers(
      ref,
      survivorId,
      mergedId,
      refreshServers: ref.invalidateSelf,
    );
    if (result.isOk && ref.mounted) {
      // A strong proof ends a stale "not this server" mark
      // of the proven address (S's own, or one copied from L).
      if (provenAddress != null) {
        await ref
            .read(addressInUseProvider.notifier)
            .unmark(survivorId, provenAddress);
      }
    }
    if (result.isOk && ref.mounted) {
      // The survivor has new addresses: the next session races again.
      ref.read(addressInUseProvider.notifier)
        ..forget(survivorId)
        ..forget(mergedId); // an id added again starts fresh
    }
    return result;
  }

  /// Adds [entry] as another address of [serverId] (multi-address): the
  /// same server, another way in. [proxy] are the reverse-proxy settings of
  /// that address only (saved under the address id, never the primary's).
  /// An address the server already has is not added again; it is only
  /// confirmed on the network the phone is on now (a LAN address checked
  /// again after a router change). An address another saved server
  /// has is refused ([AddressSavedElsewhereFailure]): that is a merge.
  ///
  /// Call it only after the address was proven this server (or the user
  /// said yes to "Same server?").
  Future<Result<StashServer>> addAddress(
    String serverId,
    ServerAddressEntry entry, {
    ProxySettings? proxy,
    String? confirmOnlyOnPrefix,
  }) async {
    final StashServer? server = state.value?.registry.byId(serverId);
    if (server == null) return const Err(UnknownFailure('Unknown server'));
    final ServerAddress? address = ServerAddress.tryParse(entry.baseUrl);
    if (address == null) return const Err(UnknownFailure('Unusable address'));
    final StashServer? holder = state.value?.registry.servers
        .where(
          (StashServer s) =>
              s.id != serverId &&
              s.allAddresses.any(
                (ServerAddressEntry e) => e.baseUrl == address.canonical,
              ),
        )
        .firstOrNull;
    if (holder != null) return Err(AddressSavedElsewhereFailure(holder.name));
    final StashServer next = server.withAddedAddress(entry);
    if (next.more.length == server.more.length) {
      // A listed address checked again with a newly trusted
      // certificate takes the new pin (its old one would fail TLS).
      // The entry is what the check just needed. An extra
      // address whose certificate became publicly trusted (no pin needed
      // now) drops its old pin, which would fail TLS. The primary's pin is
      // only ever replaced by a new one.
      final String? pin = entry.trustedCertSha256;
      StashServer? repinned;
      if (server.baseUrl == entry.baseUrl) {
        if (pin != null && server.trustedCertSha256 != pin) {
          repinned = server.copyWith(trustedCertSha256: pin);
        }
      } else if (server.more.any(
        (ServerAddressEntry e) =>
            e.baseUrl == entry.baseUrl && e.trustedCertSha256 != pin,
      )) {
        repinned = server.copyWith(
          more: <ServerAddressEntry>[
            for (final ServerAddressEntry e in server.more)
              e.baseUrl == entry.baseUrl ? entry : e,
          ],
        );
      }
      if (repinned != null) {
        final Result<ServerRegistryState> saved = await _registry.upsert(
          repinned,
        );
        if (saved case Err<ServerRegistryState>(:final failure)) {
          return Err(failure);
        }
        _apply(saved);
      }
      // A typed proxy for a listed address is saved too (the
      // check and the proof used it): the primary's own key, or the
      // address's.
      if (proxy != null && proxy.isNotEmpty) {
        final Result<void> written = server.baseUrl == entry.baseUrl
            ? await _credentials.writeProxySettings(serverId, proxy)
            : await _credentials.writeAddressProxySettings(
                serverId,
                address.id,
                proxy,
              );
        if (written case Err<void>(:final failure)) return Err(failure);
      }
      // This run's mark ends too.
      await ref
          .read(addressInUseProvider.notifier)
          .unmark(serverId, entry.baseUrl);
      await confirmAddressHere(
        ref,
        serverId,
        entry.baseUrl,
        onlyOnPrefix: confirmOnlyOnPrefix,
      );
      return Ok(repinned ?? server);
    }
    if (proxy != null && proxy.isNotEmpty) {
      final Result<void> written =
          await _credentials.writeAddressProxySettings(
              serverId, address.id, proxy);
      if (written case Err<void>(:final failure)) return Err(failure);
    }
    final Result<ServerRegistryState> saved = await _registry.upsert(next);
    if (saved case Err<ServerRegistryState>(:final failure)) {
      return Err(failure);
    }
    await ref
        .read(addressInUseProvider.notifier)
        .unmark(serverId, entry.baseUrl);
    // Where the phone is now, the address proved to be this server.
    await confirmAddressHere(
      ref,
      serverId,
      entry.baseUrl,
      onlyOnPrefix: confirmOnlyOnPrefix,
    );
    // A new address may be the better one here: the next session races.
    ref.read(addressInUseProvider.notifier).forget(serverId);
    return _apply(saved).map((_) => next);
  }

  /// Whether the server at [target] is the saved server [serverId]; see
  /// [proveAddress]. For the add-address window and the add-server offer.
  Future<AddressProof> proveAddressOf(
    String serverId,
    ServerIdentityTarget target,
  ) async {
    // The phone's /24 when the proof ran (the same before and
    // after it; else none), for the merge's pair confirmation.
    final String? before = await phonePrefixNow(ref);
    final AddressProof proof = await proveAddress(ref, serverId, target);
    final String? after = await phonePrefixNow(ref);
    return proof.withPrefix(before == after ? after : '');
  }

  /// Removes the extra address [baseUrl] of [serverId] and its own proxy
  /// settings. The primary address cannot be removed this way.
  Future<Result<void>> removeAddress(String serverId, String baseUrl) async {
    final StashServer? server = state.value?.registry.byId(serverId);
    if (server == null) return const Err(UnknownFailure('Unknown server'));
    final ServerAddress? address = ServerAddress.tryParse(baseUrl);
    final StashServer next = server.withoutAddress(baseUrl);
    if (address == null || next.more.length == server.more.length) {
      return const Ok<void>(null);
    }
    final Result<ServerRegistryState> saved = await _registry.upsert(next);
    if (saved case Err<ServerRegistryState>(:final failure)) {
      return Err(failure);
    }
    await _credentials.writeAddressProxySettings(
        serverId, address.id, ProxySettings.none);
    ref.read(addressInUseProvider.notifier).forget(serverId);
    return _apply(saved);
  }

  Future<Result<void>> switchTo(String serverId) async =>
      _apply(await _registry.setActive(serverId));

  /// Deletes a server. Its secrets are always purged; [wipeLocalData] also
  /// removes its per-server preferences and cached data (A1/A10).
  Future<Result<void>> delete(String serverId,
      {required bool wipeLocalData}) async {
    // D221: the start sweep ends first (it never throws, see build), before
    // anything of the server is removed, so it never unmarks or wipes this
    // server from a listing this delete changes. With no sweep running
    // there is no wait at all: the queues below close in this same turn.
    final Future<void>? sweep = _sweep;
    if (sweep != null) await sweep;
    // First of all: the library book drops this server's numbers and takes
    // no more answers for it (no write may recreate a wiped file).
    final LibraryBooksMemory library = ref.read(libraryBooksMemoryProvider)
      ..forget(serverId);
    if (ref.exists(libraryCountsProvider)) {
      ref.read(libraryCountsProvider.notifier).forget(serverId);
    }
    // Its Feed queues (likes and state edits not saved yet) refuse new
    // entries before the active Feed is torn down by the delete (its spill
    // is dropped); what was queued stays until the delete went through.
    ref.read(feedPendingQueuesProvider).forget(serverId);
    // An unfinished merge that names this server ends here, so a
    // different Stash added back at the same address is never merged by it.
    // Started in this same turn (the merger runs it in its own order) but
    // waited for only below, before anything of the server is removed: the
    // forgets above and the purge below must not wait on preferences.
    // When a merge runs or a journal may exist, the drop is
    // waited for before the purge (a crash between them would resume a merge
    // of a server whose key is gone, and a running merge would lose the key
    // under it). Usually neither exists: no wait, the purge starts at once.
    // (A purge that fails afterwards leaves both servers listed with the
    // merge ended; nothing is lost.)
    final ServerMerger merger = ref.read(serverMergerProvider);
    final bool dropFirst = merger.mergeMayBeInvolved;
    final Future<void> journalDropped = merger.dropJournalFor(serverId);
    if (dropFirst) await journalDropped;
    final Result<void> purge = await _credentials.purgeServer(serverId);
    if (purge case Err<void>(:final failure)) {
      _unforgetLibrary(library, serverId);
      return Err(failure);
    }
    await journalDropped;
    // Its secrets are gone, so is what was read with them (folder tree).
    // The library book's file waits until the delete has gone through, so
    // a delete that fails below can read it back intact.
    unawaited(forgetSignInSnapshots(
      ref.read(jsonSnapshotStoreProvider),
      serverId,
      keep: const <String>{libraryCountsSnapshotName},
    ));
    bool addedMark = false;
    if (wipeLocalData) {
      // D221: the server stays in the wiped list until it is added again,
      // so what a late write leaves is wiped again (server_wipe.dart).
      final Result<bool> marked = await _registry.markWiped(serverId);
      if (marked case Err<bool>(:final failure)) {
        _unforgetLibrary(library, serverId);
        return Err(failure);
      }
      // N4: only a mark this call added is taken back on a failure (an
      // earlier delete's mark stays).
      addedMark = marked.valueOrNull ?? false;
      final Result<void> wipe = await _registry.wipeServerData(serverId);
      if (wipe case Err<void>(:final failure)) {
        if (addedMark) unawaited(_registry.unmarkWiped(serverId));
        _unforgetLibrary(library, serverId);
        return Err(failure);
      }
      // Its cached thumbnails too (images/<serverId>/, A10), in the
      // background: file deletion never holds up the server list.
      unawaited(wipeServerImages(ref, serverId));
      // And its cached video starts (video_start/<serverId>/, D44).
      unawaited(wipeServerVideoStarts(ref, serverId));
    }
    final Result<void> removed = _apply(await _registry.remove(serverId));
    if (!removed.isOk) {
      if (addedMark) unawaited(_registry.unmarkWiped(serverId));
      _unforgetLibrary(library, serverId);
    } else {
      // The delete went through: its queued Feed edits and likes are
      // server-side intent, dropped wiped or not (they would come back if
      // the server were added again at the same address, A10).
      ref.read(feedPendingQueuesProvider).clearServer(serverId);
      // Which address it was reached at, and its "not this server" marks,
      // go too: added again, it starts fresh.
      ref.read(addressInUseProvider.notifier).forget(serverId);
      // Its library book goes too (deleted with
      // the local data, else emptied like the other sign-in snapshots).
      final JsonSnapshotStore store = ref.read(jsonSnapshotStoreProvider);
      // D221: deleted with the local data, every snapshot that can show its
      // content goes (wipedSnapshotNames), and no later write brings one
      // back.
      unawaited(
        wipeLocalData
            ? forgetSignInSnapshots(store, serverId, wipe: true)
            : queueSnapshotWrite(
                store,
                libraryCountsSnapshotName,
                serverId,
                () => store.write(
                  libraryCountsSnapshotName,
                  serverId,
                  const <String, Object?>{},
                ),
              ),
      );
    }
    // Its Feed index files too, once the server is gone (so a Feed index
    // open for it has been closed by the switch away from it).
    if (wipeLocalData && removed.isOk) {
      unawaited(wipeServerFeedIndex(ref, serverId));
    }
    return removed;
  }

  /// A delete failed: the book takes answers again and, when the server is
  /// the shown one, reads its intact file once more.
  /// Its Feed queues take entries again, with what was queued kept.
  void _unforgetLibrary(LibraryBooksMemory library, String serverId) {
    library.unforget(serverId);
    final FeedPendingQueues queues = ref.read(feedPendingQueuesProvider)
      ..unforget(serverId);
    if (queues.hasAny(serverId)) queues.onQueued?.call();
    if (ref.exists(libraryCountsProvider)) {
      ref.read(libraryCountsProvider.notifier).unforget(serverId);
    }
  }

  /// Signs out of a server (A12): removes the saved API key. With
  /// [revokeOnServer] the key is first invalidated server-side through
  /// `generateAPIKey(clear: true)` — every client using it loses access.
  Future<Result<void>> signOut(String serverId,
      {bool revokeOnServer = false}) async {
    final StashServer? saved = state.value?.registry.byId(serverId);
    if (saved == null) return const Err(UnknownFailure('Unknown server'));
    // The revoke goes to the address the session is at, with that
    // address's own proxy settings (the primary may be out of reach).
    // (Read from the address state: the session provider depends on this
    // controller and may not be read from it.)
    // The remembered address counts only while it is
    // still eligible on the network the phone is on now (spec 2.3); else
    // the primary, as before multi-address.
    final AddressInUse inUse = ref.read(addressInUseProvider.notifier);
    final String? eligibleUrl = revokeOnServer
        ? await inUse.currentEligible(saved)
        : null;
    final StashServer server =
        (eligibleUrl == null ? null : saved.atAddress(eligibleUrl)) ?? saved;
    // Rule B: the key is revoked only at an address
    // that may have it here, the primary included. Nothing is purged then:
    // a key left live on the server must not look signed out.
    if (revokeOnServer &&
        saved.more.isNotEmpty &&
        !await inUse.mayReceiveKey(saved, server.baseUrl)) {
      return const Err(OfflineFailure());
    }
    if (!ref.mounted) return const Err(UnknownFailure('Closed'));
    if (revokeOnServer) {
      // An unread key is not "no key": skipping the revoke and purging
      // would leave a live key on the server that the user asked to reset.
      final Result<String?> read = await _credentials.readApiKey(serverId);
      if (read case Err<String?>(:final failure)) return Err(failure);
      final String? key = read.valueOrNull;
      if (key != null && key.isNotEmpty) {
        final Result<void> revoked =
            await ref
                .read(loginServiceProvider)
                .withProxy(
                    await readProxyHeaders(_credentials, server))
                .revokeApiKeyOnServer(
                  address: server.address,
                  apiKey: key,
                  trustedCertSha256: server.trustedCertSha256,
                );
        if (revoked case Err<void>(:final failure)) return Err(failure);
      }
    }
    final Result<void> purge = await _credentials.purgeServer(serverId);
    if (purge case Err<void>(:final failure)) return Err(failure);
    // The open session still holds the old key: reopen it without one.
    ref.read(credentialsRevisionProvider.notifier).bump(serverId);
    return const Ok<void>(null);
  }

  /// Removes the per-server self-signed certificate exception (A5).
  Future<Result<void>> revokeCertificateTrust(String serverId) async {
    final StashServer? server = state.value?.registry.byId(serverId);
    if (server == null) return const Err(UnknownFailure('Unknown server'));
    return _apply(await _registry
        .upsert(server.copyWith(trustedCertSha256: null)));
  }

  Result<void> _apply(Result<ServerRegistryState> result) {
    switch (result) {
      case Ok<ServerRegistryState>(:final value):
        state = AsyncData<ServersState>(ServersState(value));
        return const Ok<void>(null);
      case Err<ServerRegistryState>(:final failure):
        return Err<void>(failure);
    }
  }
}

final AsyncNotifierProvider<ServersController, ServersState> serversProvider =
    AsyncNotifierProvider<ServersController, ServersState>(
        ServersController.new);

/// The active server, or null (no server configured / none chosen).
final Provider<StashServer?> activeServerProvider = Provider<StashServer?>(
    (Ref ref) => ref.watch(
        serversProvider.select((AsyncValue<ServersState> s) => s.value?.active)));

/// Bumped whenever saved credentials change outside a server switch, so
/// the session reopens with the current key.
class CredentialsRevision extends Notifier<int> {
  @override
  int build() => 0;

  /// [serverId] = whose credentials changed: its sign-in snapshots (the
  /// task folder picker's tree) are emptied on disk too, even when nothing
  /// that watches this revision is alive (D113.2 r1 P3-5).
  void bump([String? serverId]) {
    state++;
    if (serverId != null) {
      unawaited(
        forgetSignInSnapshots(ref.read(jsonSnapshotStoreProvider), serverId),
      );
    }
  }
}

final NotifierProvider<CredentialsRevision, int> credentialsRevisionProvider =
    NotifierProvider<CredentialsRevision, int>(CredentialsRevision.new);

// ---------------------------------------------------------------------------
// Session scope.
// ---------------------------------------------------------------------------

int _sessionsOpened = 0;

/// Schema probe answers kept per server / version / build hash (B2-8).
/// The app overrides this with [appSchemaSnapshotStore] (on disk, see
/// `main.dart`); the default keeps them in memory only, so a widget test
/// never waits on a platform folder.
final Provider<SchemaSnapshotStore> schemaSnapshotStoreProvider =
    Provider<SchemaSnapshotStore>((Ref ref) => MemorySchemaSnapshotStore());

/// The on-disk store in the app support folder's `schema/`.
SchemaSnapshotStore appSchemaSnapshotStore() => FileSchemaSnapshotStore(
  () async => Directory(
    '${(await getApplicationSupportDirectory()).path}'
    '${Platform.pathSeparator}schema',
  ),
);

/// The session for the active server. Changing the active server (or its
/// address/trust) rebuilds this provider: the previous session is disposed
/// first, which aborts its in-flight requests and drops late responses.
final FutureProvider<ServerSession?> serverSessionProvider =
    FutureProvider<ServerSession?>((Ref ref) async {
  final StashServer? saved = ref.watch(activeServerProvider);
  ref.watch(credentialsRevisionProvider);
  final ServerRun run = ref.read(serverRunProvider)..opened(saved?.id);
  if (saved == null) return null;
  final RedactingLogger log = ref.read(loggerProvider);
  ServerSession? created;
  ref.onDispose(() {
    run.sessionClosing();
    created?.dispose();
  });
  // Multi-address (A5): a server with extra addresses is reached at the
  // address that answers best now; the session gets a copy of the server at
  // that address (same id). A one-address server skips all of this: no
  // probe, no extra await, the saved server as it is.
  final StashServer server = saved.more.isEmpty
      ? saved
      : await _serverAtBestAddress(ref, saved);
  if (!ref.mounted) return null;
  final CredentialStore store = ref.read(credentialStoreProvider);
  // Read side by side with the key: the session opens no later than before.
  final String? proxyAddressId = server.proxyAddressId;
  final Future<Result<ProxySettings>> proxyRead = proxyAddressId == null
      ? store.readProxySettings(server.id)
      : store.readAddressProxySettings(server.id, proxyAddressId);
  final Result<String?> key = await store.readApiKey(server.id);
  final Result<ProxySettings> proxy = await proxyRead;
  if (!ref.mounted) return null;
  if (key case Err<String?>(:final failure)) {
    log.warn('Opening session without a key: ${failure.id}');
  }
  if (proxy case Err<ProxySettings>(:final failure)) {
    log.warn('Proxy settings unreadable: ${failure.id}');
  }
  if (key.failureOrNull is TimeoutFailure ||
      proxy.failureOrNull is TimeoutFailure) {
    _rereadCredentials(ref, store, server.id, log, proxyAddressId);
  }
  // A private (LAN) address that may not receive the key
  // here (the resolve's last resort is the primary, also on mobile data)
  // gets none: the session opens without it, and the next network change
  // opens it again.
  // Rule B: the key and the proxy headers go only to an address
  // that may have them here (never a marked one, never a private one that is
  // not eligible on this network).
  String? apiKey = key.valueOrNull;
  ProxyHeaders proxyHeaders = ProxyHeaders.forServer(
    server.address,
    proxy.valueOrNull ?? ProxySettings.none,
  );
  bool keyWithheld = false;
  if (saved.more.isNotEmpty &&
      !await ref
          .read(addressInUseProvider.notifier)
          .mayReceiveKey(saved, server.baseUrl)) {
    apiKey = null;
    proxyHeaders = ProxyHeaders.none;
    keyWithheld = true;
  }
  if (!ref.mounted) return null;
  created = ServerSession(
    server: server,
    apiKey: apiKey,
    proxyHeaders: proxyHeaders,
    sessionId: '${server.id}#${++_sessionsOpened}',
    httpClientFactory: ref.read(serverHttpClientFactoryProvider),
    log: log,
    schemaSnapshotStore: ref.read(schemaSnapshotStoreProvider),
    credentialsUnread: !key.isOk || !proxy.isOk,
    keyWithheld: keyWithheld,
  );
  _retryOnReturn(ref, created);
  if (saved.more.isNotEmpty) {
    _watchAddressTriggers(
      ref,
      saved,
      server,
      created,
      apiKey,
      keyWithheld: keyWithheld,
    );
  }
  return created;
});

/// The saved multi-address [saved] as a copy at the address to use now
/// (the one in use, else the race's winner). The session is not given a
/// copy whose address is not one of the server's.
Future<StashServer> _serverAtBestAddress(Ref ref, StashServer saved) async {
  final AddressInUse inUse = ref.read(addressInUseProvider.notifier);
  // The remembered address is used only while it is still eligible
  // on the network the phone is on now; else the rank and pair rule run.
  final String url =
      await inUse.currentEligible(saved) ?? await inUse.resolve(saved);
  return saved.atAddress(url) ?? saved;
}

/// While [session] can't reach its server (and only then), the app coming
/// back to the foreground or the phone's network changing tries again at
/// once ([QuietRetry.nudge]), on every server.
void _retryOnReturn(Ref ref, ServerSession session) {
  final List<StreamSubscription<Object?>> signals =
      <StreamSubscription<Object?>>[];
  void stop() {
    for (final StreamSubscription<Object?> s in signals) {
      unawaited(s.cancel());
    }
    signals.clear();
  }

  void follow(ConnectivityState state) {
    if (state == ConnectivityState.online) return stop();
    if (signals.isNotEmpty || !ref.mounted) return;
    try {
      WidgetsBinding.instance;
    } catch (_) {
      return; // No app around the session: nothing to listen to.
    }
    signals.add(
      ref.read(addressLifecycleProvider)().listen((AppLifecycleState s) {
        if (s == AppLifecycleState.resumed) session.quietRetry.nudge();
      }),
    );
    signals.add(
      ref
          .read(networkEventsProvider)
          .changes
          .listen((NetworkChange _) => session.quietRetry.nudge()),
    );
  }

  final StreamSubscription<ConnectivityState> sub = session.connectivity.changes
      .listen(follow);
  ref.onDispose(() {
    unawaited(sub.cancel());
    stop();
  });
}

/// Re-probe triggers while the session of a multi-address server is open
/// (spec 2.3; no timer): the app returns to the foreground, the live session
/// loses the server, the phone's network changes. A probe that keeps the
/// address changes nothing; a different address rebuilds this session. All
/// subscriptions end with the session.
void _watchAddressTriggers(
  Ref ref,
  StashServer saved,
  StashServer used,
  ServerSession session,
  String? apiKey, {
  bool keyWithheld = false,
}) {
  final AddressInUse inUse = ref.read(addressInUseProvider.notifier);
  // The identity check ran once, at connect. A probe that keeps an
  // extra address (resume, offline, network change) checks again, at most
  // once a minute, so another Stash that took the address over (a LAN IP
  // handed to another box) does not keep the key for the whole session.
  DateTime? lastVerified;
  void reprobe({bool restart = false, bool offline = false}) {
    if (!ref.mounted) return;
    // A session opened without the key (an address that may not
    // have it here) opens again on a network change or resume. Not on its own
    // "offline" event, which a keyless session would hit again at once (a
    // rebuild loop).
    if (keyWithheld) {
      if (!offline) ref.invalidateSelf();
      return;
    }
    unawaited(
      inUse
          .resolve(saved, restart: restart)
          .catchError((Object _) => used.baseUrl)
          .then((String picked) {
            if (!ref.mounted || session.isDisposed) return;
            if (picked != used.baseUrl || !used.isOnExtraAddress) return;
            final DateTime now = DateTime.now();
            final DateTime? last = lastVerified;
            if (last != null && now.difference(last) < const Duration(minutes: 1)) {
              return;
            }
            lastVerified = now;
            unawaited(_verifyExtraAddress(ref, saved, used, session, apiKey));
          }),
    );
  }

  // Spec 2.3: a switch never interrupts a healthy stream. While
  // a video plays the new address waits; the session moves when nothing
  // plays any more (paused, ended, closed, or failed: a failed stream counts
  // as stopped, so a connection loss still switches).
  final PlaybackActivity playback = ref.read(playbackActivityProvider);
  VoidCallback? waiting;
  bool checkingWait = false;
  void stopWaiting() {
    final VoidCallback? w = waiting;
    if (w != null) playback.removeListener(w);
    waiting = null;
  }

  void moveIfStillWanted() {
    if (!ref.mounted) return;
    final String? next = ref.read(addressInUseProvider)[saved.id];
    if (next != null && next != used.baseUrl) ref.invalidateSelf();
  }

  // A switch that waits for playback re-checks the old
  // address on every network change and resume; one that is no longer
  // eligible (another Wi-Fi, mobile data) must not keep the key, so the
  // session moves at once.
  bool recheckAfterCheck = false;
  void recheckWait() {
    // A change that arrives while the first check runs
    // is checked again when that one ends.
    if (checkingWait) recheckAfterCheck = true;
    if (waiting == null) return;
    unawaited(
      inUse.isEligibleNow(saved, used.baseUrl).then((bool stillOk) {
        if (stillOk || waiting == null) return;
        if (!ref.mounted || session.isDisposed) return;
        stopWaiting();
        moveIfStillWanted();
      }),
    );
  }

  ref.listen<String?>(
    addressInUseProvider.select((Map<String, String> m) => m[saved.id]),
    (String? _, String? next) {
      if (next == null || next == used.baseUrl) return;
      if (!playback.anyPlaying) {
        stopWaiting();
        ref.invalidateSelf();
        return;
      }
      if (waiting != null || checkingWait) return;
      void onPlayback() {
        if (playback.anyPlaying) return;
        stopWaiting();
        moveIfStillWanted();
      }

      // Wait only when the address in use is still
      // eligible here (an upgrade); one that lost eligibility (another
      // network, marked "not this server") must not keep the key, so the
      // session moves at once.
      checkingWait = true;
      unawaited(
        inUse.isEligibleNow(saved, used.baseUrl).then((bool stillOk) {
          checkingWait = false;
          if (!ref.mounted || session.isDisposed) return;
          final String? now = ref.read(addressInUseProvider)[saved.id];
          if (now == null || now == used.baseUrl) return;
          if (!stillOk || !playback.anyPlaying) {
            stopWaiting();
            ref.invalidateSelf();
            return;
          }
          if (waiting != null) return;
          waiting = onPlayback;
          playback.addListener(onPlayback);
          if (recheckAfterCheck) {
            recheckAfterCheck = false;
            recheckWait();
          }
        }),
      );
    },
  );
  ref.onDispose(stopWaiting);
  final List<StreamSubscription<Object?>> subs = <StreamSubscription<Object?>>[
    session.connectivity.changes.listen((ConnectivityState s) {
      if (s == ConnectivityState.offline) reprobe(offline: true);
    }),
    ref.read(addressLifecycleProvider)().listen((AppLifecycleState s) {
      if (s == AppLifecycleState.resumed) {
        recheckWait();
        reprobe();
      }
    }),
    ref.read(networkEventsProvider).changes.listen((NetworkChange _) {
      recheckWait();
      reprobe(restart: true);
    }),
  ];
  ref.onDispose(() {
    for (final StreamSubscription<Object?> s in subs) {
      s.cancel();
    }
  });
  if (used.isOnExtraAddress) {
    lastVerified = DateTime.now();
    unawaited(_verifyExtraAddress(ref, saved, used, session, apiKey));
  }
}

/// After connecting to an extra address: the identity check of D222 (spec
/// 2.3, residual risk). Only "same" keeps the session; then, and only then,
/// the identity record is refreshed from this address.
/// Another Stash there (a remembered scene with another creation time, or
/// scenes of its own and none of the remembered ones) marks the
/// address "not this server" for this run, and the session leaves it at
/// once, also during playback: the key must not keep going there.
///
/// Nothing to compare (no record yet, an empty library, or the reads did
/// not answer, e.g. a slow network) keeps the session: that is no sign of
/// another server, and dropping it would cut a slow but working link.
Future<void> _verifyExtraAddress(
  Ref ref,
  StashServer saved,
  StashServer used,
  ServerSession session,
  String? apiKey,
) async {
  final ServerIdentityTarget target = ServerIdentityTarget(
    address: used.address,
    apiKey: apiKey,
    proxyHeaders: session.proxyHeaders,
    trustedCertSha256: used.trustedCertSha256,
  );
  final IdentityCheck check = await checkSameServer(ref, saved.id, target);
  if (!ref.mounted || session.isDisposed) return;
  switch (check.verdict) {
    case IdentityVerdict.same:
      unawaited(
        ref.read(addressInUseProvider.notifier).unmark(saved.id, used.baseUrl),
      );
      unawaited(rememberServerIdentity(ref, saved.id, target));
      return;
    case IdentityVerdict.unknown when !check.otherScenesThere:
      return;
    case IdentityVerdict.unknown:
    case IdentityVerdict.different:
      final AddressInUse inUse = ref.read(addressInUseProvider.notifier);
      inUse.exclude(saved, used.baseUrl);
      await inUse.resolve(saved, restart: true);
      if (ref.mounted) ref.invalidateSelf();
  }
}

/// Whether the open session's saved sign-in was never read (D223): a key or
/// proxy read failed, which is not the same as "no key stored".
final Provider<bool> credentialsUnreadProvider = Provider<bool>(
  (Ref ref) =>
      ref.watch(serverSessionProvider).value?.credentialsUnread ?? false,
);

/// Retry for an unread sign-in: reads the key and proxy settings again and,
/// when both answer, reopens the session (bumps
/// [credentialsRevisionProvider]). Only reads: never writes, deletes or
/// re-pairs. Returns whether both reads answered.
final Provider<Future<bool> Function()> retryCredentialReadProvider =
    Provider<Future<bool> Function()>(
      (Ref ref) =>
          () => _retryCredentialRead(ref),
    );

Future<bool> _retryCredentialRead(Ref ref) async {
  // The session's own server: at an extra address its proxy settings are
  // that address's, the same key the session read.
  // While the session is rebuilding (no value yet) the address in use is
  // still known: never fall back to the primary's proxy key.
  final StashServer? server =
      ref.read(serverSessionProvider).value?.server ??
      _atAddressInUse(ref, ref.read(activeServerProvider));
  if (server == null) return false;
  final CredentialStore store = ref.read(credentialStoreProvider);
  final Result<String?> key = await store.readApiKey(server.id);
  final String? proxyAddressId = server.proxyAddressId;
  final Result<ProxySettings> proxy = proxyAddressId == null
      ? await store.readProxySettings(server.id)
      : await store.readAddressProxySettings(server.id, proxyAddressId);
  if (!ref.mounted) return false;
  if (key.isOk && proxy.isOk) {
    ref.read(credentialsRevisionProvider.notifier).bump();
    return true;
  }
  return false;
}

/// Waits before each re-read of a saved sign-in whose read timed out
/// (stuck-UI 11); overridable so tests need not wait. Bounded: after the
/// last one the session stays as it opened.
final Provider<List<Duration>> credentialRereadDelaysProvider =
    Provider<List<Duration>>(
      (Ref ref) => const <Duration>[
        Duration(seconds: 2),
        Duration(seconds: 5),
        Duration(seconds: 10),
        Duration(seconds: 20),
        Duration(seconds: 30),
      ],
    );

/// The session opened without its key or proxy settings because a secure-
/// storage read timed out (a cold Keystore after boot). Reads them again on
/// [credentialRereadDelaysProvider]'s schedule; once both answer, reopens
/// the session (bumps [credentialsRevisionProvider]) so it, and the image
/// loader that kept its first answer, carry them. Stops when the session
/// is disposed. Logs failure ids only, never values.
void _rereadCredentials(
  Ref ref,
  CredentialStore store,
  String serverId,
  RedactingLogger log,
  // The extra address the session is at (its own proxy key); null
  // at the primary.
  String? proxyAddressId,
) {
  final List<Duration> delays = ref.read(credentialRereadDelaysProvider);
  bool live = true;
  Timer? timer;
  ref.onDispose(() {
    live = false;
    timer?.cancel();
  });
  int attempt = 0;
  void next() {
    if (!live) return;
    if (attempt >= delays.length) {
      log.warn('Saved sign-in still unreadable; not retrying');
      return;
    }
    timer = Timer(delays[attempt++], () async {
      final Result<String?> key = await store.readApiKey(serverId);
      final Result<ProxySettings> proxy = proxyAddressId == null
          ? await store.readProxySettings(serverId)
          : await store.readAddressProxySettings(serverId, proxyAddressId);
      if (!live) return;
      if (key.isOk && proxy.isOk) {
        ref.read(credentialsRevisionProvider.notifier).bump();
      } else {
        next();
      }
    });
  }

  next();
}

/// Connectivity of the active session (online / offline / reconnecting),
/// fed by request outcomes (O10). Online when no session is open.
class ConnectivityNotifier extends Notifier<ConnectivityState> {
  @override
  ConnectivityState build() {
    final ServerSession? session = ref.watch(serverSessionProvider).value;
    if (session == null) return ConnectivityState.online;
    final StreamSubscription<ConnectivityState> sub =
        session.connectivity.changes.listen((ConnectivityState s) {
      state = s;
    });
    ref.onDispose(sub.cancel);
    return session.connectivity.state;
  }
}

final NotifierProvider<ConnectivityNotifier, ConnectivityState>
    connectivityProvider =
    NotifierProvider<ConnectivityNotifier, ConnectivityState>(
        ConnectivityNotifier.new);

/// Builds [ServerCapabilities] for [session] from `version` + the schema
/// probe + `configuration` + a WebSocket probe (A8, ADR-10, D31). The probe
/// runs first, so `configuration` already goes out adapted to the server's
/// schema. A configuration answer with partial errors still yields
/// capabilities from what arrived.
Future<Result<ServerCapabilities>> loadServerCapabilities(
    ServerSession session, SubscriptionProbe probe,
    {String? apiKey}) async {
  final Result<SchemaProbeResult> schema =
      await session.run(session.schemaProbe.ensure);
  ServerVersionInfo? versionInfo;
  switch (schema) {
    case Ok<SchemaProbeResult>(:final value):
      versionInfo = value.version;
    case Err<SchemaProbeResult>(:final failure):
      return Err(failure);
  }
  if (versionInfo == null) {
    // The probe could not read the version; ask once more the usual way
    // so the failure (if any) is the one callers expect.
    final Result<ServerVersionInfo> version =
        await session.run(session.system.version);
    switch (version) {
      case Ok<ServerVersionInfo>(:final value):
        versionInfo = value;
      case Err<ServerVersionInfo>(:final failure):
        return Err(failure);
    }
  }
  final Result<ServerConfigSnapshot> config =
      await session.run(session.system.configuration);
  final ServerConfigSnapshot snapshot;
  switch (config) {
    case Ok<ServerConfigSnapshot>(:final value):
      snapshot = value;
    case Err<ServerConfigSnapshot>(
        failure: PartialDataFailure(partialData: final ServerConfigSnapshot p)
      ):
      snapshot = p;
    case Err<ServerConfigSnapshot>(:final failure):
      return Err(failure);
  }
  final bool ws = await probe.webSocketReachable(
    session.server.address,
    apiKey: apiKey,
    trustedCertSha256: session.server.trustedCertSha256,
    proxyHeaders: session.proxyHeaders,
  );
  if (session.isDisposed) return const Err(CancelledFailure());
  return Ok(ServerCapabilities.derive(
    version: versionInfo,
    config: snapshot,
    webSocketReachable: ws,
    schema: schema.valueOrNull?.snapshot,
  ));
}

/// Capabilities of the active session; null when no session is open.
final FutureProvider<Result<ServerCapabilities>?> capabilitiesProvider =
    FutureProvider<Result<ServerCapabilities>?>((Ref ref) async {
  final ServerSession? session = await ref.watch(serverSessionProvider.future);
  if (session == null) return null;
  // Rule B: a session that withholds the key
  // sends it nowhere: not in the WebSocket probe, not in the identity read.
  final String? key = session.keyWithheld
      ? null
      : (await ref.read(credentialStoreProvider).readApiKey(session.server.id))
          .valueOrNull;
  final Result<ServerCapabilities> caps = await loadServerCapabilities(
      session, ref.read(subscriptionProbeProvider),
      apiKey: key);
  final ServerCapabilities? loaded = caps.valueOrNull;
  // At an extra address the record is written only after that address was
  // checked to be this server (`_verifyExtraAddress`): an
  // unproven address must never become the proof itself.
  if (loaded != null &&
      !session.isDisposed &&
      !session.keyWithheld &&
      !session.server.isOnExtraAddress) {
    // D222: what proves this is the same Stash if its address is edited.
    unawaited(rememberServerIdentity(
      ref,
      session.server.id,
      ServerIdentityTarget(
        address: session.server.address,
        apiKey: key,
        proxyHeaders: session.proxyHeaders,
        trustedCertSha256: session.server.trustedCertSha256,
      ),
    ));
  }
  if (loaded != null) {
    // Kept per server so the next start draws the right scale at once.
    final JsonSnapshotStore store = ref.read(jsonSnapshotStoreProvider);
    final Object wire = loaded.ratingSystem.toWire();
    unawaited(queueSnapshotWrite(
      store,
      _ratingSystemSnapshot,
      session.server.id,
      () => store.write(_ratingSystemSnapshot, session.server.id, wire),
    ));
  }
  return caps;
});

/// Snapshot name of the last known rating system of a server.
const String _ratingSystemSnapshot = ratingSystemSnapshotName;

/// The last rating system seen for the active server on an earlier start
/// (null: none kept, or no server).
final FutureProvider<RatingSystem?> cachedRatingSystemProvider =
    FutureProvider<RatingSystem?>((Ref ref) async {
  final String? id = ref.watch(activeServerProvider)?.id;
  if (id == null) return null;
  final Object? json =
      await ref.read(jsonSnapshotStoreProvider).read(_ratingSystemSnapshot, id);
  return json is Map ? RatingSystemWire.fromWire(json) : null;
});

/// A rating system read after the capabilities, for one server: the
/// Settings screen's fresh configuration (an in-app change of Settings >
/// Interface > Rating applies at once). [basis] is the capabilities it
/// was read against; a newer capabilities load wins over it.
typedef LearnedRatingSystem = ({
  String serverId,
  RatingSystem system,
  ServerCapabilities? basis,
});

class LearnedRatingSystemController extends Notifier<LearnedRatingSystem?> {
  @override
  LearnedRatingSystem? build() => null;

  /// Records [system] as the current one of [serverId] and keeps it for
  /// the next start.
  void learn(String serverId, RatingSystem system) {
    final ServerCapabilities? basis =
        ref.read(capabilitiesProvider).value?.valueOrNull;
    state = (serverId: serverId, system: system, basis: basis);
    final JsonSnapshotStore store = ref.read(jsonSnapshotStoreProvider);
    final Object wire = system.toWire();
    unawaited(queueSnapshotWrite(
      store,
      _ratingSystemSnapshot,
      serverId,
      () => store.write(_ratingSystemSnapshot, serverId, wire),
    ));
  }
}

final NotifierProvider<LearnedRatingSystemController, LearnedRatingSystem?>
    learnedRatingSystemProvider =
    NotifierProvider<LearnedRatingSystemController, LearnedRatingSystem?>(
  LearnedRatingSystemController.new,
);

/// The server's rating system (`ui.ratingSystemOptions`: stars with a
/// precision, or decimal; R22, H12, D153 Q1 C). In order: a fresher read
/// from the Settings screen, the live capabilities, the one kept from the
/// last start of this server, then the web UI's default (whole stars).
final Provider<RatingSystem> ratingSystemProvider = Provider<RatingSystem>(
  (Ref ref) {
    final ServerCapabilities? live =
        ref.watch(capabilitiesProvider).value?.valueOrNull;
    final LearnedRatingSystem? learned = ref.watch(learnedRatingSystemProvider);
    if (learned != null && identical(learned.basis, live)) {
      final String? id = ref.watch(activeServerProvider)?.id;
      if (id == learned.serverId) return learned.system;
    }
    if (live != null) return live.ratingSystem;
    return ref.watch(cachedRatingSystemProvider).value ?? const RatingSystem();
  },
);

/// [saved] as a copy at the address its session is at (or is opening at):
/// the address in use, when it is still one of its addresses; else [saved]
/// itself (a one-address server never has an entry).
StashServer? _atAddressInUse(Ref ref, StashServer? saved) {
  if (saved == null) return null;
  final String? url = ref.read(addressInUseProvider)[saved.id];
  return (url == null ? null : saved.atAddress(url)) ?? saved;
}
