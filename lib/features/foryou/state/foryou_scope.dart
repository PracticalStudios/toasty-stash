import 'dart:convert';

import '../../../core/result.dart';
import '../../feed/domain/feed_items.dart';
import '../../feed/engine/feed_models.dart' show FeedItemType;
import '../engine/foryou_engine.dart';

/// Scene criteria a screen puts on its "For you" list (Reels: the saved
/// filter, quick toggles and performer / studio / group picks, D85.2 and
/// D197). They are asked of the server, so the list is drawn only from
/// scenes that match (orientation by the file's real width and height).
///
/// A Home row sorted by For you (owner 2026-12-01, consumer
/// [ForYouConsumer.homeRow]) is a scope too: [kind] names the one kind the
/// row lists and [q] and [galleryFilter] carry the row's text and gallery
/// criteria, so the pool holds only what the row's own filter lets in.
class ForYouScope {
  const ForYouScope({
    this.sceneFilter,
    this.ids,
    this.kind,
    this.galleryFilter,
    this.q,
    this.rowKey,
  });

  static const ForYouScope none = ForYouScope();

  /// `SceneFilterType` input, or null.
  final Map<String, dynamic>? sceneFilter;

  /// Only these scene ids (Favorites), or null.
  final List<String>? ids;

  /// A Home row sorted by For you: the one kind its list holds, scenes or
  /// galleries. Set, the scope is always active, even with no criteria.
  final FeedItemType? kind;

  /// `GalleryFilterType` input of a gallery row, or null.
  final Map<String, dynamic>? galleryFilter;

  /// The row's text query, or null.
  final String? q;

  /// Which row (its place and content): two rows with the same filter keep
  /// separate runs.
  final String? rowKey;

  bool get active =>
      kind != null || (sceneFilter?.isNotEmpty ?? false) || ids != null;

  /// Favorites with no liked scene: nothing can match.
  bool get matchesNothing => ids != null && ids!.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is ForYouScope &&
      jsonEncode(other.sceneFilter) == jsonEncode(sceneFilter) &&
      jsonEncode(other.ids) == jsonEncode(ids) &&
      other.kind == kind &&
      other.q == q &&
      other.rowKey == rowKey &&
      jsonEncode(other.galleryFilter) == jsonEncode(galleryFilter);

  @override
  int get hashCode => Object.hash(
    jsonEncode(sceneFilter),
    jsonEncode(ids),
    kind,
    q,
    rowKey,
    jsonEncode(galleryFilter),
  );
}

/// A "For you" service that can draw a page from a [ForYouScope].
abstract interface class ForYouScopedService {
  Future<Result<List<FeedItem>>> nextScoped(
    ForYouConsumer consumer, {
    required int pageSize,
    required ForYouScope scope,
    bool restart = false,
  });
}
