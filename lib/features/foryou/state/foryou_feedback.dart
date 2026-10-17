/// What the user tells For you from a card or the Never show editor
/// (D76.3-4, D77): More / Less like this (with Undo) and the Never show
/// list, plus the shared plumbing every "For you" edit outside the Feed
/// uses:
///
/// * one serial writer of the saved Feed state ([ForYouStateWriter]), so
///   a settings edit and a Never show edit never overwrite each other;
/// * the running Feed controller as the owner of that state while it
///   runs ([ForYouStateSink]: edits go to it, it saves them);
/// * [forYouStateRevisionProvider], bumped on each such edit (and on a
///   saved like or unlike, D231): the shared
///   engine reads the saved state again for its next page (Home, Reels
///   and Up next skip a newly blocked performer at once) without
///   restarting any list;
/// * the user's favorite performers, studios and tags
///   ([forYouFavoritesProvider]), read once per server session for the
///   Favorites slider.
///
/// Cost: an edit reads, decodes and saves the state JSON once (tens of
/// KB) or hands one closure to the Feed controller. Favorites: three list
/// reads of at most [forYouFavoritesCap] ids each per session.
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gql/ast.dart' show DocumentNode;

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/session/snapshot_providers.dart';
import '../../../core/result.dart';
import '../../../data/connection/stash_server.dart';
import '../../../data/graphql/__generated/operations/entities/favorites.graphql.dart';
import '../../../data/local/json_snapshot_store.dart';
import '../../../data/repos/entities/entity_repository.dart'
    show runRawOperation;
import '../../feed/engine/feed_engine.dart';
import '../../feed/index/feed_index_store.dart';
import '../../feed/state/feed_controller.dart' show feedControllerProvider;
import '../../feed/state/feed_likes.dart';
import '../../feed/state/feed_pending_queues.dart';
import '../../feed/state/feed_providers.dart';
import '../../feed/state/feed_settings_sink.dart';
import '../../feed/state/feed_view_state.dart' show FeedViewState;
import 'foryou_state_edits.dart';

/// A saved-state edit.
typedef ForYouStateEdit = FeedAlgorithmState Function(FeedAlgorithmState);

/// Receives "For you" state edits while the Feed controller runs (it owns
/// the saved state then).
abstract interface class ForYouStateSink {
  /// The live state; null until it is loaded.
  FeedAlgorithmState? get liveState;

  /// Applies [edit] to the live state and saves it.
  void editFromElsewhere(ForYouStateEdit edit);

  /// Applies [edits] in order and saves them in one save (D242 r2: a take
  /// of a queue leaves the device only with a save that has all of it).
  void editsFromElsewhere(List<ForYouStateEdit> edits);
}

/// Where the running Feed controller registers as the [ForYouStateSink].
class ForYouStateSinkSlot {
  ForYouStateSink? _sink;

  ForYouStateSink? get sink => _sink;

  void claim(ForYouStateSink sink) => _sink = sink;

  void release(ForYouStateSink sink) {
    if (identical(_sink, sink)) _sink = null;
  }
}

/// The slot (lives as long as the app).
final Provider<ForYouStateSinkSlot> forYouStateSinkProvider =
    Provider<ForYouStateSinkSlot>((Ref ref) => ForYouStateSinkSlot());

/// Serial read-edit-save of the active server's saved state.
class ForYouStateWriter {
  ForYouStateWriter({
    FeedPendingQueues? pending,
    this.serverId = '',
    this.onLikesSaved,
  }) : _pending = pending ?? FeedPendingQueues();

  /// After a save that applied queued Feed like / unlike steps
  /// ([likedItemOf]): each such item's key and whether it is liked now, so
  /// the shown likes follow ([FeedLikes.showStored]).
  final void Function(Map<String, bool> liked)? onLikesSaved;

  /// The server this writer serves; its failed edits are kept under it.
  final String serverId;
  final FeedPendingQueues _pending;

  /// Completes once every edit queued so far for this server is saved (or
  /// failed), by this writer or an earlier one of the same server.
  Future<void> get idle => _pending.writesIdle(serverId);

  // Edits whose read of the saved state failed are kept per server in the
  // app-wide FeedPendingQueues (it outlives this writer, which is
  // re-created on a server switch, and holds the server's write order
  // too; kept on the device, D242): replayed, in order, before the next
  // edit, or taken by a Feed that opens (it holds them until its save).
  // Bounded; never written over an unread state.

  /// Queues [edit] on [store]'s saved state. A failed read leaves the saved
  /// state as it was; the edit shows for this session and is replayed with
  /// the next edit. A store of another server, or one that could not open,
  /// is never written: the edit waits in this server's queue.
  Future<void> edit(Future<FeedIndexStore?> store, ForYouStateEdit edit) =>
      _run(store, edit);

  /// R1: one more try of this server's queued edits (no new edit).
  Future<void> retryQueued(Future<FeedIndexStore?> store) => _run(store, null);

  /// Each step runs in the server's one write order for the app run
  /// ([FeedPendingQueues.serialWrite]), not this writer's: a writer left
  /// from before a switch away and back never saves beside this one. The
  /// step reads the saved state again, so edits of both merge.
  Future<void> _run(Future<FeedIndexStore?> store, ForYouStateEdit? edit) =>
      _pending.serialWrite<void>(serverId, () async {
        FeedIndexStore? s;
        try {
          s = await store;
        } catch (_) {
          s = null;
        }
        if (s == null || (s.serverId != null && s.serverId != serverId)) {
          if (serverId.isNotEmpty && edit != null) {
            _pending.addEdits(serverId, <ForYouStateEdit>[edit]);
          }
          return;
        }
        // D242: off the device once saved, back in the queue if not.
        final Object hold = Object();
        final List<ForYouStateEdit> queued = _pending.takeEdits(
          serverId,
          holder: hold,
        );
        final List<ForYouStateEdit> edits = <ForYouStateEdit>[
          ...queued,
          ?edit,
        ];
        if (edits.isEmpty) return;
        final FeedAlgorithmState st;
        try {
          FeedAlgorithmState next = decodeState(await s.loadState());
          for (final ForYouStateEdit e in edits) {
            next = e(next);
          }
          // D242: the applied ids go in the same save (bounded).
          next = _pending.pruneApplied(serverId, next);
          await s.saveState(encodeState(next));
          st = next;
        } catch (_) {
          // Not saved: back in front of anything queued meanwhile.
          _pending.putBackEdits(serverId, <ForYouStateEdit>[...queued, ?edit]);
          return;
        }
        _pending.settle(serverId, holder: hold);
        final Map<String, bool> liked = <String, bool>{
          for (final ForYouStateEdit e in edits)
            if (likedItemOf(e) case final String k)
              k: st.likedItems.contains(k),
        };
        if (liked.isNotEmpty) onLikesSaved?.call(liked);
      });

  /// Runs [read] after the queued edits.
  Future<T> after<T>(Future<T> Function() read) =>
      _pending.serialWrite<T>(serverId, read);
}

/// The active server's writer (re-created on a switch; the write order is
/// kept per server in [FeedPendingQueues], so it is one per server).
final Provider<ForYouStateWriter> forYouStateWriterProvider =
    Provider<ForYouStateWriter>((Ref ref) {
      final StashServer? server = ref.watch(activeServerProvider);
      return ForYouStateWriter(
        pending: ref.read(feedPendingQueuesProvider),
        serverId: server?.id ?? '',
        // No running Feed (it would own the likes): the shared likes show
        // the saved choice of these items only (a small change).
        onLikesSaved: (Map<String, bool> liked) {
          if (!ref.mounted) return;
          // D231: the saved like ranks the next For you page (the shared
          // engine reads the saved state again; no list restarts). Not after
          // a switch to another server: this writer is still mounted until
          // something reads it there, and that revision is the other one's.
          if ((ref.read(activeServerProvider)?.id ?? '') ==
              (server?.id ?? '')) {
            ref.read(forYouStateRevisionProvider.notifier).bump();
          }
          if (!ref.exists(feedLikesProvider)) return;
          if (ref.read(feedLikeSinkProvider).sink != null) return;
          // A save finishing after a switch is another server's: never shown.
          if ((ref.read(activeServerProvider)?.id ?? '') != (server?.id ?? '')) {
            return;
          }
          ref.read(feedLikesProvider.notifier).showStored(liked);
        },
      );
    });

/// Applies [edit] to the active server's saved state: through the running
/// Feed controller, else written straight away (serially).
void editForYouState(Ref ref, ForYouStateEdit edit) {
  final ForYouStateSink? sink = ref.read(forYouStateSinkProvider).sink;
  if (sink != null) {
    sink.editFromElsewhere(edit);
    return;
  }
  unawaited(
    ref
        .read(forYouStateWriterProvider)
        .edit(ref.read(feedIndexStoreProvider.future), edit),
  );
}

/// Whether the running Feed cannot read the saved state (its live state is
/// defaults, not the user's). Watches the Feed's flag when a Feed exists
/// (never starts one), so a For you reader built meanwhile is rebuilt once
/// the Feed has read the saved state (W2 / G2).
bool forYouFeedUnverified(Ref ref) {
  if (ref.exists(feedControllerProvider)) {
    ref.watch(
      feedControllerProvider.select((FeedViewState s) => s.stateUnverified),
    );
  }
  return ref.read(feedSettingsSinkProvider).sink?.stateUnverified ?? false;
}

/// Bumped on every More / Less / Never show edit this run, and (D231) by
/// each save of a like or unlike.
class ForYouStateRevision extends Notifier<int> {
  @override
  int build() {
    ref.watch(activeServerProvider);
    return 0;
  }

  void bump() => state++;
}

final NotifierProvider<ForYouStateRevision, int> forYouStateRevisionProvider =
    NotifierProvider<ForYouStateRevision, int>(ForYouStateRevision.new);

/// Most favorite ids read per kind.
const int forYouFavoritesCap = 500;

/// Saved favorites per server ([JsonSnapshotStore] name).
const String _favoritesSnapshot = favoritesSnapshotName;

Object _favoritesJson(ForYouFavorites f) => <String, Object?>{
  'performers': f.performers.toList(),
  'studios': f.studios.toList(),
  'tags': f.tags.toList(),
};

ForYouFavorites? _favoritesFromJson(Object? json) {
  try {
    if (json is! Map) return null;
    Set<String> ids(Object? o) => <String>{
      for (final Object? v in o! as List<Object?>) v! as String,
    };
    return ForYouFavorites(
      performers: ids(json['performers']),
      studios: ids(json['studios']),
      tags: ids(json['tags']),
    );
  } on Object {
    return null;
  }
}

/// The active server's favorite performers, studios and tags; none
/// without a server or when a read fails.
///
/// The ids come from three small id-only reads (no card fields, no count
/// lookups on the server: ~30 KB instead of ~0.6 MB for 500 favorites of
/// each kind). The last answer is kept on disk: with one, the first For
/// you page ranks with it at once and the read refreshes it in the
/// background for the next start, instead of the page waiting for the
/// server.
final FutureProvider<ForYouFavorites> forYouFavoritesProvider =
    FutureProvider<ForYouFavorites>((Ref ref) async {
      final ServerSession? session = ref.watch(serverSessionProvider).value;
      if (session == null) return ForYouFavorites.none;
      final JsonSnapshotStore store = ref.read(jsonSnapshotStoreProvider);
      final String? server = ref.read(activeServerProvider)?.id;

      Future<Set<String>> ids(
        DocumentNode document,
        String operation,
        String filterVariable,
        String field,
        Map<String, dynamic> filter,
        String list,
      ) async {
        try {
          final Result<Set<String>> r = await runRawOperation<Set<String>>(
            client: session.client,
            log: session.log,
            document: document,
            operationName: operation,
            variables: <String, dynamic>{
              'filter': <String, dynamic>{
                'page': 1,
                'per_page': forYouFavoritesCap,
              },
              filterVariable: filter,
            },
            map: (Map<String, dynamic> d) => <String>{
              for (final Object? row
                  in (d[field] as Map<String, dynamic>)[list]! as List<Object?>)
                (row! as Map<String, dynamic>)['id']! as String,
            },
          );
          return r.valueOrNull ?? <String>{};
        } catch (_) {
          return <String>{};
        }
      }

      Future<ForYouFavorites> read() async {
        final List<Set<String>> r = await Future.wait(<Future<Set<String>>>[
          ids(
            documentNodeQueryFindFavoritePerformerIds,
            'FindFavoritePerformerIds',
            'performer_filter',
            'findPerformers',
            const <String, dynamic>{'filter_favorites': true},
            'performers',
          ),
          ids(
            documentNodeQueryFindFavoriteStudioIds,
            'FindFavoriteStudioIds',
            'studio_filter',
            'findStudios',
            const <String, dynamic>{'favorite': true},
            'studios',
          ),
          ids(
            documentNodeQueryFindFavoriteTagIds,
            'FindFavoriteTagIds',
            'tag_filter',
            'findTags',
            const <String, dynamic>{'favorite': true},
            'tags',
          ),
        ]);
        final ForYouFavorites f = ForYouFavorites(
          performers: r[0],
          studios: r[1],
          tags: r[2],
        );
        if (server != null) {
          unawaited(store.write(_favoritesSnapshot, server, _favoritesJson(f)));
        }
        return f;
      }

      final ForYouFavorites? saved = server == null
          ? null
          : _favoritesFromJson(await store.read(_favoritesSnapshot, server));
      if (saved != null) {
        unawaited(read().then((ForYouFavorites _) {}, onError: (Object _) {}));
        return saved;
      }
      return read();
    });

/// The Never show list as shown (per server).
@immutable
class ForYouFeedbackView {
  const ForYouFeedbackView({required this.never, this.loading = false});

  final NeverShowList never;
  final bool loading;
}

/// More / Less like this and the Never show list of the active server.
final NotifierProvider<ForYouFeedbackController, ForYouFeedbackView>
forYouFeedbackProvider =
    NotifierProvider<ForYouFeedbackController, ForYouFeedbackView>(
      ForYouFeedbackController.new,
    );

class ForYouFeedbackController extends Notifier<ForYouFeedbackView> {
  int _run = 0;

  @override
  ForYouFeedbackView build() {
    final int run = ++_run;
    // Never the previous server's store while the next one opens (W1).
    final FeedIndexStore? store = settledFeedIndexStore(ref);
    // G2: not the defaults of a Feed that cannot read the saved state.
    if (forYouFeedUnverified(ref)) {
      return ForYouFeedbackView(never: NeverShowList.empty, loading: true);
    }
    final FeedAlgorithmState? live = ref
        .read(forYouStateSinkProvider)
        .sink
        ?.liveState;
    if (live != null) {
      return ForYouFeedbackView(never: NeverShowList.savedIn(live));
    }
    if (store != null) {
      unawaited(
        ref
            .read(forYouStateWriterProvider)
            .after(() async {
              final FeedAlgorithmState s = decodeState(await store.loadState());
              if (ref.mounted && run == _run) {
                state = ForYouFeedbackView(never: NeverShowList.savedIn(s));
              }
            })
            .catchError((Object _) {}),
      );
    }
    return ForYouFeedbackView(never: NeverShowList.empty, loading: true);
  }

  /// Completes once every queued write is saved.
  Future<void> get idle => ref.read(forYouStateWriterProvider).idle;

  void _changed() => ref.read(forYouStateRevisionProvider.notifier).bump();

  /// More or Less like this on [post]; returns what [undo] needs. Less
  /// also hides the card.
  ForYouFeedbackToken feedback(FeedPost post, ForYouFeedbackKind kind) {
    final ForYouFeedbackToken token = ForYouFeedbackToken._(post, kind);
    editForYouState(ref, forYouFeedbackEdit(post, kind, token._slot));
    _changed();
    return token;
  }

  /// Puts back a More / Less like this (its edit runs after the action's,
  /// so the record is known by then).
  void undo(ForYouFeedbackToken token) {
    if (token._undone) return;
    token._undone = true;
    editForYouState(ref, forYouUndoEdit(token._slot));
    _changed();
  }

  /// Adds [refs] to the Never show list.
  void neverShow(List<(NeverShowKind, NamedRef)> refs) {
    if (refs.isEmpty) return;
    state = ForYouFeedbackView(never: forYouNeverShowAdded(state.never, refs));
    editForYouState(ref, forYouNeverShowEdit(refs));
    _changed();
  }

  /// Removes [refs] from the Never show list (they can show again).
  void showAgain(List<(NeverShowKind, String)> refs) {
    if (refs.isEmpty) return;
    state = ForYouFeedbackView(
      never: forYouNeverShowRemoved(state.never, refs),
    );
    editForYouState(ref, forYouShowAgainEdit(refs));
    _changed();
  }
}

/// A More / Less like this that can be undone.
final class ForYouFeedbackToken {
  ForYouFeedbackToken._(this.post, this.kind);

  final FeedPost post;
  final ForYouFeedbackKind kind;

  /// What the Undo needs, once the action ran (D242: kept with it).
  final ForYouUndoSlot _slot = ForYouUndoSlot();
  bool _undone = false;
}
