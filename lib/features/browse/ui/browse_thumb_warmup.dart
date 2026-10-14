import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../state/browse_controller.dart';
import '../thumbs/card_thumb_warmup.dart';
import 'browse_results.dart';

/// D113.1: the thumbnail read-ahead of a Browse list ([CardThumbWarmup]),
/// kept out of [BrowseResultsState] so that file stays under the size cap.
/// The band covers the cards just past the built edge (about half a screen)
/// at background priority; it follows the scroll and a new one cancels the
/// last.
mixin BrowseThumbWarmup on ConsumerState<BrowseResults> {
  late final CardThumbWarmup _thumbs = CardThumbWarmup(
    loader: () => ref.read(sessionImageLoaderProvider),
  );
  double _lastPixels = 0;

  /// Columns of the last layout.
  int get columns;

  /// Columns the band is sized for. [columns] unless a layout keeps a
  /// different count for its own metrics: the Images masonry holds one for
  /// its jump to page but lays out several columns, so the band follows the
  /// real count (review r9 P2-A).
  int get warmColumns => columns;

  int get _ahead => math.max(8, warmColumns * 2);

  /// Drops the band in flight (the list changed); [fromTop]: a new list
  /// whose scroll starts again.
  void warmReset({bool fromTop = false}) {
    _thumbs.reset();
    if (fromTop) _lastPixels = 0;
  }

  /// Leaving: drops the band in flight.
  void warmCancel() => _thumbs.cancel();

  /// The list scrolled to [pixels] (fast flings issue no band).
  void warmScrolled(double pixels) {
    _thumbs.noteScroll(pixels - _lastPixels);
    _lastPixels = pixels;
  }

  /// A scroll or fling ended: warms the band at the place the list landed
  /// (the bands a fast fling skipped were never issued).
  void warmSettled() {
    _thumbs.settle(
      (int j) => ref.read(browseListProvider(widget.list)).itemAt(j)?.imageUrl,
      ahead: _ahead,
    );
  }

  /// Item [i] of [s] was built: warms the band past it.
  void warmBuilt(BrowseListState s, int i) {
    _thumbs.noteBuilt(i, (int j) => s.itemAt(j)?.imageUrl, ahead: _ahead);
  }
}
