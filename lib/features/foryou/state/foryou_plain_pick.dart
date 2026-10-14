/// D195 Q3 A: while a server's first library copy (the For you index
/// build) runs, Home's For you is a PLAIN pick: the server's own random
/// order (each kind as it comes), with no engine reordering and no
/// partial-index share. Once the copy is done Home goes back to the
/// normal engine. Reels, the Feed and Up next keep the engine and the
/// partial share (D58.3) throughout.
///
/// Decided in ONE place ([forYouHomePlainHook], review r1 B1), per Home
/// page: plain only when the service's own read found no complete index
/// AND the first copy is not done for this server. A complete index is
/// always ranked, whatever the build's status read says (not read yet,
/// or failed). "Not personalized yet" follows the same decision
/// ([forYouHomePlainProvider]).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../feed/engine/feed_engine.dart' show FeedItemType, FeedPost;
import '../../feed/work/feed_background_build.dart' show FeedIndexProgress;
import '../../feed/work/feed_background_provider.dart'
    show feedIndexBackgroundProvider;
import '../../home/state/first_load_line.dart' show firstLoadLineProvider;
import '../engine/foryou_engine.dart' show ForYouConsumer;

/// Whether Home's latest For you page was a plain pick (the label shows
/// it); false until Home's first page.
final NotifierProvider<ForYouHomePlain, bool> forYouHomePlainProvider =
    NotifierProvider<ForYouHomePlain, bool>(ForYouHomePlain.new);

class ForYouHomePlain extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(feedIndexBackgroundProvider); // A new server starts over.
    return false;
  }

  void set(bool plain) {
    if (plain != state) state = plain;
  }
}

/// The service's per-page question for Home: [indexed] is its own read of
/// the index (complete or not). Records the answer for the label.
bool Function(bool indexed) forYouHomePlainHook(Ref ref) => (bool indexed) {
  if (!ref.mounted) return false;
  final bool plain = !indexed && !ref.read(firstLoadLineProvider).copyDone;
  ref.read(forYouHomePlainProvider.notifier).set(plain);
  return plain;
};

/// Whether [consumer]'s page is plain: Home only, as [homePlain] answers
/// for the service's own read ([indexed]); never without the hook.
bool forYouPlainPick(
  ForYouConsumer consumer,
  bool Function(bool indexed)? homePlain,
  bool indexed,
) => consumer == ForYouConsumer.home && (homePlain?.call(indexed) ?? false);

/// The build finished since the session's inputs were read without a
/// complete index: read them again (the next page ranks from it).
bool forYouIndexLanded(bool indexed, FeedIndexProgress? built) =>
    !indexed && built != null && built.complete && built.indexed > 0;

/// A plain page of [pageSize]: each kind in the server's order, the kinds
/// spread evenly by their share of [candidates] (the pool lists a server
/// page of scenes before one of galleries; taken as is, galleries would
/// only come in runs every few pages). No scores, no profile. O(C).
List<FeedPost> forYouPlainPage(List<FeedPost> candidates, int pageSize) {
  final Map<FeedItemType, List<FeedPost>> byKind =
      <FeedItemType, List<FeedPost>>{};
  for (final FeedPost p in candidates) {
    (byKind[p.type] ??= <FeedPost>[]).add(p);
  }
  final int all = candidates.length;
  final Map<FeedItemType, int> taken = <FeedItemType, int>{
    for (final FeedItemType t in byKind.keys) t: 0,
  };
  final List<FeedPost> out = <FeedPost>[];
  while (out.length < pageSize && out.length < all) {
    // The kind furthest behind its share of the page so far goes next.
    FeedItemType? next;
    double behind = double.infinity;
    for (final MapEntry<FeedItemType, List<FeedPost>> e in byKind.entries) {
      final int t = taken[e.key]!;
      if (t >= e.value.length) continue;
      final double at = t / e.value.length;
      if (at < behind) {
        behind = at;
        next = e.key;
      }
    }
    if (next == null) break;
    out.add(byKind[next]![taken[next]!]);
    taken[next] = taken[next]! + 1;
  }
  return out;
}
