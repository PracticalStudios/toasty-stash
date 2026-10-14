/// The fork's O-count button in the player (`PlaybackAction.OCount` ->
/// `incrementOCount`): the scene repository's generated `SceneAddO` write
/// through `ServerSession.mutate` (blocked with an offline failure while
/// the server can't be reached).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';

/// Adds one O to a scene; returns the new count. Tests pass fakes.
abstract interface class SceneOWriter {
  Future<Result<int>> addO(String sceneId);
}

class SessionSceneOWriter implements SceneOWriter {
  SessionSceneOWriter(this.session);

  final ServerSession session;

  @override
  Future<Result<int>> addO(String sceneId) =>
      session.mutate(() => session.entities.scenes.addO(sceneId));
}

/// Writer for the active session; null while no server is open.
final Provider<SceneOWriter?> sceneOWriterProvider = Provider<SceneOWriter?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  return session == null ? null : SessionSceneOWriter(session);
});

/// "Set cover from current frame" in the player's More sheet (R22, D3;
/// the Stash web UI's "Generate thumbnail from current"): the server
/// queues a screenshot job for the frame at [atSeconds]. Tests pass
/// fakes (nothing is written to the fixture).
abstract interface class SceneCoverWriter {
  Future<Result<String>> coverFromFrame(String sceneId, double atSeconds);
}

class SessionSceneCoverWriter implements SceneCoverWriter {
  SessionSceneCoverWriter(this.session);

  final ServerSession session;

  @override
  Future<Result<String>> coverFromFrame(String sceneId, double atSeconds) =>
      session.mutate(
        () => session.entities.scenes.generateScreenshot(sceneId, atSeconds),
      );
}

/// Cover writer for the active session; null while no server is open or
/// when the server has no `sceneGenerateScreenshot` (capability, also
/// while the capabilities are still loading): the row is then hidden.
final Provider<SceneCoverWriter?> sceneCoverWriterProvider =
    Provider<SceneCoverWriter?>((Ref ref) {
      final ServerSession? session = ref.watch(serverSessionProvider).value;
      final bool supported =
          ref.watch(capabilitiesProvider).value?.valueOrNull?.sceneScreenshot ??
          false;
      return session == null || !supported
          ? null
          : SessionSceneCoverWriter(session);
    });
