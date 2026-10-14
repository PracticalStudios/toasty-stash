/// How a folder chosen in the folders sidebar (C8) becomes part of a Browse
/// list's filter, and how it is read back.
///
/// The folder is an ordinary criterion of the list's [ObjectFilter], so it
/// shows as a chip, is saved with saved filters, and restores with the
/// list:
/// * scenes and images: `files_filter.parent_folder` (the files of the
///   item live in the folder or below it);
/// * galleries: the gallery's own `parent_folder` (v0.31.0+ only).
///
/// Both use depth -1: the folder and every folder below it, the same set
/// the sidebar counts.
library;

import '../../../app/session/server_capabilities.dart';
import '../domain/criterion.dart';
import '../domain/filter_entity.dart';
import '../domain/object_filter.dart';
import '../model/browse_kind.dart';

/// A folder picked in the sidebar: its id and full path (the chip label).
class FolderRef {
  const FolderRef(this.id, this.path);

  final String id;
  final String path;

  @override
  bool operator ==(Object other) =>
      other is FolderRef && other.id == id && other.path == path;

  @override
  int get hashCode => Object.hash(id, path);

  @override
  String toString() => 'FolderRef($id, $path)';
}

/// Kinds with a folders sidebar (upstream v0.31: scenes, images,
/// galleries).
const Set<BrowseKind> folderKinds = <BrowseKind>{
  BrowseKind.scene,
  BrowseKind.image,
  BrowseKind.gallery,
};

const String _files = 'files_filter';
const String _parent = 'parent_folder';

/// Whether [kind]'s list offers the folders sidebar on a server with
/// [caps] (COMPAT-RANGE `folderSidebar`): `findFolders` must exist, plus
/// the filter field the kind uses. Unknown capabilities hide it.
bool folderSidebarSupported(ServerCapabilities? caps, BrowseKind kind) {
  if (caps == null || !caps.folderSidebar || !folderKinds.contains(kind)) {
    return false;
  }
  return kind == BrowseKind.gallery
      ? caps.supportsFilterKey(FilterEntity.gallery.graphqlInputType, _parent)
      : caps.supportsFilterKey(kind.entity.graphqlInputType, _files);
}

/// The saved-filter (web UI) form of the folder criterion.
Map<String, dynamic> _parentJson(FolderRef folder) => <String, dynamic>{
  'modifier': 'INCLUDES',
  'value': <String, dynamic>{
    'items': <Map<String, dynamic>>[
      <String, dynamic>{'id': folder.id, 'label': folder.path},
    ],
    'depth': -1,
  },
};

/// The GraphQL filter input that lists [kind]'s items in [folder] (and
/// below it). Used for the sidebar's counts.
Map<String, dynamic> folderFilterInput(BrowseKind kind, FolderRef folder) =>
    withFolder(ObjectFilter(kind.entity), kind, folder).toGraphQL().input;

/// [filter] with its folder replaced by [folder] (null removes it). Other
/// `files_filter` criteria are kept.
ObjectFilter withFolder(
  ObjectFilter filter,
  BrowseKind kind,
  FolderRef? folder,
) {
  if (!folderKinds.contains(kind)) return filter;
  if (kind == BrowseKind.gallery) {
    return folder == null
        ? filter.without(_parent)
        : filter.withCriterion(
            Criterion.parse(kind.entity, _parent, _parentJson(folder)),
          );
  }
  final Criterion? existing = filter[_files];
  ObjectFilter files = existing is SubFilterCriterion
      ? existing.filter
      : ObjectFilter(FilterEntity.file);
  files = folder == null
      ? files.without(_parent)
      : files.withCriterion(
          Criterion.parse(FilterEntity.file, _parent, _parentJson(folder)),
        );
  if (files.isEmpty) return filter.without(_files);
  return filter.withCriterion(SubFilterCriterion(id: _files, filter: files));
}

/// The folder [filter] limits [kind]'s list to, or null. Only a plain
/// "includes one folder" criterion counts as the sidebar's folder.
FolderRef? selectedFolder(ObjectFilter filter, BrowseKind kind) {
  if (!folderKinds.contains(kind)) return null;
  final Criterion? c = kind == BrowseKind.gallery
      ? filter[_parent]
      : switch (filter[_files]) {
          SubFilterCriterion(filter: final ObjectFilter f) => f[_parent],
          _ => null,
        };
  return _refOf(c);
}

/// The folder of a chip's criterion ([Criterion.id] `files_filter` or
/// `parent_folder`), or null when it is not a sidebar folder.
FolderRef? folderOfCriterion(Criterion c) => switch (c) {
  SubFilterCriterion(id: _files, filter: final ObjectFilter f)
      when f.criteria.length == 1 =>
    _refOf(f[_parent]),
  IdsCriterion(id: _parent) => _refOf(c),
  _ => null,
};

FolderRef? _refOf(Criterion? c) {
  if (c is! IdsCriterion) return null;
  final List<IdLabel>? items = c.items;
  if (items == null || items.length != 1) return null;
  if (c.modifier.wire != 'INCLUDES') return null;
  if ((c.excluded ?? const <IdLabel>[]).isNotEmpty) return null;
  final IdLabel i = items.single;
  return FolderRef(i.id, i.label ?? i.id);
}
