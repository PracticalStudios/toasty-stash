/// What a scene card does (owner finding O-F7): a tap plays the scene
/// straight away at its resume point; the scene page is one long-press,
/// or "Details" in the card's "⋮" menu, away.
///
/// A card that sits in a list (a Browse or "See all" list, a detail
/// page's scene shelf) plays that list from the card's position (D27.1,
/// the fork's list playback through `play_list_handoff.dart`). The scene
/// page opened from the card carries the same list, so Play there
/// continues through it too.
///
/// A tap opens the player at once; the list's ids (1–3 page reads, O(1)
/// memory beyond the queue's own window) load in the background. Since
/// D45.5 the player has no queue, so nothing waits for them (R28).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/router/routes.dart';
import '../../../data/repos/entities/entity_repositories.dart'
    show EntityRef, PerformerRef;
import '../../feed/engine/feed_engine.dart'
    show FeedItemType, FeedPost, NamedRef;
import '../../feed/state/feed_likes.dart';
import '../../player/mini/mini_player.dart' show miniPlayerProvider;
import '../../player/queue/play_list_handoff.dart';
import '../../player/queue/play_queue_holder.dart';
import '../../player/ui/player_launch.dart';
import '../../home/ui/item_open.dart' show entityLocation;
import '../model/browse_item.dart';
import '../model/browse_kind.dart';
import 'card_menu.dart';

/// A scene card's place in a list: the list read as a play queue and the
/// card's position in it.
@immutable
class SceneInList {
  const SceneInList(this.source, this.index);

  final PlayListSource source;
  final int index;
}

/// The actions of a scene card.
abstract final class SceneCardActions {
  /// Longest "Play all" waits for its list's first id when no item of
  /// the list is loaded yet ([BrowseGridScreen]); a scene card tap never
  /// waits (R28).
  static const Duration handoffTimeout = Duration(seconds: 3);

  /// Plays [sceneId] at its resume point (the player's resume rule: no
  /// start time in the route). In a list ([inList]) the list becomes the
  /// queue from the card — in the
  /// background: the player opens at once and a failed read is ignored.
  static void play(
    BuildContext context,
    WidgetRef ref,
    String sceneId, {
    SceneInList? inList,
  }) {
    if (!claimPlayerLaunch(context, sceneId)) return;
    // D241: the scene docked in the mini player grows back (same player,
    // live position); its queue and launch stay as they are.
    if (ref.read(miniPlayerProvider).expandIfShowing(sceneId)) return;
    final PlayListHandoff? handoff = inList == null
        ? null
        : PlayListHandoff(
            source: inList.source,
            index: inList.index,
            sceneId: sceneId,
          );
    if (handoff != null) {
      unawaited(
        queueHandoff(ref, handoff).then<void>((_) {}, onError: (Object _) {}),
      );
    }
    // D71.5: the player grows out of the tapped card with its picture,
    // and the scene's lookup starts now, during the open animation.
    preparePlayerLaunch(context, sceneId: sceneId);
    ref
        .read(navIntentsProvider)
        .push(AppRoutes.playerScene(sceneId, askResume: true));
  }

  /// Opens the scene page; in a list, the page's Play continues through
  /// that list (the list handoff token).
  static void openDetails(
    WidgetRef ref,
    String sceneId,
    String title, {
    SceneInList? inList,
  }) {
    final String? token = inList == null
        ? null
        : ref
              .read(playListHandoffsProvider)
              .register(inList.source, inList.index, sceneId);
    ref
        .read(navIntentsProvider)
        .push(
          // In the stack shown now (NAV-BUG-06).
          entityLocation(
            ref,
            BrowseKind.scene,
            sceneId,
            title: title,
            listToken: token,
          ),
        );
  }

  /// The post a Browse or Home scene card carries to its menu: its
  /// performers, studio and tags (the Like, For you feedback and "Go to"
  /// rows; the id decides the like).
  static FeedPost likePostOf(BrowseItem item) => FeedPost(
    type: FeedItemType.scene,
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

  /// The card's "⋮" menu, the one card menu of D72.2 (shell A, see
  /// [showCardMenu]): Go to, Rate, Like, O-counter +1, More / Less like
  /// this, Never show…, Details. [like] false leaves Like out
  /// (Home, D45.1). [post] carries the performers, studio and tags (else
  /// [likePost], else the id only); [rating100] is the current rating.
  static Future<void> showMenu(
    BuildContext context,
    WidgetRef ref, {
    required String sceneId,
    required String title,
    required VoidCallback onDetails,
    FeedPost? likePost,
    bool like = true,
    FeedPost? post,
    int? rating100,
    VoidCallback? onPlayFrom,
  }) {
    final FeedPost refs =
        post ?? likePost ?? feedLikePostOfScene(sceneId, title: title);
    return showCardMenu(
      context,
      kind: BrowseKind.scene,
      id: sceneId,
      title: title,
      post: refs,
      onDetails: onDetails,
      detailsKey: const ValueKey<String>('scene-menu-details'),
      likePost: like ? (likePost ?? refs) : null,
      likeKey: const ValueKey<String>('scene-menu-like'),
      rating100: rating100,
      onPlayFrom: onPlayFrom,
      home: !like,
    );
  }
}
