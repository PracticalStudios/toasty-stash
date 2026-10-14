/// "40 / 10,000" while a filtered list scrolls (D52.10, as the fork's grid
/// footer: `StashGrid` / `grid_footer_layout.xml` show
/// "position / total" on a translucent black box at the bottom centre).
///
/// * Position: the last fully visible item + 1 (the fork counts the
///   focused card, which a touch list does not have). A grid counts the
///   last card of its last whole row. Positions come from the list's own
///   indices, so pages dropped by windowing (E5 / B2-4) do not move them.
/// * Total: the server's count that came with the list query; no total
///   (null or 0), no counter.
/// * Shows while the user scrolls (drag, fling, wheel) and fades out
///   [PositionCounter.linger] after the list stops; a programmatic jump
///   (restore, back to top) does not show it. Reduced motion: no fade.
/// * Sits above the bottom bar (following it as it hides), in the
///   middle, and lets every touch through to the card under it.
/// * Screen readers: the pill is excluded from semantics, so nothing is
///   announced while scrolling.
///
/// Cost: per scrolled frame one pass over the laid-out children of the
/// items sliver (visible + cache extent, ≈ 10–40 boxes, O(1) each) and a
/// rebuild of the pill only; the list and its cards are never rebuilt
/// (ValueNotifiers, the pill behind its own RepaintBoundary).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:intl/intl.dart';

import '../../app/shell/auto_hide_bars.dart' show ShellBars;
import '../../app/theme/app_theme.dart' show StashTabBarTokens;
import '../../app/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../foundation/motion.dart';

/// Wraps a list's scroll view (its primary vertical scrollable) with the
/// position counter.
///
/// The items sliver is named by [sliverKey] (a key on the sliver or on a
/// sliver wrapping it, such as its padding), or registered from inside
/// the list with [PositionCounterState.track] (a sliver built deep in the
/// list, like the gallery's justified rows).
class PositionCounter extends StatefulWidget {
  const PositionCounter({
    super.key,
    required this.total,
    required this.child,
    this.sliverKey,
    this.lastIndexOf,
  });

  /// The server's total for the list; null or 0: no counter.
  final int? total;

  final Widget child;

  /// Key of the items sliver (or of a sliver around it).
  final GlobalKey? sliverKey;

  /// Last item index shown by the sliver's child [child] (a row of
  /// several items); identity when null.
  final int Function(int child)? lastIndexOf;

  /// Time the counter stays after the list stops, before it fades.
  static const Duration linger = Duration(milliseconds: 1500);

  /// Gap between the pill and the bar (or the bottom edge).
  static const double gap = StashTokens.space2;

  static const Key pillKey = ValueKey<String>('position-counter');

  /// The nearest counter above [context] (no dependency: registration
  /// only).
  static PositionCounterState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<PositionCounterState>();

  @override
  State<PositionCounter> createState() => PositionCounterState();
}

class PositionCounterState extends State<PositionCounter> {
  /// 1-based position shown; null: nothing to show.
  final ValueNotifier<int?> _position = ValueNotifier<int?>(null);
  final ValueNotifier<bool> _shown = ValueNotifier<bool>(false);
  Timer? _hide;
  bool _user = false;
  bool _measuring = false;

  GlobalKey? _trackedKey;
  int Function(int child)? _trackedMap;

  /// Registers the items sliver from inside the list (used when
  /// [PositionCounter.sliverKey] is null). Cheap; may be called in build.
  void track(GlobalKey key, {int Function(int child)? lastIndexOf}) {
    _trackedKey = key;
    _trackedMap = lastIndexOf;
  }

  /// Currently visible (for tests and the report).
  bool get visible => _shown.value;

  @override
  void didUpdateWidget(PositionCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    final int? t = widget.total;
    if (t == null || t <= 0) _dismiss();
  }

  @override
  void dispose() {
    _hide?.cancel();
    _position.dispose();
    _shown.dispose();
    super.dispose();
  }

  void _dismiss() {
    _hide?.cancel();
    _user = false;
    if (_shown.value) _shown.value = false;
  }

  bool _onNotification(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final int? total = widget.total;
    if (total == null || total <= 0) return false;
    if (n is UserScrollNotification) {
      if (n.direction != ScrollDirection.idle) _user = true;
    } else if (n is ScrollUpdateNotification) {
      if (!_user && n.dragDetails == null) return false;
      _user = true;
      _hide?.cancel();
      _measureAfterLayout();
    } else if (n is ScrollEndNotification) {
      _user = false;
      _armHide();
    }
    return false;
  }

  /// Scroll notifications come before the frame lays the list out, so
  /// the position is read once the frame is done (once per frame).
  void _measureAfterLayout() {
    if (_measuring) return;
    _measuring = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _measuring = false;
      if (!mounted) return;
      final int? total = widget.total;
      final int? p = total == null || total <= 0 ? null : _measure(total);
      if (p != null) {
        _position.value = p;
        if (!_shown.value) _shown.value = true;
      }
      if (!_user) _armHide();
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  /// Fades the counter out [PositionCounter.linger] from now.
  void _armHide() {
    _hide?.cancel();
    if (!_shown.value) return;
    _hide = Timer(PositionCounter.linger, () {
      if (mounted) _shown.value = false;
    });
  }

  /// The shell's bars and the bottom padding of the last build.
  ShellBars? _bars;
  double _pad = 0;

  /// Bottom band covered by the bar (the pill rides above it too).
  double _barCover(double hidden) {
    final ShellBars? bars = _bars;
    final double pad = _pad;
    // A page laid out above the bar (D39 reserve) or no auto-hide: the
    // padding is what is covered.
    if (bars == null || !bars.active || pad < bars.barExtent - 0.5) {
      return pad;
    }
    // The body runs under the bar (Home): the bar's top follows it.
    final double inset = bars.barExtent - StashTabBarTokens.height;
    return math.max(inset, bars.barExtent * (1 - hidden));
  }

  double get _hidden {
    final ShellBars? b = _bars;
    return b != null && b.active ? b.controller.hidden.value : 0;
  }

  /// Last fully visible item + 1, or null when the sliver is not on
  /// screen.
  int? _measure(int total) {
    final GlobalKey? key = widget.sliverKey ?? _trackedKey;
    final RenderObject? root = key?.currentContext?.findRenderObject();
    final RenderSliverMultiBoxAdaptor? s = _adaptorIn(root);
    if (s == null || !s.attached || s.firstChild == null) return null;
    final int Function(int)? map = widget.sliverKey != null
        ? widget.lastIndexOf
        : _trackedMap;
    final SliverConstraints c = s.constraints;
    // Where the sliver starts in the viewport, and the band not covered
    // by the bar.
    final double start = c.viewportMainAxisExtent - c.remainingPaintExtent;
    final double end = c.viewportMainAxisExtent - _barCover(_hidden);
    int full = -1;
    int partial = -1;
    for (RenderBox? b = s.firstChild; b != null; b = s.childAfter(b)) {
      final double top = start + s.childMainAxisPosition(b);
      final double bottom = top + b.size.height;
      final int i = s.indexOf(b);
      if (top >= -0.5 && bottom <= end + 0.5) full = math.max(full, i);
      if (top < end && bottom > 0) partial = math.max(partial, i);
    }
    final int child = full >= 0 ? full : partial;
    if (child < 0) return null;
    final int index = map == null ? child : map(child);
    return (index + 1).clamp(1, total);
  }

  static RenderSliverMultiBoxAdaptor? _adaptorIn(RenderObject? o) {
    if (o is RenderSliverMultiBoxAdaptor) return o;
    if (o is! RenderSliver) return null;
    RenderSliverMultiBoxAdaptor? found;
    o.visitChildren((RenderObject c) {
      found ??= _adaptorIn(c);
    });
    return found;
  }

  @override
  Widget build(BuildContext context) {
    _bars = ShellBars.maybeOf(context);
    _pad = MediaQuery.paddingOf(context).bottom;
    final ShellBars? bars = _bars;
    return NotificationListener<ScrollNotification>(
      onNotification: _onNotification,
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          widget.child,
          _Pill(
            position: _position,
            shown: _shown,
            total: widget.total,
            cover: _barCover,
            hidden: bars != null && bars.active
                ? bars.controller.hidden
                : kAlwaysDismissedAnimation,
          ),
        ],
      ),
    );
  }
}

/// The pill itself, placed above the bar; rebuilt alone.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.position,
    required this.shown,
    required this.total,
    required this.cover,
    required this.hidden,
  });

  final ValueListenable<int?> position;
  final ValueListenable<bool> shown;
  final int? total;
  final double Function(double hidden) cover;

  /// The bars' hidden fraction (the pill follows the bar).
  final Animation<double> hidden;

  @override
  Widget build(BuildContext context) {
    final int? t = total;
    if (t == null || t <= 0) return const SizedBox.shrink();
    return ValueListenableBuilder<bool>(
      valueListenable: shown,
      builder: (BuildContext context, bool on, Widget? _) => AnimatedBuilder(
        animation: hidden,
        builder: (BuildContext context, Widget? pill) => Positioned(
          left: StashTokens.space4,
          right: StashTokens.space4,
          bottom: cover(hidden.value) + PositionCounter.gap,
          child: pill!,
        ),
        child: IgnorePointer(
          child: ExcludeSemantics(
            child: Center(
              child: AnimatedOpacity(
                opacity: on ? 1 : 0,
                duration: StashMotion.of(context, StashTokens.durFade),
                child: RepaintBoundary(
                  child: ValueListenableBuilder<int?>(
                    valueListenable: position,
                    builder: (BuildContext c, int? p, Widget? _) => p == null
                        ? const SizedBox.shrink()
                        : _PillBox(position: p, total: t),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PillBox extends StatelessWidget {
  const _PillBox({required this.position, required this.total});

  final int position;
  final int total;

  /// Scrim like the fork's translucent black footer (the media pill tone,
  /// light text ≥ 5.3:1 over any card, in every theme).
  static const Color _fill = StashTokens.mediaScrim;
  static const Color _ink = StashTokens.textPrimary;

  static final Map<String, NumberFormat> _formats = <String, NumberFormat>{};

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final NumberFormat f = _formats.putIfAbsent(
      l.localeName,
      () => NumberFormat.decimalPattern(l.localeName),
    );
    final TextStyle base =
        Theme.of(context).textTheme.labelLarge ?? const TextStyle();
    return DecoratedBox(
      key: PositionCounter.pillKey,
      decoration: const BoxDecoration(
        color: _fill,
        borderRadius: BorderRadius.all(Radius.circular(999)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: StashTokens.space3,
          vertical: StashTokens.space1,
        ),
        child: Text(
          l.positionCounter(f.format(position), f.format(total)),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: base.copyWith(
            color: _ink,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
