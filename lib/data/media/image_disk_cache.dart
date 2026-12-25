import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

part 'image_disk_cache_index.dart';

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

  /// Cache key of a picture [url] of a server (multi-address): the path and
  /// query without scheme, host or port, so the same server reached through
  /// two addresses shares one entry. Only for a URL whose origin
  /// (`scheme://host:port`) is in [serverOrigins] (the server's own
  /// addresses); any other URL (a picture on another host) keeps its full
  /// text, so two hosts never collide. Origin-free keys start with `/`, full
  /// URLs with a scheme: they can never equal each other.
  static String keyForUrl(Uri url, Set<String> serverOrigins) {
    if (!serverOrigins.contains(originOf(url))) return url.toString();
    return url.hasQuery ? '${url.path}?${url.query}' : url.path;
  }

  /// `scheme://host:port` of [url], lowercase, port always explicit and an
  /// IPv6 host in brackets (the form `ServerAddress.origin` has).
  static String originOf(Uri url) {
    final String host = url.host.contains(':') ? '[${url.host}]' : url.host;
    return '${url.scheme.toLowerCase()}://${host.toLowerCase()}:${url.port}';
  }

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
      try {
        await tmp.writeAsBytes(file);
      } on FileSystemException {
        // The folder can go while the app runs (Android clears caches):
        // made again, once. Never a retired (wiped) one.
        if (_retired || await dir.exists()) rethrow;
        await dir.create(recursive: true);
        if (_retired) return false;
        await tmp.writeAsBytes(file);
      }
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
