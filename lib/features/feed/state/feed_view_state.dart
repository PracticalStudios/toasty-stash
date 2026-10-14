/// What the Feed screen shows (immutable; built by `FeedController`).
library;

import 'package:flutter/foundation.dart' show immutable;

import '../../../core/result.dart';
import '../domain/feed_items.dart';
import '../engine/feed_engine.dart';
import '../index/feed_index_sync.dart';

/// Where the Feed is.
enum FeedPhase {
  /// No server open.
  idle,

  /// Opening the index and the saved state.
  starting,

  /// First run: the local index is being built (spec §13 banner).
  building,

  /// First page loading (skeleton cards).
  loading,

  /// Cards shown (possibly light cards from a saved page).
  ready,

  /// Nothing matches (page 0 came back empty).
  empty,

  /// The first page (or the build) failed; [FeedViewState.failure] says
  /// why (offline, sign-in, other).
  error,
}

/// Most cards the Feed keeps in memory (B2-4): five pages of 40. Older
/// cards leave from the head as new pages arrive, like an X timeline.
const int feedWindowItems = 200;

@immutable
class FeedViewState {
  FeedViewState({
    this.phase = FeedPhase.idle,
    this.items = const <FeedItem>[],
    this.loadingMore = false,
    this.exhausted = false,
    this.failure,
    this.moreFailure,
    this.build,
    this.settings = FeedSettings.defaults,
    FeedFilters? filters,
    this.liked = const <String>{},
    this.meh = const <String>{},
    this.hidden = const <String>{},
    this.dbState,
    this.fromCache = false,
    this.hydrating = false,
    this.verifying = false,
    this.generation = 0,
    this.restoreIndex,
    this.droppedHead = 0,
    this.stateUnverified = false,
  }) : filters = filters ?? FeedFilters();

  final FeedPhase phase;
  final List<FeedItem> items;

  /// A next page is loading (spinner at the end).
  final bool loadingMore;

  /// No more pages ("No more results" / "No results match your filters").
  final bool exhausted;

  /// Why [FeedPhase.error].
  final Failure? failure;

  /// Why the last next-page load failed (retry at the end of the list).
  final Failure? moreFailure;

  /// Build progress while [FeedPhase.building].
  final FeedBuildProgress? build;

  final FeedSettings settings;
  final FeedFilters filters;
  final Set<String> liked;
  final Set<String> meh;

  /// Cards the user hid (never shown again on this server).
  final Set<String> hidden;

  /// Library coverage (settings sheet's "auto" markers).
  final DbState? dbState;

  /// Cards painted from a saved page, not yet refreshed from the server.
  final bool fromCache;
  final bool hydrating;

  /// Index verify running (settings sheet).
  final bool verifying;

  /// Bumped on every reset (lists scroll to the top on a change).
  final int generation;

  /// Card index to show after a restart (saved scroll position).
  final int? restoreIndex;

  /// Cards dropped from the head of [items] to keep memory bounded
  /// (B2-4, [feedWindowItems]); the list's scroll anchor keeps the view
  /// still while they go.
  final int droppedHead;

  /// The saved state could not be read ("read failed" mode): what shows is
  /// defaults, not the user's values (the For you settings page waits, W2).
  final bool stateUnverified;

  FeedSort get sort => FeedSort.parse(settings.sortValue);

  /// Search or filters applied.
  bool get constrained => filters.trimmedSearch != null || filters.hasFilters;

  FeedViewState copyWith({
    FeedPhase? phase,
    List<FeedItem>? items,
    bool? loadingMore,
    bool? exhausted,
    Failure? failure,
    bool clearFailure = false,
    Failure? moreFailure,
    bool clearMoreFailure = false,
    FeedBuildProgress? build,
    FeedSettings? settings,
    FeedFilters? filters,
    Set<String>? liked,
    Set<String>? meh,
    Set<String>? hidden,
    DbState? dbState,
    bool? fromCache,
    bool? hydrating,
    bool? verifying,
    int? generation,
    int? restoreIndex,
    bool clearRestore = false,
    int? droppedHead,
    bool? stateUnverified,
  }) => FeedViewState(
    phase: phase ?? this.phase,
    items: items ?? this.items,
    loadingMore: loadingMore ?? this.loadingMore,
    exhausted: exhausted ?? this.exhausted,
    failure: clearFailure ? null : (failure ?? this.failure),
    moreFailure: clearMoreFailure ? null : (moreFailure ?? this.moreFailure),
    build: build ?? this.build,
    settings: settings ?? this.settings,
    filters: filters ?? this.filters,
    liked: liked ?? this.liked,
    meh: meh ?? this.meh,
    hidden: hidden ?? this.hidden,
    dbState: dbState ?? this.dbState,
    fromCache: fromCache ?? this.fromCache,
    hydrating: hydrating ?? this.hydrating,
    verifying: verifying ?? this.verifying,
    generation: generation ?? this.generation,
    restoreIndex: clearRestore ? null : (restoreIndex ?? this.restoreIndex),
    droppedHead: droppedHead ?? this.droppedHead,
    stateUnverified: stateUnverified ?? this.stateUnverified,
  );
}
