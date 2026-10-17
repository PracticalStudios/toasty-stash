/// The Feed's own changes as edits of a saved state (settings, playback,
/// hide / Undo, Meh, Show hidden, reset): what a server switch hands to
/// that server's queue ([FeedPendingQueues]), moved out of
/// feed_controller_actions.dart (size rule). Each is described as data
/// ([describeEdit], D242) so a queued one is kept on the device; the
/// `...Step` forms are the same edit without its tag, for the codec
/// (`feed_pending_codec.dart`), which marks it again from what was kept.
library;

import '../domain/feed_items.dart';
import '../engine/feed_engine.dart';
import 'feed_pending_queues.dart';

/// [FeedController.unhideAll] as an edit of a saved state.
FeedAlgorithmState feedUnhideAllEdit(FeedAlgorithmState s) => s.copyWith(
  extras: <String, Object?>{...s.extras, feedHiddenItemsKey: const <String>[]},
);

/// [feedUnhideAllEdit] as a fresh, described edit; [tagged]: the Feed's own
/// Show hidden ([feedUnhideAllTag]); the For you page's is untagged.
PendingStateEdit feedUnhideAllStateEdit({bool tagged = true}) {
  final PendingStateEdit e = describeEdit(
    (FeedAlgorithmState s) => feedUnhideAllEdit(s),
    () => const <String, Object?>{'k': 'unhideAll'},
  );
  return tagged ? tagEdit(e, feedUnhideAllTag) : e;
}

/// Reset all preferences ([resetAll]) as a fresh, described edit; [tagged]:
/// the Feed's own reset ([feedResetTag]); the For you page's is untagged.
PendingStateEdit feedResetEdit({bool tagged = true}) {
  final PendingStateEdit e = describeEdit(
    (FeedAlgorithmState s) => resetAll(s),
    () => const <String, Object?>{'k': 'reset'},
  );
  return tagged ? tagEdit(e, feedResetTag) : e;
}

/// [FeedController.applySettings] / [FeedController.setPlayback] as an edit
/// of a saved state: a server switch while the state is unread hands it to
/// that server's queue (A10: applied only to its own server).
/// Tagged ([feedSettingsTag]): a newer edit of the same values supersedes it
/// in a queue or log past its cap.
PendingStateEdit feedSettingsEdit(Map<String, Object?> partial) =>
    tagEdit(feedSettingsStep(partial), feedSettingsTag(partial));

/// [feedSettingsEdit] untagged. [partial] is saved settings JSON.
PendingStateEdit feedSettingsStep(Map<String, Object?> partial) => describeEdit(
  (FeedAlgorithmState s) => persistSettings(s, partial)?.state ?? s,
  () => <String, Object?>{'k': 'set', 'p': partial},
);

/// [FeedController.hide] ([hidden]) / [FeedController.unhide] of [key] as an
/// edit of a saved state (as [feedSettingsEdit]). Idempotent: applied twice
/// it leaves the same state. Tagged per card: the newer of a hide and its
/// Undo supersedes the older.
PendingStateEdit feedHideEdit(String key, {required bool hidden}) =>
    tagEdit(feedHideStep(key, hidden: hidden), 'hide:$key');

/// [feedHideEdit] untagged.
PendingStateEdit feedHideStep(String key, {required bool hidden}) =>
    describeEdit((FeedAlgorithmState s) {
      final Set<String> keys = hiddenItemsOf(s).toSet();
      if (!(hidden ? keys.add(key) : keys.remove(key))) return s;
      return s.copyWith(
        extras: <String, Object?>{
          ...s.extras,
          feedHiddenItemsKey: keys.toList(),
        },
      );
    }, () => <String, Object?>{'k': 'hide', 'key': key, 'hidden': hidden});

/// The Feed's Meh ([add]) / un-Meh of [item] as an edit of a saved state
/// (as [feedSettingsEdit]): the same reaction, its learning included.
/// Idempotent: a state that already has the choice is left as it is.
/// Only the card's key and post are kept (not the whole card).
PendingStateEdit feedMehEdit(FeedItem item, {required bool add}) =>
    feedMehStep(item.post, add: add);

/// [feedMehEdit] of the card of [post] (its key is the post's).
PendingStateEdit feedMehStep(FeedPost post, {required bool add}) {
  final String key = post.key;
  return describeEdit(
    (FeedAlgorithmState s) => s.mehItems.contains(key) == add
        ? s
        : FeedInteractionRecorder()
              .applyDeliberateReaction(
                s,
                itemKey: key,
                item: post,
                strength: add ? InteractionSignals.mehStrength : 0,
                list: ReactionList.meh,
                add: add,
              )
              .state,
    () => <String, Object?>{
      'k': 'meh',
      'post': post.light().toJson(),
      'add': add,
    },
  );
}
