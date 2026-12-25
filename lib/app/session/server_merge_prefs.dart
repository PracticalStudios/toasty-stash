/// The preference side of a server merge (multi-address, A8): the merge
/// journal and the merge of the light preferences kept under
/// `servers/<id>/` (shared_preferences).
///
/// Rules (spec 3.3), survivor = S, merged = L:
/// * a key only L has is copied to S as it is (same type);
/// * a key both have: lists are united, S's entries first, with the
///   caps the app keeps for each list (search history 20, recent scenes
///   20, recent galleries 50, recent tags 20); the two lists that carry
///   a time (recent scenes, recent galleries) are ordered newest first,
///   because the app reads them that way; a plain list of strings
///   (`List<String>` preference) is united without a cap;
/// * every other key (Feed instant cache, play queue, sort memory, hub
///   modules, edit drafts, image filters, playlists, Reels settings,
///   identity, fingerprint, the dismissed version notice): S wins.
///
/// Every step is idempotent: running the merge again over its own result
/// changes nothing, so a run that was interrupted at any key can run
/// again. Nothing of L is removed here (the retire step wipes L's keys
/// after the whole merge has been read back).
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/connection/server_registry.dart';
import 'address_in_use.dart' show AddressMemory;
import '../../features/browse/hub/recent_galleries.dart'
    show recentGalleriesCap;
import '../../features/edit/data/recent_tags.dart' show RecentTagStore;
import '../../features/search/data/recent_scenes.dart' show recentScenesMax;
import '../../features/search/data/search_history.dart' show searchHistoryMax;

/// Preference key of the merge journal. Outside every server's prefix, so a
/// wipe of a server's preferences never removes it.
const String mergeJournalKey = 'champ.merge.v1';

/// Preference key counting the runs of the saved journal that did not
/// finish; removed with the journal.
const String mergeAttemptsKey = 'champ.merge.attempts.v1';

/// Runs a journal gets before it is given up: about five app
/// starts, enough for a passing failure (a cold Keystore, a busy file).
const int kMergeAttempts = 5;

/// Prefix of the background Feed work's failed-run counters
/// (`feed_work_failed_<task>:<serverId>`, `feed_index_worker.dart`).
const String feedWorkFailedPrefix = 'feed_work_failed_';

/// The unfinished merge: [from] (the merged server L) goes into [into]
/// (the survivor S). [step] is the first step that still has to run (the
/// steps before it are done and read back); [wasActive] records that L was
/// the active server when the merge began, so a repeated registry step
/// still moves the active choice.
class MergeJournal {
  const MergeJournal({
    required this.from,
    required this.into,
    this.step = 0,
    this.wasActive = false,
  });

  final String from;
  final String into;
  final int step;
  final bool wasActive;

  MergeJournal atStep(int next) =>
      MergeJournal(from: from, into: into, step: next, wasActive: wasActive);

  String encode() => jsonEncode(<String, Object>{
    'from': from,
    'into': into,
    'step': step,
    'wasActive': wasActive,
  });

  /// Reads [encode]'s form; null for anything unusable.
  static MergeJournal? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final Object? j = jsonDecode(raw);
      if (j is! Map) return null;
      final Object? from = j['from'];
      final Object? into = j['into'];
      final Object? step = j['step'];
      if (from is! String || into is! String || from.isEmpty || into.isEmpty) {
        return null;
      }
      if (from == into) return null;
      return MergeJournal(
        from: from,
        into: into,
        step: step is int && step >= 0 ? step : 0,
        wasActive: j['wasActive'] == true,
      );
    } on FormatException {
      return null;
    }
  }
}

/// The saved journal, or null when none (or an unreadable one).
MergeJournal? readMergeJournal(SharedPreferences prefs) =>
    // A value of another type reads as unreadable (it was
    // a thrown error that froze every merge).
    MergeJournal.tryParse(
      prefs.get(mergeJournalKey) is String
          ? prefs.getString(mergeJournalKey)
          : null,
    );

/// Whether a journal key exists that [readMergeJournal] cannot read (it is
/// never trusted, and never silently dropped by this module).
bool mergeJournalUnreadable(SharedPreferences prefs) =>
    prefs.containsKey(mergeJournalKey) && readMergeJournal(prefs) == null;

Future<void> writeMergeJournal(SharedPreferences prefs, MergeJournal j) async {
  if (!await prefs.setString(mergeJournalKey, j.encode())) {
    throw StateError('could not save the merge journal');
  }
}

Future<void> clearMergeJournal(SharedPreferences prefs) async {
  await prefs.remove(mergeJournalKey);
}

/// Merges every preference under L's prefix into S's by the rules above.
/// Returns how many keys it changed (written or added).
///
/// [survivorPrimary]: S's primary address. L's "not
/// this server" marks are copied for every address except S's primary (that
/// one is never marked), so S never sends its key to an address the app had
/// proved was another server; a mark is never carried onto S's primary (it
/// cannot lock it out).
Future<int> mergeLightPrefs(
  SharedPreferences prefs,
  String survivorId,
  String mergedId, {
  String? survivorPrimary,
}) async {
  final String from = ServerRegistry.serverPrefix(mergedId);
  final String into = ServerRegistry.serverPrefix(survivorId);
  int changed = 0;
  for (final String key in prefs.getKeys().toList()..sort()) {
    if (!key.startsWith(from)) continue;
    final String suffix = key.substring(from.length);
    // The marks are copied by [_copyMarks] below.
    if (suffix == 'addr.excluded' || suffix == 'addr.excludedAt') continue;
    final Object? l = prefs.get(key);
    if (l == null) continue;
    final String target = '$into$suffix';
    final Object? s = prefs.get(target);
    if (s == null) {
      await _put(prefs, target, l);
      changed++;
      continue;
    }
    final Object? merged = _mergeValue(suffix, s, l);
    if (merged != null && !_sameValue(s, merged)) {
      await _put(prefs, target, merged);
      changed++;
    }
  }
  changed += await _copyMarks(prefs, survivorId, mergedId, survivorPrimary);
  return changed;
}

List<String> _list(SharedPreferences prefs, String key) {
  final Object? v = prefs.get(key);
  return v is List ? v.whereType<String>().toList() : const <String>[];
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Copies L's "not this server" marks (see [mergeLightPrefs]); public so a
/// merge resumed from a journal past the lightPrefs step can still copy them
/// before L is retired and wiped. Idempotent.
Future<int> copyMergeMarks(
  SharedPreferences prefs,
  String survivorId,
  String mergedId,
  String? survivorPrimary,
) => _copyMarks(prefs, survivorId, mergedId, survivorPrimary);

/// Copies L's "not this server" marks and their times to S, except for
/// [survivorPrimary]. The time goes first, then the mark (a kill in between
/// leaves only a time). S's own live marks and their times stay; for an
/// address S does not mark (or marked longer ago than the mark's life), L's
/// time replaces the time S kept for it. Marks of L older than their life
/// are not copied.
Future<int> _copyMarks(
  SharedPreferences prefs,
  String survivorId,
  String mergedId,
  String? survivorPrimary, [
  DateTime? now,
]) async {
  final String from = ServerRegistry.serverPrefix(mergedId);
  final String into = ServerRegistry.serverPrefix(survivorId);
  final List<String> lMarks =
      _list(prefs, '${from}addr.excluded');
  final List<String> sMarks =
      _list(prefs, '${into}addr.excluded');
  final List<String> sTimes =
      _list(prefs, '${into}addr.excludedAt');
  final List<String> lTimes =
      _list(prefs, '${from}addr.excludedAt');
  // A mark older than its life is already dead (the reader
  // prunes it at its next read), so it neither blocks L's mark nor is
  // copied. A mark with no time counts as fresh (the reader stamps it now).
  final int limit = (now ?? DateTime.now())
      .subtract(AddressMemory.excludedLife)
      .millisecondsSinceEpoch;
  bool expired(List<String> times, String u) {
    for (final String t in times) {
      if (!t.startsWith('$u|')) continue;
      final int? at = int.tryParse(t.substring(u.length + 1));
      if (at != null && at < limit) return true;
    }
    return false;
  }

  final List<String> add = <String>[
    for (final String u in lMarks)
      if (u != survivorPrimary &&
          !expired(lTimes, u) &&
          (!sMarks.contains(u) || expired(sTimes, u)))
        u,
  ];
  if (add.isEmpty) return 0;
  // S has no mark for these addresses, so a
  // time it holds for one is an orphan; L's time (its fresher one) replaces it.
  final List<String> times = <String>[
    for (final String t in sTimes)
      if (!add.any((String u) => t.startsWith('$u|'))) t,
    for (final String t in lTimes)
      if (add.any((String u) => t.startsWith('$u|'))) t,
  ];
  if (times.length != sTimes.length ||
      !_sameList(times, sTimes)) {
    await _put(prefs, '${into}addr.excludedAt', times);
  }
  await _put(prefs, '${into}addr.excluded', <String>[
    for (final String u in sMarks)
      if (!add.contains(u)) u,
    ...add,
  ]);
  return add.length;
}

/// Removes L's failed-run counters of the background Feed work
/// (`feed_work_failed_<task>:<mergedId>`); S's stay. Returns how many.
Future<int> removeFeedWorkCounters(
  SharedPreferences prefs,
  String mergedId,
) async {
  int removed = 0;
  for (final String key in prefs.getKeys().toList()) {
    if (key.startsWith(feedWorkFailedPrefix) && key.endsWith(':$mergedId')) {
      await prefs.remove(key);
      removed++;
    }
  }
  return removed;
}

/// The merged value of key [suffix] when both sides have one; null keeps
/// S's value.
Object? _mergeValue(String suffix, Object s, Object l) {
  if (s is List<String> && l is List<String>) {
    final List<String> out = <String>[...s];
    final Set<String> seen = s.toSet();
    for (final String e in l) {
      if (seen.add(e)) out.add(e);
    }
    return out;
  }
  if (s is! String || l is! String) return null;
  switch (suffix) {
    case 'search.history':
      return _mergeSearchHistory(s, l);
    case 'search.recentScenes':
      return _mergeTimedList(s, l, at: 'at', cap: recentScenesMax);
    case 'gallery.recent':
      return _mergeRecentGalleries(s, l);
    case 'tags.recent':
      return _mergeRecentTags(s, l);
  }
  return null;
}

List<Object?>? _jsonList(String text) {
  try {
    final Object? j = jsonDecode(text);
    return j is List ? j : null;
  } on FormatException {
    return null;
  }
}

String? _mergeSearchHistory(String s, String l) {
  final List<Object?>? sl = _jsonList(s);
  final List<Object?>? ll = _jsonList(l);
  if (sl == null || ll == null) return null;
  final List<String> out = <String>[];
  final Set<String> seen = <String>{};
  for (final Object? e in <Object?>[...sl, ...ll]) {
    if (e is String && e.trim().isNotEmpty && seen.add(e.toLowerCase())) {
      out.add(e);
    }
  }
  return jsonEncode(out.take(searchHistoryMax).toList());
}

String? _mergeRecentTags(String s, String l) {
  final List<Object?>? sl = _jsonList(s);
  final List<Object?>? ll = _jsonList(l);
  if (sl == null || ll == null) return null;
  final List<Object?> out = <Object?>[];
  final Set<String> seen = <String>{};
  for (final Object? e in <Object?>[...sl, ...ll]) {
    if (e is Map && e['id'] != null && seen.add('${e['id']}')) out.add(e);
  }
  return jsonEncode(out.take(RecentTagStore.limit).toList());
}

String? _mergeRecentGalleries(String s, String l) {
  List<Object?>? entries(String text) {
    try {
      final Object? j = jsonDecode(text);
      return j is Map && j['galleries'] is List
          ? (j['galleries'] as List<Object?>)
          : null;
    } on FormatException {
      return null;
    }
  }

  final List<Object?>? sl = entries(s);
  final List<Object?>? ll = entries(l);
  if (sl == null || ll == null) return null;
  final List<Object?> merged = _newestFirst(<Object?>[...sl, ...ll], 't');
  return jsonEncode(<String, Object?>{
    'v': 1,
    'galleries': merged.take(recentGalleriesCap).toList(),
  });
}

String? _mergeTimedList(
  String s,
  String l, {
  required String at,
  required int cap,
}) {
  final List<Object?>? sl = _jsonList(s);
  final List<Object?>? ll = _jsonList(l);
  if (sl == null || ll == null) return null;
  return jsonEncode(_newestFirst(<Object?>[...sl, ...ll], at).take(cap).toList());
}

/// [items] (maps with an `id` and the time under [at]) without a repeated
/// id (the newest copy stays; on a tie the earlier one, S's), newest
/// first, ties in their given order (S's first).
List<Object?> _newestFirst(List<Object?> items, String at) {
  final Map<String, Map<Object?, Object?>> best =
      <String, Map<Object?, Object?>>{};
  final List<String> order = <String>[];
  int time(Map<Object?, Object?> m) => m[at] is int ? m[at] as int : 0;
  for (final Object? e in items) {
    if (e is! Map || e['id'] == null) continue;
    final String id = '${e['id']}';
    final Map<Object?, Object?>? old = best[id];
    if (old == null) {
      best[id] = e;
      order.add(id);
    } else if (time(e) > time(old)) {
      best[id] = e;
    }
  }
  final List<(int, int, Map<Object?, Object?>)> rows =
      <(int, int, Map<Object?, Object?>)>[
        for (int i = 0; i < order.length; i++)
          (i, time(best[order[i]]!), best[order[i]]!),
      ];
  rows.sort(((int, int, Map<Object?, Object?>) a, (int, int, Map<Object?, Object?>) b) {
    final int c = b.$2.compareTo(a.$2);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  return <Object?>[for (final r in rows) r.$3];
}

bool _sameValue(Object a, Object b) {
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
  return a == b;
}

Future<void> _put(SharedPreferences prefs, String key, Object v) async {
  final bool ok;
  if (v is String) {
    ok = await prefs.setString(key, v);
  } else if (v is bool) {
    ok = await prefs.setBool(key, v);
  } else if (v is int) {
    ok = await prefs.setInt(key, v);
  } else if (v is double) {
    ok = await prefs.setDouble(key, v);
  } else if (v is List) {
    ok = await prefs.setStringList(key, <String>[for (final Object? e in v) '$e']);
  } else {
    return;
  }
  if (!ok) throw StateError('could not save a preference');
}
