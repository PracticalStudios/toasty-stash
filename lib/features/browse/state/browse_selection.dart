import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../edit/data/content_edit_source.dart';
import '../../edit/data/merge_source.dart' show mergeMaxItems;
import '../../edit/domain/edit_kinds.dart' show editKindOf;
import '../model/browse_item.dart';
import 'browse_controller.dart';

/// Most items "select all matching" takes (C10). Beyond it the user is
/// asked to narrow the filter: ids are read in pages of
/// [browseSelectPage], so a full selection costs at most 10 requests and
/// O(10 000) ids (~1 MB) of memory.
const int browseSelectAllMax = 10000;

/// Ids read per request by "select all matching".
const int browseSelectPage = 1000;

/// Why "select all matching" did not select.
enum BrowseSelectAllIssue {
  /// More matches than [browseSelectAllMax].
  tooMany,

  /// The ids could not be read ([BrowseSelection.failure]).
  failed,
}

/// Multi-selection of one Browse list (C10): whether selection mode is on
/// and the chosen ids in the order they were chosen.
class BrowseSelection {
  const BrowseSelection({
    this.active = false,
    this.ids = const <String>{},
    this.loadingAll = false,
    this.issue,
    this.failure,
    this.matchCount,
  });

  final bool active;

  /// Chosen ids (insertion order; unmodifiable).
  final Set<String> ids;

  /// "Select all matching" is reading ids.
  final bool loadingAll;
  final BrowseSelectAllIssue? issue;
  final Failure? failure;

  /// Matches on the server at the last "select all matching".
  final int? matchCount;

  int get count => ids.length;
  bool contains(String id) => ids.contains(id);

  BrowseSelection _with(
    Set<String> ids, {
    bool? loadingAll,
    BrowseSelectAllIssue? issue,
    Failure? failure,
    int? matchCount,
  }) => BrowseSelection(
    active: active,
    ids: UnmodifiableSetView<String>(ids),
    loadingAll: loadingAll ?? false,
    issue: issue,
    failure: failure,
    matchCount: matchCount ?? this.matchCount,
  );
}

/// Selection of one list; each change is O(1) except the "all" actions,
/// which are O(loaded) or O(matching ≤ [browseSelectAllMax]).
class BrowseSelectionController extends Notifier<BrowseSelection> {
  BrowseSelectionController(this.list);

  final BrowseListId list;
  int _epoch = 0;

  @override
  BrowseSelection build() {
    ref.watch(contentEditSourceProvider);
    return const BrowseSelection();
  }

  /// Starts selection mode with nothing chosen.
  void enter() {
    _epoch++;
    state = const BrowseSelection(active: true);
  }

  /// Leaves selection mode and forgets the choice.
  void exit() {
    _epoch++;
    state = const BrowseSelection();
  }

  /// Keeps selection mode on and chooses nothing (the list changed).
  void clear() {
    if (!state.active) return;
    _epoch++;
    state = const BrowseSelection(active: true);
  }

  void toggle(String id) {
    if (!state.active) return;
    final LinkedHashSet<String> next = LinkedHashSet<String>.of(state.ids);
    if (!next.remove(id)) next.add(id);
    state = state._with(next);
  }

  /// Adds every item in memory ([loaded]).
  void selectLoaded(Iterable<BrowseItem> loaded) {
    if (!state.active) return;
    state = state._with(
      LinkedHashSet<String>.of(state.ids)
        ..addAll(<String>[for (final BrowseItem i in loaded) i.id]),
    );
  }

  /// Flips the choice of every item in memory ([loaded]); chosen items not
  /// in memory stay chosen.
  void invertLoaded(Iterable<BrowseItem> loaded) {
    if (!state.active) return;
    final LinkedHashSet<String> next = LinkedHashSet<String>.of(state.ids);
    for (final BrowseItem i in loaded) {
      if (!next.remove(i.id)) next.add(i.id);
    }
    state = state._with(next);
  }

  /// Chooses every item matching the list's text and filter on the
  /// server (by ids, [browseSelectPage] at a time). More than
  /// [browseSelectAllMax] matches selects nothing and sets
  /// [BrowseSelectAllIssue.tooMany].
  Future<void> selectAllMatching() async {
    final ContentEditSource? source = ref.read(contentEditSourceProvider);
    if (source == null || !state.active || state.loadingAll) return;
    final BrowseListState ls = ref.read(browseListProvider(list));
    final Map<String, dynamic>? filter = ls.query.filterInput;
    final String? q = ls.query.trimmedQ;
    final int epoch = ++_epoch;
    state = state._with(state.ids, loadingAll: true);
    final LinkedHashSet<String> found = LinkedHashSet<String>();
    int? total;
    for (int page = 1; ; page++) {
      final Result<IdsPage> r = await source.ids(
        editKindOf(list.kind),
        q: q,
        filter: filter == null || filter.isEmpty ? null : filter,
        page: page,
        perPage: browseSelectPage,
      );
      if (!ref.mounted || epoch != _epoch) return;
      switch (r) {
        case Err<IdsPage>(:final Failure failure):
          state = state._with(
            state.ids,
            issue: BrowseSelectAllIssue.failed,
            failure: failure,
          );
          return;
        case Ok<IdsPage>(:final IdsPage value):
          total = value.count;
          if (total > browseSelectAllMax) {
            state = state._with(
              state.ids,
              issue: BrowseSelectAllIssue.tooMany,
              matchCount: total,
            );
            return;
          }
          found.addAll(value.ids);
          if (value.ids.length < browseSelectPage || found.length >= total) {
            state = state._with(
              LinkedHashSet<String>.of(state.ids)..addAll(found),
              matchCount: total,
            );
            return;
          }
      }
    }
  }

  /// Forgets the last "select all" issue once it was shown.
  void clearIssue() {
    if (state.issue == null) return;
    state = state._with(state.ids);
  }

  /// After a merge from the selection bar (P3.4): a [complete] merge
  /// leaves selection mode; otherwise the [merged]-away items leave the
  /// selection.
  void afterMerge({required bool complete, required Iterable<String> merged}) {
    if (complete) {
      exit();
    } else {
      removeIds(merged);
    }
  }

  /// Drops ids that are gone (after a delete).
  void removeIds(Iterable<String> ids) {
    final LinkedHashSet<String> next = LinkedHashSet<String>.of(state.ids)
      ..removeAll(ids);
    state = state._with(next);
  }
}

/// Selection per list. Auto-disposed with the list's screen.
final browseSelectionProvider = NotifierProvider.autoDispose
    .family<BrowseSelectionController, BrowseSelection, BrowseListId>(
      BrowseSelectionController.new,
    );

/// Whether the selection bar offers Merge (P3.4): the kind can be merged
/// on this server ([available], from `mergeAvailableProvider`) and 2 to
/// [mergeMaxItems] items are chosen.
bool browseSelectionMergeable(BrowseSelection s, {required bool available}) =>
    available && !s.loadingAll && s.count >= 2 && s.count <= mergeMaxItems;
