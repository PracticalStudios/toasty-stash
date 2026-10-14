import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../feed/domain/feed_items.dart';
import '../../feed/engine/feed_models.dart';
import '../../feed/state/feed_likes.dart';
import '../../gallery/data/gallery_source.dart';
import '../../gallery/state/gallery_detail_controller.dart';

/// The post a Like of gallery `id` carries (D184): the gallery's studio,
/// performers and tags, so a like made in the image viewer feeds the For
/// you ranking exactly like a Feed gallery like.
///
/// Uses the gallery page's loaded detail when that page is alive (no
/// request); otherwise one `findGallery` read through the gallery source.
/// Without data (offline, not found) it is the id-only post, which still
/// likes the gallery.
final galleryLikePostProvider = FutureProvider.autoDispose
    .family<FeedPost, String>((Ref ref, String id) async {
      if (ref.exists(galleryDetailControllerProvider(id))) {
        final GalleryDetail? d = ref
            .read(galleryDetailControllerProvider(id))
            .detail;
        if (d != null) return feedPostOfGallery(d.card);
      }
      final GallerySource? source = ref.read(gallerySourceProvider);
      if (source != null) {
        final Result<GalleryDetail?> r = await source.load(id);
        if (r is Ok<GalleryDetail?> && r.value != null) {
          return feedPostOfGallery(r.value!.card);
        }
      }
      return feedLikePostOfGallery(id);
    });
