/// Server items as the Feed index reads them (FEED-PORT-SPEC §2, §14):
/// the build / incremental field lists, before the index maps them into
/// rows. Plain immutable data; no generated GraphQL type leaves the data
/// layer.
library;

import 'package:flutter/foundation.dart' show immutable;

/// An id + name pair (studio, performer or tag).
@immutable
class FeedServerRef {
  const FeedServerRef(this.id, this.name);

  final String id;
  final String name;
}

/// One scene with the index fields (`AO:feed-backend.py:188-202`).
@immutable
class FeedServerScene {
  const FeedServerScene({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.title,
    this.rating100,
    this.playCount,
    this.lastPlayedAt,
    this.organized = false,
    this.studio,
    this.tags = const <FeedServerRef>[],
    this.performers = const <FeedServerRef>[],
    this.markerCount = 0,
    this.firstFileDuration,
    this.firstFilePath,
    this.updatedAtOffset,
  });

  final String id;
  final String? title;
  final int? rating100;
  final int? playCount;
  final DateTime? lastPlayedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool organized;
  final FeedServerRef? studio;
  final List<FeedServerRef> tags;
  final List<FeedServerRef> performers;
  final int markerCount;

  /// Duration and path of the first file only (`:1026-1064`).
  final double? firstFileDuration;
  final String? firstFilePath;

  /// The server's UTC offset in its own `updated_at` text (R81: the
  /// incremental cursor is sent in that form); null when unknown.
  final Duration? updatedAtOffset;
}

/// One page of the played scenes' play data with the server's total of
/// played scenes ([count], null when the answer has none). The total falls
/// only when a played scene leaves the list (D231: the play sync's walk
/// checks it between pages).
typedef FeedServerPlayPage = ({List<FeedServerPlay> plays, int? count});

/// One played scene's play data, the play sync's field list (D231): the
/// index reads it on its own because Stash does not move `updated_at` when
/// a scene is played. About 70 B per scene on the wire.
@immutable
class FeedServerPlay {
  const FeedServerPlay({
    required this.id,
    required this.playCount,
    this.lastPlayedAt,
  });

  final String id;
  final int playCount;
  final DateTime? lastPlayedAt;
}

/// One gallery with the index fields (`AO:feed-backend.py:204-217`).
@immutable
class FeedServerGallery {
  const FeedServerGallery({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.title,
    this.rating100,
    this.imageCount,
    this.organized = false,
    this.studio,
    this.tags = const <FeedServerRef>[],
    this.performers = const <FeedServerRef>[],
    this.folderPath,
    this.updatedAtOffset,
  });

  final String id;
  final String? title;
  final int? rating100;
  final int? imageCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool organized;
  final FeedServerRef? studio;
  final List<FeedServerRef> tags;
  final List<FeedServerRef> performers;
  final String? folderPath;

  /// See [FeedServerScene.updatedAtOffset].
  final Duration? updatedAtOffset;
}

/// Newest `updated_at` of the scenes and of the galleries on the server;
/// null when that kind is empty (`AO:feed-backend.py:1160-1165`).
@immutable
class FeedServerMaxUpdated {
  const FeedServerMaxUpdated({
    this.scene,
    this.gallery,
    this.sceneOffset,
    this.galleryOffset,
  });

  final DateTime? scene;
  final DateTime? gallery;

  /// The server's UTC offset in each timestamp's text (R81); null when
  /// unknown.
  final Duration? sceneOffset;
  final Duration? galleryOffset;
}

/// The UTC offset written in a Stash timestamp's text
/// (`2026-09-28T09:11:55+03:00` → 3 h, `…Z` → 0); null when [raw] has
/// none or is not text.
///
/// R81: Stash drops the zone of a timestamp filter value and compares its
/// clock digits as server-local time, so the index cursor is sent in the
/// server's own offset (read from the timestamps it returns).
Duration? stashTimeOffset(Object? raw) {
  if (raw is! String) return null;
  final RegExpMatch? m = _offsetPattern.firstMatch(raw.trim());
  if (m == null) return null;
  if (m.group(1) == 'Z' || m.group(1) == 'z') return Duration.zero;
  final int sign = m.group(2) == '-' ? -1 : 1;
  final int h = int.parse(m.group(3)!);
  final int min = int.parse(m.group(4)!);
  if (h > 23 || min > 59) return null;
  return Duration(minutes: sign * (h * 60 + min));
}

final RegExp _offsetPattern = RegExp(
  r'T\d{2}:\d{2}(?::\d{2}(?:\.\d+)?)?(Z|z|([+-])(\d{2}):?(\d{2}))$',
);

/// Result of checking ids against the server before a prune: ids the
/// server answered for, and ids it said do not exist. Ids that could not
/// be checked (transport error) are in neither set (`AO:feed-backend.py:
/// 1576-1647`: an unverifiable chunk is kept).
@immutable
class FeedIdCheck {
  const FeedIdCheck({
    this.present = const <String>{},
    this.absent = const <String>{},
  });

  final Set<String> present;
  final Set<String> absent;
}
