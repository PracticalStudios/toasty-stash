/// Video start cache (D44.3): the first bytes ("head") of direct video
/// files on disk, so a Reels/Feed swipe or a rewatch starts from local
/// bytes while the rest streams from the server.
///
/// * Storage reuses [ImageDiskCache]: one folder per server under one
///   budget root, ONE shared index and byte total per root with every
///   change serialized (R05), server wipes retiring older cache objects so
///   a late write never lands after a wipe (R06).
/// * Entries are keyed by [VideoStartKey]: scene file id + size + mod time
///   + fingerprint. A changed file has a different key, so it never gets
///   old bytes; the relay also checks size and Last-Modified of every
///   upstream response against the key before storing or continuing.
/// * Only the direct file stream is cached. Server transcodes (MP4/WebM
///   ffmpeg output, HLS/DASH segments) are produced live and are not
///   byte-identical between requests, so their bytes are never cached.
///
/// Cost: an entry is at most [kVideoStartHeadBytes] + a few hundred bytes
/// of header; with the 250 MB default that is ≥ 125 entries. Read/store
/// are O(1) index work + O(B) file I/O (B ≤ 2 MiB); memory O(B) per read
/// in flight.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show min;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'image_disk_cache.dart';

/// Default budget of the video start cache (Settings > Cache, D44).
const int kVideoStartCacheBytes = 250 * 1024 * 1024;

/// Bytes kept per video: 2 MiB. At 1080p H.264 (4–8 Mbit/s) that is the
/// MP4 header (`moov`, 0.1–0.6 MB for 10–60 min files) plus ~1.5–3 s of
/// media, which covers ExoPlayer's 2.5 s start buffer at the common rates
/// (media3 `DEFAULT_BUFFER_FOR_PLAYBACK_MS`); the fork pre-cached 1 MB.
const int kVideoStartHeadBytes = 2 * 1024 * 1024;

/// A shorter head is not worth an entry (a player that left at once).
const int kVideoStartMinBytes = 64 * 1024;

/// Cache key of one scene file's start. Only characters safe in a URL
/// path segment and a file name are used.
abstract final class VideoStartKey {
  static final RegExp _safe = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  /// `v1.<fileId>.<size>.<mtime seconds>.<oshash|md5|->`, or null when the
  /// file cannot be identified well enough (no id, no size).
  static String? of({
    required String? fileId,
    required int? size,
    required DateTime? modTime,
    Map<String, String> fingerprints = const <String, String>{},
  }) {
    if (fileId == null || !_safe.hasMatch(fileId)) return null;
    if (size == null || size <= 0) return null;
    final int mtime = modTime == null
        ? -1
        : modTime.toUtc().millisecondsSinceEpoch ~/ 1000;
    String fp = fingerprints['oshash'] ?? fingerprints['md5'] ?? '-';
    if (!_safe.hasMatch(fp)) fp = '-';
    return 'v1.$fileId.$size.$mtime.$fp';
  }

  /// Whether [key] has the shape [of] produces.
  static bool isValid(String key) => parse(key) != null;

  /// Size and mod time (seconds, -1 unknown) from [key].
  static ({int size, int mtime})? parse(String key) {
    final List<String> p = key.split('.');
    if (p.length != 5 || p[0] != 'v1') return null;
    if (!_safe.hasMatch(p[1]) || !(p[4] == '-' || _safe.hasMatch(p[4]))) {
      return null;
    }
    final int? size = int.tryParse(p[2]);
    final int? mtime = int.tryParse(p[3]);
    if (size == null || size <= 0 || mtime == null) return null;
    return (size: size, mtime: mtime);
  }

  /// Whether upstream response headers describe the file [key] names:
  /// same total size, and the same modification second when both the key
  /// and the response carry one. O(1).
  static bool matches(String key, {required int total, String? lastModified}) {
    final ({int size, int mtime})? k = parse(key);
    if (k == null || k.size != total) return false;
    if (k.mtime < 0 || lastModified == null) return true;
    try {
      final DateTime lm = HttpDate.parse(lastModified);
      return lm.millisecondsSinceEpoch ~/ 1000 == k.mtime;
    } on HttpException {
      return true; // Unparsable header: size alone decides.
    } on FormatException {
      return true;
    }
  }
}

/// Response headers kept with a head, to answer the player without the
/// server.
class VideoStartMeta {
  const VideoStartMeta({
    required this.total,
    this.contentType,
    this.lastModified,
    this.etag,
  });

  /// Size of the whole file.
  final int total;
  final String? contentType;
  final String? lastModified;
  final String? etag;

  Map<String, Object?> toJson() => <String, Object?>{
    't': total,
    if (contentType != null) 'c': contentType,
    if (lastModified != null) 'l': lastModified,
    if (etag != null) 'e': etag,
  };

  static VideoStartMeta? fromJson(Object? j) {
    if (j is! Map<String, Object?>) return null;
    final Object? t = j['t'];
    if (t is! int || t <= 0) return null;
    String? s(String k) => j[k] is String ? j[k]! as String : null;
    return VideoStartMeta(
      total: t,
      contentType: s('c'),
      lastModified: s('l'),
      etag: s('e'),
    );
  }
}

/// One cached start: the first [head] bytes of a file of [meta].total.
class VideoStartEntry {
  const VideoStartEntry(this.meta, this.head);
  final VideoStartMeta meta;
  final Uint8List head;
}

/// The disk store (main isolate). One object per session/server; every
/// object over the same root shares one budget and index.
class VideoStartCache {
  VideoStartCache({
    required Future<Directory> Function() directory,
    required Future<Directory> Function() budgetRoot,
    int maxBytes = kVideoStartCacheBytes,
    this.headBytes = kVideoStartHeadBytes,
    this.inflightWait = const Duration(milliseconds: 1000),
  }) : _disk = ImageDiskCache(
         directory: directory,
         maxBytes: maxBytes,
         budgetRoot: budgetRoot,
       );

  final ImageDiskCache _disk;

  /// Most bytes of a file kept.
  final int headBytes;

  /// Longest wait for the response headers of a pre-fetch of the same
  /// key that a player joins (see [inflight]); without them in time the
  /// pre-fetch is cancelled and the player fetches the start itself.
  final Duration inflightWait;

  static const List<int> _magic = <int>[0x56, 0x53, 0x43, 0x31]; // VSC1

  final Map<String, InflightHead> _inflight = <String, InflightHead>{};

  /// Runs between the keep-longer check and the write of [store] (tests
  /// of the concurrent keep-longer rule only).
  @visibleForTesting
  Future<void> Function()? debugBeforeWrite;
  bool _closed = false;

  /// Hits / misses / stores since this object was made (diagnostics).
  int hits = 0;
  int misses = 0;
  int stores = 0;

  bool get isClosed => _closed;

  /// Off when the setting is 0 MB (nothing read, stored or pre-fetched).
  bool get enabled => !_closed && _disk.maxBytes > 0;
  int get maxBytes => _disk.maxBytes;
  int get totalBytes => _disk.totalBytes;
  int get length => _disk.length;

  /// Reads the cache index now (the session opened), so [knownMiss] can
  /// answer before the first player open. Never throws.
  Future<void> warm() => _disk.warm();

  /// True only when [key] is surely not cached and no pre-fetch of it is
  /// running (the index has been read and has no entry): a player open of
  /// it need not ask this isolate for the start (investigation F7). False
  /// whenever unsure. O(1) plus one key hash.
  bool knownMiss(String key) =>
      enabled && !_inflight.containsKey(key) && _disk.knownAbsent(key);

  /// Setting changed: a lower budget evicts at once; 0 empties the cache.
  Future<void> setMaxBytes(int bytes) => _disk.setMaxBytes(bytes);

  /// Session closed (server switch, delete, sign-out): nothing more is
  /// stored by this object; reads answer "miss". O(1).
  void close() => _closed = true;

  /// Registers the download [head] of [key] in progress (see [inflight]).
  void markInflight(String key, InflightHead head) => _inflight[key] = head;

  /// [head] of [key] ended (complete, failed or cancelled).
  void unmarkInflight(String key, InflightHead head) {
    if (identical(_inflight[key], head)) _inflight.remove(key);
  }

  bool isInflight(String key) => _inflight.containsKey(key);

  /// The pre-fetch of [key] downloading now. A player request joins it
  /// (streams its bytes as they arrive) instead of waiting for the whole
  /// download or fetching the same bytes again (review P2-3). Null when
  /// none runs or the cache is off. O(1).
  InflightHead? inflight(String key) => enabled ? _inflight[key] : null;

  /// The cached start of [key] (counted as a hit or a miss).
  Future<VideoStartEntry?> lookup(String key) async {
    if (!enabled) return null;
    final VideoStartEntry? e = await read(key);
    if (e == null) {
      misses++;
    } else {
      hits++;
    }
    return e;
  }

  /// Stored start of [key], or null. A corrupt entry is removed.
  Future<VideoStartEntry?> read(String key) async {
    if (!enabled) return null;
    final Uint8List? raw = await _disk.read(key);
    if (raw == null || _closed) return null;
    final VideoStartEntry? e = decode(raw);
    if (e == null ||
        !VideoStartKey.matches(
          key,
          total: e.meta.total,
          lastModified: e.meta.lastModified,
        )) {
      await _disk.remove(key);
      return null;
    }
    return e;
  }

  /// Size in bytes of [key]'s stored start (head only), or null.
  Future<int?> storedHead(String key) async {
    final int? size = await _disk.sizeOf(key);
    return size;
  }

  /// Stores [head] (the first bytes of the file) for [key] when it is
  /// usable and longer than what is stored. False when skipped.
  Future<bool> store(
    String key,
    VideoStartMeta meta,
    Uint8List head, {
    int? since,
  }) async {
    // A Clear pressed from here on wins over this store (P3-1).
    final int clears = since ?? ImageDiskCache.clearCount;
    if (!enabled) return false;
    if (head.length < kVideoStartMinBytes && head.length < meta.total) {
      return false;
    }
    if (!VideoStartKey.matches(
      key,
      total: meta.total,
      lastModified: meta.lastModified,
    )) {
      return false;
    }
    final Uint8List bytes = encode(
      meta,
      head.length > headBytes ? Uint8List.sublistView(head, 0, headBytes) : head,
    );
    final int? have = await _disk.sizeOf(key);
    if (have != null && have >= bytes.length) return false;
    await debugBeforeWrite?.call();
    if (_closed) return false;
    // Checked again inside the serialized commit: a longer head committed
    // meanwhile (a pre-fetch next to a player's tee) is kept (P3-2).
    if (!await _disk.write(key, bytes, onlyIfLarger: true, since: clears)) {
      return false;
    }
    stores++;
    return true;
  }

  Future<void> remove(String key) => _disk.remove(key);

  /// Every server's cached starts (Settings > Cache > Clear).
  Future<void> clearAll() => _disk.clearAll();

  /// Deletes [serverId]'s cached starts (server deleted with its data);
  /// retires that server's cache objects so no late store lands (R06).
  static Future<void> wipeServer(Directory root, String serverId) =>
      ImageDiskCache.wipeServer(root, serverId);

  /// `VSC1` + u32 header length + JSON header + head bytes.
  static Uint8List encode(VideoStartMeta meta, Uint8List head) {
    final List<int> header = utf8.encode(jsonEncode(meta.toJson()));
    final Uint8List out = Uint8List(8 + header.length + head.length);
    out.setRange(0, 4, _magic);
    ByteData.sublistView(out).setUint32(4, header.length);
    out.setRange(8, 8 + header.length, header);
    out.setRange(8 + header.length, out.length, head);
    return out;
  }

  static VideoStartEntry? decode(Uint8List raw) {
    if (raw.length < 8) return null;
    for (int i = 0; i < 4; i++) {
      if (raw[i] != _magic[i]) return null;
    }
    final int n = ByteData.sublistView(raw).getUint32(4);
    if (n > 4096 || 8 + n > raw.length) return null;
    final VideoStartMeta? meta;
    try {
      meta = VideoStartMeta.fromJson(
        jsonDecode(utf8.decode(Uint8List.sublistView(raw, 8, 8 + n))),
      );
    } on FormatException {
      return null;
    }
    if (meta == null) return null;
    final Uint8List head = Uint8List.sublistView(raw, 8 + n);
    if (head.isEmpty || head.length > meta.total) return null;
    return VideoStartEntry(meta, head);
  }
}

// ------------------------------------------------------------- pre-fetch

/// What Reels and Feed use to warm upcoming items (implemented by the
/// session's media relay).
abstract interface class VideoStartPrefetch {
  /// Downloads the start of [url] (a direct file) for [key] in the
  /// background, unless it is cached, already downloading, the cache is
  /// off, or the caller's gate says no. [owner] groups requests
  /// ("reels", "feed"); [tag] names the item for [retain].
  void prefetch({
    required String owner,
    required String tag,
    required Uri url,
    required String key,
  });

  /// Cancels [owner]'s queued and running pre-fetches whose tag is not in
  /// [tags] (the swipe moved on). O(queued + running).
  void retain(String owner, Set<String> tags);
}

/// Outcome of one head download.
class HeadFetchResult {
  const HeadFetchResult(this.meta, this.head);
  final VideoStartMeta meta;
  final Uint8List head;
}

/// Downloads at most `length` bytes from the start of `url` for `key`
/// into `progress` (which a player may be following); null on failure,
/// mismatch, deadline or cancel. `cancel` completes to abort the transfer.
typedef HeadFetch =
    Future<HeadFetchResult?> Function(
      Uri url,
      String key,
      int length,
      Future<void> cancel,
      InflightHead progress,
    );

/// A head download in progress (D44 review P2-3). Its bytes go into ONE
/// buffer of at most the head size (memory O(head), no second copy while
/// downloading), and a player request for the same file follows them as
/// they arrive, so a pre-fetch never makes a start slower than no cache
/// and the same bytes are never downloaded twice.
class InflightHead {
  // A named parameter cannot be private.
  // ignore: prefer_initializing_formals
  InflightHead({void Function()? cancel}) : _cancel = cancel;

  final void Function()? _cancel;
  final Completer<VideoStartMeta?> _meta = Completer<VideoStartMeta?>();
  Uint8List _buf = Uint8List(0);
  int _filled = 0;
  bool _done = false;
  final List<void Function(Uint8List part)> _onData =
      <void Function(Uint8List part)>[];
  final List<void Function()> _onDone = <void Function()>[];

  int _joined = 0;
  final List<void Function()> _onFree = <void Function()>[];

  /// Player requests following this download. While one does, a
  /// Reels/Feed plan change does not cancel it and its overall deadline
  /// waits (review r2 N-4: a slow link still caches the start).
  int get joined => _joined;

  /// A player request starts following this download.
  void join() => _joined++;

  /// A player request stopped following it (left early, or the download
  /// ended). The last one to leave runs the [whenFree] callbacks.
  void leave() {
    if (_joined == 0 || --_joined > 0) return;
    final List<void Function()> fs = List<void Function()>.of(_onFree);
    _onFree.clear();
    for (final void Function() f in fs) {
      f();
    }
  }

  /// Runs [f] now when no player follows this download, else once the
  /// last one leaves.
  void whenFree(void Function() f) {
    if (_joined == 0) {
      f();
    } else {
      _onFree.add(f);
    }
  }

  /// Bytes received so far (a view, not a copy).
  Uint8List get bytes => Uint8List.sublistView(_buf, 0, _filled);
  int get length => _filled;
  bool get done => _done;

  /// The response headers matched the file: [meta], [want] bytes to come.
  void begin(VideoStartMeta meta, int want) {
    if (_done || _meta.isCompleted) return;
    _buf = Uint8List(want);
    _meta.complete(meta);
  }

  /// Appends [part] (cut at the head size); true once the head is full.
  bool add(List<int> part) {
    if (_done || !_meta.isCompleted) return true;
    final int n = min(part.length, _buf.length - _filled);
    if (n > 0) {
      _buf.setRange(_filled, _filled + n, part);
      final Uint8List view = Uint8List.sublistView(_buf, _filled, _filled + n);
      _filled += n;
      for (final void Function(Uint8List) f in List<void Function(Uint8List)>.of(
        _onData,
      )) {
        f(view);
      }
    }
    return _filled >= _buf.length;
  }

  /// The download ended (complete, failed or cancelled). Idempotent.
  void finish() {
    if (_done) return;
    _done = true;
    if (!_meta.isCompleted) _meta.complete(null);
    final List<void Function()> ends = List<void Function()>.of(_onDone);
    _onData.clear();
    _onDone.clear();
    for (final void Function() f in ends) {
      f();
    }
  }

  /// The headers' metadata; null when they do not come within [max] or
  /// the download ended without them.
  Future<VideoStartMeta?> meta(Duration max) =>
      _meta.future.timeout(max, onTimeout: () => null);

  /// Calls [onData] with every part added after this call and [onDone]
  /// once when the download ends (at once when it already has).
  void follow(void Function(Uint8List part) onData, void Function() onDone) {
    if (_done) {
      onDone();
      return;
    }
    _onData.add(onData);
    _onDone.add(onDone);
  }

  /// Aborts the download.
  void cancel() => _cancel?.call();
}

class _Job {
  _Job(this.owner, this.tag, this.url, this.key);
  final String owner;
  final String tag;
  final Uri url;
  final String key;
  InflightHead? inflight;

  /// [StartPrefetcher.retain] dropped it while a player followed it: it
  /// is cancelled once no player does (unless a later retain keeps it).
  bool unwanted = false;
  bool _waitsFree = false;
  final Completer<void> cancel = Completer<void>();
  bool get cancelled => cancel.isCompleted;
  void abort() {
    if (!cancel.isCompleted) cancel.complete();
  }
}

/// Bounded background scheduler of head downloads: at most
/// [maxConcurrent] at once, at most [maxQueued] waiting (the oldest
/// waiting job is dropped first), obsolete jobs cancelled by [retain].
///
/// Worst case in flight: [maxConcurrent] × [VideoStartCache.headBytes]
/// bytes of memory (2 × 2 MiB), plus O(queued) small records.
class StartPrefetcher implements VideoStartPrefetch {
  StartPrefetcher({
    required this.cache,
    required this.fetch,
    Future<bool> Function()? allowed,
    this.maxConcurrent = 2,
    this.maxQueued = 4,
  }) : _allowed = allowed ?? _yes;

  final VideoStartCache cache;
  final HeadFetch fetch;
  final Future<bool> Function() _allowed;
  final int maxConcurrent;
  final int maxQueued;

  static Future<bool> _yes() async => true;

  final List<_Job> _queue = <_Job>[];
  final Set<_Job> _running = <_Job>{};
  bool _closed = false;

  /// Pre-fetches started / bytes stored / cancelled (tests, numbers).
  int started = 0;
  int bytesFetched = 0;
  int cancelled = 0;

  /// Jobs waiting or running (tests).
  int get pending => _queue.length + _running.length;

  @override
  void prefetch({
    required String owner,
    required String tag,
    required Uri url,
    required String key,
  }) {
    if (_closed || !cache.enabled || !VideoStartKey.isValid(key)) return;
    if (cache.isInflight(key)) return;
    for (final _Job j in _queue) {
      if (j.key == key) return;
    }
    _queue.add(_Job(owner, tag, url, key));
    while (_queue.length > maxQueued) {
      _queue.removeAt(0).abort();
      cancelled++;
    }
    _pump();
  }

  @override
  void retain(String owner, Set<String> tags) {
    _queue.removeWhere((_Job j) {
      final bool drop = j.owner == owner && !tags.contains(j.tag);
      if (drop) {
        j.abort();
        cancelled++;
      }
      return drop;
    });
    for (final _Job j in _running.toList()) {
      if (j.owner != owner || j.cancelled) continue;
      j.unwanted = !tags.contains(j.tag);
      if (!j.unwanted) continue;
      final InflightHead? f = j.inflight;
      if (f == null || f.joined == 0) {
        j.abort();
        cancelled++;
      } else if (!j._waitsFree) {
        // A download a player is streaming from keeps running until that
        // player leaves (review r2 N-4).
        j._waitsFree = true;
        f.whenFree(() {
          j._waitsFree = false;
          if (j.unwanted && !j.cancelled && !f.done) {
            j.abort();
            cancelled++;
          }
        });
      }
    }
  }

  void _pump() {
    while (!_closed && _running.length < maxConcurrent && _queue.isNotEmpty) {
      final _Job j = _queue.removeAt(0);
      _running.add(j);
      final InflightHead f = InflightHead(cancel: j.abort);
      j.inflight = f;
      cache.markInflight(j.key, f);
      unawaited(
        _run(j, f).whenComplete(() {
          f.finish();
          cache.unmarkInflight(j.key, f);
          _running.remove(j);
          _pump();
        }),
      );
    }
  }

  Future<void> _run(_Job j, InflightHead f) async {
    try {
      if (j.cancelled || _closed) return;
      if (!await _allowed()) return;
      final int? have = await cache.storedHead(j.key);
      if (have != null && have >= cache.headBytes ~/ 2) return;
      if (j.cancelled || _closed || !cache.enabled) return;
      started++;
      final int since = ImageDiskCache.clearCount;
      final HeadFetchResult? r = await fetch(
        j.url,
        j.key,
        cache.headBytes,
        j.cancel.future,
        f,
      );
      if (r == null || j.cancelled || _closed) return;
      bytesFetched += r.head.length;
      await cache.store(j.key, r.meta, r.head, since: since);
    } catch (_) {
      // A failed pre-fetch only means the player fetches the start itself.
    }
  }

  /// Cancels everything (relay closed). Later calls do nothing.
  void close() {
    _closed = true;
    for (final _Job j in _queue) {
      j.abort();
    }
    _queue.clear();
    for (final _Job j in _running) {
      j.abort();
    }
  }
}
