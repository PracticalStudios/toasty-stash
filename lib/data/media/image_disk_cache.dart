import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

/// Default disk budget for images (PERFORMANCE-BUDGETS §4; D44: 250 MB,
/// the setting allows 50–500 MB).
const int kImageDiskCacheBytes = 250 * 1024 * 1024;

/// Files at least this large count as full images, not thumbnails, for
/// [ImageDiskCache.largeEntryBytes] (R64): Stash thumbnails are ≤ 640 px
/// (~15–300 KB), camera photos 3–8 MB.
const int kImageDiskLargeEntryBytes = 512 * 1024;

/// Most of the budget large files may hold while the cache is full
/// (R64): the rest stays for thumbnails.
const double kImageDiskLargeShare = 0.6;

/// Least-recently-used image cache on disk (ADR-07, O10).
///
/// One file per URL, named by the SHA-256 of the URL, so no URL text (and
/// no query string) is written to disk. The in-memory index keeps the use
/// order; it is rebuilt from the files' modification times on first use,
/// and a hit touches the file so the order survives a restart.
///
/// With [budgetRoot] (one folder per server below it, A10), [maxBytes] is
/// one budget over every folder under that root: the index covers all of
/// them and eviction drops the least recently used entry whichever server
/// folder it is in (R3-9), so disk use stays within [maxBytes] however many
/// servers were used. Reads and writes go to [directory] only.
///
/// One index per budget root (R05): every live cache object over the same
/// root (old and new session, two servers) shares ONE index and byte total,
/// and every change of it that spans a file operation (commit of a write,
/// eviction, clear, remove, server wipe) runs in one serialized queue, so
/// no interleaving of writers can leave the root above the budget once the
/// writes settle. Reads do not queue: a read never removes its entry while
/// the file is read, and only re-marks it as used if the very same entry is
/// still indexed afterwards, so a clear or eviction during the read is
/// never undone. A server wipe ([wipeServer]) runs in the same queue and
/// retires every cache object of that server created before it: their
/// later writes are dropped, so a closed session never re-creates wiped
/// files (R06).
///
/// Cost with E = entries on disk over all folders (≈ 7,000 at 200 MB of
/// ~30 KB thumbnails): first use O(E log E) once per root per process
/// (directory scans + sort; later cache objects reuse the index), memory
/// O(E) index entries (one shared index, not one per object); read/write
/// O(1) index work + O(bytes) file I/O; eviction O(evicted); clear and
/// wipe O(E) index scan + O(files of that folder) deletes.
class ImageDiskCache {
  ImageDiskCache({
    required this.directory,
    int maxBytes = kImageDiskCacheBytes,
    this.budgetRoot,
    this.largeEntryBytes,
    this.largeShare = kImageDiskLargeShare,
  }) : // A named parameter cannot be private.
       // ignore: prefer_initializing_formals
       _maxBytes = maxBytes,
       _born = _BudgetIndex.clock,
       _maxSetAt = ++_BudgetIndex.budgetClock;

  /// Where the files live (resolved on first use).
  final Future<Directory> Function() directory;

  /// Total size the cache keeps; the oldest entries go first above it.
  /// A budget set later through [setMaxBytes] on any cache object over
  /// the same root applies to this one too (older objects of a previous
  /// session follow the current setting, review P3-5).
  int get maxBytes {
    final _BudgetIndex? s = _shared;
    return s != null && s.budgetSetAt > _maxSetAt ? s.budget : _maxBytes;
  }

  int _maxBytes;
  int _maxSetAt;

  /// Changes the budget (the user moved the cache-size setting) for every
  /// cache object over this root. The cache is opened if it was not yet
  /// (so a lower budget, and 0, act on the files on disk even when no
  /// image or video was read in this process, review P2-4); the oldest
  /// entries are evicted at once in the root's serialized queue; 0
  /// empties the cache and stores nothing more. O(evicted), plus the
  /// one-time index scan when not yet opened.
  Future<void> setMaxBytes(int bytes) async {
    _maxBytes = bytes < 0 ? 0 : bytes;
    _maxSetAt = ++_BudgetIndex.budgetClock;
    await _open();
    final _BudgetIndex s = _shared!;
    s.budget = _maxBytes;
    s.budgetSetAt = _maxSetAt;
    await s.serial(() => s.evict(_maxBytes));
  }

  /// When set: the folder whose sub-folders (every server's cache) share
  /// [maxBytes]. [directory] is one of its sub-folders.
  final Future<Directory> Function()? budgetRoot;

  /// When set (R64): entries of at least this many bytes (full images)
  /// may hold at most [largeShare] of [maxBytes] once the cache is full.
  /// Eviction then drops the least recently used large entry first, so a
  /// run of full-size views (≈ 50 camera photos of 5 MB fill 250 MB) never
  /// pushes every thumbnail of the grids out; below the budget, or with
  /// large entries within their share, eviction is plain LRU. Null: plain
  /// LRU always. The first cache object over a root sets it for the root.
  final int? largeEntryBytes;
  final double largeShare;

  /// Wipe clock when this object was made: a wipe of its folder after that
  /// retires it.
  final int _born;
  _BudgetIndex? _shared;
  String _active = '';
  Future<Directory>? _ready;

  static int _tmpSerial = 0;

  /// Bytes currently held on disk over every folder sharing the budget
  /// (after the index is loaded).
  int get totalBytes => _shared?.total ?? 0;

  /// Number of entries currently held (after the index is loaded).
  int get length => _shared?.index.length ?? 0;

  /// Count of [clearAll] calls so far (pass it as `since` to [write] for
  /// work that began before its bytes were ready).
  static int get clearCount => _BudgetIndex.clears;

  static String fileNameFor(String key) =>
      sha256.convert(utf8.encode(key)).toString();

  static String _baseName(FileSystemEntity e) =>
      e.uri.pathSegments.where((String s) => s.isNotEmpty).last;

  String _key(String name) => '$_active/$name';

  /// Its folder was wiped after this object was made (a closed session of
  /// a deleted server): it neither serves nor stores anything.
  bool get _retired => (_shared?.wipedAt[_active] ?? -1) > _born;

  Future<Directory> _open() => _ready ??= _load();

  Directory? _root;
  Future<Directory>? _prepared;

  /// The folder and the shared index object, without waiting for the disk
  /// scan (see [read]).
  Future<Directory> _prepare() => _prepared ??= _prepareOnce();

  Future<Directory> _prepareOnce() async {
    final Directory dir = await directory();
    Directory? root;
    final Future<Directory> Function()? rootOf = budgetRoot;
    if (rootOf != null) {
      try {
        root = await rootOf();
      } on FileSystemException {
        root = null; // Unreadable root: only this folder counts.
      }
    }
    _root = root;
    final _BudgetIndex shared = _BudgetIndex.of(root ?? dir);
    _shared = shared;
    if (shared.largeAt == null && largeEntryBytes != null) {
      shared
        ..largeAt = largeEntryBytes
        ..largeShare = largeShare
        ..classify();
    }
    _active = _baseName(dir);
    if (_retired) return dir;
    await dir.create(recursive: true);
    shared.folders[_active] = dir;
    return dir;
  }

  Future<Directory> _load() async {
    final Directory dir = await _prepare();
    final _BudgetIndex shared = _shared!;
    if (_retired) return dir;
    await (shared.scanned ??= shared
        .scan(listRoot: _root)
        .whenComplete(() => shared.scanDone = true));
    shared.folders[_active] = dir;
    await shared.serial(() => shared.evict(maxBytes));
    return dir;
  }

  /// Starts the index scan now, without waiting for it (call once the
  /// session opens, so the scan runs while the first screens load instead
  /// of in front of the first write). Never throws.
  Future<void> warm() => _open().then((_) {}, onError: (Object _) {});

  /// Cached bytes for [key], or null on a miss. Marks the entry as used.
  Future<Uint8List?> read(String key) async {
    // Until the index scan ends the file itself answers (its name is the
    // key): a warm cache paints its first thumbnails at once instead of
    // waiting for one stat per file. The scan adds the entry afterwards.
    final _BudgetIndex? early = _shared;
    final Directory dir = early != null && early.scanDone
        ? await _open()
        : await _prepare();
    final _BudgetIndex s = _shared!;
    if (_retired) return null;
    if (!s.scanDone) {
      unawaited(warm()); // The scan starts now if nothing did yet.
      return _readUnindexed(dir, fileNameFor(key));
    }
    final String name = fileNameFor(key);
    final String k = _key(name);
    final _Entry? entry = s.index[k];
    if (entry == null) return null;
    final File file = File('${dir.path}/$name');
    final Uint8List bytes;
    s.beginRead(k);
    try {
      bytes = await file.readAsBytes();
    } on FileSystemException {
      s.dropIfSame(k, entry);
      return null;
    } finally {
      s.endRead(k, file);
    }
    // Cleared, evicted, wiped or replaced meanwhile: not resurrected.
    if (!s.touchIfSame(k, entry)) return null;
    final Uint8List? payload = _unwrap(bytes);
    if (payload == null) return null; // Torn: a miss, downloaded again.
    unawaited(file.setLastModified(DateTime.now()).catchError((Object _) {}));
    return payload;
  }

  /// Every file this cache writes starts with this header: 4 magic bytes
  /// and the payload length (uint32, little endian). A file cut short (no
  /// fsync, power loss) no longer matches its own length, whatever the
  /// image format is (Motion Photos and other trailers included).
  static const List<int> _magic = <int>[0x43, 0x48, 0x46, 0x01];
  static const int _headerBytes = 8;

  static Uint8List _header(int length) {
    final Uint8List h = Uint8List(_headerBytes)..setAll(0, _magic);
    ByteData.sublistView(h).setUint32(4, length, Endian.little);
    return h;
  }

  /// The payload of a stored file: [bytes] without its header; null when
  /// the header's length does not match the file (torn). A file without
  /// the header (written before it existed) is returned as it is; if such
  /// a file is cut, decoding fails and the entry is dropped and fetched
  /// again, as before. O(1), no copy.
  static Uint8List? _unwrap(Uint8List bytes) {
    if (bytes.length < _headerBytes) {
      // Shorter than a header: a cut header, or an old tiny file.
      for (int i = 0; i < bytes.length && i < _magic.length; i++) {
        if (bytes[i] != _magic[i]) return bytes.isEmpty ? null : bytes;
      }
      return null;
    }
    for (int i = 0; i < _magic.length; i++) {
      if (bytes[i] != _magic[i]) return bytes;
    }
    final int declared = ByteData.sublistView(
      bytes,
    ).getUint32(4, Endian.little);
    if (declared != bytes.length - _headerBytes || declared == 0) return null;
    return Uint8List.sublistView(bytes, _headerBytes);
  }

  /// [read] while the index scan still runs: the file of [name], or null.
  Future<Uint8List?> _readUnindexed(Directory dir, String name) async {
    final File file = File('${dir.path}/$name');
    try {
      final Uint8List bytes = await file.readAsBytes();
      final Uint8List? payload = _unwrap(bytes);
      if (payload != null) {
        unawaited(
          file.setLastModified(DateTime.now()).catchError((Object _) {}),
        );
      }
      return payload;
    } on FileSystemException {
      return null;
    }
  }

  /// Stores [bytes] for [key], then evicts the oldest entries until the
  /// cache is within [maxBytes]. An entry larger than the budget is
  /// skipped. With [onlyIfLarger] an entry of [key] at least as large,
  /// committed by the time this write commits, is kept (checked inside
  /// the serialized commit). A [clearAll] called after this write began
  /// (or after [clearCount] was [since]) drops it (review P3-1). True
  /// when the entry was written. With [keep], the entry commits only
  /// while it still answers true (a write running behind a session that
  /// closed meanwhile is dropped, R06).
  Future<bool> write(
    String key,
    Uint8List bytes, {
    bool onlyIfLarger = false,
    int? since,
    bool Function()? keep,
  }) async {
    final int clears = since ?? _BudgetIndex.clears;
    final int onDisk = bytes.length + _headerBytes;
    if (onDisk > maxBytes) return false;
    final Directory dir = await _open();
    final _BudgetIndex s = _shared!;
    if (_retired) return false;
    final String name = fileNameFor(key);
    final File tmp = File('${dir.path}/$name.${_tmpSerial++}.tmp');
    try {
      // No fsync (thumbnail-speed fix 1): a cache file torn by a power
      // loss heals, since undecodable disk bytes are dropped and fetched
      // again (SessionNetworkImage.loadCodec); a file cut short reads as a
      // miss through its header length (see [_unwrap]).
      final Uint8List file = Uint8List(_headerBytes + bytes.length)
        ..setAll(0, _header(bytes.length))
        ..setAll(_headerBytes, bytes);
      await tmp.writeAsBytes(file);
    } on FileSystemException {
      await _deleteQuietly(tmp);
      return false;
    }
    return s.serial(() async {
      final String k = _key(name);
      if (_retired ||
          s.clearedAt > clears ||
          (keep != null && !keep()) ||
          (onlyIfLarger && (s.index[k]?.size ?? -1) >= onDisk)) {
        await _deleteQuietly(tmp);
        return false;
      }
      try {
        await tmp.rename('${dir.path}/$name');
      } on FileSystemException {
        await _deleteQuietly(tmp);
        return false;
      }
      s.put(k, onDisk); // The index counts file bytes, header included.
      s.revive(k);
      await s.evict(maxBytes);
      return true;
    });
  }

  /// Drops the entry of [key] (a corrupt file, or bytes known to be out
  /// of date). O(1) index work + one delete.
  Future<void> remove(String key) async {
    final Directory dir = await _open();
    final _BudgetIndex s = _shared!;
    if (_retired) return;
    final String name = fileNameFor(key);
    await s.serial(() async {
      if (_retired) return;
      final String k = _key(name);
      s.drop(k);
      await s.delete(k, File('${dir.path}/$name'));
    });
  }

  /// Removes every entry of this cache's own folder.
  Future<void> clear() async {
    await _open();
    final _BudgetIndex s = _shared!;
    if (_retired) return;
    await s.serial(() async {
      if (!_retired) await s.dropFolder(_active);
    });
  }

  /// True only when the index has been read and holds no entry for
  /// [key] (no file I/O; false whenever the index is not loaded yet).
  /// O(1) plus one key hash.
  ///
  /// `scanDone` guards the window between [_prepare] (the shared index
  /// object exists, empty) and the end of the disk scan (an `Isolate.run`
  /// stat pass: ~0.4 s per 10,000 files, up to seconds on a slow disk):
  /// the index is empty then, and without the clause every cached start
  /// would read as absent, so the first opens of a session would skip a
  /// real hit and download the start again (a speed loss, not wrong bytes,
  /// which is why no functional test sees it).
  bool knownAbsent(String key) {
    final _BudgetIndex? s = _shared;
    if (s == null || !s.scanDone || _active.isEmpty || _retired) return false;
    return !s.index.containsKey(_key(fileNameFor(key)));
  }

  /// Stored size of [key]'s entry, or null when it is not cached. O(1)
  /// index lookup (no file I/O after the first use).
  Future<int?> sizeOf(String key) async {
    await _open();
    final _BudgetIndex s = _shared!;
    if (_retired) return null;
    final int? onDisk = s.index[_key(fileNameFor(key))]?.size;
    // Payload bytes (the header is not counted); an entry written before
    // the header existed reads 8 bytes short.
    return onDisk == null ? null : (onDisk - _headerBytes).clamp(0, onDisk);
  }

  /// Removes every entry of every folder sharing this cache's budget (all
  /// servers), e.g. Settings > Cache > Clear. Runs in the serialized
  /// queue. O(E) index scan + O(E) deletes.
  Future<void> clearAll() async {
    // Writes that began before this call never commit after it (P3-1).
    final int at = ++_BudgetIndex.clears;
    await _open();
    final _BudgetIndex s = _shared!;
    if (s.clearedAt < at) s.clearedAt = at;
    await s.serial(() async {
      for (final String folder in s.folders.keys.toList()) {
        await s.dropFolder(folder);
      }
    });
  }

  static Future<void> _deleteQuietly(File f) async {
    try {
      await f.delete();
    } on FileSystemException {
      // Already gone.
    }
  }

  // ------------------------------------------------------- per server (A10)

  /// Folder name for [serverId] under the image cache root: the id itself
  /// when it is a plain file name (server ids are SHA-256 hex), else its
  /// hash.
  static String folderFor(String serverId) =>
      RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(serverId)
      ? serverId
      : fileNameFor(serverId);

  /// The cache folder of [serverId] under [root].
  static Directory serverDirectory(Directory root, String serverId) =>
      Directory('${root.path}/${folderFor(serverId)}');

  /// Deletes every cached image of [serverId] (server deleted with its
  /// data). Runs in the root's serialized queue: its index entries go with
  /// the files, and every cache object of that server made before this
  /// call is retired, so an image write still in progress never lands
  /// after the wipe (R06). O(E) index scan + O(files of that server).
  static Future<void> wipeServer(Directory root, String serverId) async {
    final Directory dir = serverDirectory(root, serverId);
    final String folder = folderFor(serverId);
    final _BudgetIndex s = _BudgetIndex.of(root);
    s.wipedAt[folder] = ++_BudgetIndex.clock;
    await s.serial(() async {
      s.dropEntries(folder);
      s.folders.remove(folder);
      try {
        if (await dir.exists()) await dir.delete(recursive: true);
      } on FileSystemException {
        // Already gone.
      }
    });
  }

  /// Deletes files left directly under [root] by the former app-wide cache
  /// (they belong to no server). Folders are kept. O(entries in root).
  static Future<void> dropUnscopedFiles(Directory root) async {
    try {
      if (!await root.exists()) return;
      await for (final FileSystemEntity e in root.list(followLinks: false)) {
        if (e is File) await _deleteQuietly(e);
      }
    } on FileSystemException {
      // Unreadable root: nothing to drop.
    }
  }

  /// Forgets every shared index, as a process restart would (tests that
  /// change files behind the cache's back and then "restart").
  @visibleForTesting
  static void debugResetShared() => _BudgetIndex._all.clear();
}

/// One indexed file. Compared by identity: a read re-marks an entry as
/// used only when the entry it started with is still the indexed one.
final class _Entry {
  _Entry(this.size);
  final int size;
}

/// The index and byte total of one budget root, shared by every
/// [ImageDiskCache] over it, with its serialized change queue.
class _BudgetIndex {
  _BudgetIndex();

  /// Every index by normalized root path (one per root per process).
  static final Map<String, _BudgetIndex> _all = <String, _BudgetIndex>{};

  /// Wipe clock over all roots (see [ImageDiskCache.wipeServer]).
  static int clock = 0;

  /// Order of budget settings over all cache objects (latest wins).
  static int budgetClock = 0;

  /// Count of [ImageDiskCache.clearAll] calls over all roots.
  static int clears = 0;

  /// Latest budget set through [ImageDiskCache.setMaxBytes] on this root,
  /// and its [budgetClock] value (0: none yet).
  int budget = 0;
  int budgetSetAt = 0;

  /// [clears] value of the latest clear of this root: writes that began
  /// before it are dropped at commit.
  int clearedAt = 0;

  static _BudgetIndex of(Directory root) {
    String path = root.absolute.path.replaceAll('\\', '/');
    while (path.length > 1 && path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    return _all.putIfAbsent(path, _BudgetIndex.new);
  }

  /// `folder/file name` -> entry, oldest use first, over every folder.
  final LinkedHashMap<String, _Entry> index = LinkedHashMap<String, _Entry>();

  /// Large entries ([ImageDiskCache.largeEntryBytes]; null: none tracked),
  /// oldest use first, their share of the budget, and their byte total.
  int? largeAt;
  double largeShare = kImageDiskLargeShare;
  final LinkedHashSet<String> large = LinkedHashSet<String>();
  int largeTotal = 0;

  bool _isLarge(int size) {
    final int? at = largeAt;
    return at != null && size >= at;
  }

  void _addLarge(String key, int size) {
    if (!_isLarge(size)) return;
    large.add(key);
    largeTotal += size;
  }

  void _dropLarge(String key, int size) {
    if (large.remove(key)) largeTotal -= size;
  }

  /// Rebuilds [large] from [index] (the large-entry rule was just set).
  /// O(E).
  void classify() {
    large.clear();
    largeTotal = 0;
    for (final MapEntry<String, _Entry> e in index.entries) {
      _addLarge(e.key, e.value.size);
    }
  }

  /// Folder name -> folder, for every folder sharing the budget.
  final Map<String, Directory> folders = <String, Directory>{};

  /// Folder name -> wipe clock of its last wipe.
  final Map<String, int> wipedAt = <String, int>{};
  int total = 0;
  Future<void>? scanned;

  /// The scan ended: [index] holds every file that was on disk.
  bool scanDone = false;

  /// Reads in progress per key, and dropped keys whose file is deleted
  /// when their last read ends (Windows cannot delete an open file).
  final Map<String, int> _readers = <String, int>{};
  final Set<String> _doomed = <String>{};
  Future<void> _tail = Future<void>.value();

  /// Runs [op] after every earlier queued op (never concurrently).
  Future<T> serial<T>(Future<T> Function() op) {
    final Future<void> before = _tail;
    final Completer<void> done = Completer<void>();
    _tail = done.future;
    return before.then((_) => op()).whenComplete(done.complete);
  }

  /// Initial index from disk, oldest modification first. [listRoot] adds
  /// every folder under it (the shared budget).
  Future<void> scan({Directory? listRoot}) async {
    if (listRoot != null) {
      try {
        await for (final FileSystemEntity e in listRoot.list(
          followLinks: false,
        )) {
          if (e is Directory) {
            folders.putIfAbsent(ImageDiskCache._baseName(e), () => e);
          }
        }
      } on FileSystemException {
        // Unreadable root: only the known folders count.
      }
    }
    final List<(String, String)> dirs = <(String, String)>[
      for (final MapEntry<String, Directory> f in folders.entries)
        (f.key, f.value.path),
    ];
    // The stats run in another isolate: one after another on the main one
    // they cost ~0.8 ms each on a slow disk (8 s for 10,000 thumbnails,
    // measured), in a sync loop off the UI thread 0.04 ms (0.4 s).
    List<(String, int, DateTime)> found;
    try {
      final List<(String, int, int)> raw = await Isolate.run(
        () => _statFolders(dirs),
      );
      found = <(String, int, DateTime)>[
        for (final (String k, int size, int ms) in raw)
          (k, size, DateTime.fromMillisecondsSinceEpoch(ms)),
      ];
    } on Object {
      found = <(String, int, DateTime)>[];
      for (final (String folder, String path) in dirs) {
        try {
          await for (final FileSystemEntity e in Directory(path).list(
            followLinks: false,
          )) {
            if (e is! File) continue;
            final String name = ImageDiskCache._baseName(e);
            if (name.endsWith('.tmp')) {
              await ImageDiskCache._deleteQuietly(e);
              continue;
            }
            final FileStat stat = await e.stat();
            found.add(('$folder/$name', stat.size, stat.modified));
          }
        } on FileSystemException {
          // A folder removed meanwhile (server deleted): nothing in it.
        }
      }
    }
    found.sort(
      ((String, int, DateTime) a, (String, int, DateTime) b) =>
          a.$3.compareTo(b.$3),
    );
    for (final (String key, int size, DateTime _) in found) {
      if (index.containsKey(key)) continue; // Written meanwhile.
      final _Entry e = _Entry(size);
      index[key] = e;
      total += size;
      _addLarge(key, size);
    }
  }

  File _fileOf(String key) {
    final int slash = key.indexOf('/');
    final Directory? dir = folders[key.substring(0, slash)];
    return File('${dir?.path ?? ''}/${key.substring(slash + 1)}');
  }

  /// [key] was written again: a deferred delete of it is off.
  void revive(String key) => _doomed.remove(key);

  /// Adds or replaces [key] as the newest entry.
  void put(String key, int size) {
    drop(key);
    index[key] = _Entry(size);
    total += size;
    _addLarge(key, size);
  }

  void beginRead(String key) => _readers[key] = (_readers[key] ?? 0) + 1;

  void endRead(String key, File file) {
    final int n = (_readers[key] ?? 1) - 1;
    if (n > 0) {
      _readers[key] = n;
      return;
    }
    _readers.remove(key);
    // Dropped while read, and not written again since: delete it now.
    if (_doomed.remove(key) && !index.containsKey(key)) {
      unawaited(serial(() async {
        if (!index.containsKey(key)) {
          await ImageDiskCache._deleteQuietly(file);
        }
      }));
    }
  }

  /// Deletes the file of a dropped [key], or defers it to the end of the
  /// reads of it in progress. Call inside [serial].
  Future<void> delete(String key, File f) async {
    if (_readers.containsKey(key)) {
      _doomed.add(key);
      return;
    }
    await ImageDiskCache._deleteQuietly(f);
  }

  void drop(String key) {
    final _Entry? old = index.remove(key);
    if (old == null) return;
    total -= old.size;
    _dropLarge(key, old.size);
  }

  void dropIfSame(String key, _Entry entry) {
    if (identical(index[key], entry)) drop(key);
  }

  /// Re-marks [key] as newest if [entry] is still the indexed one.
  bool touchIfSame(String key, _Entry entry) {
    if (!identical(index[key], entry)) return false;
    index.remove(key);
    index[key] = entry;
    if (large.remove(key)) large.add(key);
    return true;
  }

  /// Index entries of [folder] only (no file work).
  void dropEntries(String folder) {
    final String prefix = '$folder/';
    for (final String k in <String>[
      for (final String k in index.keys)
        if (k.startsWith(prefix)) k,
    ]) {
      drop(k);
    }
  }

  /// Entries and files of [folder]. Call inside [serial].
  Future<void> dropFolder(String folder) async {
    final String prefix = '$folder/';
    final List<String> keys = <String>[
      for (final String k in index.keys)
        if (k.startsWith(prefix)) k,
    ];
    for (final String k in keys) {
      final File f = _fileOf(k);
      drop(k);
      await delete(k, f);
    }
  }

  /// Oldest entries out until [total] <= [maxBytes]; while large entries
  /// hold more than their share, the oldest large one goes first (R64).
  /// Call inside [serial]. O(evicted).
  Future<void> evict(int maxBytes) async {
    while (total > maxBytes && index.isNotEmpty) {
      final String key = large.isNotEmpty && largeTotal > maxBytes * largeShare
          ? large.first
          : index.keys.first;
      final File f = _fileOf(key);
      drop(key);
      await delete(key, f);
    }
  }
}

/// Files of every `(folder key, path)` as `(folder/name, size, modified
/// ms)`; interrupted `.tmp` writes are deleted (no write can be in
/// progress yet: every write waits for the scan). Runs in an isolate.
List<(String, int, int)> _statFolders(List<(String, String)> dirs) {
  final List<(String, int, int)> out = <(String, int, int)>[];
  for (final (String folder, String path) in dirs) {
    try {
      for (final FileSystemEntity e in Directory(
        path,
      ).listSync(followLinks: false)) {
        if (e is! File) continue;
        final String name = e.uri.pathSegments.where((String s) => s.isNotEmpty).last;
        if (name.endsWith('.tmp')) {
          try {
            e.deleteSync();
          } on FileSystemException {
            // Already gone.
          }
          continue;
        }
        final FileStat stat = e.statSync();
        if (stat.type != FileSystemEntityType.file) continue;
        out.add(('$folder/$name', stat.size, stat.modified.millisecondsSinceEpoch));
      }
    } on FileSystemException {
      // A folder removed meanwhile (server deleted): nothing in it.
    }
  }
  return out;
}
