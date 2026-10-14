/// The Feed's run-time (FEED-PORT-SPEC §8, §10-§13): opens the server's
/// index (building it on first use), starts the ranking session, paints
/// saved pages and refreshes them, loads pages (ranked or sorted) with a
/// one-ahead prefetch and the candidate pool, learns from reactions and
/// dwell, saves the state on the add-on's schedule, and resets on every
/// control change.
///
/// Memory: the shown cards (40 per page loaded), the candidate pool
/// (≤ 600 posts), the shown history (≤ maxRecentlyShown keys) and the
/// learned affinity maps. The index stays on disk.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart' show activeServerProvider;
import '../../../core/result.dart';
import '../../../data/connection/stash_server.dart' show StashServer;
import '../../edit/data/edit_source.dart' show EditEntity;
import '../../edit/state/edit_events.dart';
import '../../foryou/engine/foryou_engine.dart';
import '../../foryou/state/foryou_feedback.dart';
import '../../foryou/state/foryou_session_provider.dart';
import '../../foryou/state/foryou_folds.dart';
import '../data/feed_source.dart';
import '../domain/feed_items.dart';
import '../domain/feed_tracking.dart';
import '../engine/feed_engine.dart';
import '../index/feed_index_database.dart' show isFeedCorruption;
import '../index/feed_index_store.dart';
import '../index/feed_index_sync.dart';
import '../index/feed_user_store.dart' show FeedStateUnreadError;
import 'feed_gallery_prep.dart';
import 'feed_likes.dart';
import 'feed_pending_queues.dart';
import 'feed_pipeline.dart';
import 'feed_settings_sink.dart';
import 'feed_providers.dart';
import 'feed_view_state.dart';
import '../work/feed_background_build.dart';
import '../work/feed_background_provider.dart';

part 'feed_controller_actions.dart';
part 'feed_controller_unverified.dart';

/// State key of the hidden cards (kept with the saved state; unknown to
/// the add-on, which keeps unknown keys).
const String feedHiddenKey = feedHiddenItemsKey;

/// State key of the saved top card index (restore after a restart,
/// `KT:feed/engine/FeedSession.kt:670-692`).
const String feedScrollKey = 'scrollIndex';

/// Settings whose change reloads the feed (`forYou`: its ranking part,
/// not the learning speed).
const Set<String> _reloadingSettings = <String>{
  'discoverVsFamiliar',
  'sceneMix',
  'galleryMix',
  'advancedWeights',
  'maxRecentlyShown',
  'galleryMinImages',
  'filterMode',
  'sortValue',
  'forYou',
};

class FeedController extends Notifier<FeedViewState>
    implements FeedLikeSink, FeedSettingsSink, ForYouStateSink {
  FeedSource? _source;
  FeedIndexStore? _store;
  FeedIndexSync? _sync;
  FeedPipeline? _pipeline;
  FeedInstantCache? _instant;
  FeedClock _clock = const SystemFeedClock();
  final math.Random _random = math.Random();

  FeedAlgorithmState _algo = FeedAlgorithmState.initial;
  AffinityProfile _base = AffinityProfile.empty;
  FeedRankInputs? _inputs;
  FeedInteractionRecorder _recorder = FeedInteractionRecorder();

  /// Dwell and watch progress of this session's cards.
  FeedEngagementTracker tracker = FeedEngagementTracker();

  FeedSavePolicy? _savePolicy;
  Timer? _saveTimer;
  bool _dirty = false;
  bool _visible = true;

  /// Bumped by a rebuild (server switch): async work of an older run stops.
  int _run = 0;

  /// Bumped by every reset: page work of an older generation is dropped.
  int _gen = 0;
  int _page = 0;
  bool _loading = false;
  Timer? _loadTimer;
  ({int gen, int page, Future<Result<FeedProducedPage>> page_})? _prefetch;
  final List<List<FeedItem>> _harvest = <List<FeedItem>>[];

  final Set<String> _pruneScenes = <String>{};
  final Set<String> _pruneGalleries = <String>{};
  int _pruneQueued = 0;
  Timer? _pruneTimer;
  Timer? _hydrateRetry;

  /// The saved state is loaded; reactions can be applied.
  bool _stateLoaded = false;

  /// Read-failed mode (see [_loadSavedState]): never save.
  bool _stateUnverified = false;

  /// The run whose state retry / refusal re-read is in flight (-1: none).
  int _retryingRun = -1;
  int _recheckingRun = -1;

  /// Read-failed mode: the deliberate changes made meanwhile (likes, unlikes,
  /// Meh, hides, settings and For you edits), each as a replayable operation
  /// (bounds: [_OpLog]). After a good read the stored state is adopted and
  /// these are replayed on it in order, then saved, so no like of the session
  /// is lost. When the Feed is rebuilt (server switch, credentials edit)
  /// before a good read, the likes and state edits among them go back to
  /// the server's queue in order, the Feed's own changes too ([_spillToQueues]).
  final _OpLog _unverifiedOps = _OpLog();

  /// Verified: the deliberate changes not covered by a successful save yet
  /// (a refused save turns them into [_unverifiedOps]; a failed save on
  /// leave hands their likes and state edits, the Feed's own included, to
  /// the server's queue, [_saveOnLeave]).
  final _OpLog _sinceSave = _OpLog();

  /// The app-wide per-server queues and the server of this build.
  FeedPendingQueues? _queues;
  String _queueServer = '';

  /// Clock time of the last (re)load attempt, and the least wait between
  /// automatic retries started by a save.
  int _lastStateTryMs = 0;
  Timer? _stateRetryTimer;
  int _stateRetryTimers = 0;

  /// Likes made elsewhere before the saved state was loaded.
  final List<(FeedPost, bool)> _pendingLikes = <(FeedPost, bool)>[];

  /// "For you" settings edits made elsewhere before the saved state was
  /// loaded (O-F22), applied in order once it is; the state edit itself when
  /// it is one (a switch hands it to the server's queue, L3).
  final List<(void Function(), ForYouStateEdit?)> _pendingSettings =
      <(void Function(), ForYouStateEdit?)>[];

  /// The cards as last emitted (read without [state] during disposal).
  List<FeedItem> _shownItems = const <FeedItem>[];

  @override
  FeedViewState build() {
    final FeedSource? source = ref.watch(feedSourceProvider);
    ref.onDispose(_teardown);
    _queues = ref.read(feedPendingQueuesProvider);
    // A server change always starts a new run bound to that server (L1/L2).
    _queueServer =
        ref.watch(activeServerProvider.select((StashServer? s) => s?.id)) ?? '';
    _run++;
    _stateLoaded = false;
    _stateUnverified = false;
    _dirty = false;
    _pendingLikes.clear();
    _pendingSettings.clear();
    _unverifiedOps.clear();
    _sinceSave.clear();
    _shownItems = const <FeedItem>[];
    listenSelf((FeedViewState? _, FeedViewState next) {
      _shownItems = next.items;
    });
    _stateRetryTimer?.cancel();
    _stateRetryTimers = 0;
    if (source != null) {
      final FeedLikeSinkSlot slot = ref.read(feedLikeSinkProvider)..claim(this);
      ref.onDispose(() => slot.release(this));
      final FeedSettingsSinkSlot settings = ref.read(feedSettingsSinkProvider)
        ..claim(this);
      ref.onDispose(() => settings.release(this));
      final ForYouStateSinkSlot edits = ref.read(forYouStateSinkProvider)
        ..claim(this);
      ref.onDispose(() => edits.release(this));
    }
    // D85.5: a fold placeholder dropped (the Feed was left and entered
    // again, or refreshed) must take its hidden card with it — the card
    // is not shown again just because its Undo row is gone.
    ref.listen<Map<String, ForYouFold>>(forYouFoldsProvider, (
      Map<String, ForYouFold>? before,
      Map<String, ForYouFold> now,
    ) {
      _pruneUnfolded();
    });
    // D109 Q3: Delete lives on the scene / gallery page now; a deleted
    // item leaves the Feed and its index from here.
    ref.listen<EditEvent?>(editEventsProvider, (EditEvent? _, EditEvent? e) {
      if (e != null && e.type == EditEventType.deleted) _onItemsDeleted(e);
    });
    _source = source;
    _store = null;
    _sync = null;
    _pipeline = null;
    _instant = null;
    _inputs = null;
    _algo = FeedAlgorithmState.initial;
    _base = AffinityProfile.empty;
    _recorder = FeedInteractionRecorder();
    tracker = FeedEngagementTracker();
    _gen++; // never reused: page work of an older run is dropped
    _page = 0;
    _loading = false;
    _prefetch = null;
    _harvest.clear();
    if (source == null) return FeedViewState();
    final int run = _run;
    scheduleMicrotask(() => _start(run));
    return FeedViewState(phase: FeedPhase.starting);
  }

  bool _live(int run) => ref.mounted && run == _run;

  void _teardown() {
    // The run ends HERE, not at the next build (which may come later):
    // async work of this run must not touch the next one's state (L1).
    _run++;
    // D58.3: the Feed never builds; the background build is not tied to
    // this screen, so leaving it hands nothing over.
    _flushOnLeave();
    _spillToQueues();
    _saveTimer?.cancel();
    _loadTimer?.cancel();
    _pruneTimer?.cancel();
    _hydrateRetry?.cancel();
    _stateRetryTimer?.cancel();
  }

  // ------------------------------------------------------------ start

  Future<void> _start(int run) async {
    try {
      await _open(run);
    } catch (e) {
      if (!_live(run)) return;
      _inputs = null;
      state = state.copyWith(
        phase: FeedPhase.error,
        failure: UnknownFailure('The Feed could not be started', e),
      );
    }
  }

  Future<void> _open(int run) async {
    final FeedSource source = _source!;
    _clock = ref.read(feedClockProvider);
    final FeedIndexStore? store;
    try {
      store = await ref.read(feedIndexStoreProvider.future);
    } catch (e) {
      if (!_live(run)) return;
      state = state.copyWith(
        phase: FeedPhase.error,
        failure: UnknownFailure('The Feed index could not be opened', e),
      );
      return;
    }
    if (!_live(run) || store == null) return;
    // Unreachable in practice (R4): store and build follow the active
    // server; a mismatch means a rebuild (on the right store) is due.
    if (store.serverId != null && store.serverId != _queueServer) return;
    _store = store;
    _sync = FeedIndexSync(
      store: store,
      remote: source.indexRemote,
      clock: () => DateTime.fromMillisecondsSinceEpoch(_clock.nowMs()),
    );
    _pipeline = FeedPipeline(
      store: store,
      source: source,
      rank: ref.read(feedRankerProvider),
      clock: _clock,
      onMissing: _queuePrune,
    );
    FeedKeyValueStore? kv;
    try {
      kv = await ref.read(feedLocalStoreProvider.future);
    } catch (_) {
      kv = null;
    }
    if (!_live(run)) return;
    _instant = kv == null ? null : FeedInstantCache(kv, _clock);
    // A like written from another screen lands before the state is read.
    await ref.read(feedLikesProvider.notifier).idle;
    await ref.read(forYouStateWriterProvider).idle;
    if (!_live(run)) return;
    final String? saved = await _loadSavedState(store, run);
    if (!_live(run)) return;
    _algo = decodeState(saved);
    _savePolicy = FeedSavePolicy(clock: _clock);
    _stateLoaded = true;
    state = state.copyWith(
      settings: _algo.settings,
      liked: _algo.likedItems.toSet(),
      meh: _algo.mehItems.toSet(),
      hidden: _hiddenOf(_algo),
    );
    _syncLikes();
    // Actions queued while no Feed ran and the read failed (older than
    // anything below): applied on the stored state, or recorded for replay
    // when this load failed too.
    _applyQueuedFromElsewhere();
    final List<(FeedPost, bool)> pending = <(FeedPost, bool)>[..._pendingLikes];
    _pendingLikes.clear();
    for (final (FeedPost post, bool add) in pending) {
      likeFromElsewhere(post, add: add);
    }
    final List<(void Function(), ForYouStateEdit?)> edits =
        <(void Function(), ForYouStateEdit?)>[..._pendingSettings];
    _pendingSettings.clear();
    for (final (void Function(), ForYouStateEdit?) edit in edits) {
      edit.$1();
    }

    // Instant paint before the engine is ready (smart, no search/filters).
    bool painted = false;
    InstantCacheRecord? instant;
    if (_rankedUnconstrained) {
      instant = _instant?.read('smart', _algo.settings.filterMode.name, '');
      if (instant != null) painted = _paint(instant.pages);
    }

    // D58.3: the Feed never builds the index itself and shows no build
    // screen. It asks the shared background build (coalesced with any
    // running one; an update when the index is finished) and waits at
    // most one chunk ([feedFirstChunkWait]) for first rows; until the
    // index is complete its pages mix in the server's own order
    // ([_indexShare]).
    final FeedIndexBackground? bg = ref.read(feedIndexBackgroundProvider);
    if (bg != null) {
      unawaited(bg.request(FeedBuildTrigger.feedOpened));
      await bg.ready();
      if (!_live(run)) return;
    }
    await _startSession(store, run);
    if (!_live(run)) return;

    // After init the full signature must match the instant paint.
    if (painted && instant != null && instant.signature != _signature()) {
      _instant?.clear();
      painted = false;
      state = state.copyWith(items: const <FeedItem>[], fromCache: false);
    }
    if (!painted && _rankedUnconstrained) {
      final ColdCacheRecord? cold = _algo.coldCache;
      if (isColdCacheUsable(cold, _signature(), _clock.nowMs())) {
        final Set<String> shown = _algo.recentlyShown.toSet();
        painted = _paint(<List<FeedPost>>[
          for (final List<FeedPost> pg in cold!.pages)
            <FeedPost>[
              for (final FeedPost p in pg)
                if (!shown.contains(p.key)) p,
            ],
        ]);
      }
    }
    if (painted) {
      _page = 1;
      _algo = seedRecentlyShown(_algo, <String>[
        for (final FeedItem i in state.items) i.key,
      ]);
      final int? saved = jsonInt(_algo.extras[feedScrollKey]);
      state = state.copyWith(
        restoreIndex: saved != null && saved > 0 && saved < state.items.length
            ? saved
            : null,
      );
      unawaited(_hydrate(_gen, retry: true));
      _startPrefetch();
    } else {
      await _loadPage();
    }
    // Upkeep (incremental update, weekly verify, spec §8 step 7) runs in
    // the shared background build asked for above.
  }

  bool get _rankedUnconstrained =>
      FeedSort.parse(_algo.settings.sortValue).ranked && !state.constrained;

  /// Light cards of saved pages; false when nothing is left to show.
  bool _paint(List<List<FeedPost>> pages) {
    final Set<String> hidden = state.hidden;
    final NeverShowList never = NeverShowList.savedIn(_algo);
    final List<FeedItem> items = <FeedItem>[
      for (final List<FeedPost> pg in pages)
        for (final FeedPost p in pg)
          if (!hidden.contains(p.key) && !never.blocks(p)) FeedItem.light(p),
    ];
    if (items.isEmpty) return false;
    state = state.copyWith(
      phase: FeedPhase.ready,
      items: items,
      fromCache: true,
      exhausted: false,
    );
    return true;
  }

  /// Session start (spec §8): profile, precomputed lifts and coverage from
  /// the index, a new session seed, the blend with the learned overlay.
  Future<void> _startSession(FeedIndexStore store, int run) async {
    final int now = _clock.nowMs();
    final List<ProfileRow> rows = await store.profileRows();
    final FeedPrecomputedAggregate pre = await store.precomputed();
    final DbState db = await store.coverage(
      DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
    );
    if (!_live(run)) return; // L1: never onto the state of a newer run
    final FeedSessionStart start = startSession(
      savedState: _algo.toJson(),
      profileRows: rows,
      tagPlayRates: pre.tagPlayRates,
      basePlayRate: pre.basePlayRate,
      dbState: db,
      sessionSeed: generateSessionSeed(_random),
      nowMs: now,
    );
    _algo = start.state;
    _base = start.baseProfile;
    _inputs = FeedRankInputs(
      profile: start.blendedProfile,
      precomputed: start.precomputed,
      dbState: db,
    );
    if (ref.mounted) state = state.copyWith(dbState: db);
  }

  /// How much of the index the ranked pages may use (D58.3): 1 once it is
  /// complete, the built share while it fills, 0 below the threshold.
  double get _indexShare {
    if (!ref.mounted) return 1;
    return ref.read(feedIndexBackgroundProvider)?.progress.share ?? 1;
  }

  String _signature() {
    final FeedSettings s = _algo.settings;
    final FeedFilters f = state.filters;
    return computeSignature(
      s,
      sort: s.sortValue.isEmpty ? 'smart' : s.sortValue,
      filterMode: s.filterMode.name,
      sceneFilter: f.sceneInput,
      galleryFilter: f.galleryInput,
      search: f.trimmedSearch,
    );
  }

  static Set<String> _hiddenOf(FeedAlgorithmState s) {
    final Object? raw = s.extras[feedHiddenKey];
    return raw is List
        ? <String>{for (final Object? e in raw) ?e?.toString()}
        : <String>{};
  }

  // --------------------------------------------------------- hydrate

  /// Painted light cards replaced by fresh ones; items the server no
  /// longer returns dropped. Network failure keeps the light cards and
  /// retries once after 5 s (spec §11.4).
  Future<void> _hydrate(int gen, {required bool retry}) async {
    final FeedPipeline? pipeline = _pipeline;
    if (pipeline == null || !state.fromCache) return;
    state = state.copyWith(hydrating: true);
    final List<FeedItem> painted = state.items;
    final Result<List<List<FeedItem>>> r = await pipeline.hydrate(
      <List<FeedItem>>[painted],
    );
    if (r case Ok<List<List<FeedItem>>>(:final value) when ref.mounted) {
      await prepareFeedGalleriesOf(ref, value.expand((pg) => pg), _grid);
    }
    if (!ref.mounted || gen != _gen) return;
    switch (r) {
      case Ok<List<List<FeedItem>>>(:final List<List<FeedItem>> value):
        final Map<String, FeedItem> fresh = <String, FeedItem>{
          for (final List<FeedItem> pg in value)
            for (final FeedItem i in pg) i.key: i,
        };
        // Cards loaded after the paint stay as they are.
        final Set<String> paintedKeys = <String>{
          for (final FeedItem i in painted) i.key,
        };
        state = state.copyWith(
          items: <FeedItem>[
            for (final FeedItem i in state.items)
              if (!paintedKeys.contains(i.key))
                i
              else if (fresh[i.key] case final FeedItem f)
                f,
          ],
          fromCache: false,
          hydrating: false,
        );
        if (state.items.isEmpty) await _loadPage();
      case Err<List<List<FeedItem>>>():
        state = state.copyWith(hydrating: false);
        if (retry) {
          _hydrateRetry?.cancel();
          _hydrateRetry = Timer(const Duration(seconds: 5), () {
            if (ref.mounted && gen == _gen) {
              unawaited(_hydrate(gen, retry: false));
            }
          });
        }
    }
  }

  // ------------------------------------------------------------ pages

  /// Loads the next page (spec §13 steps 1-9).
  Future<void> loadMore() => _loadPage();

  Future<void> _loadPage() async {
    final FeedPipeline? pipeline = _pipeline;
    if (pipeline == null || _loading || state.exhausted) return;
    final FeedSort sort = state.sort;
    if (sort.ranked && _inputs == null) return;
    _loading = true;
    final int gen = _gen;
    final int page = _page;
    final bool first = state.items.isEmpty;
    state = state.copyWith(
      phase: first ? FeedPhase.loading : state.phase,
      loadingMore: !first,
      clearMoreFailure: true,
      clearFailure: first,
    );
    Result<FeedProducedPage> r;
    try {
      if (sort.ranked) {
        final ({int gen, int page, Future<Result<FeedProducedPage>> page_})?
        pre = _prefetch;
        _prefetch = null;
        r = pre != null && pre.gen == gen && pre.page == page
            ? await pre.page_
            : await _produce(page);
      } else {
        r = await _withGalleries(
          pipeline.sortedPage(
            sort: sort,
            mode: state.settings.filterMode,
            filters: state.filters,
            page: page,
            hidden: state.hidden,
          ),
        );
      }
    } catch (e) {
      r = Err<FeedProducedPage>(UnknownFailure('Feed page failed', e));
    }
    _loading = false;
    if (!ref.mounted || gen != _gen) return;
    switch (r) {
      case Err<FeedProducedPage>(:final Failure failure):
        state = first
            ? state.copyWith(
                phase: FeedPhase.error,
                failure: failure,
                loadingMore: false,
              )
            : state.copyWith(moreFailure: failure, loadingMore: false);
        return;
      case Ok<FeedProducedPage>(:final FeedProducedPage value):
        List<FeedItem> items = value.items;
        if (sort.ranked) {
          _algo = commitPage(_algo, value.shownIds);
          pipeline.pool.drain(value.shownIds);
          if (page == 0) {
            ref
                .read(forYouSessionProvider)
                .record(ForYouConsumer.feed, value.shownIds);
          }
          if (_harvest.length < 2 && items.isNotEmpty) _harvest.add(items);
          final FeedFilterMode mode = _algo.settings.filterMode;
          if (mode != FeedFilterMode.all) {
            final FeedItemType want = mode == FeedFilterMode.scenes
                ? FeedItemType.scene
                : FeedItemType.gallery;
            items = <FeedItem>[
              for (final FeedItem i in items)
                if (i.type == want) i,
            ];
          }
          _markChanged();
        }
        final Set<String> have = <String>{
          for (final FeedItem i in state.items) i.key,
        };
        items = <FeedItem>[
          for (final FeedItem i in items)
            if (!have.contains(i.key) && !state.hidden.contains(i.key)) i,
        ];
        if (value.items.isEmpty) {
          state = state.copyWith(
            exhausted: true,
            loadingMore: false,
            phase: state.items.isEmpty ? FeedPhase.empty : FeedPhase.ready,
          );
          _maybeHarvest();
          return;
        }
        _page++;
        // B2-4: keep a bounded window; the oldest cards leave the head
        // (the view anchors on the cards on screen, so nothing moves).
        List<FeedItem> next = <FeedItem>[...state.items, ...items];
        int dropped = 0;
        if (next.length > feedWindowItems) {
          dropped = next.length - feedWindowItems;
          next = next.sublist(dropped);
        }
        state = state.copyWith(
          items: next,
          droppedHead: state.droppedHead + dropped,
          phase: FeedPhase.ready,
          loadingMore: false,
        );
        if (sort.ranked) {
          _startPrefetch();
          if (page >= 1) _maybeHarvest();
          if (_indexShare >= 1 && pipeline.pool.needsRefill(_constraints())) {
            unawaited(
              pipeline
                  .fillPool(_algo, state.filters)
                  .then((_) => _maybeHarvest())
                  .catchError((Object _) {}),
            );
          }
        }
        // A short first page after filtering: keep going.
        if (items.isEmpty && !state.exhausted) unawaited(_loadPage());
    }
  }

  FeedConstraints _constraints() => FeedConstraints.fromSettings(
    _algo.settings,
    sceneFilter: state.filters.sceneInput,
    galleryFilter: state.filters.galleryInput,
    search: state.filters.trimmedSearch,
  );

  Future<Result<FeedProducedPage>> _produce(int page, {Set<String>? extra}) {
    // Shared "For you" engine (D36.3): other screens' top picks this
    // session are lowered; nothing changes until one showed a page.
    final ({Map<String, double> adjustments, Set<String> avoid}) hooks =
        forYouFeedHooks(ref.read(forYouSessionProvider));
    return _withGalleries(
      _pipeline!.produceRanked(
        state: _algo,
        inputs: _inputs!,
        filters: state.filters,
        page: page,
        extraExclusions: <String>{...state.hidden, ...?extra},
        scoreAdjustments: hooks.adjustments,
        avoidKeys: hooks.avoid,
        indexShare: _indexShare,
        favorites:
            ref.read(forYouFavoritesProvider).value ?? ForYouFavorites.none,
      ),
    );
  }

  /// [page] once its gallery cards are prepared (owner bug 2026-10-07).
  Future<Result<FeedProducedPage>> _withGalleries(
    Future<Result<FeedProducedPage>> page,
  ) => withPreparedGalleries(ref, page, () => _grid);

  int get _grid => state.settings.gridSize;

  /// One-ahead page (ranked only), excluding the cards on screen.
  void _startPrefetch() {
    if (!state.sort.ranked || _inputs == null || _pipeline == null) return;
    final int gen = _gen;
    final int page = _page;
    final Set<String> onScreen = <String>{
      for (final FeedItem i in state.items) i.key,
    };
    final Future<Result<FeedProducedPage>> f = _produce(page, extra: onScreen)
        .catchError(
          (Object e) =>
              Err<FeedProducedPage>(UnknownFailure('Prefetch failed', e)),
        );
    _prefetch = (gen: gen, page: page, page_: f);
  }

  // ------------------------------------------- "For you" settings (O-F22)

  @override
  ForYouSettingsSnapshot? get forYouSnapshot => _stateLoaded
      ? (
          settings: state.settings,
          hidden: state.hidden.length,
          dbState: state.dbState,
        )
      : null;

  @override
  bool get stateUnverified => _stateUnverified;

  @override
  void settingsFromElsewhere(Map<String, Object?> partial) =>
      _whenLoaded(() => applySettings(partial));

  @override
  void resetFromElsewhere() => _whenLoaded(
    () => resetAllPreferences(fromElsewhere: true),
    stateEdit: resetAll,
  );

  @override
  void unhideAllFromElsewhere() => _whenLoaded(
    () => unhideAll(fromElsewhere: true),
    stateEdit: feedUnhideAllEdit,
  );

  // --------------------------- More / Less, Never show (D76-D77)

  @override
  FeedAlgorithmState? get liveState => _stateLoaded ? _algo : null;

  @override
  void editFromElsewhere(ForYouStateEdit edit) =>
      _whenLoaded(() => applyStateEdit(edit), stateEdit: edit);

  void _whenLoaded(void Function() edit, {ForYouStateEdit? stateEdit}) {
    if (_stateLoaded) {
      edit();
    } else {
      _pendingSettings.add((edit, stateEdit));
    }
  }

  /// Verify feed index (forced deep verify, spec §15). Run by the
  /// background build (P2-3): single flight with it, under its lease, on
  /// its writer connection; while the index is still being built it only
  /// lets the build carry on.
  Future<Result<FeedVerifyResult>> verifyIndex() async {
    final FeedIndexBackground? bg = _sync == null
        ? null
        : ref.read(feedIndexBackgroundProvider);
    if (bg == null) return const Err(CancelledFailure());
    state = state.copyWith(verifying: true);
    final Result<FeedVerifyResult> r = await bg.verify();
    if (ref.mounted) state = state.copyWith(verifying: false);
    return r;
  }

  @override
  void likeFromElsewhere(FeedPost post, {required bool add}) {
    if (!_stateLoaded) {
      _pendingLikes.add((post, add));
      return;
    }
    if (state.liked.contains(post.key) == add) {
      _syncLikes();
      return;
    }
    _react(
      FeedItem(post: post),
      list: ReactionList.liked,
      add: add,
      strength: add
          ? InteractionSignals.likeStrength(
              post.type == FeedItemType.scene
                  ? tracker.watched(post.key)
                  : null,
            )
          : 0,
    );
  }

  // Controls, reactions, tracking, saving and prune:
  // feed_controller_actions.dart (B2-10).

  /// Card key -> post of [_postsFor], rebuilt only when the list changes
  /// (R08: a card leaving the screen is looked up in O(1), not O(N)).
  Map<String, FeedPost>? _posts;
  List<FeedItem>? _postsFor;

  /// [state] for the parts in `feed_controller_actions.dart`.
  FeedViewState get _now => state;
  void _emit(FeedViewState next) => state = next;

  /// [ref] for the parts in `feed_controller_actions.dart`.
  Ref get _ref => ref;
}

final NotifierProvider<FeedController, FeedViewState> feedControllerProvider =
    NotifierProvider<FeedController, FeedViewState>(FeedController.new);
