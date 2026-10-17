import 'dart:convert';

import '../../../core/result.dart' show Failure;
import '../../browse/domain/browse_filter_domain.dart';
import 'reels_picks.dart';
import 'reels_pins.dart';
import 'reels_pool_policy.dart';
import 'reels_prefs.dart';
import 'reels_progress.dart';
import 'reels_quick_filters.dart';
import 'reels_sort.dart';

/// Which layer covers the page. D60.4 replaces the single "Filter & sort"
/// sheet with two anchored windows under their own pills: [sort] and
/// [filter]; [info] is the Details sheet; [picks] is the picker page
/// (D197, D229: performers, studios, groups, tags and the saved filters),
/// opened from the filter window.
enum ReelsOverlay { none, info, sort, filter, picks }

/// The scene filter Reels queries with.
///
/// Kotlin `FilterArgs` as used by `ReelsViewModel`: a display name and an
/// optional object filter. Only a scene filter is sent; anything else is
/// sent as no criteria (`ReelsViewModel.kt:142-148,179-185`).
class ReelsFilter {
  const ReelsFilter({this.name, this.objectFilter, this.savedFilterId});

  /// Name of the default filter (`ReelsViewModel.kt:38-41`).
  static const String defaultName = 'All Scenes';

  /// Default: every scene on the server.
  static const ReelsFilter allScenes = ReelsFilter(name: defaultName);

  /// Null shows as "All Scenes" (`ReelsPage.kt:591`).
  final String? name;
  final ObjectFilter? objectFilter;

  /// Id of the saved filter this came from (stored since D17).
  final String? savedFilterId;

  String get displayName => name ?? defaultName;

  /// Criteria as saved `object_filter` JSON text, stored so a restart
  /// re-applies them (D17 fix 1). `{}` means all scenes.
  String get criteriaJson => jsonEncode(sceneFilter?.toSavedJson() ?? {});

  /// Rebuilds the filter from a D17 store. Unreadable criteria give all
  /// scenes under the default name, never the stored (now wrong) name.
  static ReelsFilter fromStored({
    required String? name,
    required String? id,
    required String criteriaJson,
  }) {
    Object? decoded;
    try {
      decoded = jsonDecode(criteriaJson);
    } on FormatException {
      return allScenes;
    }
    if (decoded is! Map) return allScenes;
    return ReelsFilter(
      name: name,
      savedFilterId: id,
      objectFilter: decoded.isEmpty
          ? null
          : ObjectFilter.parse(FilterEntity.scene, decoded),
    );
  }

  /// A saved (or handed-over) filter is on: it has a name of its own or
  /// criteria. False for all scenes.
  bool get isSaved =>
      sceneFilter != null || (name != null && name != defaultName);

  /// The criteria actually sent.
  ObjectFilter? get sceneFilter =>
      objectFilter?.entity == FilterEntity.scene ? objectFilter : null;

  /// From a saved scene filter (`FilterArgs.kt:64-77`): a blank name becomes
  /// null.
  factory ReelsFilter.fromSaved(SavedFilter saved) => ReelsFilter(
    name: saved.name.trim().isEmpty ? null : saved.name,
    objectFilter: saved.objectFilter,
    savedFilterId: saved.id,
  );
}

/// One `findScenes` request (REELS-PORT-SPEC §3).
class ReelsPageRequest {
  const ReelsPageRequest({
    required this.requestId,
    required this.page,
    required this.sort,
    required this.sceneFilter,
    required this.append,
    this.ids,
    this.perPage = ReelsState.pageSize,
  });

  final int requestId;

  /// 1-based page.
  final int page;
  final int perPage;

  /// Resolved sort (a random sort carries its seed).
  final SortSpec sort;
  final ObjectFilter? sceneFilter;

  /// `findScenes(ids:)` limit (D85.2 Favorites: the app's liked scene
  /// ids); null = every scene the filter matches.
  final List<String>? ids;

  /// False for a full load (replaces the list), true for load-more.
  final bool append;

  /// `FindFilterType` input: no text query (`ReelsViewModel.kt:136-141`).
  Map<String, dynamic> get findFilter => {
    'page': page,
    'per_page': perPage,
    'sort': sort.sortKey,
    'direction': sort.direction.wire,
  };

  /// `SceneFilterType` input, or null for no criteria.
  Map<String, dynamic>? get sceneFilterInput => sceneFilter?.toGraphQL().input;

  @override
  String toString() =>
      'ReelsPageRequest(#$requestId p$page ${sort.sortKey} '
      '${sort.direction.wire}${ids == null ? '' : ' ids:${ids!.length}'}'
      '${append ? ' append' : ''})';
}

/// Stage of the settled-page handler (REELS-PORT-SPEC §5.2).
enum ReelsSettleStage { awaitingPrepare, awaitingDetail }

class ReelsSettleJob {
  const ReelsSettleJob(this.page, this.stage);
  final int page;
  final ReelsSettleStage stage;
}

/// State that exists only while the Reels screen is shown (Kotlin
/// `remember` state and the player pool of `ReelsPage`).
class ReelsScreen {
  const ReelsScreen({
    required this.skip,
    this.targetPage = 0,
    this.settledPage = 0,
    this.currentPage = 0,
    this.isPaused = false,
    this.fast = false,
    this.overlay = ReelsOverlay.none,
    this.positionMs = 0,
    this.durationMs = 0,
    this.markerPositionsMs = const [],
    this.scrubPositionMs = 0,
    this.barDragging = false,
    this.barFocused = false,
    this.slotScene = const [null, null, null],
    this.slotRepeatOne = const [true, true, true],
    this.autoAdvancePage,
    this.trackerPage,
    this.trackingAllowed = false,
    this.epoch = 0,
    this.flowsActive = false,
    this.lastTarget,
    this.preloadBusy = false,
    this.lastSettled,
    this.previousSettled = -1,
    this.settleJob,
    this.generationKey,
    this.autoAdvanceKey,
  });

  final ReelsSkipAmounts skip;

  /// Swipe list pages: heading to, at rest on, and nearest to the snap
  /// position.
  final int targetPage;
  final int settledPage;
  final int currentPage;

  final bool isPaused;

  /// Press and hold: the settled reel plays at 2x (D51.2).
  final bool fast;
  final ReelsOverlay overlay;

  /// Last sampled position/duration of the settled player.
  final int positionMs;
  final int durationMs;
  final List<int> markerPositionsMs;

  /// Where the scrub bar is being dragged to (shown while [barDragging]).
  final int scrubPositionMs;
  final bool barDragging;
  final bool barFocused;

  /// Scene id whose stream each player slot holds (null = no media item).
  final List<String?> slotScene;

  /// Repeat-one mode of each slot's player.
  final List<bool> slotRepeatOne;

  /// The single auto-advance listener: the settled page it was added for,
  /// or null. D17 fix 2: a new listener REPLACES the old one (Kotlin added
  /// one per settle and never removed any), so one video end advances at
  /// most once.
  final int? autoAdvancePage;

  /// Page whose player the live watch tracker is attached to, or null when
  /// no tracker is live (Kotlin `activityListener`).
  final int? trackerPage;

  /// A watch tracker is live.
  bool get trackerActive => trackerPage != null;

  /// Watch time may be saved: the app's "save play history" setting AND the
  /// server's "track activity" setting are both on (D17 fix 6).
  final bool trackingAllowed;

  /// Bumped each time the page flows restart; results of older work are
  /// ignored.
  final int epoch;

  /// The page flows run only when the list was non-empty at their start.
  final bool flowsActive;
  final int? lastTarget;
  final bool preloadBusy;
  final int? lastSettled;

  /// Settled page handled last in this flow run (−1 = none).
  final int previousSettled;
  final ReelsSettleJob? settleJob;

  /// Generation the reload step last ran for on this screen.
  final int? generationKey;

  /// (auto-advance, settled page) the listener step last ran for.
  final (bool, int)? autoAdvanceKey;

  /// The controls over the video (top row, info row, scrim). D51.2: they
  /// no longer fade after 3 s (the fork's `ReelsPage.kt:160-166` timer is
  /// gone); they hide only while the scrub bar is dragged or at 2x.
  bool get chromeVisible => !fast && !barDragging;

  ReelsProgressView progress() => ReelsProgressView.from(
    positionMs: positionMs,
    durationMs: durationMs,
    markerPositionsMs: markerPositionsMs,
    isPaused: isPaused,
    isFocused: barFocused,
    isDragging: barDragging,
    scrubPositionMs: scrubPositionMs,
  );

  String? sceneInSlotOf(int page) {
    final s = ReelsPoolPolicy.slotFor(page);
    return s < 0 ? null : slotScene[s];
  }

  ReelsScreen copyWith({
    ReelsSkipAmounts? skip,
    int? targetPage,
    int? settledPage,
    int? currentPage,
    bool? isPaused,
    bool? fast,
    ReelsOverlay? overlay,
    int? positionMs,
    int? durationMs,
    List<int>? markerPositionsMs,
    int? scrubPositionMs,
    bool? barDragging,
    bool? barFocused,
    List<String?>? slotScene,
    List<bool>? slotRepeatOne,
    Object? autoAdvancePage = _unset,
    Object? trackerPage = _unset,
    bool? trackingAllowed,
    int? epoch,
    bool? flowsActive,
    Object? lastTarget = _unset,
    bool? preloadBusy,
    Object? lastSettled = _unset,
    int? previousSettled,
    Object? settleJob = _unset,
    Object? generationKey = _unset,
    Object? autoAdvanceKey = _unset,
  }) => ReelsScreen(
    skip: skip ?? this.skip,
    targetPage: targetPage ?? this.targetPage,
    settledPage: settledPage ?? this.settledPage,
    currentPage: currentPage ?? this.currentPage,
    isPaused: isPaused ?? this.isPaused,
    fast: fast ?? this.fast,
    overlay: overlay ?? this.overlay,
    positionMs: positionMs ?? this.positionMs,
    durationMs: durationMs ?? this.durationMs,
    markerPositionsMs: markerPositionsMs ?? this.markerPositionsMs,
    scrubPositionMs: scrubPositionMs ?? this.scrubPositionMs,
    barDragging: barDragging ?? this.barDragging,
    barFocused: barFocused ?? this.barFocused,
    slotScene: slotScene ?? this.slotScene,
    slotRepeatOne: slotRepeatOne ?? this.slotRepeatOne,
    autoAdvancePage: identical(autoAdvancePage, _unset)
        ? this.autoAdvancePage
        : autoAdvancePage as int?,
    trackerPage: identical(trackerPage, _unset)
        ? this.trackerPage
        : trackerPage as int?,
    trackingAllowed: trackingAllowed ?? this.trackingAllowed,
    epoch: epoch ?? this.epoch,
    flowsActive: flowsActive ?? this.flowsActive,
    lastTarget: identical(lastTarget, _unset)
        ? this.lastTarget
        : lastTarget as int?,
    preloadBusy: preloadBusy ?? this.preloadBusy,
    lastSettled: identical(lastSettled, _unset)
        ? this.lastSettled
        : lastSettled as int?,
    previousSettled: previousSettled ?? this.previousSettled,
    settleJob: identical(settleJob, _unset)
        ? this.settleJob
        : settleJob as ReelsSettleJob?,
    generationKey: identical(generationKey, _unset)
        ? this.generationKey
        : generationKey as int?,
    autoAdvanceKey: identical(autoAdvanceKey, _unset)
        ? this.autoAdvanceKey
        : autoAdvanceKey as (bool, int)?,
  );
}

const Object _unset = Object();

/// Whole Reels state: the view-model part (kept while the app runs) plus
/// the screen part (null when the screen is not shown).
class ReelsState {
  const ReelsState({
    this.started = false,
    this.sceneIds = const [],
    this.currentIndex = 0,
    this.filter = ReelsFilter.allScenes,
    this.sort = ReelsSort.initial,
    this.resolvedSort,
    this.isLoading = false,
    this.generation = 0,
    this.loadedPage = 0,
    this.hasMore = true,
    this.inFlight,
    this.nextRequestId = 1,
    this.savedFilters = const [],
    this.savedFiltersLoading = false,
    this.savedFiltersFailure,
    this.savedFiltersReads = 0,
    this.pins = ReelsPins.none,
    this.pendingPinId,
    this.loop = true,
    this.autoAdvance = true,
    this.fillScreen = false,
    this.quickFilters = const <ReelsQuickFilter>{},
    this.quickSettings = const ReelsQuickFilterSettings(),
    this.picks = ReelsPicks.none,
    this.likedSceneIds = const <String>{},
    this.sceneDetailId,
    this.lastProcessedGeneration = 0,
    this.pendingFilterName,
    this.volume = ReelsPrefs.defaultVolume,
    this.muted = false,
    this.screen,
  });

  /// Page size (`ReelsViewModel.kt:65`).
  static const int pageSize = 20;

  /// Load more when the settled index is at least `size − 5`
  /// (`ReelsViewModel.kt:204-210`).
  static const int loadMoreThreshold = 5;

  final bool started;

  /// Scenes in list order. Load-more appends without removing repeats.
  final List<String> sceneIds;

  /// Last settled index; memory only, never written to disk.
  final int currentIndex;
  final ReelsFilter filter;

  /// Chosen sort (a random sort normally has no seed here).
  final SortSpec sort;

  /// Sort of the current listing, with its seed; reused by load-more.
  final SortSpec? resolvedSort;
  final bool isLoading;

  /// Bumped at the START of every full load.
  final int generation;

  /// Last page loaded (0 before the first full load returns).
  final int loadedPage;
  final bool hasMore;
  final ReelsPageRequest? inFlight;
  final int nextRequestId;

  /// Saved filters of mode SCENES: read at the start and again each time
  /// the picker page opens (D229).
  final List<SavedFilter> savedFilters;

  /// The saved filters are being read and none has arrived yet (the
  /// picker's Saved list shows its placeholder rows). A later re-read
  /// keeps the list shown.
  final bool savedFiltersLoading;

  /// Why the last read of the saved filters failed; null after a read
  /// that worked. An earlier list stays in [savedFilters].
  final Failure? savedFiltersFailure;

  /// How many reads of the saved filters have ended (answer or failure).
  /// The picker compares it, so a read that ends with the same visible
  /// values as before (a failure again) still reaches its waiting page.
  final int savedFiltersReads;

  /// Saved filters pinned to the quick-filter row (D229). Persisted per
  /// server.
  final ReelsPins pins;

  /// A pinned chip tapped before its saved filter was known: applied when
  /// the saved filters arrive, dropped when they fail.
  final String? pendingPinId;
  final bool loop;
  final bool autoAdvance;

  /// D90 2a: true = edge to edge, false = fitted with even margins.
  final bool fillScreen;

  /// Active quick filters (D85.2); empty = off. Persisted per server.
  final Set<ReelsQuickFilter> quickFilters;

  /// The D85.2 settings of the quick filters (Settings > Feed & Reels).
  final ReelsQuickFilterSettings quickSettings;

  /// Performers, studios, groups and tags picked (D197, D229); they
  /// narrow the saved filter and the quick toggles. Persisted per server.
  final ReelsPicks picks;

  /// Scene ids of the app's like list (D36.6), fed by the screen; the
  /// Favorites quick filter sends them as `findScenes(ids:)`.
  final Set<String> likedSceneIds;

  /// Scene whose full detail the info overlay holds; null shows
  /// "Loading...".
  final String? sceneDetailId;

  /// Generation the reload step last handled; kept across screen
  /// recreation (Kotlin `rememberSaveable`).
  final int lastProcessedGeneration;

  /// Name from a store written before D17 that is being looked up among
  /// the saved filters; the first load waits for it (D17 fix 1).
  final String? pendingFilterName;

  /// Legacy saved level, retained for compatibility and ignored by playback.
  final double volume;
  final bool muted;
  final ReelsScreen? screen;

  /// Output volume of every Reels player.
  double get effectiveVolume => muted ? 0 : 1.0;

  bool get isEmpty => sceneIds.isEmpty;

  /// Empty list shows centered "no results" text (`ReelsPage.kt:572-579`,
  /// string `stashapp_studio_tagger_no_results_found`).
  bool get showsNoResults => sceneIds.isEmpty;

  ReelsPrefs get prefs => ReelsPrefs(
    sort: sort,
    loop: loop,
    autoAdvance: autoAdvance,
    fillScreen: fillScreen,
    filterName: filter.name,
    filterId: filter.savedFilterId,
    filterCriteriaJson: filter.criteriaJson,
    quickFilters: quickFilters,
    quickSettings: quickSettings,
    picks: picks,
    pins: pins,
    volume: volume,
    muted: muted,
  );

  /// [f] is the active saved filter: the same saved-filter id when both
  /// are known, else the same name (`ReelsFilterOverlay.kt:97`; stores
  /// written before D17 hold only the name).
  bool isSavedFilterSelected(SavedFilter f) {
    if (!filter.isSaved) return false;
    final String? active = filter.savedFilterId;
    final String? id = f.id;
    if (active != null && id != null) return active == id;
    return filter.name == f.name;
  }

  /// The pin of the active saved filter, or null when no saved filter is
  /// on or the active one is not pinned (D229: a pinned active filter
  /// lights up in the quick-filter row and is not shown under "Filter
  /// by").
  ReelsPinnedFilter? get activePin {
    if (!filter.isSaved) return null;
    final String? id = filter.savedFilterId;
    for (final ReelsPinnedFilter p in pins.items) {
      if (id != null ? p.id == id : p.name == filter.name) return p;
    }
    return null;
  }

  /// The active saved filter shows as a chip under "Filter by" (D229):
  /// one is on and it is not pinned.
  bool get showsSavedChip => filter.isSaved && activePin == null;

  ReelsState copyWith({
    bool? started,
    List<String>? sceneIds,
    int? currentIndex,
    ReelsFilter? filter,
    SortSpec? sort,
    Object? resolvedSort = _unset,
    bool? isLoading,
    int? generation,
    int? loadedPage,
    bool? hasMore,
    Object? inFlight = _unset,
    int? nextRequestId,
    List<SavedFilter>? savedFilters,
    bool? savedFiltersLoading,
    Object? savedFiltersFailure = _unset,
    int? savedFiltersReads,
    ReelsPins? pins,
    Object? pendingPinId = _unset,
    bool? loop,
    bool? autoAdvance,
    bool? fillScreen,
    Set<ReelsQuickFilter>? quickFilters,
    ReelsQuickFilterSettings? quickSettings,
    ReelsPicks? picks,
    Set<String>? likedSceneIds,
    Object? sceneDetailId = _unset,
    int? lastProcessedGeneration,
    Object? pendingFilterName = _unset,
    double? volume,
    bool? muted,
    Object? screen = _unset,
  }) => ReelsState(
    started: started ?? this.started,
    sceneIds: sceneIds ?? this.sceneIds,
    currentIndex: currentIndex ?? this.currentIndex,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
    resolvedSort: identical(resolvedSort, _unset)
        ? this.resolvedSort
        : resolvedSort as SortSpec?,
    isLoading: isLoading ?? this.isLoading,
    generation: generation ?? this.generation,
    loadedPage: loadedPage ?? this.loadedPage,
    hasMore: hasMore ?? this.hasMore,
    inFlight: identical(inFlight, _unset)
        ? this.inFlight
        : inFlight as ReelsPageRequest?,
    nextRequestId: nextRequestId ?? this.nextRequestId,
    savedFilters: savedFilters ?? this.savedFilters,
    savedFiltersLoading: savedFiltersLoading ?? this.savedFiltersLoading,
    savedFiltersFailure: identical(savedFiltersFailure, _unset)
        ? this.savedFiltersFailure
        : savedFiltersFailure as Failure?,
    savedFiltersReads: savedFiltersReads ?? this.savedFiltersReads,
    pins: pins ?? this.pins,
    pendingPinId: identical(pendingPinId, _unset)
        ? this.pendingPinId
        : pendingPinId as String?,
    loop: loop ?? this.loop,
    autoAdvance: autoAdvance ?? this.autoAdvance,
    fillScreen: fillScreen ?? this.fillScreen,
    quickFilters: quickFilters ?? this.quickFilters,
    quickSettings: quickSettings ?? this.quickSettings,
    picks: picks ?? this.picks,
    likedSceneIds: likedSceneIds ?? this.likedSceneIds,
    sceneDetailId: identical(sceneDetailId, _unset)
        ? this.sceneDetailId
        : sceneDetailId as String?,
    lastProcessedGeneration:
        lastProcessedGeneration ?? this.lastProcessedGeneration,
    pendingFilterName: identical(pendingFilterName, _unset)
        ? this.pendingFilterName
        : pendingFilterName as String?,
    volume: volume ?? this.volume,
    muted: muted ?? this.muted,
    screen: identical(screen, _unset) ? this.screen : screen as ReelsScreen?,
  );
}
