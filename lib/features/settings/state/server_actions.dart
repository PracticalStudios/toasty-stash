import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/connection/stash_server.dart';
import '../../../data/models/settings/server_settings.dart';
import '../../../data/repos/settings/settings_repository.dart';
import 'settings_providers.dart';

/// Result of setting a login: the login was saved; [keyFailure] is set when
/// this app then could not sign in to keep an API key.
class LoginChangeResult {
  const LoginChangeResult({this.keyFailure});
  final Failure? keyFailure;
}

/// One-step server actions that are not part of a section draft: login,
/// API key, stash-box list (secrets involved), and folder listing. Writes go
/// through `ServerSession.mutate` (blocked offline — O10).
class SettingsServerActions {
  SettingsServerActions(this._ref);

  final Ref _ref;

  Future<(ServerSession, SettingsRepository)?> _open() async {
    final ServerSession? session = await _ref.read(
      serverSessionProvider.future,
    );
    if (session == null) return null;
    return (session, _ref.read(settingsRepositoryFactoryProvider)(session));
  }

  /// Sets the server login ([password] empty with [username] empty removes
  /// it). When a login is added and this app holds no API key, the app
  /// signs in with the new login and stores the key it gets (A3 flow), so
  /// it stays connected.
  Future<Result<LoginChangeResult>> setLogin({
    required String username,
    required String password,
  }) async {
    final (ServerSession, SettingsRepository)? open = await _open();
    if (open == null) return const Err(CancelledFailure());
    final (ServerSession session, SettingsRepository repo) = open;
    final StashServer server = session.server;
    // Rule B: a session that withholds the key (a marked or
    // ineligible address) is not sent a password either.
    if (session.keyWithheld) return const Err(OfflineFailure());
    // An unread key is not "no key": guessing wrong would fetch a new key
    // over the saved one. Stop before the login changes.
    final Result<bool> hadKeyRead = await _hasKey(server.id);
    if (hadKeyRead case Err<bool>(:final failure)) return Err(failure);
    final bool hadKey = hadKeyRead.valueOrNull ?? false;

    final Result<void> saved = await session.mutate<void>(
      () => repo.setCredentials(username: username, password: password),
    );
    if (saved case Err<void>(:final failure)) return Err(failure);
    _ref.invalidate(loginNameProvider);

    if (username.isEmpty || hadKey) {
      return const Ok(LoginChangeResult());
    }
    final Result<String> key = await _ref
        .read(loginServiceProvider)
        .withProxy(session.proxyHeaders)
        .obtainApiKey(
          address: server.address,
          username: username,
          password: password,
          trustedCertSha256: server.trustedCertSha256,
        );
    switch (key) {
      case Ok<String>(:final value):
        final Result<void> stored = await _ref
            .read(credentialStoreProvider)
            .writeApiKey(server.id, value);
        if (stored case Err<void>(:final failure)) {
          return Ok(LoginChangeResult(keyFailure: failure));
        }
        _ref.read(credentialsRevisionProvider.notifier).bump(server.id);
        return const Ok(LoginChangeResult());
      case Err<String>(:final failure):
        return Ok(LoginChangeResult(keyFailure: failure));
    }
  }

  /// Creates a new server API key and switches this app to it.
  Future<Result<void>> regenerateApiKey() async {
    final (ServerSession, SettingsRepository)? open = await _open();
    if (open == null) return const Err(CancelledFailure());
    final (ServerSession session, SettingsRepository repo) = open;
    final Result<String> key = await session.mutate<String>(
      () => repo.generateApiKey(clear: false),
    );
    switch (key) {
      case Ok<String>(:final value):
        final Result<void> stored = await _ref
            .read(credentialStoreProvider)
            .writeApiKey(session.server.id, value);
        if (stored case Err<void>(:final failure)) return Err(failure);
        _ref.read(credentialsRevisionProvider.notifier).bump(session.server.id);
        return const Ok<void>(null);
      case Err<String>(:final failure):
        return Err(failure);
    }
  }

  /// Clears the server API key and removes this app's copy (A12).
  Future<Result<void>> clearApiKey() async {
    final (ServerSession, SettingsRepository)? open = await _open();
    if (open == null) return const Err(CancelledFailure());
    final (ServerSession session, SettingsRepository repo) = open;
    final Result<String> cleared = await session.mutate<String>(
      () => repo.generateApiKey(clear: true),
    );
    if (cleared case Err<String>(:final failure)) return Err(failure);
    final Result<void> removed = await _ref
        .read(credentialStoreProvider)
        .deleteApiKey(session.server.id);
    if (removed case Err<void>(:final failure)) return Err(failure);
    _ref.read(credentialsRevisionProvider.notifier).bump(session.server.id);
    return const Ok<void>(null);
  }

  /// Replaces the stash-box list, then reloads the configuration.
  Future<Result<void>> saveStashBoxes(List<StashBoxEdit> edits) async {
    final (ServerSession, SettingsRepository)? open = await _open();
    if (open == null) return const Err(CancelledFailure());
    final (ServerSession session, SettingsRepository repo) = open;
    final Result<void> r = await session.mutate<void>(
      () => repo.saveStashBoxes(edits),
    );
    await _ref.read(serverSettingsProvider.notifier).reload();
    return r;
  }

  Future<Result<StashBoxValidation>> validateStashBox(
    StashBoxEntry entry, {
    String? apiKey,
    int? keepKeyOf,
  }) async {
    final (ServerSession, SettingsRepository)? open = await _open();
    if (open == null) return const Err(CancelledFailure());
    final (ServerSession session, SettingsRepository repo) = open;
    return session.run(
      () => repo.validateStashBox(entry, apiKey: apiKey, keepKeyOf: keepKeyOf),
    );
  }

  Future<Result<DirectoryListing>> listFolders(String? path) async {
    final (ServerSession, SettingsRepository)? open = await _open();
    if (open == null) return const Err(CancelledFailure());
    final (ServerSession session, SettingsRepository repo) = open;
    return session.run(() => repo.directory(path));
  }

  /// The API key this app holds for the active server, for show/copy;
  /// Ok(null) when none, Err when it could not be read.
  Future<Result<String?>> storedApiKey() async {
    final String? id = _ref.read(activeServerProvider)?.id;
    if (id == null) return const Ok<String?>(null);
    return _ref.read(credentialStoreProvider).readApiKey(id);
  }

  Future<Result<bool>> _hasKey(String serverId) async =>
      (await _ref.read(credentialStoreProvider).readApiKey(
        serverId,
      )).map((String? key) => key != null && key.isNotEmpty);
}

final Provider<SettingsServerActions> settingsServerActionsProvider =
    Provider<SettingsServerActions>((Ref ref) => SettingsServerActions(ref));
