import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show KeepAliveLink;

import '../../../app/session/session_providers.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/domain/saved_filter.dart';
import '../../browse/domain/sort.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../../browse/state/sort_memory.dart';
import '../data/home_source.dart';
import '../domain/home_rows.dart';
import 'home_random_seeds.dart';

enum HomePhase { loading, ready, error }

/// What the Home page shows: the stored rows, the saved filters they may
/// name, and the rows resolved into Browse queries. Immutable.
class HomeState {
  const HomeState({
    this.phase = HomePhase.loading,
    this.content = const <Map<String, dynamic>>[],
    this.savedFilters = const <SavedFilter>[],
    this.rows = const <HomeRowSpec>[],
    this.failure,
    this.saving = false,
  });

  final HomePhase phase;

  /// `frontPageContent` as stored (unknown row types kept).
  final List<Map<String, dynamic>> content;
  final List<SavedFilter> savedFilters;

  /// Rows that can be listed, in order.
  final List<HomeRowSpec> rows;

  /// Why the first load failed ([HomePhase.error]).
  final Failure? failure;

  /// The row editor's save is running.
  final bool saving;

  HomeState copyWith({
    HomePhase? phase,
    List<Map<String, dynamic>>? content,
    List<SavedFilter>? savedFilters,
    List<HomeRowSpec>? rows,
    Failure? failure,
    bool clearFailure = false,
    bool? saving,
  }) => HomeState(
    phase: phase ?? this.phase,
    content: content ?? this.content,
    savedFilters: savedFilters ?? this.savedFilters,
    rows: rows ?? this.rows,
    failure: clearFailure ? null : (failure ?? this.failure),
    saving: saving ?? this.saving,
  );
}

/// Loads the Home rows (UI configuration + saved filters, two reads) and
/// saves the row editor's result. One per session.
class HomeController extends Notifier<HomeState> {
  int _generation = 0;

  /// Picks forgotten by the last editor deletes (content key to chip kind and
  /// pick), so the editor's Undo can put them back with the rows.
  ///
  /// A null pick: the delete came before the stored read, so the pick (if
  /// any) was not known; Undo asks the memory to take the forget back.
  final Map<String, (BrowseKind, SortSpec?)> _prunedPicks =
      <String, (BrowseKind, SortSpec?)>{};

  HomeSource? get _source => ref.read(homeSourceProvider);

  @override
  HomeState build() {
    ref.watch(homeSourceProvider);
    _generation++;
    _prunedPicks.clear();
    // CAP-2: rows that failed while the server was unreachable load again
    // as soon as any request reaches it (e.g. the For you list's Retry),
    // so no stale "Retry" chip is left in the chip bar.
    ref.listen<ConnectivityState>(connectivityProvider, (
      ConnectivityState? before,
      ConnectivityState now,
    ) {
      if (now == ConnectivityState.online &&
          before != ConnectivityState.online &&
          state.phase == HomePhase.error) {
        unawaited(load());
      }
    });
    scheduleMicrotask(load);
    return const HomeState();
  }

  /// Reads the rows. With rows already shown (pull to refresh) a failure
  /// keeps them and is returned for a message; the first load's failure
  /// becomes the error state.
  Future<Failure?> load() async {
    final HomeSource? src = _source;
    if (src == null) return null;
    if (state.phase == HomePhase.error) {
      state = const HomeState();
    }
    final int gen = _generation;
    final (Result<Map<String, dynamic>> ui, Result<List<SavedFilter>> saved) =
        await (src.readUi(), src.savedFilters()).wait;
    if (!ref.mounted || gen != _generation) return null;
    final Failure? failure = ui.failureOrNull;
    if (failure != null) {
      if (state.phase != HomePhase.ready) {
        state = state.copyWith(phase: HomePhase.error, failure: failure);
      }
      return failure;
    }
    // Without the saved filters only saved-filter rows are missing; the
    // built-in rows still show.
    final List<SavedFilter> filters = saved.valueOrNull ?? state.savedFilters;
    _apply(frontPageContentOf(ui.valueOrNull!), filters);
    // Picks of rows that no longer exist go (only when the saved filters were
    // read too, so a saved-filter row is not mistaken for a deleted one).
    if (saved.failureOrNull == null) unawaited(_pruneChipPicks());
    return saved.failureOrNull;
  }

  Future<void> _pruneChipPicks() async {
    final int gen = _generation;
    final SortMemoryController memory = ref.read(sortMemoryProvider.notifier);
    await memory.ready();
    if (!ref.mounted || gen != _generation) return;
    memory.pruneHomeChips(<String>{
      for (final HomeRowSpec r in state.rows) r.contentKey,
    });
  }

  void _apply(List<Map<String, dynamic>> content, List<SavedFilter> filters) {
    final List<HomeRowSpec> fresh = resolveHomeRows(content, filters);
    // A row whose query did not change keeps its spec, so its shelf keeps
    // its items and scroll position (random rows keep their seed).
    final Map<String, HomeRowSpec> old = <String, HomeRowSpec>{
      for (final HomeRowSpec r in state.rows) _stableKey(r): r,
    };
    final List<HomeRowSpec> rows = <HomeRowSpec>[
      for (final HomeRowSpec r in fresh)
        switch (old[_stableKey(r)]) {
          final HomeRowSpec kept when kept.index == r.index => kept,
          _ => r,
        },
    ];
    state = state.copyWith(
      phase: HomePhase.ready,
      content: content,
      savedFilters: filters,
      rows: rows,
      clearFailure: true,
    );
  }

  /// A row's identity without its random seed.
  static String _stableKey(HomeRowSpec r) {
    final BrowseQuery q = r.query;
    final String seedless = q.sort.isRandom ? 'random' : q.sort.sortKey;
    return '${r.index}|${r.kind.segment}|$seedless|${q.sort.direction.wire}|'
        '${q.q}|${q.filter.toSavedJson()}|${q.savedFilterId}';
  }

  /// Saves [content] as the rows (row editor, and its Undo). Returns the
  /// rows stored before, for Undo, or the failure (offline: blocked). With
  /// [restorePicks] (the Undo of a save) the picks that save took with the
  /// deleted rows come back with them.
  Future<Result<List<Map<String, dynamic>>>> save(
    List<Map<String, dynamic>> content, {
    bool restorePicks = false,
  }) async {
    final HomeSource? src = _source;
    if (src == null) return const Err(CancelledFailure());
    final List<Map<String, dynamic>> before = state.content;
    final int gen = _generation;
    state = state.copyWith(saving: true);
    final Result<List<Map<String, dynamic>>> r = await src.saveRows(content);
    if (!ref.mounted) return r;
    // A server switch meanwhile: the answer belongs to the old server.
    if (gen != _generation) return r;
    state = state.copyWith(saving: false);
    switch (r) {
      case Ok<List<Map<String, dynamic>>>(:final value):
        final SortMemoryController memory = ref.read(
          sortMemoryProvider.notifier,
        );
        final Map<String, HomeRowSpec> was = <String, HomeRowSpec>{
          for (final HomeRowSpec r in state.rows) r.contentKey: r,
        };
        final Set<String> now = <String>{
          for (final HomeRowSpec r in resolveHomeRows(
            value,
            state.savedFilters,
          ))
            r.contentKey,
        };
        // Undo of an earlier delete: the picks it took come back first, so
        // the restored rows start in their picked order.
        if (restorePicks) {
          for (final String k in now) {
            final (BrowseKind, SortSpec?)? kept = _prunedPicks[k];
            if (kept == null) continue;
            final SortSpec? pick = kept.$2;
            if (pick != null) {
              memory.rememberHomeChip(kept.$1, k, pick);
            } else {
              memory.unforgetHomeChip(kept.$1, k);
            }
          }
        }
        _prunedPicks.clear();
        _apply(value, state.savedFilters);
        // A row removed in the editor takes its sort pick with it (kept for
        // Undo). Its own list does not reload: the row is gone by now.
        for (final String k in was.keys.where((String k) => !now.contains(k))) {
          final SortSpec? pick = memory.state.homeChips[k];
          _prunedPicks[k] = (was[k]!.kind, pick);
          memory.forgetHomeChip(k);
        }
        return Ok<List<Map<String, dynamic>>>(before);
      case Err<List<Map<String, dynamic>>>():
        return r;
    }
  }
}

final NotifierProvider<HomeController, HomeState> homeControllerProvider =
    NotifierProvider<HomeController, HomeState>(HomeController.new);

/// Chip id of "For you" (the first chip, selected by default).
const String homeForYouChip = 'foryou';

/// Chip id of [row].
String homeRowChipId(HomeRowSpec row) => 'row-${row.index}';

/// The selected Home chip (D34, D36.2): "For you" unless the user picked
/// a row. The Home view restores it after a restart.
class HomeSelectedChip extends Notifier<String> {
  @override
  String build() {
    ref.watch(homeSourceProvider);
    return homeForYouChip;
  }

  void select(String id) {
    if (id != state) state = id;
  }
}

final NotifierProvider<HomeSelectedChip, String> homeSelectedChipProvider =
    NotifierProvider<HomeSelectedChip, String>(HomeSelectedChip.new);

/// The first [homeRowWindow] items of a row and its total. Kept while the
/// app is open, for as long as the row is one of Home's rows (one first page
/// per chip, so the number of chips bounds it); pull to refresh drops all.
/// A page older than [homeRowQuietRereadAfter] shows at once and is read
/// again quietly by the row's list.
final homeRowProvider = FutureProvider.autoDispose
    .family<Result<BrowsePage>, HomeRowSpec>((Ref ref, HomeRowSpec spec) async {
      final Map<HomeRowSpec, DateTime> stamps = ref.read(homeRowReadAtProvider);
      final Map<HomeRowSpec, String> orders = ref.read(homeRowOrderProvider);
      // A page the row's own list read just now is taken instead of a read.
      final HomeRowHanded? handed = ref
          .read(homeRowHandedProvider)
          .remove(spec);
      ref.onDispose(() {
        stamps.remove(spec);
        orders.remove(spec);
      });
      final KeepAliveLink link = ref.keepAlive();
      // A removed or changed row gives its page up.
      ref.listen<bool>(
        homeControllerProvider.select(
          (HomeState s) => s.phase != HomePhase.ready || s.rows.contains(spec),
        ),
        (bool? _, bool listed) {
          if (!listed) link.close();
        },
      );
      final BrowseSource? src = ref.watch(browseSourceProvider);
      if (src == null) return const Err<BrowsePage>(CancelledFailure());
      if (handed != null) {
        orders[spec] = handed.order;
        stamps[spec] = handed.at;
        return Ok<BrowsePage>(handed.page);
      }
      final BrowseQuery q = homeRowWantedQuery(ref, spec) ?? spec.query;
      orders[spec] = homeRowOrderOf(q);
      final Map<String, dynamic> filter = q.filter.toGraphQL().input;
      final Result<BrowsePage> page = await src.list(
        spec.kind,
        page: 1,
        perPage: homeRowWindow,
        sort: q.sort.sortKey,
        direction: q.sort.direction.wire,
        q: q.trimmedQ,
        filter: filter.isEmpty ? null : filter,
      );
      if (ref.mounted) stamps[spec] = DateTime.now();
      return page;
    });

/// A first page handed to [homeRowProvider] by the row's own list.
typedef HomeRowHanded = ({BrowsePage page, String order, DateTime at});

/// Pages on their way into [homeRowProvider] (taken at once).
final Provider<Map<HomeRowSpec, HomeRowHanded>> homeRowHandedProvider =
    Provider<Map<HomeRowSpec, HomeRowHanded>>(
      (Ref ref) => <HomeRowSpec, HomeRowHanded>{},
    );

/// Rows whose own list is reading its first page now (reads in flight per
/// row). Asked without touching the lists themselves.
final Provider<Map<HomeRowSpec, int>> homeRowReadingProvider =
    Provider<Map<HomeRowSpec, int>>((Ref ref) => <HomeRowSpec, int>{});

/// The order each [homeRowProvider] page was read in ([homeRowOrderOf]).
final Provider<Map<HomeRowSpec, String>> homeRowOrderProvider =
    Provider<Map<HomeRowSpec, String>>((Ref ref) => <HomeRowSpec, String>{});

/// What makes two reads of one row the same list: the sort sent (with a
/// random sort's seed) and its direction.
String homeRowOrderOf(BrowseQuery q) =>
    '${q.sort.sortKey}|${q.sort.direction.wire}';

/// The query a row's list starts with now: the chip's picked sort, else the
/// row's own; a random sort takes the list's newest seed. A picked Random
/// with no seed yet draws one and records it, so the list shows the same
/// order. A stored seed is never replayed. Null: sorted by For you.
BrowseQuery? homeRowWantedQuery(Ref ref, HomeRowSpec spec) {
  final SortSpec? pick = ref
      .read(sortMemoryProvider)
      .homeChips[spec.contentKey];
  final Map<String, int> seeds = ref.read(homeRowSeedsProvider);
  final String seedKey = '${spec.index}|${spec.key}';
  final int? kept = seeds[seedKey];
  final SortSpec own = spec.query.sort;
  if (pick == null) {
    if (own.key == forYouSortKey) return null;
    if (kept == null || !own.isRandom) return spec.query;
    return spec.query.copyWith(
      sort: SortSpec(own.key, own.direction, randomSeed: kept),
    );
  }
  if (pick.key == forYouSortKey) return null;
  if (!pick.isRandom) return spec.query.copyWith(sort: pick);
  final int seed = kept ?? math.Random().nextInt(SortSpec.randomSeedLimit);
  seeds[seedKey] = seed;
  return spec.query.copyWith(
    sort: SortSpec(pick.key, pick.direction, randomSeed: seed),
  );
}

/// When each [homeRowProvider] page was read (dropped with the page).
final Provider<Map<HomeRowSpec, DateTime>> homeRowReadAtProvider =
    Provider<Map<HomeRowSpec, DateTime>>(
      (Ref ref) => <HomeRowSpec, DateTime>{},
    );

/// A prefetched page older than this is shown at once and read again
/// quietly when its chip is first pressed.
const Duration homeRowQuietRereadAfter = Duration(seconds: 20);
