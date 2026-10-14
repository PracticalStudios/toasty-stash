/// Saved filters pinned to the Reels quick-filter row (D229; mockup
/// `mockups/decisions/reels-filter-demo-2.html`, slides 5 and 7 to 12).
///
/// A pinned saved filter shows as a bookmark chip after the built-in quick
/// filters and lights up there while it is the active saved filter. Pins
/// are stored per server with the other Reels prefs as JSON text, with the
/// filter's name, so the chips show at once (before the server's saved
/// filters arrive). When the saved filters arrive, a pin whose filter is
/// gone is dropped and a renamed one takes the new name
/// ([ReelsPins.reconciled]).
library;

import 'dart:convert';

import '../../browse/domain/saved_filter.dart';

/// One pinned saved filter: the saved filter's id and its last known name.
class ReelsPinnedFilter {
  const ReelsPinnedFilter(this.id, this.name);

  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is ReelsPinnedFilter && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);

  @override
  String toString() => 'ReelsPinnedFilter($id, $name)';
}

/// The pinned saved filters, in the order they were pinned.
class ReelsPins {
  const ReelsPins([this.items = const <ReelsPinnedFilter>[]]);

  static const ReelsPins none = ReelsPins();

  final List<ReelsPinnedFilter> items;

  bool get isEmpty => items.isEmpty;

  bool contains(String? id) => id != null && of(id) != null;

  ReelsPinnedFilter? of(String id) {
    for (final ReelsPinnedFilter p in items) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Copy with the pin of [id] removed when it is there, else added at
  /// the end under [name].
  ReelsPins toggled(String id, String name) => contains(id)
      ? ReelsPins(<ReelsPinnedFilter>[
          for (final ReelsPinnedFilter p in items)
            if (p.id != id) p,
        ])
      : ReelsPins(<ReelsPinnedFilter>[...items, ReelsPinnedFilter(id, name)]);

  /// The pins checked against the server's saved scene filters: a pin
  /// whose filter is gone is dropped, a renamed one takes the new name.
  ReelsPins reconciled(List<SavedFilter> saved) {
    final Map<String, String> names = <String, String>{
      for (final SavedFilter f in saved)
        if (f.id case final String id) id: f.name,
    };
    return ReelsPins(<ReelsPinnedFilter>[
      for (final ReelsPinnedFilter p in items)
        if (names[p.id] case final String name) ReelsPinnedFilter(p.id, name),
    ]);
  }

  /// Stored JSON text; null when nothing is pinned (removes the key).
  String? toStored() => isEmpty
      ? null
      : jsonEncode(<Map<String, String>>[
          for (final ReelsPinnedFilter p in items)
            <String, String>{'id': p.id, 'name': p.name},
        ]);

  /// Reads [toStored]; anything unreadable is dropped (no pins). A
  /// repeated id is kept once.
  factory ReelsPins.fromStored(Object? raw) {
    if (raw is! String) return none;
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return none;
    }
    if (decoded is! List) return none;
    final Set<String> seen = <String>{};
    return ReelsPins(<ReelsPinnedFilter>[
      for (final Object? e in decoded)
        if (e is Map && e['id'] is String && seen.add(e['id'] as String))
          ReelsPinnedFilter(
            e['id'] as String,
            e['name']?.toString() ?? e['id'] as String,
          ),
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (other is! ReelsPins || other.items.length != items.length) return false;
    for (int i = 0; i < items.length; i++) {
      if (other.items[i] != items[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(items);

  @override
  String toString() => 'ReelsPins($items)';
}
