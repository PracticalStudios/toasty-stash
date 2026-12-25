import 'dart:io' show Directory, File, Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/feed/index/feed_index_database.dart'
    show
        deleteFeedIndexFiles,
        feedDamagedSuffix,
        feedFileCompanionSuffixes,
        feedIndexFileName,
        feedUserFileName;
import '../../features/feed/index/feed_index_pick.dart'
    show feedIndexMergeSuffix;
import '../../features/feed/index/feed_user_store.dart'
    show feedUserImportSuffix;

/// Folder holding every server's Feed index file: `feed/` under the app
/// support folder, the place `openFeedIndexDatabase` opens them from.
/// Tests override it with a temp directory.
final Provider<Future<Directory> Function()> feedIndexFolderProvider =
    Provider<Future<Directory> Function()>(
      (Ref ref) =>
          () async => Directory(
            '${(await getApplicationSupportDirectory()).path}'
            '${Platform.pathSeparator}feed',
          ),
    );

/// Deletes [serverId]'s Feed files when the server is deleted with its
/// local data (A10): the index and the user store (likes, For you
/// learning, Feed settings), each with its `-wal` / `-shm` companions, a
/// kept `.damaged` copy and an unfinished `.importing` user file. Never throws: a missing folder has nothing to delete. An index
/// still open for that server is closed by the server switch first; the
/// delete retries briefly while the handle lets go.
Future<void> wipeServerFeedIndex(Ref ref, String serverId) async {
  try {
    for (final File file in await _serverFeedFiles(ref, serverId)) {
      await deleteFeedIndexFiles(file);
    }
  } catch (_) {
    // No support folder on this platform / in this test.
  }
}

/// The files [wipeServerFeedIndex] deletes for [serverId], without their
/// SQLite companions.
Future<List<File>> _serverFeedFiles(Ref ref, String serverId) async {
  final Directory dir = await ref.read(feedIndexFolderProvider)();
  return <File>[
    for (final String name in <String>[
      feedIndexFileName(serverId),
      feedUserFileName(serverId),
    ])
      for (final String suffix in <String>[
        '',
        feedDamagedSuffix,
        feedUserImportSuffix,
        // A server merge's copy of an index, left by a merge that
        // stopped half way.
        feedIndexMergeSuffix,
      ])
        File('${dir.path}${Platform.pathSeparator}$name$suffix'),
  ];
}

/// D221: whether none of [serverId]'s Feed files is left on disk: every
/// file [wipeServerFeedIndex] deletes, each with its companions
/// ([feedFileCompanionSuffixes]). The delete gives up quietly after a few
/// tries, so the start sweep asks this before it takes the server off the
/// wiped list. False too when it cannot be checked (no folder, a file
/// system error): the next start asks again.
Future<bool> serverFeedFilesGone(Ref ref, String serverId) async {
  try {
    return !await _feedFileOnDisk(ref, serverId);
  } catch (_) {
    return false;
  }
}

/// D221: whether one of [serverId]'s Feed files (the same files and
/// companions as [serverFeedFilesGone]) is SEEN on disk. False too when it
/// cannot be checked (no folder, a file system error): for the save of a
/// server added back, where only a file that is really there must stop
/// it, and a platform or test without a support folder must not.
Future<bool> serverFeedFileLeft(Ref ref, String serverId) async {
  try {
    return await _feedFileOnDisk(ref, serverId);
  } catch (_) {
    return false;
  }
}

/// Whether any of [serverId]'s Feed files or their companions exists.
/// Throws when the folder or a file cannot be asked.
Future<bool> _feedFileOnDisk(Ref ref, String serverId) async {
  for (final File file in await _serverFeedFiles(ref, serverId)) {
    for (final String suffix in feedFileCompanionSuffixes) {
      if (await File('${file.path}$suffix').exists()) return true;
    }
  }
  return false;
}
