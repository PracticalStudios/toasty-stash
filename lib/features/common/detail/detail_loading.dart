import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_back.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';

/// Shared loading logic for the scene and entity detail screens (E10):
/// one phase model, one state shape, one epoch-guarded start / retry /
/// refresh cycle, and one optimistic single-field write with rollback.
/// Each controller keeps only what is specific to it (its source and its
/// writes).

/// Where a detail screen is.
enum DetailPhase {
  /// First load in flight (or the session is still opening).
  loading,

  /// [DetailState.detail] is shown.
  ready,

  /// The server has nothing with this id.
  notFound,

  /// The first load failed; [DetailState.failure] says why.
  error,

  /// No server is configured or chosen.
  noServer,
}

/// Screen state for one detail page showing a [T].
class DetailState<T> {
  const DetailState({
    this.phase = DetailPhase.loading,
    this.detail,
    this.failure,
    this.refreshing = false,
    this.refreshFailure,
    this.writing = false,
  });

  final DetailPhase phase;
  final T? detail;

  /// Why the first load failed ([DetailPhase.error]).
  final Failure? failure;

  /// A refresh is in flight; [detail] stays on screen.
  final bool refreshing;

  /// The last refresh failed; the earlier [detail] is still shown.
  final Failure? refreshFailure;

  /// A single-field write (rating, favorite) is in flight.
  final bool writing;

  DetailState<T> copyWith({
    DetailPhase? phase,
    T? detail,
    bool? refreshing,
    Failure? refreshFailure,
    bool clearRefreshFailure = false,
    bool? writing,
  }) => DetailState<T>(
    phase: phase ?? this.phase,
    detail: detail ?? this.detail,
    failure: failure,
    refreshing: refreshing ?? this.refreshing,
    refreshFailure: clearRefreshFailure
        ? null
        : refreshFailure ?? this.refreshFailure,
    writing: writing ?? this.writing,
  );
}

/// Result of a single-field write, for the toast the screen shows.
sealed class DetailChange<V> {
  const DetailChange();
}

/// The server stored [saved]; [previous] is what an undo writes back.
final class DetailChangeSaved<V> extends DetailChange<V> {
  const DetailChangeSaved({required this.saved, required this.previous});
  final V saved;
  final V previous;
}

/// Nothing was changed on the server; the shown value went back to
/// [previous].
final class DetailChangeNotSaved<V> extends DetailChange<V> {
  const DetailChangeNotSaved(this.failure, this.previous);
  final Failure failure;
  final V previous;
}

/// True while the session for the active server is still opening (cold
/// start, restore), so detail screens show their skeleton instead of
/// "no server".
final Provider<bool> detailSessionOpeningProvider = Provider<bool>(
  (Ref ref) =>
      ref.watch(serversProvider).isLoading ||
      ref.watch(serverSessionProvider).isLoading,
);

/// Base for a detail controller: loads one [T] and owns its writes.
///
/// Kept alive while the page shows it, so rotation, resize and shell
/// changes never refetch. Answers from an older load are dropped (epoch
/// counter). Memory O(1 detail); each load is one request.
abstract class DetailLoadController<T> extends Notifier<DetailState<T>> {
  int _epoch = 0;
  bool _started = false;

  /// One load of the detail; null while no server is open. `Ok(null)`
  /// means the server has nothing with this id.
  Future<Result<T?>>? fetch();

  /// Called at the start of [refresh], before the reload (drop caches,
  /// invalidate dependent providers).
  void onRefresh() {}

  /// The first state; subclasses call it from [build] after watching their
  /// source. Re-runs when the session changes (server switch, session
  /// opens late).
  DetailState<T> initialState({required bool hasSource}) {
    final bool opening = ref.watch(detailSessionOpeningProvider);
    _started = false;
    _epoch++;
    // D57.7–8: a page that couldn't reach the server loads again, quietly,
    // once it answers; shown details stay on screen meanwhile.
    listenServerBack(ref, () {
      if (!_started) return;
      final Failure? f = state.failure ?? state.refreshFailure;
      if (f == null || !isConnectivityFailure(f)) return;
      unawaited(state.detail == null ? retry() : refresh());
    });
    if (!hasSource) {
      return DetailState<T>(
        phase: opening ? DetailPhase.loading : DetailPhase.noServer,
      );
    }
    return DetailState<T>();
  }

  /// Starts the first load once (the screen calls this after mounting).
  Future<void> start() async {
    if (_started) return;
    _started = true;
    if (state.phase == DetailPhase.noServer) return;
    await _load(initial: true);
  }

  /// Shows [value] at once instead of the first load, for a caller that
  /// already holds this item (a Feed card's preview loaded the scene
  /// before its tap opened the player: D71.5). Only before the first
  /// load; a started, loaded or failed detail is left alone. O(1), no
  /// request.
  void seed(T value) {
    if (_started || state.phase != DetailPhase.loading) return;
    _started = true;
    _epoch++;
    state = DetailState<T>(phase: DetailPhase.ready, detail: value);
  }

  /// First load again after an error.
  Future<void> retry() async {
    state = DetailState<T>(
      phase: state.detail == null ? DetailPhase.loading : DetailPhase.ready,
      detail: state.detail,
    );
    await _load(initial: state.detail == null);
  }

  /// Pull to refresh: keeps the shown detail while loading; a failure
  /// keeps it too and is reported in [DetailState.refreshFailure].
  ///
  /// One refresh at a time (review r1 A3): two listeners on one edit event
  /// (the scene page under the watch page) both refresh; the second is a
  /// no-op here, so a save costs one fetch instead of two.
  Future<void> refresh() async {
    if (state.detail == null) return retry();
    if (state.refreshing) return;
    state = state.copyWith(refreshing: true, clearRefreshFailure: true);
    onRefresh();
    await _load(initial: false);
  }

  Future<void> _load({required bool initial}) async {
    final Future<Result<T?>>? pending = fetch();
    if (pending == null) return;
    final int epoch = ++_epoch;
    final Result<T?> r = await pending;
    if (!ref.mounted || epoch != _epoch) return;
    switch (r) {
      case Ok<T?>(:final T? value):
        state = value == null
            ? DetailState<T>(phase: DetailPhase.notFound)
            : DetailState<T>(phase: DetailPhase.ready, detail: value);
      case Err<T?>(failure: PartialDataFailure(partialData: final T p)):
        state = DetailState<T>(phase: DetailPhase.ready, detail: p);
      case Err<T?>(:final Failure failure):
        if (failure is CancelledFailure) {
          state = state.copyWith(refreshing: false);
        } else if (state.detail != null && !initial) {
          state = state.copyWith(refreshing: false, refreshFailure: failure);
        } else {
          state = DetailState<T>(phase: DetailPhase.error, failure: failure);
        }
    }
  }

  /// Optimistic single-field write: shows `apply(before, next)` at once,
  /// runs [write], then keeps the stored value or goes back to [previous]
  /// when the write fails or is blocked offline.
  Future<DetailChange<V>> optimisticWrite<V>({
    required T before,
    required V previous,
    required V next,
    required T Function(T detail, V value) apply,
    required Future<Result<V>> Function() write,
  }) async {
    state = state.copyWith(detail: apply(before, next), writing: true);
    final Result<V> r = await write();
    if (!ref.mounted) {
      return switch (r) {
        Ok<V>(:final V value) => DetailChangeSaved<V>(
          saved: value,
          previous: previous,
        ),
        Err<V>(:final Failure failure) => DetailChangeNotSaved<V>(
          failure,
          previous,
        ),
      };
    }
    final T current = state.detail ?? before;
    switch (r) {
      case Ok<V>(:final V value):
        state = state.copyWith(detail: apply(current, value), writing: false);
        return DetailChangeSaved<V>(saved: value, previous: previous);
      case Err<V>(:final Failure failure):
        state = state.copyWith(
          detail: apply(current, previous),
          writing: false,
        );
        return DetailChangeNotSaved<V>(failure, previous);
    }
  }
}
