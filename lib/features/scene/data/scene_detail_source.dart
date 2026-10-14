import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';

/// Everything the scene detail screen reads and writes for one server.
/// The real implementation is [SessionSceneDetailSource]; tests pass fakes.
abstract class SceneDetailSource {
  /// Full scene detail (`findScene`), or `Ok(null)` when no scene has [id].
  Future<Result<SceneDetail?>> load(String id);

  /// Writes only the rating (`sceneUpdate` with `id` + `rating100`) and
  /// returns the rating the server stored. [rating100] null clears it.
  /// Blocked with an offline failure while the server can't be reached.
  Future<Result<int?>> setRating(String id, int? rating100);

  /// Adds one O, takes the newest one off, or resets the count (D21);
  /// returns the count the server stored. Blocked while offline.
  Future<Result<int>> changeO(String id, OCountChange change);

  /// Adds Os at [times] (undo of a decrement or reset); returns the count
  /// the server stored. Blocked while offline.
  Future<Result<int>> addOAt(String id, List<DateTime> times);
}

/// [SceneDetailSource] over the active [ServerSession]: reads through
/// `session.runCached` (the last answer is used while offline), the rating
/// write (the generated `SceneUpdateRating` operation on the scene
/// repository) through `session.mutate` (offline block, late-response
/// drop).
class SessionSceneDetailSource implements SceneDetailSource {
  SessionSceneDetailSource(this.session);

  final ServerSession session;

  @override
  Future<Result<SceneDetail?>> load(String id) => session.runCached(
    'FindSceneDetail:$id',
    () => session.entities.scenes.detail(id),
  );

  @override
  Future<Result<int?>> setRating(String id, int? rating100) =>
      session.mutate(() => session.entities.scenes.setRating(id, rating100));

  @override
  Future<Result<int>> changeO(String id, OCountChange change) => session.mutate(
    () => switch (change) {
      OCountChange.increment => session.entities.scenes.addO(id),
      OCountChange.decrement => session.entities.scenes.deleteO(id),
      OCountChange.reset => session.entities.scenes.resetO(id),
    },
  );

  @override
  Future<Result<int>> addOAt(String id, List<DateTime> times) =>
      session.mutate(() => session.entities.scenes.addOAt(id, times));
}

/// The active session's scene source; null while no server is open.
final Provider<SceneDetailSource?> sceneDetailSourceProvider =
    Provider<SceneDetailSource?>((Ref ref) {
      final ServerSession? session = ref.watch(serverSessionProvider).value;
      return session == null ? null : SessionSceneDetailSource(session);
    });
