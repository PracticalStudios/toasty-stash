/// Session start and cached-page reconciliation (spec §8 and §11.4,
/// `AO:src/features/algorithm/engine.ts:24-153`,
/// `AO:src/features/feed/hydrateUtils.ts:12-23`).
library;

import 'dart:math' as math;

import 'feed_constants.dart';
import 'feed_math.dart';
import 'feed_models.dart';
import 'feed_profile.dart';
import 'feed_state.dart';

/// `floor(random × 1e8)` (`AO:src/shared/utils.ts:31-33`).
int generateSessionSeed(math.Random rng) =>
    (rng.nextDouble() * FeedConstants.sessionSeedRange).floor();

/// Everything a session starts with.
final class FeedSessionStart {
  const FeedSessionStart({
    required this.state,
    required this.baseProfile,
    required this.blendedProfile,
    required this.precomputed,
  });

  final FeedAlgorithmState state;
  final AffinityProfile baseProfile;
  final AffinityProfile blendedProfile;
  final SessionPrecomputed precomputed;
}

/// Session start (spec §8 steps 2–6): migrate the saved state (or defaults),
/// set its coverage, build the base profile from [profileRows], blend it with
/// the overlay, compute `maxTagLift = max(1, all tag lifts)`, and store the
/// profile snapshot in the state.
FeedSessionStart startSession({
  required Object? savedState,
  required List<ProfileRow> profileRows,
  required Map<String, double> tagPlayRates,
  Map<String, double> performerPlayRates = const <String, double>{},
  Map<String, double> studioPlayRates = const <String, double>{},
  LibraryShares shares = LibraryShares.none,
  required double basePlayRate,
  required DbState dbState,
  required int sessionSeed,
  required int nowMs,
}) {
  var state = savedState == null ? FeedAlgorithmState.initial : migrateState(savedState);
  final base = buildBaseProfileFromData(profileRows, nowMs)
      .withLifts(performerPlayRates, studioPlayRates, shares);
  final blended = blendProfiles(base, state.overlay, state.feedInteractions);
  var maxTagLift = 1.0;
  for (final v in tagPlayRates.values) {
    if (v > maxTagLift) maxTagLift = v;
  }
  final precomputed = SessionPrecomputed(
    tagLifts: tagPlayRates,
    maxTagLift: maxTagLift,
    basePlayRate: basePlayRate.isNaN ? 0 : basePlayRate,
    sessionSeed: sessionSeed,
  );
  state = state.copyWith(
    dbState: dbState,
    cachedProfile: CachedProfile(
      baseProfile: base,
      precomputed: precomputed,
      lastPlayTimestamp: isoFromMs(nowMs),
    ),
  );
  return FeedSessionStart(
    state: state,
    baseProfile: base,
    blendedProfile: blended,
    precomputed: precomputed,
  );
}

/// Replace each painted item with its fresh version, drop items the fetch did
/// not return, and remove pages left empty. Matching is by item key, so a
/// scene never matches a gallery with the same id. This follows the add-on,
/// not the Kotlin port's "keep the light version" (DIVERGENCES D14).
List<List<FeedPost>> reconcilePages(
  List<List<FeedPost>> pages,
  Map<String, FeedPost> fresh,
) =>
    [
      for (final pg in pages)
        [for (final p in pg) ?fresh[p.key]],
    ].where((pg) => pg.isNotEmpty).toList();
