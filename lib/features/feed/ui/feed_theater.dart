/// The Feed's gallery "theater" (FEED-PORT-SPEC §17.3-§17.4, O-F11,
/// O-F26) is now the image viewer's grid mode (D99, D83.8 / D97.3: one
/// viewer, two modes). A gallery post set to "Grid" (D74 / D99.5) opens
/// the viewer in grid mode, growing out of the post's media in 160 ms and
/// shrinking back into it on close ([TheaterRoute]); the grid, its pages,
/// bar, Options, the photo moving between the modes and the restore after
/// process death live in `lib/features/image/ui/` (`viewer_grid.dart`,
/// `image_viewer_modes.dart`).
///
/// Videos have no grid (O-F27): a Feed video plays inline or in the app's
/// player.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/domain/sort.dart';
import '../../browse/state/sort_memory.dart';
import '../../image/data/image_list_ref.dart';
import '../../image/ui/image_viewer_route.dart';
import '../domain/feed_album_layout.dart';
import '../domain/feed_items.dart';
import '../state/feed_controller.dart';
import '../state/feed_gallery_batch.dart';
import '../state/feed_gallery_prep.dart';
import 'feed_theater_motion.dart';

/// Guards a second open while one is opening (the 450 ms double-open
/// gate of MOTION-SPEC §4).
DateTime? _lastOpen;

/// Forgets the last open (tests open theaters back to back).
@visibleForTesting
void resetTheaterGate() => _lastOpen = null;

bool _gate() {
  final DateTime now = DateTime.now();
  final DateTime? last = _lastOpen;
  if (last != null &&
      now.difference(last) < const Duration(milliseconds: 450)) {
    return false;
  }
  _lastOpen = now;
  return true;
}

/// Opens [item]'s photos in the viewer's grid mode (D99), on the grid page
/// holding [startIndex], in the gallery order every gallery starts in
/// (D49, the viewer's one sort, D99.6C). With [origin] (the post's media
/// rect) the grid grows out of the post and shrinks back into it.
Future<void> openGalleryTheater(
  BuildContext context,
  WidgetRef ref,
  FeedItem item, {
  int startIndex = 0,
  TheaterOrigin? origin,
}) async {
  if (!_gate() || item.isScene) return;
  final ProviderContainer container = ProviderScope.containerOf(
    context,
    listen: false,
  );
  final SortSpec sort = ref.read(galleryImagesDefaultSortProvider);
  final int count = item.gallery?.imageCount ?? item.post.imageCount ?? 0;
  openImageViewer(
    context,
    ImageListRef.gallery(item.id, sort: sort, index: startIndex),
    grid: true,
    title: item.post.title,
    origin: origin,
    seed: startIndex == 0 ? _seedOf(context, ref, item, count) : null,
    // A photo opened from the grid counts the gallery as opened.
    onSingle: () =>
        container.read(feedControllerProvider.notifier).galleryOpened(item),
  );
}

/// The post's collage photos when they are the grid's whole first page in
/// the same order (D71.5 r3 M2: the first page then shows on the first
/// frame, with no query and no spinner); null otherwise. Since OC184 the
/// card and the grid read one shared order (D49), so the seed always fits,
/// not only in file-name order.
ViewerSeed? _seedOf(
  BuildContext context,
  WidgetRef ref,
  FeedItem item,
  int count,
) {
  final int size = resolvedGridSize(
    ref.read(feedControllerProvider).settings.gridSize,
    MediaQuery.sizeOf(context),
  );
  // The images the page brought with the card (owner bug 2026-10-07).
  final List<ImageCard>? prepared = ref
      .read(feedPreparedGalleriesProvider)
      .batch(item.id, ref.read(galleryImagesDefaultSortProvider), size, count);
  if (prepared != null && prepared.isNotEmpty) {
    return ViewerSeed(prepared, count > 0 ? count : prepared.length);
  }
  // The card reads max(its collage, this page) photos (P1-2): the grid's
  // size, or a larger read when the card draws more (a wide card).
  for (final int read in <int>[
    size,
    for (final int g in feedGridSizes)
      if (g > size) g,
  ]) {
    final card = feedGalleryBatchProvider((item.id, read));
    if (!ref.exists(card)) continue;
    final List<ImageCard>? list = ref.read(card).value?.valueOrNull;
    if (list == null || list.isEmpty) continue;
    if (list.length < size && list.length < count) continue;
    return ViewerSeed(list, count > 0 ? count : list.length);
  }
  return null;
}
