import 'dart:async';
import 'dart:collection';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/scheduler.dart';
import 'package:http/http.dart' as http;

import '../../core/image_view_tracking.dart';
import '../connection/proxy_settings.dart';
import 'image_disk_cache.dart';
import 'image_link_speed.dart';
import 'media_outcome.dart';
import 'media_url.dart';
import 'origin_scoped_get.dart';

export 'media_outcome.dart';

part 'session_images_jobs.dart';
part 'session_images_retry.dart';
part 'session_images_wants.dart';
part 'session_network_image.dart';

/// Deadlines, size cap, concurrency and retry schedule of image downloads
/// (R07; media rework R1a, R4a, R7: `.planning/flutter/MEDIA-REWORK-DESIGN.md`).
///
/// No total deadline by default: the final response headers must arrive
/// within [firstByteTimeout] (whole redirect chain), then the body must
/// keep at least min([floorBytes], what is left) per sliding [floorWindow]
/// and send something every [idleTimeout]. 64 MiB per response, 6
/// downloads at once per session. Encoded-response memory is O(C × B) with
/// C ≤ [concurrency] and B ≤ [maxBytes] per response.
@immutable
class ImageFetchLimits {
  const ImageFetchLimits({
    this.timeout,
    this.idleTimeout = const Duration(seconds: 10),
    this.firstByteTimeout = const Duration(seconds: 20),
    this.floorBytes = 32 * 1024,
    this.floorWindow = const Duration(seconds: 20),
    this.maxBytes = 64 * 1024 * 1024,
    this.concurrency = 6,
    this.releaseGrace,
    this.preemptAfter = const Duration(seconds: 1),
    this.maxRequeues = 3,
    this.preemptNearFinish = const Duration(seconds: 2),
    this.brokenRetries = 3,
    this.slowAfterServerErrors = 6,
    this.fastSchedule = const <Duration>[
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
      Duration(seconds: 16),
      Duration(seconds: 30),
    ],
    this.slowInterval = const Duration(minutes: 5),
    this.recheckInterval = const Duration(minutes: 15),
    this.retryAfterCap = const Duration(minutes: 10),
  });

  /// End-to-end deadline; null (the default) = none (R7).
  final Duration? timeout;

  /// Longest pause between body chunks.
  final Duration idleTimeout;

  /// Longest wait for the final response headers over the whole chain.
  final Duration? firstByteTimeout;

  /// Throughput floor (null = none): bytes per [floorWindow].
  final int? floorBytes;
  final Duration floorWindow;
  final int maxBytes;
  final int concurrency;

  /// Wait after a URL's last want before its download stops (R1). Null
  /// (the default): until the end of the current frame (the next one when
  /// released between frames); a duration: a timer (tests).
  final Duration? releaseGrace;

  /// A foreground job waiting this long may take a read-ahead slot (R1a).
  final Duration preemptAfter;

  /// Most times one job is requeued by preemption.
  final int maxRequeues;

  /// A running job this close to finishing is not preempted.
  final Duration preemptNearFinish;

  /// Tries an undecodable file gets per session before it is left alone.
  final int brokenRetries;

  /// Own-server 5xx answers after which a URL moves to the slow lane.
  final int slowAfterServerErrors;

  /// Fast-lane waits; the last one repeats (±20 % jitter per URL).
  final List<Duration> fastSchedule;
  final Duration slowInterval;

  /// Re-check of a gone or broken-capped picture still wanted.
  final Duration recheckInterval;

  /// Upper bound of a server's `Retry-After`.
  final Duration retryAfterCap;
}

/// Who waits for an image: what is on screen now ([foreground], the
/// default) goes before warm-ups for what may come next ([background]).
enum ImageFetchPriority { foreground, background }

/// What a want is for (R1a): a picture on screen ([display]) is never
/// preempted once running; [readAhead] (tickets, decode-ahead, warm-ups,
/// sprites) may be.
enum WantKind { display, readAhead }

/// One holder's live interest in a URL (media rework R1). A download stops
/// only after the last want of its URL is released (plus a short grace).
/// Ride it on a provider ([SessionNetworkImage.want]) so the completer the
/// provider creates is owned by it.
final class ImageWant {
  ImageWant._(this._loader, this.url, this.priority, this.kind);

  final SessionImageLoader _loader;
  final Uri url;
  final ImageFetchPriority priority;
  final WantKind kind;
  bool _released = false;

  bool get isReleased => _released;

  /// Bumped when the loader asks the URL's pictures to load again (a retry
  /// is due, the server came back, the user asked). Valid while held.
  ValueListenable<int> get retrySignal =>
      _released ? const _SilentSignal() : _loader._entryFor(url).epoch;

  /// Lets go. [abandoned]: the holder's decode that never painted; it is
  /// dropped from the image cache if the download stops. Idempotent.
  void release({ImageProvider<Object>? abandoned}) =>
      _loader._releaseWant(this, abandoned);
}

/// The signal of a released want: it never fires and holds no listeners,
/// so nothing is allocated or left undisposed (review r1 P3-2).
final class _SilentSignal implements ValueListenable<int> {
  const _SilentSignal();

  @override
  int get value => 0;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

/// A byte-only fetch with its own read-ahead want
/// ([SessionImageLoader.fetchTicket]).
final class ImageFetchTicket {
  ImageFetchTicket._(this.want, this.bytes);

  final ImageWant want;
  final Future<Uint8List> bytes;

  /// Gives the fetch up (the download stops if nobody else wants it).
  void release() => want.release();
}

/// Old-style cancel token (step-1 adapter, removed in step 5): a load with
/// a token holds a want while it waits, and the token firing releases the
/// want and ends that caller's wait with [ImageFetchCancelled].
class ImageFetchCancel {
  final Completer<void> _done = Completer<void>();

  bool get isCancelled => _done.isCompleted;
  Future<void> get whenCancelled => _done.future;

  void cancel() {
    if (!_done.isCompleted) _done.complete();
  }
}

/// Bytes of one image and where they came from.
typedef ImageBytes = ({Uint8List bytes, bool fromDisk});

/// Most picture bytes that may wait for their disk write at once (32 MiB).
/// Over it (a stalled disk) a download gets no disk copy: it still shows,
/// and the next view downloads it again.
const int kMaxPendingWriteBytes = 32 * 1024 * 1024;

/// A disk-cache write running behind a delivered download.
typedef _DiskWrite = ({Uint8List bytes, Future<void> done});

/// Loads server images (cards, detail heroes, portraits) over the
/// session's own HTTP stack.
///
/// * The client is built with the server's certificate trust; the `ApiKey`
///   header is attached only on the session origin, redirects are followed
///   by hand and the origin is checked on every hop (E1).
/// * Bytes are kept in a 200 MB LRU disk cache when one is given (E7), and
///   concurrent fetches of one URL share a single request.
/// * Downloads are bounded (R07, [ImageFetchLimits]) and at most
///   [ImageFetchLimits.concurrency] run at once, on-screen work first.
/// * **Wants** (media rework R1/R2): a download stops only when the last
///   want of its URL is gone (at the end of that frame,
///   [ImageFetchLimits.releaseGrace]) and no
///   caller without a want (a pinned waiter) still waits. Read-ahead is a
///   low-priority want, never a canceller.
/// * **Retries** (R4a): failures are recorded per URL; wanted URLs get a
///   retry signal on a fast, slow or shared connection lane, paused while
///   offline ([isOnline]) or in the background ([pauseRetries]).
/// * A loader is one session/credential generation (R03): its image keys
///   never equal another loader's, and once closed it neither delivers nor
///   caches anything (R06).
/// * Freshness (R04): [invalidate] and [invalidateEntity] make the next
///   load skip the disk copy and give the image a new key.
class SessionImageLoader {
  SessionImageLoader({
    required this.media,
    required this.client,
    required this.apiKey,
    this.proxyHeaders = ProxyHeaders.none,
    this.diskCache,
    this.serverOrigins = const <String>{},
    this.maxRedirects = kMaxRedirectHops,
    this.limits = const ImageFetchLimits(),
    this.isOnline,
    Duration Function()? now,
  }) : generation = ++_generations,
       _nowFn = now;

  static int _generations = 0;

  /// Most failing URLs whose retry state is kept (LRU, R4a).
  static const int maxFailStates = 1000;

  final MediaUrlResolver media;
  final http.Client client;

  /// Reads the saved API key (once per session).
  final Future<String?> Function() apiKey;

  /// The server's reverse-proxy headers (D115), bound to its origin.
  final ProxyHeaders proxyHeaders;

  /// Optional disk cache; null keeps only Flutter's in-memory cache.
  final ImageDiskCache? diskCache;

  /// Origins (`scheme://host:port`) of every address of the server. A picture
  /// on one of them is cached on disk without its origin, so the same server
  /// reached through two addresses shares one cache; empty (the default)
  /// keeps the full URL as the key. See [ImageDiskCache.keyForUrl].
  final Set<String> serverOrigins;
  final int maxRedirects;
  final ImageFetchLimits limits;

  /// Unique per loader (session/credential generation): part of every
  /// image key it makes.
  final int generation;

  /// The session's reachability (null = always online): no timer retries
  /// while it says offline (R4a offline gate).
  final bool Function()? isOnline;

  /// Monotonic time for retry schedules (tests pass a fake clock).
  final Duration Function()? _nowFn;
  final Stopwatch _stopwatch = Stopwatch()..start();
  Duration _now() => _nowFn?.call() ?? _stopwatch.elapsed;
  bool get _online => isOnline?.call() ?? true;

  // ------------------------------------------------------------- jobs
  final Map<Uri, _Job> _inFlight = <Uri, _Job>{};
  final Set<_Job> _jobs = <_Job>{};
  final ListQueue<_Job> _foreground = ListQueue<_Job>();
  final ListQueue<_Job> _background = ListQueue<_Job>();
  int _running = 0;
  int _pendingForeground = 0;
  bool _closed = false;
  bool _pumping = false;
  bool _pumpAgain = false;

  // ------------------------------------------------------------ wants
  final Map<Uri, _WantEntry> _wants = <Uri, _WantEntry>{};
  final Map<Uri, _Grace> _grace = <Uri, _Grace>{};
  int _wantSeq = 0;

  // ------------------------------------------------------------ retry
  final LinkedHashMap<Uri, _FailState> _fails =
      LinkedHashMap<Uri, _FailState>();
  final Set<Uri> _connMembers = <Uri>{};
  Timer? _connTimer;
  int _connAttempts = 0;
  bool _paused = false;

  /// Downloads already counted as undecodable (one count per download,
  /// whatever the number of decode sizes; weak, by bytes object).
  final Expando<bool> _countedUndecodable = Expando<bool>(
    'counted undecodable',
  );

  /// Bytes held by the disk writes still running (capped at
  /// [kMaxPendingWriteBytes]; see `_writeBehind`).
  int _pendingWriteBytes = 0;

  /// Disk writes still running, by cache key (see `_writeBehind`).
  final Map<String, _DiskWrite> _diskWrites = <String, _DiskWrite>{};

  /// Completes once every disk write started so far has ended (written,
  /// dropped or failed). Downloads hand their bytes over before their
  /// disk copy is written; tests and shutdown paths that need the copy
  /// wait here. O(running writes).
  Future<void> diskWritesSettled() async {
    while (_diskWrites.isNotEmpty || _legacyMoves.isNotEmpty) {
      await Future.wait(<Future<void>>[
        for (final _DiskWrite w in _diskWrites.values.toList()) w.done,
        ..._legacyMoves,
      ]);
    }
  }

  /// Moves of a legacy-keyed entry to its new key still running (the old
  /// entry is removed once the new one reads back).
  final Set<Future<void>> _legacyMoves = <Future<void>>{};

  // -------------------------------------------------------- freshness
  final Map<Uri, int> _urlVersion = <Uri, int>{};
  final Map<String, int> _itemVersion = <String, int>{};
  final Map<Uri, int> _refreshedAt = <Uri, int>{};
  int _clock = 0;

  /// Waiters created with an already-released want (R1 (3)); debug stat.
  int orphanWaiters = 0;

  bool get isClosed => _closed;

  /// Downloads running now (tests, diagnostics).
  int get activeDownloads => _running;

  /// This session's measured picture throughput (thumbnail-speed fix 4).
  late final ImageLinkSpeed linkSpeed = ImageLinkSpeed(_now);

  /// Scroll speed (screens per second) up to which lists keep loading
  /// pictures: higher on a fast link, 1 on a slow or unmeasured one
  /// ([ImageLinkSpeed.screensPerSecond]). O(1).
  double scrollLoadScreensPerSecond() => linkSpeed.screensPerSecond();

  /// Foreground jobs waiting for a slot (tests compare it with
  /// [debugRecountPending]).
  int get pendingForeground => _pendingForeground;

  /// Whether a picture the screen shows (foreground priority) is waiting
  /// for a slot or downloading now (first-load fix: the For you build
  /// waits for this before its next page). O(running + queued jobs).
  bool get foregroundBusy =>
      _pendingForeground > 0 ||
      _jobs.any(
        (_Job j) => j.hasSlot && j.priority == ImageFetchPriority.foreground,
      );

  /// Test aid: the pending-foreground count recomputed from scratch (R1a).
  @visibleForTesting
  int debugRecountPending() => _recountPending();

  /// Image provider for an already-resolved media URL, or null when there
  /// is no usable URL (the card then shows its placeholder). A holder
  /// attaches its want with [SessionNetworkImage.withWant] (R1).
  ImageProvider<Object>? provider(
    String? url, {
    ImageFetchPriority priority = ImageFetchPriority.foreground,
    ImageFetchCancel? cancel,
  }) {
    if (url == null || url.isEmpty) return null;
    final Uri? uri = Uri.tryParse(url);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      return null;
    }
    // Stash's generated placeholder (`default=true`) is an SVG Flutter
    // cannot decode: never asked for.
    if (isDefaultImageUrl(uri)) return null;
    return SessionNetworkImage(
      uri,
      this,
      version: versionOf(uri),
      priority: priority,
      cancel: cancel,
    );
  }

  /// Whether [url] is Stash's generated default picture (`default=true`).
  static bool isDefaultImageUrl(Uri url) =>
      url.queryParameters['default'] == 'true';

  /// A new want for [url] (R1). Release it when the holder lets go.
  ImageWant want(
    Uri url, {
    ImageFetchPriority priority = ImageFetchPriority.foreground,
    WantKind kind = WantKind.display,
  }) => _addWant(url, priority, kind);

  /// Step-1 adapter for view claims (`ImageViewTracker`): a display want,
  /// released by the returned callback.
  void Function(ImageProvider<Object>? abandoned) beginView(Uri url) {
    final ImageWant w = want(url);
    return (ImageProvider<Object>? abandoned) =>
        w.release(abandoned: abandoned);
  }

  /// Bytes of [url] with a read-ahead want of their own;
  /// [ImageFetchTicket.release] gives them up.
  ImageFetchTicket fetchTicket(
    Uri url, {
    ImageFetchPriority priority = ImageFetchPriority.background,
  }) {
    final ImageWant w = want(url, priority: priority, kind: WantKind.readAhead);
    final Future<Uint8List> bytes = fetchBytes(
      url,
      priority: priority,
      want: w,
    ).then((ImageBytes r) => r.bytes);
    bytes.then((_) => w.release(), onError: (Object _) => w.release());
    return ImageFetchTicket._(w, bytes);
  }

  /// Raw bytes of [url]: from the disk cache when present, else from the
  /// network (one shared request per URL while it runs). Throws an
  /// [ImageHttpStatus] on a non-200 answer, a timeout or transport error,
  /// [ImageBroken] for a file known broken at its cap, [ImageLoaderClosed]
  /// after [close], or [ImageFetchCancelled] once the download stopped
  /// (no want left) or [cancel] fired.
  Future<Uint8List> fetch(
    Uri url, {
    ImageFetchPriority priority = ImageFetchPriority.foreground,
    ImageFetchCancel? cancel,
    ImageWant? want,
  }) => fetchBytes(
    url,
    priority: priority,
    cancel: cancel,
    want: want,
  ).then((ImageBytes r) => r.bytes);

  /// [fetch], also telling whether the bytes came from the disk cache.
  /// With [want] the caller is owned by it (stoppable); without a want or
  /// [cancel] the caller is pinned and keeps the download alive (R1).
  Future<ImageBytes> fetchBytes(
    Uri url, {
    ImageFetchPriority priority = ImageFetchPriority.foreground,
    ImageFetchCancel? cancel,
    ImageWant? want,
  }) => _fetchBytes(url, priority, cancel, want);

  /// Headers for a request to [url]: the API key and the proxy headers
  /// (D115) only on the session origin; asked again on every redirect hop.
  Future<Map<String, String>> headersFor(Uri url) async {
    if (!media.isSessionOrigin(url)) return const <String, String>{};
    final String? key = await apiKey();
    return <String, String>{
      ...proxyHeaders.forUrl(url),
      if (key != null && key.isNotEmpty) 'ApiKey': key,
    };
  }

  // ------------------------------------------------------------ freshness

  static String? _itemOf(Uri url) {
    final List<String> s = url.pathSegments;
    return s.length < 2 ? null : '/${s[0]}/${s[1]}/';
  }

  /// Freshness version of [url] (0 = never invalidated). O(1).
  int versionOf(Uri url) {
    final int a = _urlVersion[url] ?? 0;
    final String? item = _itemOf(url);
    final int b = item == null ? 0 : (_itemVersion[item] ?? 0);
    return a > b ? a : b;
  }

  bool _needsRefresh(Uri url) {
    final int v = versionOf(url);
    return v > 0 && (_refreshedAt[url] ?? 0) < v;
  }

  /// The next load of [url] asks the server again; its disk copy stays as
  /// the offline fallback until new bytes replace it. Also clears the URL's
  /// failure state (an edit may have fixed it). O(1).
  void invalidate(Uri url) => _invalidate(url, clearFailures: true);

  void _invalidate(Uri url, {required bool clearFailures}) {
    _urlVersion[url] = ++_clock;
    _detach((Uri u) => u == url);
    if (clearFailures) _clearFailures((Uri u) => u == url, fire: false);
  }

  /// Every image of item [id] of [kind] is revalidated on its next load,
  /// and its failure state is cleared. O(1) + O(in-flight + failing URLs).
  void invalidateEntity(String kind, String id) {
    final String item = '/$kind/$id/';
    _itemVersion[item] = ++_clock;
    _detach((Uri u) => _itemOf(u) == item);
    _clearFailures((Uri u) => _itemOf(u) == item, fire: false);
  }

  /// Bytes of [url] that could not be decoded: dropped from disk, and the
  /// next load asks the server. Keeps the URL's broken count.
  Future<void> forget(Uri url) async {
    _invalidate(url, clearFailures: false);
    // A write of these bytes still running would commit after the remove.
    final String key = diskKeyOf(url);
    final _DiskWrite? writing = _diskWrites.remove(key);
    if (writing != null) await writing.done;
    try {
      await diskCache?.remove(key);
      // An entry an older build stored under the full URL text.
      if (url.toString() != key) await diskCache?.remove(url.toString());
    } catch (_) {
      // A broken cache has nothing to forget.
    }
  }

  void _detach(bool Function(Uri url) matches) {
    _inFlight.removeWhere((Uri u, _Job _) => matches(u));
  }

  // ---------------------------------------------------------- retries

  /// Whether the loader tracks a failure of [url] (it will signal a retry).
  bool hasFailure(Uri url) => _fails.containsKey(url);

  /// [key] (a decode of [url]) reported a failure: it is evicted from the
  /// image cache once, right before the URL's next retry (R4a).
  void reportError(Uri url, ImageProvider<Object> key) {
    final _FailState? f = _fails[url];
    if (f == null) {
      _Wants._evictPending(key);
    } else {
      f.errored.add(key);
    }
  }

  /// "Retry now" (pull-to-refresh, a tap): clears the failure state of
  /// [urls] (all when null), gone and broken-capped included, and asks the
  /// wanted ones to load again at once.
  void retryNow([Iterable<Uri>? urls]) {
    if (_closed) return;
    final Set<Uri>? only = urls?.toSet();
    _clearFailures((Uri u) => only == null || only.contains(u), fire: true);
  }

  /// The server answers again: every failing URL is retried at once.
  void serverBack() => retryNow();

  /// The app went to the background: no retry timer acts until
  /// [resumeRetries] (N2-7).
  void pauseRetries() => _paused = true;

  /// The app is back: what is wanted and failing (gone and capped
  /// included) is asked for again at once.
  void resumeRetries() {
    if (!_paused) return;
    _paused = false;
    retryNow();
  }

  /// Step-1 adapter: [url] is on screen now; a queued download of it moves
  /// ahead of the warm-ups. O(queued). Removed once callers hold wants.
  void promote(Uri url) {
    final _Job? job = _inFlight[url];
    if (job == null) return;
    job.promoted = true;
    _reprioritize(job);
  }

  /// Ends the loader: every running, queued or held download is stopped
  /// and its callers get [ImageLoaderClosed]; nothing is cached afterwards.
  void close() {
    if (_closed) return;
    _closed = true;
    for (final _Job job in _jobs.toList()) {
      _stop(job, closing: true);
    }
    for (final _Grace g in _grace.values) {
      g.cancel();
    }
    _grace.clear();
    for (final _FailState f in _fails.values) {
      f.timer?.cancel();
    }
    _connTimer?.cancel();
    client.close();
  }
}
