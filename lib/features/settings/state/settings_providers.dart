import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_capabilities.dart' show RatingSystem;
import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/models/settings/server_settings.dart';
import '../../../data/repos/settings/settings_repository.dart';

/// Builds the settings repository for a session; override in tests.
final Provider<SettingsRepository Function(ServerSession session)>
settingsRepositoryFactoryProvider =
    Provider<SettingsRepository Function(ServerSession session)>(
      (Ref ref) =>
          (ServerSession s) => SettingsRepository(s.client, log: s.log),
    );

/// Loaded server configuration. [partial] is true when some fields could not
/// be read (GraphQL partial errors); what arrived is still shown.
class LoadedServerSettings {
  const LoadedServerSettings(
    this.settings, {
    this.partial = false,
    required this.serverId,
  });
  final ServerSettings settings;

  /// The server these settings were read from. A rebuild after a switch
  /// keeps the previous value (even in the final error state), so a reader
  /// must check it against the active server ([settingsOfActive]).
  final String? serverId;
  final bool partial;
}

/// [value] when it was read from the server [activeId], else null: the
/// previous server's settings are no data for the active one.
LoadedServerSettings? settingsOfActive(
  LoadedServerSettings? value,
  String? activeId,
) => value != null && value.serverId == activeId ? value : null;

/// Why the server configuration could not be read (E21): the typed error
/// an [AsyncError] of [serverSettingsProvider] carries.
final class SettingsLoadError implements Exception {
  const SettingsLoadError(this.failure);
  final Failure failure;

  @override
  String toString() => 'SettingsLoadError(${failure.id})';
}

/// The active server's configuration; null when no server is open. Reloads
/// on server switch because it watches the session.
class ServerSettingsController extends AsyncNotifier<LoadedServerSettings?> {
  @override
  Future<LoadedServerSettings?> build() async {
    final ServerSession? session = await ref.watch(
      serverSessionProvider.future,
    );
    if (session == null) return null;
    return _fetch(session);
  }

  Future<LoadedServerSettings> _fetch(ServerSession session) async {
    final SettingsRepository repo = ref.read(settingsRepositoryFactoryProvider)(
      session,
    );
    final Result<ServerSettings> r = await session.run(repo.load);
    switch (r) {
      case Ok<ServerSettings>(:final value):
        _learnRatingSystem(session, value, partial: false);
        return LoadedServerSettings(value, serverId: session.server.id);
      case Err<ServerSettings>(
        failure: PartialDataFailure(partialData: final ServerSettings data),
      ):
        _learnRatingSystem(session, data, partial: true);
        return LoadedServerSettings(
          data,
          partial: true,
          serverId: session.server.id,
        );
      case Err<ServerSettings>(:final failure):
        // The one place a Failure crosses into provider state: wrapped in a
        // typed holder so AsyncError always carries [SettingsLoadError].
        throw SettingsLoadError(failure);
    }
  }

  /// Hands the freshly read rating system to the rest of the app, so a
  /// change saved here (or on the web UI) shows on every rating at once
  /// (D153 Q1 C). A partial read without the setting teaches nothing.
  void _learnRatingSystem(
    ServerSession session,
    ServerSettings settings, {
    required bool partial,
  }) {
    if (!ref.mounted || session.isDisposed) return;
    final Object? options = settings.valueAt(
      SettingTarget.ui,
      'ratingSystemOptions',
    );
    if (partial && options is! Map) return;
    ref
        .read(learnedRatingSystemProvider.notifier)
        .learn(
          session.server.id,
          RatingSystem.fromUi(<String, dynamic>{
            'ratingSystemOptions': options,
          }),
        );
  }

  /// True when this controller was torn down, or [session] is no longer the
  /// active server's session (a switch happened while it was reading).
  bool _isStale(ServerSession session) =>
      !ref.mounted ||
      session.isDisposed ||
      ref.read(activeServerProvider)?.id != session.server.id;

  /// Re-reads the configuration without blanking what is shown (background
  /// refresh keeps content — ARCHITECTURE).
  Future<void> reload() async {
    final ServerSession? session = await ref.read(serverSessionProvider.future);
    // Settings may have been torn down while the session was awaited.
    if (!ref.mounted) return;
    if (session == null) {
      state = const AsyncData<LoadedServerSettings?>(null);
      return;
    }
    try {
      final LoadedServerSettings fresh = await _fetch(session);
      if (_isStale(session)) return;
      state = AsyncData<LoadedServerSettings?>(fresh);
    } on SettingsLoadError catch (e) {
      if (!_isStale(session) && state.value == null) {
        state = AsyncError<LoadedServerSettings?>(e, StackTrace.current);
      }
    }
  }
}

final AsyncNotifierProvider<ServerSettingsController, LoadedServerSettings?>
serverSettingsProvider =
    AsyncNotifierProvider<ServerSettingsController, LoadedServerSettings?>(
      ServerSettingsController.new,
    );

/// DLNA runtime status (view only). Re-read each time the Services section
/// opens.
final FutureProvider<Result<DlnaRuntimeStatus>?> dlnaStatusProvider =
    FutureProvider.autoDispose<Result<DlnaRuntimeStatus>?>((Ref ref) async {
      final ServerSession? session = await ref.watch(
        serverSessionProvider.future,
      );
      if (session == null) return null;
      final SettingsRepository repo = ref.read(
        settingsRepositoryFactoryProvider,
      )(session);
      return session.run(repo.dlnaStatus);
    });

/// The server's login name ('' = no login).
final FutureProvider<Result<String>?> loginNameProvider =
    FutureProvider.autoDispose<Result<String>?>((Ref ref) async {
      final ServerSession? session = await ref.watch(
        serverSessionProvider.future,
      );
      if (session == null) return null;
      final SettingsRepository repo = ref.read(
        settingsRepositoryFactoryProvider,
      )(session);
      return session.run(repo.loginName);
    });

/// Whether this app holds an API key for the active server. A failed or
/// timed-out read is an error (unknown), never "no key" (stuck-UI 11).
final FutureProvider<bool> hasStoredApiKeyProvider =
    FutureProvider.autoDispose<bool>((Ref ref) async {
      ref.watch(credentialsRevisionProvider);
      final String? id = ref.watch(activeServerProvider)?.id;
      if (id == null) return false;
      final Result<String?> read = await ref
          .read(credentialStoreProvider)
          .readApiKey(id);
      if (read case Err<String?>(:final failure)) throw failure;
      final String? key = read.valueOrNull;
      return key != null && key.isNotEmpty;
    });

/// Settings search text (shared by both layouts so a resize keeps it).
class SettingsSearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final NotifierProvider<SettingsSearchQuery, String> settingsSearchProvider =
    NotifierProvider<SettingsSearchQuery, String>(SettingsSearchQuery.new);

/// The setting the user last touched or jumped to from search. The
/// expanded layout explains it in the help pane; a section scrolls to it
/// when it opens.
class FocusedSetting extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? fieldId) => state = fieldId;
}

final NotifierProvider<FocusedSetting, String?> focusedSettingProvider =
    NotifierProvider<FocusedSetting, String?>(FocusedSetting.new);

/// A setting to scroll to once its section is on screen (set by search).
class SettingJump extends Notifier<String?> {
  @override
  String? build() => null;

  void jumpTo(String fieldId) => state = fieldId;

  void done() => state = null;
}

final NotifierProvider<SettingJump, String?> settingJumpProvider =
    NotifierProvider<SettingJump, String?>(SettingJump.new);

/// One "flash this anchor" request (D85.2 owner note: Reels > Filter >
/// More filter settings opens Settings and the Reels quick-filter card
/// briefly highlights). [seq] makes a repeated request a new value.
@immutable
class SettingsHighlightRequest {
  const SettingsHighlightRequest(this.id, this.seq);
  final String id;
  final int seq;
}

/// The anchor whose card should flash, until its card consumes it.
class SettingsHighlight extends Notifier<SettingsHighlightRequest?> {
  int _seq = 0;

  @override
  SettingsHighlightRequest? build() => null;

  void request(String id) => state = SettingsHighlightRequest(id, ++_seq);

  /// The card [id] flashed; an older request is left alone.
  void consumed(SettingsHighlightRequest request) {
    if (identical(state, request)) state = null;
  }
}

final NotifierProvider<SettingsHighlight, SettingsHighlightRequest?>
settingsHighlightProvider =
    NotifierProvider<SettingsHighlight, SettingsHighlightRequest?>(
      SettingsHighlight.new,
    );
