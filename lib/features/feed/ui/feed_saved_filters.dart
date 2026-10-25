/// Saved filters in the Feed's Filter window (D161, D164 item 7: a "Saved
/// filters" chip, Browse's name dialog, separate Scenes and Galleries
/// lists).
///
/// The sheet, the name dialog and the rename / delete flows are Browse's
/// (`showSavedFiltersSheetFor`); this host feeds them the Feed's draft.
/// Like the Stash Feed plugin, a saved filter replaces only the criteria
/// of its own type and a tap on the selected one empties that type. The
/// Feed keeps its own sort and mode. D255 (as the web UI): the filter's
/// search text becomes that type's search chip (none when it has no
/// text), and the Feed's search box is left as it is. Saving writes the
/// search in effect for that type: the chip's text, else the typed text.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../app/session/session_providers.dart' show activeServerProvider;
import '../../browse/data/browse_source.dart';
import '../../browse/domain/object_filter.dart';
import '../../browse/domain/saved_filter.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_controller.dart'
    show browseSavedFiltersProvider;
import '../../browse/state/browse_query.dart';
import '../../browse/state/saved_filter_changes.dart';
import '../../browse/ui/saved_filters_host.dart';
import '../domain/feed_items.dart';
import '../state/feed_controller.dart';

/// The saved filter a type's criteria were taken from (or saved as).
@immutable
class FeedSavedPick {
  const FeedSavedPick({
    required this.id,
    required this.name,
    required this.criteria,
  });

  final String id;
  final String name;

  /// The criteria as they were when picked, to tell a later edit.
  final String criteria;
}

/// The picks of the open Feed, per type. In memory only, like the Feed's
/// filters; a pick counts only while that type's criteria still equal it
/// (an edit clears the highlight, as in the plugin).
class FeedSavedPicks extends Notifier<Map<BrowseKind, FeedSavedPick>> {
  /// Ids are small integers on every server, so the picks start empty
  /// again when the active server changes.
  @override
  Map<BrowseKind, FeedSavedPick> build() {
    ref.watch(activeServerProvider.select((s) => s?.id));
    // A saved filter renamed or deleted on this server from Browse, Reels
    // or the Feed itself (events of other servers are ignored).
    ref.listen<SavedFilterChange?>(savedFilterChangesProvider, (
      SavedFilterChange? _,
      SavedFilterChange? c,
    ) {
      if (c == null || c.serverId != ref.read(activeServerProvider)?.id) {
        return;
      }
      final String? name = c.name;
      if (name != null) {
        rename(c.id, name);
        return;
      }
      state = <BrowseKind, FeedSavedPick>{
        for (final MapEntry<BrowseKind, FeedSavedPick> e in state.entries)
          if (e.value.id != c.id) e.key: e.value,
      };
    });
    return const <BrowseKind, FeedSavedPick>{};
  }

  /// Clear filters: no type has a pick any more (a saved filter with no
  /// criteria would otherwise match every empty state).
  void clear() {
    if (state.isNotEmpty) state = const <BrowseKind, FeedSavedPick>{};
  }

  void set(BrowseKind kind, FeedSavedPick? pick) {
    final Map<BrowseKind, FeedSavedPick> next = <BrowseKind, FeedSavedPick>{
      ...state,
    };
    if (pick == null) {
      next.remove(kind);
    } else {
      next[kind] = pick;
    }
    state = next;
  }

  void rename(String id, String name) {
    state = <BrowseKind, FeedSavedPick>{
      for (final MapEntry<BrowseKind, FeedSavedPick> e in state.entries)
        e.key: e.value.id == id
            ? FeedSavedPick(id: id, name: name, criteria: e.value.criteria)
            : e.value,
    };
  }
}

final NotifierProvider<FeedSavedPicks, Map<BrowseKind, FeedSavedPick>>
feedSavedPicksProvider =
    NotifierProvider<FeedSavedPicks, Map<BrowseKind, FeedSavedPick>>(
      FeedSavedPicks.new,
    );

String _pickKey(ObjectFilter f, String? chip) =>
    jsonEncode(<Object?>[f.toSavedJson(), chip]);

/// The pick of [kind] while [filter] (that type's draft criteria) still
/// equals it; null otherwise.
FeedSavedPick? activeFeedPick(
  Map<BrowseKind, FeedSavedPick> picks,
  BrowseKind kind,
  ObjectFilter filter,
  String? chip,
) {
  final FeedSavedPick? p = picks[kind];
  return p != null && p.criteria == _pickKey(filter, chip) ? p : null;
}

/// The Feed Filter window's host for the saved filters sheet.
class FeedSavedHost extends SavedFiltersHost {
  FeedSavedHost({
    required this.kind,
    required this.draft,
    required ProviderContainer container,
  }) : _c = container;

  /// The app's providers; kept so a write finishing after the sheet closed
  /// still lands.
  final ProviderContainer _c;

  @override
  final BrowseKind kind;

  /// The window's draft; picking and saving read and change it.
  final ValueNotifier<FeedFilters> draft;

  bool get _scenes => kind == BrowseKind.scene;

  ObjectFilter get _criteria =>
      _scenes ? draft.value.scenes : draft.value.galleries;

  void _setCriteria(ObjectFilter f) => draft.value = _scenes
      ? draft.value.copyWith(scenes: f)
      : draft.value.copyWith(galleries: f);

  @override
  bool get canSetDefault => false;

  @override
  String? watchActiveId(WidgetRef ref) => activeFeedPick(
    ref.watch(feedSavedPicksProvider),
    kind,
    _criteria,
    draft.value.chipOf(scenesType: _scenes),
  )?.id;

  @override
  String? activeName(WidgetRef ref) => activeFeedPick(
    _c.read(feedSavedPicksProvider),
    kind,
    _criteria,
    draft.value.chipOf(scenesType: _scenes),
  )?.name;

  /// Replaces this type's criteria and search chip with the saved
  /// filter's and applies the draft to the Feed. The search box, sort and
  /// mode stay as they are.
  @override
  void apply(WidgetRef ref, SavedFilter f) {
    final String? id = f.id;
    final ObjectFilter next = f.objectFilter ?? ObjectFilter(kind.entity);
    _setCriteria(next);
    draft.value = draft.value.withChip(
      scenesType: _scenes,
      text: f.findFilter.q,
    );
    if (id != null) {
      _c
          .read(feedSavedPicksProvider.notifier)
          .set(
            kind,
            FeedSavedPick(
              id: id,
              name: f.name,
              criteria: _pickKey(next, draft.value.chipOf(scenesType: _scenes)),
            ),
          );
    }
    _c.read(feedControllerProvider.notifier).setFilters(draft.value);
  }

  /// Empties this type's criteria and search chip and applies the draft.
  @override
  void clearActive(WidgetRef ref) {
    _setCriteria(ObjectFilter(kind.entity));
    draft.value = draft.value.withChip(scenesType: _scenes);
    _c.read(feedSavedPicksProvider.notifier).set(kind, null);
    _c.read(feedControllerProvider.notifier).setFilters(draft.value);
  }

  @override
  Future<Result<SavedFilter>> saveCurrent(
    WidgetRef ref,
    String name, {
    String? overwriteId,
  }) async {
    final BrowseSource? src = _c.read(browseSourceProvider);
    if (src == null) return const Err<SavedFilter>(CancelledFailure());
    final String? server = _c.read(activeServerProvider)?.id;
    final ObjectFilter criteria = _criteria;
    final SavedFilter toSave = await _toWrite(
      src,
      name.trim(),
      criteria,
      overwriteId,
    );
    final Result<SavedFilter> r = await src.saveFilter(toSave);
    if (r case Ok<SavedFilter>(:final SavedFilter value)) {
      final String? id = value.id;
      if (id != null) {
        _c
            .read(feedSavedPicksProvider.notifier)
            .set(
              kind,
              FeedSavedPick(
                id: id,
                name: value.name,
                criteria: _pickKey(
                  criteria,
                  draft.value.chipOf(scenesType: _scenes),
                ),
              ),
            );
      }
      _c.invalidate(browseSavedFiltersProvider);
      // A Replace can change the name's case only: that is a rename too.
      if (overwriteId != null) {
        _c
            .read(savedFilterChangesProvider.notifier)
            .renamed(server, overwriteId, value.name);
      }
    }
    return r;
  }

  /// The search in effect for this type (D255): its chip, else the box.
  String get _searchInEffect =>
      draft.value.chipOf(scenesType: _scenes) ?? draft.value.search.trim();

  /// A new filter holds the criteria, the search in effect and the
  /// entity's default sort. Replacing keeps every other field of the
  /// stored filter (sort, per page, display options, anything unknown);
  /// only the name, the criteria and the search text change.
  Future<SavedFilter> _toWrite(
    BrowseSource src,
    String name,
    ObjectFilter criteria,
    String? overwriteId,
  ) async {
    final SavedFilter fresh = BrowseQuery(
      kind: kind,
      q: _searchInEffect,
      filter: criteria,
    ).toSavedFilter(name: name, id: overwriteId);
    if (overwriteId == null) return fresh;
    final SavedFilter? old = (await src.savedFilter(overwriteId)).valueOrNull;
    if (old == null) return fresh;
    final Map<String, dynamic> json = old.toSavedJson();
    final Object? oldFind = json['find_filter'];
    final Map<String, dynamic> find = oldFind is Map
        ? Map<String, dynamic>.from(oldFind)
        : <String, dynamic>{};
    final String q = _searchInEffect;
    if (q.isEmpty) {
      find.remove('q');
    } else {
      find['q'] = q;
    }
    json['name'] = name;
    json['find_filter'] = find.isEmpty
        ? fresh.toSavedJson()['find_filter']
        : find;
    json['object_filter'] = criteria.toSavedJson();
    return SavedFilter.parse(json);
  }

  @override
  Future<Result<SavedFilter>> renameSaved(
    WidgetRef ref,
    SavedFilter f,
    String name,
  ) async {
    final BrowseSource? src = _c.read(browseSourceProvider);
    if (src == null || f.id == null) {
      return const Err<SavedFilter>(CancelledFailure());
    }
    final String? server = _c.read(activeServerProvider)?.id;
    final Result<SavedFilter> r = await src.saveFilter(f.withName(name.trim()));
    if (r case Ok<SavedFilter>(:final SavedFilter value)) {
      _c.invalidate(browseSavedFiltersProvider);
      _c
          .read(savedFilterChangesProvider.notifier)
          .renamed(server, f.id!, value.name);
    }
    return r;
  }

  /// Deleting the selected filter leaves the criteria on screen, unlinked
  /// from it (as in Browse).
  @override
  Future<Result<bool>> deleteSaved(WidgetRef ref, String id) async {
    final BrowseSource? src = _c.read(browseSourceProvider);
    if (src == null) return const Err<bool>(CancelledFailure());
    final String? server = _c.read(activeServerProvider)?.id;
    final Result<bool> r = await src.deleteFilter(id);
    if (r.isOk) {
      _c.invalidate(browseSavedFiltersProvider);
      _c.read(savedFilterChangesProvider.notifier).deleted(server, id);
    }
    return r;
  }
}
