/// Opening a Feed scene in the app's player (a tap on the video or the
/// header, the full screen button): straight into fullscreen, and Back
/// returns to the Feed where it was (D66.10, like X); in that full
/// screen a vertical swipe pages through the pager's own pick (D194,
/// `feed_pager_up_next.dart`). The Feed's loaded scene cards become the queue from that card
/// (D27.1, the same handoff as Browse lists), and playback starts where the preview was. The player opens at
/// once; the handoff fills in the background (D45.5: the player has no
/// queue, so nothing waits for it — R28).
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/router/routes.dart';
import '../../../data/repos/entities/entity_repositories.dart' show SceneDetail;
import '../../player/mini/mini_player.dart';
import '../../player/queue/play_list_handoff.dart';
import '../../player/queue/play_queue_holder.dart';
import '../../player/service/player_service.dart';
import '../../player/ui/first_frame_gate.dart';
import '../../player/ui/player_launch.dart';
import '../../player/upnext/up_next_feed.dart'
    show FeedPagerRequest, feedPagerRequestProvider;
import '../domain/feed_items.dart';
import '../state/feed_controller.dart';
import '../state/feed_previews.dart';

/// The Feed's scene cards (in feed order) as a play queue. O(1) reads.
class FeedPlayListSource implements PlayListSource {
  FeedPlayListSource(List<String> sceneIds)
    : _ids = List<String>.unmodifiable(sceneIds);

  final List<String> _ids;

  @override
  int get total => _ids.length;

  @override
  Future<List<String>> idsAt(int start, int count) async {
    if (start >= _ids.length || count <= 0) return const <String>[];
    final int end = (start + count).clamp(0, _ids.length);
    return _ids.sublist(start < 0 ? 0 : start, end);
  }
}

/// Plays [item] in the player at [at] (the preview's position); the
/// Feed's scenes continue after it.
///
/// D71.5: the player grows out of [thumbnail] (the card's media frame)
/// with the card's picture; the scene the preview already loaded
/// ([detail]) and the card's live preview player ([previews]) are handed
/// over, so the video plays on through the animation with no request and
/// no second stream.
void playFeedScene(
  BuildContext context,
  WidgetRef ref,
  FeedItem item, {
  Duration? at,
  BuildContext? thumbnail,
  SceneDetail? detail,
  FeedPreviews? previews,
}) {
  if (!item.isScene) return;
  if (!claimPlayerLaunch(context, item.id)) return;
  // D241: the scene docked in the mini player (a Feed video, D57.4) grows
  // back into the watch page; the card's preview stays with the card.
  if (ref.read(miniPlayerProvider).expandIfShowing(item.id)) return;
  final List<String> ids = <String>[
    for (final FeedItem i in ref.read(feedControllerProvider).items)
      if (i.isScene) i.id,
  ];
  final int index = ids.indexOf(item.id);
  if (index >= 0) {
    unawaited(
      queueHandoff(
        ref,
        PlayListHandoff(
          source: FeedPlayListSource(ids),
          index: index,
          sceneId: item.id,
        ),
      ).then<void>((_) {}, onError: (Object _) {}),
    );
  }
  final double? seconds = at == null || at <= Duration.zero
      ? null
      : at.inMilliseconds / 1000;
  // D194: the full screen pages through its own For you pick (not this
  // list); what the Feed shows or has shown is never offered, and what
  // the pager moves to counts as shown in the Feed.
  final ProviderContainer c = ProviderScope.containerOf(context, listen: false);
  ref
      .read(feedPagerRequestProvider.notifier)
      .request(
        FeedPagerRequest(
          sceneId: item.id,
          avoid: ref.read(feedControllerProvider.notifier).pagerAvoid(),
          shown: (String key) {
            if (c.exists(feedControllerProvider)) {
              c.read(feedControllerProvider.notifier).pagerShown(key);
            }
          },
        ),
      );
  // D57.4: a Feed video docks into the mini player on swipe-down like
  // everywhere else, so the player opened here knows its origin (only
  // once the user leaves the fullscreen for the watch page: D66.10).
  ref.read(miniPlayerProvider).openedFromFeed(item.id);
  // D71.5 (owner: "just reuse the player"): the card's live preview
  // player becomes the full player, and comes back to the card on close.
  // A preview still opening is handed over too (review r1 P2-4): it has
  // no picture on screen yet, so the poster stays until its first frame
  // (also a ready one whose first-frame signal still says no, blips l1).
  final PlayerService? live = previews?.handOff(item.key);
  if (live != null && _showsPicture(live.state.value)) {
    FirstFrameGate.markShowing(live, live.state.value);
  }
  preparePlayerLaunch(
    context,
    sceneId: item.id,
    thumbnail: thumbnail,
    posterUrl: item.post.screenshotUrl,
    detail: detail,
    live: live == null
        ? null
        : LivePlayer(
            item.id,
            live,
            returnTo: (PlayerService p) {
              if (_showsPicture(p.state.value)) {
                FirstFrameGate.markShowing(p, p.state.value);
              }
              previews!.takeBack(item.key, p);
            },
            dropped: () => previews!.forgetHanded(item.key),
          ),
    fullscreen: true,
  );
  ref
      .read(navIntentsProvider)
      .push(
        AppRoutes.playerScene(item.id, startSeconds: seconds, fullscreen: true),
      );
}

/// A handed-over Feed player's picture is on screen: ready, and not denied
/// by the service's first-frame signal (null: a service without one).
bool _showsPicture(PlayerSnapshot s) => s.isReady && s.firstFrame != false;
