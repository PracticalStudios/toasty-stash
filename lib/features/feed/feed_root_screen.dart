/// Root of the Feed destination (P4.3, matrix F1-F7): the ranked stream
/// of scene and gallery cards with inline previews.
///
/// Layout per device (D22, D26.1, D100.1): one column of cards, full
/// width on phones in portrait; on wider or shorter windows (landscape
/// phones, tablets) the column is centered and as wide as lets a card's
/// 16:9 media fit about three quarters of the list's height, at most
/// [feedMaxCardWidth]. Two columns only on landscape tablets at least
/// [feedTwoColumnFrom] wide (P2-A4); a landscape phone keeps one.
library;

import '../foryou/ui/foryou_card_feedback.dart';
import '../foryou/ui/foryou_quick_window.dart' show ForYouPausedLine;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/server_session.dart';
import '../../app/shell/auto_hide_bars.dart';
import '../../app/session/session_providers.dart';
import '../../app/theme/tokens.dart';
import '../../core/result.dart';
import '../../data/media/video_start_cache.dart' show VideoStartPrefetch;
import '../../data/repos/entities/entity_repositories.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/ui.dart';
import '../player/service/audio_noisy.dart';
import '../player/service/player_providers.dart' show mediaRelayProvider;
import '../player/service/player_service.dart';
import '../player/ui/player_session_prefs.dart';
import '../settings/prefs/app_preferences.dart' show preloadNextProvider;
import 'data/feed_source.dart';
import 'domain/feed_album_layout.dart';
import 'domain/feed_items.dart';
import 'domain/feed_tracking.dart';
import 'engine/feed_engine.dart';
import 'state/feed_controller.dart';
import 'state/feed_gallery_prep.dart' show feedGalleryGeometryProvider;
import 'state/feed_previews.dart';
import 'state/feed_providers.dart';
import 'state/feed_thumb_band.dart';
import 'state/feed_view_state.dart';
import 'ui/feed_gallery_card.dart';
import 'ui/feed_saved_filters.dart' show feedSavedPicksProvider;
import 'ui/feed_scene_card.dart';
import 'ui/feed_states.dart';
import 'ui/feed_toolbar.dart';
import 'ui/feed_tracked.dart';

part 'feed_list_layout.dart';

/// Widest a Feed card grows (tablets).
const double feedMaxCardWidth = 760;

/// Narrowest card on a wide window.
const double feedMinCardWidth = 320;

/// Landscape window width from which the Feed shows two columns
/// (D100.1: wide enough for two readable cards).
const double feedTwoColumnFrom = 840;

/// Shortest side from which two columns are a tablet (P2-A4): a landscape
/// phone (844×390) keeps one column.
const double feedTwoColumnShortest = 600;

/// Columns of a Feed list [width] × [height] (D100.1, P2-A4): two only in
/// a landscape tablet at least [feedTwoColumnFrom] wide; else one. O(1).
int feedColumnCount(double width, double height) =>
    width > height &&
        width >= feedTwoColumnFrom &&
        math.min(width, height) >= feedTwoColumnShortest
    ? 2
    : 1;

/// Card width for a list [width] × [height] (see the library comment):
/// one column as before, or one of two equal columns (D100.1).
double feedCardWidth(double width, double height) {
  final double room = math.max(0, width - 2 * StashTokens.gutterCompact);
  if (feedColumnCount(width, height) == 2) {
    return math.min(feedMaxCardWidth, (room - StashTokens.gutterCompact) / 2);
  }
  if (width < 600 && height >= width) return room;
  final double byHeight = height * 0.75 * MediaCardMetrics.aspect;
  return math.max(
    math.min(feedMinCardWidth, room),
    math.min(math.min(room, feedMaxCardWidth), byHeight),
  );
}

class FeedRootScreen extends ConsumerWidget {
  const FeedRootScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final FeedSource? source = ref.watch(feedSourceProvider);
    if (source == null) {
      final AsyncValue<ServerSession?> session = ref.watch(
        serverSessionProvider,
      );
      return Scaffold(
        appBar: AppBar(title: Text(l.navFeed)),
        // D172 Q4 C: the session spinner waits 0.3 s, then stays 0.5 s.
        // D182 Q2 A: the spinner and "no server" crossfade.
        body: SpinnerGate(
          loading: session.isLoading,
          swap: true,
          spinner: Center(
            child: Semantics(
              label: l.browseSessionLoading,
              child: const StashSpinner(),
            ),
          ),
          builder: (BuildContext context) => StateBlock(
            kind: StateBlockKind.empty,
            icon: Icons.dns_outlined,
            title: l.browseNoServerTitle,
            message: l.browseNoServerBody,
          ),
        ),
      );
    }
    // The bottom bar and the header hide as the list moves (D33, D36.1).
    // Back with the bars hidden only reveals them; the card in view stays
    // (D47).
    return const AutoHideBarsRegion(
      backScrollsToTop: false,
      child: Scaffold(body: FeedView()),
    );
  }
}

/// The stream with its toolbar, states, previews and tracking.
class FeedView extends ConsumerStatefulWidget {
  const FeedView({super.key});

  static const Key listKey = ValueKey<String>('feed-list');
  static const Key backToTopKey = ValueKey<String>('feed-back-to-top');

  @override
  ConsumerState<FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends ConsumerState<FeedView>
    with WidgetsBindingObserver {
  /// D84.15: a rotation keeps the same post on top (and so the same
  /// playing preview), not the same pixel offset.
  late final AnchoredScrollController _scroll = AnchoredScrollController(
    isItemKey: (Key key) =>
        key is ValueKey<String> && key.value.startsWith('feed-card-'),
    itemPlace: _placeOfCard,
  );
  final GlobalKey _viewport = GlobalKey();

  /// Card key -> index in each column of the two-column layout last built
  /// (the two-column builder sets it); null while one list is shown.
  List<Map<String, int>>? _columnPlaces;

  /// Where a card sits in the layout last built: its column and index in
  /// it, or index 0.. in the one list. A rotation between two columns of
  /// mixed heights and one list finds the card on top by it, not by a
  /// neighbor in the other column (rotation drift). O(1) after the
  /// once-per-list maps.
  ItemPlace? _placeOfCard(Key key) {
    final String? name = _FeedListLayout._cardName(key);
    if (name == null) return null;
    final List<Map<String, int>>? columns = _columnPlaces;
    if (columns != null) {
      for (int c = 0; c < columns.length; c++) {
        final int? i = columns[c][name];
        if (i != null) return (lane: c, index: i);
      }
      return null;
    }
    final List<FeedItem>? items = _prunedFor;
    final int? i = items == null ? null : _positionsOf(items)[name];
    return i == null ? null : (lane: 0, index: i);
  }

  /// D177: thumbnail read-ahead, as in Browse and Home.
  late final FeedThumbBand _thumbs = FeedThumbBand(ref);

  /// The cards built now: their element and list index (R08: the
  /// per-frame measure reads only these, never the whole list).
  final Map<String, ({BuildContext context, int index})> _cards =
      <String, ({BuildContext context, int index})>{};

  /// Card key -> list index of [_positionsFor], built once per list
  /// change (not per frame or per build).
  Map<String, int>? _positions;
  List<FeedItem>? _positionsFor;

  /// Card key -> column, assigned once on first sight to the shorter one
  /// (D100.1, P2-A5: masonry); [_columnLoad] is each column's height.
  final Map<String, int> _columnOf = <String, int>{};
  final List<double> _columnLoad = <double>[0, 0];

  /// One stable key per card (Bug B): a rotation, split-screen resize or
  /// fold changes the sliver structure (one list vs two column lists), and
  /// without these the card's subtree would unmount and remount — the
  /// playing card's video surface would be a new element (a black frame
  /// while its gate reopens). With the same key instance in both layouts
  /// the card's element (state, surface, gate) moves to the new sliver
  /// instead of rebuilding, so playback continues untouched.
  final Map<String, GlobalKey> _reparentKeys = <String, GlobalKey>{};

  /// The list [_pruneReparentKeys] last pruned for (by identity).
  List<FeedItem>? _prunedFor;

  /// The stable key of the card for [key] (one instance per card).
  GlobalKey _reparentKey(String key) => _reparentKeys.putIfAbsent(
    key,
    () => GlobalKey(debugLabel: 'feed-card-$key'),
  );

  /// Drops reparenting keys of cards no longer in [items]. Runs on every
  /// list change, in both the one- and the two-column layout (review N1),
  /// so the map stays bounded by the list (Bug B).
  void _pruneReparentKeys(List<FeedItem> items) {
    if (identical(items, _prunedFor)) return;
    _prunedFor = items;
    final Set<String> keys = <String>{
      for (final FeedItem item in items) item.key,
    };
    _reparentKeys.removeWhere((String key, _) => !keys.contains(key));
  }

  /// The list [FeedPreviews.setScenes] was last given, and to which
  /// previews (R08: preview inputs change only with the list).
  List<FeedItem>? _scenesFrom;
  FeedPreviews? _scenesFor;
  FeedPreviews? _previews;
  PlayerService Function()? _factory;
  ValueListenable<TickerModeData>? _ticker;

  /// The app left the screen (hidden or paused) and is not resumed yet; or
  /// this screen was made while it was not in front. `inactive` alone
  /// (shade, split screen, a system window) changes nothing.
  bool _away = false;
  int _awaySerial = 0;
  bool _shown = false;
  bool _measureQueued = false;
  bool _restoring = false;

  /// Whether the back-to-top button shows. A notifier, not state of this
  /// widget: flipping it rebuilds only the button, never the list (O-F17:
  /// a `setState` here rebuilt every built card, ~960 widget builds in the
  /// frame that crossed 600 px).
  final ValueNotifier<bool> _backToTop = ValueNotifier<bool>(false);

  /// What covers the list's ends (for visibility): the status bar and the
  /// header at the top, the bottom bar at the end (they hide with the
  /// shell's bars). Set on every build.
  double _topCover = 0;
  double _headerCover = 0;
  ShellBars? _bars;
  int _generation = 0;

  /// The controller, kept for callbacks that run while the tree is torn
  /// down (a card leaving must not look the provider up then).
  FeedController? _ctl;
  StreamSubscription<void>? _noisy;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final AppLifecycleState? life = WidgetsBinding.instance.lifecycleState;
    _away = life != null && life != AppLifecycleState.resumed;
    _scroll.addListener(_onScroll);
    // E7: headphones unplugged pause an unmuted card (R22).
    _noisy = ref
        .read(audioNoisyProvider)
        .becomingNoisy
        .listen((_) => unawaited(_previews?.pauseAudible()));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ValueListenable<TickerModeData> t = TickerMode.getValuesNotifier(
      context,
    );
    if (!identical(t, _ticker)) {
      _ticker?.removeListener(_syncShown);
      _ticker = t;
      t.addListener(_syncShown);
    }
    _syncShown();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Not aloud over another app's audio or a call: ask first.
      if (_away && (_previews?.placeWouldSound ?? false)) {
        final int asked = ++_awaySerial;
        unawaited(
          ref.read(audioNoisyProvider).otherAudioActive().then((bool other) {
            if (!mounted || asked != _awaySerial) return;
            if (other) _previews?.holdPlace();
            _away = false;
            _syncShown();
          }),
        );
        return;
      }
      _away = false;
    } else if (state != AppLifecycleState.inactive) {
      _awaySerial++;
      _away = true;
    }
    _syncShown();
  }

  @override
  void dispose() {
    _ctl = null;
    _noisy?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.removeListener(_syncShown);
    _thumbs.dispose();
    _scroll.dispose();
    _backToTop.dispose();
    _previews?.dispose();
    super.dispose();
  }

  bool get _wantShown {
    return mounted && (_ticker?.value.enabled ?? false) && !_away;
  }

  /// Shown / hidden (tab switch, app background, covered by the player):
  /// previews released while hidden, the state saved on hide.
  void _syncShown() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _syncShown());
      return;
    }
    if (!mounted) return;
    if (!_away && !(_ticker?.value.enabled ?? false)) _previews?.dropPlace();
    final bool want = _wantShown;
    if (want == _shown) return;
    _shown = want;
    ref.read(feedControllerProvider.notifier).setVisible(want);
    if (want) {
      _previews?.resume();
      _queueMeasure();
    } else {
      _previews?.suspend(keepPlace: _away);
    }
  }

  FeedPreviews? _ensurePreviews() {
    final PlayerService Function()? create = ref
        .watch(feedPlayerFactoryProvider)
        .value;
    if (!identical(create, _factory)) {
      _previews?.dispose();
      _previews = null;
      _factory = create;
    }
    if (_previews == null && create != null) {
      final FeedController ctl = ref.read(feedControllerProvider.notifier);
      // The relay behind [create] (D44.3 start pre-fetch): a new relay
      // brings a new factory, and so new previews (the check above). Not
      // started here when nothing made it (tests with fake players).
      final VideoStartPrefetch? relay = ref.exists(mediaRelayProvider)
          ? ref.read(mediaRelayProvider).value
          : null;
      _previews = FeedPreviews(
        create: create,
        loadScene: (String id) =>
            ref.read(feedSourceProvider)?.sceneDetail(id) ??
            Future<Result<SceneDetail?>>.value(
              const Err<SceneDetail?>(CancelledFailure()),
            ),
        liveCap: ref.read(feedPlayerLimitProvider),
        preload: ref.read(preloadNextProvider), // D61 Off / Normal / More
        prefs: () {
          final FeedSettings s = ref.read(feedControllerProvider).settings;
          return FeedPlaybackPrefs(speed: s.playbackSpeed);
        },
        onProgress: ctl.watchProgress,
        prefetch: () => relay,
        // D75.2: the user's sound choice, shared with the full player.
        startMuted: () => ref.read(playerSessionPrefsProvider).previewsMuted,
        onMuteChoice: (bool muted) =>
            ref.read(playerSessionPrefsProvider.notifier).setMuted(muted),
      );
      if (!_shown) _previews!.suspend();
    }
    return _previews;
  }

  void _onScroll() {
    _backToTop.value = _scroll.hasClients && _scroll.offset > 600;
    if (_scroll.hasClients && _scroll.position.extentAfter < 1200) {
      unawaited(ref.read(feedControllerProvider.notifier).loadMore());
    }
    _queueMeasure();
  }

  void _queueMeasure() {
    if (_measureQueued) return;
    _measureQueued = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _measureQueued = false;
      _measure();
    });
  }

  /// The column of [item]: the shorter one on first sight (P2-A5 masonry,
  /// estimated heights), the same one after (no card moves columns).
  int _columnFor(FeedItem item, double cardWidth) {
    final int? known = _columnOf[item.key];
    if (known != null) return known;
    final int column = _columnLoad[0] <= _columnLoad[1] ? 0 : 1;
    _columnOf[item.key] = column;
    final double media = item.isScene
        ? cardWidth / (item.post.aspectRatio ?? MediaCardMetrics.aspect)
        : feedGalleryPlaceholderHeight(
            item.gallery?.coverWidth,
            item.gallery?.coverHeight,
            cardWidth,
          );
    _columnLoad[column] += media + 140;
    return column;
  }

  /// Card key -> index in [items], rebuilt only when the list changes
  /// (O(N) once per change; lookups O(1)).
  Map<String, int> _positionsOf(List<FeedItem> items) {
    if (!identical(items, _positionsFor) || _positions == null) {
      _positionsFor = items;
      _positions = <String, int>{
        for (int i = 0; i < items.length; i++) items[i].key: i,
      };
    }
    return _positions!;
  }

  /// Visible fraction of every card built: dwell tracking, the playing
  /// card and the saved top card. O(V) per frame for V cards built (R08):
  /// each card brings its own list index, checked against the list.
  void _measure() {
    if (!mounted || !_shown) return;
    final RenderObject? vp = _viewport.currentContext?.findRenderObject();
    if (vp is! RenderBox || !vp.hasSize) return;
    // The part of the list not under the header or the bottom bar.
    final ShellBars? bars = _bars;
    final double shown = bars == null || !bars.active
        ? 1
        : 1 - bars.controller.hidden.value;
    final double from = _topCover + _headerCover * shown;
    final double vh =
        vp.size.height -
        (bars != null && bars.active ? bars.barExtent * shown : 0);
    final List<FeedItem> items = ref.read(feedControllerProvider).items;
    final Map<String, double> ratios = <String, double>{};
    final Map<int, double> scenes = <int, double>{};
    int? top;
    for (final MapEntry<String, ({BuildContext context, int index})> e
        in _cards.entries) {
      final RenderObject? r = e.value.context.findRenderObject();
      if (r is! RenderBox || !r.attached || !r.hasSize || r.size.height <= 0) {
        continue;
      }
      final double y = r.localToGlobal(Offset.zero, ancestor: vp).dy;
      final double h = r.size.height;
      final double seen = (math.min(y + h, vh) - math.max(y, from)).clamp(0, h);
      final double ratio = seen / h;
      ratios[e.key] = ratio;
      int? i = e.value.index;
      if (i < 0 || i >= items.length || items[i].key != e.key) {
        // Not rebuilt since the list changed: the memoized lookup.
        i = _positionsOf(items)[e.key];
      }
      if (i == null) continue;
      if (items[i].isScene) scenes[i] = ratio;
      if (ratio > 0 && (top == null || i < top)) top = i;
    }
    final FeedController ctl = ref.read(feedControllerProvider.notifier);
    ctl.visibility(ratios);
    if (top != null) ctl.saveScrollIndex(top);
    final int? current = pickCurrentCard(scenes);
    // D84.15/H4: a reflow (rotation, a pane changing the list's width)
    // re-presents the same list; the playing preview follows the post the
    // reader was on, not the new geometry. It moves again when the user
    // or the app scrolls (the anchored controller holds until then).
    if (!_scroll.reflowing) {
      _previews?.setCurrent(current == null ? null : items[current].key);
    }
  }

  void _register(String key, int index, BuildContext context) {
    _cards[key] = (context: context, index: index);
    _queueMeasure();
  }

  void _unregister(String key, BuildContext context) {
    if (!identical(_cards[key]?.context, context)) return;
    _cards.remove(key);
    _ctl?.cardRemoved(key);
  }

  /// After a restart: jump near the saved top card (estimated from the
  /// card width; with two columns half a card down, D100.1).
  void _restore(int index, double cardWidth, int columns) {
    if (_restoring) return;
    _restoring = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restoring = false;
      if (!mounted || !_scroll.hasClients) return;
      final double estimate =
          (cardWidth / MediaCardMetrics.aspect + 140) / columns;
      _scroll.jumpTo(
        math.min(index * estimate, _scroll.position.maxScrollExtent),
      );
      ref.read(feedControllerProvider.notifier).restored();
      _queueMeasure();
    });
  }

  @override
  Widget build(BuildContext context) {
    final FeedViewState st = ref.watch(feedControllerProvider);
    _ctl = ref.read(feedControllerProvider.notifier);
    final FeedPreviews? previews = _ensurePreviews();
    // D61: a Preload next videos change reaches the live previews (N5).
    ref.listen(preloadNextProvider, (_, p) => _previews?.preload = p);
    if (st.generation != _generation) {
      _generation = st.generation;
      _columnOf.clear();
      _columnLoad[0] = 0;
      _columnLoad[1] = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _previews?.releaseAll();
        if (_scroll.hasClients) _scroll.jumpTo(0);
      });
    }
    // R08: the preview inputs are rebuilt only when the list (or the
    // previews) changed, not on every build.
    if (previews != null &&
        (!identical(st.items, _scenesFrom) ||
            !identical(previews, _scenesFor))) {
      _scenesFrom = st.items;
      _scenesFor = previews;
      previews.setScenes(<({String key, String sceneId})>[
        for (final FeedItem i in st.items)
          if (i.isScene && i.hydrated) (key: i.key, sceneId: i.id),
      ]);
    }
    _queueMeasure();
    return LayoutBuilder(
      key: _viewport,
      builder: (BuildContext context, BoxConstraints c) {
        final int columns = feedColumnCount(c.maxWidth, c.maxHeight);
        final double cardWidth = feedCardWidth(c.maxWidth, c.maxHeight);
        // P2-A3 (D84.15): a column-count change reflows the list; the
        // anchor keeps the card at the top of the viewport on top.
        _scroll.noteLayout((columns, cardWidth));
        // The page preparation lays gallery collages out at this width.
        ref
            .read(feedGalleryGeometryProvider)
            .note(cardWidth, MediaQuery.sizeOf(context));
        if (st.restoreIndex != null && st.items.isNotEmpty) {
          _restore(st.restoreIndex!, cardWidth, columns);
        }
        final EdgeInsets pad = MediaQuery.paddingOf(context);
        final double header = FeedToolbar.heightOf(context);
        _topCover = pad.top;
        _headerCover = header;
        _bars = ShellBars.maybeOf(context);
        final Widget list = _list(st, cardWidth, columns, pad.top + header);
        return Stack(
          children: <Widget>[
            previews == null
                ? list
                : FeedPreviewsScope(previews: previews, child: list),
            // The header slides up under the status-bar fill by its own
            // height as the bars hide (D36.1).
            Positioned(
              top: pad.top,
              left: 0,
              right: 0,
              child: ShellBarsSlide(
                travel: header,
                up: true,
                fade: true,
                child: const FeedToolbar(),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: pad.top,
              child: ColoredBox(color: FeedToolbar.background(context)),
            ),
            // Back to top rides on the bottom bar.
            PositionedDirectional(
              end: StashTokens.space4,
              bottom: StashTokens.space4 + pad.bottom,
              child: ShellBarsSlide(
                child: ValueListenableBuilder<bool>(
                  valueListenable: _backToTop,
                  builder: (BuildContext context, bool shown, Widget? _) =>
                      AnimatedScale(
                        scale: shown ? 1 : 0,
                        duration: StashMotion.of(context, StashTokens.durMicro),
                        curve: shown
                            ? StashTokens.springPop
                            : StashTokens.easeOut,
                        child: StashIconButton(
                          key: FeedView.backToTopKey,
                          icon: Icons.arrow_upward_rounded,
                          semanticLabel: AppLocalizations.of(context)
                              .feedBackToTop,
                          variant: StashIconButtonVariant.filled,
                          onPressed: shown
                              ? () => _scroll.animateTo(
                                  0,
                                  duration: StashMotion.of(
                                    context,
                                    StashTokens.durPush,
                                  ),
                                  curve: StashTokens.easeSheet,
                                )
                              : null,
                        ),
                      ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
