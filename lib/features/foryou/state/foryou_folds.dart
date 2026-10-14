/// Cards folded in place (D77: Less like this and Never show… from a
/// card's menu), by item key (`scene-12`), so every list showing that
/// card folds it — and the Feed keeps a folded post in its list. D85.5:
/// the "Never showing X · Undo" placeholders last for the visit, not the
/// app run — each fold records the For you surface ([ForYouFoldSurface])
/// that made it, and that surface drops its folds when it is left and
/// entered again, or refreshed. Memory: one entry per folded card.
library;

import 'package:flutter/foundation.dart' show VoidCallback, immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A folded card: what it says, how to put it back and which surface
/// created it (null: no surface showed then — the placeholder lasts the
/// app run).
@immutable
class ForYouFold {
  const ForYouFold({required this.text, required this.undo, this.owner});

  final String text;
  final VoidCallback undo;
  final Object? owner;
}

/// Cards folded now, by item key.
class ForYouFolds extends Notifier<Map<String, ForYouFold>> {
  /// The surfaces showing now, last entered last; the last is the one the
  /// user is acting on.
  final List<Object> _surfaces = <Object>[];

  /// The surface acting now, if any.
  Object? get surface => _surfaces.isEmpty ? null : _surfaces.last;

  /// A surface starts showing (again).
  void enter(Object surface) => _surfaces
    ..remove(surface)
    ..add(surface);

  /// A surface stops showing; its folds stay until it enters again.
  void leave(Object surface) => _surfaces.remove(surface);

  @override
  Map<String, ForYouFold> build() => const <String, ForYouFold>{};

  ForYouFold _owned(ForYouFold f) {
    final Object? s = surface;
    if (s == null || f.owner != null) return f;
    return ForYouFold(text: f.text, undo: f.undo, owner: s);
  }

  void fold(String key, ForYouFold f) =>
      state = <String, ForYouFold>{...state, key: _owned(f)};

  void unfold(String key) {
    if (!state.containsKey(key)) return;
    state = <String, ForYouFold>{...state}..remove(key);
  }

  /// Folds every key of [keys] with [f] in one change.
  void foldAll(Iterable<String> keys, ForYouFold f) {
    final ForYouFold owned = _owned(f);
    state = <String, ForYouFold>{...state, for (final String k in keys) k: owned};
  }

  /// Unfolds every key of [keys] in one change.
  void unfoldAll(Iterable<String> keys) {
    if (!keys.any(state.containsKey)) return;
    state = <String, ForYouFold>{...state}
      ..removeWhere((String k, ForYouFold _) => keys.contains(k));
  }

  /// Drops the folds [surface] created (it was left and entered again, or
  /// refreshed: D85.5 — the list is clean next time). The Never show
  /// choice itself stays saved.
  void clearSurface(Object surface) {
    if (!state.values.any((ForYouFold f) => identical(f.owner, surface))) {
      return;
    }
    state = <String, ForYouFold>{...state}
      ..removeWhere((String _, ForYouFold f) => identical(f.owner, surface));
  }

  /// Drops the acting surface's folds (its refresh, D85.5).
  void clearCurrentSurface() {
    final Object? s = surface;
    if (s != null) clearSurface(s);
  }
}

final NotifierProvider<ForYouFolds, Map<String, ForYouFold>>
forYouFoldsProvider = NotifierProvider<ForYouFolds, Map<String, ForYouFold>>(
  ForYouFolds.new,
);
