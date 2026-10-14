import 'dart:convert';

import '../../../core/result.dart';
import '../../feed/domain/feed_items.dart';
import '../engine/foryou_engine.dart';

/// Scene criteria a screen puts on its "For you" list (Reels: the saved
/// filter, quick toggles and performer / studio / group picks, D85.2 and
/// D197). They are asked of the server, so the list is drawn only from
/// scenes that match (orientation by the file's real width and height).
class ForYouScope {
  const ForYouScope({this.sceneFilter, this.ids});

  static const ForYouScope none = ForYouScope();

  /// `SceneFilterType` input, or null.
  final Map<String, dynamic>? sceneFilter;

  /// Only these scene ids (Favorites), or null.
  final List<String>? ids;

  bool get active => (sceneFilter?.isNotEmpty ?? false) || ids != null;

  /// Favorites with no liked scene: nothing can match.
  bool get matchesNothing => ids != null && ids!.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is ForYouScope &&
      jsonEncode(other.sceneFilter) == jsonEncode(sceneFilter) &&
      jsonEncode(other.ids) == jsonEncode(ids);

  @override
  int get hashCode => Object.hash(jsonEncode(sceneFilter), jsonEncode(ids));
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
