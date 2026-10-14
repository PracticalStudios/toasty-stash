import 'package:freezed_annotation/freezed_annotation.dart';

part 'entity_common.freezed.dart';

/// One page of a Browse / Home list (P2.0). Pages are 1-based and every
/// page of one listing uses the same [perPage].
@freezed
abstract class EntityPage<T> with _$EntityPage<T> {
  const EntityPage._();
  const factory EntityPage({
    required List<T> items,
    required int page,
    required int perPage,

    /// Total matching items on the server (independent of paging).
    required int count,

    /// Totals that came with the count (scene duration / size, image
    /// megapixels / size); empty for other entities.
    @Default(ListTotals()) ListTotals totals,
  }) = _EntityPage<T>;

  /// Whether a page after this one exists.
  bool get hasMore => page * perPage < count;

  int get pageCount => count <= 0 ? 0 : (count + perPage - 1) ~/ perPage;
}

/// Count plus the optional totals the count queries return.
@freezed
abstract class ListTotals with _$ListTotals {
  const factory ListTotals({
    @Default(0) int count,

    /// Scenes only: summed duration in seconds.
    double? durationSeconds,

    /// Scenes / images: summed file size in bytes.
    double? sizeBytes,

    /// Images only: summed megapixels.
    double? megapixels,
  }) = _ListTotals;
}

/// How much of a [PartialDate] is known.
enum DatePrecision { year, month, day }

/// A Stash date string (`YYYY`, `YYYY-MM` or `YYYY-MM-DD`), kept exactly as
/// stored. [parsed] fills a missing month/day with 1.
@freezed
abstract class PartialDate with _$PartialDate {
  const PartialDate._();
  const factory PartialDate(String raw) = _PartialDate;

  /// Null for null / blank input.
  static PartialDate? tryWrap(String? raw) {
    if (raw == null) return null;
    final String t = raw.trim();
    return t.isEmpty ? null : PartialDate(t);
  }

  static final RegExp _pattern =
      RegExp(r'^(\d{4})(?:-(\d{1,2})(?:-(\d{1,2}))?)?');

  RegExpMatch? get _match => _pattern.firstMatch(raw);

  int? get year => int.tryParse(_match?.group(1) ?? '');
  int? get month => int.tryParse(_match?.group(2) ?? '');
  int? get day => int.tryParse(_match?.group(3) ?? '');

  /// Null when [raw] does not start with a 4-digit year.
  DatePrecision? get precision {
    if (year == null) return null;
    if (month == null) return DatePrecision.year;
    if (day == null) return DatePrecision.month;
    return DatePrecision.day;
  }

  /// Calendar date (local, midnight), or null when [raw] is not a date or
  /// the month/day is out of range.
  DateTime? get parsed {
    final int? y = year;
    if (y == null) return null;
    final int m = month ?? 1;
    final int d = day ?? 1;
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    final DateTime dt = DateTime(y, m, d);
    if (dt.month != m || dt.day != d) return null;
    return dt;
  }
}

/// A link to another entity (tag, studio, gallery, group, scene...) as shown
/// on a card or detail page. [imageUrl] is already resolved for the session.
@freezed
abstract class EntityRef with _$EntityRef {
  const factory EntityRef({
    required String id,
    required String name,
    String? imageUrl,
  }) = _EntityRef;
}

/// A performer link with the fields cards show next to the name.
@freezed
abstract class PerformerRef with _$PerformerRef {
  const factory PerformerRef({
    required String id,
    required String name,
    String? disambiguation,

    /// Server enum name (`FEMALE`, `MALE`, `TRANSGENDER_FEMALE`, ...).
    String? gender,
    @Default(false) bool favorite,
    String? imageUrl,
  }) = _PerformerRef;
}

/// A stash-box link (`StashID`).
@freezed
abstract class StashIdLink with _$StashIdLink {
  const factory StashIdLink({
    required String endpoint,
    required String stashId,
    DateTime? updatedAt,
  }) = _StashIdLink;
}

/// Whether a visual file is a still image or a video clip.
enum VisualFileKind { image, video }

/// One video or image file. Card queries fill the basic fields; detail
/// queries also fill path, format, codecs, fingerprints and folder.
@freezed
abstract class MediaFileInfo with _$MediaFileInfo {
  const factory MediaFileInfo({
    required String id,
    required VisualFileKind kind,
    required String basename,
    String? path,
    String? format,
    @Default(0) int width,
    @Default(0) int height,

    /// Videos only.
    double? durationSeconds,
    String? videoCodec,
    String? audioCodec,
    double? frameRate,
    int? bitRate,
    int? sizeBytes,
    DateTime? modTime,

    /// Fingerprint type (`oshash`, `md5`, `phash`) -> value.
    @Default(<String, String>{}) Map<String, String> fingerprints,
    String? parentFolderPath,
  }) = _MediaFileInfo;
}

/// A gallery's backing zip / folder file.
@freezed
abstract class GalleryFileInfo with _$GalleryFileInfo {
  const factory GalleryFileInfo({
    required String id,
    required String basename,
    String? path,
    int? sizeBytes,
    DateTime? modTime,
    @Default(<String, String>{}) Map<String, String> fingerprints,
    String? parentFolderPath,
  }) = _GalleryFileInfo;
}

/// Parent/child link between groups, with the relation's description.
@freezed
abstract class GroupRelation with _$GroupRelation {
  const factory GroupRelation({
    required EntityRef group,
    String? description,
  }) = _GroupRelation;
}

/// Display name fallback used by scenes, images and galleries when the
/// title is empty: the first file name, else the last folder segment.
String displayTitleFrom(String? title, Iterable<String?> fallbacks) {
  if (title != null && title.trim().isNotEmpty) return title;
  for (final String? f in fallbacks) {
    if (f == null || f.trim().isEmpty) continue;
    final List<String> parts =
        f.split(RegExp(r'[\\/]')).where((String s) => s.isNotEmpty).toList();
    if (parts.isNotEmpty) return parts.last;
  }
  return '';
}
