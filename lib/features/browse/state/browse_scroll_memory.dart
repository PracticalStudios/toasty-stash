import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_run.dart';
import '../../../ui/media/fitted_sliver_list.dart';
import '../data/browse_source.dart';
import 'browse_controller.dart' show BrowseListId;

/// Scroll offset per list, kept outside the render state so scrolling
/// never rebuilds the list. Reset with the server.
class BrowseScrollMemory extends ChangeNotifier {
  final Map<BrowseListId, double> _offsets = <BrowseListId, double>{};
  final Map<BrowseListId, double> _pending = <BrowseListId, double>{};
  final Map<BrowseListId, FittedListAnchor> _anchors =
      <BrowseListId, FittedListAnchor>{};
  bool _disposed = false;

  /// The item a fitted one-column list last started from (D130 Q2 B), so
  /// coming back deep into it starts there instead of walking from the
  /// top (browse review r1 P1-1).
  FittedListAnchor anchorOf(BrowseListId list) =>
      _anchors.putIfAbsent(list, FittedListAnchor.new);

  double offsetOf(BrowseListId list) => _offsets[list] ?? 0;

  /// The lists scrolled away from their top.
  Map<BrowseListId, double> scrolled() => <BrowseListId, double>{
    for (final MapEntry<BrowseListId, double> e in _offsets.entries)
      if (e.value > 0) e.key: e.value,
  };

  void remember(BrowseListId list, double offset) {
    if (_disposed || _offsets[list] == offset) return;
    _offsets[list] = offset;
    notifyListeners();
  }

  void forget(BrowseListId list) {
    if (_disposed) return;
    _anchors[list]?.clear();
    if (_offsets.remove(list) != null) notifyListeners();
  }

  /// A restored offset to apply once the restored list has its items.
  void restoreLater(BrowseListId list, double offset) {
    if (_disposed) return;
    _pending[list] = offset;
    _offsets[list] = offset;
  }

  /// The restored offset waiting for [list], taken once.
  double? takePending(BrowseListId list) => _pending.remove(list);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

final Provider<BrowseScrollMemory> browseScrollMemoryProvider =
    Provider<BrowseScrollMemory>((Ref ref) {
      ref.watch(browseSourceProvider);
      final BrowseScrollMemory memory = BrowseScrollMemory();
      // A new session of the same server keeps each list's place.
      final ServerRun run = ref.read(serverRunProvider);
      final Object? kept = run.kept[BrowseScrollMemory];
      if (kept is Map<BrowseListId, double>) {
        kept.forEach(memory.restoreLater);
      }
      void keep() => run.kept[BrowseScrollMemory] = memory.scrolled();
      run.closing.add(keep);
      ref.onDispose(() {
        run.closing.remove(keep);
        memory.dispose();
      });
      return memory;
    });
