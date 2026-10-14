/// Taste profile: base profile from play history, and its blend with the
/// learned overlay (spec §9.3–9.4, `AO:src/features/algorithm/profile.ts`).
library;

import 'dart:math' as math;

import 'feed_constants.dart';
import 'feed_math.dart';
import 'feed_models.dart';

/// Build the base profile from played scenes.
///
/// Each row with a parseable last-played date adds `0.5^(days/30)` to each of
/// its tags, performers, and its studio (keys as strings); rows with a missing
/// or unparseable date add nothing. Each map is then divided by
/// `max(largest value, 1)` and clamped to 0..1.
///
/// O(R × F) time and O(distinct keys) memory, where R ≤ 1000 profile rows and
/// F is the tags + performers per row.
AffinityProfile buildBaseProfileFromData(List<ProfileRow> rows, int nowMs) {
  final tags = <String, double>{};
  final performers = <String, double>{};
  final studios = <String, double>{};
  for (final row in rows) {
    final last = row.lastPlayedAt;
    if (last == null || last.isEmpty) continue;
    final days = daysSince(last, nowMs);
    if (days == null) continue;
    final w = exponentialDecay(days, FeedConstants.profileHalfLifeDays);
    for (final id in row.tagIds) {
      tags.update('$id', (v) => v + w, ifAbsent: () => w);
    }
    for (final id in row.performerIds) {
      performers.update('$id', (v) => v + w, ifAbsent: () => w);
    }
    final sid = row.studioId;
    if (sid != null) studios.update('$sid', (v) => v + w, ifAbsent: () => w);
  }
  _normalize(tags);
  _normalize(performers);
  _normalize(studios);
  return AffinityProfile(
    tagAffinities: tags,
    performerAffinities: performers,
    studioAffinities: studios,
  );
}

void _normalize(Map<String, double> map) {
  if (map.isEmpty) return;
  final divisor = math.max(map.values.reduce(math.max), 1.0);
  for (final k in map.keys.toList()) {
    map[k] = clampNum(map[k]! / divisor, 0, 1);
  }
}

/// Weight of the base profile in the blend: `0.3 + 0.7·exp(−n/30)`, where n is
/// the deliberate interaction count (not finite → 0).
double blendAlpha(num feedInteractions) {
  final n = feedInteractions.isFinite ? feedInteractions.toDouble() : 0.0;
  return 0.3 + 0.7 * math.exp(-n / 30);
}

/// For every key in base ∪ overlay: `clamp(alpha·base + (1−alpha)·overlay,
/// −1, 1)` with missing values read as 0.
///
/// O(keys) time and memory.
AffinityProfile blendProfiles(
  AffinityProfile base,
  AffinityProfile overlay,
  num feedInteractions,
) {
  final alpha = blendAlpha(feedInteractions);
  return AffinityProfile(
    tagAffinities: _blendMaps(base.tagAffinities, overlay.tagAffinities, alpha),
    performerAffinities:
        _blendMaps(base.performerAffinities, overlay.performerAffinities, alpha),
    studioAffinities:
        _blendMaps(base.studioAffinities, overlay.studioAffinities, alpha),
  );
}

Map<String, double> _blendMaps(
  Map<String, double> base,
  Map<String, double> overlay,
  double alpha,
) {
  final out = <String, double>{};
  for (final key in {...base.keys, ...overlay.keys}) {
    final b = base[key] ?? 0;
    final o = overlay[key] ?? 0;
    out[key] = clampNum(alpha * b + (1 - alpha) * o, -1, 1);
  }
  return out;
}
