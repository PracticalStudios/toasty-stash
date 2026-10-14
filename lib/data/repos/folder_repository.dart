import 'package:graphql_flutter/graphql_flutter.dart';

import '../../core/logging.dart';
import '../../core/result.dart';
import '../graphql/__generated/operations/entities/folders.graphql.dart';
import 'entities/entity_repository.dart' show runRawOperation;

/// One folder of the server's library tree (C8 folders sidebar).
class FolderEntry {
  const FolderEntry({required this.id, required this.path, this.parentId});

  final String id;

  /// Full path as the server stores it (Windows or POSIX separators).
  final String path;

  /// Null for a library root.
  final String? parentId;

  /// Last path segment. Derived from [path] because `Folder.basename`
  /// only exists on v0.31.0+ servers.
  String get name => folderBaseName(path);

  @override
  bool operator ==(Object other) =>
      other is FolderEntry &&
      other.id == id &&
      other.path == path &&
      other.parentId == parentId;

  @override
  int get hashCode => Object.hash(id, path, parentId);

  @override
  String toString() => 'FolderEntry($id, $path)';
}

/// Last segment of [path] for either separator; the path itself when it
/// has none (a drive root such as `C:\` keeps its letter).
String folderBaseName(String path) {
  String p = path;
  while (p.length > 1 && (p.endsWith('/') || p.endsWith(r'\'))) {
    p = p.substring(0, p.length - 1);
  }
  final int cut = p.lastIndexOf(RegExp(r'[\\/]'));
  // No separator left (a drive root such as `C:\`): keep it as stored.
  if (cut < 0) return path;
  if (cut == p.length - 1) return p;
  return p.substring(cut + 1);
}

/// One page of one folder level.
class FolderPage {
  const FolderPage({required this.folders, required this.count});

  final List<FolderEntry> folders;

  /// Folders at this level on the server.
  final int count;

  bool get hasMore => folders.length < count;
}

/// Folder reads (`findFolders`, `findFolder`). Only fields every supported
/// server has are read (`id`, `path`, `parent_folder.id`), so the same
/// documents work on v0.30.x and v0.31.x. The caller gates use on the
/// `folderSidebar` capability.
///
/// Cost: one request per level page; a level of N folders is O(N) memory
/// for the page held by the caller.
class FolderRepository {
  FolderRepository(this._client, {this.log});

  final GraphQLClient _client;
  final RedactingLogger? log;

  /// Largest page asked for (`per_page: -1` is never sent).
  static const int maxPerPage = 500;

  /// The folders directly under [parentId], or the library roots when it
  /// is null, sorted by path.
  Future<Result<FolderPage>> children(
    String? parentId, {
    int page = 1,
    int perPage = 200,
  }) {
    if (page < 1 || perPage < 1 || perPage > maxPerPage) {
      return Future<Result<FolderPage>>.value(
        Err<FolderPage>(
          GraphQLValidationFailure('bad folder page $page/$perPage'),
        ),
      );
    }
    return runRawOperation<FolderPage>(
      client: _client,
      log: log,
      document: documentNodeQueryFindFolders,
      operationName: 'FindFolders',
      variables: <String, dynamic>{
        'folder_filter': <String, dynamic>{
          'parent_folder': parentId == null
              ? <String, dynamic>{'modifier': 'IS_NULL'}
              : <String, dynamic>{
                  'value': <String>[parentId],
                  'modifier': 'INCLUDES',
                  'depth': 0,
                },
        },
        'filter': <String, dynamic>{
          'page': page,
          'per_page': perPage,
          'sort': 'path',
          'direction': 'ASC',
        },
      },
      map: (Map<String, dynamic> d) {
        final Query$FindFolders$findFolders r = Query$FindFolders.fromJson(d)
            .findFolders;
        return FolderPage(
          count: r.count,
          folders: <FolderEntry>[
            for (final Fragment$FolderRow f in r.folders) _entry(f),
          ],
        );
      },
    );
  }

  /// One folder. `findFolder` is non-null in the schema, so a folder the
  /// server no longer has comes back as an error ("no rows"), which the
  /// caller treats like any unreadable folder.
  Future<Result<FolderEntry?>> folder(String id) =>
      runRawOperation<FolderEntry?>(
        client: _client,
        log: log,
        document: documentNodeQueryFindFolder,
        operationName: 'FindFolder',
        variables: <String, dynamic>{'id': id},
        map: (Map<String, dynamic> d) => d['findFolder'] == null
            ? null
            : _entry(Query$FindFolder.fromJson(d).findFolder),
      );

  static FolderEntry _entry(Fragment$FolderRow f) =>
      FolderEntry(id: f.id, path: f.path, parentId: f.parent_folder?.id);
}
