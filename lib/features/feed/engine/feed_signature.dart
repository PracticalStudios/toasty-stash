/// Cache signature keys and saved-page freshness rules (spec §9.9, §11.1–11.2,
/// `AO:src/features/algorithm/signature.ts`, `pool.ts:39-53`).
library;

import 'feed_constants.dart';
import 'feed_math.dart';
import 'feed_settings.dart';
import 'feed_state.dart';

/// JSON of everything that changes ranked output:
/// `[sort, filterMode, search || "", discoverVsFamiliar, sceneMix, galleryMix,
/// galleryMinImages, advancedWeights, sceneFilter ?? null,
/// galleryFilter ?? null, maxRecentlyShown ?? 500]`. The first three entries
/// are the "control prefix" read by the instant cache. When a filter cannot be
/// written as JSON the result is `[sort, filterMode, search, "__sig_error__"]`,
/// which never equals a normal signature. Filters are embedded as JSON values,
/// as in the add-on (DIVERGENCES D23).
String computeSignature(
  FeedSettings settings, {
  required String sort,
  required String filterMode,
  Object? sceneFilter,
  Object? galleryFilter,
  String? search,
}) {
  final s = search ?? '';
  try {
    return jsJsonEncode([
      sort,
      filterMode,
      s,
      settings.discoverVsFamiliar,
      settings.sceneMix,
      settings.galleryMix,
      settings.galleryMinImages,
      settings.advancedWeights.toJson(),
      sceneFilter,
      galleryFilter,
      settings.maxRecentlyShown,
      settings.forYou.rankingJson(),
    ]);
  } on Object {
    return jsJsonEncode([sort, filterMode, s, '__sig_error__']);
  }
}

/// Can [record] be painted for [signature]? It must exist, have a non-empty
/// page, match the signature, and be 0..7 days old.
bool isColdCacheUsable(ColdCacheRecord? record, String signature, int nowMs) {
  if (record == null || record.pages.isEmpty) return false;
  if (record.signature != signature) return false;
  final created = parseJsDateMs(record.createdAt);
  if (created == null) return false;
  final age = nowMs - created;
  if (age < 0 || age > FeedConstants.coldCacheMaxAgeMs) return false;
  return record.pages.any((p) => p.isNotEmpty);
}

/// Should the saved pages be regenerated in the background? Yes when not
/// usable, when the index version changed, after 3 or more deliberate
/// interactions since they were made, or when older than 1 hour.
bool coldCacheNeedsBackgroundRefresh(
  ColdCacheRecord? record,
  String signature, {
  required String? indexVersion,
  required int feedInteractions,
  required int nowMs,
}) {
  if (!isColdCacheUsable(record, signature, nowMs)) return true;
  final r = record!;
  if (r.indexVersion != (indexVersion ?? '')) return true;
  if (feedInteractions - r.profileVersion >= FeedConstants.profileDriftThreshold) {
    return true;
  }
  final age = nowMs - parseJsDateMs(r.createdAt)!;
  return age > FeedConstants.coldCacheRefreshAgeMs;
}

/// Hard constraints on the candidate set: filter mode, sidebar filters,
/// search, and the gallery image minimum.
final class FeedConstraints {
  const FeedConstraints({
    this.filterMode = FeedFilterMode.all,
    this.sceneFilter,
    this.galleryFilter,
    this.search = '',
    this.galleryMinImages = FeedConstants.defaultGalleryMinImages,
  });

  /// Constraints from [settings] (filter mode and gallery minimum) plus the
  /// current sidebar filters and search.
  factory FeedConstraints.fromSettings(
    FeedSettings settings, {
    Object? sceneFilter,
    Object? galleryFilter,
    String? search,
  }) =>
      FeedConstraints(
        filterMode: settings.filterMode,
        sceneFilter: sceneFilter,
        galleryFilter: galleryFilter,
        search: search ?? '',
        galleryMinImages: settings.galleryMinImages,
      );

  final FeedFilterMode filterMode;

  /// Server scene / gallery filter objects (JSON-like), or null.
  final Object? sceneFilter;
  final Object? galleryFilter;
  final String search;
  final int galleryMinImages;

  /// True when a sidebar filter or a search is set; the ranked feed then
  /// reads candidates from the server instead of the local index.
  bool get active =>
      sceneFilter != null || galleryFilter != null || search.isNotEmpty;
}

/// Candidate pool key: JSON of `[filterMode, sceneFilter, galleryFilter,
/// search, galleryMinImages]`. Sort changes do not change it.
String computePoolKey(FeedConstraints c) {
  try {
    return jsJsonEncode([
      c.filterMode.name,
      c.sceneFilter,
      c.galleryFilter,
      c.search,
      c.galleryMinImages,
    ]);
  } on Object {
    return jsJsonEncode([c.filterMode.name, '__key_error__']);
  }
}
