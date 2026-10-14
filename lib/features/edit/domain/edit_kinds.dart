/// Edit kinds <-> Browse kinds (routes, names, requests). Pure mapping, so
/// state and data code can use it without reaching into edit UI (B2-9).
library;

import '../../../data/models/edit/edit_snapshot.dart' show EditEntity;
import '../../browse/model/browse_kind.dart';

/// The Browse kind of an edit kind (routes, names).
BrowseKind browseKindOf(EditEntity kind) => switch (kind) {
  EditEntity.scene => BrowseKind.scene,
  EditEntity.performer => BrowseKind.performer,
  EditEntity.studio => BrowseKind.studio,
  EditEntity.tag => BrowseKind.tag,
  EditEntity.group => BrowseKind.group,
  EditEntity.gallery => BrowseKind.gallery,
  EditEntity.image => BrowseKind.image,
  EditEntity.marker => BrowseKind.marker,
};

/// The edit kind of a Browse kind.
EditEntity editKindOf(BrowseKind kind) => switch (kind) {
  BrowseKind.scene => EditEntity.scene,
  BrowseKind.performer => EditEntity.performer,
  BrowseKind.studio => EditEntity.studio,
  BrowseKind.tag => EditEntity.tag,
  BrowseKind.group => EditEntity.group,
  BrowseKind.gallery => EditEntity.gallery,
  BrowseKind.image => EditEntity.image,
  BrowseKind.marker => EditEntity.marker,
};
