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

/// Weight of the base profile in the blend: `0.3 + 0.7·exp(−n/1)`, where n is
/// the deliberate interaction count (not finite → 0).
double blendAlpha(num feedInteractions) {
  final n = feedInteractions.isFinite ? feedInteractions.toDouble() : 0.0;
  return 0.3 + 0.7 * math.exp(-n / FeedConstants.blendInteractions);
}

/// For every key in base ∪ overlay: `clamp(alpha·base + (1−alpha)·overlay,
/// −1, 1)` with missing values read as 0.
///
/// A performer or studio (not a tag) with a positive base value and an overlay
/// that is absent or not negative also keeps at least
/// `(alpha + (1−alpha)·max(confirmed², early²))·base`, where `confirmed`
/// (0..1) says how much the deliberate actions point where the play history
/// already points ([_confirmedByTags], [_recall]) and `early` is the same
/// judged against what the first few actions can reach ([_earlyConfirmed]).
/// Liking what you already watch touches only
/// the liked scenes' own performer and studio; without the floor the other
/// performers and studios of that kind of scene would fall to `alpha·base`
/// and the likes would show you less of it. Likes of something else, or of a
/// history spread evenly over many kinds, confirm almost nothing and the
/// blend stays as it was. Without the base profile's performer and studio
/// lifts ([AffinityProfile.performerLifts]) nothing counts and there is no
/// floor.
///
/// The overlay is first reduced to what its likes single out
/// ([_singledOut]).
///
/// O(keys) time and memory.
AffinityProfile blendProfiles(
  AffinityProfile base,
  AffinityProfile overlay,
  num feedInteractions,
) {
  overlay = _singledOut(overlay, base.shares);
  final alpha = blendAlpha(feedInteractions);
  final confirmed = math.max(
    _confirmedByTags(base.tagAffinities, overlay.tagAffinities),
    math.max(
      _recall(base.performerAffinities, overlay.performerAffinities,
          lifts: base.performerLifts),
      _recall(base.studioAffinities, overlay.studioAffinities,
          lifts: base.studioLifts),
    ),
  );
  // Few actions cannot cover much of a history, so with one or two likes the
  // coverage is judged against what that many actions could cover.
  final early = _earlyConfirmed(base.tagAffinities, overlay.tagAffinities,
      base.shares.tags, overlay.evidence.actions.length);
  final kept = alpha +
      (1 - alpha) * math.max(confirmed * confirmed, early * early);
  return AffinityProfile(
    tagAffinities: _blendMaps(base.tagAffinities, overlay.tagAffinities, alpha),
    performerAffinities: _blendMaps(
        base.performerAffinities, overlay.performerAffinities, alpha, kept),
    studioAffinities: _blendMaps(
        base.studioAffinities, overlay.studioAffinities, alpha, kept),
    historyShare: alpha,
  );
}

/// The overlay with each positive value scaled by how far the recorded
/// actions ([LikeEvidence]) single its entity out (D231). A like raises
/// everything on the liked item and a value is clamped to 1, so without this
/// the tags that liked items happen to share with the one they were liked
/// for, and the tags on half the library, end as strong as that one; a
/// scene's tag signal is its best tag, so they lift most of the library and
/// more likes show less of what was liked.
///
/// Each class (tags, performers, studios) on its own, over the actions `i`
/// (strength `s_i`) and their total `W`:
///
/// 1. `r_e = max(0, c_e − W × share_e)`: how far the actions that carried
///    `e` (summed strength `c_e`) go beyond its share of the library
///    ([LibraryShares]); 0 for a value of 0 or less.
/// 2. Each action is explained by its strongest entity, `M_i = max r` over
///    what it carried, and credits `e` with `s_i (r_e + s_i) / (M_i + s_i)`:
///    in full when `e` is that entity or nothing on it stands out yet, and
///    little when `e` only came along with a much stronger one (the
///    action's own strength is the prior, so no new constant).
/// 3. `v_e` = that credit less what an entity of `e`'s share would get by
///    chance under the same rule (`share_e × Σ s_i (r_e + s_i) /
///    (max(M_i, r_e) + s_i)`), at least 0.
/// 4. The value is scaled by `v_e / L_e`, at most 1, where `L_e` is the
///    credit-weighted mean, over the actions that credited `e`, of the
///    largest `v` on the action (never under one action's strength). So `e`
///    is measured against the strongest thing on its own likes, not against
///    the user's main taste: a second, smaller taste counts in full from its
///    own few likes, while a tag that came along with a stronger one, a tag
///    on most of the library and an entity liked only once fall away.
///
/// Values of 0 or less (Less like this, meh), entities no recorded action
/// carried (older likes, passive nudges), and an overlay with no recorded
/// action are left as they are.
///
/// O(A × E + S × A) time for A actions with E entities each and S of their
/// entities with a library share; memory O(A + entities).
AffinityProfile _singledOut(AffinityProfile overlay, LibraryShares shares) {
  final actions = overlay.evidence.actions;
  if (actions.isEmpty) return overlay;
  return AffinityProfile(
    tagAffinities: _singledClass(
        overlay.tagAffinities, actions, (a) => a.tags, shares.tags),
    performerAffinities: _singledClass(overlay.performerAffinities, actions,
        (a) => a.performers, shares.performers),
    studioAffinities: _singledClass(
        overlay.studioAffinities, actions, (a) => [?a.studio], shares.studios,
        oneEach: true),
    evidence: overlay.evidence,
  );
}

/// [_singledOut] for one class. With [oneEach] (studios: one per item) an
/// entity of the class cannot come along with another one, so its chance is
/// simply `share × W`.
Map<String, double> _singledClass(
  Map<String, double> values,
  List<LikeAction> actions,
  List<String> Function(LikeAction) idsOf,
  Map<String, double> shares, {
  bool oneEach = false,
}) {
  final n = actions.length;
  // Entities as indexes, so the passes below are over plain lists.
  final index = <String, int>{};
  final names = <String>[];
  final s = List<double>.filled(n, 0);
  final on = List<List<int>>.filled(n, const []);
  var total = 0.0;
  for (var i = 0; i < n; i++) {
    s[i] = actions[i].strength;
    total += s[i];
    final ids = <int>[];
    for (final id in idsOf(actions[i])) {
      final k = index.putIfAbsent(id, () {
        names.add(id);
        return names.length - 1;
      });
      if (!ids.contains(k)) ids.add(k);
    }
    on[i] = ids;
  }
  final count = names.length;
  final share = List<double>.generate(count, (k) {
    final v = shares[names[k]] ?? 0;
    return v.isFinite ? clampNum(v, 0, 1).toDouble() : 0.0;
  });
  // 1. Carried strength and the excess over chance.
  final carried = List<double>.filled(count, 0);
  for (var i = 0; i < n; i++) {
    for (final k in on[i]) {
      carried[k] += s[i];
    }
  }
  final r = List<double>.generate(
      count,
      (k) => (values[names[k]] ?? 0) <= 0
          ? 0.0
          : math.max(0.0, carried[k] - total * share[k]));
  // 2. Each action's strongest entity, and the credit it gives.
  final m = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    for (final k in on[i]) {
      if (r[k] > m[i]) m[i] = r[k];
    }
  }
  final credit = List<double>.filled(count, 0);
  for (var i = 0; i < n; i++) {
    for (final k in on[i]) {
      credit[k] += s[i] * (r[k] + s[i]) / (m[i] + s[i]);
    }
  }
  // 3. Less what its share would get by chance: per action, s when the
  // entity would be its strongest, else `r·a + b` with `a = s / (M + s)`,
  // `b = s² / (M + s)`; summed by binary search over the actions sorted by
  // M, so each entity costs O(log n).
  final order = List<int>.generate(n, (i) => i)
    ..sort((x, y) => m[x].compareTo(m[y]));
  final sortedM = [for (final i in order) m[i]];
  final sBelow = List<double>.filled(n + 1, 0);
  final aAbove = List<double>.filled(n + 1, 0);
  final bAbove = List<double>.filled(n + 1, 0);
  for (var j = 0; j < n; j++) {
    sBelow[j + 1] = sBelow[j] + s[order[j]];
  }
  for (var j = n - 1; j >= 0; j--) {
    final i = order[j];
    aAbove[j] = aAbove[j + 1] + s[i] / (m[i] + s[i]);
    bAbove[j] = bAbove[j + 1] + s[i] * s[i] / (m[i] + s[i]);
  }
  final v = List<double>.filled(count, 0);
  for (var k = 0; k < count; k++) {
    var chance = 0.0;
    if (share[k] > 0) {
      if (oneEach) {
        chance = share[k] * total;
      } else {
        var lo = 0, hi = n; // first action with M > r
        while (lo < hi) {
          final mid = (lo + hi) >> 1;
          if (sortedM[mid] <= r[k]) {
            lo = mid + 1;
          } else {
            hi = mid;
          }
        }
        chance = share[k] * (sBelow[lo] + r[k] * aAbove[lo] + bAbove[lo]);
      }
    }
    v[k] = math.max(0.0, credit[k] - chance);
  }
  // 4. Against the strongest entity of its own actions.
  final against = List<double>.filled(count, 0);
  for (var i = 0; i < n; i++) {
    var top = s[i];
    for (final k in on[i]) {
      if (v[k] > top) top = v[k];
    }
    for (final k in on[i]) {
      against[k] += s[i] * (r[k] + s[i]) / (m[i] + s[i]) * top;
    }
  }
  return {
    for (final MapEntry(:key, value: o) in values.entries)
      key: () {
        final k = index[key];
        return o <= 0 || k == null
            ? o
            : o * _ratio(v[k] * credit[k], against[k]);
      }(),
  };
}

/// [part] / [whole] in 0..1; 1 when that is not a number.
double _ratio(double part, double whole) {
  final q = part / whole;
  return q.isFinite ? clampNum(q, 0, 1) : 1;
}

/// Share of the strongest base entries (weight `affinity⁴`, so incidental
/// ones count for almost nothing) that carry a positive overlay (counted up
/// to 1), 0..1; no base → 0. With [lifts] (performers and studios), an entry
/// also weighs `lift − 1` (0..1; a missing lift reads as 1): one that is
/// played no more than any scene (a studio on most of the library, the only
/// performer there is) says nothing about taste and confirms nothing, one
/// whose plays are twice its share of the library confirms fully.
double _recall(
  Map<String, double> base,
  Map<String, double> overlay, {
  Map<String, double>? lifts,
}) {
  var total = 0.0, covered = 0.0;
  base.forEach((key, b) {
    if (b <= 0) return;
    final w = math.pow(b, 4).toDouble();
    total += w;
    final o = overlay[key] ?? 0;
    if (o <= 0) return;
    final telling =
        lifts == null ? 1.0 : clampNum((lifts[key] ?? 1) - 1, 0, 1);
    covered += w * telling * math.min(o, 1.0);
  });
  return total == 0 ? 0 : covered / total;
}

/// [_recall] of the tags times the share of the overlay's strongest tags
/// (weight `overlay⁸`) that are strong in the history. The second factor is
/// what tells likes of the user's own kind from likes of another kind when one
/// tag sits on every scene the history has. Tags alone are not enough once
/// many likes have raised many incidental tags, hence the max with the
/// performer and studio recall in [blendProfiles].
double _confirmedByTags(
    Map<String, double> base, Map<String, double> overlay) {
  var weight = 0.0, strong = 0.0;
  overlay.forEach((key, o) {
    if (o <= 0) return;
    final w = math.pow(math.min(o, 1.0), 8).toDouble();
    final b = base[key] ?? 0;
    weight += w;
    if (b > 0) strong += w * math.pow(b, 4);
  });
  return weight == 0 ? 0 : _recall(base, overlay) * strong / weight;
}

/// What the first likes confirm of the history's tags: [_recall] times the
/// share of the overlay's strong tags (weight `overlay⁸`) that are at least
/// half as strong in the history as its strongest tag (tags on half the
/// library or more left out; the share is soft, `min(1, b / (0.5·top))`, so
/// a tag below half still gets partial credit), judged against the
/// coverage [actions] actions can reach (`0.15` each). There is no cutoff:
/// past about 7 likes the reach exceeds 1 and the term fades as 1/n, so
/// [_confirmedByTags] takes over without a step. Without it the floor of
/// [blendProfiles] is 0.08 at one like and 0.98 at two, and the first like of
/// what a user mostly watches shows them less of it. 0..1.
double _earlyConfirmed(Map<String, double> base, Map<String, double> overlay,
    Map<String, double> shares, int actions) {
  if (actions <= 0) return 0;
  // A tag on half the library or more says nothing about taste.
  bool tells(String key) => (shares[key] ?? 0) < 0.5;
  base = {
    for (final e in base.entries)
      if (tells(e.key)) e.key: e.value,
  };
  overlay = {
    for (final e in overlay.entries)
      if (tells(e.key)) e.key: e.value,
  };
  var top = 0.0;
  for (final b in base.values) {
    if (b > top) top = b;
  }
  if (top <= 0) return 0;
  var weight = 0.0, strong = 0.0;
  overlay.forEach((key, o) {
    if (o <= 0) return;
    final w = math.pow(math.min(o, 1.0), 8).toDouble();
    weight += w;
    strong += w * math.min(1.0, (base[key] ?? 0) / (0.5 * top));
  });
  if (weight == 0) return 0;
  final reach = actions * 0.15;
  return math.min(1.0, _recall(base, overlay) * strong / weight / reach);
}

/// [floor] is the share of a positive base value that stays while the overlay
/// is absent or not negative (0 = no floor).
Map<String, double> _blendMaps(
  Map<String, double> base,
  Map<String, double> overlay,
  double alpha, [
  double floor = 0,
]) {
  final out = <String, double>{};
  for (final key in {...base.keys, ...overlay.keys}) {
    final b = base[key] ?? 0;
    final o = overlay[key] ?? 0;
    var v = alpha * b + (1 - alpha) * o;
    if (b > 0 && o >= 0) v = math.max(v, floor * b);
    out[key] = clampNum(v, -1, 1);
  }
  return out;
}
