/// A front-page row sorted by "For you" (owner 2026-12-01; plan
/// HOME-PARITY-AND-FORYOU-SORT.md 2.3-2.4): the same row, ranked by the
/// shared For you engine (consumer [ForYouConsumer.homeRow]) instead of
/// read page by page from the server. The pool is a window of up to 240
/// matches of the row's own filter and text (so nothing outside the filter
/// can appear), drawn and ranked on the device. No saved page and no total
/// (like the For you chip). Reads happen only after the pick, so a row
/// that is not sorted by For you costs no extra request.
library;

import '../../../core/result.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../feed/engine/feed_models.dart' show FeedItemType;
import '../../feed/domain/feed_items.dart';
import '../../foryou/engine/foryou_engine.dart';
import '../../foryou/state/foryou_scope.dart';
import '../../foryou/state/foryou_service.dart';
import '../domain/home_rows.dart';
import 'home_lists.dart' show homeItemOf, homePageSize;

/// The row's criteria as the scope the engine reads with: its kind, text
/// and filter (a scene row's `SceneFilterType`, a gallery row's
/// `GalleryFilterType`; null when it has none).
ForYouScope homeRowForYouScope(HomeRowSpec spec) {
  final Map<String, dynamic> filter = spec.query.filter.toGraphQL().input;
  final bool gallery = spec.kind == BrowseKind.gallery;
  final Map<String, dynamic>? criteria = filter.isEmpty ? null : filter;
  return ForYouScope(
    kind: gallery ? FeedItemType.gallery : FeedItemType.scene,
    sceneFilter: gallery ? null : criteria,
    galleryFilter: gallery ? criteria : null,
    q: spec.query.trimmedQ,
    // The row's place and content: two rows with one filter keep their own
    // runs.
    rowKey: '${spec.index}|${spec.key}',
  );
}

/// One page of the row ranked by For you. [restart] starts a new draw (a
/// start or a refresh); false continues the row's run (a Retry of a failed
/// first read asks only the failed page again). The list ends when the
/// engine has nothing more.
Future<Result<(List<BrowseItem>, int?, bool)>> readHomeRowForYou(
  ForYouService? service,
  HomeRowSpec spec, {
  required bool restart,
}) async {
  final ForYouService? svc = service;
  if (svc is! ForYouScopedService) {
    return const Err<(List<BrowseItem>, int?, bool)>(CancelledFailure());
  }
  final Result<List<FeedItem>> r = await (svc as ForYouScopedService)
      .nextScoped(
        ForYouConsumer.homeRow,
        pageSize: homePageSize,
        scope: homeRowForYouScope(spec),
        restart: restart,
      );
  return r.map((List<FeedItem> items) {
    final List<BrowseItem> cards = <BrowseItem>[
      for (final FeedItem i in items) ?homeItemOf(i),
    ];
    return (cards, null, items.isEmpty);
  });
}
