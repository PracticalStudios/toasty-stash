/// The For you surfaces that show fold placeholders (D85.5): one
/// [ForYouFoldSurface] wraps Home's list, the Feed, a Browse list and the
/// search results. While it shows, folds are created as usual; when it is
/// left and entered again (a tab switch, a page popping back, a chip
/// switch), or refreshed, its placeholders are dropped — "the list is
/// clean next time" (the Never show choice itself stays saved; Undo lives
/// in Settings › For you › Never show).
///
/// The hub and entity pages build cards inside slivers, so they cannot
/// wrap; they never fold the other cards of an entity anyway (D85.5), and
/// their acted-on card folds as before R70.
library;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/foryou_folds.dart';

class ForYouFoldSurface extends ConsumerStatefulWidget {
  const ForYouFoldSurface({super.key, required this.child, this.owner});

  final Widget child;

  /// The surface's token when the caller clears its folds itself (a
  /// refresh); one is made when null.
  final Object? owner;

  /// Makes a token a stateful caller keeps to clear on its own refresh.
  static Object newOwner() => Object();

  @override
  ConsumerState<ForYouFoldSurface> createState() => _ForYouFoldSurfaceState();
}

class _ForYouFoldSurfaceState extends ConsumerState<ForYouFoldSurface> {
  late final Object _owner = widget.owner ?? ForYouFoldSurface.newOwner();
  ValueListenable<TickerModeData>? _ticker;
  ForYouFolds? _folds;

  /// Whether this surface showed on the last check; null before the first.
  bool? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _folds = ref.read(forYouFoldsProvider.notifier);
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

  /// Leaving and entering again drops this surface's placeholders; the
  /// first show clears nothing (the folds came from the surface just
  /// left and are still the user's context, D85.5).
  void _syncShown() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncShown();
      });
      return;
    }
    if (!mounted) return;
    final bool shown = _ticker?.value.enabled ?? true;
    if (shown == _shown) return;
    final bool again = _shown == false;
    _shown = shown;
    final ForYouFolds? folds = _folds;
    if (folds == null) return;
    if (shown) {
      if (again) folds.clearSurface(_owner);
      folds.enter(_owner);
    } else {
      folds.leave(_owner);
    }
  }

  @override
  void dispose() {
    _ticker?.removeListener(_syncShown);
    _folds
      ?..leave(_owner)
      ..clearSurface(_owner);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
