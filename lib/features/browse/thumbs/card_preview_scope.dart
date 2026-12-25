/// Card previews on Home and Browse lists (D54.2, D68), the list side:
/// [CardPreviewScope] wraps a scrolling list and [CardPreviewLayer]s
/// inside the scene cards register with it ([CardPreviews] plays).
///
/// * Autoplay only in a one-column list (D68.1/2, [singleColumn], read
///   from the layout): after scrolling settles, the card nearest the
///   centre of the unobscured list plays ([nearestCentre]). Grids (any
///   layout with two or more columns) never autoplay.
/// * Long-press preview everywhere (D68.3, D84.7): a long press on a
///   thumbnail starts that card's preview ([CardHoldTarget]) and it keeps
///   playing after the finger lifts; no settle pass replaces it. It stops
///   on the next card tap ([CardHoldHost]: a tap on that card only stops
///   it, a tap on another card stops it and goes on as usual), when less
///   than [CardPreviewScope.keepShare] of it stays in view after a scroll
///   (or less than when it was pressed, for a card pressed while mostly
///   off screen), when another card is long-pressed, and when the list
///   hides. After a tap stopped it, autoplay waits for the next drag.
/// * Fast scrolling (over [CardPreviewScope.fastSpeed]) pauses the clip;
///   it resumes, or the new centre card starts, [settleDelay] after the
///   list comes to rest.
/// * Nothing plays while the list is hidden (another tab, a covering
///   route: ticker mode off), in the background, or while the mini player
///   is shown; the player is released then, and when the playing card
///   leaves the list.
/// * Setting Off or no session: the scope provides nothing, registers
///   nothing and runs no timer (0 idle frames). With previews on and
///   nothing playing, it runs no timer either: a one-shot timer only after
///   a scroll or a card change.
///
/// Cost: a settle pass is O(registered cards) rectangle math (the cards
/// built by the lists, ≈ 10–30); a scroll update is O(1).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/launch/launch_reveal.dart';
import '../../../ui/foundation/surface.dart';
import '../../../ui/media/media_card.dart' show MediaPosterLayer;
import '../../../ui/media/media_card_scrub.dart'
    show CardHoldHost, CardHoldHostScope, CardHoldSlot, CardHoldTarget;
import '../../player/mini/mini_player.dart'
    show MiniPlayerController, miniPlayerProvider;
import '../../player/service/player_providers.dart';
import '../../player/service/player_service.dart';
import '../../player/ui/preview_video_cover.dart';
import '../../settings/prefs/app_preferences.dart';
import 'card_previews.dart';

/// Player factory for card previews (the session's preview factory; tests
/// override it).
final FutureProvider<PlayerService Function()?> cardPreviewFactoryProvider =
    FutureProvider<PlayerService Function()?>(
      (Ref ref) =>
          ref.watch(previewPlayerServiceFactoryProviderNoFocus.future),
    );

class CardPreviewScope extends ConsumerStatefulWidget {
  const CardPreviewScope({
    super.key,
    required this.child,
    this.enabled = true,
    this.insets = EdgeInsets.zero,
    this.autoplay = true,
  });

  /// Scroll speed (logical px/s) above which the clip pauses.
  static const double fastSpeed = 1500;

  /// Rest after scrolling before a card plays.
  static const Duration settleDelay = Duration(milliseconds: 350);

  /// Least share of a long-pressed card in view for its preview to keep
  /// playing through a scroll (D84.7): half of it.
  static const double keepShare = 0.5;

  final Widget child;
  final bool enabled;

  /// Whether a one-column layout autoplays its centre card (D68.1); off,
  /// only a long press plays (entity pages, the Browse hub).
  final bool autoplay;

  /// Parts of the scope covered by bars (Home's chip bar): not "in view".
  final EdgeInsets insets;

  /// The previews of the enclosing list, or null (off, no session).
  static CardPreviewScopeState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ScopeInherited>()?.scope;

  @override
  ConsumerState<CardPreviewScope> createState() => CardPreviewScopeState();
}

class CardPreviewScopeState extends ConsumerState<CardPreviewScope>
    implements CardHoldHost {
  CardPreviews? _previews;
  PlayerService Function()? _factory;
  final Set<CardPreviewLayerState> _layers = <CardPreviewLayerState>{};

  /// The card whose preview a long press started (D84.7), and the least
  /// share of it in view that keeps it playing.
  CardPreviewLayerState? _held;
  double _heldKeep = CardPreviewScope.keepShare;

  /// A tap stopped a preview: no autoplay until the next drag.
  bool _quiet = false;
  Timer? _settle;
  bool _fast = false;
  ValueListenable<TickerModeData>? _ticker;
  AppLifecycleListener? _lifecycle;
  Listenable? _mini;

  // Speed window.
  Duration? _windowStart;
  double _windowTravel = 0;

  /// The list's previews (null when off).
  CardPreviews? get previews => _previews;

  /// Settle passes run so far (tests).
  @visibleForTesting
  int passes = 0;

  @override
  void initState() {
    super.initState();
    LaunchReveal.settled.addListener(_onLaunchSettled);
  }

  /// Owner 2026-10-18: no preview starts during a cold start's reveal.
  void _onLaunchSettled() {
    if (LaunchReveal.settled.value) _schedule();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ValueListenable<TickerModeData> t = TickerMode.getValuesNotifier(
      context,
    );
    if (!identical(t, _ticker)) {
      _ticker?.removeListener(_onTicker);
      _ticker = t..addListener(_onTicker);
    }
  }

  @override
  void dispose() {
    LaunchReveal.settled.removeListener(_onLaunchSettled);
    _settle?.cancel();
    _ticker?.removeListener(_onTicker);
    _lifecycle?.dispose();
    _mini?.removeListener(_onMini);
    _previews?.dispose();
    super.dispose();
  }

  bool get _shown => _ticker?.value.enabled ?? true;

  void _onTicker() {
    if (_shown) {
      _schedule();
    } else {
      _settle?.cancel();
      _held = null;
      unawaited(_previews?.release());
    }
  }

  void _onMini() {
    if (ref.read(miniPlayerProvider).docked != null) {
      _held = null;
      unawaited(_previews?.release());
    } else {
      _schedule();
    }
  }

  CardPreviews? _ensure() {
    final bool on =
        widget.enabled && ref.watch(homePreviewsProvider) != HomePreviews.off;
    // The budget is known before anything plays (null: not yet, no play).
    PlayerService Function()? create;
    if (on) {
      final bool budget = ref.watch(nativePlayerBudgetProvider).value != null;
      final PlayerService Function()? f = ref
          .watch(cardPreviewFactoryProvider)
          .value;
      create = budget ? f : null;
    }
    if (!identical(create, _factory)) {
      _previews?.dispose();
      _previews = null;
      _held = null;
      _settle?.cancel();
      _factory = create;
    }
    if (_previews == null && create != null) {
      _previews = CardPreviews(
        create: create,
        budget: () => ref.read(nativePlayerBudgetProvider).value,
        allowed: () async => previewsAllowed(ref.read(homePreviewsProvider)),
        blocked: () {
          final MiniPlayerController m = ref.read(miniPlayerProvider);
          return m.docked != null || m.uncovering;
        },
      );
      _lifecycle ??= AppLifecycleListener(
        onHide: () {
          _held = null;
          unawaited(_previews?.release());
        },
        onShow: _schedule,
        onResume: () => _previews?.resume(),
      );
      if (_mini == null) {
        // A dock or close, and an uncovering that ended undocked (a
        // preview refused meanwhile is tried again).
        final MiniPlayerController m = ref.read(miniPlayerProvider);
        _mini = Listenable.merge(<Listenable>[m, m.uncoverEnded])
          ..addListener(_onMini);
      }
      _schedule();
    }
    return _previews;
  }

  // ------------------------------------------------------------ registry

  void _add(CardPreviewLayerState l) {
    _layers.add(l);
    _schedule();
  }

  void _remove(CardPreviewLayerState l) {
    _layers.remove(l);
    if (identical(_held, l)) _held = null;
    final CardPreviews? p = _previews;
    // Called while the tree is being torn down: released right after it
    // (a microtask), since releasing notifies the other cards.
    if (p != null && identical(p.active.value, l)) {
      scheduleMicrotask(() {
        if (identical(p.active.value, l)) unawaited(p.release());
      });
    }
  }

  void _schedule() {
    if (_previews == null) return;
    _settle?.cancel();
    _settle = Timer(CardPreviewScope.settleDelay, _pass);
  }

  Rect? _viewport() {
    final RenderObject? me = context.findRenderObject();
    if (me is! RenderBox || !me.attached || !me.hasSize) return null;
    final Rect r = MatrixUtils.transformRect(
      me.getTransformTo(null),
      Offset.zero & me.size,
    );
    return widget.insets.deflateRect(r);
  }

  static Rect? _rectOf(CardPreviewLayerState l) {
    if (!l.mounted || !TickerMode.valuesOf(l.context).enabled) return null;
    final RenderObject? box = l.context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
  }

  /// A long press on [l]'s thumbnail (D68.3, D84.7): it plays at once and
  /// keeps playing after the finger lifts; false when no preview can
  /// start now.
  bool _hold(CardPreviewLayerState l) {
    final CardPreviews? p = _previews;
    if (p == null || !mounted || !_shown || !p.canStart) return false;
    _settle?.cancel();
    _settle = null;
    _held = l;
    _quiet = false;
    final Rect? r = _rectOf(l);
    final Rect? view = _viewport();
    final double share = r == null || view == null ? 1 : visibleShare(r, view);
    // A card pressed while mostly off screen stops once it is less in
    // view than when pressed.
    _heldKeep = math.min(CardPreviewScope.keepShare, share - 0.01);
    unawaited(p.play(l, l.widget.id, l.widget.url));
    return true;
  }

  /// The finger slid off [l]'s preview into a scrub: it stops and autoplay
  /// decides again (a grid stops).
  void _unhold(CardPreviewLayerState l) {
    if (!identical(_held, l)) return;
    _held = null;
    _settle?.cancel();
    _pass();
  }

  /// D84.7: a card was tapped. A long-press preview stops; true when it
  /// was the tapped card's own (the tap only stops it).
  @override
  bool cardTapped(BuildContext card) {
    final CardPreviewLayerState? l = _held;
    if (l == null) return false;
    bool mine = false;
    if (l.mounted) {
      l.context.visitAncestorElements((Element e) {
        if (identical(e, card)) mine = true;
        return !mine;
      });
    }
    _held = null;
    _settle?.cancel();
    _settle = null;
    if (mine) _quiet = true;
    unawaited(_previews?.release());
    return mine;
  }

  /// Whether the long-pressed card is still enough in view to keep
  /// playing.
  bool _heldInView(CardPreviewLayerState l) {
    final Rect? r = _rectOf(l);
    final Rect? view = _viewport();
    return r != null && view != null && visibleShare(r, view) >= _heldKeep;
  }

  /// Plays the card nearest the centre of a one-column list (or nothing;
  /// a held card stays).
  void _pass() {
    _settle = null;
    final CardPreviews? p = _previews;
    if (p == null || !mounted) return;
    final CardPreviewLayerState? held = _held;
    if (held != null) {
      // A long-pressed card keeps playing (resumed after a fast scroll)
      // while it stays in view; scrolled away, autoplay decides.
      if (_shown && _heldInView(held)) {
        _fast = false;
        unawaited(p.play(held, held.widget.id, held.widget.url));
        return;
      }
      _held = null;
    }
    passes++;
    _fast = false;
    final Rect? view = _viewport();
    if (!_shown ||
        view == null ||
        _quiet ||
        !widget.autoplay ||
        // The cold start's reveal is still running (LaunchReveal).
        !LaunchReveal.settled.value) {
      unawaited(p.release());
      return;
    }
    final List<(CardPreviewLayerState, Rect)> cards =
        <(CardPreviewLayerState, Rect)>[
          for (final CardPreviewLayerState l in _layers)
            if (_rectOf(l) case final Rect r) (l, r),
        ];
    final CardPreviewLayerState? best =
        singleColumn(<Rect>[for (final (_, Rect r) in cards) r], view)
        ? nearestCentre<CardPreviewLayerState>(cards, view)
        : null;
    if (best == null) {
      unawaited(p.release());
    } else {
      unawaited(p.play(best, best.widget.id, best.widget.url));
    }
  }

  // --------------------------------------------------------------- scroll

  bool _onScroll(ScrollNotification n) {
    final CardPreviews? p = _previews;
    if (p == null) return false;
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _quiet = false;
    } else if (n is ScrollUpdateNotification) {
      _settle?.cancel();
      _track((n.scrollDelta ?? 0).abs(), p);
    } else if (n is ScrollEndNotification) {
      _windowStart = null;
      _windowTravel = 0;
      _schedule();
    }
    return false;
  }

  /// Scroll speed over ≥ 30 ms windows (two frames) of frame time; over [fastSpeed]
  /// the clip pauses. A slow scroll that takes the playing card below
  /// [CardPreviews.minShare] releases it.
  void _track(double delta, CardPreviews p) {
    final Duration now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    final Duration? start = _windowStart;
    if (start == null || now < start) {
      _windowStart = now;
      _windowTravel = delta;
    } else {
      _windowTravel += delta;
      final int us = (now - start).inMicroseconds;
      if (us >= 30000) {
        final double speed = _windowTravel / (us / 1e6);
        if (speed > CardPreviewScope.fastSpeed) {
          _fast = true;
          p.pause();
        }
        _windowStart = now;
        _windowTravel = 0;
      }
    }
    if (_fast) return;
    final Object? playing = p.active.value;
    if (playing is CardPreviewLayerState) {
      if (identical(playing, _held)) {
        // D84.7: a long-pressed card plays on until scrolled mostly away.
        if (!_heldInView(playing)) {
          _held = null;
          unawaited(p.release());
        }
        return;
      }
      final Rect? r = _rectOf(playing);
      final Rect? view = _viewport();
      if (r == null ||
          view == null ||
          visibleShare(r, view) < CardPreviews.minShare) {
        unawaited(p.release());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final CardPreviews? p = _ensure();
    final Widget inherited = _ScopeInherited(
      scope: p == null ? null : this,
      child: widget.child,
    );
    if (p == null) return inherited;
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: CardHoldHostScope(host: this, child: inherited),
    );
  }
}

class _ScopeInherited extends InheritedWidget {
  const _ScopeInherited({required this.scope, required super.child});

  final CardPreviewScopeState? scope;

  @override
  bool updateShouldNotify(_ScopeInherited old) => !identical(old.scope, scope);
}

/// The preview of one scene card: registers the card with the enclosing
/// [CardPreviewScope] and draws the card's image ([poster], given by
/// `StashMediaCard` through [MediaPosterLayer]). While it is the card
/// playing, the clip (fitted whole on the surface colour, D51.4) is
/// mounted under that image and uncovered only once it really shows a
/// picture ([PreviewVideoCover]: no black blip).
class CardPreviewLayer extends StatefulWidget implements MediaPosterLayer {
  const CardPreviewLayer({
    super.key,
    required this.id,
    required this.url,
    this.poster = const SizedBox.expand(),
  });

  final String id;
  final String url;
  final Widget poster;

  @override
  Widget withPoster(Widget poster) =>
      CardPreviewLayer(key: key, id: id, url: url, poster: poster);

  @override
  State<CardPreviewLayer> createState() => CardPreviewLayerState();
}

class CardPreviewLayerState extends State<CardPreviewLayer>
    implements CardHoldTarget {
  CardPreviewScopeState? _scope;
  CardHoldSlot? _slot;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final CardPreviewScopeState? s = CardPreviewScope.maybeOf(context);
    if (!identical(s, _scope)) {
      _scope?._remove(this);
      _scope = s;
      s?._add(this);
    }
    final CardHoldSlot? slot = CardHoldSlot.maybeOf(context);
    if (!identical(slot, _slot)) {
      if (identical(_slot?.target, this)) _slot!.target = null;
      _slot = slot?..target = this;
    }
  }

  @override
  bool holdStart() => _scope?._hold(this) ?? false;

  @override
  void holdEnd() => _scope?._unhold(this);

  @override
  void didUpdateWidget(CardPreviewLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url || oldWidget.id != widget.id) {
      _scope?._remove(this);
      _scope?._add(this);
    }
  }

  @override
  void dispose() {
    if (identical(_slot?.target, this)) _slot!.target = null;
    _slot = null;
    _scope?._remove(this);
    _scope = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CardPreviews? p = _scope?.previews;
    // One tree shape with or without previews, so the poster (the card's
    // image) is never remounted when the previews arrive.
    return ValueListenableBuilder<Object?>(
      valueListenable: p?.active ?? _idle,
      builder: (BuildContext c, Object? playing, _) {
        final PlayerService? svc = p != null && identical(playing, this)
            ? p.player
            : null;
        return _surface(svc);
      },
    );
  }

  static final ValueNotifier<Object?> _idle = ValueNotifier<Object?>(null);

  /// The clip is keyed `card-preview-<id>` (present only while this card
  /// plays); [PreviewVideoCover.coverKey] tells whether it is uncovered.
  Widget _surface(PlayerService? service) => PreviewVideoCover(
    service: service,
    poster: widget.poster,
    videoBuilder: (PlayerService service, PlayerSnapshot s) => KeyedSubtree(
      key: ValueKey<String>('card-preview-${widget.id}'),
      child: ColoredBox(
        key: const ValueKey<String>('card-preview-video'),
        color: StashSurface.colorOf(context),
        child: Center(
          child: AspectRatio(
            aspectRatio: s.aspectRatio,
            child: service.buildSurface(),
          ),
        ),
      ),
    ),
  );
}
