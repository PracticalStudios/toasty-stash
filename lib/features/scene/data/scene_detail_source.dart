import 'dart:async';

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

/// A +1 on the O-count that timed out may still have reached the server:
/// the count is [read] back, and one more than [before] counts as saved, so
/// the user does not add it twice. Anything else stays [result]. Call it
/// after the button is free again: a read-back slower than [grace] no longer
/// changes the result; if it shows the +1 it goes to [late], quietly.
Future<Result<int>> settleAddedO(
  Result<int> result, {
  required FutureOr<int?> before,
  required Future<int?> Function() read,
  void Function(int count)? late,
  Duration grace = const Duration(seconds: 3),
}) async {
  if (result.failureOrNull is! TimeoutFailure) return result;
  final int? had = await before;
  if (had == null) return result;
  final Future<bool> added = read().then((int? now) => now == had + 1);
  final bool? soon = await added
      .then<bool?>((bool v) => v)
      .timeout(grace, onTimeout: () => null);
  if (soon == null) {
    unawaited(
      added.then((bool v) {
        if (v) late?.call(had + 1);
      }),
    );
  }
  return soon == true ? Ok<int>(had + 1) : result;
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
