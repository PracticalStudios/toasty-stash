/// A Feed gallery card's first batch of images (moved out of the card
/// widget: B2-9, data providers live in `state/`).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/domain/sort.dart';
import '../../browse/state/sort_memory.dart';
import '../data/feed_source.dart';
import 'feed_gallery_prep.dart';

/// How long a card's first batch stays cached after it scrolls away.
const Duration _batchKeepAlive = Duration(minutes: 5);

/// A gallery's first [size] images in the order every gallery starts in
/// (D49, OC184: the remembered default, not always file name). The order
/// is watched, so picking a new default refreshes the visible collages.
final feedGalleryBatchProvider = FutureProvider.autoDispose
    .family<Result<List<ImageCard>>, (String, int)>((
      Ref ref,
      (String, int) key,
    ) async {
      final link = ref.keepAlive();
      Timer? timer;
      ref.onCancel(() => timer = Timer(_batchKeepAlive, link.close));
      ref.onResume(() => timer?.cancel());
      ref.onDispose(() => timer?.cancel());
      final FeedSource? source = ref.watch(feedSourceProvider);
      if (source == null) return const Err<List<ImageCard>>(CancelledFailure());
      final SortSpec sort = ref.watch(galleryImagesDefaultSortProvider);
      // The images the Feed page brought with the card (owner bug
      // 2026-10-07): no second read.
      final List<ImageCard>? prepared = ref
          .watch(feedPreparedGalleriesProvider)
          .batch(key.$1, sort, key.$2, 1 << 30);
      if (prepared != null) {
        return Ok<List<ImageCard>>(prepared.take(key.$2).toList());
      }
      final Result<EntityPage<ImageCard>> r = await source.galleryImages(
        key.$1,
        page: 1,
        perPage: key.$2,
        sort: sort.sortKey,
        direction: sort.direction.wire,
      );
      return r.map((EntityPage<ImageCard> p) => p.items);
    });
