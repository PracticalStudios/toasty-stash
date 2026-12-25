/// Lets go of the Feed's files while two saved servers are merged
/// (multi-address, gap 1): the merge replaces the survivor's index and user
/// files by renaming over them, so no connection may be open on them.
///
/// While [feedFilesHeldProvider] is true the Feed index store and the
/// background build of the active server stay closed (both providers watch
/// it and give null). [holdFeedFiles] sets it and returns when the open
/// handles are closed; [FeedFilesHold.release] lets the Feed open again.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../index/feed_index_store.dart';
import '../index/feed_user_store.dart';
import '../work/feed_background_provider.dart'
    show feedIndexBackgroundProvider;
import '../work/feed_background_build.dart' show FeedIndexBackground;
import 'feed_providers.dart' show feedIndexStoreProvider;

/// Whether the Feed's files are let go of (a merge is running).
///
/// Counted: two merges that overlap each hold, and the Feed opens
/// again only when the last one releases.
class FeedFilesHold extends Notifier<bool> {
  int _holders = 0;

  @override
  bool build() {
    _holders = 0;
    return false;
  }

  /// One holder is done; the Feed may open its files again when it was the
  /// last.
  void release() {
    if (_holders > 0) _holders--;
    state = _holders > 0;
  }

  void _hold() {
    _holders++;
    state = true;
  }
}

final NotifierProvider<FeedFilesHold, bool> feedFilesHeldProvider =
    NotifierProvider<FeedFilesHold, bool>(FeedFilesHold.new);

final Expando<Future<void>> _storeClosing = Expando<Future<void>>();
final Expando<Future<void>> _userClosing = Expando<Future<void>>();

/// Closes [store] once: the provider's own disposal and a merge that asked
/// for the same close share one future.
Future<void> closeFeedStoreOnce(FeedIndexStore store) =>
    _storeClosing[store] ??= store.close();

/// Closes [user] once (see [closeFeedStoreOnce]).
Future<void> closeFeedUserOnce(FeedUserStore user) =>
    _userClosing[user] ??= user.close();

/// Closes the Feed index and the background build of the active server and
/// keeps them closed until [FeedFilesHold.release]. Only the active
/// server's Feed is ever open, so this covers both servers of a merge.
/// Never throws. True when this call holds (it must then call
/// [FeedFilesHold.release] once). False when the Feed's files could not be
/// let go: the hold is then already released, and the merge must not
/// run, since it renames over files that may still be open.
Future<bool> holdFeedFiles(Ref ref) async {
  bool held = false;
  try {
    FeedIndexStore? store;
    if (ref.exists(feedIndexStoreProvider)) {
      // An open that is still running finishes first, so its handles are
      // the ones closed below.
      try {
        store = await ref.read(feedIndexStoreProvider.future);
      } catch (_) {
        store = null;
      }
    }
    // A background provider in an error state has nothing open to close.
    FeedIndexBackground? bg;
    try {
      bg = ref.exists(feedIndexBackgroundProvider)
          ? ref.read(feedIndexBackgroundProvider)
          : null;
    } catch (_) {
      bg = null;
    }
    ref.read(feedFilesHeldProvider.notifier)._hold();
    held = true;
    await bg?.dispose();
    if (store != null) {
      await closeFeedStoreOnce(store);
      await closeFeedUserOnce(store.user);
    }
  } catch (_) {
    // Something may still be open: the merge must not rename over it.
    if (held) {
      held = false;
      try {
        ref.read(feedFilesHeldProvider.notifier).release();
      } catch (_) {}
    }
    return false;
  }
  return held;
}
