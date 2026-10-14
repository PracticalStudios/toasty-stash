/// The five ranking signals and the item score (spec §9.5,
/// `AO:src/features/algorithm/signals.ts`, `scoring.ts:5-21`).
library;

import 'dart:math' as math;

import 'feed_constants.dart';
import 'feed_math.dart';
import 'feed_models.dart';

/// Largest affinity among the item's performers (unknown = 0), clamped to
/// −1..1; no performers → 0.
double performerSignal(FeedPost item, AffinityProfile profile) {
  if (item.performers.isEmpty) return 0;
  var max = double.negativeInfinity;
  for (final p in item.performers) {
    final aff = profile.performerAffinities[p.id] ?? 0;
    if (aff > max) max = aff;
  }
  return clampNum(max, -1, 1);
}

/// Largest, over the item's tags, of
/// `clamp(share × min(lift / maxTagLift, 1) + affinity, −1, 1)`, where
/// share is the profile's [AffinityProfile.historyShare] (1 until the
/// first deliberate interaction, D231); no tags → 0.
double tagSignal(
  FeedPost item,
  Map<String, double> tagLifts,
  AffinityProfile profile, [
  double maxTagLift = 1,
]) {
  if (item.tags.isEmpty) return 0;
  var max = double.negativeInfinity;
  for (final t in item.tags) {
    final lift = tagLifts[t.id] ?? 0;
    final liftNorm = math.min(safeDivide(lift, maxTagLift), 1.0);
    final value = clampNum(
        profile.historyShare * liftNorm + (profile.tagAffinities[t.id] ?? 0),
        -1,
        1);
    if (value > max) max = value;
  }
  return max;
}

/// Studio affinity clamped to −1..1; no studio id → 0.
double studioSignal(FeedPost item, AffinityProfile profile) {
  final studio = item.studio;
  if (studio == null || studio.id.isEmpty) return 0;
  return clampNum(profile.studioAffinities[studio.id] ?? 0, -1, 1);
}

/// How recently the item was added: `0.5^(days/90)`; empty or unparseable
/// date → 0.5.
double recencySignal(FeedPost item, int nowMs) {
  if (item.createdAt.isEmpty) return 0.5;
  final days = daysSince(item.createdAt, nowMs);
  if (days == null) return 0.5;
  return clampNum(
      exponentialDecay(days, FeedConstants.recencyHalfLifeDays), 0, 1);
}

/// Play fatigue: galleries 0.5; never played 1.0; played with a missing or
/// unparseable last-played date 0.5; else `1 − 0.5^(days/14)`.
double freshnessSignal(FeedPost item, int nowMs) {
  if (item.type == FeedItemType.gallery) return 0.5;
  if ((item.playCount ?? 0) == 0) return 1.0;
  final last = item.lastPlayedAt;
  if (last == null || last.isEmpty) return 0.5;
  final days = daysSince(last, nowMs);
  if (days == null) return 0.5;
  return 1 - exponentialDecay(days, FeedConstants.fatigueHalfLifeDays);
}

/// Favorites (D77): 1 when a performer of the item is a favorite, else
/// 0.8 for a favorite studio, 0.6 for a favorite tag, else 0.
double favoriteSignal(FeedPost item, ForYouFavorites favorites) {
  if (favorites.isEmpty) return 0;
  for (final p in item.performers) {
    if (favorites.performers.contains(p.id)) return 1;
  }
  final studio = item.studio;
  if (studio != null && favorites.studios.contains(studio.id)) return 0.8;
  for (final t in item.tags) {
    if (favorites.tags.contains(t.id)) return 0.6;
  }
  return 0;
}

/// Unwatched (D77): a scene never played 1, played 0; galleries 0 (they
/// rank against galleries only, so a constant changes nothing).
double unwatchedSignal(FeedPost item) =>
    item.type == FeedItemType.scene && (item.playCount ?? 0) == 0 ? 1 : 0;

/// Rating (D77): `rating100 / 100`; unrated 0.4 (between two and three
/// stars, so an unrated item is not buried under low-rated ones).
double ratingSignal(FeedPost item) {
  final r = item.rating100;
  return r == null ? 0.4 : clampNum(r / 100, 0, 1);
}

/// Weighted sum of the five signals, plus the D77 Favorites, Unwatched
/// and Rating signals when their weights are on. O(F) where F = tags +
/// performers + 1.
double scoreItem(
  FeedPost item,
  AffinityProfile profile,
  SignalWeights weights,
  SessionPrecomputed precomputed,
  int nowMs, [
  ForYouFavorites favorites = ForYouFavorites.none,
]) {
  var score = weights.performer * performerSignal(item, profile) +
      weights.tag *
          tagSignal(item, precomputed.tagLifts, profile, precomputed.maxTagLift) +
      weights.studio * studioSignal(item, profile) +
      weights.recency * recencySignal(item, nowMs) +
      weights.freshness * freshnessSignal(item, nowMs);
  if (weights.favorite != 0) {
    score += weights.favorite * favoriteSignal(item, favorites);
  }
  if (weights.unwatched != 0) {
    score += weights.unwatched * unwatchedSignal(item);
  }
  if (weights.rating != 0) score += weights.rating * ratingSignal(item);
  return score;
}
