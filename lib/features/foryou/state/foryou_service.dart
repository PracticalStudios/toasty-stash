/// The shared "For you" run-time (D36.3): Home "For you" and Reels "For
/// you" pages ranked by the Feed engine from the Feed index (or, before
/// the index is built, from the server's own random order), with the
/// shared likes, the server's play history and the session
/// de-duplication.
///
/// D58.3: the index builds in the background from connect on; while it
/// fills, pages mix in its built share (from [feedIndexMinItems] rows); Home
/// is a plain pick then (D195). After it completes: the full index.
///
/// Per page: C ≤ 384 candidates (index) or a pool of ≤ 240 server cards
/// (no index yet), ranked O(C × F + K × C) off the UI isolate (K = page
/// size, 20), then one display read per kind for the winners. Per
/// session start: one history read of 100 played scenes, the saved Feed
/// state and the index aggregates. Memory O(C + shown keys ≤ 1000 per
/// screen + cached cards ≤ 500).
library;

import 'dart:async';
import 'dart:collection';
import 'dart:convert' show jsonEncode;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../feed/data/feed_source.dart';
import '../../feed/domain/feed_items.dart';
import '../../feed/engine/feed_engine.dart';
import '../../feed/index/feed_index_store.dart';
import '../../feed/state/feed_controller.dart' show feedHiddenKey;
import '../../feed/state/feed_likes.dart';
import '../../feed/state/feed_pipeline.dart';
import '../../feed/state/feed_providers.dart';
import '../../feed/index/feed_index_lease.dart';
import '../../feed/work/feed_background_build.dart';
import '../../feed/work/feed_background_provider.dart';
import '../engine/foryou_engine.dart';
import 'foryou_feedback.dart';
import 'foryou_plain_pick.dart';
import 'foryou_run.dart';
import 'foryou_scope.dart';
import 'foryou_session_provider.dart';
import 'foryou_settings.dart';

part 'foryou_service_display.dart';
part 'foryou_service_inputs.dart';
part 'foryou_service_pool.dart';

/// Pages of the shared engine for one screen.
abstract interface class ForYouService {
  /// The next [pageSize] items for [consumer]; [restart] starts its list
  /// over (new order, profile and history read again — except for the
  /// player, whose Up next restarts per opened scene and reuses the
  /// session's inputs). An empty list means the list is exhausted.
  Future<Result<List<FeedItem>>> next(
    ForYouConsumer consumer, {
    required int pageSize,
    bool restart = false,
  });
}

/// A [ForYouService] that can rank towards a scene: [next] with
/// [related] nudging the order (the player's Up next, D45.5).
abstract interface class ForYouRelatedService implements ForYouService {
  Future<Result<List<FeedItem>>> nextRelated(
    ForYouConsumer consumer, {
    required int pageSize,
    bool restart = false,
    ForYouRelated? related,
  });
}

class EngineForYouService implements ForYouRelatedService, ForYouScopedService {
  EngineForYouService({
    required this.source,
    required this.store,
    required this.rank,
    required this.clock,
    required this.likes,
    required this.session,
    ForYouSettingsChange Function()? settingsChange,
    math.Random? random,
    this.indexProgress,
    this.homePlain,
    this.onRefresh,
    this.favorites,
    this.stateRevision,
  }) : _random = random ?? math.Random(),
       _change = settingsChange;

  /// The user's favorites (read once per session start; null: none).
  final Future<ForYouFavorites> Function()? favorites;

  /// Bumped by a More / Less / Never show edit and by a saved like or
  /// unlike (D231): the next page reads the saved state again (no list
  /// restarts, pages already handed out stay as they are).
  final int Function()? stateRevision;
  int _seenState = 0;

  /// How much of the index is built (D58.3); null: not known.
  final FeedIndexProgress? Function()? indexProgress;

  /// D195: whether a Home page is a plain pick (`foryou_plain_pick.dart`).
  final bool Function(bool indexed)? homePlain;

  /// A screen restarted its list (pull to refresh, a new session): the
  /// background build refreshes too (coalesced).
  final void Function()? onRefresh;

  final FeedSource source;

  /// The active server's Feed index (null or throwing: not available).
  final Future<FeedIndexStore?> Function() store;
  final FeedRanker rank;
  final FeedClock clock;
  final Set<String> Function() likes;
  final ForYouSession session;
  final math.Random _random;

  /// The latest "For you" settings edit (O-F22). A new one drops the
  /// session inputs, so the next page reads the saved state again, and
  /// its values rank that page even if the save is still on its way.
  final ForYouSettingsChange Function()? _change;
  int _seenRevision = 0;

  /// The settings revision each run last handled. One edit makes every live
  /// list (the For you chip and each For you row) ask for a restart; each
  /// of them is the re-rank of R81, not only the first one to arrive.
  final Map<String, int> _runRevisions = <String, int>{};

  /// Keys remembered per screen so later pages do not repeat.
  static const int shownCap = 1000;

  /// Cards kept for display (least recently used dropped first).
  static const int cardCacheCap = 500;

  /// Server cards read per kind per page without the index.
  static const int serverScenePage = 120;
  static const int serverGalleryPage = 40;

  /// Runs of Home rows sorted by For you kept at once (a row has its own
  /// run, so a parked row keeps its pool, shown set and page). Larger than
  /// any usual front page; past it the least recently USED run goes, and
  /// its row, asked again, starts a new draw.
  static const int rowRunsKept = 32;

  /// Pool size under which the no-index path reads another server page.
  static const int poolLow = 60;

  /// A Home row sorted by For you: the window ranked is read as this many
  /// parallel server pages of [serverScenePage] (up to 240 matches).
  static const int rowWindowReads = 2;

  /// A Home row sorted by For you: further reads in one ask while the pool
  /// is still empty (so at most 1 + this, the first being the window).
  static const int rowEmptyRefills = 2;

  Future<_Inputs>? _inputs;

  /// The loaded inputs rank from a finished index.
  bool _inputsIndexed = false;
  final Map<String, ForYouRun> _runs = <String, ForYouRun>{};
  final LinkedHashMap<String, FeedItem> _cards =
      LinkedHashMap<String, FeedItem>();

  /// The read each cached card came from (higher = a read that started
  /// later); a card from an older read never replaces a newer copy.
  final Map<String, int> _cardTicket = <String, int>{};

  /// The highest stamp ever dropped from [_cardTicket]: a copy from a read at
  /// or below it gets no stamp, and replaces a cached copy only when that
  /// copy's own ticket ([_cacheTicket]) is older.
  int _ticketFloor = 0;

  /// The ticket of the copy each cached card holds (only keys in [_cards] or
  /// [_rowCards], so at most two card caches of ints): lets the floor compare
  /// an incoming copy with a cached card whose stamp was dropped.
  final Map<String, int> _cacheTicket = <String, int>{};
  int _readTicket = 0;

  /// Number of entries in [_cacheTicket] (test-only, to pin its bound).
  @visibleForTesting
  int get cacheTicketCountForTest => _cacheTicket.length;

  /// Cards read by Home row windows (own cap, apart from [_cards]).
  final LinkedHashMap<String, FeedItem> _rowCards =
      LinkedHashMap<String, FeedItem>();

  /// A page that takes longer (index open, history read, ranking and
  /// display read together) is reported as failed; Retry asks again.
  static const Duration pageTimeout = Duration(seconds: 30);
  @override
  Future<Result<List<FeedItem>>> next(
    ForYouConsumer consumer, {
    required int pageSize,
    bool restart = false,
  }) => nextRelated(consumer, pageSize: pageSize, restart: restart);
  @override
  Future<Result<List<FeedItem>>> nextRelated(
    ForYouConsumer consumer, {
    required int pageSize,
    bool restart = false,
    ForYouRelated? related,
  }) => _timed(
    (active) => _next(
      consumer,
      active,
      pageSize: pageSize,
      restart: restart,
      related: related,
    ),
  );
  @override
  Future<Result<List<FeedItem>>> nextScoped(
    ForYouConsumer consumer, {
    required int pageSize,
    required ForYouScope scope,
    bool restart = false,
  }) => _timed(
    (active) => _next(
      consumer,
      active,
      pageSize: pageSize,
      restart: restart,
      scope: scope,
    ),
  );

  /// A run is the consumer's; a Home row has its own run per row (its
  /// scope), so switching chips never replaces another row's paging.
  static String _runKeyOf(ForYouConsumer consumer, ForYouScope scope) =>
      consumer == ForYouConsumer.homeRow
      ? 'homeRow:${jsonEncode(<Object?>[scope.rowKey, scope.kind?.name, scope.q, scope.sceneFilter, scope.galleryFilter])}'
      : consumer.name;

  void _trimRowRuns() {
    final List<String> keys = <String>[
      for (final String k in _runs.keys)
        if (k.startsWith('homeRow:')) k,
    ];
    for (int i = 0; i < keys.length - rowRunsKept; i++) {
      _runs.remove(keys[i]);
      _runRevisions.remove(keys[i]);
    }
  }

  Future<Result<List<FeedItem>>> _timed(ForYouPageLoad<List<FeedItem>> load) =>
      forYouTimed(load, () => _inputs = null);
  Future<Result<List<FeedItem>>> _next(
    ForYouConsumer consumer,
    bool Function() active, {
    required int pageSize,
    bool restart = false,
    ForYouRelated? related,
    ForYouScope scope = ForYouScope.none,
  }) async {
    final String runKey = _runKeyOf(consumer, scope);
    ForYouRun? run = _runs[runKey];
    final bool hadRun = run != null;
    if (run != null && consumer == ForYouConsumer.homeRow) {
      _runs.remove(runKey); // last use goes last
      _runs[runKey] = run;
    }
    final ForYouSettingsChange? change = _change?.call();
    // A "For you" settings edit (a style switch, D85.8) restarts the list
    // to re-rank it (R81): the saved state is read again, the rest of the
    // session start is kept and no index update is asked for.
    final bool newEdit = change != null && change.revision != _seenRevision;
    final bool rerank =
        change != null &&
        change.revision !=
            (_runRevisions[runKey] ?? (hadRun ? 0 : _seenRevision));
    if (change != null) _runRevisions[runKey] = change.revision;
    if (restart || run == null || run.scope != scope) {
      run = ForYouRun(generateSessionSeed(_random), scope);
      _runs.remove(runKey);
      _runs[runKey] = run;
      if (consumer == ForYouConsumer.homeRow) _trimRowRuns();
      // The player (and the Feed pager) restarts for every opened scene:
      // a new order, but the session's profile, history and cards stay.
      // A Home row's FIRST run reuses the session the For you chip
      // started: only a refresh of a run that existed reads the inputs
      // again.
      if (restart &&
          !consumer.inPlayer &&
          !rerank &&
          (consumer != ForYouConsumer.homeRow || hadRun)) {
        _inputs = null;
        _cards.clear();
        _rowCards.clear();
        _cardTicket.clear();
        _cacheTicket.clear();
        _ticketFloor = 0;
        onRefresh?.call();
      }
    }
    if (forYouIndexLanded(_inputsIndexed, indexProgress?.call())) {
      _inputs = null;
    }
    final ForYouRun r = run;
    if (newEdit) {
      _seenRevision = change.revision;
      _restate();
    }
    final int? edits = stateRevision?.call();
    if (edits != null && edits != _seenState) {
      _seenState = edits;
      _restate();
    }
    try {
      _Inputs inputs = await (_inputs ??= _load());
      if (inputs.aggregatesPending && await _aggregatesLanded(inputs)) {
        _restate();
        inputs = await _inputs!;
      }
      final FeedSettings saved = change?.settings ?? inputs.state.settings;
      // A Home row sorted by For you ranks one kind with Home's settings.
      final FeedSettings settings =
          consumer == ForYouConsumer.homeRow && r.scope.kind != null
          ? forYouHomeRowSettings(saved, r.scope.kind!)
          : saved;
      r.plain = forYouPlainPick(consumer, homePlain, inputs.store != null);
      // Never show (D76.3): blocked candidates are dropped; a draw that
      // was all blocked is remembered and drawn again (at most 3 times).
      List<FeedPost> candidates = const <FeedPost>[];
      for (int tries = 0; tries < 3 && candidates.isEmpty; tries++) {
        final Result<List<FeedPost>> c = await _candidates(
          consumer,
          inputs,
          r,
          settings,
        );
        if (c case Err<List<FeedPost>>(:final Failure failure)) {
          return Err<List<FeedItem>>(failure);
        }
        final List<FeedPost> all = c.valueOrNull!;
        if (all.isEmpty) return const Ok<List<FeedItem>>(<FeedItem>[]);
        candidates = inputs.never?.filter(all) ?? all;
        if (candidates.isEmpty) {
          r.remember(all.map((FeedPost p) => p.key));
          final Set<String> gone = <String>{
            for (final FeedPost p in all) p.key,
          };
          r.pool.removeWhere((FeedPost p) => gone.contains(p.key));
        }
      }
      if (candidates.isEmpty) return const Ok<List<FeedItem>>(<FeedItem>[]);
      final List<FeedPost> winners = r.plain
          ? forYouPlainPage(candidates, pageSize)
          : await rank(
              forYouRankRequest(
                consumer: consumer,
                candidates: candidates,
                profile: inputs.profile,
                dbState: inputs.dbState ?? forYouCoverage(candidates, 'server'),
                precomputed: inputs.precomputed,
                feedSettings: settings,
                feedInteractions: inputs.state.feedInteractions,
                mehItems: inputs.state.mehItems,
                seed: _random.nextInt(1 << 31),
                nowMs: clock.nowMs(),
                pageSize: pageSize,
                likes: likes(),
                history: inputs.history,
                // A row of one filter is no screen of its own: no other
                // screen's top picks are pushed down in it.
                others: consumer == ForYouConsumer.homeRow
                    ? const <String>{}
                    : session.othersOf(consumer),
                related: related,
                favorites: inputs.favorites,
              ),
            );
      final Result<List<FeedItem>> shown = await _display(
        winners,
        row: consumer == ForYouConsumer.homeRow,
      );
      if (shown case Ok<List<FeedItem>>(:final List<FeedItem> value)) {
        if (!active() || !identical(_runs[runKey], r)) return shown;
        final bool first = r.page == 0;
        r.page++;
        r.remember(winners.map((FeedPost p) => p.key));
        final Set<String> won = <String>{
          for (final FeedPost p in winners) p.key,
        };
        r.pool.removeWhere((FeedPost p) => won.contains(p.key));
        // Up next and the Feed pager are not screens of their own: their
        // picks do not push other screens' picks down.
        // A Home row sorted by For you records none either.
        if (first && !consumer.inPlayer && consumer != ForYouConsumer.homeRow) {
          session.record(consumer, value.map((FeedItem i) => i.key));
        }
      }
      return shown;
    } catch (e) {
      // A failed session start is read again next time.
      _inputs = null;
      return Err<List<FeedItem>>(UnknownFailure('For you failed', e));
    }
  }
}

/// The active server's shared engine; null without a server.
final Provider<ForYouService?> forYouServiceProvider = Provider<ForYouService?>(
  (Ref ref) {
    final FeedSource? source = ref.watch(feedSourceProvider);
    if (source == null) return null;
    return EngineForYouService(
      source: source,
      store: () => ref.read(feedIndexStoreProvider.future),
      rank: ref.read(feedRankerProvider),
      clock: ref.read(feedClockProvider),
      likes: () => ref.read(feedLikesProvider),
      session: ref.watch(forYouSessionProvider),
      settingsChange: () => ref.read(forYouSettingsChangesProvider),
      stateRevision: () =>
          ref.mounted ? ref.read(forYouStateRevisionProvider) : 0,
      favorites: () => ref.read(forYouFavoritesProvider.future),
      indexProgress: () =>
          ref.mounted ? ref.read(feedIndexBackgroundProvider)?.progress : null,
      homePlain: forYouHomePlainHook(ref),
      onRefresh: () {
        if (!ref.mounted) return;
        final FeedIndexBackground? bg = ref.read(feedIndexBackgroundProvider);
        // D129: within the 2-min cooldown; a pull forces one (Home).
        if (bg != null) unawaited(bg.request(FeedBuildTrigger.listRestarted));
      },
    );
  },
);
