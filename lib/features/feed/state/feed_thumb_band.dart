/// D177: the Feed's thumbnail read-ahead band: the same [CardThumbWarmup]
/// Browse and Home use (D113.1), over the still picture of each card (a
/// scene's screenshot, a gallery's cover). Never the preview video, and no
/// failure UI (D150): only bytes into the disk cache. Kept out of the
/// screen file so it stays under the size cap.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../browse/thumbs/card_thumb_scroll_follow.dart';
import '../../browse/thumbs/card_thumb_warmup.dart';
import '../engine/feed_models.dart';
import 'feed_view_state.dart';

class FeedThumbBand {
  FeedThumbBand(WidgetRef ref)
    : _warmup = CardThumbWarmup(
        loader: () => ref.read(sessionImageLoaderProvider),
      ) {
    _follow = CardThumbScrollFollow(_warmup);
  }

  final CardThumbWarmup _warmup;
  late final CardThumbScrollFollow _follow;
  int? _generation;

  /// The still picture of the card at [j] (null: none).
  static String? thumbOf(FeedViewState st, int j) {
    if (j < 0 || j >= st.items.length) return null;
    final FeedPost p = st.items[j].post;
    return p.type == FeedItemType.scene ? p.screenshotUrl : p.coverUrl;
  }

  /// Card [index] was built: warms the band past it.
  void built(int index, FeedViewState st) =>
      _warmup.noteBuilt(index, (int j) => thumbOf(st, j));

  /// From a build inside the scroll view: follows its scroll; a new list
  /// generation (a Reshuffle, a new filter) starts the band again.
  void follow(BuildContext context, FeedViewState st) {
    if (_generation != st.generation) {
      final bool first = _generation == null;
      _generation = st.generation;
      if (!first) _follow.reset();
    }
    _follow.follow(context, (int j) => thumbOf(st, j));
  }

  /// The Feed is gone.
  void dispose() {
    _follow.dispose();
    _warmup.cancel();
  }
}
