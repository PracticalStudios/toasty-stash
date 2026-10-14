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
import 'dart:math' as math;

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

  /// Keys remembered per screen so later pages do not repeat.
  static const int shownCap = 1000;

  /// Cards kept for display (least recently used dropped first).
  static const int cardCacheCap = 500;

  /// Server cards read per kind per page without the index.
  static const int serverScenePage = 120;
  static const int serverGalleryPage = 40;

  /// Pool size under which the no-index path reads another server page.
  static const int poolLow = 60;

  Future<_Inputs>? _inputs;

  /// The loaded inputs rank from a finished index.
  bool _inputsIndexed = false;
  final Map<ForYouConsumer, ForYouRun> _runs = <ForYouConsumer, ForYouRun>{};
  final LinkedHashMap<String, FeedItem> _cards =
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
    ForYouRun? run = _runs[consumer];
    final ForYouSettingsChange? change = _change?.call();
    // A "For you" settings edit (a style switch, D85.8) restarts the list
    // to re-rank it (R81): the saved state is read again, the rest of the
    // session start is kept and no index update is asked for.
    final bool rerank = change != null && change.revision != _seenRevision;
    if (restart || run == null || run.scope != scope) {
      run = ForYouRun(generateSessionSeed(_random), scope);
      _runs[consumer] = run;
      // The player (and the Feed pager) restarts for every opened scene:
      // a new order, but the session's profile, history and cards stay.
      if (restart && !consumer.inPlayer && !rerank) {
        _inputs = null;
        _cards.clear();
        onRefresh?.call();
      }
    }
    if (forYouIndexLanded(_inputsIndexed, indexProgress?.call())) {
      _inputs = null;
    }
    final ForYouRun r = run;
    if (rerank) {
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
      final FeedSettings settings = change?.settings ?? inputs.state.settings;
      r.plain = forYouPlainPick(consumer, homePlain, inputs.store != null);
      // Never show (D76.3): blocked candidates are dropped; a draw that
      // was all blocked is remembered and drawn again (at most 3 times).
      List<FeedPost> candidates = const <FeedPost>[];
      for (int tries = 0; tries < 3 && candidates.isEmpty; tries++) {
        final Result<List<FeedPost>> c =
            await _candidates(consumer, inputs, r, settings);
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
                others: session.othersOf(consumer),
                related: related,
                favorites: inputs.favorites,
              ),
            );
      final Result<List<FeedItem>> shown = await _display(winners);
      if (shown case Ok<List<FeedItem>>(:final List<FeedItem> value)) {
        if (!active() || !identical(_runs[consumer], r)) return shown;
        final bool first = r.page == 0;
        r.page++;
        r.remember(winners.map((FeedPost p) => p.key));
        final Set<String> won = <String>{
          for (final FeedPost p in winners) p.key,
        };
        r.pool.removeWhere((FeedPost p) => won.contains(p.key));
        // Up next and the Feed pager are not screens of their own: their
        // picks do not push other screens' picks down.
        if (first && !consumer.inPlayer) {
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
