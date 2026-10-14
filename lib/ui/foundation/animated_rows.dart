import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import 'motion.dart';

/// A list whose rows open (size and fade in) when they appear, close (fade
/// and collapse) when they go, and, when the order changes, close at the
/// old place and open at the new one. Rows are told apart by [keyOf]; the
/// first list is drawn at once, only later changes move. Rows always show
/// the newest data of their item (progress ticks do not animate); a row
/// that is leaving shows its last data and ignores touches. Reduced
/// motion: every change happens in one frame.
///
/// Scrolls by default; for a short list inside another column pass
/// `shrinkWrap: true` and `NeverScrollableScrollPhysics`.
class StashAnimatedRows<T> extends StatelessWidget {
  const StashAnimatedRows({
    super.key,
    required this.items,
    required this.keyOf,
    required this.rowBuilder,
    this.footer,
    this.padding = EdgeInsets.zero,
    this.shrinkWrap = false,
    this.physics,
  });

  final List<T> items;
  final Object Function(T item) keyOf;
  final Widget Function(BuildContext context, T item) rowBuilder;

  /// Drawn after the last row (not animated).
  final Widget? footer;
  final EdgeInsetsGeometry padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      shrinkWrap: shrinkWrap,
      physics: physics,
      slivers: <Widget>[
        SliverPadding(
          padding: padding,
          sliver: StashAnimatedRowsSliver<T>(
            items: items,
            keyOf: keyOf,
            rowBuilder: rowBuilder,
          ),
        ),
        if (footer case final Widget f) SliverToBoxAdapter(child: f),
      ],
    );
  }
}

/// The rows of [StashAnimatedRows] as one sliver, for a page that already
/// has its own scroll view with other slivers around the list.
class StashAnimatedRowsSliver<T> extends StatefulWidget {
  const StashAnimatedRowsSliver({
    super.key,
    required this.items,
    required this.keyOf,
    required this.rowBuilder,
    this.animate = true,
  });

  final List<T> items;
  final Object Function(T item) keyOf;
  final Widget Function(BuildContext context, T item) rowBuilder;

  /// False for a change that is a page load or a refresh (D182 Q1: never
  /// animated); the rows then change at once.
  final bool animate;

  @override
  State<StashAnimatedRowsSliver<T>> createState() =>
      _StashAnimatedRowsState<T>();
}

class _StashAnimatedRowsState<T> extends State<StashAnimatedRowsSliver<T>> {
  final GlobalKey<SliverAnimatedListState> _list =
      GlobalKey<SliverAnimatedListState>();
  late List<Object> _keys;
  late Map<Object, T> _latest;

  @override
  void initState() {
    super.initState();
    _keys = <Object>[for (final T i in widget.items) widget.keyOf(i)];
    _latest = <Object, T>{for (final T i in widget.items) widget.keyOf(i): i};
  }

  Duration get _dur => widget.animate
      ? StashMotion.of(context, StashTokens.durMicro)
      : Duration.zero;

  @override
  void didUpdateWidget(StashAnimatedRowsSliver<T> old) {
    super.didUpdateWidget(old);
    final Map<Object, T> next = <Object, T>{
      for (final T i in widget.items) widget.keyOf(i): i,
    };
    final List<Object> order = next.keys.toList();
    final SliverAnimatedListState? list = _list.currentState;
    if (list == null) {
      _keys = order;
      _latest = next;
      return;
    }
    // Rows that stay in place: the longest run of surviving rows already in
    // the new relative order. Gone rows and rows outside the run leave, from
    // the end so the indexes stay true.
    final Set<Object> stay = _longestOrderedRun(order);
    for (int i = _keys.length - 1; i >= 0; i--) {
      if (!stay.contains(_keys[i])) _remove(list, i);
    }
    // Then walk the new order: every row not in place (new or moved) opens at
    // its slot; the rest are already there.
    for (int t = 0; t < order.length; t++) {
      if (t < _keys.length && _keys[t] == order[t]) continue;
      _keys.insert(t, order[t]);
      list.insertItem(t, duration: _dur);
    }
    // Leaving rows keep their old data (captured in _remove); the map holds
    // only the rows of this update.
    _latest = next;
  }

  /// Keys of the longest subsequence of the current rows that is also in
  /// order in [order] (longest increasing subsequence of the new positions).
  Set<Object> _longestOrderedRun(List<Object> order) {
    final Map<Object, int> pos = <Object, int>{
      for (int i = 0; i < order.length; i++) order[i]: i,
    };
    final List<int> idx = <int>[
      // old indexes of rows that survive
      for (int i = 0; i < _keys.length; i++)
        if (pos.containsKey(_keys[i])) i,
    ];
    final int n = idx.length;
    final List<int> len = List<int>.filled(n, 1);
    final List<int> prev = List<int>.filled(n, -1);
    int best = -1;
    for (int i = 0; i < n; i++) {
      for (int j = 0; j < i; j++) {
        if (pos[_keys[idx[j]]]! < pos[_keys[idx[i]]]! && len[j] + 1 > len[i]) {
          len[i] = len[j] + 1;
          prev[i] = j;
        }
      }
      if (best < 0 || len[i] > len[best]) best = i;
    }
    final Set<Object> stay = <Object>{};
    for (int i = best; i >= 0; i = prev[i]) {
      stay.add(_keys[idx[i]]);
    }
    return stay;
  }

  void _remove(SliverAnimatedListState list, int index) {
    final Object key = _keys.removeAt(index);
    final T gone = _latest[key] as T;
    list.removeItem(
      index,
      (BuildContext c, Animation<double> a) => StashItemTransition(
        animation: a,
        leaving: true,
        child: widget.rowBuilder(c, gone),
      ),
      duration: _dur,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SliverAnimatedList(
      key: _list,
      initialItemCount: _keys.length,
      itemBuilder: (BuildContext c, int i, Animation<double> a) {
        final T? item = _latest[_keys[i]];
        return StashItemTransition(
          animation: a,
          leaving: false,
          child: item == null
              ? const SizedBox.shrink()
              : widget.rowBuilder(c, item),
        );
      },
    );
  }
}

/// The size-and-fade of one row (or, with [cell], the fade-and-scale of one
/// grid cell, whose slot cannot change size): 160 ms, `easeSheet` on the
/// size, linear fade. A leaving copy ignores touches, semantics and focus.
class StashItemTransition extends StatefulWidget {
  const StashItemTransition({
    super.key,
    required this.animation,
    required this.leaving,
    required this.child,
    this.cell = false,
  });

  final bool cell;

  final Animation<double> animation;
  final bool leaving;
  final Widget child;

  @override
  State<StashItemTransition> createState() => _StashItemTransitionState();
}

class _StashItemTransitionState extends State<StashItemTransition> {
  @override
  void initState() {
    super.initState();
    // A row born leaving has no focus of its own yet; a post-frame check is
    // enough. (SliverAnimatedList reuses the row element in place, so the
    // leaving copy usually arrives via didUpdateWidget instead.)
    if (widget.leaving) _scheduleDropFocus();
  }

  @override
  void didUpdateWidget(StashItemTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.leaving && !oldWidget.leaving) {
      // ExcludeFocus does not move a focus that is already inside the row,
      // and becoming a leaving copy rebuilds the row and disposes its own
      // focus node; Flutter would then hand the focus to the previously
      // focused sibling (Enter would press the wrong row). So drop the focus
      // synchronously, BEFORE that rebuild, and once more after the frame as
      // a backstop. Live rows never run this.
      _dropFocusIfInside();
      _scheduleDropFocus();
    }
  }

  void _scheduleDropFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _dropFocusIfInside());
  }

  /// If keyboard/D-pad focus is inside this leaving copy, unfocus it to the
  /// enclosing scope (so Enter activates nothing) instead of moving it to a
  /// sibling: the row is gone, and handing its Enter to a neighbour would
  /// fire the wrong row's onPressed. ExcludeFocus already keeps new focus
  /// from entering; this only moves the focus the row already held.
  void _dropFocusIfInside() {
    if (!mounted || !widget.leaving) return;
    final FocusNode? focused = FocusManager.instance.primaryFocus;
    final BuildContext? focusedContext = focused?.context;
    if (focused == null || focusedContext == null) return;
    final Element self = context as Element;
    bool inside = identical(focusedContext, self);
    if (!inside) {
      (focusedContext as Element).visitAncestorElements((Element e) {
        if (identical(e, self)) {
          inside = true;
          return false;
        }
        return true;
      });
      if (!inside) return;
    }
    focused.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> eased = widget.animation.drive(
      CurveTween(curve: StashTokens.easeSheet),
    );
    final Widget faded = FadeTransition(
      opacity: widget.animation,
      child: IgnorePointer(
        ignoring: widget.leaving,
        child: ExcludeSemantics(
          excluding: widget.leaving,
          // Only a leaving copy gets ExcludeFocus (a live row adds no extra
          // ExcludeFocus to the tree).
          child: widget.leaving
              ? ExcludeFocus(child: widget.child)
              : widget.child,
        ),
      ),
    );
    if (widget.cell) {
      return ScaleTransition(
        scale: eased.drive(Tween<double>(begin: 0.92, end: 1)),
        child: faded,
      );
    }
    return SizeTransition(
      sizeFactor: eased,
      alignment: AlignmentDirectional.topStart,
      child: faded,
    );
  }
}
