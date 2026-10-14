import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import 'animated_rows.dart';
import 'motion.dart';

/// One slot of a list drawn by [StashItemsTracker]: a live item or a
/// leaving one (removed a moment ago, still shown while it closes).
class StashItemEntry<T> {
  StashItemEntry(
    this.key,
    this.item, {
    this.leaving = false,
    this.entering = false,
    this.snap = false,
  });

  final Object key;
  final T item;
  final bool leaving;

  /// True only in the update that added the item (and until it has opened).
  bool entering;

  /// A leaving item that came back in an update that is not animated (a
  /// load or refresh): it returns to full size at once instead of opening.
  final bool snap;

  /// A leaving item whose close is done but whose slot is still kept
  /// because a drag-reorder is running: draw an empty placeholder (no
  /// content) in it.
  bool closed = false;
}

/// Keeps removed items in a list for one close animation (D182 Q1 A), for
/// lists that cannot use a SliverAnimatedList (a drag-reorder list, a grid).
/// Call [update] in `build` with the newest items; draw the returned entries
/// with a [StashItemMotion] each (same key per item id). New items enter,
/// removed ones leave and are dropped when the close is done. A moved item
/// just changes place at once. With `animate: false` (first list, a page
/// load, reduced motion) every change is instant. Under a hold
/// ([holdDrops], a drag-reorder is running) rows that vanish with
/// `animate: false` are kept as already-closed placeholders (no motion, so
/// the row count does not change under the drag) and dropped on release;
/// with `animate: true` they close first and are then kept closed.
class StashItemsTracker<T> {
  StashItemsTracker({required this.keyOf, required this.onChanged});

  final Object Function(T item) keyOf;

  /// Called when a leaving item is finally dropped (rebuild the owner).
  final VoidCallback onChanged;

  List<StashItemEntry<T>> _entries = <StashItemEntry<T>>[];
  List<T>? _last;
  bool _started = false;
  final Map<Object, Timer> _timers = <Object, Timer>{};
  Timer? _settle;
  bool _hold = false;
  final Set<Object> _expired = <Object>{};

  /// While true (a drag-reorder is running or settling) closed rows are kept
  /// in the list, so the row count does not change under the drag; they are
  /// dropped when it turns false.
  set holdDrops(bool v) {
    if (_hold == v) return;
    _hold = v;
    if (!v) _flush();
  }

  void _flush() {
    if (_expired.isEmpty) return;
    final Set<Object> gone = Set<Object>.of(_expired);
    _expired.clear();
    _entries = <StashItemEntry<T>>[
      for (final StashItemEntry<T> x in _entries)
        if (!(x.leaving && gone.contains(x.key))) x,
    ];
    onChanged();
  }

  List<StashItemEntry<T>> update(
    List<T> items, {
    required bool animate,
    required Duration duration,
    Set<Object>? instant,
  }) {
    if (identical(items, _last)) return _entries;
    _last = items;
    final bool anim = animate && _started && duration > Duration.zero;
    // A non-animated update (a page load) still keeps rows that are already
    // closing, with their timers, so it never cuts a user removal short; it
    // only makes no new closing rows.
    final bool keep =
        anim || _hold || _entries.any((StashItemEntry<T> e) => e.leaving);
    final Set<Object> before = <Object>{
      for (final StashItemEntry<T> e in _entries) e.key,
    };
    final Set<Object> now = <Object>{for (final T i in items) keyOf(i)};
    final Set<Object> leavingBefore = <Object>{
      for (final StashItemEntry<T> e in _entries)
        if (e.leaving) e.key,
    };
    // Ghosts sit after the nearest earlier entry that is still around.
    final Map<Object?, List<StashItemEntry<T>>> ghosts =
        <Object?, List<StashItemEntry<T>>>{};
    if (keep) {
      Object? anchor;
      for (final StashItemEntry<T> e in _entries) {
        if (now.contains(e.key)) {
          anchor = e.key;
        } else {
          if (!anim && !e.leaving && !_hold) continue;
          if (!anim && !e.leaving) {
            // A load landing during a drag: keep the slot, no close motion.
            (ghosts[anchor] ??= <StashItemEntry<T>>[]).add(
              StashItemEntry<T>(e.key, e.item, leaving: true)..closed = true,
            );
            _expired.add(e.key);
            continue;
          }
          (ghosts[anchor] ??= <StashItemEntry<T>>[]).add(
            e.leaving ? e : StashItemEntry<T>(e.key, e.item, leaving: true),
          );
          if (!e.leaving) {
            _timers[e.key] = Timer(duration, () {
              _timers.remove(e.key);
              _expired.add(e.key);
              if (_hold) {
                for (final StashItemEntry<T> x in _entries) {
                  if (x.leaving && x.key == e.key) x.closed = true;
                }
                onChanged();
              } else {
                _flush();
              }
            });
          }
        }
      }
    }
    for (final Object k in now) {
      _timers.remove(k)?.cancel();
      _expired.remove(k);
    }
    if (!keep) {
      _expired.clear();
      for (final Timer t in _timers.values) {
        t.cancel();
      }
      _timers.clear();
    }
    _entries = <StashItemEntry<T>>[
      ...?ghosts[null],
      for (final T i in items) ...<StashItemEntry<T>>[
        StashItemEntry<T>(
          keyOf(i),
          i,
          entering:
              anim &&
              !before.contains(keyOf(i)) &&
              !(instant?.contains(keyOf(i)) ?? false),
          snap:
              leavingBefore.contains(keyOf(i)) &&
              (!anim || (instant?.contains(keyOf(i)) ?? false)),
        ),
        ...?ghosts[keyOf(i)],
      ],
    ];
    _started = true;
    // A lazily rebuilt row must not open again once it has opened.
    _settle?.cancel();
    _settle = Timer(duration, () {
      for (final StashItemEntry<T> e in _entries) {
        e.entering = false;
      }
    });
    return _entries;
  }

  /// Number of live entries before displayed [index].
  int liveBefore(int index) {
    int n = 0;
    for (int i = 0; i < index && i < _entries.length; i++) {
      if (!_entries[i].leaving) n++;
    }
    return n;
  }

  void dispose() {
    for (final Timer t in _timers.values) {
      t.cancel();
    }
    _timers.clear();
    _settle?.cancel();
  }
}

/// Opens an entering item and closes a leaving one with the shared 160 ms
/// motion ([StashItemTransition]); an item that is neither stays at full
/// size. Give it the same key for the same item id, so an item that comes
/// back while closing simply reopens.
class StashItemMotion extends StatefulWidget {
  const StashItemMotion({
    super.key,
    required this.entering,
    required this.leaving,
    required this.child,
    this.cell = false,
    this.snap = false,
  });

  final bool entering;
  final bool leaving;

  /// A leaving item that comes back with [snap] jumps to full size (a load
  /// brought it back; loads never animate).
  final bool snap;
  final bool cell;
  final Widget child;

  @override
  State<StashItemMotion> createState() => _StashItemMotionState();
}

class _StashItemMotionState extends State<StashItemMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: StashTokens.durMicro,
    value: widget.entering ? 0 : 1,
  );
  bool _first = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _c.duration = StashMotion.of(context, StashTokens.durMicro);
    if (_first) {
      _first = false;
      if (widget.entering) unawaited(_c.forward());
    }
  }

  @override
  void didUpdateWidget(StashItemMotion old) {
    super.didUpdateWidget(old);
    if (widget.leaving && !old.leaving) {
      unawaited(_c.reverse());
    } else if (!widget.leaving && old.leaving) {
      if (widget.snap) {
        _c.value = 1;
      } else {
        unawaited(_c.forward());
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StashItemTransition(
    animation: _c,
    leaving: widget.leaving,
    cell: widget.cell,
    child: widget.child,
  );
}

/// A grid of fixed-size cells where an added cell fades and scales in and a
/// removed one fades and scales out (the slot of a cell cannot change size,
/// so the other cells move to their new places at once when the closed cell
/// is dropped). The first grid is drawn at once.
class StashAnimatedCellsSliver<T> extends StatefulWidget {
  const StashAnimatedCellsSliver({
    super.key,
    required this.items,
    required this.keyOf,
    required this.cellBuilder,
    required this.gridDelegate,
    this.animate = true,
  });

  /// False for a change that is a page load or a refresh (D182 Q1: never
  /// animated); the cells then change at once.
  final bool animate;

  final List<T> items;
  final Object Function(T item) keyOf;
  final Widget Function(BuildContext context, T item) cellBuilder;
  final SliverGridDelegate gridDelegate;

  @override
  State<StashAnimatedCellsSliver<T>> createState() =>
      _StashAnimatedCellsState<T>();
}

class _StashAnimatedCellsState<T> extends State<StashAnimatedCellsSliver<T>> {
  late final StashItemsTracker<T> _tracker = StashItemsTracker<T>(
    keyOf: widget.keyOf,
    onChanged: () {
      if (mounted) setState(() {});
    },
  );

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<StashItemEntry<T>> entries = _tracker.update(
      widget.items,
      animate: widget.animate,
      duration: StashMotion.of(context, StashTokens.durMicro),
    );
    return SliverGrid.builder(
      gridDelegate: widget.gridDelegate,
      itemCount: entries.length,
      itemBuilder: (BuildContext c, int i) {
        final StashItemEntry<T> e = entries[i];
        return StashItemMotion(
          key: ValueKey<Object>(e.key),
          entering: e.entering,
          leaving: e.leaving,
          snap: e.snap,
          cell: true,
          child: widget.cellBuilder(c, e.item),
        );
      },
    );
  }
}

/// Wraps a drag-reorder proxy (a list's `proxyDecorator`) and calls [onGone]
/// after the frame in which the proxy left the tree: the drop has fully
/// settled (moved, dropped in place or cancelled) and the proxy no longer
/// holds the dragged row's keys, so held rows may be dropped (D182 Q1 A).
class StashDragProxyWatch extends StatefulWidget {
  const StashDragProxyWatch({
    super.key,
    required this.onGone,
    required this.child,
  });

  final VoidCallback onGone;
  final Widget child;

  @override
  State<StashDragProxyWatch> createState() => _StashDragProxyWatchState();
}

class _StashDragProxyWatchState extends State<StashDragProxyWatch> {
  @override
  void dispose() {
    final VoidCallback gone = widget.onGone;
    WidgetsBinding.instance.addPostFrameCallback((_) => gone());
    WidgetsBinding.instance.ensureVisualUpdate();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
