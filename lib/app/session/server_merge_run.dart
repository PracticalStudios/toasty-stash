/// Runs the merge of two saved servers for the screens (multi-address):
/// the steps the merge engine ([ServerMerger]) asks of its caller, in one
/// place. See `server_merge.dart` for the steps themselves.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/result.dart';
import '../../features/browse/state/library_counts.dart'
    show LibraryBooksMemory, libraryBooksMemoryProvider, libraryCountsProvider;
import '../../features/feed/state/feed_files_hold.dart';
import 'server_merge.dart';

/// Merges the saved server [mergedId] into [survivorId] after the identity
/// proof said "same server" (and, for an unknown identity, the user said
/// yes). In order:
///
/// 1. the merged server's library numbers stop taking answers (as on a
///    delete: no late write may bring a wiped file back);
/// 2. the Feed's files are closed (only the active server's Feed is ever
///    open; the merge renames over the survivor's files) and stay closed;
/// 3. [mergeServers] runs; an interruption leaves the journal, the next app
///    start continues it ([startupMergeResumeProvider]);
/// 4. the server list is read again ([refreshServers], also
///    after a failure: the registry step may already have run);
/// 5. the Feed may open again, on the survivor when the merged server was
///    the active one.
///
/// Never throws. The caller shows progress while this runs and the result
/// after it.
Future<Result<MergeOutcome>> mergeSavedServers(
  Ref ref,
  String survivorId,
  String mergedId, {
  void Function()? refreshServers,
}) async {
  final LibraryBooksMemory library = ref.read(libraryBooksMemoryProvider)
    ..forget(mergedId);
  if (ref.exists(libraryCountsProvider)) {
    ref.read(libraryCountsProvider.notifier).forget(mergedId);
  }
  Result<MergeOutcome> result;
  bool held = false;
  try {
    held = await holdFeedFiles(ref);
    // With the Feed's files still open the merge would rename over
    // them; nothing is touched and the user may try again.
    result = held
        ? await mergeServers(ref, survivorId, mergedId)
        : const Err<MergeOutcome>(
            UnknownFailure('The Feed could not be closed for the merge'),
          );
  } catch (e) {
    result = Err<MergeOutcome>(UnknownFailure('The merge failed', e.runtimeType));
  }
  if (result.isOk) {
    // L is gone for good; its book stays forgotten.
  } else {
    // L may still be listed: its numbers are taken again.
    library.unforget(mergedId);
    if (ref.exists(libraryCountsProvider)) {
      ref.read(libraryCountsProvider.notifier).unforget(mergedId);
    }
  }
  if (ref.mounted) {
    // Called by the owner of the list (it cannot be invalidated from a
    // provider that depends on it).
    refreshServers?.call();
    if (held) ref.read(feedFilesHeldProvider.notifier).release();
  }
  return result;
}
