import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/browse_kind.dart';
import 'browse_controller.dart';

/// A restored view state for one kind: the list snapshot and the scroll
/// offset it had.
class RestoredBrowseView {
  const RestoredBrowseView(this.snapshot, this.scrollOffset);
  final BrowseSnapshot snapshot;
  final double scrollOffset;
}

/// Views restored after process death, waiting for their list to start.
/// Filled by [BrowseRestorationHost] on the first restored frame, taken
/// once per kind by the list screen.
class BrowseRestoredViews {
  final Map<BrowseKind, RestoredBrowseView> _views =
      <BrowseKind, RestoredBrowseView>{};

  void put(BrowseKind kind, RestoredBrowseView view) => _views[kind] = view;

  RestoredBrowseView? take(BrowseKind kind) => _views.remove(kind);

  bool get isEmpty => _views.isEmpty;
}

/// Not tied to the session: restoration happens before the session opens.
final Provider<BrowseRestoredViews> browseRestoredViewsProvider =
    Provider<BrowseRestoredViews>((Ref ref) => BrowseRestoredViews());

/// Writes every kind's view state (kind, text, criteria, sort, view,
/// density, loaded pages, selection, scroll offset) into the platform
/// restoration data, and hands it back after process death.
///
/// It claims its own child of the root restoration bucket instead of a
/// widget-tree bucket: in go_router 18 nothing below the
/// `StatefulShellRoute` (shell builder, branch pages) gets its restoration
/// data back after a restart (checked with `restartAndRestore`), while the
/// root bucket does. Only light state is stored — no items, no
/// credentials (ARCHITECTURE §3).
class BrowseRestorationHost extends ConsumerStatefulWidget {
  const BrowseRestorationHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<BrowseRestorationHost> createState() =>
      _BrowseRestorationHostState();
}

class _BrowseRestorationHostState extends ConsumerState<BrowseRestorationHost> {
  RestorationBucket? _bucket;
  final Map<String, Object?> _views = <String, Object?>{};
  Timer? _flush;
  BrowseScrollMemory? _memory;

  /// Child of the root restoration bucket this host owns.
  static const String bucketId = 'champ.browse.views';

  @override
  void initState() {
    super.initState();
    ServicesBinding.instance.restorationManager.rootBucket.then(_attach);
  }

  void _attach(RestorationBucket? root) {
    if (!mounted || root == null) return;
    final RestorationBucket bucket = root.claimChild(
      bucketId,
      debugOwner: this,
    );
    _bucket = bucket;
    final String? raw = bucket.read<String>('views');
    if (raw == null) {
      if (_views.isNotEmpty) _write();
      return;
    }
    final BrowseRestoredViews target = ref.read(browseRestoredViewsProvider);
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      for (final MapEntry<Object?, Object?> e in decoded.entries) {
        final BrowseKind? kind = BrowseKind.fromSegment('${e.key}');
        final Object? v = e.value;
        if (kind == null || v is! Map) continue;
        final BrowseSnapshot? snap = BrowseSnapshot.fromJson(v['list']);
        if (snap == null) continue;
        final Object? scroll = v['scroll'];
        _views.putIfAbsent(kind.segment, () => v);
        target.put(
          kind,
          RestoredBrowseView(snap, scroll is num ? scroll.toDouble() : 0),
        );
      }
    } on FormatException {
      // A damaged snapshot is ignored; lists start fresh.
    }
  }

  @override
  void dispose() {
    _flush?.cancel();
    _memory?.removeListener(_scheduleFlush);
    _bucket?.dispose();
    super.dispose();
  }

  void _record(BrowseKind kind, BrowseListState s) {
    if (!s.started) return;
    _views[kind.segment] = <String, Object?>{
      'list': s.toSnapshot(),
      'scroll': _memory?.offsetOf(BrowseListId.user(kind)) ?? 0,
    };
    _scheduleFlush();
  }

  /// Coalesces writes (scrolling reports often).
  void _scheduleFlush() {
    if (_flush?.isActive ?? false) return;
    _flush = Timer(const Duration(milliseconds: 250), _write);
  }

  void _write() {
    if (!mounted) return;
    final BrowseScrollMemory? m = _memory;
    if (m != null) {
      for (final BrowseKind k in BrowseKind.values) {
        final Object? v = _views[k.segment];
        if (v is Map) {
          _views[k.segment] = <String, Object?>{
            ...v.cast<String, Object?>(),
            'scroll': m.offsetOf(BrowseListId.user(k)),
          };
        }
      }
    }
    _bucket?.write<String>('views', jsonEncode(_views));
    // This runs from a timer, outside any frame. Restoration data only
    // reaches the platform at the end of a frame, and an idle list (the
    // user stopped scrolling) draws none, so send it now; with a frame
    // already scheduled this is a no-op and the frame sends it.
    ServicesBinding.instance.restorationManager.flushData();
  }

  @override
  Widget build(BuildContext context) {
    final BrowseScrollMemory memory = ref.watch(browseScrollMemoryProvider);
    if (!identical(memory, _memory)) {
      _memory?.removeListener(_scheduleFlush);
      _memory = memory..addListener(_scheduleFlush);
    }
    for (final BrowseKind k in BrowseKind.values) {
      ref.listen<BrowseListState>(
        browseControllerProvider(k),
        (BrowseListState? prev, BrowseListState next) => _record(k, next),
      );
    }
    return widget.child;
  }
}
