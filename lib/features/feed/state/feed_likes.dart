/// Likes shared by every screen (D36.6): the Feed's own like, kept per
/// server in the Feed's saved engine state (`likedItems`), so a like in
/// Browse, Home, a scene page, the player or Reels is the same like the
/// Feed shows, and the same signal the ranking ("For you") reads.
///
/// While the Feed controller runs it owns the saved state: a like from
/// elsewhere goes to it (it learns from the item like a Feed like and
/// saves). Otherwise the like is an edit of the saved state (with the same
/// learning nudge) written by the For you writer, in one order with every
/// other queued edit of the server.
///
/// Memory: one set of liked keys (the add-on keeps the list unbounded;
/// a few thousand short strings at most). A direct write reads, decodes
/// and saves the state JSON once (O(state size), tens of KB).
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/entities/scene.dart';
import '../domain/feed_items.dart';
import '../engine/feed_engine.dart';
import '../index/feed_index_store.dart';
import '../../../app/session/session_providers.dart' show activeServerProvider;
import '../../foryou/state/foryou_feedback.dart'
    show ForYouStateWriter, forYouStateWriterProvider;
import 'feed_pending_queues.dart';
import 'feed_providers.dart';

/// Receives likes made outside the Feed while the Feed controller runs.
abstract interface class FeedLikeSink {
  /// [post] was liked ([add]) or unliked elsewhere.
  void likeFromElsewhere(FeedPost post, {required bool add});
}

/// Where the running Feed controller registers as the [FeedLikeSink].
class FeedLikeSinkSlot {
  FeedLikeSink? _sink;

  FeedLikeSink? get sink => _sink;

  void claim(FeedLikeSink sink) => _sink = sink;

  void release(FeedLikeSink sink) {
    if (identical(_sink, sink)) _sink = null;
  }
}

/// The slot (lives as long as the app).
final Provider<FeedLikeSinkSlot> feedLikeSinkProvider =
    Provider<FeedLikeSinkSlot>((Ref ref) => FeedLikeSinkSlot());

/// The active server's liked item keys (`scene-<id>`, `gallery-<id>`).
final NotifierProvider<FeedLikes, Set<String>> feedLikesProvider =
    NotifierProvider<FeedLikes, Set<String>>(FeedLikes.new);

/// Whether the item with [key] is liked; rebuilds only when that changes.
/// Auto-disposed (B2-5): one entry lives only while a card that shows it
/// is on screen, so a long session does not keep a provider and a
/// `select` listener for every item key ever rendered.
final feedLikedProvider = Provider.autoDispose.family<bool, String>(
  (Ref ref, String key) =>
      ref.watch(feedLikesProvider.select((Set<String> s) => s.contains(key))),
);

/// Key of scene [id] in the like list.
String feedSceneKey(String id) => feedItemKey(FeedItemType.scene, id);

/// The post a like of a scene carries: its studio, performers and tags
/// when the card is known (the Feed learns from them), else the id.
FeedPost feedLikePostOfScene(String id, {SceneCard? card, String title = ''}) =>
    card != null
    ? feedPostOfScene(card)
    : FeedPost(type: FeedItemType.scene, id: id, title: title);

/// Key of gallery [id] in the like list (`gallery-<id>`).
String feedGalleryKey(String id) => feedItemKey(FeedItemType.gallery, id);

/// The post a like of a gallery carries when only its id is known (the
/// image viewer): no studio, performers or tags, so the like adds no
/// ranking affinity beyond its key.
FeedPost feedLikePostOfGallery(String id) =>
    FeedPost(type: FeedItemType.gallery, id: id);

class FeedLikes extends Notifier<Set<String>> {
  /// One chain per server: a slow read of one server never delays another
  /// server's loads, writes or [idle] (the order is kept within a server).
  final Map<String, Future<void>> _chains = <String, Future<void>>{};
  Future<void> _chainOf(String sid) => _chains[sid] ?? Future<void>.value();
  bool _adopted = false;
  int _run = 0;

  /// What is shown, and for which server (D4: a rebuild for the same
  /// server, e.g. its store arriving, keeps it until a good read).
  Set<String> _shown = const <String>{};
  String? _shownServer;

  @override
  Set<String> build() {
    final int run = ++_run;
    ref.onDispose(() => _run++); // a disposed run ends at once
    _adopted = false;
    // Only a settled store: while the next server's store opens, the
    // provider still holds the PREVIOUS server's store (L2). Every read,
    // write and queue take below is bound to the store's own server.
    final FeedIndexStore? store = switch (ref.watch(feedIndexStoreProvider)) {
      AsyncData<FeedIndexStore?>(:final FeedIndexStore? value) => value,
      _ => null,
    };
    final String sid = _serverId;
    if (store != null && _isStoreOf(store, sid)) {
      _chains[sid] = _chainOf(sid).then((_) => _load(run, store, sid));
    }
    final Set<String> keep = _shownServer == sid ? _shown : const <String>{};
    _shownServer = sid;
    _shown = keep;
    listenSelf((Set<String>? _, Set<String> next) => _shown = next);
    return keep;
  }

  /// [store] belongs to server [sid] (a test store carries no id).
  static bool _isStoreOf(FeedIndexStore store, String sid) =>
      store.serverId == null || store.serverId == sid;

  String get _serverId => ref.read(activeServerProvider)?.id ?? '';

  Future<void> _load(int run, FeedIndexStore store, String sid) async {
    // D242: the server's queue kept on the device is read back now (its
    // retry starts once anything comes back), whatever this read gives.
    if (!ref.mounted) return; // a load chained before this one disposed it
    final Future<void> queued = ref.read(feedPendingQueuesProvider).ready(sid);
    String? json;
    bool readOk = true;
    try {
      json = await store.loadState();
    } catch (_) {
      json = null;
      readOk = false;
    }
    if (!ref.mounted || run != _run || _adopted) return;
    // D4: a failed read keeps what is shown (likes made meanwhile stay).
    if (!readOk) return;
    final FeedAlgorithmState s = decodeState(json);
    final FeedPendingQueues queues = ref.read(feedPendingQueuesProvider);
    // D242: the queue kept on the device is read back first.
    if (!queues.isReady(sid)) {
      await queued;
      if (!ref.mounted || run != _run || _adopted) return;
    }
    // A running Feed owns the saved state and takes the queue itself.
    if (ref.read(feedLikeSinkProvider).sink != null) {
      state = s.likedItems.toSet();
      return;
    }
    // Shown: the stored likes with the queued like edits of this server on
    // top (they are the user's newest choices).
    FeedAlgorithmState shown = s;
    for (final PendingStateEdit e in queues.edits(sid)) {
      if (likedItemOf(e) != null) shown = e(shown);
    }
    state = shown.likedItems.toSet();
    // Then saved, in their one order, by the For you writer (it shows the
    // saved choice of those items after, [showStored]).
    if (!queues.hasAny(sid)) return;
    final ForYouStateWriter writer = ref.read(forYouStateWriterProvider);
    if (writer.serverId != sid) return;
    await writer.retryQueued(Future<FeedIndexStore?>.value(store));
  }

  /// Completes once every load and write queued so far has finished.
  Future<void> get idle => _chainOf(_serverId);

  /// The running Feed controller's list (it owns the saved state).
  void adopt(Iterable<String> liked) {
    _adopted = true;
    final Set<String> next = liked.toSet();
    if (!setEquals(next, state)) state = next;
  }

  /// Queued Feed like / unlike steps were saved by the For you writer (no
  /// Feed runs; the caller checks): [stored] (item key -> liked) is shown
  /// for those items only.
  void showStored(Map<String, bool> stored) {
    final Set<String> next = <String>{...state};
    stored.forEach((String key, bool liked) {
      liked ? next.add(key) : next.remove(key);
    });
    if (!setEquals(next, state)) state = next;
  }

  /// Likes [post], or unlikes it when it is liked.
  void toggle(FeedPost post) => set(post, liked: !state.contains(post.key));

  /// Likes ([liked]) or unlikes [post]. The shown state changes at once.
  void set(FeedPost post, {required bool liked}) {
    if (state.contains(post.key) == liked) return;
    state = liked
        ? <String>{...state, post.key}
        : (<String>{...state}..remove(post.key));
    final FeedLikeSink? sink = ref.read(feedLikeSinkProvider).sink;
    if (sink != null) {
      sink.likeFromElsewhere(post, add: liked);
      return;
    }
    // No Feed: an edit of the saved state through the For you writer, so
    // it shares one queue, in one order, with the Feed's likes and every
    // other edit of this server (a newer choice is never overtaken).
    final Future<void> done = ref
        .read(forYouStateWriterProvider)
        .edit(
          ref.read(feedIndexStoreProvider.future),
          feedLikeEdit(post, add: liked),
        );
    final String sid = _serverId;
    _chains[sid] = _chainOf(sid).then((_) => done);
  }
}
