/// Feed gallery cards prepared with their page (owner bug 2026-10-07: a
/// gallery card painted its cover at the cover's size, then the collage
/// replaced it, flashing and changing height).
///
/// Before a page of Feed cards is handed to the list, the first images of
/// every gallery on it are read in ONE request per 16 galleries
/// ([FeedGalleryBatchSource]; the same `ImageCard` selection, filter and
/// order as the card's own read) and each collage is laid out at the
/// Feed's card width, outside any frame. A card built from a prepared
/// gallery knows its final height on its first frame and reads its images
/// synchronously ([FeedPreparedGalleries.batch]); anything missing (a
/// failed read, another width, a new image order) falls back to the
/// card's own read.
///
/// Cost: one request per 16 galleries of a page (the ranked page of a
/// phone is ~8-12 posts, so usually one), answered with at most the
/// card's batch of `ImageCard`s per gallery; the layouts run one per
/// event-loop turn, never inside a frame. Memory: the prepared lists of
/// at most [FeedPreparedGalleries.cap] galleries (the cards' own reads
/// were cached the same way, 5 minutes each).
library;

import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/domain/sort.dart';
import '../../browse/state/sort_memory.dart'
    show galleryImagesDefaultSortProvider;
import '../data/feed_source.dart';
import '../domain/feed_album_layout.dart';
import '../domain/feed_items.dart';
import 'feed_collage_cache.dart';
import 'feed_pipeline.dart' show FeedProducedPage;

/// The Feed list's card width and window, noted by the Feed screen on
/// every layout (no rebuild: a plain holder the page preparation reads).
class FeedGalleryGeometry {
  double? cardWidth;
  Size? window;

  void note(double width, Size windowSize) {
    cardWidth = width;
    window = windowSize;
  }
}

final Provider<FeedGalleryGeometry> feedGalleryGeometryProvider =
    Provider<FeedGalleryGeometry>((Ref ref) => FeedGalleryGeometry());

/// Photos a gallery card at [width] reads (its collage, and the viewer
/// grid's first page so a tap opens the grid filled: D99 r1 P1-2). The
/// card computes the same number.
int feedGalleryReadSize(int gridSize, double width, Size window) => math.max(
  effectiveBatchSize(gridSize, width, window: window),
  resolvedGridSize(gridSize, window),
);

/// Prepared first images per gallery and image order, bound to one
/// [FeedSource] (a new server or session starts empty).
class FeedPreparedGalleries {
  /// Galleries kept (least recently stored dropped first).
  static const int cap = 400;

  final LinkedHashMap<(String, String, String), (List<ImageCard>, int)> _lists =
      LinkedHashMap<(String, String, String), (List<ImageCard>, int)>();

  static (String, String, String) _key(String id, SortSpec sort) =>
      (id, sort.sortKey, sort.direction.wire);

  /// Gallery [id]'s first images in [sort] when at least [need] of them
  /// were prepared, or all the gallery has ([count], or a read that came
  /// back shorter than it asked for); null otherwise. O(1).
  List<ImageCard>? batch(String id, SortSpec sort, int need, int count) {
    final (List<ImageCard>, int)? e = _lists[_key(id, sort)];
    if (e == null) return null;
    final (List<ImageCard> l, int asked) = e;
    if (l.length >= need || l.length >= count || l.length < asked) return l;
    return null;
  }

  void _put(String id, SortSpec sort, List<ImageCard> images, int asked) {
    final (String, String, String) k = _key(id, sort);
    _lists.remove(k);
    _lists[k] = (images, asked);
    while (_lists.length > cap) {
      _lists.remove(_lists.keys.first);
    }
  }
}

final Provider<FeedPreparedGalleries> feedPreparedGalleriesProvider =
    Provider<FeedPreparedGalleries>((Ref ref) {
      ref.watch(feedSourceProvider);
      return FeedPreparedGalleries();
    });

/// Galleries per batch request.
const int feedGalleryPrepBatch = 16;

/// Reads the first images of the galleries among [items] that are not
/// prepared yet and lays their collages out at the noted card width. Never
/// fails: whatever is missing afterwards the card reads itself.
Future<void> prepareFeedGalleries({
  required FeedSource source,
  required FeedPreparedGalleries prepared,
  required FeedGalleryGeometry geometry,
  required List<FeedItem> items,
  required SortSpec sort,
  required int gridSize,
}) async {
  final double? width = geometry.cardWidth;
  final Size? window = geometry.window;
  // Unknown geometry (no Feed layout yet): the most a card can show.
  final int read = width != null && window != null && width > 0
      ? feedGalleryReadSize(gridSize, width, window)
      : feedGridSizes.last;
  final List<FeedItem> galleries = <FeedItem>[
    for (final FeedItem i in items)
      if (!i.isScene && i.hydrated && _countOf(i) > 0) i,
  ];
  final List<String> missing = <String>[
    for (final FeedItem g in galleries)
      if (prepared.batch(g.id, sort, read, _countOf(g)) == null) g.id,
  ];
  try {
    if (missing.isNotEmpty) {
      if (source case final FeedGalleryBatchSource batch) {
        final List<Future<Result<Map<String, List<ImageCard>>>>> reads =
            <Future<Result<Map<String, List<ImageCard>>>>>[
              for (int s = 0; s < missing.length; s += feedGalleryPrepBatch)
                batch.galleryImageBatch(
                  missing.sublist(
                    s,
                    math.min(missing.length, s + feedGalleryPrepBatch),
                  ),
                  perPage: read,
                  sort: sort.sortKey,
                  direction: sort.direction.wire,
                ),
            ];
        for (final Result<Map<String, List<ImageCard>>> r in await Future.wait(
          reads,
        )) {
          r.valueOrNull?.forEach(
            (String id, List<ImageCard> l) => prepared._put(id, sort, l, read),
          );
        }
      } else {
        final List<Result<EntityPage<ImageCard>>> pages = await Future.wait(
          <Future<Result<EntityPage<ImageCard>>>>[
            for (final String id in missing)
              source.galleryImages(
                id,
                page: 1,
                perPage: read,
                sort: sort.sortKey,
                direction: sort.direction.wire,
              ),
          ],
        );
        for (int i = 0; i < missing.length; i++) {
          final List<ImageCard>? l = pages[i].valueOrNull?.items;
          if (l != null) prepared._put(missing[i], sort, l, read);
        }
      }
    }
  } catch (_) {
    // Nothing prepared: the cards read their own.
    return;
  }
  if (width == null || width <= 0) return;
  final int size = effectiveBatchSize(gridSize, width, window: window);
  for (final FeedItem g in galleries) {
    final List<ImageCard>? l = prepared.batch(g.id, sort, size, _countOf(g));
    if (l == null || l.isEmpty) continue;
    final List<ImageCard> cells = l.take(size).toList(growable: false);
    if (cachedFeedCollage(g.key, cells, width) != null) continue;
    // One layout per event-loop turn: frames run in between.
    await Future<void>(() {});
    warmFeedCollage(g.key, cells, width);
  }
}

int _countOf(FeedItem i) => i.gallery?.imageCount ?? i.post.imageCount ?? 0;

/// The longest the Feed page waits for its galleries' first images. Past it
/// the page goes through; the late batch still fills the cache.
const Duration galleryPrepCap = Duration(milliseconds: 2500);

/// [prepareFeedGalleries] with the session's source, the Feed's geometry
/// and the gallery image order read from [ref]. Never fails, and waits at
/// most [galleryPrepCap]: past it the cards not yet prepared read their own.
Future<void> prepareFeedGalleriesOf(
  Ref ref,
  Iterable<FeedItem> all,
  int gridSize,
) async {
  final List<FeedItem> items = all.toList(growable: false);
  final FeedSource? source = ref.read(feedSourceProvider);
  if (source == null || items.every((FeedItem i) => i.isScene)) return;
  try {
    // Runs on past the cap; its own errors are swallowed here, not raised.
    final Future<void> prep = prepareFeedGalleries(
      source: source,
      prepared: ref.read(feedPreparedGalleriesProvider),
      geometry: ref.read(feedGalleryGeometryProvider),
      items: items,
      sort: ref.read(galleryImagesDefaultSortProvider),
      gridSize: gridSize,
    ).catchError((Object _) {});
    await prep.timeout(galleryPrepCap);
  } on TimeoutException {
    // Past the cap: the page goes through with what is prepared.
  } catch (_) {
    // The cards read their own.
  }
}

/// [page] once the galleries on it are prepared ([prepareFeedGalleriesOf];
/// the grid size read when the page is in). A failed page passes as is.
Future<Result<FeedProducedPage>> withPreparedGalleries(
  Ref ref,
  Future<Result<FeedProducedPage>> page,
  int Function() gridSize,
) async {
  final Result<FeedProducedPage> r = await page;
  if (r case Ok<FeedProducedPage>(:final FeedProducedPage value)
      when ref.mounted) {
    await prepareFeedGalleriesOf(ref, value.items, gridSize());
  }
  return r;
}
