import 'package:flutter/foundation.dart' show setEquals;

import '../../../core/result.dart' show Failure, UnknownFailure;
import '../../browse/domain/browse_filter_domain.dart'
    show FilterEntity, ObjectFilter, SavedFilter, SortSpec;
import '../../player/domain/play_accounting.dart'
    show NowMs, shouldTrackActivity;
import 'reels_effects.dart';
import 'reels_intents.dart';
import 'reels_picks.dart';
import 'reels_pins.dart';
import 'reels_pool_policy.dart';
import 'reels_prefs.dart';
import 'reels_progress.dart';
import 'reels_quick_filters.dart';
import 'reels_sort.dart';
import 'reels_state.dart';

part 'reels_controller_filters.dart';
part 'reels_controller_list.dart';
part 'reels_controller_gestures.dart';

/// Reels behavior as a pure state machine (REELS-PORT-SPEC; parity G1,
/// G3-G6).
///
/// Ported from Kotlin `ui/pages/ReelsViewModel.kt` (list, sort, filter,
/// paging, prefs) and `ui/pages/ReelsPage.kt` (pager flows, player pool
/// use, gestures, keys, sheets). [dispatch] takes one intent, replaces
/// [state] and returns the effects to run in order. Randomness comes from
/// [nextSeed]. [now] is kept for callers; since D51.2 no controls timer
/// reads it (the controls no longer fade).
///
/// Kotlin's two page flows (target page → preload, settled page → play)
/// handle one value at a time and skip values that arrive while busy, then
/// handle the latest one if it differs from the last handled. They restart
/// (dropping busy work and forgetting the previous settled page) when a
/// full load replaces the scene list. Both rules are ported.
///
/// Owner ruling D17 fixes six Kotlin behaviors instead of copying them:
/// 1. The saved filter's id and criteria are stored and re-applied after a
///    restart; an old name-only store is looked up among the saved filters,
///    or falls back to all scenes under the default name.
/// 2. One auto-advance listener at a time: a video end advances at most
///    once.
/// 3. Load-more only re-runs the preload flow; the settled page is not
///    handled again, so no second watch tracker starts. A live tracker is
///    always released (never dropped) before another starts.
/// 4. A generation seen while the list is empty (a first load still
///    running) counts as handled, so returning to Reels restores the last
///    position.
/// 5. A slot is prepared again whenever it holds a different scene than the
///    page needs, and page-work results from an older flow run are ignored,
///    so no slot shows a video from the previous list.
/// 6. Watch trackers start only when the app's "save play history" and the
///    server's "track activity" settings are both on.
///
/// Memory O(n) for n loaded scenes (n grows by 20 per page); each dispatch
/// is O(1) except list results and restarts, which are O(n).
class ReelsController {
  ReelsController({
    required this.now,
    required this.nextSeed,
    ReelsState initial = const ReelsState(),
  }) : _s = initial;

  final NowMs now;
  final int Function(int limit) nextSeed;

  ReelsState _s;
  List<ReelsEffect> _fx = [];
  int _nextEpoch = 1;

  /// A quick-filter change arrived while a load ran: the full load is
  /// repeated with the newest filter once it answers (D85.2; two quick
  /// taps in a row must not lose the second one).
  bool _reloadRequested = false;

  /// A read of the saved filters is on the way (one at a time).
  bool _savedRead = false;

  /// Settled page the last emitted preload pass was planned against. A
  /// settle against another page re-runs the pass (D84.12): a pass planned
  /// while the page was still two away only start-cached its next reel.
  int? _preloadSettled;

  ReelsState get state => _s;

  /// Whether page work tagged [epoch] is still current. The shell checks
  /// this right before giving a loaded stream to a player and drops the
  /// stream when false (D17 fix 5).
  bool acceptsPageWork(int epoch) => _sc?.epoch == epoch;

  /// Whether preparing [page] is still useful (packet R15): it is within
  /// one page of the page the swipe heads to, or it is the settled page.
  /// A preload pass skips pages that stopped being wanted during a fast
  /// swipe, so no scene load or native player is spent on them and the
  /// pass for the new target starts at once. O(1).
  bool wantsPreload(int page) {
    final sc = _sc;
    if (sc == null) return false;
    return (page - sc.targetPage).abs() <= 1 || page == sc.settledPage;
  }

  List<ReelsEffect> dispatch(ReelsIntent intent) {
    _fx = [];
    _handle(intent);
    _afterEffects();
    _flushReload();
    return _fx;
  }

  /// Runs a full load that was asked for while one was in flight, once
  /// that one answered. O(1) otherwise.
  void _flushReload() {
    if (!_reloadRequested || _s.isLoading || _s.pendingFilterName != null) {
      return;
    }
    _reloadRequested = false;
    _loadScenes();
  }

  /// Full load with the newest filter, or a repeat once the current load
  /// answers (D85.2 quick toggles).
  void _requestReload() {
    if (_s.isLoading || _s.pendingFilterName != null) {
      _reloadRequested = true;
      return;
    }
    _loadScenes();
  }

  // ---------------------------------------------------------------------
  // Helpers

  ReelsScreen? get _sc => _s.screen;

  void _setScreen(ReelsScreen sc) => _s = _s.copyWith(screen: sc);

  bool get _hasSettledPlayer {
    final sc = _sc;
    return sc != null &&
        _s.sceneIds.isNotEmpty &&
        sc.settledPage >= 0 &&
        sc.settledPage < _s.sceneIds.length;
  }

  void _emit(ReelsEffect e) => _fx.add(e);

  void _persist() => _emit(ReelsPersistPrefs(_s.prefs));

  /// The `scene_filter` of the next request (D85.2): the saved filter's
  /// scene criteria with the active quick criteria merged in, narrowed by
  /// the performer / studio / group picks (D197 Q3 A); null when none is
  /// set (all scenes).
  ObjectFilter? get effectiveSceneFilter {
    final ObjectFilter merged = _s.picks.narrow(
      reelsQuickFilterSceneFilter(
        _s.filter.sceneFilter ?? ObjectFilter(FilterEntity.scene),
        _s.quickFilters,
        _s.quickSettings,
        now: DateTime.fromMillisecondsSinceEpoch(now()),
      ),
    );
    return merged.isEmpty ? null : merged;
  }

  /// The `findScenes(ids:)` limit of the next request (D85.2): the liked
  /// scene ids while Favorites is on, else null.
  List<String>? get effectiveSceneIds =>
      _s.quickFilters.contains(ReelsQuickFilter.favorites)
      ? (List<String>.of(_s.likedSceneIds)..sort())
      : null;

  // ---------------------------------------------------------------------
  // Intent handling

  void _handle(ReelsIntent intent) {
    switch (intent) {
      case ReelsStart(:final storedPrefs):
        _start(storedPrefs);
      case ReelsSavedFiltersLoaded(:final filters):
        _onSavedFiltersLoaded(filters);
      case ReelsSavedFiltersFailed(:final failure):
        _onSavedFiltersFailed(failure);
      case ReelsReloadSavedFilters():
        _readSavedFilters();
      case ReelsScenesLoaded(:final requestId, :final sceneIds):
        _onScenesLoaded(requestId, sceneIds);
      case ReelsScenesFailed(:final requestId):
        if (_s.inFlight?.requestId == requestId) {
          _s = _s.copyWith(isLoading: false, inFlight: null);
        }
      case ReelsRetryLoad():
        _retryLoad();
      case ReelsScreenEntered(
        :final skip,
        :final savePlayHistory,
        :final serverTrackActivity,
      ):
        _enterScreen(
          skip,
          _trackingAllowed(savePlayHistory, serverTrackActivity),
        );
      case ReelsTrackingSettingsChanged(
        :final savePlayHistory,
        :final serverTrackActivity,
      ):
        final sc = _sc;
        if (sc != null) {
          _setScreen(
            sc.copyWith(
              trackingAllowed: _trackingAllowed(
                savePlayHistory,
                serverTrackActivity,
              ),
            ),
          );
        }
      case ReelsScreenLeft():
        _leaveScreen();
      case ReelsTargetPageChanged(:final page):
        final sc = _sc;
        if (sc != null) _setScreen(sc.copyWith(targetPage: page));
      case ReelsSettledPageChanged(:final page):
        final sc = _sc;
        if (sc != null) _setScreen(sc.copyWith(settledPage: page));
      case ReelsCurrentPageChanged(:final page):
        final sc = _sc;
        if (sc != null) _setScreen(sc.copyWith(currentPage: page));
      case ReelsPagePrepared(:final epoch, :final page, :final sceneId):
        _onPagePrepared(epoch, page, sceneId);
      case ReelsPreloadFinished(:final epoch):
        final sc = _sc;
        if (sc != null && sc.epoch == epoch) {
          _setScreen(sc.copyWith(preloadBusy: false));
        }
      case ReelsSettlePrepareFinished(:final epoch):
        final sc = _sc;
        final job = sc?.settleJob;
        if (sc != null &&
            sc.epoch == epoch &&
            job != null &&
            job.stage == ReelsSettleStage.awaitingPrepare) {
          _settleContinue(job.page);
        }
      case ReelsSettledSceneLoaded(
        :final epoch,
        :final page,
        :final markerSeconds,
      ):
        _onSettledSceneLoaded(epoch, page, markerSeconds);
      case ReelsPlayerEnded(:final slot):
        _onPlayerEnded(slot);
      case ReelsPositionSample(
        :final isPlaying,
        :final positionMs,
        :final durationMs,
      ):
        // `ReelsPage.kt:349-361`: only while the settled player plays.
        final sc = _sc;
        if (sc != null && _hasSettledPlayer && isPlaying) {
          _setScreen(
            sc.copyWith(
              positionMs: positionMs,
              durationMs: durationMs < 0 ? 0 : durationMs,
            ),
          );
        }
      case ReelsTap(:final isPlaying):
        _onTap(isPlaying);
      case ReelsAudioBecomingNoisy():
        final sc = _sc;
        if (sc != null && _hasSettledPlayer && !sc.isPaused) {
          _emit(ReelsPause(sc.settledPage));
          _setScreen(sc.copyWith(isPaused: true));
        }
      case ReelsHoldStart():
        _onHold(true);
      case ReelsHoldEnd():
        _onHold(false);
      case ReelsDoubleTapSeek(
        :final forward,
        :final positionMs,
        :final durationMs,
      ):
        // D71.9: the left / right third seeks like the keys (skip
        // amounts, capped at 0 and the end); never while an overlay is
        // open.
        final sc = _sc;
        if (sc != null &&
            _hasSettledPlayer &&
            sc.overlay == ReelsOverlay.none) {
          _emit(
            ReelsSeek(
              sc.settledPage,
              forward
                  ? sc.skip.forwardFrom(positionMs, durationMs)
                  : sc.skip.backFrom(positionMs),
            ),
          );
        }
      case ReelsBarDragStart():
        final sc = _sc;
        if (sc != null) {
          _setScreen(
            sc.copyWith(barDragging: true, scrubPositionMs: sc.positionMs),
          );
        }
      case ReelsBarDragMove(:final fraction):
        // `ReelsProgressBar.kt:111-114` → `ReelsPage.kt:631-633`; the
        // bubble shows where the finger is (D51.2).
        final sc = _sc;
        if (sc != null && _hasSettledPlayer) {
          final pos = reelsSeekFraction(fraction, sc.durationMs);
          _setScreen(sc.copyWith(scrubPositionMs: pos));
          _emit(ReelsSeek(sc.settledPage, pos));
        }
      case ReelsBarDragEnd():
        final sc = _sc;
        if (sc != null) _setScreen(sc.copyWith(barDragging: false));
      case ReelsBarFocusChanged(:final focused):
        final sc = _sc;
        if (sc != null) _setScreen(sc.copyWith(barFocused: focused));
      case ReelsKeyDown():
        _onKey(intent);
      case ReelsSystemBack():
        _onSystemBack();
      case ReelsOpenSort():
        _setOverlay(ReelsOverlay.sort);
      case ReelsOpenFilter():
        _setOverlay(ReelsOverlay.filter);
      case ReelsOpenInfo():
        // `ReelsPage.kt:600-605`: uses the pager's current page.
        final sc = _sc;
        if (sc != null &&
            _s.sceneIds.isNotEmpty &&
            sc.currentPage < _s.sceneIds.length) {
          _emit(ReelsLoadSceneDetail(_s.sceneIds[sc.currentPage]));
          _setOverlay(ReelsOverlay.info);
        }
      case ReelsSceneDetailLoaded(:final sceneId):
        _s = _s.copyWith(sceneDetailId: sceneId);
      case ReelsOverlayDismissed():
        _setOverlay(ReelsOverlay.none);
      case ReelsInfoDismissed():
        _setOverlay(ReelsOverlay.none);
        _s = _s.copyWith(sceneDetailId: null);
      case ReelsInfoNavigate(:final destination):
        // `ReelsPage.kt:651-654`: closes without clearing the detail.
        _setOverlay(ReelsOverlay.none);
        _emit(ReelsNavigate(destination));
      case ReelsInfoSeekToMarker(:final seconds):
        _setOverlay(ReelsOverlay.none);
        final sc = _sc;
        if (sc != null && _hasSettledPlayer) {
          _emit(ReelsSeek(sc.settledPage, (seconds * 1000).truncate()));
        }
      case ReelsSortTapped(:final option):
        // D51.2: the Filter & sort sheet stays open (the fork's sort
        // overlay closed); the list reloads behind it.
        _setSort(ReelsSort.onTap(_s.sort, option));
      case ReelsSavedFilterSelected(filter: final saved):
        _selectSaved(saved);
      case ReelsAllScenesSelected():
        _selectAllScenes();
      case ReelsClearFilterBy():
        _clearFilterBy();
      case ReelsSavedFilterPinToggled(:final id, :final name):
        _s = _s.copyWith(pins: _s.pins.toggled(id, name));
        _persist();
      case ReelsPinnedFilterTapped(:final id):
        _tapPinned(id);
      case ReelsToggleLoop():
        _s = _s.copyWith(loop: !_s.loop);
        _persist();
      case ReelsToggleAutoAdvance():
        _s = _s.copyWith(autoAdvance: !_s.autoAdvance);
        _persist();
      case ReelsToggleFillScreen():
        _s = _s.copyWith(fillScreen: !_s.fillScreen);
        _persist();
      case ReelsToggleQuickFilter(:final filter):
        final next = <ReelsQuickFilter>{..._s.quickFilters};
        if (!next.add(filter)) next.remove(filter);
        _s = _s.copyWith(quickFilters: next);
        _persist();
        _requestReload();
      case ReelsClearQuickFilters():
        if (_s.quickFilters.isEmpty) break;
        _s = _s.copyWith(quickFilters: const <ReelsQuickFilter>{});
        _persist();
        _requestReload();
      case ReelsQuickFilterSettingsChanged(:final settings):
        final before = _s.quickSettings;
        final active = <ReelsQuickFilter>{
          for (final ReelsQuickFilter f in _s.quickFilters)
            if (settings.shows(f)) f,
        };
        final bool activeChanged = active.length != _s.quickFilters.length;
        final bool queryChanged =
            (active.contains(ReelsQuickFilter.short) &&
                before.shortSeconds != settings.shortSeconds) ||
            (active.contains(ReelsQuickFilter.recent) &&
                before.recentDays != settings.recentDays);
        _s = _s.copyWith(quickSettings: settings, quickFilters: active);
        _persist();
        if (activeChanged || queryChanged) _requestReload();
      case ReelsOpenPicks():
        _setOverlay(ReelsOverlay.picks);
        _readSavedFilters();
      case ReelsPicksChanged(:final picks):
        if (picks == _s.picks) break;
        _s = _s.copyWith(picks: picks);
        _persist();
        _requestReload();
      case ReelsLikesChanged(:final sceneIds):
        if (setEquals(sceneIds, _s.likedSceneIds)) break;
        // Favorites with nothing to show yet: fill the list once the
        // likes arrive. Later changes never reload a list being watched;
        // a new like is already in it, an unlike leaves a stale row until
        // the next reload.
        final bool fill =
            _s.quickFilters.contains(ReelsQuickFilter.favorites) &&
            _s.sceneIds.isEmpty &&
            sceneIds.isNotEmpty;
        _s = _s.copyWith(likedSceneIds: sceneIds);
        if (fill) _requestReload();
      case ReelsToggleMute():
        // Mute only; the level is the phone's (D191).
        _s = _s.copyWith(muted: !_s.muted);
        _emit(ReelsApplyVolume(_s.effectiveVolume));
        _persist();
      case ReelsSetFilter(:final filter, :final name):
        _s = _s.copyWith(
          filter: ReelsFilter(
            name: name ?? filter.name ?? ReelsFilter.defaultName,
            objectFilter: filter.objectFilter,
          ),
          resolvedSort: null,
          pendingFilterName: null,
        );
        _persist();
        _loadScenes();
      case ReelsSetQuickFilter(:final name, :final filter):
        _s = _s.copyWith(
          filter: ReelsFilter(name: name, objectFilter: filter.objectFilter),
          resolvedSort: null,
          pendingFilterName: null,
        );
        _persist();
        _loadScenes();
    }
  }

  void _setOverlay(ReelsOverlay o) {
    final sc = _sc;
    if (sc != null) _setScreen(sc.copyWith(overlay: o));
  }

  // ---------------------------------------------------------------------
  // View-model part (start, sort/filter, paging): `reels_controller_list.dart`

  static bool _trackingAllowed(bool savePlayHistory, bool serverTrack) =>
      shouldTrackActivity(
        appSavePlayHistory: savePlayHistory,
        serverTrackActivity: serverTrack,
        isMarkerQueue: false,
      );

  // ---------------------------------------------------------------------
  // Screen lifecycle

  void _enterScreen(ReelsSkipAmounts skip, bool trackingAllowed) {
    final start = ReelsPoolPolicy.initialPage(
      _s.currentIndex,
      _s.sceneIds.length,
    );
    _setScreen(
      ReelsScreen(
        skip: skip,
        targetPage: start,
        settledPage: start,
        currentPage: start,
        epoch: _nextEpoch++,
        flowsActive: _s.sceneIds.isNotEmpty,
        trackingAllowed: trackingAllowed,
      ),
    );
  }

  /// `ReelsPage.kt:385-395`.
  void _leaveScreen() {
    final sc = _sc;
    if (sc == null) return;
    if (sc.preloadBusy || sc.settleJob != null) {
      _emit(const ReelsCancelPageWork());
    }
    _releaseTracker(sc);
    _emit(const ReelsReleaseAll());
    _s = _s.copyWith(screen: null);
  }

  // ---------------------------------------------------------------------
  // Steps that Kotlin runs as keyed effects, checked after every intent.

  void _afterEffects() {
    var sc = _sc;
    if (sc == null) return;

    // Reload step, keyed on the generation (`ReelsPage.kt:204-220`).
    if (sc.generationKey != _s.generation) {
      _setScreen(sc.copyWith(generationKey: _s.generation));
      _generationStep();
    }

    // Auto-advance listener, keyed on (auto-advance, settled page)
    // (`ReelsPage.kt:364-382`).
    sc = _sc!;
    final aaKey = (_s.autoAdvance, sc.settledPage);
    if (sc.autoAdvanceKey != aaKey) {
      _setScreen(sc.copyWith(autoAdvanceKey: aaKey));
      _autoAdvanceStep();
    }

    _pumpFlows();
  }

  /// Releases the live tracker, if any, with the position of the player it
  /// is attached to (Kotlin used the settled player; they are the same page
  /// whenever Kotlin released). D17 fix 3: never dropped without release.
  ReelsScreen _releaseTracker(ReelsScreen sc) {
    final page = sc.trackerPage;
    if (page == null) return sc;
    _emit(ReelsReleaseWatchTracker(page));
    return sc.copyWith(trackerPage: null);
  }

  /// On a new generation with a non-empty list: release the tracker, stop
  /// and clear all players, jump to page 0. Runs against whatever list is
  /// shown, which on a reload is the OLD list (REELS-PORT-SPEC §12 item 6).
  ///
  /// D17 fix 4: with an empty list (a first load still running) the
  /// generation is marked handled, as there is nothing to reset. Kotlin left
  /// it unhandled, so returning to Reels later jumped to page 0.
  void _generationStep() {
    if (_s.generation == _s.lastProcessedGeneration) return;
    _s = _s.copyWith(lastProcessedGeneration: _s.generation);
    if (_s.sceneIds.isEmpty) return;
    final sc = _releaseTracker(_sc!);
    _emit(const ReelsStopAndClearAll());
    _emit(const ReelsScrollToPage(0));
    _setScreen(sc.copyWith(slotScene: const [null, null, null]));
  }

  /// Sets the auto-advance listener to the settled page when auto-advance
  /// is on and loop is off (`ReelsPage.kt:364-382`). D17 fix 2: it REPLACES
  /// the previous listener instead of adding another.
  void _autoAdvanceStep() {
    final sc = _sc!;
    final size = _s.sceneIds.length;
    if (!_s.autoAdvance || _s.loop) return;
    if (size == 0 || sc.settledPage >= size) return;
    _setScreen(sc.copyWith(autoAdvancePage: sc.settledPage));
  }

  /// When the listener's player ends, it checks the CURRENT auto-advance and
  /// loop values and scrolls once to its page + 1 when that page exists.
  void _onPlayerEnded(int slot) {
    final sc = _sc;
    final page = sc?.autoAdvancePage;
    if (sc == null || page == null) return;
    if (ReelsPoolPolicy.slotFor(page) != slot) return;
    final next = page + 1;
    if (_s.autoAdvance && !_s.loop && next < _s.sceneIds.length) {
      _emit(ReelsAnimateToPage(next));
    }
  }

  // ---------------------------------------------------------------------
  // Page flows

  void _restartFlows() {
    final sc = _sc;
    if (sc == null) return;
    if (sc.preloadBusy || sc.settleJob != null) {
      _emit(const ReelsCancelPageWork());
    }
    _setScreen(
      sc.copyWith(
        epoch: _nextEpoch++,
        flowsActive: _s.sceneIds.isNotEmpty,
        lastTarget: null,
        preloadBusy: false,
        lastSettled: null,
        previousSettled: -1,
        settleJob: null,
      ),
    );
  }

  void _pumpFlows() {
    var sc = _sc;
    if (sc == null || !sc.flowsActive) return;
    final size = _s.sceneIds.length;

    if (!sc.preloadBusy && sc.lastTarget != sc.targetPage) {
      final plan = ReelsPoolPolicy.preloadPlan(
        target: sc.targetPage,
        settled: sc.settledPage,
        listSize: size,
      );
      _setScreen(
        sc.copyWith(lastTarget: sc.targetPage, preloadBusy: plan.isNotEmpty),
      );
      if (plan.isNotEmpty) {
        _preloadSettled = sc.settledPage;
        _emit(
          ReelsPreloadPages(sc.epoch, [
            for (final st in plan)
              ReelsPrepareStep(
                st.page,
                _s.sceneIds[st.page],
                preCache: st.preCache,
              ),
          ]),
        );
      }
    }

    sc = _sc!;
    if (sc.settleJob == null && sc.lastSettled != sc.settledPage) {
      final settled = sc.settledPage;
      _setScreen(sc.copyWith(lastSettled: settled));
      if (settled >= 0 && settled < size) _beginSettle(settled);
    }
  }

  /// Settled page handler, first part (`ReelsPage.kt:292-316`).
  void _beginSettle(int page) {
    // 1. Store the index; may load more (`ReelsViewModel.kt:204-210`).
    _s = _s.copyWith(currentIndex: page);
    if (page >= _s.sceneIds.length - ReelsState.loadMoreThreshold) {
      _loadMore();
    }

    // 2. Previous page: release its tracker, pause its player. A tracker
    //    still live with no previous page (after a flow restart) is also
    //    released; Kotlin dropped it without release (D17 fix 3).
    var sc = _sc!;
    final size = _s.sceneIds.length;
    final prev = sc.previousSettled;
    sc = _releaseTracker(sc);
    if (prev >= 0 && prev < size) {
      _emit(ReelsPause(prev));
    }
    // A reel that changed while held (it ended and advanced) is not left
    // at 2x.
    if (sc.fast) {
      if (prev >= 0 && prev < size) _emit(ReelsSetSpeed(prev, 1));
      sc = sc.copyWith(fast: false);
    }

    // 3. Loop setting on the settled player.
    final slot = ReelsPoolPolicy.slotFor(page);
    final repeat = [...sc.slotRepeatOne];
    repeat[slot] = _s.loop;
    _emit(ReelsSetRepeat(page, repeatOne: _s.loop));
    sc = sc.copyWith(slotRepeatOne: repeat);

    // Kotlin prepared only an EMPTY player, so after a reload a slot could
    // keep the previous list's video. D17 fix 5: prepare whenever the slot
    // holds any other scene.
    if (sc.slotScene[slot] != _s.sceneIds[page]) {
      _setScreen(
        sc.copyWith(
          settleJob: ReelsSettleJob(page, ReelsSettleStage.awaitingPrepare),
        ),
      );
      _emit(ReelsPrepareSettled(sc.epoch, page, _s.sceneIds[page]));
    } else {
      _setScreen(sc);
      _settleContinue(page);
    }
  }

  /// Settled page handler, second part (`ReelsPage.kt:317-339`).
  void _settleContinue(int page) {
    final sc = _sc!;
    _emit(ReelsPlay(page));
    final distant = ReelsPoolPolicy.distantSlots(
      page,
      listSize: _s.sceneIds.length,
    );
    if (distant.isNotEmpty) _emit(ReelsStopSlots(distant));
    _emit(ReelsFetchSettledScene(sc.epoch, page, _s.sceneIds[page]));
    _setScreen(
      sc.copyWith(
        isPaused: false,
        settleJob: ReelsSettleJob(page, ReelsSettleStage.awaitingDetail),
        // D84.12 (Feed R76): a pass planned while this page was still two
        // away only start-cached it, so it lacks a native player. Re-run
        // the pass for the settled page: the next reel is prepared (and
        // held to its start) now that it is next, so the next swipe starts
        // instantly.
        lastTarget: _preloadSettled == page ? sc.lastTarget : null,
      ),
    );
  }

  void _onSettledSceneLoaded(int epoch, int page, List<double>? markers) {
    final sc = _sc;
    final job = sc?.settleJob;
    if (sc == null ||
        job == null ||
        sc.epoch != epoch ||
        job.page != page ||
        job.stage != ReelsSettleStage.awaitingDetail) {
      return;
    }
    var next = sc.copyWith(previousSettled: page, settleJob: null);
    if (markers != null) {
      next = next.copyWith(
        markerPositionsMs: [for (final m in markers) (m * 1000).truncate()],
      );
      // D17 fix 6: only with both tracking settings on.
      if (sc.trackingAllowed) {
        next = next.copyWith(trackerPage: page);
        _emit(ReelsStartWatchTracker(page, _s.sceneIds[page]));
      }
    }
    _setScreen(next);
  }

  /// D17 fix 5: results from an older flow run are ignored.
  void _onPagePrepared(int epoch, int page, String sceneId) {
    final sc = _sc;
    if (sc == null || sc.epoch != epoch) return;
    final slot = ReelsPoolPolicy.slotFor(page);
    if (slot < 0) return;
    final scenes = [...sc.slotScene];
    scenes[slot] = sceneId;
    _setScreen(sc.copyWith(slotScene: scenes));
  }

  // Gestures, keys and overlay back: reels_controller_gestures.dart
  // (D84.14 split by job).
}
