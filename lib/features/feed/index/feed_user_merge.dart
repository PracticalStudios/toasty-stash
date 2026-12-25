/// Merge of two servers' Feed user files (multi-address, A9): the same
/// Stash was saved twice (two addresses), so the survivor's file takes what
/// the merged server's file holds (likes, More / Less, For you learning,
/// shown history) and loses nothing either file had.
///
/// Rules for the state JSON ([mergeFeedStateJson]), survivor = S, merged =
/// L:
/// * `likedItems`, `mehItems`: union, S's entries first, then L's new
///   ones. An item in both lists after the union stays in the one S had it
///   in (S wins a conflict between a like and a More / Less).
/// * `recentlyShown`: union (S first), cut to the last `maxRecentlyShown`
///   (500 when unset) entries of S's settings.
/// * the learning (`overlay`, `likeEvidence`, `feedInteractions`): the
///   side with more `feedInteractions`, else S; the three always travel
///   together (they only make sense as one).
/// * everything else (`settings`, `version`, `cachedProfile`, `coldCache`,
///   `lastUpdated`, `dbState`, unknown top-level keys): S wins; a key S
///   lacks (or holds as null) is taken from L.
///
/// The merge is idempotent: merging L into the result again changes
/// nothing, so an interrupted run can simply run again.
///
/// The file is written like the one-time legacy copy ([importLegacyFeedState]
/// in `feed_user_store.dart`): into `<user file>.importing`, read back,
/// then renamed over S's file; the rename is the commit. Before it S's file
/// is untouched; after it the file is complete. Nothing here is ever
/// dropped: L's file is left where it is (the caller deletes it after it
/// has read the result back).
///
/// Cost: both files are about 70 KB; one row of tens of KB is read from
/// each and one written.
///
/// Neither file may be open in a running Feed while this runs: the open
/// handle would keep writing the old file. The caller closes both servers'
/// Feeds first.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../../../core/logging.dart';
import '../engine/feed_engine.dart' show FeedConstants, jsJsonEncode;
import 'feed_index_database.dart';
import 'feed_user_store.dart';

/// What [mergeFeedUserFiles] did.
enum FeedUserMergeResult {
  /// The merged server has no user file: nothing to take.
  nothingToMerge,

  /// Survivor's file already holds everything: not rewritten.
  unchanged,

  /// Survivor's file was replaced by the merged result.
  merged,
}

/// Fault point for tests: called with a label right before each step of the
/// file write (`built`, `verified`, `renamed`). A throw there simulates a
/// crash at that point.
typedef FeedMergeFault = FutureOr<void> Function(String point);

/// The state JSON of [survivor] and [merged] merged by the rules above.
/// Either may be null or not JSON; an unusable side is ignored. Null when
/// neither side is usable.
String? mergeFeedStateJson(String? survivor, String? merged) {
  final Map<String, Object?>? s = _parseState(survivor);
  final Map<String, Object?>? l = _parseState(merged);
  if (s == null && l == null) return survivor ?? merged;
  if (l == null) return survivor;
  if (s == null) return merged;

  final Map<String, Object?> out = <String, Object?>{...s};

  // Likes and More / Less: S's entries first; a conflict stays with S.
  final List<String> sLiked = _strings(s['likedItems']);
  final List<String> sMeh = _strings(s['mehItems']);
  final Set<String> sLikedSet = sLiked.toSet();
  final Set<String> sMehSet = sMeh.toSet();
  final List<String> liked = <String>[...sLiked];
  final Set<String> likedSeen = sLikedSet.toSet();
  for (final String k in _strings(l['likedItems'])) {
    if (sMehSet.contains(k)) continue;
    if (likedSeen.add(k)) liked.add(k);
  }
  final List<String> meh = <String>[...sMeh];
  final Set<String> mehSeen = sMehSet.toSet();
  for (final String k in _strings(l['mehItems'])) {
    if (sLikedSet.contains(k)) continue;
    if (mehSeen.add(k)) meh.add(k);
  }
  if (s.containsKey('likedItems') || liked.isNotEmpty) {
    out['likedItems'] = liked;
  }
  if (s.containsKey('mehItems') || meh.isNotEmpty) out['mehItems'] = meh;

  // Shown history: union, S first, the last cap kept.
  final List<String> shown = <String>[];
  final Set<String> shownSeen = <String>{};
  for (final String k in <String>[
    ..._strings(s['recentlyShown']),
    ..._strings(l['recentlyShown']),
  ]) {
    if (shownSeen.add(k)) shown.add(k);
  }
  final int cap = _historyCap(s['settings']);
  final List<String> keptShown = shown.length > cap
      ? shown.sublist(shown.length - cap)
      : shown;
  if (s.containsKey('recentlyShown') || keptShown.isNotEmpty) {
    out['recentlyShown'] = keptShown;
  }

  // The learning travels as one: whoever has more interactions.
  if (_interactions(l) > _interactions(s)) {
    for (final String k in _learningKeys) {
      if (l.containsKey(k)) {
        out[k] = l[k];
      } else {
        out.remove(k);
      }
    }
  }

  // Anything S lacks (or holds as null) comes from L.
  for (final MapEntry<String, Object?> e in l.entries) {
    if (_learningKeys.contains(e.key) ||
        e.key == 'likedItems' ||
        e.key == 'mehItems' ||
        e.key == 'recentlyShown') {
      continue;
    }
    if (out[e.key] == null && e.value != null) out[e.key] = e.value;
  }
  // Nothing new from L: S's own text, byte for byte.
  if (jsonEncode(out) == jsonEncode(s)) return survivor;
  return jsJsonEncode(out);
}

const List<String> _learningKeys = <String>[
  'overlay',
  'likeEvidence',
  'feedInteractions',
];

int _interactions(Map<String, Object?> m) {
  final Object? v = m['feedInteractions'];
  return v is num ? v.toInt() : 0;
}

int _historyCap(Object? settings) {
  if (settings is Map) {
    final Object? v = settings['maxRecentlyShown'];
    if (v is num && v.toInt() > 0) return v.toInt();
  }
  return FeedConstants.maxRecentlyShownDefault;
}

List<String> _strings(Object? v) => v is List
    ? <String>[
        for (final Object? e in v)
          if (e != null) e.toString(),
      ]
    : <String>[];

Map<String, Object?>? _parseState(String? text) {
  if (text == null || text.isEmpty) return null;
  try {
    final Object? j = jsonDecode(text);
    if (j is! Map) return null;
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> e in j.entries) '${e.key}': e.value,
    };
  } on FormatException {
    return null;
  }
}

/// Merges the user file of [mergedId] into the one of [survivorId] in
/// [directory] (default: the Feed folder). See the library comment.
///
/// A file that is damaged (a corruption message) counts as holding nothing,
/// as the Feed's own open does (it keeps its `.damaged` copy); any other
/// read error throws and nothing is written, so a later run tries again.
Future<FeedUserMergeResult> mergeFeedUserFiles(
  String survivorId,
  String mergedId, {
  Directory? directory,
  RedactingLogger? log,
  FeedMergeFault? fault,
}) async {
  final Directory dir = await feedFilesFolder(directory);
  final File from = feedUserFile(dir, mergedId);
  final File into = feedUserFile(dir, survivorId);
  // A server not opened since the user file came in still has its
  // likes and learning in its old index. That state moves to its own user
  // file first (the Feed's own one-time copy, idempotent and crash-safe),
  // so the merge sees it and the index pick cannot drop it with the index.
  for (final String id in <String>[survivorId, mergedId]) {
    final File index = File(
      '${dir.path}${Platform.pathSeparator}${feedIndexFileName(id)}',
    );
    if (!await feedUserFile(dir, id).exists() && await index.exists()) {
      await importLegacyFeedState(dir, id, log: log);
    }
  }
  if (!await from.exists()) return FeedUserMergeResult.nothingToMerge;

  final Map<String, String> l = await _readRows(from, log ?? logger);
  final Map<String, String> s = await into.exists()
      ? await _readRows(into, log ?? logger)
      : <String, String>{};

  final Map<String, String> merged = <String, String>{...s};
  for (final MapEntry<String, String> e in l.entries) {
    merged.putIfAbsent(e.key, () => e.value);
  }
  final String? state = mergeFeedStateJson(
    s[FeedConstants.stateKey],
    l[FeedConstants.stateKey],
  );
  if (state != null) merged[FeedConstants.stateKey] = state;

  if (await into.exists() && _sameRows(s, merged)) {
    return FeedUserMergeResult.unchanged;
  }

  final File tmp = File('${into.path}$feedUserImportSuffix');
  await deleteFeedIndexFiles(tmp); // a crashed earlier attempt
  final FeedUserDatabase db = _openPlain(tmp);
  try {
    await db.transaction(() async {
      for (final MapEntry<String, String> e in merged.entries) {
        await db.customStatement(
          'INSERT OR REPLACE INTO user_state (key, value) VALUES (?, ?)',
          <Object>[e.key, e.value],
        );
      }
    });
  } finally {
    await closeFeedDatabaseQuietly(db);
  }
  await fault?.call('built');
  final Map<String, String> check = await _readRows(tmp, log ?? logger);
  if (!_sameRows(check, merged)) {
    await deleteFeedIndexFiles(tmp);
    throw const FileSystemException('Merged Feed user file did not read back');
  }
  await fault?.call('verified');
  // The survivor's file was read through a connection that has closed, so
  // it holds no WAL; a stale one next to the new file would be applied to
  // it, so the companions go first. The main file is still intact until
  // the rename.
  for (final String suffix in feedFileCompanionSuffixes.skip(1)) {
    final File f = File('${into.path}$suffix');
    if (await f.exists()) await f.delete();
  }
  await _renameOver(tmp, into);
  await fault?.call('renamed');
  final Map<String, String> after = await _readRows(into, log ?? logger);
  if (!_sameRows(after, merged)) {
    throw const FileSystemException('Merged Feed user file did not read back');
  }
  (log ?? logger).info('Feed user data of a merged server joined');
  return FeedUserMergeResult.merged;
}

bool _sameRows(Map<String, String> a, Map<String, String> b) {
  if (a.length != b.length) return false;
  for (final MapEntry<String, String> e in a.entries) {
    if (b[e.key] != e.value) return false;
  }
  return true;
}

Future<void> _renameOver(File tmp, File target) async {
  for (int attempt = 1; ; attempt++) {
    try {
      await tmp.rename(target.path);
      return;
    } on FileSystemException {
      if (attempt >= 5) rethrow;
      await Future<void>.delayed(Duration(milliseconds: 200 * attempt));
    }
  }
}

/// The `user_state` rows of [file] (key to value). A damaged file gives
/// none (see [mergeFeedUserFiles]); other errors throw. Opening and closing
/// through a connection also folds a leftover WAL into the main file.
Future<Map<String, String>> _readRows(File file, RedactingLogger log) async {
  final FeedUserDatabase db = _openPlain(file);
  try {
    final List<QueryRow> rows = await db
        .customSelect('SELECT key, value FROM user_state')
        .get();
    return <String, String>{
      for (final QueryRow r in rows)
        if (r.data['key'] is String && r.data['value'] is String)
          r.data['key'] as String: r.data['value'] as String,
    };
  } catch (e) {
    if (!isFeedCorruption(e)) rethrow;
    log.warn('Feed user file damaged; a merge reads it as empty');
    return <String, String>{};
  } finally {
    await closeFeedDatabaseQuietly(db);
  }
}

/// A user file opened without WAL work (the schema is created when the file
/// is new, `FeedUserDatabase.prepareUserSchema`).
FeedUserDatabase _openPlain(File file) => FeedUserDatabase(
  NativeDatabase.createInBackground(
    file,
    setup: (dynamic raw) =>
        raw.execute('PRAGMA busy_timeout=$feedBusyTimeoutMs'),
  ),
);
