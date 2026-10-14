import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_capabilities.dart';
import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/repos/folder_repository.dart';
import '../data/browse_source.dart';
import '../model/browse_kind.dart';
import 'folder_filter.dart';

export '../../../data/repos/folder_repository.dart'
    show FolderEntry, FolderPage, folderBaseName;

/// Folder reads for the folders sidebar (C8). The real one is
/// [SessionFolderSource]; tests pass a fake.
abstract class FolderSource {
  /// Folders directly under [parentId] (library roots when null).
  Future<Result<FolderPage>> children(String? parentId, {int page = 1});

  /// One folder by id (to reopen the sidebar where the list's folder is).
  Future<Result<FolderEntry?>> folder(String id);
}

/// [FolderSource] over the active session: reads go through `session.run`
/// (offline tracking, late answers dropped after a server switch).
class SessionFolderSource implements FolderSource {
  SessionFolderSource(this.session)
    : _repo = FolderRepository(session.client, log: session.log);

  final ServerSession session;
  final FolderRepository _repo;

  /// Folders per level page. A level with more shows "Load more".
  static const int pageSize = 200;

  @override
  Future<Result<FolderPage>> children(String? parentId, {int page = 1}) =>
      session.run(
        () => _repo.children(parentId, page: page, perPage: pageSize),
      );

  @override
  Future<Result<FolderEntry?>> folder(String id) =>
      session.run(() => _repo.folder(id));
}

/// The active session's [FolderSource]; null without a session.
final Provider<FolderSource?> folderSourceProvider = Provider<FolderSource?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  return session == null ? null : SessionFolderSource(session);
});

/// Whether [kind]'s list offers the folders sidebar on this server
/// (capability-gated, COMPAT-RANGE `folderSidebar`).
final folderSidebarSupportedProvider = Provider.family<bool, BrowseKind>((
  Ref ref,
  BrowseKind kind,
) {
  final ServerCapabilities? caps = ref
      .watch(capabilitiesProvider)
      .value
      ?.valueOrNull;
  return folderSidebarSupported(caps, kind);
});

/// One level page of the tree: `(parent id or null, page)`.
typedef FolderLevelKey = ({String? parentId, int page});

/// A page of one folder level, kept while the sidebar shows it.
final folderLevelProvider = FutureProvider.autoDispose
    .family<Result<FolderPage>, FolderLevelKey>((
      Ref ref,
      FolderLevelKey key,
    ) async {
      final FolderSource? src = ref.watch(folderSourceProvider);
      if (src == null) return const Err<FolderPage>(CancelledFailure());
      return src.children(key.parentId, page: key.page);
    });

/// Items of one kind in a folder and below it (the count beside each
/// folder row). The Browse source memoizes counts per filter shape, so
/// revisiting a level costs no request.
typedef FolderCountKey = ({BrowseKind kind, String id, String path});

final folderCountProvider = FutureProvider.autoDispose
    .family<Result<int>, FolderCountKey>((Ref ref, FolderCountKey key) async {
      final BrowseSource? src = ref.watch(browseSourceProvider);
      if (src == null) return const Err<int>(CancelledFailure());
      return src.count(
        key.kind,
        filter: folderFilterInput(key.kind, FolderRef(key.id, key.path)),
      );
    });
