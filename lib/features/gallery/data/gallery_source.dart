import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';

/// What the gallery detail page reads and writes for one server (its
/// images come from the image feature's `ImageSource`). The real
/// implementation is [SessionGallerySource]; tests pass fakes.
abstract class GallerySource {
  /// Full detail, or `Ok(null)` when the gallery doesn't exist.
  Future<Result<GalleryDetail?>> load(String id);

  /// Rating only; null clears it. Blocked while offline.
  Future<Result<int?>> setRating(String id, int? rating100);

  /// Drops memoized counts (pull to refresh).
  void invalidateCounts();
}

/// [GallerySource] over the active [ServerSession]: the detail read goes
/// through `session.runCached` (served from memory while offline), the
/// rating write through `session.mutate`.
class SessionGallerySource implements GallerySource {
  SessionGallerySource(this.session);

  final ServerSession session;

  @override
  Future<Result<GalleryDetail?>> load(String id) async {
    final Result<GalleryDetail?> r = await session.runCached(
      'gallery-detail:$id',
      () => session.entities.galleries.detail(id),
    );
    return switch (r) {
      Err<GalleryDetail?>(
        failure: PartialDataFailure(partialData: final GalleryDetail d),
      ) =>
        Ok<GalleryDetail?>(d),
      _ => r,
    };
  }

  @override
  Future<Result<int?>> setRating(String id, int? rating100) =>
      session.mutate(() => session.entities.galleries.setRating(id, rating100));

  @override
  void invalidateCounts() => session.entities.invalidateCounts();
}

/// The active session's [GallerySource]; null while no server is open.
final Provider<GallerySource?> gallerySourceProvider = Provider<GallerySource?>(
  (Ref ref) {
    final ServerSession? session = ref.watch(serverSessionProvider).value;
    return session == null ? null : SessionGallerySource(session);
  },
);
