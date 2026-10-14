import '../result.dart';
import 'connectivity.dart';

/// A read value plus whether it came from the local cache because the
/// server could not be reached (ARCHITECTURE §6: cached content shows the
/// offline banner).
class CachedValue<T> {
  const CachedValue({
    required this.value,
    required this.fetchedAt,
    this.stale = false,
    this.refreshFailure,
  });

  final T value;

  /// When [value] was fetched from the server.
  final DateTime fetchedAt;

  /// True when [value] was served from cache after a failed refresh.
  final bool stale;

  /// Why the refresh failed when [stale] is true.
  final Failure? refreshFailure;
}

/// A stored value and the time it was fetched.
class CacheEntry<T> {
  const CacheEntry(this.value, this.fetchedAt);
  final T value;
  final DateTime fetchedAt;
}

/// Storage behind [readWithCache]; implementations must be keyed per
/// server by the caller (A10).
abstract interface class ReadCache<T> {
  Future<CacheEntry<T>?> read(String key);
  Future<void> write(String key, CacheEntry<T> entry);
  Future<void> clear();
}

/// In-memory [ReadCache]; lives as long as its owner (the server session).
/// With [maxEntries] it keeps only the most recently used entries (LRU),
/// so memory is O(maxEntries) answers.
class MemoryReadCache<T> implements ReadCache<T> {
  MemoryReadCache({this.maxEntries});

  /// Most entries kept; null keeps every entry.
  final int? maxEntries;

  final Map<String, CacheEntry<T>> _entries = <String, CacheEntry<T>>{};

  int get length => _entries.length;

  @override
  Future<CacheEntry<T>?> read(String key) async {
    final CacheEntry<T>? e = _entries.remove(key);
    if (e != null) _entries[key] = e; // most recently used last
    return e;
  }

  @override
  Future<void> write(String key, CacheEntry<T> entry) async {
    _entries.remove(key);
    _entries[key] = entry;
    final int? max = maxEntries;
    while (max != null && _entries.length > max) {
      _entries.remove(_entries.keys.first);
    }
  }

  @override
  Future<void> clear() async => _entries.clear();
}

/// Cached-read policy for repositories (D12/O10):
/// * a fresh read always goes to the network first;
/// * success -> cache is updated, value returned with `stale: false`;
/// * a reachability failure (offline/timeout/DNS) with a cached value ->
///   the cached value with `stale: true` and the failure attached;
/// * any other failure (auth, validation, partial data, ...) is returned
///   as is — the cache never hides a real server answer.
Future<Result<CachedValue<T>>> readWithCache<T>({
  required String key,
  required ReadCache<T> cache,
  required Future<Result<T>> Function() fetch,
  DateTime Function()? clock,
}) async {
  final Result<T> fresh = await fetch();
  switch (fresh) {
    case Ok<T>(:final value):
      final DateTime now = (clock ?? DateTime.now)();
      await cache.write(key, CacheEntry<T>(value, now));
      return Ok<CachedValue<T>>(CachedValue<T>(value: value, fetchedAt: now));
    case Err<T>(:final failure):
      if (!isConnectivityFailure(failure)) return Err<CachedValue<T>>(failure);
      final CacheEntry<T>? cached = await cache.read(key);
      if (cached == null) return Err<CachedValue<T>>(failure);
      return Ok<CachedValue<T>>(CachedValue<T>(
        value: cached.value,
        fetchedAt: cached.fetchedAt,
        stale: true,
        refreshFailure: failure,
      ));
  }
}
