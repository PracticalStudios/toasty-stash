import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../domain/saved_filter.dart';
import '../model/browse_kind.dart';
import '../state/browse_controller.dart';

/// What the saved-filters sheet (list, save, rename, delete and the name
/// dialog in browse_sheets.dart) needs from the screen that opens it. The
/// sheet is Browse's; the Feed's Filter window (D161) opens the same one
/// with its own host, so both share the code and the words.
abstract class SavedFiltersHost {
  /// The kind whose saved filters are listed (Scenes or Galleries).
  BrowseKind get kind;

  /// The active saved filter's id; watched, so the sheet follows it.
  String? watchActiveId(WidgetRef ref);

  /// The active saved filter's name (offered first by Save).
  String? activeName(WidgetRef ref);

  /// Whether a filter can be made the server's default (not in the Feed).
  bool get canSetDefault => true;

  /// A tap on a saved filter that is not active.
  void apply(WidgetRef ref, SavedFilter f);

  /// A tap on the active saved filter.
  void clearActive(WidgetRef ref);

  /// Saves the current criteria as [name] (over [overwriteId] when given).
  Future<Result<SavedFilter>> saveCurrent(
    WidgetRef ref,
    String name, {
    String? overwriteId,
  });

  Future<Result<SavedFilter>> renameSaved(
    WidgetRef ref,
    SavedFilter f,
    String name,
  );

  Future<Result<bool>> deleteSaved(WidgetRef ref, String id);
}

/// Browse's own host: the list's controller does the work.
class BrowseListSavedHost extends SavedFiltersHost {
  BrowseListSavedHost(this.list);

  final BrowseListId list;

  @override
  BrowseKind get kind => list.kind;

  BrowseController _ctl(WidgetRef ref) =>
      ref.read(browseListProvider(list).notifier);

  @override
  String? watchActiveId(WidgetRef ref) => ref.watch(
    browseListProvider(list)
        .select((BrowseListState s) => s.query.savedFilterId),
  );

  @override
  String? activeName(WidgetRef ref) =>
      ref.read(browseListProvider(list)).query.savedFilterName;

  @override
  void apply(WidgetRef ref, SavedFilter f) => _ctl(ref).applySaved(f);

  @override
  void clearActive(WidgetRef ref) => _ctl(ref).clearSaved();

  @override
  Future<Result<SavedFilter>> saveCurrent(
    WidgetRef ref,
    String name, {
    String? overwriteId,
  }) => _ctl(ref).saveCurrent(name, overwriteId: overwriteId);

  @override
  Future<Result<SavedFilter>> renameSaved(
    WidgetRef ref,
    SavedFilter f,
    String name,
  ) => _ctl(ref).renameSaved(f, name);

  @override
  Future<Result<bool>> deleteSaved(WidgetRef ref, String id) =>
      _ctl(ref).deleteSaved(id);
}
