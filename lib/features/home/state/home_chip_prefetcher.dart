/// Reads the first page of every row chip in the background, so a press of a
/// chip shows cards at once instead of a skeleton (owner 2026-12-02,
/// DESIGN-home-preload; policy of 2026-12-24).
///
/// Card data (first pages):
/// * Every chip, the chips in view in the bar first, then nearest to the
///   open chip (right before left). Two reads at a time.
/// * It starts once the open chip's list is up, shows an error or For
///   you's saved page, or has not come for 10 s. The user's own requests and
///   on-screen pictures go first, but a picture that hangs holds the reads
///   for 3 s only, a request for 10 s. Touches and scrolling do not stop
///   them.
/// * A card read over 1.5 s means one at a time for 60 s; then normal.
/// * A read not answered in 10 s no longer occupies its place. A failed one
///   is dropped and tried again after 30 s, doubling up to 5 min, and no
///   other read starts for 5 s. Never more than 3 unanswered. A login
///   failure (401) stops the reads until a chip is opened or the session
///   changes. A chip whose own list is reading is not read a second time.
///   Chips that failed as offline are read again as soon as the connection
///   is back.
/// * A random chip is read with the seed its list will show, a chip with a
///   picked sort in that sort. A chip sorted by For you is not read.
/// * Nothing expires while the app is open ([homeRowProvider]); a list shows
///   an old page at once and reads it again quietly.
///
/// Pictures (they wait for the open chip's list, and none are warmed while
/// the measured picture throughput is under about 1 screen per second): the
/// first 6 of each of the 6 chips nearest the open one (and of up to 6 more
/// in view in the bar), on a LAN only, after 1 s with no input; input gives
/// up the unfinished ones, which start again after the next quiet second.
///
/// What it never does:
/// * It runs only while Home is the shown route and tab and the app is in
///   front ([setVisible]) and no route covers Home on the root navigator
///   ([coverProbe]: any page or window over the app); it pauses on a modal
///   window ([holdWhile]).
/// * Its reads are background traffic ([runAsBackgroundTraffic]): they never
///   hold back the Feed index build or count as the user's requests.
/// * It never touches For you (no draw, no pick, no snapshot).
/// * Data Saver on: nothing. Metered network (mobile data): 3 chips since
///   Home was mounted or pulled, no pictures.
/// * No disk copy: the pages live in [homeRowProvider] (memory), the
///   pictures in the image loader's own cache.
///
/// Alive only while Home is mounted ([homeChipPrefetcherProvider] is
/// auto-dispose and Home listens to it). Cost: a 250 ms timer while there is
/// something to read or warm; none when all is read, while Home is hidden,
/// or between retries (one one-shot timer then).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart'
    show connectivityProvider, serverSessionProvider;
import '../../../app/session/video_start_providers.dart'
    show networkMeteringProvider;
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/graphql/foreground_traffic.dart'
    show runAsBackgroundTraffic;
import '../../../data/media/network_metering.dart';
import '../../../data/media/session_images.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../../browse/state/sort_memory.dart';
import '../../gallery/data/gallery_cover_choice.dart';
import '../../gallery/data/gallery_cover_picker.dart';
import '../domain/home_rows.dart';
import 'home_controller.dart';
import 'home_lists.dart';

/// How the link looks to a round.
enum HomeLinkClass { lan, metered, slow, dataSaver }

class HomeChipPrefetcher {
  HomeChipPrefetcher(
    this._ref, {
    DateTime Function()? now,
    this.tick = defaultTick,
  }) : _now = now ?? DateTime.now {
    _ref.onDispose(dispose);
    _ref.listen<List<HomeRowSpec>>(
      homeControllerProvider.select((HomeState s) => s.rows),
      (_, List<HomeRowSpec> rows) {
        // The watched open list may be gone or another one now.
        _closeOpenWatch();
        _retry.removeWhere((HomeRowSpec r, _) => !rows.contains(r));
        _releasePictures();
        _warm.clear();
        _replan();
        _kick();
      },
    );
    _ref.listen<HomePhase>(
      homeControllerProvider.select((HomeState s) => s.phase),
      (_, _) => _kick(),
    );
    // Another server, or signed in again or out: what was waiting is over.
    _ref.listen<BrowseSource?>(browseSourceProvider, (_, _) {
      _authStopped = false;
      restart();
    });
    // The connection is back: what failed as offline is read at once (a
    // timeout keeps its wait).
    _ref.listen<ConnectivityState>(connectivityProvider, (
      ConnectivityState? before,
      ConnectivityState now,
    ) {
      if (now != ConnectivityState.online || before == now) return;
      if (_offline.isEmpty) return;
      _offline.forEach(_retry.remove);
      _offline.clear();
      _pauseUntil = null;
      _kick();
    });
    // A sort picked or reset: that chip's page is read in the new order.
    _ref.listen<SortMemoryState>(sortMemoryProvider, (_, _) => _kick());
    _ref.listen<String>(homeSelectedChipProvider, (String? was, String _) {
      // A new open chip: its first screen is a new first load. The chip
      // the user left is the tie-break of the order (design rule 4).
      _lastLeft = was;
      _authStopped = false;
      _quiet = 0;
      _pictureBusyTicks = 0;
      _requestBusyTicks = 0;
      _openWaitTicks = 0;
      _closeOpenWatch();
      // The pictures warmed for the chip now open stay: its cards are about
      // to ask for the same ones, a cancelled download would restart.
      _releasePictures(except: _openChipKey());
      _replan();
      _kick();
    });
    _kick();
  }

  static const Duration defaultTick = Duration(milliseconds: 250);

  /// Quiet time with no input before a read starts (1 s).
  static const int quietTicks = 4;

  /// Longest wait for the network cost answer (2 s).
  static const int costWaitTicks = 8;

  /// Longest wait for the user's own requests and pictures (3 s).
  static const int pictureWaitTicks = 12;
  static const int requestWaitTicks = 40;

  /// Reads at a time, and while the link is slow.
  static const int readsAtOnce = 2;
  static const int slowReadsAtOnce = 1;

  /// Most reads unanswered at once, stuck ones included.
  static const int maxUnanswered = 3;

  /// A read this old no longer occupies one of the places.
  static const Duration stuckRead = Duration(seconds: 10);

  /// Chips whose pictures are warmed.
  static const int lanChips = 6;

  /// Chips read on a metered network, per stretch.
  static const int meteredChips = 3;

  /// Pictures warmed per chip.
  static const int picturesPerChip = 6;

  /// A page read slower than this marks the link slow for [slowFor].
  static const Duration slowRead = Duration(milliseconds: 1500);
  static const Duration slowFor = Duration(seconds: 60);

  /// After a failed read: nothing starts for this long, and the failed chip
  /// waits [retryAfter], doubling up to [retryCap].
  static const Duration failurePause = Duration(seconds: 5);
  static const Duration retryAfter = Duration(seconds: 30);
  static const Duration retryCap = Duration(minutes: 5);

  final Ref _ref;
  final DateTime Function() _now;
  final Duration tick;

  Timer? _timer;
  Timer? _retryTimer;
  bool _disposed = false;

  /// A fresh cost answer is being waited for.
  bool _costBusy = false;

  /// Home is the shown route and tab and the app is in front.
  bool _visible = true;

  /// The app is in front. Told by the lifecycle directly: a paused app
  /// draws no frame, so build cannot say it.
  bool _appFront = true;

  bool get _shown => _visible && _appFront;

  /// Modal windows of Home open now ([holdWhile]).
  int _holds = 0;

  /// The chip the user left by the last switch (the order's tie-break).
  String? _lastLeft;

  /// Waits for the open chip's list to get ready (the timer is off then).
  ProviderSubscription<HomeListState>? _openWatch;

  /// Row reads made since Home was mounted or last pulled; a metered link
  /// caps that whole stretch, not each chip switch (Home stays mounted for
  /// the session; a pull starts a new stretch).
  int _visitReads = 0;

  /// Unanswered reads and when each started.
  final Map<HomeRowSpec, DateTime> _inflight = <HomeRowSpec, DateTime>{};

  /// Failed chips: how often, and not before when.
  final Map<HomeRowSpec, (int, DateTime)> _retry =
      <HomeRowSpec, (int, DateTime)>{};
  DateTime? _pauseUntil;
  DateTime? _slowUntil;

  /// Failed chips whose last read failed as offline.
  final Set<HomeRowSpec> _offline = <HomeRowSpec>{};

  /// A login failure (401) answered a read: nothing more is read until a
  /// chip is opened or the session changes.
  bool _authStopped = false;

  /// Section chips in view in the bar.
  Set<String> _inView = const <String>{};

  /// Asked each tick: a route (a page, a window) covers Home on the root
  /// navigator. Set by the Home view. Null result: nothing covers Home;
  /// otherwise a future that completes when the covering route is gone (the
  /// timer then sleeps instead of asking at 4 Hz).
  Future<void>? Function()? coverProbe;

  /// When [_cost] was answered.
  DateTime? _costAt;

  /// The pictures warmed or warming, by chip content and order; one entry
  /// per chip at most.
  final Map<String, _Warm> _warm = <String, _Warm>{};
  SessionImageLoader? _warmLoader;

  /// When the warm-up now waiting for gallery covers or the cost began.
  DateTime? _warmingSince;

  /// Bumped by [restart]: a read of an older round is ignored.
  int _round = 0;
  NetworkCost? _cost;
  bool _costAsked = false;
  int _costTicks = 0;
  int _memoryTicks = 0;

  void _replan() {
    _cost = null;
    _costAt = null;
    _costAsked = false;
    _costTicks = 0;
  }

  int _quiet = 0;
  int _pictureBusyTicks = 0;
  int _requestBusyTicks = 0;

  /// Ticks the open chip's list has not been up.
  int _openWaitTicks = 0;
  HomeLinkClass _link = HomeLinkClass.lan;

  /// Chips read since the last restart (tests, diagnostics).
  final List<String> read = <String>[];

  /// Pictures asked for since the last restart (tests, diagnostics).
  int pictures = 0;

  /// The user touched Home (a touch, a scroll or fling, a key): the pictures
  /// still warming are given up until [quietTicks] of quiet. Card data goes
  /// on. O(rows) when something warms.
  void noteInput() {
    _quiet = 0;
    _releasePictures();
  }

  /// The section chips now in view in the bar (ids): they are read first.
  void noteVisibleChips(Set<String> ids) {
    if (_disposed) return;
    _inView = ids;
    _kick();
  }

  /// A key (the D-pad, select) was pressed: holds the round like
  /// [noteInput], but the open chip's warm-ups stay (its cards are about to
  /// ask for the same pictures; the chip may have just been chosen).
  ///
  /// [onChipBar]: the key went to a chip (the D-pad moving over the chip row
  /// or choosing a chip; the key reaches Home before the chip is selected):
  /// no warm-up is given up, the chip about to be chosen may be any of them.
  void noteKey({bool onChipBar = false}) {
    _quiet = 0;
    if (onChipBar) return;
    _releasePictures(except: _openChipKey());
  }

  /// A finger went down. Holds the round like [noteInput], but keeps the
  /// pictures warming: a tap on a chip must not cancel that chip's
  /// downloads (a scroll that follows gives them up through [noteInput]).
  void noteTouch() {
    _quiet = 0;
  }

  /// Home is (not) the shown route and tab with the app in front. Hidden:
  /// no new read, pictures given up; shown again: the quiet gate starts
  /// anew.
  void setVisible(bool visible) {
    if (_disposed || visible == _visible) return;
    final bool was = _shown;
    _visible = visible;
    if (_shown == was) return;
    if (_shown) {
      _quiet = 0;
      _pictureBusyTicks = 0;
      _requestBusyTicks = 0;
      _openWaitTicks = 0;
      _replan();
      _kick();
    } else {
      _releasePictures();
      _stop();
    }
  }

  /// The app went to the background ([front] false) or came back. Same
  /// effect as [setVisible], but called from the lifecycle, not from build.
  void setAppFront(bool front) {
    if (_disposed || front == _appFront) return;
    final bool was = _shown;
    _appFront = front;
    if (_shown == was) return;
    if (_shown) {
      _quiet = 0;
      _pictureBusyTicks = 0;
      _requestBusyTicks = 0;
      _openWaitTicks = 0;
      _replan();
      _kick();
    } else {
      _releasePictures();
      _stop();
    }
  }

  /// Pauses the round while [window] (a Home modal window) is open.
  Future<T> holdWhile<T>(Future<T> window) {
    _holds++;
    _releasePictures();
    _stop();
    return window.whenComplete(() {
      _holds--;
      _quiet = 0;
      _kick();
    });
  }

  /// Forgets what was read and starts over (pull to refresh).
  /// The caller drops [homeRowProvider] first.
  void restart() {
    _round++;
    _replan();
    _inflight.clear();
    _retry.clear();
    _offline.clear();
    _pauseUntil = null;
    _slowUntil = null;
    _visitReads = 0;
    _quiet = 0;
    _pictureBusyTicks = 0;
    _requestBusyTicks = 0;
    _openWaitTicks = 0;
    _memoryTicks = 0;
    _warmingSince = null;
    _releasePictures();
    _warm.clear();
    read.clear();
    pictures = 0;
    _kick();
  }

  /// Gives up the unfinished warm-ups, except those of chip [except]; they
  /// may start again later.
  void _releasePictures({String? except}) {
    bool gaveUp = false;
    _warm.removeWhere((String key, _Warm w) {
      if (w.left == 0) return false;
      if (except != null && key.startsWith('$except#')) return false;
      w.release();
      return gaveUp = true;
    });
    if (gaveUp) _kick();
  }

  /// Content key of the open row chip; null on For you.
  String? _openChipKey() {
    final HomeRowSpec? open = _openRow(_ref.read(homeControllerProvider).rows);
    return open?.contentKey;
  }

  void _closeOpenWatch() {
    _openWatch?.close();
    _openWatch = null;
  }

  /// The timer is off while the open list is not ready: wake up when it is.
  void _watchOpen(HomeRowSpec? open) {
    if (_openWatch != null) return;
    void wake(HomeListState? _, HomeListState _) {
      if (_disposed) return;
      if (_openReady(open)) {
        _closeOpenWatch();
        _kick();
      }
    }

    _openWatch = open == null
        ? _ref.listen<HomeListState>(homeForYouProvider, wake)
        : _ref.listen<HomeListState>(homeRowListProvider(open), wake);
  }

  void _kick() {
    if (_disposed) return;
    _timer ??= Timer.periodic(tick, (_) => unawaited(_step()));
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    _closeOpenWatch();
    _releasePictures();
    _costGuard?.cancel();
    _costGuard = null;
    // Pending cost waits end now (counted as metered): a platform call that
    // never answers must not keep this object reachable.
    for (final Completer<NetworkCost> w in List<Completer<NetworkCost>>.of(
      _costWaits,
    )) {
      if (!w.isCompleted) w.complete(_carefulCost);
    }
    _costWaits.clear();
    final Completer<void>? cancel = _wakeCancel;
    _wakeCancel = null;
    if (cancel != null && !cancel.isCompleted) cancel.complete();
  }

  /// No timer runs after this ([_armRetry] arms the retry one again).
  void _stop() {
    _timer?.cancel();
    _timer = null;
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  /// Ends the wait for a covering route on [dispose] (the covering route's
  /// future must not keep this object reachable).
  Completer<void>? _wakeCancel;

  /// The cover the pending wake waits for (a different one replaces it).
  Future<void>? _wakeCover;

  /// Pending cost answers; [dispose] completes them.
  final Set<Completer<NetworkCost>> _costWaits = <Completer<NetworkCost>>{};

  /// How many cost answers are still pending (tests only).
  @visibleForTesting
  int get pendingCostWaitCount => _costWaits.length;
  static const NetworkCost _carefulCost = NetworkCost(
    metered: true,
    dataSaver: false,
  );

  /// Starts the timer again when [cover] (the covering route's pop) is
  /// done. One wait at a time; a different cover replaces a stale wait
  /// (a route that never completes must not block later wakes);
  /// [dispose] releases it.
  void _wakeAfter(Future<void> cover) {
    if (_wakeCancel != null) {
      if (identical(_wakeCover, cover)) return;
      final Completer<void> old = _wakeCancel!;
      _wakeCancel = null;
      if (!old.isCompleted) old.complete();
    }
    final Completer<void> cancel = Completer<void>();
    _wakeCancel = cancel;
    _wakeCover = cover;
    unawaited(
      Future.any(<Future<void>>[cover, cancel.future]).then((_) {
        // Replaced by a newer wait: nothing to do.
        if (!identical(_wakeCancel, cancel)) return;
        _wakeCancel = null;
        _wakeCover = null;
        if (_disposed) return;
        _quiet = 0;
        _kick();
      }),
    );
  }

  /// The open chip's row, null while For you (or an unlisted chip) is open.
  HomeRowSpec? _openRow(List<HomeRowSpec> rows) {
    final String selected = _ref.read(homeSelectedChipProvider);
    for (final HomeRowSpec r in rows) {
      if (homeRowChipId(r) == selected) return r;
    }
    return null;
  }

  /// The open chip's list is up (cards or a proven empty list).
  /// For you counts only after its first real read (the saved page that
  /// paints first is not it).
  bool _openReady(HomeRowSpec? open) {
    final HomeListNotifier list = open == null
        ? _ref.read(homeForYouProvider.notifier)
        : _ref.read(homeRowListProvider(open).notifier);
    final HomeListPhase phase = open == null
        ? _ref.read(homeForYouProvider).phase
        : _ref.read(homeRowListProvider(open)).phase;
    return (phase == HomeListPhase.ready || phase == HomeListPhase.empty) &&
        !list.firstReadPending;
  }

  /// The chips whose pictures are warmed: the nearest [lanChips] to the open
  /// one, then those in view in the bar (at most [lanChips] more). Looking
  /// along the bar never takes pictures from the nearest.
  List<HomeRowSpec> _pictureOrder(List<HomeRowSpec> rows, HomeRowSpec? open) {
    final List<HomeRowSpec> near = <HomeRowSpec>[
      for (final HomeRowSpec r in _nearest(rows, open))
        if (_wantedOrder(r) != null) r,
    ];
    return <HomeRowSpec>[
      ...near.take(lanChips),
      ...near
          .skip(lanChips)
          .where((HomeRowSpec r) => _inView.contains(homeRowChipId(r)))
          .take(lanChips),
    ];
  }

  /// The order of the reads: the rows but the open one, those in view in the
  /// bar first, then as [_nearest].
  List<HomeRowSpec> _ordered(List<HomeRowSpec> rows, HomeRowSpec? open) {
    final List<HomeRowSpec> out = _nearest(rows, open);
    bool seen(HomeRowSpec r) => _inView.contains(homeRowChipId(r));
    return <HomeRowSpec>[...out.where(seen), ...out.where((r) => !seen(r))];
  }

  /// The rows but the open one, the
  /// nearest to the open chip (right neighbor, then left neighbor, then
  /// outward). Chips are For you (0) and the rows.
  List<HomeRowSpec> _nearest(List<HomeRowSpec> rows, HomeRowSpec? open) {
    final int at = open == null ? 0 : rows.indexOf(open) + 1;
    final List<HomeRowSpec> out = <HomeRowSpec>[];
    for (int d = 1; d <= rows.length + 1; d++) {
      final int right = at + d;
      final int left = at - d;
      final HomeRowSpec? r = right >= 1 && right <= rows.length
          ? rows[right - 1]
          : null;
      final HomeRowSpec? l = left >= 1 && left <= rows.length
          ? rows[left - 1]
          : null;
      // Tie: the chip the user came from goes first.
      final bool leftFirst = l != null && homeRowChipId(l) == _lastLeft;
      if (leftFirst) out.add(l);
      if (r != null) out.add(r);
      if (!leftFirst && l != null) out.add(l);
    }
    return out;
  }

  /// Asks for the network cost once per plan; the answer lands in [_cost].
  Future<void> _askCost() async {
    NetworkCost c;
    final Completer<NetworkCost> wait = Completer<NetworkCost>();
    _costWaits.add(wait);
    try {
      unawaited(
        _ref
            .read(networkMeteringProvider)
            .freshCost()
            .then(
              (NetworkCost v) {
                if (!wait.isCompleted) wait.complete(v);
              },
              onError: (Object _) {
                if (!wait.isCompleted) wait.complete(_carefulCost);
              },
            ),
      );
      c = await wait.future;
    } on Object {
      // The app's own careful default (network_metering.dart): a failed
      // cost call counts as metered.
      c = const NetworkCost(metered: true, dataSaver: false);
    }
    _costWaits.remove(wait);
    if (_disposed) return;
    if (_cost == null) _costAt = _now();
    _cost ??= c;
  }

  /// A card read was slow lately: card reads go one at a time.
  bool get _slow {
    final DateTime? until = _slowUntil;
    return until != null && _now().isBefore(until);
  }

  /// The measured picture throughput is low: no pictures are warmed (card
  /// reads do not look at it).
  bool get _slowPictures {
    final SessionImageLoader? loader = _ref.read(sessionImageLoaderProvider);
    return loader?.linkSpeed.bytesPerSecond != null &&
        loader!.scrollLoadScreensPerSecond() <= 1;
  }

  void _classify() {
    final NetworkCost cost = _cost!;
    _link = cost.dataSaver
        ? HomeLinkClass.dataSaver
        : cost.metered
        ? HomeLinkClass.metered
        : _slow || _slowPictures
        ? HomeLinkClass.slow
        : HomeLinkClass.lan;
  }

  /// The pictures the screen needs are on their way.
  bool get _picturesBusy =>
      _ref.read(sessionImageLoaderProvider)?.foregroundBusy ?? false;

  /// The user's own request runs: a read of the open list (a refresh, load
  /// more) or a foreground request of the session.
  bool _requestBusy(HomeRowSpec? open) {
    final HomeListNotifier list = open == null
        ? _ref.read(homeForYouProvider.notifier)
        : _ref.read(homeRowListProvider(open).notifier);
    if (list.readInFlight) return true;
    if (!_ref.exists(serverSessionProvider)) return false;
    final ServerSession? session = _ref.read(serverSessionProvider).value;
    return session?.foregroundTraffic.busy ?? false;
  }

  /// For you's saved page is on screen while its ranking runs.
  bool _savedForYouUp(HomeRowSpec? open) =>
      open == null &&
      _ref.read(homeForYouProvider).phase == HomeListPhase.ready &&
      _ref.read(homeForYouProvider.notifier).firstReadPending;

  /// Card data waits for the user's own work, up to a limit: one stuck
  /// picture (3 s) or request (10 s) does not hold up the other chips.
  bool _waitForUser(HomeRowSpec? open) =>
      (_picturesBusy && _pictureBusyTicks < pictureWaitTicks) ||
      (!_savedForYouUp(open) &&
          _requestBusy(open) &&
          _requestBusyTicks < requestWaitTicks);

  /// Card data may be read: the open chip's list is up, shows an error or
  /// For you's saved page, or has kept the others waiting for 10 s; and the
  /// user's own work does not go first.
  bool _cardsMayStart(HomeRowSpec? open) {
    final HomeListPhase phase = open == null
        ? _ref.read(homeForYouProvider).phase
        : _ref.read(homeRowListProvider(open)).phase;
    return (_openReady(open) ||
            phase == HomeListPhase.error ||
            _savedForYouUp(open) ||
            _openWaitTicks >= requestWaitTicks) &&
        !_waitForUser(open);
  }

  /// One timer tick: counts the quiet and the wait, then starts what can
  /// start.
  Future<void> _step() async {
    if (_disposed) return;
    // Home hidden (another tab, a page over it, a window, the app in the
    // background): nothing runs, the timer is off until it is shown again.
    if (!_shown || _holds > 0) {
      _stop();
      return;
    }
    // A page or window of the root navigator over Home (for example "All For
    // you settings" from the quick window): the same as a hidden Home, but
    // found by asking.
    final Future<void>? cover = coverProbe?.call();
    if (cover != null) {
      _quiet = 0;
      _releasePictures();
      _stop();
      _wakeAfter(cover);
      return;
    }
    final HomeState home = _ref.read(homeControllerProvider);
    if (home.phase != HomePhase.ready || home.rows.isEmpty) {
      _stop();
      return;
    }
    final HomeRowSpec? open = _openRow(home.rows);
    // The quiet second (pictures) counts once the open chip's list is up.
    if (_openReady(open)) {
      _closeOpenWatch();
      _openWaitTicks = 0;
      if (_quiet < quietTicks) _quiet++;
    } else if (_openWaitTicks < requestWaitTicks) {
      _openWaitTicks++;
    }
    _pictureBusyTicks = _picturesBusy ? _pictureBusyTicks + 1 : 0;
    _requestBusyTicks = _requestBusy(open) ? _requestBusyTicks + 1 : 0;
    // The stored sort picks decide the order a chip is read in: wait for
    // them, at most 2 s after Home first had a ready list.
    if (_memoryTicks < costWaitTicks) _memoryTicks++;
    if (!_ref.read(sortMemoryProvider).loaded && _memoryTicks < costWaitTicks) {
      return;
    }
    if (_cost == null) {
      if (!_costAsked) {
        _costAsked = true;
        unawaited(_askCost());
      }
      // A platform call that never answers must not hold the reads: after
      // 2 s the careful reading (metered) is used.
      if (++_costTicks < costWaitTicks) return;
      _cost = const NetworkCost(metered: true, dataSaver: false);
      _costAt = _now();
    }
    await _fill();
  }

  /// Reads may start now (asked again after every await).
  bool _canStart() {
    if (_disposed || !_shown || _holds > 0 || _cost == null) return false;
    if (coverProbe?.call() != null) return false;
    final HomeState home = _ref.read(homeControllerProvider);
    if (home.phase != HomePhase.ready || home.rows.isEmpty) return false;
    if (!_ref.read(sortMemoryProvider).loaded && _memoryTicks < costWaitTicks) {
      return false;
    }
    return _cardsMayStart(_openRow(home.rows));
  }

  /// The chip can be read ahead: not For you sorted, and [homeRowProvider]
  /// does not hold its page in the wanted order (a list hands the pages it
  /// reads itself to the provider).
  bool _needsRead(HomeRowSpec spec) {
    if (_inflight.containsKey(spec) || _listReading(spec)) return false;
    final String? order = _wantedOrder(spec);
    if (order == null) return false;
    return !_ref.exists(homeRowProvider(spec)) ||
        _ref.read(homeRowOrderProvider)[spec] != order;
  }

  /// The chip's own list is reading (the user opened it and left): its page
  /// comes to [homeRowProvider] by itself, no second read.
  bool _listReading(HomeRowSpec spec) =>
      _ref.read(homeRowReadingProvider).containsKey(spec);

  String? _wantedOrder(HomeRowSpec spec) {
    final BrowseQuery? q = homeRowWantedQuery(_ref, spec);
    return q == null ? null : homeRowOrderOf(q);
  }

  /// Starts the reads there is room for, then the next warm-up.
  Future<void> _fill() async {
    if (_authStopped) {
      _stop();
      return;
    }
    if (_costBusy || !_canStart()) return;
    if (!await _linkStillSame() || !_canStart()) return;
    _classify();
    if (_link == HomeLinkClass.dataSaver) {
      _releasePictures();
      _stop();
      return;
    }
    final HomeState home = _ref.read(homeControllerProvider);
    final List<HomeRowSpec> ordered = _ordered(home.rows, _openRow(home.rows));
    final DateTime now = _now();
    final DateTime? pause = _pauseUntil;
    bool more = false;
    // A read unanswered for [stuckRead] frees its place, except on a slow
    // link: no extra read then.
    final bool slow = _slow;
    int active = slow
        ? _inflight.length
        : _inflight.values
              .where((DateTime at) => now.difference(at) < stuckRead)
              .length;
    final int places = slow ? slowReadsAtOnce : readsAtOnce;
    for (final HomeRowSpec spec in ordered) {
      if (_link == HomeLinkClass.metered &&
          _visitReads + _inflight.length >= meteredChips) {
        break;
      }
      final (int, DateTime)? failed = _retry[spec];
      if (failed != null && now.isBefore(failed.$2)) continue;
      if (_listReading(spec)) {
        more = true;
        continue;
      }
      if (!_needsRead(spec)) continue;
      if ((pause != null && now.isBefore(pause)) ||
          active >= places ||
          _inflight.length >= maxUnanswered) {
        more = true;
        break;
      }
      active++;
      unawaited(_readOne(spec));
    }
    final int round = _round;
    final bool warming = await _warmNext(
      _pictureOrder(home.rows, _openRow(home.rows)),
    );
    // An older round must not stop the new one's timer.
    if (_disposed || round != _round) return;
    if (!more && !warming && _inflight.isEmpty) {
      _stop();
      _armRetry(ordered);
      // Pictures wait for the open chip's list: wake when it is up.
      final HomeRowSpec? open = _openRow(home.rows);
      if (!_openReady(open)) _watchOpen(open);
    }
  }

  /// Nothing to do but failed chips: one timer for the earliest.
  void _armRetry(List<HomeRowSpec> ordered) {
    _retryTimer?.cancel();
    _retryTimer = null;
    if (_link == HomeLinkClass.metered && _visitReads >= meteredChips) return;
    DateTime? first;
    for (final HomeRowSpec r in ordered) {
      final (int, DateTime)? failed = _retry[r];
      if (failed == null) continue;
      if (first == null || failed.$2.isBefore(first)) first = failed.$2;
    }
    if (first == null) return;
    final Duration wait = first.difference(_now());
    _retryTimer = Timer(wait > tick ? wait : tick, _kick);
  }

  /// Between reads: Data Saver turned on or a switch to mobile data since
  /// the plan trims the round (asked fresh: the metering caches its
  /// answer for 10 s). False: this tick ends (round stopped or restarted).
  Future<bool> _linkStillSame() async {
    final DateTime? at = _costAt;
    if (at == null || _now().difference(at) < const Duration(seconds: 5)) {
      return true;
    }
    return _refreshLink();
  }

  /// A fresh cost answer (not the metering's 10 s cached one: Data Saver or
  /// mobile data turned on is seen now) applied to the round. False: this
  /// tick ends (round stopped or restarted).
  Timer? _costGuard;

  Future<bool> _refreshLink() =>
      _costAnswer ??= _freshLink().whenComplete(() => _costAnswer = null);

  Future<bool>? _costAnswer;

  Future<bool> _freshLink() async {
    final Completer<NetworkCost> answer = Completer<NetworkCost>();
    final int round = _round;
    _costBusy = true;
    NetworkCost c;
    try {
      // A platform call that never answers must not hold the round and its
      // timer: after 2 s the careful reading (metered) is used, as for the
      // first cost.
      // The 2 s timer is ours (not Future.timeout's) so [dispose] can stop it.
      const NetworkCost careful = NetworkCost(metered: true, dataSaver: false);
      _costGuard?.cancel();
      _costWaits.add(answer);
      _costGuard = Timer(const Duration(milliseconds: 250 * costWaitTicks), () {
        if (!answer.isCompleted) answer.complete(careful);
      });
      unawaited(
        _ref
            .read(networkMeteringProvider)
            .freshCost()
            .then(
              (NetworkCost v) {
                if (!answer.isCompleted) answer.complete(v);
              },
              onError: (Object _) {
                if (!answer.isCompleted) answer.complete(careful);
              },
            ),
      );
      c = await answer.future;
    } on Object {
      c = const NetworkCost(metered: true, dataSaver: false);
    } finally {
      _costGuard?.cancel();
      _costGuard = null;
      _costWaits.remove(answer);
      _costBusy = false;
    }
    if (_disposed || round != _round) return false;
    _cost = c;
    _costAt = _now();
    if (c.dataSaver || c.metered) _releasePictures();
    _classify();
    return true;
  }

  /// Stash's or the proxy's 401.
  bool _isLogin(Failure f) =>
      f is AuthFailure ||
      (f is ProxyFailure &&
          (f.kind == ProxyRefusal.signIn || f.kind == ProxyRefusal.refused));

  Future<void> _readOne(HomeRowSpec spec) async {
    final int round = _round;
    final DateTime started = _now();
    _inflight[spec] = started;
    // A page read in another order (the pick changed) is replaced.
    if (_ref.exists(homeRowProvider(spec))) {
      _ref.invalidate(homeRowProvider(spec));
    }
    Result<BrowsePage>? result;
    try {
      // Background traffic: the user did not ask for this page, so it never
      // holds back the Feed index build.
      result = await runAsBackgroundTraffic(
        () => _ref.read(homeRowProvider(spec).future),
      );
    } on Object {
      result = null;
    }
    if (_disposed || round != _round) return;
    _inflight.remove(spec);
    final DateTime now = _now();
    if (now.difference(started) > slowRead) _slowUntil = now.add(slowFor);
    if (result is Ok<BrowsePage>) {
      read.add(spec.contentKey);
      _visitReads++;
      _retry.remove(spec);
    } else if (result is Err<BrowsePage> && _isLogin(result.failure)) {
      _ref.invalidate(homeRowProvider(spec));
      _authStopped = true;
    } else {
      // A failed read is dropped (it must not be served as a page) and
      // tried again later: never a tight loop against a failing server.
      _ref.invalidate(homeRowProvider(spec));
      final int tries = (_retry[spec]?.$1 ?? 0) + 1;
      final Duration wait = retryAfter * (1 << math.min(tries - 1, 4));
      _retry[spec] = (tries, now.add(wait > retryCap ? retryCap : wait));
      if (result is Err<BrowsePage> && result.failure is OfflineFailure) {
        _offline.add(spec);
      } else {
        _offline.remove(spec);
      }
      _pauseUntil = now.add(failurePause);
    }
    _kick();
    // Data Saver or mobile data turned on while it ran is seen before the
    // next read.
    final NetworkCost? cost = _cost;
    if (cost != null && !cost.metered && !cost.dataSaver) {
      if (!await _refreshLink()) return;
    }
    await _fill();
  }

  /// Warms the pictures of one more chip of the first [lanChips]. True while
  /// some chip of them still waits for its turn (the quiet, or its page).
  Future<bool> _warmNext(List<HomeRowSpec> ordered) async {
    final List<HomeRowSpec> rows = _ref.read(homeControllerProvider).rows;
    if (!_openReady(_openRow(rows))) return false;
    final SessionImageLoader? loader = _ref.read(sessionImageLoaderProvider);
    if (!identical(loader, _warmLoader)) {
      _releasePictures();
      _warm.clear();
      _warmLoader = loader;
    }
    if (loader == null || loader.isClosed) return false;
    if (_link != HomeLinkClass.lan) {
      // A slow spell ends by itself: keep the timer until it has.
      final DateTime? until = _slowUntil;
      return _link == HomeLinkClass.slow &&
          until != null &&
          _now().isBefore(until);
    }
    final List<(String, HomeRowSpec)> window = <(String, HomeRowSpec)>[];
    for (final HomeRowSpec r in ordered) {
      final String? order = _wantedOrder(r);
      if (order != null) window.add(('${r.contentKey}#$order', r));
    }
    // The window moved: what is warming outside it is given up.
    final Set<String> keys = <String>{for (final (String k, _) in window) k};
    _warm.removeWhere((String key, _Warm w) {
      if (w.left == 0 || keys.contains(key)) return false;
      w.release();
      return true;
    });
    final DateTime? since = _warmingSince;
    for (final (String key, HomeRowSpec spec) in window) {
      if (_warm.containsKey(key)) continue;
      // Its page is still to come (a failed one: a later tick).
      final List<BrowseItem>? items = _heldItems(spec);
      if (items == null) {
        if (_inflight.containsKey(spec)) return true;
        continue;
      }
      if (_quiet < quietTicks) return true;
      if (since != null && _now().difference(since) < stuckRead) return true;
      final DateTime began = _now();
      _warmingSince = began;
      final int round = _round;
      try {
        // A gallery's chosen cover is decided by the picker (bounded by the
        // picker's own cap).
        await _settleCovers(items);
        if (_disposed || round != _round) return false;
        // The link may have changed (Data Saver, mobile data): asked fresh.
        if (_costBusy || !await _refreshLink()) return true;
        if (_link == HomeLinkClass.lan && _canWarm(loader)) {
          _warmPictures(key, items);
        }
      } finally {
        if (identical(_warmingSince, began)) _warmingSince = null;
      }
      return true;
    }
    return false;
  }

  List<BrowseItem>? _heldItems(HomeRowSpec spec) {
    if (!_ref.exists(homeRowProvider(spec)) ||
        _ref.read(homeRowOrderProvider)[spec] != _wantedOrder(spec)) {
      return null;
    }
    return switch (_ref.read(homeRowProvider(spec)).value) {
      Ok<BrowsePage>(:final BrowsePage value) => value.items,
      _ => null,
    };
  }

  bool _canWarm(SessionImageLoader loader) =>
      _shown &&
      _holds == 0 &&
      _quiet >= quietTicks &&
      _openReady(_openRow(_ref.read(homeControllerProvider).rows)) &&
      coverProbe?.call() == null &&
      identical(loader, _ref.read(sessionImageLoaderProvider));

  /// Waits for the picker's decision on the galleries among the first
  /// [picturesPerChip] items with a usable picture (a gallery whose pick is
  /// still open counts as one); nothing to wait for on other kinds.
  Future<void> _settleCovers(List<BrowseItem> items) async {
    final GalleryCoverPicker? picker = _ref.read(galleryCoverPickerProvider);
    if (picker == null) return;
    // The same items the warm-up looks at: the first [picturesPerChip] with
    // a usable picture (a pick still open counts as one).
    final List<GalleryCoverPick> open = <GalleryCoverPick>[];
    int n = 0;
    for (final BrowseItem i in items) {
      if (n >= picturesPerChip) break;
      final GalleryCoverPick? p = i.kind == BrowseKind.gallery
          ? GalleryCoverPick.maybeOf(i)
          : null;
      if (p != null && picker.peek(p).pending) {
        open.add(p);
        n++;
      } else if (_warmUri(_shownUrl(i, picker)) != null) {
        n++;
      }
    }
    if (open.isEmpty) return;
    await runAsBackgroundTraffic(() => picker.settle(open));
  }

  /// The picture a card shows: a gallery's chosen cover when the picker
  /// has decided (null while it has not: the card shows a placeholder).
  String? _shownUrl(BrowseItem item, GalleryCoverPicker? picker) {
    if (item.kind == BrowseKind.gallery && picker != null) {
      final GalleryCoverPick? pick = GalleryCoverPick.maybeOf(item);
      if (pick != null) {
        final GalleryCoverChoice choice = picker.peek(pick);
        if (choice.pending) return null;
        return choice.url ?? item.imageUrl;
      }
    }
    return item.imageUrl;
  }

  /// The address worth warming, null for none (empty, not http, or the
  /// server's default image).
  Uri? _warmUri(String? url) {
    final Uri? u = url == null || url.isEmpty ? null : Uri.tryParse(url);
    if (u == null || !(u.isScheme('http') || u.isScheme('https'))) return null;
    if (SessionImageLoader.isDefaultImageUrl(u)) return null;
    return u;
  }

  /// The first [picturesPerChip] pictures of a chip's page, at background
  /// priority with a ticket each: bytes into the loader's disk cache only,
  /// nothing decoded, given up on input, leaving Home and dispose, and
  /// preempted by the user's own pictures.
  void _warmPictures(String key, List<BrowseItem> items) {
    final SessionImageLoader? loader = _ref.read(sessionImageLoaderProvider);
    if (loader == null || loader.isClosed) return;
    final GalleryCoverPicker? picker = _ref.read(galleryCoverPickerProvider);
    // One entry per chip: an older order's goes.
    final String chip = key.substring(0, key.lastIndexOf('#') + 1);
    _warm.removeWhere((String k, _Warm w) {
      if (!k.startsWith(chip)) return false;
      w.release();
      return true;
    });
    final _Warm warm = _warm[key] = _Warm();
    int n = 0;
    for (final BrowseItem item in items) {
      if (n >= picturesPerChip) break;
      final Uri? u = _warmUri(_shownUrl(item, picker));
      if (u == null) continue;
      n++;
      pictures++;
      final ImageFetchTicket t = loader.fetchTicket(
        u,
        priority: ImageFetchPriority.background,
      );
      warm.add(t);
    }
  }
}

/// One chip's warm-up: its tickets while pictures are on the way.
class _Warm {
  final List<ImageFetchTicket> _tickets = <ImageFetchTicket>[];

  /// Pictures not yet answered; 0: done.
  int left = 0;

  void add(ImageFetchTicket t) {
    _tickets.add(t);
    left++;
    t.bytes.then<void>((_) => _done(), onError: (Object _) => _done());
  }

  void _done() {
    if (left > 0 && --left == 0) _tickets.clear();
  }

  void release() {
    for (final ImageFetchTicket t in _tickets) {
      t.release();
    }
    _tickets.clear();
    left = 0;
  }
}

/// The prefetcher of the mounted Home (the Home view listens to it).
final homeChipPrefetcherProvider = Provider.autoDispose<HomeChipPrefetcher>(
  (Ref ref) => HomeChipPrefetcher(ref),
);

/// Pauses the prefetch of the mounted Home while [window] (one of Home's
/// modal windows: Sort, the rows editor) is open.
Future<T> holdHomePrefetch<T>(WidgetRef ref, Future<T> window) =>
    ref.exists(homeChipPrefetcherProvider)
    ? ref.read(homeChipPrefetcherProvider).holdWhile(window)
    : window;

/// Pull to refresh: every chip's kept first page is dropped and a new round
/// reads them again, two at a time, after the user's own reads. (Not on
/// [HomeController]: the prefetcher depends on it.)
void homeDropPrefetched(WidgetRef ref) {
  ref.invalidate(homeRowProvider);
  if (ref.exists(homeChipPrefetcherProvider)) {
    ref.read(homeChipPrefetcherProvider).restart();
  }
}
