import '../../../data/repos/entities/entity_repositories.dart';
import 'browse_kind.dart';

/// One row of a Browse list, reduced to what cards and list rows show.
/// Built from the entity card models (whose media URLs are already resolved
/// onto the session origin and carry no API key).
class BrowseItem {
  const BrowseItem({
    required this.id,
    required this.kind,
    required this.title,
    this.subtitle,
    this.imageUrl,
    this.coverWidth,
    this.coverHeight,
    this.rating100,
    this.studioName,
    this.studioImageUrl,
    this.shortSide,
    this.durationSeconds,
    this.resumeSeconds,
    this.startSeconds,
    this.date,
    this.favorite = false,
    this.organized = false,
    this.interactive = false,
    this.oCounter = 0,
    this.tagCount = 0,
    this.markerCount = 0,
    this.performerCount = 0,
    this.galleryCount = 0,
    this.groupCount = 0,
    this.imageCount = 0,
    this.sceneCount = 0,
    this.playCount = 0,
    this.fileSizeBytes,
    this.performers = const <PerformerRef>[],
    this.studioId,
    this.tags = const <EntityRef>[],
    this.createdAt,
    this.updatedAt,
    this.lastPlayedAt,
    this.previewVideoUrl,
    this.sceneId,
    this.spriteVttUrl,
    this.gallery,
  });

  final String id;
  final BrowseKind kind;
  final String title;
  final String? subtitle;
  final String? imageUrl;

  /// A gallery cover's or an image's own pixel size (D97.1, D114); null for
  /// other kinds and while the server did not report it.
  final int? coverWidth;
  final int? coverHeight;
  final int? rating100;
  final String? studioName;
  final String? studioImageUrl;

  /// Shorter side of the primary file in pixels (drives the "1080p" label).
  final int? shortSide;
  final double? durationSeconds;
  final double? resumeSeconds;

  /// Marker start time within its scene.
  final double? startSeconds;

  /// Raw partial date (`2024`, `2024-05`, `2024-05-01`).
  final String? date;
  final bool favorite;
  final bool organized;
  final bool interactive;
  final int oCounter;
  final int tagCount;
  final int markerCount;
  final int performerCount;
  final int galleryCount;
  final int groupCount;
  final int imageCount;
  final int sceneCount;
  final int playCount;
  final int? fileSizeBytes;

  /// Performers in server order (scenes, galleries, images): the card
  /// shows the first one's picture and up to two names (D28.1).
  final List<PerformerRef> performers;

  /// The studio's id and the tags (the card menu's "Go to" rows and the
  /// For you feedback, D72.2 / D77); scenes, galleries and images.
  final String? studioId;
  final List<EntityRef> tags;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastPlayedAt;

  /// Short muted clip the wall view plays on hover or long-press (C3): a
  /// scene's generated preview, a marker's clip. Null for kinds without
  /// one.
  final String? previewVideoUrl;

  /// A marker's scene (the wall plays the scene from the marker).
  final String? sceneId;

  /// A scene's sprite VTT (thumbnail frames): the card's scrub and resume
  /// frame (D54). Null for other kinds.
  final String? spriteVttUrl;

  /// An image's first gallery (its card menu's "Go to gallery", D72.2).
  final EntityRef? gallery;

  /// Watched fraction 0..1, or null when there is nothing to show.
  double? get progress {
    final double? d = durationSeconds;
    final double? r = resumeSeconds;
    if (d == null || r == null || d <= 0 || r <= 0) return null;
    return (r / d).clamp(0.0, 1.0);
  }

  static BrowseItem fromScene(SceneCard s) {
    final MediaFileInfo? f = s.primaryFile;
    return BrowseItem(
      id: s.id,
      kind: BrowseKind.scene,
      title: s.displayTitle,
      subtitle: s.studio?.name,
      imageUrl: s.paths.screenshot,
      rating100: s.rating100,
      studioName: s.studio?.name,
      studioImageUrl: s.studio?.imageUrl,
      shortSide: f == null || f.width <= 0 || f.height <= 0
          ? null
          : (f.width < f.height ? f.width : f.height),
      durationSeconds: s.durationSeconds,
      resumeSeconds: s.resumeTimeSeconds,
      date: s.date?.raw,
      organized: s.organized,
      interactive: s.interactive,
      oCounter: s.oCounter,
      tagCount: s.tags.length,
      markerCount: s.markerCount,
      performerCount: s.performers.length,
      galleryCount: s.galleryCount,
      groupCount: s.groups.length,
      playCount: s.playCount,
      fileSizeBytes: f?.sizeBytes,
      performers: s.performers,
      studioId: s.studio?.id,
      tags: s.tags,
      createdAt: s.createdAt,
      updatedAt: s.updatedAt,
      lastPlayedAt: s.lastPlayedAt,
      previewVideoUrl: s.paths.preview,
      spriteVttUrl: s.paths.vtt,
    );
  }

  static BrowseItem fromImage(ImageCard i) {
    final MediaFileInfo? f = i.primaryFile;
    return BrowseItem(
      id: i.id,
      kind: BrowseKind.image,
      title: i.displayTitle,
      subtitle: i.date?.raw,
      imageUrl: i.thumbnailUrl ?? i.imageUrl,
      // The photo's own shape: Browse's masonry sizes its tiles from it
      // before layout (D114).
      coverWidth: f == null || f.width <= 0 || f.height <= 0 ? null : f.width,
      coverHeight: f == null || f.width <= 0 || f.height <= 0 ? null : f.height,
      rating100: i.rating100,
      studioName: i.studio?.name,
      studioImageUrl: i.studio?.imageUrl,
      shortSide: f == null || f.width <= 0 || f.height <= 0
          ? null
          : (f.width < f.height ? f.width : f.height),
      date: i.date?.raw,
      organized: i.organized,
      oCounter: i.oCounter,
      tagCount: i.tags.length,
      performerCount: i.performers.length,
      galleryCount: i.galleries.length,
      fileSizeBytes: f?.sizeBytes,
      performers: i.performers,
      studioId: i.studio?.id,
      tags: i.tags,
      createdAt: i.createdAt,
      updatedAt: i.updatedAt,
      gallery: i.galleries.isEmpty ? null : i.galleries.first,
    );
  }

  static BrowseItem fromGallery(GalleryCard g) => BrowseItem(
    id: g.id,
    kind: BrowseKind.gallery,
    title: g.displayTitle,
    imageUrl: g.coverUrl,
    coverWidth: g.coverWidth,
    coverHeight: g.coverHeight,
    rating100: g.rating100,
    studioName: g.studio?.name,
    studioImageUrl: g.studio?.imageUrl,
    date: g.date?.raw,
    organized: g.organized,
    tagCount: g.tags.length,
    performerCount: g.performers.length,
    imageCount: g.imageCount,
    sceneCount: g.sceneCount,
    performers: g.performers,
    studioId: g.studio?.id,
    tags: g.tags,
    createdAt: g.createdAt,
    updatedAt: g.updatedAt,
  );

  static BrowseItem fromPerformer(PerformerCard p) => BrowseItem(
    id: p.id,
    kind: BrowseKind.performer,
    title: p.name,
    subtitle: p.disambiguation,
    imageUrl: p.imageUrl,
    rating100: p.rating100,
    date: p.birthdate?.raw,
    favorite: p.favorite,
    oCounter: p.oCounter,
    tagCount: p.tags.length,
    sceneCount: p.sceneCount,
    imageCount: p.imageCount,
    galleryCount: p.galleryCount,
    groupCount: p.groupCount,
    createdAt: p.createdAt,
    updatedAt: p.updatedAt,
  );

  static BrowseItem fromStudio(StudioCard s) => BrowseItem(
    id: s.id,
    kind: BrowseKind.studio,
    title: s.name,
    subtitle: s.parent?.name,
    imageUrl: s.imageUrl,
    rating100: s.rating100,
    favorite: s.favorite,
    organized: s.organized,
    oCounter: s.oCounter,
    tagCount: s.tags.length,
    sceneCount: s.sceneCount,
    imageCount: s.imageCount,
    galleryCount: s.galleryCount,
    performerCount: s.performerCount,
    groupCount: s.groupCount,
    createdAt: s.createdAt,
    updatedAt: s.updatedAt,
  );

  static BrowseItem fromTag(TagCard t) => BrowseItem(
    id: t.id,
    kind: BrowseKind.tag,
    title: t.name,
    subtitle: t.parents.isEmpty ? null : t.parents.first.name,
    imageUrl: t.imageUrl,
    favorite: t.favorite,
    sceneCount: t.sceneCount,
    markerCount: t.sceneMarkerCount,
    imageCount: t.imageCount,
    galleryCount: t.galleryCount,
    performerCount: t.performerCount,
    groupCount: t.groupCount,
    createdAt: t.createdAt,
    updatedAt: t.updatedAt,
  );

  static BrowseItem fromGroup(GroupCard g) => BrowseItem(
    id: g.id,
    kind: BrowseKind.group,
    title: g.name,
    subtitle: g.studio?.name,
    imageUrl: g.frontImageUrl,
    rating100: g.rating100,
    studioName: g.studio?.name,
    studioImageUrl: g.studio?.imageUrl,
    durationSeconds: g.durationSeconds?.toDouble(),
    date: g.date?.raw,
    oCounter: g.oCounter,
    tagCount: g.tags.length,
    sceneCount: g.sceneCount,
    performerCount: g.performerCount,
    createdAt: g.createdAt,
    updatedAt: g.updatedAt,
  );

  static BrowseItem fromMarker(SceneMarkerCard m) => BrowseItem(
    id: m.id,
    kind: BrowseKind.marker,
    title: m.title.trim().isEmpty ? m.primaryTag.name : m.title,
    subtitle: m.sceneTitle.isEmpty ? null : m.sceneTitle,
    imageUrl: m.screenshotUrl ?? m.sceneScreenshotUrl,
    durationSeconds: m.endSeconds == null ? null : m.endSeconds! - m.seconds,
    startSeconds: m.seconds,
    tagCount: m.tags.length + 1,
    createdAt: m.createdAt,
    updatedAt: m.updatedAt,
    previewVideoUrl: m.streamUrl,
    sceneId: m.sceneId,
  );
}
