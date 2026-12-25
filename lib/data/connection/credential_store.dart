import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/logging.dart';
import '../../core/result.dart';
import 'proxy_settings.dart';
import 'stash_server.dart';

/// Per-server secret storage (ADR-06, SECURITY-PRIVACY §1). Every key is
/// namespaced `servers/<serverId>/...` so servers never share secrets and a
/// server's secrets can be purged in one call (A12, server delete).
abstract interface class CredentialStore {
  Future<Result<String?>> readApiKey(String serverId);
  Future<Result<void>> writeApiKey(String serverId, String apiKey);
  Future<Result<void>> deleteApiKey(String serverId);

  /// The server's reverse-proxy settings (D115); [ProxySettings.none] when
  /// none are saved.
  Future<Result<ProxySettings>> readProxySettings(String serverId);

  /// Saves [settings]; empty settings remove the entry.
  Future<Result<void>> writeProxySettings(
      String serverId, ProxySettings settings);

  /// Proxy settings of one extra address of the server (multi-address),
  /// kept under `servers/<id>/proxy/<addressId>`; [addressId] is
  /// `ServerAddress.id` of that address. The primary address keeps using
  /// [readProxySettings].
  Future<Result<ProxySettings>> readAddressProxySettings(
      String serverId, String addressId);

  /// Saves [settings] for one extra address; empty settings remove the entry.
  Future<Result<void>> writeAddressProxySettings(
      String serverId, String addressId, ProxySettings settings);

  /// Removes every secret stored for [serverId].
  Future<Result<void>> purgeServer(String serverId);
}

/// Longest a secure-storage key read may take (cold Keystore unlock after
/// boot can take seconds; a normal read is tens to hundreds of ms).
const Duration apiKeyReadTimeout = Duration(seconds: 10);

/// Longest a secure-storage write, delete or purge may take. Longer than a
/// read: a write queued behind a slow read waits for it first.
const Duration secureStorageWriteTimeout = Duration(seconds: 15);

/// Storage key for a server's API key.
String apiKeyStorageKey(String serverId) => 'servers/$serverId/apiKey';

/// Storage key for a server's reverse-proxy settings (D115): secrets like
/// the API key, inside the server's namespace so [CredentialStore.purgeServer]
/// (server delete, sign-out) removes them too.
String proxyStorageKey(String serverId) => 'servers/$serverId/proxy';

/// Storage key for the proxy settings of one extra address of a server.
String addressProxyStorageKey(String serverId, String addressId) =>
    'servers/$serverId/proxy/$addressId';

String _serverNamespace(String serverId) => 'servers/$serverId/';

/// Platform secure storage (Android Keystore-backed) implementation.
class SecureCredentialStore implements CredentialStore {
  SecureCredentialStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<Result<String?>> readApiKey(String serverId) => _guard(
      () => _storage.read(key: apiKeyStorageKey(serverId)),
      'Could not read the saved API key');

  @override
  Future<Result<void>> writeApiKey(String serverId, String apiKey) => _guard(
      () => _storage.write(key: apiKeyStorageKey(serverId), value: apiKey),
      'Could not save the API key');

  @override
  Future<Result<void>> deleteApiKey(String serverId) => _guard(
      () => _storage.delete(key: apiKeyStorageKey(serverId)),
      'Could not remove the API key');

  @override
  Future<Result<ProxySettings>> readProxySettings(String serverId) => _guard(
      () async =>
          ProxySettings.decode(await _storage.read(key: proxyStorageKey(serverId))),
      'Could not read the saved proxy settings');

  @override
  Future<Result<void>> writeProxySettings(
          String serverId, ProxySettings settings) =>
      _guard(
          () => settings.isEmpty
              ? _storage.delete(key: proxyStorageKey(serverId))
              : _storage.write(
                  key: proxyStorageKey(serverId), value: settings.encode()),
          'Could not save the proxy settings');

  @override
  Future<Result<ProxySettings>> readAddressProxySettings(
          String serverId, String addressId) =>
      _guard(
          () async => ProxySettings.decode(await _storage.read(
              key: addressProxyStorageKey(serverId, addressId))),
          'Could not read the saved proxy settings');

  @override
  Future<Result<void>> writeAddressProxySettings(
          String serverId, String addressId, ProxySettings settings) =>
      _guard(
          () => settings.isEmpty
              ? _storage.delete(key: addressProxyStorageKey(serverId, addressId))
              : _storage.write(
                  key: addressProxyStorageKey(serverId, addressId),
                  value: settings.encode()),
          'Could not save the proxy settings');

  /// Reads every stored key and deletes the server's namespace, so keys
  /// saved there by older or later app versions go too (not only the two
  /// known ones). Several platform calls: [CachingCredentialStore] keeps a
  /// later change for the same server from starting until this finishes.
  @override
  Future<Result<void>> purgeServer(String serverId) => _guard(() async {
        final Map<String, String> all = await _storage.readAll();
        final String prefix = _serverNamespace(serverId);
        for (final String key in all.keys.toList()) {
          if (key.startsWith(prefix)) await _storage.delete(key: key);
        }
      }, 'Could not remove saved credentials');

  Future<Result<T>> _guard<T>(Future<T> Function() op, String message) async {
    try {
      return Ok<T>(await op());
    } catch (e) {
      // The exception type only: platform messages could echo stored values.
      logger.error('Secure storage failure', e);
      return Err<T>(UnknownFailure(message, e.runtimeType));
    }
  }
}

/// Remembers what [inner] answered for each server's API key, so the
/// secure storage (an Android Keystore decrypt per read, tens to hundreds
/// of ms) is read once per key per process instead of once per consumer:
/// the session, the capabilities, the media relay and the image loader
/// each asked again (D129). Concurrent reads share one platform read; a
/// failed read is not kept. Writes, deletes and purges go through this
/// store, so the memory never differs from what it stored. O(servers).
///
/// Every call is bounded (stuck-UI 11). The Android plugin runs all its
/// calls one after another on a single worker thread, so one hung Keystore
/// call holds every later read, write and purge behind it: without a bound
/// the session, a save or a sign-out would wait forever. A call that runs
/// out of time answers `Err(TimeoutFailure)`. For a write, delete or purge
/// that means "not known to have happened": once it reached [inner] it may
/// still land later, so callers never treat it as done (nor as undone).
///
/// Per server, writes, deletes and purges reach [inner] one at a time, in
/// call order: each starts only after the previous one's [inner] call has
/// finished, whatever its caller's timeout did (stuck-UI 11 r2). A purge is
/// several platform calls (read all, then one delete per key); without this
/// a key saved while a timed-out purge still ran could be queued before
/// the purge's deletes and be removed by them. A queued change whose caller
/// already timed out is dropped, never sent. Reads do not wait for pending
/// changes (a hung change must not hold every read for its whole bound);
/// instead the remembered key is forgotten whenever an [inner] change
/// finishes, so a key read during a late purge or write is not kept past
/// it.
class CachingCredentialStore implements CredentialStore {
  CachingCredentialStore(
    this.inner, {
    this.readTimeout = apiKeyReadTimeout,
    this.writeTimeout = secureStorageWriteTimeout,
  });

  final CredentialStore inner;

  /// How long a key or proxy-settings read may take before it counts as
  /// failed.
  final Duration readTimeout;

  /// How long a write, delete or purge may take before it counts as failed.
  final Duration writeTimeout;
  final Map<String, Future<Result<String?>>> _keys =
      <String, Future<Result<String?>>>{};

  /// Per server: completes when the last change queued for it has finished
  /// on [inner] (or was dropped). Absent when none is pending.
  final Map<String, Future<void>> _changes = <String, Future<void>>{};

  @override
  Future<Result<String?>> readApiKey(String serverId) {
    final Future<Result<String?>>? known = _keys[serverId];
    if (known != null) return known;
    // A keystore read that never answers would hold every caller (session,
    // capabilities, images) forever. After [readTimeout] it counts as a read
    // failure, the same Err the callers already handle (session opens without
    // a key, a retry reads again). Never "no key": nothing is deleted or
    // rewritten from it. The late platform answer is dropped; the failed
    // entry is not kept, so the next ask reads afresh.
    final Future<Result<String?>> read = _bounded(
      inner.readApiKey(serverId),
      readTimeout,
      'Reading the saved API key timed out',
    );
    _keys[serverId] = read;
    read.then(
      (Result<String?> r) {
        if (!r.isOk && identical(_keys[serverId], read)) _keys.remove(serverId);
      },
      onError: (Object _) {
        if (identical(_keys[serverId], read)) _keys.remove(serverId);
      },
    );
    return read;
  }

  @override
  Future<Result<void>> writeApiKey(String serverId, String apiKey) => _change(
    serverId,
    () => inner.writeApiKey(serverId, apiKey),
    'Saving the API key timed out',
  );

  @override
  Future<Result<void>> deleteApiKey(String serverId) => _change(
    serverId,
    () => inner.deleteApiKey(serverId),
    'Removing the API key timed out',
  );

  /// Not cached (D115 x D129 merge): proxy settings are read only when a
  /// session, check or edit starts, and passing through means a write or
  /// purge can never leave stale secrets in memory. Bounded like the key
  /// read: a timed-out read is an Err, never "no proxy settings".
  @override
  Future<Result<ProxySettings>> readProxySettings(String serverId) => _bounded(
    inner.readProxySettings(serverId),
    readTimeout,
    'Reading the saved proxy settings timed out',
  );

  @override
  Future<Result<void>> writeProxySettings(
    String serverId,
    ProxySettings settings,
  ) => _change(
    serverId,
    () => inner.writeProxySettings(serverId, settings),
    'Saving the proxy settings timed out',
  );

  /// Like [readProxySettings]: not cached, bounded.
  @override
  Future<Result<ProxySettings>> readAddressProxySettings(
    String serverId,
    String addressId,
  ) => _bounded(
    inner.readAddressProxySettings(serverId, addressId),
    readTimeout,
    'Reading the saved proxy settings timed out',
  );

  @override
  Future<Result<void>> writeAddressProxySettings(
    String serverId,
    String addressId,
    ProxySettings settings,
  ) => _change(
    serverId,
    () => inner.writeAddressProxySettings(serverId, addressId, settings),
    'Saving the proxy settings timed out',
  );

  @override
  Future<Result<void>> purgeServer(String serverId) => _change(
    serverId,
    () => inner.purgeServer(serverId),
    'Removing saved credentials timed out',
  );

  /// Queues [op] behind [serverId]'s earlier changes; its caller waits at
  /// most [writeTimeout] (queue time included).
  Future<Result<void>> _change(
    String serverId,
    Future<Result<void>> Function() op,
    String message,
  ) async {
    _keys.remove(serverId);
    bool abandoned = false;
    final Future<void> previous = _changes[serverId] ?? Future<void>.value();
    final Future<Result<void>> run = previous.then((_) {
      // Its caller already got the timeout: never send it late.
      if (abandoned) return Err<void>(TimeoutFailure(message));
      return op();
    });
    // Finished on [inner] (or dropped): forget the key read meanwhile, and
    // let the next change start. Never fails, so the chain never breaks.
    late final Future<void> settled;
    void done() {
      _keys.remove(serverId);
      if (identical(_changes[serverId], settled)) _changes.remove(serverId);
    }

    settled = run.then<void>((_) => done(), onError: (Object _) => done());
    _changes[serverId] = settled;
    final Result<void> r = await run.timeout(
      writeTimeout,
      onTimeout: () {
        abandoned = true;
        logger.warn('Secure storage call timed out');
        return Err<void>(TimeoutFailure(message));
      },
    );
    _keys.remove(serverId);
    return r;
  }

  /// [call], or `Err(TimeoutFailure)` once [limit] passes. Only the failure
  /// id is logged: never a key or proxy value.
  static Future<Result<T>> _bounded<T>(
    Future<Result<T>> call,
    Duration limit,
    String message,
  ) => call.timeout(
    limit,
    onTimeout: () {
      logger.warn('Secure storage call timed out');
      return Err<T>(TimeoutFailure(message));
    },
  );
}

/// In-memory implementation for tests and the host-side fixture proof.
class InMemoryCredentialStore implements CredentialStore {
  final Map<String, String> values = <String, String>{};

  @override
  Future<Result<String?>> readApiKey(String serverId) async =>
      Ok(values[apiKeyStorageKey(serverId)]);

  @override
  Future<Result<void>> writeApiKey(String serverId, String apiKey) async {
    values[apiKeyStorageKey(serverId)] = apiKey;
    return const Ok<void>(null);
  }

  @override
  Future<Result<void>> deleteApiKey(String serverId) async {
    values.remove(apiKeyStorageKey(serverId));
    return const Ok<void>(null);
  }

  @override
  Future<Result<ProxySettings>> readProxySettings(String serverId) async =>
      Ok(ProxySettings.decode(values[proxyStorageKey(serverId)]));

  @override
  Future<Result<void>> writeProxySettings(
      String serverId, ProxySettings settings) async {
    if (settings.isEmpty) {
      values.remove(proxyStorageKey(serverId));
    } else {
      values[proxyStorageKey(serverId)] = settings.encode();
    }
    return const Ok<void>(null);
  }

  @override
  Future<Result<ProxySettings>> readAddressProxySettings(
          String serverId, String addressId) async =>
      Ok(ProxySettings.decode(
          values[addressProxyStorageKey(serverId, addressId)]));

  @override
  Future<Result<void>> writeAddressProxySettings(
      String serverId, String addressId, ProxySettings settings) async {
    final String key = addressProxyStorageKey(serverId, addressId);
    if (settings.isEmpty) {
      values.remove(key);
    } else {
      values[key] = settings.encode();
    }
    return const Ok<void>(null);
  }

  @override
  Future<Result<void>> purgeServer(String serverId) async {
    values.removeWhere(
        (String key, String _) => key.startsWith(_serverNamespace(serverId)));
    return const Ok<void>(null);
  }
}

/// [server]'s saved reverse-proxy headers (D115), bound to its origin (the
/// address in use);
/// [ProxyHeaders.none] when none are saved or the store can't be read.
Future<ProxyHeaders> readProxyHeaders(CredentialStore store, StashServer server,
    {RedactingLogger? log}) async {
  // On a multi-address copy ([StashServer.atAddress]) an extra address has
  // its own proxy settings.
  final String? addressId = server.proxyAddressId;
  final Result<ProxySettings> r = addressId == null
      ? await store.readProxySettings(server.id)
      : await store.readAddressProxySettings(server.id, addressId);
  if (r case Err<ProxySettings>(:final failure)) {
    (log ?? logger).warn('Proxy settings unreadable: ${failure.id}');
  }
  return ProxyHeaders.forServer(
      server.address, r.valueOrNull ?? ProxySettings.none);
}
