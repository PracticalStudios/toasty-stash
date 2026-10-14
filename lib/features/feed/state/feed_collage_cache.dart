/// The Feed gallery card's collage layouts (D100.2/.3), cached per post,
/// width and photo shapes (moved out of the card widget so the page
/// preparation can lay a page's collages out before its cards are built:
/// feed-gallery-card fix, the card's final height is known on its first
/// frame).
library;

import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart' show VoidCallback, visibleForTesting;

import '../../../data/repos/entities/entity_repositories.dart';
import '../domain/feed_album_layout.dart';
import '../work/feed_ui_yield.dart';

/// Collage layouts by post, width and photo shapes (D100.3): the theater
/// search is the expensive part (capped at [feedCollageCandidateCap], a
/// few ms for 12 photos) and never runs in build (P1-A1): either the page
/// preparation laid it out before the card was built
/// ([warmFeedCollage]), or it runs after the frame that missed it
/// ([feedCollageFor]). The shapes are part of the key, so a batch whose
/// sizes arrive later lays out afresh; the key is the values themselves
/// (a record, not a 32-bit hash), so no collision can hand one post
/// another post's layout (P2-A6). Insertion order is the eviction order;
/// a hit is re-inserted, so the least recently used layout goes first.
typedef FeedCollageKey = (String post, int width, String shapes);

final LinkedHashMap<FeedCollageKey, AlbumCollage> _collageByPosts =
    LinkedHashMap<FeedCollageKey, AlbumCollage>();

/// The callbacks of the layouts being computed after the frame.
final Map<FeedCollageKey, Set<VoidCallback>> _collageWaiters =
    <FeedCollageKey, Set<VoidCallback>>{};

/// Layouts kept (a session scrolls past far more posts).
const int _collageCacheMax = 400;

/// The shapes part of a collage key: each photo's own frame.
String _shapesOf(List<ImageCard> images) => <String>[
  for (final ImageCard i in images)
    '${i.primaryFile?.width ?? 1}x${i.primaryFile?.height ?? 1}',
].join(',');

List<AlbumImageSize> _sizesOf(List<ImageCard> images) => <AlbumImageSize>[
  for (final ImageCard i in images)
    AlbumImageSize(i.primaryFile?.width ?? 1, i.primaryFile?.height ?? 1),
];

FeedCollageKey _keyOf(String post, List<ImageCard> images, double width) =>
    (post, width.floor(), _shapesOf(images));

void _store(FeedCollageKey key, AlbumCollage made) {
  _collageByPosts[key] = made;
  while (_collageByPosts.length > _collageCacheMax) {
    _collageByPosts.remove(_collageByPosts.keys.first);
  }
}

/// The collage cached for post [post]'s [images] at [width], if it landed
/// already. O(images) for the key.
AlbumCollage? cachedFeedCollage(
  String post,
  List<ImageCard> images,
  double width,
) => _collageByPosts[_keyOf(post, images, width)];

/// Lays out post [post]'s collage of [images] at [width] now, unless it
/// is cached (the page preparation: outside any frame, before the card is
/// built). Returns the layout.
AlbumCollage warmFeedCollage(
  String post,
  List<ImageCard> images,
  double width,
) {
  final FeedCollageKey key = _keyOf(post, images, width);
  final AlbumCollage? hit = _collageByPosts.remove(key);
  if (hit != null) {
    _collageByPosts[key] = hit;
    return hit;
  }
  final AlbumCollage made = feedAlbumLayout(_sizesOf(images), key.$2);
  _store(key, made);
  // A card already waiting for this layout draws it now.
  final Set<VoidCallback>? waiters = _collageWaiters.remove(key);
  if (waiters != null) {
    for (final VoidCallback ready in waiters) {
      ready();
    }
  }
  return made;
}

/// The collage of [images] at [width] from the cache, else null while it
/// is computed after this frame (then [onReady] runs).
AlbumCollage? feedCollageFor(
  String post,
  List<ImageCard> images,
  double width,
  VoidCallback onReady,
) {
  final FeedCollageKey key = _keyOf(post, images, width);
  final AlbumCollage? hit = _collageByPosts.remove(key);
  if (hit != null) {
    _collageByPosts[key] = hit; // A hit is the most recently used.
    return hit;
  }
  final Set<VoidCallback>? waiting = _collageWaiters[key];
  if (waiting != null) {
    waiting.add(onReady);
    return null;
  }
  _collageWaiters[key] = <VoidCallback>{onReady};
  _collageQueue.add((key, _sizesOf(images)));
  if (!_collageDraining) unawaited(_drainCollages());
  return null;
}

/// Layouts waiting to be computed, oldest first.
final List<(FeedCollageKey, List<AlbumImageSize>)> _collageQueue =
    <(FeedCollageKey, List<AlbumImageSize>)>[];
bool _collageDraining = false;

/// Longest a layout waits for the UI to be idle (a fling never idles).
const Duration _collageMaxWait = Duration(milliseconds: 100);

/// ux-motion r1 P2-5: the layouts run outside the frames, one per idle
/// turn of the UI ([feedYieldToUi]: no animation and no frame pending,
/// else at most [_collageMaxWait] later), so a scroll never pays for a
/// layout inside a frame. A layout no card waits for any more is
/// skipped. O(1) per layout besides the layout itself.
Future<void> _drainCollages() async {
  _collageDraining = true;
  try {
    while (_collageQueue.isNotEmpty) {
      await feedYieldToUi(
        () =>
            _collageQueue.every((e) => _collageWaiters[e.$1]?.isEmpty ?? true),
        _collageMaxWait,
      );
      if (_collageQueue.isEmpty) break;
      final (FeedCollageKey key, List<AlbumImageSize> sizes) = _collageQueue
          .removeAt(0);
      final Set<VoidCallback>? waiters = _collageWaiters.remove(key);
      if (waiters == null || waiters.isEmpty) continue;
      if (!_collageByPosts.containsKey(key)) {
        _store(key, feedAlbumLayout(sizes, key.$2));
      }
      for (final VoidCallback ready in waiters) {
        ready();
      }
    }
  } finally {
    _collageDraining = false;
  }
}

/// A card went away: it no longer waits for a layout.
void forgetFeedCollageWaiter(VoidCallback onReady) {
  for (final Set<VoidCallback> w in _collageWaiters.values) {
    w.remove(onReady);
  }
}

/// Empties the layout cache (tests that measure a first layout).
@visibleForTesting
void clearFeedCollages() => _collageByPosts.clear();
