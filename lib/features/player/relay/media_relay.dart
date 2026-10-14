/// In-app loopback relay that enforces the ApiKey origin rule for every
/// media byte the player fetches (ADR-08 Amendment 1, SECURITY-PRIVACY §2).
///
/// ExoPlayer applies request headers to every request of a player,
/// including cross-origin redirects and cross-origin playlist entries. So
/// the player is never given headers or upstream URLs: it only sees
/// `http://127.0.0.1:<port>/<token>/...` URLs, and this relay
///
/// * attaches `ApiKey` only when the upstream origin equals the session
///   origin (the existing [MediaUrlResolver.isSessionOrigin] rule),
/// * follows redirects itself, re-checking that rule on every hop and
///   closing every hop's unused body unread instead of reading it,
/// * rewrites HLS and DASH manifests so every child location comes back
///   through the relay,
/// * passes `Range` through and streams bodies with backpressure in chunks
///   of at most [MediaRelay.chunkSize] bytes (O(1) memory per request),
/// * binds loopback only and rejects requests without the per-session
///   random path token,
/// * never logs the key,
/// * serves the first bytes of direct files from the video start cache
///   (D44) when the player URL carries a start key
///   (`RelayUrlCodec.wrapStart`) and continues from the server at the
///   first byte not cached; a miss is stored while it streams ("tee"), and
///   [MediaRelay.prefetch] warms the next Reels/Feed items.
library;

import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show immutable, visibleForTesting;

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../../data/connection/proxy_settings.dart';
import '../../../data/connection/tls_trust.dart';
import '../../../data/media/media_url.dart';
import '../../../data/media/video_start_cache.dart';
import 'manifest_rewriter.dart';
import 'relay_url.dart';

part 'media_relay_chunks.dart';
part 'media_relay_fetch.dart';
part 'media_relay_gate.dart';
part 'media_relay_start.dart';
part 'media_relay_start_serve.dart';
part 'media_relay_status.dart';
part 'media_relay_types.dart';
part 'media_relay_worker.dart';

/// What the player layer needs from the relay: URLs to hand the player and
/// key-scoped fetches for small side files (captions, sprite sheets).
abstract interface class MediaRouter {
  /// URL the player should open instead of [upstream].
  Uri route(Uri upstream);

  /// Downloads [upstream] with the same key rule and redirect handling as
  /// relayed player requests. At most [maxBytes] are accepted. One clock of
  /// [fetchHeadersTimeout] covers the whole redirect chain: the headers of
  /// its final hop must arrive within it, else a [TimeoutFailure] answers
  /// (CORE-04).
  Future<Result<Uint8List>> fetch(Uri upstream, {int maxBytes});
}

/// A router that can mark a direct file as start-cacheable (D44).
abstract interface class StartCacheRouter {
  /// Like [MediaRouter.route], for a direct file whose start is cached
  /// under [startKey] (a [VideoStartKey]). Each call is one player open:
  /// the URL carries a fresh open id, and the relay's stale-byte guard is
  /// kept per open (D44 review r2 N-1), so a reopen needs a new call.
  Uri routeStart(Uri upstream, String startKey);

  /// Whether the relay found, for the player open [startUrl] (a URL
  /// [routeStart] made), the file changed behind the cached start that
  /// player got (and forgets it): the player's source error then comes
  /// from the relay refusing to join the new file to the old start, and
  /// reopening the file from byte 0 plays the new file (review P2-1).
  bool takeStartMismatch(Uri startUrl);
}

/// Request handling shared by the relay worker isolate (serving the
/// player) and the main isolate (side-file fetches). Holds one upstream
/// HTTP client.
class _RelayCore {
  _RelayCore(
    this._client, {
    required Uri sessionBase,
    required String? apiKey,
    this.proxy = ProxyHeaders.none,
    required this.codec,
    required this.log,
    required this.chunkSize,
    required this.maxRedirects,
    required this.maxManifestBytes,
    this.onHop,
    this.start,
    this.headBytes = kVideoStartHeadBytes,
    this.restTimeout = const Duration(seconds: 15),
    _RelayGates? gates,
  })  : gates = gates ??
            _RelayGates(trickleBytes: 512, trickleEvery: const Duration(seconds: 2)),
        _origin = MediaUrlResolver.forBase(sessionBase),
        _apiKey = (apiKey == null || apiKey.isEmpty) ? null : apiKey,
        _rewriter = ManifestRewriter(codec);

  final HttpClient _client;
  final MediaUrlResolver _origin;
  final String? _apiKey;

  /// The server's proxy headers (D115): per hop, only on their origin.
  final ProxyHeaders proxy;
  final ManifestRewriter _rewriter;
  final RelayUrlCodec codec;
  final void Function(String message) log;
  final int chunkSize;
  final int maxRedirects;
  final int maxManifestBytes;
  final void Function(RelayHop hop)? onHop;

  /// Start cache access (worker side); null when the cache is not used.
  final _StartClient? start;

  /// Most bytes of a file kept in the start cache.
  final int headBytes;

  /// Longest wait for the headers, and for the next bytes, of the
  /// server's rest after a cached start (review P3-6).
  final Duration restTimeout;

  /// Read-ahead caps per player open (D71.5 r3 B1, `media_relay_gate.dart`).
  final _RelayGates gates;

  final Set<StreamSubscription<List<int>>> _pipes =
      <StreamSubscription<List<int>>>{};

  /// Player sockets with a body in flight (destroyed on [close]).
  final Set<Socket> _players = <Socket>{};
  bool _closed = false;

  /// Largest single chunk written to a player response so far.
  int maxChunkWritten = 0;

  bool attachesKeyTo(Uri url) =>
      _apiKey != null && _origin.isSessionOrigin(url);

  /// Aborts every upstream request and open pipe.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    // Force-closing the client ends every upstream body; cancelling is not
    // awaited because a pipe blocked on a silent upstream only finishes
    // once that body ends.
    _client.close(force: true);
    for (final StreamSubscription<List<int>> s in _pipes.toList()) {
      unawaited(s.cancel());
    }
    _pipes.clear();
    for (final Socket p in _players.toList()) {
      p.destroy();
    }
    _players.clear();
  }

  // ------------------------------------------------------------------ upstream

  Future<_Upstream> _send(
    String method,
    Uri target,
    Map<String, String> pass, {
    void Function(HttpClientRequest request)? onRequest,
    void Function(HttpClientResponse response)? onResponse,
    bool sessionHopsOnly = false,
  }) async {
    Uri url = target;
    String m = method;
    for (int hop = 0;; hop++) {
      final HttpClientRequest req = await _client.openUrl(m, url);
      onRequest?.call(req);
      req.followRedirects = false;
      req.persistentConnection = true;
      pass.forEach(req.headers.set);
      req.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
      final Map<String, String> viaProxy = proxy.forUrl(url);
      viaProxy.forEach(req.headers.set);
      final bool withKey = attachesKeyTo(url);
      if (withKey) req.headers.set('ApiKey', _apiKey!);
      final HttpClientResponse res = await req.close();
      onResponse?.call(res);
      final int status = res.statusCode;
      final String? location = res.headers.value(HttpHeaders.locationHeader);
      final bool redirect = location != null &&
          (status == 301 || status == 302 || status == 303 || status == 307 || status == 308);
      final RelayHop info = RelayHop(
        method: m,
        origin: '${url.scheme}://${url.host}:${url.port}',
        path: url.path,
        status: status,
        keyAttached: withKey,
        proxyHeadersAttached: viaProxy.isNotEmpty,
        redirected: redirect,
      );
      onHop?.call(info);
      log('media relay $info');
      if (!redirect) return _Upstream(res, url);
      // No hop's body is ever read, so every one of them is closed unread
      // (CORE-04): a redirect that answers slowly or endlessly must not
      // hold the hop that follows. The cost is one TCP connect per
      // redirect instead of a reused one, negligible next to a video start.
      await _closeUnread(res);
      if (hop >= maxRedirects) throw const _TooManyRedirects();
      final Uri next;
      try {
        next = url.resolve(location);
      } on FormatException {
        throw const _BadRedirect();
      }
      if (next.scheme != 'http' && next.scheme != 'https') {
        throw const _BadRedirect();
      }
      // The missing-file probe never follows a hop off the session origin.
      if (sessionHopsOnly && !_origin.isSessionOrigin(next)) throw const _ForeignHop();
      url = next;
      if (status == 303 && m != 'HEAD') m = 'GET';
    }
  }

  static Future<Uint8List> _readAll(Stream<List<int>> body, int maxBytes) async {
    final BytesBuilder b = BytesBuilder(copy: false);
    await for (final List<int> part in body) {
      b.add(part);
      if (b.length > maxBytes) throw const _TooLarge();
    }
    return b.takeBytes();
  }

  // -------------------------------------------------------------------- player

  Future<void> handle(HttpRequest request) async {
    final HttpResponse res = request.response;
    bool headersSent = false;
    HttpClientResponse? unread;
    try {
      final RelayTarget? t = _closed
          ? null
          : codec.unwrapTarget(request.uri.path, request.uri.query);
      final Uri? target = t?.url;
      if (target == null) {
        log('media relay rejected a request without a valid token');
        await request.drain<void>();
        res.statusCode = HttpStatus.notFound;
        await res.close();
        return;
      }
      final String method = request.method.toUpperCase();
      if (method != 'GET' && method != 'HEAD') {
        await request.drain<void>();
        res.statusCode = HttpStatus.methodNotAllowed;
        await res.close();
        return;
      }
      final Map<String, String> pass = <String, String>{
        for (final String h in _forwardRequestHeaders)
          if (request.headers.value(h) case final String v) h: v,
      };
      final String? open = t?.open;
      final String? startKey =
          start == null || method != 'GET' || open == null ? null : t?.startKey;
      _StartPlan? plan;
      if (startKey != null) {
        plan = await _startPrelude(request, target, startKey, open!, pass);
        if (plan.done) {
          headersSent = true;
          return;
        }
      }
      final _Upstream up = await _send(method, target, pass);
      final HttpClientResponse u = up.response;
      unread = u;
      if (plan != null && await _startCheck(request, u, startKey!, plan)) {
        unread = null;
        headersSent = true;
        return;
      }
      final ManifestKind? manifest = method == 'GET' && u.statusCode == HttpStatus.ok
          ? detectManifest(u.headers.value(HttpHeaders.contentTypeHeader), up.url)
          : null;
      if (manifest != null) {
        unread = null;
        final Uint8List raw = await _readAll(u, maxManifestBytes);
        final String text = utf8.decode(raw, allowMalformed: true);
        final String rewritten = manifest == ManifestKind.hls
            ? _rewriter.rewriteHls(text, up.url)
            : _rewriter.rewriteDash(text, up.url);
        final List<int> out = utf8.encode(rewritten);
        res.statusCode = HttpStatus.ok;
        final String? ct = u.headers.value(HttpHeaders.contentTypeHeader);
        if (ct != null) res.headers.set(HttpHeaders.contentTypeHeader, ct);
        res.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
        res.contentLength = out.length;
        headersSent = true;
        res.add(out);
        await res.close();
        return;
      }
      res.statusCode = u.statusCode;
      for (final String h in _forwardResponseHeaders) {
        final String? v = u.headers.value(h);
        if (v != null) res.headers.set(h, v);
      }
      if (u.contentLength >= 0) res.contentLength = u.contentLength;
      if (method == 'HEAD') {
        headersSent = true;
        unread = null;
        // A HEAD response has no body to read: close the connection.
        await _closeUnread(u);
        await res.close();
        return;
      }
      // The body goes over the raw socket: dart:io's HttpResponse drops
      // writes to a player that went away without ever reporting it, so a
      // released player's stream (a live ffmpeg transcode on the server)
      // would be read to its end. On the raw socket the player's close is
      // seen at once and the upstream request is aborted.
      res.persistentConnection = false;
      final bool chunked = u.contentLength < 0;
      res.headers.chunkedTransferEncoding = chunked;
      headersSent = true;
      final Socket player = await res.detachSocket();
      unread = null;
      final VideoStartMeta? teeMeta =
          startKey == null ? null : _teeMetaOf(u, startKey);
      final ({int start, int total})? span =
          startKey == null ? null : _bodyRange(u);
      await _pipe(
        teeMeta == null ? u : _tee(u, startKey!, teeMeta),
        player,
        chunked: chunked,
        gate: span == null
            ? null
            : gates.open(_openTag(startKey!, open!), span.start, span.total),
      );
    } catch (e) {
      // An upstream body nobody will read: abort it (its connection closes,
      // so the server ends the transcode behind it).
      if (unread != null) {
        try {
          unawaited(unread.listen(null).cancel());
        } catch (_) {
          // Already being read.
        }
      }
      if (!headersSent) {
        try {
          res.statusCode = HttpStatus.badGateway;
          await res.close();
        } catch (_) {
          // Player already gone.
        }
      }
      if (!_closed && e is! SocketException && e is! HttpException) {
        log('media relay request ended: ${e.runtimeType}');
      }
    }
  }

  /// Copies [src] to the [player] socket in pieces of at most [chunkSize]
  /// bytes, waiting for each piece to be flushed before reading the next
  /// (backpressure: at most one piece is buffered per request). With
  /// [chunked] each piece is framed as an HTTP/1.1 chunk and the body ends
  /// with the last chunk, so a cut stream is never taken for a complete
  /// one. The player closing its end (released, seeking, gone) aborts the
  /// upstream request at once; any failure destroys the player socket.
  /// With [gate] the body is held at its open's read-ahead cap.
  Future<void> _pipe(
    Stream<List<int>> src,
    Socket player, {
    required bool chunked,
    _Throttle? gate,
  }) async {
    final Completer<void> done = Completer<void>();
    late final StreamSubscription<List<int>> sub;
    late final StreamSubscription<Uint8List> watch;
    Future<void> write(List<int> chunk) {
      if (chunk.length > maxChunkWritten) maxChunkWritten = chunk.length;
      if (chunked) {
        player.add(ascii.encode(chunk.length.toRadixString(16)));
        player.add(_crlf);
        player.add(chunk);
        player.add(_crlf);
      } else {
        player.add(chunk);
      }
      return player.flush();
    }

    void fail(Object e) {
      gate?.close();
      _pipes.remove(sub);
      _players.remove(player);
      unawaited(sub.cancel());
      unawaited(watch.cancel());
      player.destroy();
      if (!done.isCompleted) done.completeError(e);
    }

    // Reading the player's side only to see it close.
    watch = player.listen(
      (_) {},
      onError: (Object e) => fail(e),
      onDone: () => fail(const SocketException('player left')),
      cancelOnError: true,
    );
    sub = fixedChunks(src, chunkSize).listen(
      (List<int> chunk) {
        if (chunk.isEmpty) return;
        sub.pause();
        (gate == null ? write(chunk) : gate.deliver(chunk, write)).then((_) {
          if (!done.isCompleted) sub.resume();
        }, onError: fail);
      },
      onError: fail,
      onDone: () {
        _pipes.remove(sub);
        if (!done.isCompleted) done.complete();
      },
      cancelOnError: true,
    );
    _pipes.add(sub);
    _players.add(player);
    if (_closed) fail(const SocketException('relay closed'));
    await done.future;
    // Complete body: end it and close the connection.
    try {
      if (chunked) player.add(_lastChunk);
      await player.flush();
      await watch.cancel();
      await player.close();
    } catch (_) {
      // Player gone meanwhile; nothing left to send.
    } finally {
      gate?.close();
      _players.remove(player);
      player.destroy();
    }
  }
}

/// A worker that exited or failed before its relay was ready; safe to retry.
class MediaRelayStartException implements Exception {
  const MediaRelayStartException();

  @override
  String toString() => 'Media relay failed to start';
}

/// The loopback relay. One per [ServerSession]; closed with it.
///
/// Player traffic is served by a background isolate; [fetch] (captions,
/// sprite sheets) runs on the calling isolate with the same rules.
class MediaRelay
    implements
        MediaRouter,
        StartCacheRouter,
        UpstreamStatusRouter,
        ReadAheadRouter,
        VideoStartPrefetch {
  MediaRelay._(
    this.codec,
    this._isolate,
    this._commands,
    this._fromWorker,
    this._local,
    this._startHost,
    this._prefetcher,
  );

  /// Starts a relay for the session whose server base URL is [sessionBase].
  ///
  /// [apiKey] and [proxyHeaders] (D115) are sent only to [sessionBase]'s
  /// origin, re-checked on every hop in both isolates. [trust] is the
  /// server's certificate rule (system trust or the user-pinned
  /// fingerprint). [onHop] sees every upstream hop (origin, path, status,
  /// whether the key was sent; never header values).
  ///
  /// With [startCache] (D44) player URLs made by [routeStart] are served
  /// from and stored into it, and [prefetch] warms it when
  /// [prefetchAllowed] says so (metered networks, data saver).
  static Future<MediaRelay> start({
    required Uri sessionBase,
    required String? apiKey,
    ProxyHeaders proxyHeaders = ProxyHeaders.none,
    CertificateTrustHook trust = const SystemTrustOnly(),
    RedactingLogger? log,
    int chunkSize = defaultChunkSize,
    int maxRedirects = 8,
    int maxManifestBytes = 16 * 1024 * 1024,
    Random? random,
    void Function(RelayHop hop)? onHop,
    VideoStartCache? startCache,
    Future<bool> Function()? prefetchAllowed,
    // 250 ms: a busy main isolate never holds a player start longer (was 1.5 s).
    Duration startLookupTimeout = const Duration(milliseconds: 250),
    Duration prefetchDeadline = const Duration(seconds: 15),
    Duration prefetchIdle = const Duration(seconds: 5),
    Duration startRestTimeout = const Duration(seconds: 15),
    int trickleBytes = MediaRelay.trickleBytes,
    Duration trickleEvery = MediaRelay.trickleEvery,
  }) async {
    final RedactingLogger out = log ?? logger;
    final _StartHost? host = startCache == null ? null : _StartHost(startCache);
    final String token = newToken(random ?? Random.secure());
    final ReceivePort fromWorker = ReceivePort();
    final Completer<_Ready> ready = Completer<_Ready>();
    final Completer<void> died = Completer<void>();
    fromWorker.listen((Object? msg) {
      if (msg is RelayHop) {
        onHop?.call(msg);
        out.debug('media relay $msg');
      } else if (msg is _LogLine) {
        out.debug(msg.text);
      } else if (host != null && host.handle(msg)) {
        // Start cache request from the worker.
      } else if (msg is _Ready) {
        host?.commands = msg.commands;
        if (!ready.isCompleted) ready.complete(msg);
      } else if (msg is List || msg == null) {
        // An uncaught error (List) or the worker's exit (null): before
        // start it failed to start; after, the relay is dead and every
        // player URL would fail until it is replaced.
        if (!ready.isCompleted) {
          ready.completeError(const MediaRelayStartException());
        } else if (!died.isCompleted) {
          died.complete();
        }
      }
    });
    final Isolate isolate = await Isolate.spawn<_WorkerConfig>(
      _relayWorker,
      _WorkerConfig(
        toMain: fromWorker.sendPort,
        sessionBase: sessionBase,
        apiKey: apiKey,
        proxy: proxyHeaders,
        token: token,
        trust: trust,
        chunkSize: chunkSize,
        maxRedirects: maxRedirects,
        maxManifestBytes: maxManifestBytes,
        startCache: host != null,
        headBytes: startCache?.headBytes ?? kVideoStartHeadBytes,
        startLookupTimeout: startLookupTimeout,
        startRestTimeout: startRestTimeout,
        trickleBytes: trickleBytes,
        trickleEvery: trickleEvery,
      ),
      onError: fromWorker.sendPort,
      onExit: fromWorker.sendPort,
      debugName: 'media-relay',
    );
    final _Ready r;
    try {
      r = await ready.future.timeout(startTimeout);
    } catch (_) {
      isolate.kill(priority: Isolate.immediate);
      fromWorker.close();
      rethrow;
    }
    final RelayUrlCodec codec = RelayUrlCodec(port: r.port, token: token);
    final _RelayCore local = _RelayCore(
      _applyDebugConnectDelay(
        createIoHttpClient(trust: trust)..autoUncompress = false,
        trust,
      ),
      sessionBase: sessionBase,
      apiKey: apiKey,
      proxy: proxyHeaders,
      codec: codec,
      log: out.debug,
      onHop: (RelayHop h) {
        onHop?.call(h);
        out.debug('media relay $h');
      },
      chunkSize: chunkSize,
      maxRedirects: maxRedirects,
      maxManifestBytes: maxManifestBytes,
    );
    final StartPrefetcher? prefetcher = startCache == null
        ? null
        : StartPrefetcher(
            cache: startCache,
            fetch:
                (
                  Uri u,
                  String k,
                  int n,
                  Future<void> cancel,
                  InflightHead progress,
                ) => local.fetchHead(
                  u,
                  k,
                  n,
                  cancel,
                  into: progress,
                  deadline: prefetchDeadline,
                  idle: prefetchIdle,
                ),
            allowed: prefetchAllowed,
          );
    return MediaRelay._(
      codec,
      isolate,
      r.commands,
      fromWorker,
      local,
      host,
      prefetcher,
    ).._died = died.future;
  }

  /// Longest wait for the worker isolate to start listening.
  static const Duration startTimeout = Duration(seconds: 10);

  late final Future<void> _died;

  /// Completes if the worker isolate dies while the relay is open (an
  /// uncaught error): its owner replaces the relay so playback never stays
  /// broken. Also completes after [close].
  Future<void> get died => _died;

  /// Kills the worker as a crash would (tests only).
  @visibleForTesting
  void debugKillWorker() => _isolate.kill(priority: Isolate.immediate);

  /// Bytes a capped player open gets per [trickleEvery] past its cap
  /// (ExoPlayer's read timeout is 8 s: a trickle keeps it from counting
  /// a load error; ~0.9 MB an hour per held player).
  static const int trickleBytes = 512;
  static const Duration trickleEvery = Duration(seconds: 2);

  /// 64 KiB: the largest piece of a body held per request.
  static const int defaultChunkSize = 64 * 1024;

  /// 32 random bytes, base64url without padding (43 characters).
  static String newToken(Random random) => base64Url
      .encode(List<int>.generate(32, (_) => random.nextInt(256)))
      .replaceAll('=', '');

  /// Encoder/decoder for this relay's URLs.
  final RelayUrlCodec codec;
  final Isolate _isolate;
  final SendPort _commands;
  final ReceivePort _fromWorker;
  final _RelayCore _local;
  final _StartHost? _startHost;
  final StartPrefetcher? _prefetcher;
  bool _closed = false;

  /// The start pre-fetcher (tests, numbers); null without a start cache.
  StartPrefetcher? get prefetcher => _prefetcher;

  /// Loopback port.
  int get port => codec.port;
  bool get isClosed => _closed;

  /// Whether a request to [url] carries the ApiKey header.
  bool attachesKeyTo(Uri url) => _local.attachesKeyTo(url);

  @override
  Uri route(Uri upstream) => codec.wrap(upstream);

  /// A start-cacheable URL for the direct file [upstream]; a plain [route]
  /// without a start cache or while it is off (0 MB: no copies made).
  /// An open id ending in [_missMark] (F7): the start was surely not
  /// cached when the URL was made, so the worker skips its lookup.
  @override
  Uri routeStart(Uri upstream, String startKey) {
    final _StartHost? h = _startHost;
    if (h == null || !h.cache.enabled) return codec.wrap(upstream);
    final bool miss = h.cache.knownMiss(startKey);
    if (miss) h.cache.misses++;
    final String open = '${h.opens++}${miss ? _missMark : ''}';
    return codec.wrapStart(upstream, startKey, open: open);
  }

  @override
  bool takeStartMismatch(Uri startUrl) {
    final RelayTarget? t = codec.unwrapTarget(startUrl.path, startUrl.query);
    final String? key = t?.startKey;
    final String? open = t?.open;
    if (key == null || open == null) return false;
    return _startHost?.mismatched.remove(_openTag(key, open)) ?? false;
  }

  /// Holds the worker's start stores until [debugReleaseStartStores]
  /// (tests: a store that arrives after [close] is dropped, R06).
  @visibleForTesting
  void debugHoldStartStores() => _startHost?.held ??= <_StartStore>[];

  /// Handles the held stores as they would have been on arrival.
  @visibleForTesting
  void debugReleaseStartStores() => _startHost?.releaseHeld();

  /// Number of start stores held (tests).
  @visibleForTesting
  int get debugHeldStartStores => _startHost?.held?.length ?? 0;

  /// While true, start-cache lookups are not answered, so the worker
  /// counts them as misses after its lookup timeout (tests: the "busy
  /// main isolate" path, review r2 N-2).
  @visibleForTesting
  void debugIgnoreStartLookups(bool v) => _startHost?.ignoreLookups = v;

  @override
  void capReadAhead(Uri startUrl, ReadAheadCap? cap) {
    if (_closed) return;
    final RelayTarget? t = codec.unwrapTarget(startUrl.path, startUrl.query);
    final String? key = t?.startKey;
    final String? open = t?.open;
    if (key == null || open == null) return;
    _commands.send(_CapRequest(_openTag(key, open), cap));
  }

  @override
  void prefetch({
    required String owner,
    required String tag,
    required Uri url,
    required String key,
  }) {
    if (_closed) return;
    _prefetcher?.prefetch(owner: owner, tag: tag, url: url, key: key);
  }

  @override
  void retain(String owner, Set<String> tags) =>
      _prefetcher?.retain(owner, tags);

  @override
  Future<Result<Uint8List>> fetch(Uri upstream,
      {int maxBytes = 32 * 1024 * 1024}) async {
    if (_closed) return const Err<Uint8List>(CancelledFailure());
    return _local.fetch(upstream, maxBytes);
  }

  @override
  Future<int?> upstreamStatus(Uri upstream) async {
    if (_closed) return null;
    return _local.upstreamStatus(upstream);
  }

  /// Largest single body piece the worker has written to a player
  /// response (tests; proves the chunk bound).
  Future<int> maxChunkWritten() async {
    if (_closed) return 0;
    final ReceivePort reply = ReceivePort();
    _commands.send(_StatsRequest(reply.sendPort));
    return await reply.first as int;
  }

  /// Stops listening, aborts every upstream request and open pipe, and ends
  /// the worker isolate. Relay URLs stop working afterwards.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _startHost?.closed = true;
    _prefetcher?.close();
    await _local.close();
    final ReceivePort reply = ReceivePort();
    _commands.send(_CloseRequest(reply.sendPort));
    try {
      await reply.first.timeout(const Duration(seconds: 3));
    } catch (_) {
      // Worker did not answer; it is killed below.
    }
    reply.close();
    _isolate.kill(priority: Isolate.immediate);
    _fromWorker.close();
  }
}
