/// What a gallery card does (owner finding O-F24, like O-F7 for scenes):
/// a tap opens the gallery's images straight away in the full-screen image
/// viewer at the first image, swiping through that gallery in its own
/// order; the gallery page is one long-press, or "Details" in the card's
/// "⋮" menu, away. The Feed keeps its gallery theater on tap.
///
/// The viewer reads the gallery a page at a time through the existing
/// gallery list reference ([ImageListRef.gallery]): O(page) memory.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repos/entities/entity_repositories.dart'
    show EntityRef, PerformerRef;
import '../../feed/engine/feed_engine.dart'
    show FeedItemType, FeedPost, NamedRef;
import '../../image/data/image_list_ref.dart';
import '../../image/ui/image_viewer_route.dart';
import '../domain/sort.dart';
import '../hub/recent_galleries.dart';
import '../model/browse_item.dart';
import '../state/sort_memory.dart';
import '../model/browse_kind.dart';
import 'card_menu.dart';

/// The actions of a gallery card.
abstract final class GalleryCardActions {
  /// The images of gallery [galleryId] from the first one, in [sort]
  /// (default: file name order).
  static ImageListRef listOf(String galleryId, {SortSpec? sort}) =>
      ImageListRef.gallery(galleryId, sort: sort);

  /// Opens gallery [galleryId]'s images in the viewer at image 1, in the
  /// order every gallery starts in (D49), and records the open for the
  /// hub's "Recently played galleries" (D72.3).
  static void open(BuildContext context, String galleryId) {
    final ProviderContainer c = ProviderScope.containerOf(
      context,
      listen: false,
    );
    c.read(recentGalleriesProvider.notifier).record(galleryId);
    openImageViewer(
      context,
      // P2-B1 (D106.5): the resolved default, the same one the collage and
      // the theater use, so a random default keeps one seed everywhere.
      listOf(galleryId, sort: c.read(galleryImagesDefaultSortProvider)),
    );
  }

  /// The post a gallery card carries to its menu: its performers,
  /// studio and tags (the id decides the like).
  static FeedPost likePostOf(BrowseItem item) => FeedPost(
    type: FeedItemType.gallery,
    id: item.id,
    title: item.title,
    studio: item.studioId == null
        ? null
        : NamedRef(item.studioId!, item.studioName ?? ''),
    performers: <NamedRef>[
      for (final PerformerRef p in item.performers) NamedRef(p.id, p.name),
    ],
    tags: <NamedRef>[
      for (final EntityRef t in item.tags) NamedRef(t.id, t.name),
    ],
  );

  /// The card's "⋮" menu, the one card menu of D72.2 (see
  /// [showCardMenu]): Open images, Go to, Like, More / Less like this,
  /// Never show…, Details. Like shows with [likePost] only.
  /// The gallery is [galleryId], else [post]'s or [likePost]'s id.
  static Future<void> showMenu(
    BuildContext context, {
    required String title,
    required VoidCallback onDetails,
    FeedPost? likePost,
    FeedPost? post,
    String? galleryId,
    bool home = false,
  }) {
    final String id = galleryId ?? post?.id ?? likePost?.id ?? '';
    final FeedPost refs =
        post ??
        likePost ??
        FeedPost(type: FeedItemType.gallery, id: id, title: title);
    return showCardMenu(
      context,
      kind: BrowseKind.gallery,
      id: id,
      title: title,
      post: refs,
      onDetails: onDetails,
      detailsKey: const ValueKey<String>('gallery-menu-details'),
      likePost: likePost,
      likeKey: const ValueKey<String>('gallery-menu-like'),
      onOpenImages: id.isEmpty ? null : () => open(context, id),
      forYou: id.isNotEmpty,
      home: home,
    );
  }
}
