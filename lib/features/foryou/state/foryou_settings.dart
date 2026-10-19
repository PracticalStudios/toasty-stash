/// "For you" settings (O-F22, O-F31, D76, D77): the shared ranking knobs
/// that shape Home, Reels, the Feed and Up next — the style, discover /
/// familiar and the six sliders (each Auto until moved), how fast For you
/// learns (Paused … Very fast), what Home's For you shows (videos /
/// galleries and their mix), show hidden cards and reset all. The Feed's
/// own scene / gallery mix and content type stay in the same saved state
/// but are the Feed's alone. Edited from Settings > For you, the Feed
/// settings' shortcut and Home's For you chip; all use this one
/// controller.
///
/// One source of truth, per server: the Feed's saved engine state (the
/// index store of the active server). While the Feed controller runs it
/// owns that state and gets every edit ([FeedSettingsSink]); otherwise
/// edits are written straight into the saved state, one after another
/// ([ForYouStateWriter], shared with the Never show edits). Each ranking
/// edit bumps [forYouSettingsChangesProvider], which the shared engine
/// reads before its next page (so Home and Reels rank with the new
/// values) and Home's "For you" list restarts on; a learning-speed edit
/// re-ranks nothing.
///
/// Cost: opening the panel reads the saved state (tens of KB of JSON),
/// the index coverage and two one-row scene counts once; a direct write
/// reads, decodes and saves the state JSON once. Nothing runs while the
/// panel is closed.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart'
    show EntityPage, SceneCard;
import '../../feed/data/feed_source.dart';
import '../../feed/engine/feed_engine.dart';
import '../../feed/index/feed_index_store.dart';
import '../../feed/state/feed_controller.dart'
    show feedResetEdit, feedUnhideAllStateEdit;
import '../../feed/state/feed_providers.dart';
import '../../feed/state/feed_settings_sink.dart';
import '../engine/foryou_engine.dart' show forYouGlobalSettingKeys;
import 'foryou_feedback.dart';
import 'foryou_state_edits.dart';

/// Keys of the saved settings JSON that are shared "For you" knobs
/// (O-F31, D77 S1): discover / familiar, the style and sliders. The
/// content type and the scene / gallery mix are Feed-only (the Feed
/// sheet); `homeForYou` is Home's own.
const Set<String> forYouSettingKeys = forYouGlobalSettingKeys;

/// Feed-only keys edited through this controller: the mix (the Feed's
/// shortcut to this panel) and what the Feed shows and its gallery grid
/// (Settings > Feed & Reels, D50). They do not change Home or Reels
/// ranking. `volume` is a legacy key: the Feed no longer has a level
/// (D191), but old saved data may carry it, so it stays Feed-only.
const Set<String> feedOnlySettingKeys = <String>{
  'sceneMix',
  'galleryMix',
  'filterMode',
  'volume',
  'gridSize',
  'theaterFullRes',
};

/// What the panel shows.
@immutable
class ForYouSettingsView {
  const ForYouSettingsView({
    this.settings = FeedSettings.defaults,
    this.hidden = 0,
    this.dbState,
    this.loading = true,
    this.favorites = 0,
    this.oCountShare = 0,
    this.known = 0,
  });

  final FeedSettings settings;

  /// Hidden cards (the Feed's "Hide", Less like this).
  final int hidden;

  /// Library coverage behind the "auto" weights; null before the index.
  final DbState? dbState;

  /// The saved values are still being read.
  final bool loading;

  /// Favorite performers + studios + tags (Favorites' Auto).
  final int favorites;

  /// Share of played scenes with an O-count (Popular's Auto).
  final double oCountShare;

  /// Likes and deliberate interactions the profile knows.
  final int known;

  ForYouKnobs get knobs => settings.forYou;

  /// What Auto reads for each slider.
  ForYouAutoInputs get auto => forYouAutoOf(
    dbState ?? const DbState(),
    favorites: favorites,
    oCountShare: oCountShare,
    known: known,
  );

  /// The weights "auto" stands for now.
  SignalWeights get autoWeights =>
      computeAutoWeights(dbState ?? const DbState());

  ForYouSettingsView copyWith({
    FeedSettings? settings,
    int? hidden,
    bool? loading,
    int? favorites,
    double? oCountShare,
  }) => ForYouSettingsView(
    settings: settings ?? this.settings,
    hidden: hidden ?? this.hidden,
    dbState: dbState,
    loading: loading ?? this.loading,
    favorites: favorites ?? this.favorites,
    oCountShare: oCountShare ?? this.oCountShare,
    known: known,
  );
}

/// What [ForYouSettingsController.undoDelete] needs: the deleted own
/// style, where it was and whether it was active.
typedef ForYouDeletedStyle = ({ForYouOwnStyle style, int at, bool wasActive});

/// The latest "For you" edit: [revision] goes up on every ranking change;
/// [settings] are the values after it (null before any edit this run).
@immutable
class ForYouSettingsChange {
  const ForYouSettingsChange({this.revision = 0, this.settings});

  final int revision;
  final FeedSettings? settings;
}

class ForYouSettingsChanges extends Notifier<ForYouSettingsChange> {
  @override
  ForYouSettingsChange build() {
    // Per server: a switch starts over (the new server's engine reads
    // its own saved values).
    ref.watch(activeServerProvider);
    return const ForYouSettingsChange();
  }

  void changed(FeedSettings settings) => state = ForYouSettingsChange(
    revision: state.revision + 1,
    settings: settings,
  );
}

/// Bumped on every "For you" edit of the active server this app run.
final NotifierProvider<ForYouSettingsChanges, ForYouSettingsChange>
forYouSettingsChangesProvider =
    NotifierProvider<ForYouSettingsChanges, ForYouSettingsChange>(
      ForYouSettingsChanges.new,
    );

/// The active server's "For you" settings while a panel shows them.
final forYouSettingsProvider =
    NotifierProvider.autoDispose<ForYouSettingsController, ForYouSettingsView>(
      ForYouSettingsController.new,
    );

class ForYouSettingsController extends Notifier<ForYouSettingsView> {
  int _run = 0;

  /// The server whose values the view shows (null: none loaded yet).
  String? _viewServer;

  String? get _activeId => ref.read(activeServerProvider)?.id;

  /// Edits are taken only on loaded values of the active server (W1: never
  /// the previous server's values while the next one's store opens).
  /// Nor on a running Feed's defaults while it cannot read the saved state
  /// (W2: the page waits, as loading, D150).
  bool get _editable =>
      !state.loading &&
      _viewServer == _activeId &&
      !(_sink?.stateUnverified ?? false);

  @override
  ForYouSettingsView build() {
    final int run = ++_run;
    _viewServer = null;
    final String? sid = _activeId;
    final FeedIndexStore? store = settledFeedIndexStore(ref);
    ref.listen<AsyncValue<ForYouFavorites>>(forYouFavoritesProvider, (
      AsyncValue<ForYouFavorites>? _,
      AsyncValue<ForYouFavorites> next,
    ) {
      final ForYouFavorites? f = next.value;
      if (f != null) state = state.copyWith(favorites: f.count);
    });
    final int favorites = ref.read(forYouFavoritesProvider).value?.count ?? 0;
    scheduleMicrotask(() => _counts(run));
    // W2: a running Feed in read-failed mode holds defaults: wait (loading)
    // and come back when it reads the saved state.
    if (forYouFeedUnverified(ref)) {
      return ForYouSettingsView(favorites: favorites);
    }
    final ForYouSettingsSnapshot? live = _sink?.forYouSnapshot;
    if (live != null) {
      final FeedAlgorithmState? s = ref
          .read(forYouStateSinkProvider)
          .sink
          ?.liveState;
      _viewServer = sid;
      return ForYouSettingsView(
        settings: live.settings,
        hidden: live.hidden,
        dbState: live.dbState,
        loading: false,
        favorites: favorites,
        known: s == null ? 0 : s.likedItems.length + s.feedInteractions,
      );
    }
    if (store == null) {
      final AsyncValue<FeedIndexStore?> v = ref.read(feedIndexStoreProvider);
      return ForYouSettingsView(
        // Opening, or the previous server's store still held: wait.
        loading: v.isLoading || v.value != null,
        favorites: favorites,
      );
    }
    unawaited(_writer.after(() => _load(run, store, sid)));
    return ForYouSettingsView(favorites: favorites);
  }

  FeedSettingsSink? get _sink => ref.read(feedSettingsSinkProvider).sink;

  ForYouStateWriter get _writer => ref.read(forYouStateWriterProvider);

  Future<void> _load(int run, FeedIndexStore store, String? sid) async {
    try {
      final FeedAlgorithmState s = decodeState(await store.loadState());
      DbState? db;
      try {
        if (!(await store.counts()).isEmpty) {
          db = await store.coverage(DateTime.now().toUtc());
        }
      } catch (_) {
        db = null;
      }
      if (!ref.mounted || run != _run) return;
      _viewServer = sid;
      state = ForYouSettingsView(
        settings: s.settings,
        hidden: hiddenItemsOf(s).length,
        dbState: db,
        loading: false,
        favorites: state.favorites,
        oCountShare: state.oCountShare,
        known: s.likedItems.length + s.feedInteractions,
      );
    } catch (_) {
      if (ref.mounted && run == _run) {
        state = state.copyWith(loading: false);
      }
    }
  }

  /// Popular's Auto: played scenes with an O-count out of played scenes
  /// (two one-row count reads).
  Future<void> _counts(int run) async {
    if (!ref.mounted) return;
    final FeedSource? source = ref.read(feedSourceProvider);
    if (source == null) return;
    Future<int?> count(Map<String, dynamic> filter) async {
      try {
        final Result<EntityPage<SceneCard>> r = await source.scenes(
          page: 1,
          perPage: 1,
          sort: 'created_at',
          direction: 'DESC',
          filter: filter,
        );
        return r.valueOrNull?.count;
      } catch (_) {
        return null;
      }
    }

    const Map<String, dynamic> gt0 = <String, dynamic>{
      'modifier': 'GREATER_THAN',
      'value': 0,
    };
    final List<int?> c = await Future.wait(<Future<int?>>[
      count(const <String, dynamic>{'o_counter': gt0}),
      count(const <String, dynamic>{'play_count': gt0}),
    ]);
    final int? o = c[0], played = c[1];
    if (!ref.mounted || run != _run || o == null || played == null) return;
    state = state.copyWith(oCountShare: played == 0 ? 0 : o / played);
  }

  /// Completes once every read and write queued so far has finished.
  Future<void> get idle => _writer.idle;

  /// Merges [partial] (keys of the saved settings JSON) into the settings.
  /// Ignored while the values load or were loaded for another server (W1).
  void apply(Map<String, Object?> partial) {
    if (partial.isEmpty) return;
    _stamp(partial);
    _settings(<String, Object?>{'k': 'fyApply', 'p': partial});
  }

  /// Per key, the number of the latest edit made through [apply] /
  /// [applySoon]: a late merge skips keys edited since.
  final Map<String, int> _editSeq = <String, int>{};
  int _editCount = 0;

  Map<String, int> _stamp(Map<String, Object?> partial) => <String, int>{
    for (final String k in partial.keys) k: _editSeq[k] = ++_editCount,
  };

  /// [apply] for a choice that must stick even when made before the values
  /// have loaded (the photo set grid's toggles): while they load, with no
  /// running Feed, the change is saved as an edit of the stored state
  /// (queued behind the load's read in the server's write order, so only
  /// these keys change and every other key keeps its stored value), then
  /// shown. A failed save is kept under the server like any other edit.
  /// Every other caller keeps [apply]'s ignore-while-loading rule.
  void applySoon(Map<String, Object?> partial) {
    if (partial.isEmpty) return;
    if (_editable || !state.loading || _sink != null) return apply(partial);
    final int run = _run;
    final Map<String, int> mine = _stamp(partial);
    _write(forYouSettingsEdit(<String, Object?>{'k': 'fyApply', 'p': partial}));
    unawaited(
      _writer.after(() async {
        if (!ref.mounted || run != _run || state.loading) return;
        // Never over a newer edit of the same key (a Settings apply that
        // landed after the load and before this step).
        final Map<String, Object?> late = <String, Object?>{
          for (final MapEntry<String, Object?> e in partial.entries)
            if (_editSeq[e.key] == mine[e.key]) e.key: e.value,
        };
        if (late.isEmpty) return;
        state = state.copyWith(settings: state.settings.merge(late));
      }),
    );
  }

  /// Applies the settings change [data] ([forYouPartialOf]: the keys to
  /// merge, from the settings they apply to; data, so a queued one is kept
  /// on the device, D242): shown at once over the shown values, and saved
  /// as the SAME transform of the saved state wherever it runs: a running
  /// Feed applies it to its state, replays it on the stored state after a
  /// good read (W2) and hands it to the server's queue on a switch (G1); the
  /// writer applies it to the stored state. A view never writes back fields
  /// it did not change. Ignored while the values load or belong to another
  /// server, or while the Feed cannot read the saved state.
  void _settings(Map<String, Object?> data) {
    if (!_editable) return;
    final Map<String, Object?> Function(FeedSettings) partialOf =
        forYouPartialOf(data);
    final FeedSettings before = state.settings;
    final Map<String, Object?> shown = partialOf(before);
    if (shown.isEmpty) return;
    final FeedSettings next = before.merge(shown);
    state = state.copyWith(settings: next);
    final ForYouStateEdit edit = forYouSettingsEdit(data);

    final ForYouStateSink? feed = ref.read(forYouStateSinkProvider).sink;
    final FeedSettingsSink? sink = _sink;
    if (feed != null) {
      feed.editFromElsewhere(edit);
    } else if (sink != null) {
      sink.settingsFromElsewhere(shown);
    } else {
      _write(edit);
    }
    // Feed-only keys (the mix) and the learning speed do not change Home
    // / Reels ranking.
    if (forYouRankingChanged(before, next)) {
      ref.read(forYouSettingsChangesProvider.notifier).changed(next);
    }
  }

  // ------------------------------------------------- D77 / D83.6 styles

  /// The knobs change [op] ([forYouKnobsOp]), applied to the knobs of the
  /// settings it runs on (shown, the Feed's, the stored ones: [_settings]).
  void _knobs(Map<String, Object?> op, {bool discover = true}) => _settings(
    <String, Object?>{'k': 'fyKnobs', 'op': op, if (!discover) 'disc': false},
  );

  /// Makes style [id] (a built-in's key or an own style's id) active:
  /// its Discover and sliders rank from now on.
  void selectStyle(String id) {
    if (!state.knobs.hasStyle(id)) return;
    // D170: picking the style that is already active changes nothing: no
    // save, no Discover write, no re-rank, so Home does not jump.
    if (state.knobs.activeId == id) return;
    _knobs(<String, Object?>{'op': 'select', 'id': id});
  }

  /// Picks built-in [style] (its values, edited or default).
  void setStyle(ForYouStyle style) => selectStyle(style.key);

  /// Sets slider [s] of style [id] (default: the active one) to [stop],
  /// or back to Auto (null). A built-in becomes "Edited" (or not, back
  /// on its default); an own style is saved.
  void setSlider(ForYouSlider s, int? stop, {String? id}) => _knobs(
    <String, Object?>{'op': 'slider', 'id': ?id, 's': s.name, 'stop': ?stop},
  );

  /// Discover ↔ Familiar (0–100) of style [id] (default: the active one).
  void setDiscover(double value, {String? id}) =>
      _knobs(<String, Object?>{'op': 'discover', 'id': ?id, 'v': value});

  /// "Reset to auto": every slider of style [id] back on Auto.
  void resetSliders({String? id}) =>
      _knobs(<String, Object?>{'op': 'resetSliders', 'id': ?id});

  /// "Reset to default": built-in [s] back to its D77 values.
  void resetStyle(ForYouStyle s) =>
      _knobs(<String, Object?>{'op': 'resetStyle', 'style': s.name});

  /// "New style…": an own style named [name] from the active style's
  /// values; it becomes active. Returns its id.
  String newStyle(String name) {
    final String id = state.knobs.nextOwnId;
    _knobs(<String, Object?>{'op': 'new', 'name': name});
    return id;
  }

  /// "Duplicate": an own style named [name] with style [id]'s values,
  /// right after it (own styles) or first in Your styles (built-ins).
  /// Returns its id.
  String duplicateStyle(String id, String name) {
    final String copy = state.knobs.nextOwnId;
    _knobs(<String, Object?>{'op': 'duplicate', 'id': id, 'name': name});
    return copy;
  }

  /// Own style [id] is called [name] (blank names are ignored).
  void renameStyle(String id, String name) {
    final String n = name.trim();
    if (n.isEmpty) return;
    _knobs(<String, Object?>{'op': 'rename', 'id': id, 'name': n});
  }

  /// Deletes own style [id] (the active one falls back to Balanced).
  /// Returns what [undoDelete] needs, or null.
  ForYouDeletedStyle? deleteStyle(String id) {
    if (!_editable) return null;
    final ForYouKnobs k = state.knobs;
    final int at = k.own.indexWhere((ForYouOwnStyle o) => o.id == id);
    if (at < 0) return null;
    final ForYouDeletedStyle d = (
      style: k.own[at],
      at: at,
      wasActive: k.activeId == id,
    );
    _knobs(<String, Object?>{'op': 'delete', 'id': id});
    return d;
  }

  /// Undo of [deleteStyle]: the style is back where it was (and active
  /// again if it was).
  void undoDelete(ForYouDeletedStyle d) => _knobs(<String, Object?>{
    'op': 'restore',
    'style': d.style.toJson(),
    'at': d.at,
    'active': d.wasActive,
  });

  /// How fast For you learns (0 = paused).
  void setLearning(int stop) {
    if (!_editable) return;
    final int v = stop.clamp(0, 4);
    final ForYouKnobs k = state.knobs;
    if (k.learning == v) return;
    // The learning speed only: Discover stays as saved.
    _knobs(<String, Object?>{'op': 'learning', 'v': v}, discover: false);
    ref
        .read(forYouPausedProvider.notifier)
        .set(
          v == ForYouLearning.paused,
          resume: v == ForYouLearning.paused ? k.learning : v,
        );
  }

  /// The quick window's switch and "Resume": paused, or back to the last
  /// speed.
  void setPaused(bool paused) =>
      setLearning(paused ? ForYouLearning.paused : state.knobs.resumeLearning);

  /// What Home's For you shows; at least one kind stays on.
  /// Only the given fields change (over the saved values, G1).
  void setHome({bool? videos, bool? galleries, double? mix}) =>
      _settings(<String, Object?>{
        'k': 'fyHome',
        'videos': ?videos,
        'galleries': ?galleries,
        'mix': ?mix,
      });

  /// "Reset all": the learned profile, history and settings go back to
  /// the start; likes, mehs, hidden cards and Never show are kept.
  void resetAll() {
    if (!_editable) return;
    state = state.copyWith(settings: FeedSettings.defaults);
    final FeedSettingsSink? sink = _sink;
    if (sink != null) {
      sink.resetFromElsewhere();
    } else {
      _write(feedResetEdit(tagged: false));
    }
    ref
        .read(forYouSettingsChangesProvider.notifier)
        .changed(FeedSettings.defaults);
    ref.read(forYouPausedProvider.notifier).set(false);
  }

  /// Every hidden card shows again.
  void showHidden() {
    if (state.hidden == 0 || !_editable) return;
    state = state.copyWith(hidden: 0);
    final FeedSettingsSink? sink = _sink;
    if (sink != null) {
      sink.unhideAllFromElsewhere();
    } else {
      _write(feedUnhideAllStateEdit(tagged: false));
    }
    ref.read(forYouSettingsChangesProvider.notifier).changed(state.settings);
  }

  void _write(FeedAlgorithmState Function(FeedAlgorithmState) edit) =>
      unawaited(_writer.edit(ref.read(feedIndexStoreProvider.future), edit));
}

/// Whether [before] → [after] changes how Home, Reels or the Feed rank:
/// any key but the Feed-only ones and the learning speed. O(settings).
bool forYouRankingChanged(FeedSettings before, FeedSettings after) {
  final Map<String, Object?> a = before.toJson(), b = after.toJson();
  for (final String k in <String>{...a.keys, ...b.keys}) {
    if (feedOnlySettingKeys.contains(k)) continue;
    final bool changed = k == 'forYou'
        ? '${forYouRankingKnobs(before.forYou)}' !=
              '${forYouRankingKnobs(after.forYou)}'
        : '${a[k]}' != '${b[k]}';
    if (changed) return true;
  }
  return false;
}

/// What of [k] ranks: the active sliders (the learning speed, the names
/// and the other styles re-rank nothing).
Map<String, Object?> forYouRankingKnobs(ForYouKnobs k) => k.rankingJson();

/// Whether learning is paused on the active server (D77 paused signal:
/// the quiet "Learning paused · Resume" line on Home and the Feed). Read
/// from the saved state once per server (tens of KB), then kept by the
/// edits that change it.
final NotifierProvider<ForYouPaused, bool> forYouPausedProvider =
    NotifierProvider<ForYouPaused, bool>(ForYouPaused.new);

class ForYouPaused extends Notifier<bool> {
  int _run = 0;

  @override
  bool build() {
    final int run = ++_run;
    // Never the previous server's store while the next one opens (W1).
    final FeedIndexStore? store = settledFeedIndexStore(ref);
    // G2: wait (not paused) while the Feed cannot read the saved state; the
    // stored flag shows once it has.
    if (forYouFeedUnverified(ref)) return false;
    final FeedAlgorithmState? live = ref
        .read(forYouStateSinkProvider)
        .sink
        ?.liveState;
    if (live != null) {
      resumeStop = live.settings.forYou.resumeLearning;
      return live.settings.forYou.paused;
    }
    if (store != null) {
      unawaited(
        ref
            .read(forYouStateWriterProvider)
            .after(() async {
              final FeedAlgorithmState s = decodeState(await store.loadState());
              if (ref.mounted && run == _run) {
                resumeStop = s.settings.forYou.resumeLearning;
                state = s.settings.forYou.paused;
              }
            })
            .catchError((Object _) {}),
      );
    }
    return false;
  }

  /// The learning speed "Resume" returns to.
  int resumeStop = ForYouLearning.normal;

  void set(bool paused, {int? resume}) {
    if (resume != null) resumeStop = resume;
    state = paused;
  }

  /// "Resume" (the paused line, the quick window's switch off): back to
  /// the last learning speed; what was saved while paused counts now.
  /// Edits the saved state itself, so it never needs the settings page's
  /// values loaded.
  void resume() {
    state = false;
    editForYouState(ref, forYouResumeEdit());
  }
}

/// [resetAll] of the Feed engine (the Feed's own "Reset all").
FeedAlgorithmState feedResetAll(FeedAlgorithmState s) => resetAll(s);
