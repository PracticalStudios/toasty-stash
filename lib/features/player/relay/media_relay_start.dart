// Video start cache of the loopback relay (D44.3), messaging side: range
// and header helpers, the messages between the relay worker and the main
// isolate, the worker-side client and the main-side host. The relay
// core's request handling is in `media_relay_start_serve.dart`.
part of 'media_relay.dart';

/// The server's rest of a file does not continue the cached start.
class _StartMismatch implements Exception {
  const _StartMismatch();
}

/// The server's rest of a file stopped coming (review P3-6).
class _RestStalled implements Exception {
  const _RestStalled();
}

final RegExp _rangeHeader = RegExp(r'^bytes=(\d+)-(\d*)$');
final RegExp _rangeFromZero = RegExp(r'^bytes 0-(\d+)/(\d+)$');
final RegExp _rangeTotal = RegExp(r'^bytes \d+-\d+/(\d+)$');

/// Single `bytes=a-` / `bytes=a-b` range (or none: the whole file); null
/// for any other form (suffix, several ranges), which goes upstream.
({int start, int? end, bool explicit})? _parseRange(String? h) {
  if (h == null) return (start: 0, end: null, explicit: false);
  final RegExpMatch? m = _rangeHeader.firstMatch(h.trim());
  if (m == null) return null;
  final int? a = int.tryParse(m[1]!);
  final int? b = m[2]!.isEmpty ? null : int.tryParse(m[2]!);
  if (a == null || (m[2]!.isNotEmpty && (b == null || b < a))) return null;
  return (start: a, end: b, explicit: true);
}

/// Total file size of a response that starts at byte 0, else null.
int? _totalFromStart(HttpClientResponse u) {
  if (u.statusCode == HttpStatus.ok) {
    return u.contentLength > 0 ? u.contentLength : null;
  }
  if (u.statusCode != HttpStatus.partialContent) return null;
  final RegExpMatch? m = _rangeFromZero.firstMatch(
    u.headers.value(HttpHeaders.contentRangeHeader) ?? '',
  );
  return m == null ? null : int.tryParse(m[2]!);
}

VideoStartMeta _metaOf(HttpClientResponse u, int total) => VideoStartMeta(
  total: total,
  contentType: u.headers.value(HttpHeaders.contentTypeHeader),
  lastModified: u.headers.value(HttpHeaders.lastModifiedHeader),
  etag: u.headers.value(HttpHeaders.etagHeader),
);

/// Two HTTP dates name the same second (unparsable: compared as text).
bool _sameDate(String a, String b) {
  if (a == b) return true;
  try {
    return HttpDate.parse(a).millisecondsSinceEpoch ~/ 1000 ==
        HttpDate.parse(b).millisecondsSinceEpoch ~/ 1000;
  } on Object {
    return false;
  }
}

/// Whether the validators of [u] (Last-Modified, ETag) are those of the
/// cached start [m] when both sides carry one, and fit [key]. O(1)
/// (review P2-2: a server or proxy that ignores `If-Range` is caught).
bool _sameValidators(HttpClientResponse u, String key, VideoStartMeta m) {
  final String? lm = u.headers.value(HttpHeaders.lastModifiedHeader);
  final String? et = u.headers.value(HttpHeaders.etagHeader);
  if (!VideoStartKey.matches(key, total: m.total, lastModified: lm)) {
    return false;
  }
  if (m.lastModified != null && lm != null && !_sameDate(lm, m.lastModified!)) {
    return false;
  }
  return m.etag == null || et == null || et == m.etag;
}

/// Whether a 2xx answer to a later request of a start-served file is
/// still the file of the cached start [m] (size and validators). A 200
/// to a range request counts only when it is that very file.
bool _sameFile(HttpClientResponse u, String key, VideoStartMeta m) {
  final int? total = switch (u.statusCode) {
    HttpStatus.partialContent => int.tryParse(
      _rangeTotal
              .firstMatch(u.headers.value(HttpHeaders.contentRangeHeader) ?? '')
              ?.group(1) ??
          '',
    ),
    HttpStatus.ok => u.contentLength,
    _ => null,
  };
  return total == m.total && _sameValidators(u, key, m);
}

// ------------------------------------------------ start cache messages

/// Names one player open of the file [key] (the open id of its start
/// URL): the stale-byte guard is kept per open (review r2 N-1).
String _openTag(String key, String open) => '$key/$open';

/// Ends the open id of a start URL made while the start was surely not
/// cached (investigation F7): its requests do not ask the main isolate
/// for the start (a busy UI isolate held every cold open up to the lookup
/// timeout), they go to the server at once and the tee still stores the
/// start. The only cost: a pre-fetch of the same file that starts in the
/// few milliseconds before the player's first request is not joined.
const String _missMark = 'm';

class _StartLookup {
  const _StartLookup(this.id, this.key);
  final int id;
  final String key;
}

/// Answer to a lookup. With [more] the head is a pre-fetch still
/// downloading: its next bytes follow as [_StartChunk]s, then [_StartEnd].
class _StartReply {
  const _StartReply(this.id, this.meta, this.head, {this.more = false});
  final int id;
  final Map<String, Object?>? meta;
  final TransferableTypedData? head;
  final bool more;
}

class _StartChunk {
  const _StartChunk(this.id, this.data);
  final int id;
  final TransferableTypedData data;
}

class _StartEnd {
  const _StartEnd(this.id);
  final int id;
}

/// The player request [id] stopped following a joined pre-fetch (review
/// r2 N-4): the main side unpins it.
class _StartRelease {
  const _StartRelease(this.id);
  final int id;
}

class _StartStore {
  const _StartStore(this.key, this.meta, this.head);
  final String key;
  final Map<String, Object?> meta;
  final TransferableTypedData head;
}

/// The entry of [key] no longer matches the server's file. With [open]
/// (an [_openTag]) that player open got the old start and is refused, so
/// its player service reopens the file.
class _StartDrop {
  const _StartDrop(this.key, this.open);
  final String key;
  final String? open;
}

/// A cached start on the worker side: [head] now and, for a joined
/// pre-fetch, the bytes that follow it ([more]). [release] ends the
/// following (idempotent).
class _StartHit {
  const _StartHit(this.meta, this.head, this.more, this.release);
  final VideoStartMeta meta;
  final Uint8List head;
  final Stream<Uint8List>? more;
  final void Function() release;
}

/// Worker side of the start cache: asks the main isolate, which owns the
/// one shared index of the cache root (R05), for entries and hands it
/// heads to store. A lookup waits at most [lookupTimeout] (a busy main
/// isolate never holds a player: it counts as a miss).
class _StartClient {
  _StartClient(this.toMain, {required this.lookupTimeout});

  final SendPort toMain;
  final Duration lookupTimeout;
  final Map<int, Completer<_StartReply?>> _pending =
      <int, Completer<_StartReply?>>{};
  final Map<int, StreamController<Uint8List>> _joins =
      <int, StreamController<Uint8List>>{};
  int _next = 0;

  /// Keys whose file no longer matched the server: not used again by
  /// this relay (the drop may still be queued on the main side).
  final Set<String> dropped = <String>{};

  /// Player opens ([_openTag]) that got a cached start of a file that
  /// then changed (review P2-1): such a player must not resume past byte
  /// 0 with bytes of the new file, so its requests past byte 0 are
  /// refused for the rest of that open (its service reopens the file
  /// under a new open id). At most [_cap], oldest dropped.
  final LinkedHashSet<String> poisoned = LinkedHashSet<String>();

  /// Metadata of starts served from the cache, per player open
  /// ([_openTag]; at most [_cap], oldest dropped): a later request of
  /// that open past byte 0 must get the same file (size and
  /// validators), else it is refused and the open poisoned.
  final LinkedHashMap<String, VideoStartMeta> served =
      LinkedHashMap<String, VideoStartMeta>();
  static const int _cap = 64;

  /// Marked opens ([_missMark]) whose first request has been seen (at
  /// most [_cap], oldest dropped).
  final LinkedHashSet<String> _marked = LinkedHashSet<String>();

  /// True for the first request of the marked open [tag] only.
  bool firstOfMarkedOpen(String tag) {
    if (!_marked.add(tag)) return false;
    while (_marked.length > _cap) {
      _marked.remove(_marked.first);
    }
    return true;
  }

  Future<_StartHit?> lookup(String key) async {
    if (dropped.contains(key)) return null;
    final int id = _next++;
    final Completer<_StartReply?> c = Completer<_StartReply?>();
    _pending[id] = c;
    toMain.send(_StartLookup(id, key));
    final _StartReply? r;
    try {
      r = await c.future.timeout(lookupTimeout, onTimeout: () => null);
    } finally {
      _pending.remove(id);
    }
    final VideoStartMeta? meta = VideoStartMeta.fromJson(r?.meta);
    final TransferableTypedData? head = r?.head;
    if (meta == null || head == null) {
      head?.materialize();
      _endJoin(id);
      return null;
    }
    return _StartHit(
      meta,
      head.materialize().asUint8List(),
      _joins[id]?.stream,
      () => _endJoin(id),
    );
  }

  void onReply(_StartReply r) {
    final Completer<_StartReply?>? c = _pending[r.id];
    if (c != null && !c.isCompleted) {
      if (r.more) _joins[r.id] = StreamController<Uint8List>();
      c.complete(r);
    } else {
      // Answered after the timeout: free the transferred bytes, and
      // unpin a pre-fetch the main side joined for nobody (r2 N-4).
      r.head?.materialize();
      if (r.more) toMain.send(_StartRelease(r.id));
    }
  }

  void onChunk(_StartChunk m) {
    final Uint8List data = m.data.materialize().asUint8List();
    final StreamController<Uint8List>? c = _joins[m.id];
    if (c != null && !c.isClosed) c.add(data);
  }

  void onEnd(_StartEnd m) => _endJoin(m.id, ended: true);

  /// Stops following join [id]; unless the download [ended], tells the
  /// main side that this player left it, so it is unpinned (r2 N-4).
  void _endJoin(int id, {bool ended = false}) {
    final StreamController<Uint8List>? c = _joins.remove(id);
    if (c == null) return;
    if (!ended) toMain.send(_StartRelease(id));
    if (!c.isClosed) unawaited(c.close());
  }

  /// The start of [meta] went to the player open [tag] from the cache.
  void remember(String tag, VideoStartMeta meta) {
    served.remove(tag);
    served[tag] = meta;
    while (served.length > _cap) {
      served.remove(served.keys.first);
    }
  }

  void store(String key, VideoStartMeta meta, Uint8List head) {
    if (dropped.contains(key)) return;
    toMain.send(
      _StartStore(
        key,
        meta.toJson(),
        TransferableTypedData.fromList(<TypedData>[head]),
      ),
    );
  }

  /// Drops the entry of [key] (not used again by this relay). With
  /// [poison] (an [_openTag]) that open got the old start: its requests
  /// past byte 0 are refused from now on, so its guard is not needed.
  void drop(String key, {String? poison}) {
    dropped.add(key);
    if (poison != null) {
      served.remove(poison);
      poisoned
        ..remove(poison)
        ..add(poison);
      while (poisoned.length > _cap) {
        poisoned.remove(poisoned.first);
      }
    }
    toMain.send(_StartDrop(key, poison));
  }
}

/// Main side: answers the worker from the session's [VideoStartCache].
/// After [closed] (relay closed) nothing is stored or served (R06).
class _StartHost {
  _StartHost(this.cache);
  final VideoStartCache cache;
  SendPort? commands;
  bool closed = false;

  /// Next player open id of a start URL (review r2 N-1).
  int opens = 0;

  /// Player opens ([_openTag]) the worker refused because the file
  /// changed behind their start (at most 32, oldest dropped); the player
  /// service reopens such a file once from byte 0.
  final LinkedHashSet<String> mismatched = LinkedHashSet<String>();

  /// Stores held back instead of handled (tests: a store arriving after
  /// the relay closed, made deterministic).
  List<_StartStore>? held;

  /// Lookups left unanswered (tests: a busy main isolate).
  bool ignoreLookups = false;

  /// How each joined player request unpins its pre-fetch (r2 N-4).
  final Map<int, void Function()> _leaves = <int, void Function()>{};

  /// Handles a start-cache message from the worker; false for others.
  bool handle(Object? msg) {
    switch (msg) {
      case _StartLookup():
        if (!ignoreLookups) unawaited(_lookup(msg));
        return true;
      case _StartRelease():
        _leaves.remove(msg.id)?.call();
        return true;
      case _StartStore():
        final List<_StartStore>? h = held;
        if (h != null) {
          h.add(msg);
        } else {
          _store(msg);
        }
        return true;
      case _StartDrop():
        if (msg.open case final String open) {
          mismatched
            ..remove(open)
            ..add(open);
          while (mismatched.length > 32) {
            mismatched.remove(mismatched.first);
          }
        }
        unawaited(cache.remove(msg.key).catchError((Object _) {}));
        return true;
    }
    return false;
  }

  void _store(_StartStore msg) {
    final VideoStartMeta? meta = VideoStartMeta.fromJson(msg.meta);
    final Uint8List head = msg.head.materialize().asUint8List();
    if (!closed && meta != null) {
      unawaited(
        cache.store(msg.key, meta, head).catchError((Object _) => false),
      );
    }
  }

  /// Handles the stores [held] back, as they would have been on arrival.
  void releaseHeld() {
    final List<_StartStore> h = held ?? const <_StartStore>[];
    held = null;
    h.forEach(_store);
  }

  Future<void> _lookup(_StartLookup m) async {
    final InflightHead? f = closed ? null : cache.inflight(m.key);
    if (f != null && await _join(m.id, f)) return;
    VideoStartEntry? e;
    try {
      e = closed ? null : await cache.lookup(m.key);
    } catch (_) {
      e = null;
    }
    if (closed) e = null;
    commands?.send(
      _StartReply(
        m.id,
        e?.meta.toJson(),
        e == null ? null : TransferableTypedData.fromList(<TypedData>[e.head]),
      ),
    );
  }

  /// Lets the player request [id] stream the pre-fetch [f] of the same
  /// file: the bytes it has now, then each part as it arrives (review
  /// P2-3). A start is never slower than without the pre-fetch and no
  /// byte is downloaded twice. False (and the pre-fetch cancelled, so the
  /// player's own request stores the start) when the pre-fetch's headers
  /// do not come within [VideoStartCache.inflightWait].
  Future<bool> _join(int id, InflightHead f) async {
    final VideoStartMeta? meta = await f.meta(cache.inflightWait);
    final SendPort? to = commands;
    if (meta == null || closed || to == null) {
      f.cancel();
      return false;
    }
    cache.hits++;
    // Pinned while this player follows it (a Reels/Feed plan change does
    // not cancel it, and its overall deadline waits); unpinned once when
    // the player leaves or the download ends (review r2 N-4).
    f.join();
    bool left = false;
    void leave() {
      if (left) return;
      left = true;
      _leaves.remove(id);
      f.leave();
    }

    _leaves[id] = leave;
    // Same synchronous block: no part can arrive between the snapshot
    // and the subscription.
    to.send(
      _StartReply(
        id,
        meta.toJson(),
        TransferableTypedData.fromList(<TypedData>[f.bytes]),
        more: !f.done,
      ),
    );
    f.follow(
      (Uint8List part) {
        if (!closed && !left) {
          to.send(
            _StartChunk(id, TransferableTypedData.fromList(<TypedData>[part])),
          );
        }
      },
      () {
        final bool gone = left;
        leave();
        if (!closed && !gone) to.send(_StartEnd(id));
      },
    );
    return true;
  }
}

/// The upstream request for the rest after a cached start, so a headers
/// timeout can abort it (review r2 N-3), also when the timeout comes
/// before the request is open (it is then aborted as soon as it is).
class _RestCall {
  HttpClientRequest? _req;
  bool _aborted = false;

  void onRequest(HttpClientRequest q) {
    _req = q;
    if (_aborted) _abort(q);
  }

  void abort() {
    _aborted = true;
    final HttpClientRequest? q = _req;
    if (q != null) _abort(q);
  }

  static void _abort(HttpClientRequest q) {
    try {
      q.abort();
    } catch (_) {
      // Already finished.
    }
  }
}

/// Aborts the upstream body of [rest] if nobody reads it.
void _cancelRest(Future<_Upstream>? rest) {
  if (rest == null) return;
  unawaited(
    rest.then((_Upstream u) {
      try {
        unawaited(u.response.listen(null).cancel());
      } catch (_) {
        // Already being read.
      }
    }, onError: (Object _) {}),
  );
}
