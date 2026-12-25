/// What a card on Home or in search does, the same as a Browse list card
/// (O-F7): a scene plays at once with its row as the queue, an image opens
/// the viewer walking its row, a gallery opens its own images in the
/// viewer (O-F24), anything else opens its page in the stack the card was
/// shown from.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app.dart' show appRouterProvider;
import '../../../app/router/nav_intents.dart';
import '../../browse/browse_routes.dart';
import '../../browse/data/browse_play_list.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../../browse/ui/gallery_card_actions.dart';
import '../../browse/ui/play_all.dart';
import '../../browse/ui/scene_card_actions.dart';
import '../../entities/domain/entity_related.dart' show relatedListLocation;
import '../../entities/state/entity_channel.dart' show performerChipForCard;
import '../../image/data/image_list_ref.dart';
import '../../image/ui/image_viewer_route.dart';
import '../../player/queue/play_list_handoff.dart';
import '../../feed/feed_routes.dart';
import '../../reels/ui/reels_routes.dart';
import '../home_routes.dart';

/// The destination stack a page opens in.
enum ItemStack {
  home,
  browse,
  feed,
  reels;

  /// The stack of the destination shown now (the shell's active branch):
  /// a link on a page, or on an overlay over it (image viewer), opens its
  /// page there (INFORMATION-ARCHITECTURE §2, NAV-BUG-06). O(depth of the
  /// route match list).
  static ItemStack active(GoRouter router) {
    final RouteMatchList cfg = router.routerDelegate.currentConfiguration;
    String root = cfg.uri.path;
    for (final RouteMatchBase m in cfg.matches) {
      if (m is ShellRouteMatch) {
        root = m.matches.first.matchedLocation;
        break;
      }
    }
    final List<String> parts = Uri.parse(root).pathSegments;
    return switch (parts.isEmpty ? '' : parts.first) {
      'home' => home,
      'feed' => feed,
      'reels' => reels,
      _ => browse,
    };
  }
}

/// Location of [kind] [id]'s page in [stack]. A kind [stack] has no page
/// for (a group from the Feed, a scene from Reels) opens its Browse page.
/// An image opens the viewer overlay; [listToken] is then its list
/// ([ImageListRef.encode]).
String itemDetailLocation(
  ItemStack stack,
  BrowseKind kind,
  String id, {
  String? title,
  String? listToken,
  BrowseKind? fromCard,
}) {
  // OC100: a performer opened from a gallery/scene/image card asks its
  // page to start on the matching chip (`?tab=`).
  final String? tab = kind == BrowseKind.performer
      ? performerChipForCard(fromCard)?.id
      : null;
  return switch (stack) {
    ItemStack.home => HomeRoutes.detail(
      kind,
      id,
      title: title,
      listToken: listToken,
      tab: tab,
    ),
    ItemStack.feed when FeedRoutes.detailKinds.contains(kind) =>
      FeedRoutes.detail(kind, id, title: title, listToken: listToken, tab: tab),
    ItemStack.reels when ReelsRoutes.detailKinds.contains(kind) =>
      ReelsRoutes.detail(kind.segment, id, title: title, tab: tab),
    _ => BrowseRoutes.detail(
      kind,
      id,
      title: title,
      listToken: listToken,
      tab: tab,
    ),
  };
}

/// A link to [kind] [id] on a page or overlay: its page in the stack of
/// the destination shown now ([ItemStack.active]), so the location names
/// the tab the page shows in (NAV-BUG-06).
String entityLocation(
  WidgetRef ref,
  BrowseKind kind,
  String id, {
  String? title,
  String? listToken,
  BrowseKind? fromCard,
}) => itemDetailLocation(
  ItemStack.active(ref.read(appRouterProvider)),
  kind,
  id,
  title: title,
  listToken: listToken,
  fromCard: fromCard,
);

/// Opens performer [id]'s page in the stack shown now (D66.1): a card's
/// small performer circle, like YouTube's channel avatar. [fromCard] is
/// the kind of card the circle sits on, so the page opens on the matching
/// chip (OC100): a gallery card → Galleries, a scene card → Videos.
void openPerformer(
  WidgetRef ref,
  String id,
  String name, {
  BrowseKind? fromCard,
}) => ref
    .read(navIntentsProvider)
    .push(
      entityLocation(
        ref,
        BrowseKind.performer,
        id,
        title: name,
        fromCard: fromCard,
      ),
    );

/// A card and the list it sits in: the list's [query], its [total] and the
/// card's [index] in it.
@immutable
class ItemInList {
  const ItemInList({
    required this.item,
    required this.query,
    required this.index,
    required this.total,
    this.listName,
    this.playButton,
    this.listStillShown,
  });

  final BrowseItem item;
  final BrowseQuery query;
  final int index;
  final int total;

  /// The list's name where the card sits in a list of videos (D260): its
  /// menu then offers "Play from here". Null elsewhere (Home rows).
  final String? listName;

  /// The list's Play all button (its working sign, see [playSceneList]);
  /// null: the list's name.
  final Object? playButton;

  /// False once the screen no longer shows this list.
  final bool Function()? listStillShown;

  /// Plays the list from this card; null where there is no list to play.
  VoidCallback? _playFrom(
    BuildContext context,
    WidgetRef ref,
    ItemOpenHooks hooks,
  ) {
    final String? name = listName;
    final BrowseSource? src = ref.read(browseSourceProvider);
    if (name == null || src == null || total <= 0) return null;
    return () {
      hooks.opening?.call();
      unawaited(
        playSceneList(
          context,
          list: BrowsePlayListSource.forQuery(
            source: src,
            query: query,
            total: total,
          ),
          name: name,
          button: playButton ?? name,
          unchanged: listStillShown,
          index: index,
          sceneId: item.id,
        ),
      );
    };
  }

  /// The list as a scene play queue, from this card; null without a
  /// session.
  SceneInList? sceneList(WidgetRef ref) {
    final BrowseSource? src = ref.read(browseSourceProvider);
    if (src == null || total <= 0) return null;
    return SceneInList(
      BrowsePlayListSource.forQuery(source: src, query: query, total: total),
      index,
    );
  }

  /// The list as the image viewer's list, at this card.
  ImageListRef imageList() {
    final Map<String, dynamic> filter =
        query.filterInput ?? const <String, dynamic>{};
    return ImageListRef(
      filter: filter.isEmpty ? null : filter,
      sort: query.sort,
      q: query.trimmedQ,
      index: index,
      imageId: item.id,
    );
  }
}

/// "See more" / "See all": opens [query]'s list as a list of its own
/// (INFORMATION-ARCHITECTURE §4), pushed on the stack shown now like an
/// entity page's "See all", so back returns to where it was opened
/// (search results with their words, NAV-BUG-11). [at] opens the list
/// positioned at that item index (D186: "See all" continues the shelf).
void openListInBrowse(
  BuildContext context,
  WidgetRef ref,
  BrowseQuery query, {
  int? at,
}) => ref.read(navIntentsProvider).push(relatedListLocation(query, at: at));

/// Extra steps around opening a card, for cards shown in an overlay
/// (search): [opening] runs before anything opens; [leave] closes the
/// overlay before a page opens in a stack below it (pages of the player
/// and image viewer open above the overlay instead).
@immutable
class ItemOpenHooks {
  const ItemOpenHooks({this.opening, this.leave});

  final VoidCallback? opening;
  final VoidCallback? leave;

  static const ItemOpenHooks none = ItemOpenHooks();
}

abstract final class ItemOpen {
  /// A tap: scenes play, images open the viewer, galleries open their
  /// images in the viewer (O-F24), others open their page.
  static void tap(
    BuildContext context,
    WidgetRef ref,
    ItemInList card,
    ItemStack stack, {
    ItemOpenHooks hooks = ItemOpenHooks.none,
  }) {
    final BrowseItem item = card.item;
    switch (item.kind) {
      case BrowseKind.scene:
        hooks.opening?.call();
        SceneCardActions.play(
          context,
          ref,
          item.id,
          inList: card.sceneList(ref),
        );
      case BrowseKind.image:
        hooks.opening?.call();
        openImageViewer(context, card.imageList());
      case BrowseKind.gallery:
        hooks.opening?.call();
        GalleryCardActions.open(context, item.id);
      case _:
        details(ref, card, stack, hooks: hooks);
    }
  }

  /// Opens the card's page in [stack]; a scene's page plays its list.
  static void details(
    WidgetRef ref,
    ItemInList card,
    ItemStack stack, {
    ItemOpenHooks hooks = ItemOpenHooks.none,
  }) {
    final BrowseItem item = card.item;
    String? token;
    if (item.kind == BrowseKind.image) {
      // An image's page is the viewer, walking its row (NAV-BUG-04).
      token = card.imageList().encode();
    } else if (item.kind == BrowseKind.scene) {
      final SceneInList? list = card.sceneList(ref);
      if (list != null) {
        token = ref
            .read(playListHandoffsProvider)
            .register(list.source, list.index, item.id);
      }
    }
    final NavIntents nav = ref.read(navIntentsProvider);
    hooks.opening?.call();
    hooks.leave?.call();
    nav.push(
      itemDetailLocation(
        stack,
        item.kind,
        item.id,
        title: item.title,
        listToken: token,
      ),
    );
  }

  /// A scene card's "⋮" menu (Details, Like, Play next, Add to queue);
  /// [like] false leaves Like out (Home cards, D45.1).
  static void sceneMenu(
    BuildContext context,
    WidgetRef ref,
    ItemInList card,
    ItemStack stack, {
    ItemOpenHooks hooks = ItemOpenHooks.none,
    bool like = true,
    VoidCallback? onPlayFrom,
  }) => unawaited(
    SceneCardActions.showMenu(
      context,
      ref,
      sceneId: card.item.id,
      title: card.item.title,
      onDetails: () => details(ref, card, stack, hooks: hooks),
      likePost: SceneCardActions.likePostOf(card.item),
      like: like,
      rating100: card.item.rating100,
      onPlayFrom: onPlayFrom ?? card._playFrom(context, ref, hooks),
    ),
  );

  /// A gallery card's "⋮" menu (Details, Like; O-F24); [like] false
  /// leaves Like out (Home cards, D45.1).
  static void galleryMenu(
    BuildContext context,
    WidgetRef ref,
    ItemInList card,
    ItemStack stack, {
    ItemOpenHooks hooks = ItemOpenHooks.none,
    bool like = true,
  }) => unawaited(
    GalleryCardActions.showMenu(
      context,
      title: card.item.title,
      onDetails: () => details(ref, card, stack, hooks: hooks),
      likePost: like ? GalleryCardActions.likePostOf(card.item) : null,
      post: GalleryCardActions.likePostOf(card.item),
      home: !like,
    ),
  );
}
