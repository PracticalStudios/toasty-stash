import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/domain/saved_filter.dart';
import '../../browse/state/browse_query.dart';
import '../data/home_source.dart';
import '../domain/home_rows.dart';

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

  HomeSource? get _source => ref.read(homeSourceProvider);

  @override
  HomeState build() {
    ref.watch(homeSourceProvider);
    _generation++;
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
    if (state.phase == HomePhase.error) state = const HomeState();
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
    return saved.failureOrNull;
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

  /// Pull to refresh: the rows and every shelf are read again.
  Future<Failure?> refresh() async {
    final Failure? f = await load();
    ref.invalidate(homeRowProvider);
    await Future.wait(<Future<Result<BrowsePage>>>[
      for (final HomeRowSpec r in state.rows)
        ref.read(homeRowProvider(r).future),
    ]);
    return f;
  }

  /// Saves [content] as the rows (row editor, and its Undo). Returns the
  /// rows stored before, for Undo, or the failure (offline: blocked).
  Future<Result<List<Map<String, dynamic>>>> save(
    List<Map<String, dynamic>> content,
  ) async {
    final HomeSource? src = _source;
    if (src == null) return const Err(CancelledFailure());
    final List<Map<String, dynamic>> before = state.content;
    state = state.copyWith(saving: true);
    final Result<List<Map<String, dynamic>>> r = await src.saveRows(content);
    if (!ref.mounted) return r;
    state = state.copyWith(saving: false);
    switch (r) {
      case Ok<List<Map<String, dynamic>>>(:final value):
        _apply(value, state.savedFilters);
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

/// How long a row's first page stays cached after its shelf leaves the
/// screen.
const Duration homeRowKeepAlive = Duration(minutes: 5);

/// The first [homeRowWindow] items of a row and its total. Kept for
/// [homeRowKeepAlive] after the last listener leaves, so scrolling a shelf
/// off and back does not read it again.
final homeRowProvider = FutureProvider.autoDispose
    .family<Result<BrowsePage>, HomeRowSpec>((Ref ref, HomeRowSpec spec) async {
      final link = ref.keepAlive();
      Timer? timer;
      ref.onCancel(() => timer = Timer(homeRowKeepAlive, link.close));
      ref.onResume(() => timer?.cancel());
      ref.onDispose(() => timer?.cancel());
      final BrowseSource? src = ref.watch(browseSourceProvider);
      if (src == null) return const Err<BrowsePage>(CancelledFailure());
      final BrowseQuery q = spec.query;
      final Map<String, dynamic> filter = q.filter.toGraphQL().input;
      return src.list(
        spec.kind,
        page: 1,
        perPage: homeRowWindow,
        sort: q.sort.sortKey,
        direction: q.sort.direction.wire,
        q: q.trimmedQ,
        filter: filter.isEmpty ? null : filter,
      );
    });
