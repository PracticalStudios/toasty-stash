import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../data/repos/front_page_repository.dart';
import '../../browse/domain/saved_filter.dart';
import '../domain/home_rows.dart';

/// What the Home screen reads and writes besides the row items (those come
/// from the Browse source): the server's UI configuration and saved
/// filters. The real implementation is [SessionHomeSource]; tests pass a
/// fake.
abstract class HomeSource {
  /// The whole `configuration.ui` map. Offline, the last answer of this
  /// session is returned (O10 cached read).
  Future<Result<Map<String, dynamic>>> readUi();

  /// Every saved filter (all kinds). Cached the same way.
  Future<Result<List<SavedFilter>>> savedFilters();

  /// Stores [content] as the front-page rows the way the web UI does: the
  /// latest UI map is read, its rows replaced, and the whole map written
  /// back with `configureUI(input:)`. Returns the rows the server stored.
  /// Blocked while offline.
  Future<Result<List<Map<String, dynamic>>>> saveRows(
    List<Map<String, dynamic>> content,
  );
}

/// [HomeSource] over the active [ServerSession]: reads through
/// `session.runCached`, the write through `session.mutate`.
class SessionHomeSource implements HomeSource {
  SessionHomeSource(this.session)
    : _repo = FrontPageRepository(session.client, log: session.log);

  final ServerSession session;
  final FrontPageRepository _repo;

  @override
  Future<Result<Map<String, dynamic>>> readUi() =>
      session.runCached('home:ui', _repo.readUi);

  @override
  Future<Result<List<SavedFilter>>> savedFilters() async {
    final Result<List<SavedFilterRecord>> r = await session.runCached(
      'home:saved-filters',
      () => session.entities.savedFilters.list(),
    );
    return r.map(
      (List<SavedFilterRecord> list) => <SavedFilter>[
        for (final SavedFilterRecord f in list)
          SavedFilter.parse(f.toSavedJson()),
      ],
    );
  }

  @override
  Future<Result<List<Map<String, dynamic>>>> saveRows(
    List<Map<String, dynamic>> content,
  ) => session.mutate<List<Map<String, dynamic>>>(() async {
    // Read the newest map right before writing so keys other clients
    // changed meanwhile are kept (the web UI writes from its own copy).
    final Result<Map<String, dynamic>> current = await _repo.readUi();
    if (current case Err<Map<String, dynamic>>(:final Failure failure)) {
      return Err<List<Map<String, dynamic>>>(failure);
    }
    final Result<Map<String, dynamic>> written = await _repo.writeUi(
      uiWithFrontPageContent(current.valueOrNull!, content),
    );
    return written.map(frontPageContentOf);
  });
}

/// The active session's Home source; null while no server is open.
final Provider<HomeSource?> homeSourceProvider = Provider<HomeSource?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  return session == null ? null : SessionHomeSource(session);
});
