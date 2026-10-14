/// The duplicate finder's rules (D5), as the Stash web UI's
/// `SceneDuplicateChecker` has them: search accuracy and duration
/// options, group order, and the "Select" helpers that tick every scene
/// of a group except the one to keep.
///
/// Costs: G groups of at most K scenes (K is small, usually 2–4), F files
/// per scene: every helper is O(Σ K·F).
library;

import '../../../data/repos/entities/entity_repositories.dart'
    show DuplicateFile, DuplicateScene;

/// Search accuracy: the largest perceptual-hash distance a pair may have.
enum DuplicateAccuracy {
  exact(0),
  high(4),
  medium(8),
  low(10);

  const DuplicateAccuracy(this.distance);

  final int distance;
}

/// Largest duration difference between duplicates, in seconds; [any]
/// matches every duration (-1). The web UI's default is 1 s.
enum DuplicateDuration {
  any(-1),
  equal(0),
  one(1),
  five(5),
  ten(10);

  const DuplicateDuration(this.seconds);

  final double seconds;
}

/// How the "Select" menu picks the scenes to tick in each group.
enum DuplicatePick {
  /// Every scene but the one with the largest file.
  allButLargestFile,

  /// Every scene but the one with the most pixels (groups whose scenes
  /// all have the same resolution are left alone).
  allButLargestResolution,

  /// Every scene but the one with the oldest file.
  keepOldest,

  /// Every scene but the one with the newest file.
  keepNewest,
}

/// Groups largest first (sum of every file of every scene), the web
/// UI's order. Ties keep the server's order.
List<List<DuplicateScene>> sortDuplicateGroups(
  List<List<DuplicateScene>> groups,
) {
  int size(List<DuplicateScene> g) {
    int n = 0;
    for (final DuplicateScene s in g) {
      n += s.totalBytes;
    }
    return n;
  }

  final List<(int, int, List<DuplicateScene>)> keyed =
      <(int, int, List<DuplicateScene>)>[
        for (int i = 0; i < groups.length; i++) (size(groups[i]), i, groups[i]),
      ];
  keyed.sort(
    ((int, int, List<DuplicateScene>) a, (int, int, List<DuplicateScene>) b) =>
        a.$1 != b.$1 ? b.$1.compareTo(a.$1) : a.$2.compareTo(b.$2),
  );
  return <List<DuplicateScene>>[
    for (final (int, int, List<DuplicateScene>) k in keyed) k.$3,
  ];
}

/// Whether every scene of [group] has the same first-file video codec.
bool codecsMatch(List<DuplicateScene> group) =>
    <String?>{for (final DuplicateScene s in group) s.primary?.videoCodec}
        .length ==
    1;

bool _sameResolution(List<DuplicateScene> group) =>
    <int>{for (final DuplicateScene s in group) s.primary?.pixels ?? 0}
        .length ==
    1;

int _largestFile(DuplicateScene s) {
  int n = 0;
  for (final DuplicateFile f in s.files) {
    if (f.sizeBytes > n) n = f.sizeBytes;
  }
  return n;
}

int _largestPixels(DuplicateScene s) {
  int n = 0;
  for (final DuplicateFile f in s.files) {
    if (f.pixels > n) n = f.pixels;
  }
  return n;
}

/// The scene of [group] to keep for [pick]; null when [pick] leaves the
/// group alone.
DuplicateScene? duplicateKeeper(
  List<DuplicateScene> group,
  DuplicatePick pick,
) {
  if (group.isEmpty) return null;
  switch (pick) {
    case DuplicatePick.allButLargestFile:
      return group.reduce(
        (DuplicateScene a, DuplicateScene b) =>
            _largestFile(b) > _largestFile(a) ? b : a,
      );
    case DuplicatePick.allButLargestResolution:
      if (_sameResolution(group)) return null;
      return group.reduce(
        (DuplicateScene a, DuplicateScene b) =>
            _largestPixels(b) > _largestPixels(a) ? b : a,
      );
    case DuplicatePick.keepOldest:
    case DuplicatePick.keepNewest:
      final bool oldest = pick == DuplicatePick.keepOldest;
      DuplicateScene? keep;
      DateTime? best;
      for (final DuplicateScene s in group) {
        for (final DuplicateFile f in s.files) {
          if (best == null ||
              (oldest ? f.modTime.isBefore(best) : f.modTime.isAfter(best))) {
            best = f.modTime;
            keep = s;
          }
        }
      }
      return keep;
  }
}

/// Ids to tick for [pick] over [groups]: every scene but the keeper of
/// each group. With [onlyMatchingCodecs], groups whose codecs differ are
/// left alone (the web UI's "Only select if all codecs match").
Set<String> duplicatePickIds(
  List<List<DuplicateScene>> groups,
  DuplicatePick pick, {
  required bool onlyMatchingCodecs,
}) {
  final Set<String> out = <String>{};
  for (final List<DuplicateScene> g in groups) {
    if (onlyMatchingCodecs && !codecsMatch(g)) continue;
    final DuplicateScene? keep = duplicateKeeper(g, pick);
    if (keep == null) continue;
    for (final DuplicateScene s in g) {
      if (!identical(s, keep)) out.add(s.id);
    }
  }
  return out;
}

/// The ids of a merge started from [target] in [group]: [target] first
/// (the one kept), then the group's ticked scenes, or every other scene
/// of the group when none is ticked (web UI `onMergeClicked`).
List<String> duplicateMergeIds(
  List<DuplicateScene> group,
  DuplicateScene target,
  Set<String> ticked,
) {
  final List<String> picked = <String>[
    for (final DuplicateScene s in group)
      if (s.id != target.id && ticked.contains(s.id)) s.id,
  ];
  return <String>[
    target.id,
    if (picked.isNotEmpty)
      ...picked
    else
      for (final DuplicateScene s in group)
        if (s.id != target.id) s.id,
  ];
}
