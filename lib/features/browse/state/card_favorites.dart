/// The latest favorite flag and rating of performer, studio and tag cards
/// known this app run (D72.2, dd-r2 N2/N3), by card key (`performer-12`):
/// one source of truth for every card's heart and its "⋮" rows.
///
/// Every favorite or rating change lands here: a card's "⋮" menu, the
/// entity page (its loads, pill writes, Undo and failed writes going back,
/// through `EntityDetailController`) and the editor (an edit event drops
/// the entry and reads the entity again). Lists keep their loaded items; a
/// card shows the value here when there is one, else its list's value.
/// Memory: one small entry per entity changed or opened this run.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/models/edit/edit_snapshot.dart' show EditEntity;
import '../../edit/state/edit_events.dart';
import '../../entities/data/entity_detail_source.dart';
import '../../entities/domain/entity_detail.dart';
import '../model/browse_item.dart';
import '../model/browse_kind.dart';

/// Key of [kind] [id] in [cardFavoritesProvider] and [cardRatingsProvider].
String cardEntityKey(BrowseKind kind, String id) => '${kind.segment}-$id';

/// Key of [item] in [cardFavoritesProvider].
String cardFavoriteKey(BrowseItem item) => cardEntityKey(item.kind, item.id);

/// Favorite flags known this run, by [cardEntityKey].
class CardFavorites extends Notifier<Map<String, bool>> {
  @override
  Map<String, bool> build() {
    // Per server: another server's ids mean other items.
    ref.watch(activeServerProvider);
    ref.listen<EditEvent?>(editEventsProvider, (EditEvent? _, EditEvent? e) {
      if (e != null) _onEdit(e);
    });
    return const <String, bool>{};
  }

  /// Entity pages open now, by [cardEntityKey] (a page reloads after an
  /// edit and records what it read, so no second read is needed).
  final Map<String, int> _pages = <String, int>{};

  /// An entity page for [kind] [id] opened; call the returned function
  /// when it closes.
  void Function() pageOpened(BrowseKind kind, String id) {
    final String key = cardEntityKey(kind, id);
    _pages[key] = (_pages[key] ?? 0) + 1;
    return () {
      final int n = (_pages[key] ?? 1) - 1;
      if (n <= 0) {
        _pages.remove(key);
      } else {
        _pages[key] = n;
      }
    };
  }

  void set(BrowseItem item, bool favorite) =>
      setFor(item.kind, item.id, favorite);

  void setFor(BrowseKind kind, String id, bool favorite) {
    final String key = cardEntityKey(kind, id);
    if (state[key] == favorite) return;
    state = <String, bool>{...state, key: favorite};
  }

  void _forget(Set<String> keys) {
    if (!keys.any(state.containsKey)) return;
    state = <String, bool>{...state}
      ..removeWhere((String k, bool _) => keys.contains(k));
  }

  /// A list (re)loaded [items] from the server: what is known of them this
  /// run is dropped, so the fresh list value wins (dd-r3 N13: a favorite
  /// changed in the Stash web UI shows after a pull-to-refresh or page
  /// reload, instead of the value stored earlier).
  void forgetItems(Iterable<BrowseItem> items) =>
      _forget(<String>{for (final BrowseItem i in items) cardFavoriteKey(i)});

  /// An editor saved, undid or deleted entities: what is known of them is
  /// dropped, and one edited entity is read again, so every card follows
  /// the editor's favorite and rating.
  void _onEdit(EditEvent e) {
    final BrowseKind? kind = switch (e.kind) {
      EditEntity.performer => BrowseKind.performer,
      EditEntity.studio => BrowseKind.studio,
      EditEntity.tag => BrowseKind.tag,
      _ => null,
    };
    if (kind == null) return;
    final Set<String> ids = e.ids.isEmpty ? <String>{e.id} : e.ids;
    final Set<String> keys = <String>{
      for (final String id in ids) cardEntityKey(kind, id),
    };
    _forget(keys);
    ref.read(cardRatingsProvider.notifier)._forget(keys);
    if (e.type != EditEventType.updated || ids.length != 1) return;
    if (_pages.containsKey(keys.first)) return;
    final EntityDetailSource? source = ref.read(entityDetailSourceProvider);
    if (source == null) return;
    unawaited(_readAgain(source, kind, ids.first));
  }

  Future<void> _readAgain(
    EntityDetailSource source,
    BrowseKind kind,
    String id,
  ) async {
    final Result<EntityDetail?> r = await source.load(kind, id);
    if (!ref.mounted) return;
    if (r case Ok<EntityDetail?>(value: final EntityDetail d)) {
      final bool? favorite = d.favorite;
      if (favorite != null) setFor(kind, id, favorite);
      ref.read(cardRatingsProvider.notifier).setFor(kind, id, d.rating100);
    }
  }
}

final NotifierProvider<CardFavorites, Map<String, bool>> cardFavoritesProvider =
    NotifierProvider<CardFavorites, Map<String, bool>>(CardFavorites.new);

/// Whether [item] is a favorite now (the latest known value first).
bool cardFavoriteOf(Map<String, bool> known, BrowseItem item) =>
    known[cardFavoriteKey(item)] ?? item.favorite;

/// Ratings (1–100; 0 for none) known this run, by [cardEntityKey]; a
/// card's Rate starts from here and its Undo writes back what it held.
class CardRatings extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() {
    ref.watch(activeServerProvider);
    return const <String, int>{};
  }

  void setFor(BrowseKind kind, String id, int? rating100) {
    final String key = cardEntityKey(kind, id);
    final int v = rating100 ?? 0;
    if (state[key] == v) return;
    state = <String, int>{...state, key: v};
  }

  void _forget(Set<String> keys) {
    if (!keys.any(state.containsKey)) return;
    state = <String, int>{...state}
      ..removeWhere((String k, int _) => keys.contains(k));
  }
}

final NotifierProvider<CardRatings, Map<String, int>> cardRatingsProvider =
    NotifierProvider<CardRatings, Map<String, int>>(CardRatings.new);

/// [item]'s rating now (the latest known value first); null for none.
int? cardRatingOf(Map<String, int> known, BrowseItem item) {
  final int? v = known[cardFavoriteKey(item)];
  if (v == null) return item.rating100;
  return v == 0 ? null : v;
}

/// Records what an entity page shows of [d] (a load, a write, its Undo or
/// a failed write going back) as the latest known favorite and rating of
/// a performer, studio or tag.
void recordEntityDetail(Ref ref, EntityDetail d) {
  if (!d.kind.hasFavorite) return;
  final bool? favorite = d.favorite;
  if (favorite != null) {
    ref.read(cardFavoritesProvider.notifier).setFor(d.kind, d.id, favorite);
  }
  ref.read(cardRatingsProvider.notifier).setFor(d.kind, d.id, d.rating100);
}
