/// The Feed's full-screen next-video pager (D194): a video opened from a
/// Feed card walks its OWN For you pick ([ForYouConsumer.pager], a new
/// seed per opened card), never the Feed's list in place, so the Feed
/// below stays fresh (owner: watching 1 and swiping through 2-5 must not
/// leave 2-5 right below 1 in the Feed).
///
/// Seen tracking (D194, builder's choice):
/// * the pick never offers what the Feed shows or has shown: the Feed's
///   cards and its "already shown" history at the tap ([avoid]);
/// * a video the pager moves to counts as shown in the Feed ([shown]):
///   it joins the Feed's "already shown" history, so a later Feed page
///   never brings it back. The Feed's cards on screen do not change, and
///   nothing is learned from it beyond what any player play teaches (the
///   server's play history, the shared likes).
///
/// Galleries are skipped (D194 Q3 A): the pick is scenes only.
///
/// Memory: the avoid set (the Feed's cards plus its history, at most a
/// few thousand short keys) for one open player. Each page O(page + avoid
/// lookups).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../feed/domain/feed_items.dart';
import '../../foryou/engine/foryou_engine.dart';
import '../../foryou/state/foryou_service.dart';
import 'up_next_feed.dart' show UpNextSource;

/// A Feed card's video asks for the pager (taken once by the player's Up
/// next when it starts on [sceneId]).
class FeedPagerRequest {
  const FeedPagerRequest({
    required this.sceneId,
    this.avoid = const <String>{},
    this.shown,
  });

  /// The card's video (the player opens on it).
  final String sceneId;

  /// Item keys the pick never offers (the Feed's cards and history).
  final Set<String> avoid;

  /// The pager moved to the scene with this item key.
  final void Function(String key)? shown;
}

class FeedPagerRequests extends Notifier<FeedPagerRequest?> {
  @override
  FeedPagerRequest? build() => null;

  void request(FeedPagerRequest r) => state = r;

  /// The player opened for [sceneId] closed: a request for it that its
  /// Up next never took (it closed before the scene loaded) is dropped,
  /// so no later player on that scene (Home, a link) picks it up (N4).
  void drop(String sceneId) {
    if (state?.sceneId == sceneId) state = null;
  }

  /// The request for [sceneId] (taken once), or null.
  FeedPagerRequest? take(String sceneId) {
    final FeedPagerRequest? r = state;
    if (r == null) return null;
    state = null;
    return r.sceneId == sceneId ? r : null;
  }
}

final NotifierProvider<FeedPagerRequests, FeedPagerRequest?>
feedPagerRequestProvider =
    NotifierProvider<FeedPagerRequests, FeedPagerRequest?>(
      FeedPagerRequests.new,
    );

/// The pager's pick as an Up next source: For you pages for
/// [ForYouConsumer.pager] (scenes only), minus [avoid] and the opened
/// scene. [about] is not used: the pick is the user's For you order, not
/// "more like this" (D194 Q1 A).
class FeedPagerSource implements UpNextSource {
  FeedPagerSource(this.forYou, this.request);

  final ForYouService forYou;
  final FeedPagerRequest request;

  /// Pages read again when every card of one was avoided.
  static const int refills = 3;

  @override
  Future<Result<List<SceneCard>>> page(
    SceneCard about, {
    required bool restart,
    required int count,
  }) async {
    bool fresh = restart;
    for (int i = 0; i < refills; i++) {
      final Result<List<FeedItem>> r = await forYou.next(
        ForYouConsumer.pager,
        pageSize: count,
        restart: fresh,
      );
      fresh = false;
      switch (r) {
        case Err<List<FeedItem>>(:final Failure failure):
          return Err<List<SceneCard>>(failure);
        case Ok<List<FeedItem>>(:final List<FeedItem> value):
          if (value.isEmpty) return const Ok<List<SceneCard>>(<SceneCard>[]);
          final List<SceneCard> out = <SceneCard>[
            for (final FeedItem item in value)
              if (item.scene case final SceneCard s)
                if (s.id != request.sceneId &&
                    !request.avoid.contains(item.key))
                  s,
          ];
          if (out.isNotEmpty) return Ok<List<SceneCard>>(out);
      }
    }
    return const Ok<List<SceneCard>>(<SceneCard>[]);
  }
}
