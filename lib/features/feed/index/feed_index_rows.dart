/// Server item → index row mapping (FEED-PORT-SPEC §2,
/// `AO:feed-backend.py:1026-1100`) and the index's timestamp format.
library;

import '../../../data/models/feed_index_records.dart';

/// Stored timestamp: UTC `yyyy-MM-ddTHH:mm:ssZ` (the Kotlin port's
/// normalized form, `KT:feed/index/FeedIndexModels.kt:305-341`), so stored
/// values compare correctly as text and the cursor has one format.
String feedUtc(DateTime t) {
  final DateTime u = t.toUtc();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${u.year.toString().padLeft(4, '0')}-${two(u.month)}-${two(u.day)}'
      'T${two(u.hour)}:${two(u.minute)}:${two(u.second)}Z';
}

/// The incremental cursor for instant [t] in the Stash server's own form
/// (R81, foryou-slow-load-r1 F4): Stash drops a filter timestamp's zone
/// and compares its clock digits as server-local time, so a UTC `Z`
/// cursor is off by the server's UTC offset (3 h in Israel in summer:
/// every update read that whole window again). [offset] is the server's
/// offset at [t], read from its own timestamps; null or zero → the UTC
/// form ([feedUtc]). Checked on the 7777 fixture (+03:00): a cursor one
/// second before the newest change returns just that change as
/// `…T09:11:54+03:00`, but also an older one as `…T06:11:54Z`.
String feedServerTime(DateTime t, Duration? offset) {
  if (offset == null || offset == Duration.zero) return feedUtc(t);
  final DateTime l = t.toUtc().add(offset);
  String two(int n) => n.toString().padLeft(2, '0');
  final int m = offset.inMinutes.abs();
  return '${l.year.toString().padLeft(4, '0')}-${two(l.month)}-${two(l.day)}'
      'T${two(l.hour)}:${two(l.minute)}:${two(l.second)}'
      '${offset.isNegative ? '-' : '+'}${two(m ~/ 60)}:${two(m % 60)}';
}

/// The epoch cursor used when the server has nothing
/// (`AO:feed-backend.py:1369-1400`).
const String feedEpochCursor = '1970-01-01T00:00:00Z';

/// Folder of a file path (`os.path.dirname`), either separator; empty
/// path → null.
String? feedDirname(String? path) {
  if (path == null || path.isEmpty) return null;
  final int i = path.lastIndexOf(RegExp(r'[/\\]'));
  if (i < 0) return '';
  if (i == 0) return path.substring(0, 1);
  return path.substring(0, i);
}

/// Last path segment (`os.path.basename`).
String feedBasename(String path) {
  final String trimmed = path.replaceFirst(RegExp(r'[/\\]+$'), '');
  final int i = trimmed.lastIndexOf(RegExp(r'[/\\]'));
  return i < 0 ? trimmed : trimmed.substring(i + 1);
}

/// One scene row plus its links.
class FeedIndexSceneRow {
  const FeedIndexSceneRow({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.studioId,
    this.rating,
    this.playCount = 0,
    this.lastPlayedAt,
    this.duration = 0,
    this.folderPath,
    this.hasMarkers = false,
    this.organized = false,
    this.tagIds = const <int>[],
    this.performerIds = const <int>[],
  });

  final int id;
  final String title;
  final int? studioId;
  final int? rating;
  final int playCount;
  final String? lastPlayedAt;
  final String createdAt;
  final String updatedAt;
  final double duration;
  final String? folderPath;
  final bool hasMarkers;
  final bool organized;
  final List<int> tagIds;
  final List<int> performerIds;
}

/// One gallery row plus its links.
class FeedIndexGalleryRow {
  const FeedIndexGalleryRow({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.studioId,
    this.rating,
    this.imageCount = 0,
    this.folderPath,
    this.organized = false,
    this.tagIds = const <int>[],
    this.performerIds = const <int>[],
  });

  final int id;
  final String title;
  final int? studioId;
  final int? rating;
  final int imageCount;
  final String createdAt;
  final String updatedAt;
  final String? folderPath;
  final bool organized;
  final List<int> tagIds;
  final List<int> performerIds;
}

/// Names seen on a page, upserted with it (renames propagate).
class FeedIndexLookups {
  final Map<int, String> performers = <int, String>{};
  final Map<int, String> studios = <int, String>{};
  final Map<int, String> tags = <int, String>{};

  bool get isEmpty => performers.isEmpty && studios.isEmpty && tags.isEmpty;
}

int? _int(String id) => int.tryParse(id);

/// Numeric ids of [refs] (others skipped), noting each name in [names].
List<int> _ids(List<FeedServerRef> refs, Map<int, String> names) {
  final List<int> out = <int>[];
  for (final FeedServerRef r in refs) {
    final int? id = _int(r.id);
    if (id == null) continue;
    // Rows without names (the index reads ids only, names come from the
    // names sweeps) must not blank a stored name.
    if (r.name.isNotEmpty) names[id] = r.name;
    out.add(id);
  }
  return out;
}

/// Scene row (`AO:feed-backend.py:1026-1064`): first file only; empty
/// title → "Scene {id}"; markers flag; `updated_at` falls back to
/// `created_at`. Null when the id is not a number.
FeedIndexSceneRow? feedSceneRow(FeedServerScene s, FeedIndexLookups lookups) {
  final int? id = _int(s.id);
  if (id == null) return null;
  final FeedServerRef? studio = s.studio;
  final int? studioId = studio == null ? null : _int(studio.id);
  if (studioId != null) lookups.studios[studioId] = studio!.name;
  final String? title = s.title;
  return FeedIndexSceneRow(
    id: id,
    title: title == null || title.isEmpty ? 'Scene $id' : title,
    studioId: studioId,
    rating: s.rating100,
    playCount: s.playCount ?? 0,
    lastPlayedAt: s.lastPlayedAt == null ? null : feedUtc(s.lastPlayedAt!),
    createdAt: feedUtc(s.createdAt),
    updatedAt: feedUtc(s.updatedAt),
    duration: s.firstFileDuration ?? 0,
    folderPath: feedDirname(s.firstFilePath),
    hasMarkers: s.markerCount > 0,
    organized: s.organized,
    tagIds: _ids(s.tags, lookups.tags),
    performerIds: _ids(s.performers, lookups.performers),
  );
}

/// Gallery row (`AO:feed-backend.py:1067-1100`): title, else the folder's
/// last segment, else "Gallery {id}".
FeedIndexGalleryRow? feedGalleryRow(
  FeedServerGallery g,
  FeedIndexLookups lookups,
) {
  final int? id = _int(g.id);
  if (id == null) return null;
  final FeedServerRef? studio = g.studio;
  final int? studioId = studio == null ? null : _int(studio.id);
  if (studioId != null) lookups.studios[studioId] = studio!.name;
  final String? title = g.title;
  final String? folder = g.folderPath;
  final String base = folder == null || folder.isEmpty
      ? ''
      : feedBasename(folder);
  return FeedIndexGalleryRow(
    id: id,
    title: title != null && title.isNotEmpty
        ? title
        : (base.isNotEmpty ? base : 'Gallery $id'),
    studioId: studioId,
    rating: g.rating100,
    imageCount: g.imageCount ?? 0,
    createdAt: feedUtc(g.createdAt),
    updatedAt: feedUtc(g.updatedAt),
    folderPath: folder,
    organized: g.organized,
    tagIds: _ids(g.tags, lookups.tags),
    performerIds: _ids(g.performers, lookups.performers),
  );
}
