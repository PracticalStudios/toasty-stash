import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show compute;

/// Small answers kept per server on disk so a cold start can show the last
/// ones at once and refresh them in the background: the last Home "For
/// you" page, the favorite ids (bandwidth review r1 #6).
///
/// [name] says what it is (`home-foryou`, `favorites`); [serverId] scopes
/// it to one server. A missing or damaged entry reads as null; nothing here
/// throws. Size: tens of KB per entry (the folder tree can reach a few MB;
/// see `folder_tree_cache.dart`).
abstract interface class JsonSnapshotStore {
  Future<Object?> read(String name, String serverId);
  Future<void> write(String name, String serverId, Object json);
}

/// JSON a writer already encoded (for example off the UI isolate): passed
/// to [JsonSnapshotStore.write] as is, the store writes [text] without
/// encoding it again.
class EncodedJson {
  const EncodedJson(this.text);
  final String text;
}

/// Name of the folder-tree entry (the task folder picker's cache, D113.2).
const String folderTreeSnapshotName = 'folder-tree';

/// Entries that belong to one sign-in of a server: a credentials change
/// (sign-out, key regenerated or cleared, server edited) empties them.
const List<String> signInSnapshotNames = <String>[
  folderTreeSnapshotName,
  libraryCountsSnapshotName,
];

/// Name of the library book: the last known library numbers of a server
/// (`features/browse/state/library_counts.dart`).
const String libraryCountsSnapshotName = 'library-counts';

/// The last Home "For you" page (`features/home/state/home_lists.dart`).
const String homeForYouSnapshotName = 'home-foryou';

/// The favorite ids For you reads (`foryou/state/foryou_feedback.dart`).
const String favoritesSnapshotName = 'favorites';

/// The Tasks screen's sends not gone out yet, with their folders
/// (`admin/state/task_send_queue.dart`).
const String taskSendsSnapshotName = 'task-sends';

/// The Tasks screen's paired launches (`admin/state/task_providers.dart`).
const String taskPairsSnapshotName = 'task-pairs';

/// The remembered gallery cover picks
/// (`gallery/data/gallery_cover_picker.dart`).
const String galleryCoversSnapshotName = 'gallery-covers';

/// The Feed's per-server queues of likes and saved-state edits not saved
/// yet (D242, `features/feed/state/feed_pending_disk.dart`).
const String feedPendingSnapshotName = 'feed-pending';

/// Every entry a server deleted with its local data loses (D221): all that
/// can show something of that server's library (cards, ids, folder names,
/// numbers). A NEW per-server entry goes here unless it can never show
/// content; then it goes in [keptOnWipeSnapshotNames], with the reason.
const List<String> wipedSnapshotNames = <String>[
  ...signInSnapshotNames,
  homeForYouSnapshotName,
  favoritesSnapshotName,
  taskSendsSnapshotName,
  taskPairsSnapshotName,
  galleryCoversSnapshotName,
  feedPendingSnapshotName,
];

/// The last known rating scale of a server (`app/session/session_providers.dart`).
const String ratingSystemSnapshotName = 'rating-system';

/// Per-server entries a wipe leaves (D221: they cannot show content):
/// [ratingSystemSnapshotName], the server's rating scale (stars or
/// decimal, a setting with no library data in it).
///
/// Other per-server data kept on a wipe, outside this store, for the same
/// reason:
///  - the schema snapshot (`schema/`, `schema_snapshot_store.dart`): the
///    server's GraphQL schema for its version, the same for every Stash of
///    that version, no library data;
///  - the `feed_work_failed_<task>:<serverId>` preferences
///    (`feed_index_worker.dart`): failed-run counters of the background
///    Feed work, numbers only;
///  - `champ.connection.recent.v1` (`recent_servers.dart`): the addresses
///    and names typed on the add-server screen, connection history the
///    user removes there, no library data.
const List<String> keptOnWipeSnapshotNames = <String>[ratingSystemSnapshotName];

final Expando<Set<String>> _wipedServers = Expando<Set<String>>(
  'wiped snapshot servers',
);

/// Whether [serverId]'s entries in [store] were wiped (D221) and it was not
/// added again since: its entries read as empty and no write lands.
bool snapshotServerWiped(JsonSnapshotStore store, String serverId) =>
    _wipedServers[store]?.contains(serverId) ?? false;

/// [serverId] is added again: its entries take writes once more.
void unwipeSnapshotServer(JsonSnapshotStore store, String serverId) =>
    _wipedServers[store]?.remove(serverId);

/// Deletes the [name] entry of [serverId] (a server deleted with its local
/// data), after every write queued before it. A store that cannot delete
/// (a test's fake) is given an empty entry instead.
Future<void> deleteSnapshot(
  JsonSnapshotStore store,
  String name,
  String serverId,
) => _queue(store, name, serverId, () async {
  if (store is DeletableJsonSnapshotStore) {
    await store.delete(name, serverId);
  } else {
    // A wiped server's entry is emptied past the store's own guard.
    await _unguarded(
      store,
      serverId,
      () => store.write(name, serverId, const <String, Object?>{}),
    );
  }
});

final Object _unguardedKey = Object();

/// Runs [write] past [serverId]'s wipe guard (a fake store's emptying
/// stands in for a delete); writes from anywhere else stay refused.
Future<void> _unguarded(
  JsonSnapshotStore store,
  String serverId,
  Future<void> Function() write,
) => runZoned(write, zoneValues: <Object, Object>{_unguardedKey: serverId});

/// Whether a write of [serverId] to [store] is refused here (wiped, D221).
bool _refused(JsonSnapshotStore store, String serverId) =>
    snapshotServerWiped(store, serverId) &&
    Zone.current[_unguardedKey] != serverId;

/// A [JsonSnapshotStore] that can remove an entry.
abstract interface class DeletableJsonSnapshotStore
    implements JsonSnapshotStore {
  Future<void> delete(String name, String serverId);
}

/// A [JsonSnapshotStore] that can say whether a write, a delete or a read
/// worked (D242 r1 F1, F5: the Feed's pending queues must not count a
/// write that failed as done, nor write over a file that could not be
/// read). Its plain [write], [delete] and [read] stay quiet, as before.
abstract interface class CheckedJsonSnapshotStore
    implements DeletableJsonSnapshotStore {
  /// As [write], but throws when the entry was not written. A write a
  /// wiped server refuses (D221) is not a failure.
  Future<void> writeChecked(String name, String serverId, Object json);

  /// As [delete], but throws when the entry is neither deleted nor
  /// emptied.
  Future<void> deleteChecked(String name, String serverId);

  /// As [read], but throws when the entry is there and could not be read
  /// (an I/O error); null when it is missing or damaged.
  Future<Object?> readChecked(String name, String serverId);
}

/// As [queueSnapshotWrite], but the returned future fails when [write]
/// threw (the writes queued after it run either way).
Future<void> queueSnapshotWriteChecked(
  JsonSnapshotStore store,
  String name,
  String serverId,
  Future<void> Function() write,
) => _checked(
  (Future<void> Function() step) =>
      queueSnapshotWrite(store, name, serverId, step),
  write,
);

/// As [deleteSnapshot], but the returned future fails when the entry may
/// still be there (a [CheckedJsonSnapshotStore] says so; another store's
/// delete or emptying throws).
Future<void> deleteSnapshotChecked(
  JsonSnapshotStore store,
  String name,
  String serverId,
) => _checked(
  (Future<void> Function() step) => _queue(store, name, serverId, step),
  () async {
    if (store is CheckedJsonSnapshotStore) {
      await store.deleteChecked(name, serverId);
    } else if (store is DeletableJsonSnapshotStore) {
      await store.delete(name, serverId);
    } else {
      await _unguarded(
        store,
        serverId,
        () => store.write(name, serverId, const <String, Object?>{}),
      );
    }
  },
);

/// Runs [step] through [queue] (which swallows errors) and fails the
/// returned future with [step]'s error, if any.
Future<void> _checked(
  Future<void> Function(Future<void> Function()) queue,
  Future<void> Function() step,
) async {
  (Object, StackTrace)? failure;
  await queue(() async {
    try {
      await step();
    } catch (e, st) {
      failure = (e, st);
      rethrow;
    }
  });
  if (failure case (final Object e, final StackTrace st)) {
    Error.throwWithStackTrace(e, st);
  }
}

/// A [JsonSnapshotStore] that can tell whether it still keeps an entry,
/// whatever is in it and past the wipe guard (a file that could not be
/// deleted and was emptied instead still counts as kept).
abstract interface class PresenceJsonSnapshotStore
    implements JsonSnapshotStore {
  Future<bool> holds(String name, String serverId);
}

/// D221: whether none of [serverId]'s [wipedSnapshotNames] entries is left
/// in [store]. A delete swallows its errors, so the start sweep asks this
/// before it takes the server off the wiped list. A store that cannot be
/// asked (not a [PresenceJsonSnapshotStore]: a test's fake) counts as
/// clean; a check that fails counts as not clean.
Future<bool> wipedSnapshotsGone(
  JsonSnapshotStore store,
  String serverId,
) async {
  if (store is! PresenceJsonSnapshotStore) return true;
  try {
    for (final String name in wipedSnapshotNames) {
      if (await store.holds(name, serverId)) return false;
    }
    return true;
  } on Object {
    return false;
  }
}

final Expando<Map<String, Future<void>>> _entryWrites =
    Expando<Map<String, Future<void>>>('snapshot writes');

/// Runs [write] after every write queued before it for the same entry of
/// [store], whoever queued it (an old cache's clear and a new cache's read
/// of the same server never overlap). Errors are swallowed: a snapshot is
/// only a head start. A write of a wiped server ([snapshotServerWiped]) is
/// skipped.
Future<void> queueSnapshotWrite(
  JsonSnapshotStore store,
  String name,
  String serverId,
  Future<void> Function() write,
) => _queue(store, name, serverId, () async {
  if (!snapshotServerWiped(store, serverId)) await write();
});

Future<void> _queue(
  JsonSnapshotStore store,
  String name,
  String serverId,
  Future<void> Function() write,
) {
  final Map<String, Future<void>> chains = _entryWrites[store] ??=
      <String, Future<void>>{};
  final String key = '$name|$serverId';
  final Future<void> next = (chains[key] ?? Future<void>.value())
      .then((_) => write())
      .catchError((Object _) {});
  chains[key] = next;
  unawaited(
    next.whenComplete(() {
      if (identical(chains[key], next)) chains.remove(key);
    }),
  );
  return next;
}

/// Completes when every write queued so far for the entry was attempted.
Future<void> snapshotWritesDone(
  JsonSnapshotStore store,
  String name,
  String serverId,
) => _entryWrites[store]?['$name|$serverId'] ?? Future<void>.value();

/// Empties the [signInSnapshotNames] entries of [serverId] (D113.2 r1 P3-5:
/// also when the folder picker was never opened in this run), except the
/// names in [keep].
///
/// With [wipe] (a server deleted with its local data, D221) it deletes
/// every [wipedSnapshotNames] entry but those in [keep] instead, after the
/// writes queued before; and from now on [serverId]'s entries read as empty
/// and take no write, queued or not, until [unwipeSnapshotServer]: a late
/// write never brings a wiped entry back.
Future<void> forgetSignInSnapshots(
  JsonSnapshotStore store,
  String serverId, {
  Set<String> keep = const <String>{},
  bool wipe = false,
}) {
  if (wipe) {
    (_wipedServers[store] ??= <String>{}).add(serverId);
    return Future.wait(<Future<void>>[
      for (final String name in wipedSnapshotNames)
        if (!keep.contains(name)) deleteSnapshot(store, name, serverId),
    ]);
  }
  return Future.wait(<Future<void>>[
    for (final String name in signInSnapshotNames)
      if (!keep.contains(name))
        queueSnapshotWrite(
          store,
          name,
          serverId,
          () => store.write(name, serverId, const <String, Object?>{}),
        ),
  ]);
}

/// In-memory store (tests, and the fallback when no folder exists): starts
/// empty, so nothing survives a "restart".
class MemoryJsonSnapshotStore
    implements DeletableJsonSnapshotStore, PresenceJsonSnapshotStore {
  final Map<String, Object> _entries = <String, Object>{};

  @override
  Future<bool> holds(String name, String serverId) async =>
      _entries.containsKey('$name|$serverId');

  @override
  Future<Object?> read(String name, String serverId) async =>
      snapshotServerWiped(this, serverId) ? null : _entries['$name|$serverId'];

  @override
  Future<void> delete(String name, String serverId) async {
    _entries.remove('$name|$serverId');
  }

  @override
  Future<void> write(String name, String serverId, Object json) async {
    if (_refused(this, serverId)) return;
    _entries['$name|$serverId'] = json is EncodedJson
        ? jsonDecode(json.text) as Object
        : json;
  }
}

/// One JSON file per name and server under [directory] (written to a
/// temporary file first, then renamed, so a killed app never leaves half a
/// file).
class FileJsonSnapshotStore
    implements CheckedJsonSnapshotStore, PresenceJsonSnapshotStore {
  FileJsonSnapshotStore(this.directory);

  /// Whether the entry's file or its temporary file is on disk.
  @override
  Future<bool> holds(String name, String serverId) async {
    final File f = await _file(name, serverId);
    return await f.exists() || await File('${f.path}.tmp').exists();
  }

  final Future<Directory> Function() directory;

  /// Files at least this big are decoded off the UI isolate.
  static const int decodeOffThreadBytes = 256 * 1024;

  Future<File> _file(String name, String serverId) async {
    final Directory dir = await directory();
    final String id = sha1.convert(utf8.encode(serverId)).toString();
    return File('${dir.path}${Platform.pathSeparator}$name-$id.json');
  }

  @override
  Future<Object?> read(String name, String serverId) async {
    try {
      return await readChecked(name, serverId);
    } on Object {
      return null;
    }
  }

  /// Throws only when the file is there and its bytes could not be read;
  /// text that is not UTF-8 or not JSON is damaged: null.
  @override
  Future<Object?> readChecked(String name, String serverId) async {
    if (snapshotServerWiped(this, serverId)) return null;
    final File f = await _file(name, serverId);
    if (!await f.exists()) return null;
    final List<int> bytes = await f.readAsBytes();
    try {
      final String text = utf8.decode(bytes);
      return text.length >= decodeOffThreadBytes
          ? await compute(jsonDecode, text)
          : jsonDecode(text);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> delete(String name, String serverId) async {
    try {
      await deleteChecked(name, serverId);
    } on Object {
      // Neither deleted nor emptied: nothing more to do here.
    }
  }

  @override
  Future<void> deleteChecked(String name, String serverId) async {
    try {
      final File f = await _file(name, serverId);
      if (await f.exists()) await f.delete();
      final File tmp = File('${f.path}.tmp');
      if (await tmp.exists()) await tmp.delete();
    } on Object {
      // Could not delete it: empty it instead, so a server added back at
      // the same address does not read the old entry.
      await _unguarded(
        this,
        serverId,
        () => writeChecked(name, serverId, const <String, Object?>{}),
      );
    }
  }

  @override
  Future<void> write(String name, String serverId, Object json) async {
    try {
      await writeChecked(name, serverId, json);
    } on Object {
      // Not kept this time; the next start reads from the server.
    }
  }

  @override
  Future<void> writeChecked(String name, String serverId, Object json) async {
    if (_refused(this, serverId)) return;
    final File f = await _file(name, serverId);
    await f.parent.create(recursive: true);
    final File tmp = File('${f.path}.tmp');
    await tmp.writeAsString(
      json is EncodedJson ? json.text : jsonEncode(json),
      flush: true,
    );
    await tmp.rename(f.path);
    // D221: the server was wiped while this write was under way (it
    // passed the check above first): the file it put back goes again.
    if (_refused(this, serverId)) {
      try {
        await f.delete();
      } on Object {
        // As before: left for the start sweep (D221).
      }
    }
  }
}
