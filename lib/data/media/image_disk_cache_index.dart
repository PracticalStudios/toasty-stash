part of 'image_disk_cache.dart';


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
