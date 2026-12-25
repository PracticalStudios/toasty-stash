import '../../../core/result.dart' show Failure;
import '../../browse/domain/browse_filter_domain.dart';
import 'reels_prefs.dart';
import 'reels_picks.dart';
import 'reels_sort.dart';
import 'reels_state.dart';

/// Inputs to the Reels controller: user actions, pager changes, player
/// events and results of effects.
sealed class ReelsIntent {
  const ReelsIntent();
}

// ---- Start and data results -------------------------------------------

/// First open (Kotlin `init`, once per app run): restore [storedPrefs],
/// load saved filters, full load.
final class ReelsStart extends ReelsIntent {
  const ReelsStart(this.storedPrefs);
  final Map<String, Object?> storedPrefs;
}

/// All saved filters of the server; only mode SCENES are kept.
final class ReelsSavedFiltersLoaded extends ReelsIntent {
  const ReelsSavedFiltersLoaded(this.filters);
  final List<SavedFilter> filters;
}

/// Saved filter load failed: logged; a list read earlier stays, and the
/// picker's Saved list shows [failure] with Retry when there is none.
final class ReelsSavedFiltersFailed extends ReelsIntent {
  const ReelsSavedFiltersFailed([this.failure]);
  final Failure? failure;
}

/// Read the saved filters again (Retry in the picker's Saved list).
final class ReelsReloadSavedFilters extends ReelsIntent {
  const ReelsReloadSavedFilters();
}

final class ReelsScenesLoaded extends ReelsIntent {
  const ReelsScenesLoaded(this.requestId, this.sceneIds);
  final int requestId;
  final List<String> sceneIds;
}

final class ReelsScenesFailed extends ReelsIntent {
  const ReelsScenesFailed(this.requestId);
  final int requestId;
}

/// The user asked to try a failed first load again (no Kotlin
/// counterpart): the scene list is loaded again, and the saved filters
/// when none arrived. Ignored while a load runs or once rows are shown.
final class ReelsRetryLoad extends ReelsIntent {
  const ReelsRetryLoad();
}

// ---- Screen lifecycle and pager ---------------------------------------

/// Screen shown. [skip] is read from playback settings once per screen.
///
/// D17 fix 6: watch time is saved only when [savePlayHistory] (the app's
/// "save play history" setting) AND [serverTrackActivity] (the server's
/// "track activity" setting) are both true.
final class ReelsScreenEntered extends ReelsIntent {
  const ReelsScreenEntered({
    required this.savePlayHistory,
    required this.serverTrackActivity,
    this.skip = const ReelsSkipAmounts(),
    this.paused = false,
    this.positionMs = 0,
    this.durationMs = 0,
  });
  final ReelsSkipAmounts skip;

  /// Back after the app was left: the reel was paused, and where it was.
  final bool paused;
  final int positionMs;
  final int durationMs;
  final bool savePlayHistory;
  final bool serverTrackActivity;
}

/// Either tracking setting changed while the screen is shown. Applies from
/// the next settled page; a live tracker is left to finish its page.
final class ReelsTrackingSettingsChanged extends ReelsIntent {
  const ReelsTrackingSettingsChanged({
    required this.savePlayHistory,
    required this.serverTrackActivity,
  });
  final bool savePlayHistory;
  final bool serverTrackActivity;
}

final class ReelsScreenLeft extends ReelsIntent {
  const ReelsScreenLeft();
}

/// Page a swipe is heading to changed.
final class ReelsTargetPageChanged extends ReelsIntent {
  const ReelsTargetPageChanged(this.page);
  final int page;
}

/// Page the list came to rest on changed.
final class ReelsSettledPageChanged extends ReelsIntent {
  const ReelsSettledPageChanged(this.page);
  final int page;
}

/// Page nearest the snap position changed (used by keys, info, metadata).
final class ReelsCurrentPageChanged extends ReelsIntent {
  const ReelsCurrentPageChanged(this.page);
  final int page;
}

// ---- Page work results -------------------------------------------------

/// A player got the stream of [sceneId] for [page], from work of [epoch].
/// Work from an older epoch is ignored (D17 fix 5); the shell must also
/// drop such a result before giving it to a player
/// (`ReelsController.acceptsPageWork`).
final class ReelsPagePrepared extends ReelsIntent {
  const ReelsPagePrepared(this.epoch, this.page, this.sceneId);
  final int epoch;
  final int page;
  final String sceneId;
}

final class ReelsPreloadFinished extends ReelsIntent {
  const ReelsPreloadFinished(this.epoch);
  final int epoch;
}

final class ReelsSettlePrepareFinished extends ReelsIntent {
  const ReelsSettlePrepareFinished(this.epoch);
  final int epoch;
}

/// Full scene data of the settled page arrived. [markerSeconds] is null when
/// the scene was not found or the query failed.
final class ReelsSettledSceneLoaded extends ReelsIntent {
  const ReelsSettledSceneLoaded(this.epoch, this.page, this.markerSeconds);
  final int epoch;
  final int page;
  final List<double>? markerSeconds;
}

// ---- Player and clock --------------------------------------------------

/// The player in [slot] reached the end of its item.
final class ReelsPlayerEnded extends ReelsIntent {
  const ReelsPlayerEnded(this.slot);
  final int slot;
}

/// 250 ms position poll of the settled player.
final class ReelsPositionSample extends ReelsIntent {
  const ReelsPositionSample({
    required this.isPlaying,
    required this.positionMs,
    required this.durationMs,
  });
  final bool isPlaying;
  final int positionMs;
  final int durationMs;
}

// ---- Gestures and keys -------------------------------------------------

/// Headphones unplugged (E7, R22): the settled reel pauses like a tap
/// pause, also under an open overlay; nothing resumes it by itself.
final class ReelsAudioBecomingNoisy extends ReelsIntent {
  const ReelsAudioBecomingNoisy();
}

/// Single tap; [isPlaying] is the settled player's live state.
final class ReelsTap extends ReelsIntent {
  const ReelsTap({required this.isPlaying});
  final bool isPlaying;
}

/// Press and hold on the video: 2x while held (D51.2). Replaces the
/// fork's long-press scrub. A double tap in the middle third likes (a UI
/// action); on the left / right third it seeks ([ReelsDoubleTapSeek]).
final class ReelsHoldStart extends ReelsIntent {
  const ReelsHoldStart();
}

/// The hold ended or was cancelled: normal speed again.
final class ReelsHoldEnd extends ReelsIntent {
  const ReelsHoldEnd();
}

/// Double tap on the left (back) or right (forward) third of the video
/// (D71.9; the fork seeks on halves, `ReelsPage.kt:515-527`): seek by the
/// skip amounts. [positionMs] and [durationMs] are the settled player's
/// live values.
final class ReelsDoubleTapSeek extends ReelsIntent {
  const ReelsDoubleTapSeek({
    required this.forward,
    this.positionMs = 0,
    this.durationMs = 0,
  });
  final bool forward;
  final int positionMs;
  final int durationMs;
}

/// Horizontal drag (or tap) on the scrub bar.
final class ReelsBarDragStart extends ReelsIntent {
  const ReelsBarDragStart();
}

final class ReelsBarDragMove extends ReelsIntent {
  const ReelsBarDragMove(this.fraction);
  final double fraction;
}

final class ReelsBarDragEnd extends ReelsIntent {
  const ReelsBarDragEnd();
}

final class ReelsBarFocusChanged extends ReelsIntent {
  const ReelsBarFocusChanged(this.focused);
  final bool focused;
}

/// Hardware / remote keys (`ReelsPage.kt:415-482`).
enum ReelsKey { up, down, left, right, enter, back, other }

/// Key down; player values are the settled player's live values.
final class ReelsKeyDown extends ReelsIntent {
  const ReelsKeyDown(
    this.key, {
    this.isPlaying = false,
    this.positionMs = 0,
    this.durationMs = 0,
  });
  final ReelsKey key;
  final bool isPlaying;
  final int positionMs;
  final int durationMs;
}

/// System back without a key event (back gesture) — the overlays'
/// back handlers.
final class ReelsSystemBack extends ReelsIntent {
  const ReelsSystemBack();
}

// ---- Top bar and overlays ---------------------------------------------

/// Opens the anchored sort window under the "Sort by" pill (D60.4).
final class ReelsOpenSort extends ReelsIntent {
  const ReelsOpenSort();
}

/// Opens the anchored filter window under the "Filter" pill (D60.4).
final class ReelsOpenFilter extends ReelsIntent {
  const ReelsOpenFilter();
}

final class ReelsOpenInfo extends ReelsIntent {
  const ReelsOpenInfo();
}

/// Info detail arrived ([sceneId] null when the scene was not found).
final class ReelsSceneDetailLoaded extends ReelsIntent {
  const ReelsSceneDetailLoaded(this.sceneId);
  final String? sceneId;
}

/// Filter & sort sheet dismissed (no change).
final class ReelsOverlayDismissed extends ReelsIntent {
  const ReelsOverlayDismissed();
}

/// Info overlay dismissed: closes and clears the detail.
final class ReelsInfoDismissed extends ReelsIntent {
  const ReelsInfoDismissed();
}

/// Performer / studio / tag tapped in the info overlay.
final class ReelsInfoNavigate extends ReelsIntent {
  const ReelsInfoNavigate(this.destination);
  final Object destination;
}

/// Marker tapped in the info overlay.
final class ReelsInfoSeekToMarker extends ReelsIntent {
  const ReelsInfoSeekToMarker(this.seconds);
  final double seconds;
}

final class ReelsSortTapped extends ReelsIntent {
  const ReelsSortTapped(this.option);
  final ReelsSortOption option;
}

final class ReelsSavedFilterSelected extends ReelsIntent {
  const ReelsSavedFilterSelected(this.filter);
  final SavedFilter filter;
}

/// "All scenes" picked in the filter window (D60.4): clears the saved
/// filter, keeps the current sort.
final class ReelsAllScenesSelected extends ReelsIntent {
  const ReelsAllScenesSelected();
}

final class ReelsToggleLoop extends ReelsIntent {
  const ReelsToggleLoop();
}

final class ReelsToggleAutoAdvance extends ReelsIntent {
  const ReelsToggleAutoAdvance();
}

/// D90 2a/2b: "Fill the screen" turned on or off (Settings or the Reels
/// sheet); only the look changes, no reload.
final class ReelsToggleFillScreen extends ReelsIntent {
  const ReelsToggleFillScreen();
}

/// D263: "Hide controls while watching" turned on or off (Settings).
final class ReelsToggleHideControls extends ReelsIntent {
  const ReelsToggleHideControls();
}

// ---- The Filter window's picks (D197, D229, D253) ----------------------

/// The Filter window's Saved list opened (D253): the saved filters are
/// read again, so a filter renamed or deleted on the server shows as it
/// is now.
final class ReelsOpenSavedList extends ReelsIntent {
  const ReelsOpenSavedList();
}

/// The window saved what it applies as a saved filter (D253: Saved list,
/// "Save current filter"). The new saved filter becomes the active one,
/// one block that already holds the picks, so the picks are cleared
/// (Favorites stays: the app's likes cannot be saved on the server).
final class ReelsSavedFilterSaved extends ReelsIntent {
  const ReelsSavedFilterSaved(this.filter);
  final SavedFilter filter;
}

/// A saved filter was deleted on the server from the window (D253). When
/// it is the active one, it goes off (all scenes; the picks stay).
final class ReelsSavedFilterDeleted extends ReelsIntent {
  const ReelsSavedFilterDeleted(this.id);
  final String id;
}

/// The picks changed (a search suggestion, a tick, a row, a chip's cross
/// in the Filter window); the scene list reloads with the new query. The
/// window stays open.
final class ReelsPicksChanged extends ReelsIntent {
  const ReelsPicksChanged(this.picks);
  final ReelsPicks picks;
}

/// Clear all under "Filter by" (D229, D253): removes every pick and the
/// active saved filter.
final class ReelsClearFilterBy extends ReelsIntent {
  const ReelsClearFilterBy();
}

/// The app's like list changed (D36.6). [sceneIds] are the liked scene
/// ids. Favorites re-loads when the list was empty and likes arrive.
final class ReelsLikesChanged extends ReelsIntent {
  const ReelsLikesChanged(this.sceneIds);
  final Set<String> sceneIds;
}

// ---- Mute (D51.2, level part replaced by D191) -------------------------

/// The speaker: mute, or unmute (full app volume).
final class ReelsToggleMute extends ReelsIntent {
  const ReelsToggleMute();
}

/// Kotlin `setFilter` — present but no Reels UI calls it
/// (REELS-PORT-SPEC §12 item 4).
final class ReelsSetFilter extends ReelsIntent {
  const ReelsSetFilter(this.filter, {this.name});
  final ReelsFilter filter;
  final String? name;
}

/// Kotlin `setQuickFilter` — present but no Reels UI calls it.
final class ReelsSetQuickFilter extends ReelsIntent {
  const ReelsSetQuickFilter(this.name, this.filter);
  final String name;
  final ReelsFilter filter;
}
