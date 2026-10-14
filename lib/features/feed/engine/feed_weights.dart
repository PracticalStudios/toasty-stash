/// Signal weights from library coverage and slider settings (spec §9.6,
/// `AO:src/features/algorithm/scoring.ts:24-68`).
library;

import 'feed_knobs.dart';
import 'feed_math.dart';
import 'feed_models.dart';
import 'feed_settings.dart';

/// 0 when coverage is under 10%, else `maxWeight × coverage`.
double coverageScale(double coverage, double maxWeight) =>
    coverage < 0.10 ? 0 : maxWeight * coverage;

/// Raw weights scaled by coverage; freshness comes from the Discover slider
/// (`0.05 + dvf/100 × 0.20`) and has no override. The result is
/// normalized to sum 1 (0.2 each when every raw weight is 0).
///
/// D77 sliders: "Similar to what I like" multiplies the performer, tag
/// and studio weights and "Recently added" the recency weight by its stop
/// (×0 … ×2; Auto = Normal = ×1, today's weights), before the
/// normalization. Favorites, Unwatched and Rating are three more signals
/// added on top at [ForYouSignalWeights] × their stop (Auto from
/// [auto]); Popular is the shared engine's O-count nudge
/// (`forYouAdjustments`). O(1).
SignalWeights computeWeights(
  DbState db,
  FeedSettings settings, {
  ForYouAutoInputs? auto,
}) {
  final ForYouAutoInputs a = auto ?? forYouAutoOf(db);
  final ForYouKnobs k = settings.forYou;
  final similar = forYouSliderFactor(k, ForYouSlider.similar, a);
  var performer = coverageScale(db.performerCoverage, 0.35) * similar;
  var tag = coverageScale(db.tagCoverage, 0.25) * similar;
  var studio = coverageScale(db.studioCoverage, 0.15) * similar;
  var recency = 0.10 * forYouSliderFactor(k, ForYouSlider.recent, a);
  final freshness = 0.05 + (settings.discoverVsFamiliar / 100) * 0.20;

  final extras = (
    favorite: ForYouSignalWeights.favorite *
        forYouSliderFactor(k, ForYouSlider.favorites, a),
    unwatched: ForYouSignalWeights.unwatched *
        forYouSliderFactor(k, ForYouSlider.unwatched, a),
    rating: ForYouSignalWeights.rating *
        forYouSliderFactor(k, ForYouSlider.rating, a),
  );
  final total = performer + tag + studio + recency + freshness;
  if (!(total > 0)) {
    return const SignalWeights(
            performer: 0.2, tag: 0.2, studio: 0.2, recency: 0.2, freshness: 0.2)
        .withExtras(
      favorite: extras.favorite,
      unwatched: extras.unwatched,
      rating: extras.rating,
    );
  }
  return SignalWeights(
    performer: performer / total,
    tag: tag / total,
    studio: studio / total,
    recency: recency / total,
    freshness: freshness / total,
    favorite: extras.favorite,
    unwatched: extras.unwatched,
    rating: extras.rating,
  );
}

/// Weights of the three D77 signals at Normal (×1). The five add-on
/// signals sum to 1, so a Normal favorite adds about as much as a studio
/// match.
abstract final class ForYouSignalWeights {
  static const double favorite = 0.15;
  static const double unwatched = 0.10;
  static const double rating = 0.12;
}

/// Auto inputs known from [db] alone (no favorites, no O-counts).
ForYouAutoInputs forYouAutoOf(DbState db, {int favorites = 0, double oCountShare = 0, int known = 0}) =>
    ForYouAutoInputs(
      favorites: favorites,
      ratedShare: db.ratingCoverage,
      playedShare: db.playDataCoverage,
      oCountShare: oCountShare,
      known: known,
    );

/// Weights with Discover = 50 and no overrides, for the settings display.
SignalWeights computeAutoWeights(DbState db) =>
    computeWeights(db, FeedSettings.defaults);

/// The "auto: N" marker shown next to an advanced slider:
/// `round(autoWeight × 100 / (1/4))`
/// (`AO:src/features/settings/SettingsPanel.tsx:138`).
int autoWeightMarker(double autoWeight) => jsRoundInt(autoWeight * 100 / (1 / 4));
