// Read-ahead gate of the loopback relay (D71.5 r3 B1, D84.12: bandwidth
// goes to what the user watches). video_player_android builds its
// ExoPlayer with media3's default load control (50 s ahead, also while
// paused) and takes no buffer sizes from Dart (D32: no plugin fork), so
// the relay is where a player's reading ahead is held back: each direct
// file open through the start cache ([StartCacheRouter.routeStart]) has an
// open tag, and the player service caps how far into the file the relay
// passes the server's bytes for that open ([ReadAheadRouter]). Past the
// cap the relay stops reading upstream (the server's socket fills and
// waits) and hands the player a trickle of [MediaRelay.trickleBytes]
// every [MediaRelay.trickleEvery], so ExoPlayer's read timeout (8 s) never
// fires and it never counts a load error. Lifting the cap (the card
// becomes current, the playhead moves on) resumes the same socket at once.
//
// Memory: one small cap per capped open (at most [_RelayGates.maxCaps])
// and one throttle per open player response. O(1) work per piece.
part of 'media_relay.dart';

/// How far into a file the relay passes bytes for one player open.
///
/// A request starting at byte `s` of a file of `total` bytes may read up
/// to byte `max(s + floor, until × total)`, where `floor` is [floorBytes]
/// plus [floorFraction] × total (the larger of the two until instant-play
/// review r1 B3: a held player's 3 MiB now covers a file's index at the
/// front on top of its 2 s of media): every request (a start, a
/// seek, the index at the end of a file) gets its floor at once, and
/// [untilFraction] follows the playhead.
@immutable
class ReadAheadCap {
  const ReadAheadCap({
    this.floorBytes = 0,
    this.floorFraction = 0,
    this.untilFraction = 0,
  });

  final int floorBytes;
  final double floorFraction;
  final double untilFraction;

  /// Last byte offset (exclusive) a request from [start] may read.
  int limitFor(int start, int total) {
    final int floor = floorBytes + (floorFraction * total).floor();
    return max(start + floor, (untilFraction * total).floor());
  }

  @override
  bool operator ==(Object other) =>
      other is ReadAheadCap &&
      other.floorBytes == floorBytes &&
      other.floorFraction == floorFraction &&
      other.untilFraction == untilFraction;

  @override
  int get hashCode => Object.hash(floorBytes, floorFraction, untilFraction);

  @override
  String toString() =>
      'ReadAheadCap(floor $floorBytes B / $floorFraction, until $untilFraction)';
}

/// A router that can cap a player open's reading ahead.
abstract interface class ReadAheadRouter {
  /// Caps the open [startUrl] (a URL [StartCacheRouter.routeStart] made)
  /// to [cap]; null lifts the cap. Applies at once, also to responses
  /// already streaming. Other URLs are ignored.
  void capReadAhead(Uri startUrl, ReadAheadCap? cap);
}

/// Worker message: the cap of one open ([_openTag]).
class _CapRequest {
  const _CapRequest(this.tag, this.cap);
  final String tag;
  final ReadAheadCap? cap;
}

/// Caps per open and the throttles of the responses streaming for them.
class _RelayGates {
  _RelayGates({required this.trickleBytes, required this.trickleEvery});

  final int trickleBytes;
  final Duration trickleEvery;

  /// Most caps kept (oldest dropped: a leaked cap only means an old open
  /// reads freely again).
  static const int maxCaps = 256;

  final LinkedHashMap<String, ReadAheadCap> _caps =
      LinkedHashMap<String, ReadAheadCap>();
  final Map<String, Set<_Throttle>> _live = <String, Set<_Throttle>>{};

  ReadAheadCap? capOf(String tag) => _caps[tag];

  void set(String tag, ReadAheadCap? cap) {
    _caps.remove(tag);
    if (cap != null) {
      _caps[tag] = cap;
      while (_caps.length > maxCaps) {
        _caps.remove(_caps.keys.first);
      }
    }
    for (final _Throttle t in (_live[tag] ?? const <_Throttle>{}).toList()) {
      t._wake();
    }
  }

  /// A throttle for a response of the open [tag] carrying bytes [start]..
  /// of a file of [total] bytes.
  _Throttle open(String tag, int start, int total) {
    final _Throttle t = _Throttle._(this, tag, start, total);
    (_live[tag] ??= <_Throttle>{}).add(t);
    return t;
  }

  void _drop(_Throttle t) {
    final Set<_Throttle>? s = _live[t.tag];
    if (s == null) return;
    s.remove(t);
    if (s.isEmpty) _live.remove(t.tag);
  }
}

/// Holds one response's body at its open's cap (see library).
class _Throttle {
  _Throttle._(this._gates, this.tag, this.start, this.total);

  final _RelayGates _gates;
  final String tag;
  final int start;
  final int total;

  /// Bytes of the body passed on so far.
  int sent = 0;
  bool _closed = false;
  Completer<void>? _waiter;

  /// Bytes that may go now (a large number without a cap).
  int get _room {
    final ReadAheadCap? cap = _gates.capOf(tag);
    if (cap == null) return 1 << 62;
    return cap.limitFor(start, total) - (start + sent);
  }

  void _wake() {
    final Completer<void>? w = _waiter;
    _waiter = null;
    if (w != null && !w.isCompleted) w.complete();
  }

  /// Passes [chunk] to [write] as the cap allows: at once up to the cap,
  /// then a trickle until the cap moves. Ends early once [close]d.
  Future<void> deliver(
    List<int> chunk,
    Future<void> Function(List<int> piece) write,
  ) async {
    int off = 0;
    while (off < chunk.length && !_closed) {
      int room = _room;
      if (room <= 0) {
        final Completer<void> w = _waiter = Completer<void>();
        final Timer timer = Timer(_gates.trickleEvery, _wake);
        await w.future;
        timer.cancel();
        if (_closed) return;
        room = _room;
        if (room <= 0) room = _gates.trickleBytes;
      }
      final int n = min(room, chunk.length - off);
      final List<int> piece = off == 0 && n == chunk.length
          ? chunk
          : (chunk is Uint8List
                ? Uint8List.sublistView(chunk, off, off + n)
                : chunk.sublist(off, off + n));
      await write(piece);
      off += n;
      sent += n;
    }
  }

  void close() {
    if (_closed) return;
    _closed = true;
    _gates._drop(this);
    _wake();
  }
}

final RegExp _contentRange = RegExp(r'^bytes (\d+)-\d+/(\d+)$');

/// First byte and file size of an upstream body ([u]: 206 with a
/// Content-Range, or a whole-file 200), or null when unknown.
({int start, int total})? _bodyRange(HttpClientResponse u) {
  if (u.statusCode == HttpStatus.ok) {
    return u.contentLength > 0 ? (start: 0, total: u.contentLength) : null;
  }
  if (u.statusCode != HttpStatus.partialContent) return null;
  final RegExpMatch? m = _contentRange.firstMatch(
    u.headers.value(HttpHeaders.contentRangeHeader) ?? '',
  );
  if (m == null) return null;
  final int? a = int.tryParse(m[1]!);
  final int? t = int.tryParse(m[2]!);
  return a == null || t == null ? null : (start: a, total: t);
}
