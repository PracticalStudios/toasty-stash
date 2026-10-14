import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../domain/entity_related.dart';

/// Layout sizes of the entity detail screens. They follow the scene detail
/// screen (tablet mockup §5) and the prototype hero (`components.css`
/// `.hero`, `.hero.portrait`). Colors always come from the palette.
abstract final class EntityDetailLayout {
  /// Expanded: sticky identity pane width.
  static const double identityPaneWidth = 440;

  /// Medium: hero and identity side by side from this content width.
  static const double sideBySideMinWidth = StashTokens.roomyContentWidth;

  /// Compact landscape (short window): side by side from this width.
  static const double compactSideBySideMinWidth = 600;

  /// Side-by-side ratio 1.15fr : 1fr.
  static const int heroFlex = 115;
  static const int identityFlex = 100;

  /// Portrait hero (performer, group cover) height cap (prototype
  /// `.hero.portrait .hero-img { max-height: 380px }`).
  static const double portraitHeroMaxHeight = 380;

  /// Key/value label share of a row (prototype `.kv` 120 px column).
  static const int kvLabelFlex = 2;
  static const int kvValueFlex = 3;

  /// Description longer than this is clamped with "Show more".
  static const int aboutClampChars = 150;
  static const int aboutClampLines = 3;

  /// Hero title lines before it is cut.
  static const int heroTitleLines = 2;
}

/// What the parts can ask the screen to do.
class EntityDetailActions {
  const EntityDetailActions({
    required this.open,
    required this.openList,
    required this.play,
    required this.setFavorite,
    required this.rate,
    required this.writesEnabled,
    this.openSceneInList,
    this.playSceneInList,
  });

  /// Opens an entity's detail page in the current destination stack.
  final void Function(BrowseKind kind, String id, String name) open;

  /// Opens the page of a scene card of a related shelf ([spec], [total]
  /// items) at [index] (its long-press or "Details"): the shelf goes with
  /// it as its list, so Play on the scene plays the shelf's scenes from
  /// it (D27.1). Null: [open].
  final void Function(RelatedSpec spec, int index, int total, BrowseItem item)?
  openSceneInList;

  /// Plays a scene card of a related shelf at once, the shelf's scenes
  /// after it (a tap, owner finding O-F7). Null: [openSceneInList].
  final void Function(RelatedSpec spec, int index, int total, BrowseItem item)?
  playSceneInList;

  /// Opens the Browse list for [query] (a related shelf's "See all").
  final ValueChanged<BrowseQuery> openList;

  /// Opens the player for a scene at [startSeconds] (null = from start).
  final void Function(String sceneId, double? startSeconds) play;
  final ValueChanged<bool> setFavorite;
  final ValueChanged<int> rate;

  /// False while writes are blocked (offline) or a write runs.
  final bool writesEnabled;
}
