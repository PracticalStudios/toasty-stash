/// Feed ranking constants (FEED-PORT-SPEC §9.1).
///
/// Every value mirrors the web add-on (`AO:src/core/constants.ts` and the
/// files cited per line); the Kotlin port uses the same numbers.
library;

abstract final class FeedConstants {
  /// Persisted state schema version (`AO:src/core/constants.ts:4`).
  static const int stateVersion = 3;

  /// H: how many shown item keys are remembered to avoid repeats (`:7`).
  static const int maxRecentlyShownDefault = 500;

  /// Half-life, in days, of a play's weight in the base profile (`:8`).
  static const double profileHalfLifeDays = 30;

  /// Half-life, in days, of the "recently added" signal (`:10`).
  static const double recencyHalfLifeDays = 90;

  /// Half-life, in days, of play fatigue (`:13`).
  static const double fatigueHalfLifeDays = 14;

  /// A card that leaves the screen before this many ms counts as scrolled past
  /// (`:14`).
  static const int scrollPastThresholdMs = 3000;

  /// Overlay nudge for a scroll-past (`:15`).
  static const double scrollPastStrength = -0.05;

  /// A card seen strictly longer than this (never played) counts as a linger
  /// (`AO:src/features/feed/FeedPage.tsx:394-395`).
  static const int lingerThresholdMs = 10000;

  /// Overlay nudge for a linger (`FeedPage.tsx:395`).
  static const double lingerStrength = 0.02;

  /// Lowest and highest floor for the share of random picks (`:16-17`).
  static const double randomFloorMin = 0.10;
  static const double randomFloorMax = 0.30;

  /// How fast random picks give way to ranked picks as interactions grow
  /// (`:18`; the add-on's 0.13, raised by D231 so a few likes show: the
  /// floor is reached after 4 interactions at Discover 50).
  static const double convergenceRate = 0.5;

  /// Deliberate interactions over which the learned overlay takes its
  /// share of the blended profile (`blendAlpha`; the add-on's 30, D231).
  static const double blendInteractions = 1;

  /// How much the softmax temperature grows over the Discover slider
  /// (`selectionTemperature`; the add-on's 0.45, D231).
  static const double temperatureSpan = 0.15;

  /// Like strength range; the like is scaled by how much of the card was
  /// watched (`:23-24`; the add-on's 0.25 and 0.45, D231).
  static const double likeBaseStrength = 0.5;
  static const double likeMaxStrength = 0.6;

  /// The smallest share of the library's scenes at which a tag, performer or
  /// studio is listed in [LibraryShares] (D231). Rarer ones read as 0: after
  /// 20 likes (weight about 10) chance gives such an entity at most 0.02 of
  /// like strength against the 0.5 of one like, and the lists stay a few
  /// hundred entries at any library size (at most `tags per scene / 0.002`).
  static const double libraryShareFloor = 0.002;

  /// Meh strength (`:25`).
  static const double mehStrength = -0.25;

  /// A watch of at least this fraction counts as deliberate (`:28`).
  static const double meaningfulWatchPct = 0.25;

  /// Watch nudge = max(minimum, perFraction × fraction)
  /// (`FeedPage.tsx:359-383`).
  static const double watchMinStrength = 0.02;
  static const double watchStrengthPerFraction = 0.15;

  /// Gallery lightbox nudges (`AO:src/features/feed/GalleryCard.tsx:561,581-603`).
  static const double lightboxOpenStrength = 0.05;
  static const double lightboxBrowseStrength = 0.15;

  /// Every overlay value is multiplied by this on each re-blend (`:31`).
  static const double overlayDecay = 0.99;

  /// Overlay entries whose size falls below this after decay are dropped
  /// (`AO:src/features/algorithm/engine.ts:360`).
  static const double overlayPruneBelow = 0.001;

  /// K: items per feed page (`:32`).
  static const int candidatePageSize = 40;

  /// C: candidates scored per page (`:33`).
  static const int candidatePoolSize = 384;

  /// Page size for the non-ranked sorts (`:34`).
  static const int queryPageSize = 40;

  /// Passive nudges between re-blends (`engine.ts:15`).
  static const int passiveReblendEvery = 20;

  /// Single save timer length after the first unsaved change (`engine.ts:17`).
  static const int saveDebounceMs = 30000;

  /// Interval save while visible (`:6`, `AO:src/core/init.ts:100-110`).
  static const int periodicSaveMs = 300000;

  /// Candidate pool fetch size and refill threshold
  /// (`AO:src/features/algorithm/pool.ts:24,26`).
  static const int poolFetchSize = 600;
  static const int poolRefillThreshold = 400;

  /// Extra server pages allowed when filling a filtered pool
  /// (`AO:src/features/algorithm/candidates.ts:127`).
  static const int maxPoolTopups = 2;

  /// Diversity pass: W, and the performer/studio and tag limits
  /// (`AO:src/features/algorithm/selection.ts:35-40`).
  static const int diversityWindow = 5;
  static const int diversityMaxSame = 2;
  static const int diversityTagMaxSame = 3;

  /// Saved first-paint pages: hard age limit, reuse age, and the number of
  /// deliberate interactions after which they are regenerated
  /// (`AO:src/features/algorithm/signature.ts:11-17`).
  static const int coldCacheMaxAgeMs = 7 * 24 * 60 * 60 * 1000;
  static const int coldCacheRefreshAgeMs = 60 * 60 * 1000;
  static const int profileDriftThreshold = 3;

  /// Instant (device-local) first-paint cache age limit and storage key
  /// (`AO:src/features/algorithm/instantCache.ts:16-17`).
  static const int instantCacheMaxAgeMs = 7 * 24 * 60 * 60 * 1000;
  static const String instantCacheKey = 'stashFeed.instantCache';

  /// Saved state key (`AO:src/core/sync.ts:447-469`).
  static const String stateKey = 'algorithmState';

  /// Galleries with fewer images are dropped from ranking (`candidates.ts:177-180`).
  static const int defaultGalleryMinImages = 5;

  /// Session seeds are drawn from [0, this) (`AO:src/shared/utils.ts:31-33`).
  static const int sessionSeedRange = 100000000;

  static const double msPerDay = 86400000;
}
