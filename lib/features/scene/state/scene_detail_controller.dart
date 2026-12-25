import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/model/browse_item.dart';
import '../../search/data/recent_scenes.dart';
import '../data/scene_detail_source.dart';
import '../../common/detail/detail_loading.dart';

export '../../common/detail/detail_loading.dart'
    show
        DetailPhase,
        DetailState,
        DetailChange,
        DetailChangeSaved,
        DetailChangeNotSaved;

/// Where the scene detail screen is.
typedef SceneDetailPhase = DetailPhase;

/// Screen state for one scene id.
typedef SceneDetailState = DetailState<SceneDetail>;

/// Result of a rating change, for the toast the screen shows.
typedef RatingChange = DetailChange<int?>;

/// The server stored the rating; `previous` is what an undo writes back.
typedef RatingSaved = DetailChangeSaved<int?>;

/// Nothing was changed on the server; the shown rating went back.
typedef RatingNotSaved = DetailChangeNotSaved<int?>;

/// Loads one scene and owns its rating write (rating-only `sceneUpdate`).
/// Loading, refresh and the optimistic write come from
/// [DetailLoadController]; each load is one `findScene` request.
class SceneDetailController extends DetailLoadController<SceneDetail> {
  SceneDetailController(this.sceneId);

  final String sceneId;

  SceneDetailSource? get _source => ref.read(sceneDetailSourceProvider);

  @override
  SceneDetailState build() =>
      initialState(hasSource: ref.watch(sceneDetailSourceProvider) != null);

  bool _recorded = false;

  /// The one place a scene counts as "opened" for search's recent titles
  /// (D92 Q2 C): the first successful load of a scene's detail, which the
  /// watch page and the scene page both make. Once per controller.
  @override
  Future<Result<SceneDetail?>>? fetch() =>
      _source?.load(sceneId).then((Result<SceneDetail?> r) {
        final SceneDetail? d = r.valueOrNull;
        if (!_recorded && d != null && ref.mounted) {
          _recorded = true;
          ref
              .read(recentScenesProvider.notifier)
              .record(BrowseItem.fromScene(d.card));
        }
        return r;
      });

  /// Sets the rating to [rating100] (0 or null clears it). The new value
  /// shows at once and goes back to the old one when the write fails or
  /// is blocked offline.
  Future<RatingChange> setRating(int? rating100) async {
    final SceneDetail? d = state.detail;
    final int? previous = d?.card.rating100;
    final int? next = (rating100 == null || rating100 <= 0) ? null : rating100;
    final SceneDetailSource? source = _source;
    if (d == null || source == null) {
      return RatingNotSaved(const UnknownFailure('Scene not loaded'), previous);
    }
    return optimisticWrite<int?>(
      before: d,
      previous: previous,
      next: next,
      apply: _withRating,
      write: () => source.setRating(sceneId, next),
    );
  }

  static SceneDetail _withRating(SceneDetail d, int? rating100) =>
      d.copyWith(card: d.card.copyWith(rating100: rating100));

  /// Changes the O-count (D21): +1, the newest O off, or reset. The new
  /// count shows at once and goes back when the write fails. [OChange]
  /// carries what an undo needs (the O times taken off). A saved change
  /// reloads the scene so the O history on the page matches.
  Future<OChange> changeO(OCountChange change) async {
    final SceneDetail? d = state.detail;
    final int previous = d?.card.oCounter ?? 0;
    final SceneDetailSource? source = _source;
    if (d == null || source == null) {
      return OChange(
        DetailChangeNotSaved<int>(
          const UnknownFailure('Scene not loaded'),
          previous,
        ),
        change,
      );
    }
    final List<DateTime> history = List<DateTime>.of(d.oHistory)..sort();
    final List<DateTime> removed = switch (change) {
      OCountChange.increment => const <DateTime>[],
      OCountChange.decrement =>
        history.isEmpty ? const <DateTime>[] : <DateTime>[history.last],
      OCountChange.reset => history,
    };
    final int next = switch (change) {
      OCountChange.increment => previous + 1,
      OCountChange.decrement => previous > 0 ? previous - 1 : 0,
      OCountChange.reset => 0,
    };
    DetailChange<int> r = await optimisticWrite<int>(
      before: d,
      previous: previous,
      next: next,
      apply: _withO,
      write: () => source.changeO(sceneId, change),
    );
    if (change == OCountChange.increment && ref.mounted) {
      if (r case DetailChangeNotSaved<int>(:final Failure failure)) {
        final Result<int> settled = await settleAddedO(
          Err<int>(failure),
          before: previous,
          read: () async =>
              (await source.load(sceneId)).valueOrNull?.card.oCounter,
          late: (int _) {
            if (ref.mounted) unawaited(refresh());
          },
        );
        if (settled case Ok<int>(:final int value)) {
          r = DetailChangeSaved<int>(saved: value, previous: previous);
        }
      }
    }
    if (r is DetailChangeSaved<int> && ref.mounted) unawaited(refresh());
    return OChange(r, change, removed: removed);
  }

  /// Undoes [done]: an added O comes off again; Os taken off go back at
  /// their own times.
  Future<DetailChange<int>> undoO(OChange done) async {
    final SceneDetail? d = state.detail;
    final int previous = d?.card.oCounter ?? 0;
    final SceneDetailSource? source = _source;
    if (d == null || source == null) {
      return DetailChangeNotSaved<int>(
        const UnknownFailure('Scene not loaded'),
        previous,
      );
    }
    final bool added = done.change == OCountChange.increment;
    final DetailChange<int> r = await optimisticWrite<int>(
      before: d,
      previous: previous,
      next: added
          ? (previous > 0 ? previous - 1 : 0)
          : previous + done.removed.length,
      apply: _withO,
      write: () => added
          ? source.changeO(sceneId, OCountChange.decrement)
          : source.addOAt(sceneId, done.removed),
    );
    if (r is DetailChangeSaved<int> && ref.mounted) unawaited(refresh());
    return r;
  }

  static SceneDetail _withO(SceneDetail d, int count) =>
      d.copyWith(card: d.card.copyWith(oCounter: count));
}

/// A saved or refused O-count change and what its undo needs.
class OChange {
  const OChange(this.result, this.change, {this.removed = const <DateTime>[]});

  final DetailChange<int> result;
  final OCountChange change;

  /// The O times the change took off (decrement: the newest; reset: all).
  final List<DateTime> removed;

  /// Whether an undo can put things back: an added O can come off; Os
  /// taken off can go back when their times are known.
  bool get undoable => switch (result) {
    DetailChangeSaved<int>(:final int saved, :final int previous) =>
      saved != previous &&
          (change == OCountChange.increment || removed.isNotEmpty),
    DetailChangeNotSaved<int>() => false,
  };
}

/// Detail state per scene id. Auto-disposed when no page shows the scene.
final sceneDetailControllerProvider = NotifierProvider.autoDispose
    .family<SceneDetailController, SceneDetailState, String>(
      SceneDetailController.new,
    );
