// Generated GraphQL types -> domain models (P2.0). Data layer only: nothing
// in this file is exported past lib/data/repos.

import '../../graphql/__generated/operations/entities/common.graphql.dart';
import '../../graphql/__generated/operations/entities/galleries.graphql.dart';
import '../../graphql/__generated/operations/entities/groups.graphql.dart';
import '../../graphql/__generated/operations/entities/images.graphql.dart';
import '../../graphql/__generated/operations/entities/performers.graphql.dart';
import '../../graphql/__generated/operations/entities/scene_markers.graphql.dart';
import '../../graphql/__generated/operations/entities/scenes.graphql.dart';
import '../../graphql/__generated/operations/entities/studios.graphql.dart';
import '../../graphql/__generated/operations/entities/tags.graphql.dart';
import '../../graphql/__generated/schema/types/performer.graphql.dart';
import '../../media/media_url.dart';
import '../../models/entities/entity_common.dart';
import '../../models/entities/gallery.dart';
import '../../models/entities/group.dart';
import '../../models/entities/image.dart';
import '../../models/entities/performer.dart';
import '../../models/entities/saved_filter_record.dart';
import '../../models/entities/scene.dart';
import '../../models/entities/scene_marker.dart';
import '../../models/entities/studio.dart';
import '../../models/entities/tag.dart';

// ---------------------------------------------------------------- shared

String? _gender(Enum$GenderEnum? g) =>
    g == null || g == Enum$GenderEnum.$unknown ? null : g.toJson();

String? _circumcised(Enum$CircumcisedEnum? c) =>
    c == null || c == Enum$CircumcisedEnum.$unknown ? null : c.toJson();

Map<String, dynamic> _map(Map<String, dynamic>? m) =>
    m == null ? const <String, dynamic>{} : Map<String, dynamic>.unmodifiable(m);

EntityRef _tag(Object t, MediaUrlResolver media) => switch (t) {
      Fragment$TagRef(:final String id, :final String name, :final String? image_path) =>
        EntityRef(id: id, name: name, imageUrl: media.resolve(image_path)),
      Fragment$SceneCard$tags(:final String id, :final String name) =>
        EntityRef(id: id, name: name),
      Fragment$GalleryCard$tags(:final String id, :final String name) =>
        EntityRef(id: id, name: name),
      Fragment$ImageCard$tags(:final String id, :final String name) =>
        EntityRef(id: id, name: name),
      Fragment$PerformerCard$tags(:final String id, :final String name) =>
        EntityRef(id: id, name: name),
      Fragment$StudioCard$tags(:final String id, :final String name) =>
        EntityRef(id: id, name: name),
      Fragment$GroupCard$tags(:final String id, :final String name) =>
        EntityRef(id: id, name: name),
      Fragment$SceneMarkerCard$tags(:final String id, :final String name) =>
        EntityRef(id: id, name: name),
      Fragment$SceneMarkerCard$primary_tag(:final String id, :final String name) =>
        EntityRef(id: id, name: name),
      _ => throw ArgumentError('Unexpected tag shape ${t.runtimeType}'),
    };

EntityRef _studio(Fragment$StudioRef s, MediaUrlResolver media) =>
    EntityRef(id: s.id, name: s.name, imageUrl: media.resolve(s.image_path));

PerformerRef _performerRef(Fragment$PerformerRef p, MediaUrlResolver media) =>
    PerformerRef(
      id: p.id,
      name: p.name,
      disambiguation: p.disambiguation,
      gender: _gender(p.gender),
      favorite: p.favorite,
      imageUrl: media.resolve(p.image_path),
    );

EntityRef _groupRef(Fragment$GroupRef g, MediaUrlResolver media) =>
    EntityRef(id: g.id, name: g.name, imageUrl: media.resolve(g.front_image_path));

EntityRef _galleryRef(Fragment$GalleryRef g, MediaUrlResolver media) =>
    EntityRef(
      id: g.id,
      name: displayTitleFrom(g.title, <String?>[
        ...g.files.map((Fragment$GalleryRef$files f) => f.basename),
        g.folder?.path,
      ]),
      imageUrl: media.resolve(g.paths.cover),
    );

StashIdLink _stashId(Fragment$StashIdFields s) => StashIdLink(
    endpoint: s.endpoint, stashId: s.stash_id, updatedAt: s.updated_at);

Map<String, String> _fingerprints(Iterable<({String type, String value})> fps) =>
    <String, String>{for (final f in fps) f.type: f.value};

MediaFileInfo _videoFile(Fragment$VideoFileFields f) => MediaFileInfo(
      id: f.id,
      kind: VisualFileKind.video,
      basename: f.basename,
      path: f.path,
      format: f.format,
      width: f.width,
      height: f.height,
      durationSeconds: f.duration,
      videoCodec: f.video_codec,
      audioCodec: f.audio_codec,
      frameRate: f.frame_rate,
      bitRate: f.bit_rate,
      sizeBytes: f.size,
      modTime: f.mod_time,
      fingerprints: _fingerprints(f.fingerprints
          .map((Fragment$VideoFileFields$fingerprints x) => (type: x.type, value: x.value))),
      parentFolderPath: f.parent_folder.path,
    );

MediaFileInfo _imageFile(Fragment$ImageFileFields f) => MediaFileInfo(
      id: f.id,
      kind: VisualFileKind.image,
      basename: f.basename,
      path: f.path,
      format: f.format,
      width: f.width,
      height: f.height,
      sizeBytes: f.size,
      modTime: f.mod_time,
      fingerprints: _fingerprints(f.fingerprints
          .map((Fragment$ImageFileFields$fingerprints x) => (type: x.type, value: x.value))),
      parentFolderPath: f.parent_folder.path,
    );

// ---------------------------------------------------------------- scenes

SceneCard mapSceneCard(Fragment$SceneCard s, MediaUrlResolver media) {
  final Fragment$SceneCard$paths p = s.paths;
  final ScenePaths paths = p is Fragment$SceneDetail$paths
      ? ScenePaths(
          screenshot: media.resolve(p.screenshot),
          preview: media.resolve(p.preview),
          webp: media.resolve(p.webp),
          vtt: media.resolve(p.vtt),
          sprite: media.resolve(p.sprite),
          stream: media.resolve(p.stream),
          funscript: media.resolve(p.funscript),
          interactiveHeatmap: media.resolve(p.interactive_heatmap),
          caption: media.resolve(p.caption),
        )
      : ScenePaths(
          screenshot: media.resolve(p.screenshot),
          preview: media.resolve(p.preview),
          webp: media.resolve(p.webp),
          vtt: media.resolve(p.vtt),
          sprite: media.resolve(p.sprite),
        );
  return SceneCard(
    id: s.id,
    title: s.title,
    code: s.code,
    date: PartialDate.tryWrap(s.date),
    rating100: s.rating100,
    organized: s.organized,
    oCounter: s.o_counter ?? 0,
    interactive: s.interactive,
    resumeTimeSeconds: s.resume_time,
    playDurationSeconds: s.play_duration,
    playCount: s.play_count ?? 0,
    lastPlayedAt: s.last_played_at,
    createdAt: s.created_at,
    updatedAt: s.updated_at,
    paths: paths,
    files: <MediaFileInfo>[
      for (final Fragment$SceneCard$files f in s.files)
        if (f is Fragment$VideoFileFields)
          _videoFile(f as Fragment$VideoFileFields)
        else
          MediaFileInfo(
            id: f.id,
            kind: VisualFileKind.video,
            basename: f.basename,
            width: f.width,
            height: f.height,
            durationSeconds: f.duration,
            videoCodec: f.video_codec,
            frameRate: f.frame_rate,
            sizeBytes: f.size,
          ),
    ],
    studio: s.studio == null ? null : _studio(s.studio!, media),
    performers: <PerformerRef>[
      for (final Fragment$PerformerRef x in s.performers) _performerRef(x, media),
    ],
    tags: <EntityRef>[for (final Object t in s.tags) _tag(t, media)],
    markerCount: s.scene_markers.length,
    galleryCount: s.galleries.length,
    groups: <SceneGroupLink>[
      for (final Fragment$SceneCard$groups g in s.groups)
        SceneGroupLink(
          sceneIndex: g.scene_index,
          group: g.group is Fragment$GroupRef
              ? _groupRef(g.group as Fragment$GroupRef, media)
              : EntityRef(id: g.group.id, name: g.group.name),
        ),
    ],
  );
}

SceneMarkerCard _sceneMarkerFromFields(
  Fragment$SceneMarkerFields m,
  SceneCard scene,
  MediaUrlResolver media,
) =>
    SceneMarkerCard(
      id: m.id,
      title: m.title,
      seconds: m.seconds,
      endSeconds: m.end_seconds,
      streamUrl: media.resolve(m.stream),
      previewUrl: media.resolve(m.preview),
      screenshotUrl: media.resolve(m.screenshot),
      primaryTag: _tag(m.primary_tag, media),
      tags: <EntityRef>[for (final Object t in m.tags) _tag(t, media)],
      createdAt: m.created_at,
      updatedAt: m.updated_at,
      sceneId: scene.id,
      sceneTitle: scene.displayTitle,
      sceneScreenshotUrl: scene.paths.screenshot,
      sceneDurationSeconds: scene.durationSeconds,
    );

SceneDetail mapSceneDetail(Fragment$SceneDetail s, MediaUrlResolver media) {
  final SceneCard card = mapSceneCard(s, media);
  return SceneDetail(
    card: card,
    details: s.details,
    director: s.director,
    urls: List<String>.unmodifiable(s.urls),
    interactiveSpeed: s.interactive_speed,
    playHistory: List<DateTime>.unmodifiable(s.play_history),
    oHistory: List<DateTime>.unmodifiable(s.o_history),
    captions: <SceneCaption>[
      for (final Fragment$SceneDetail$captions c
          in s.captions ?? const <Fragment$SceneDetail$captions>[])
        SceneCaption(languageCode: c.language_code, captionType: c.caption_type),
    ],
    streams: <SceneStream>[
      for (final Fragment$SceneDetail$sceneStreams st in s.sceneStreams)
        if (media.resolve(st.url) case final String url)
          SceneStream(url: url, mimeType: st.mime_type, label: st.label),
    ],
    markers: <SceneMarkerCard>[
      for (final Fragment$SceneDetail$scene_markers m in s.scene_markers)
        _sceneMarkerFromFields(m, card, media),
    ],
    galleries: <EntityRef>[
      for (final Fragment$SceneDetail$galleries g in s.galleries)
        _galleryRef(g, media),
    ],
    stashIds: <StashIdLink>[for (final Fragment$StashIdFields x in s.stash_ids) _stashId(x)],
    customFields: _map(s.custom_fields),
  );
}

// ---------------------------------------------------------------- markers

SceneMarkerCard mapSceneMarkerCard(
    Fragment$SceneMarkerCard m, MediaUrlResolver media) {
  final Fragment$SceneMarkerCard$scene sc = m.scene;
  return SceneMarkerCard(
    id: m.id,
    title: m.title,
    seconds: m.seconds,
    endSeconds: m.end_seconds,
    streamUrl: media.resolve(m.stream),
    previewUrl: media.resolve(m.preview),
    screenshotUrl: media.resolve(m.screenshot),
    primaryTag: _tag(m.primary_tag, media),
    tags: <EntityRef>[for (final Object t in m.tags) _tag(t, media)],
    createdAt: m.created_at,
    updatedAt: m.updated_at,
    sceneId: sc.id,
    sceneTitle: displayTitleFrom(
        sc.title, sc.files.map((Fragment$SceneMarkerCard$scene$files f) => f.basename)),
    sceneScreenshotUrl: media.resolve(sc.paths.screenshot),
    sceneDurationSeconds: sc.files.isEmpty ? null : sc.files.first.duration,
  );
}

SceneMarkerDetail mapSceneMarkerDetail(
        Fragment$SceneMarkerDetail m, MediaUrlResolver media) =>
    SceneMarkerDetail(
      card: mapSceneMarkerCard(m, media),
      scene: mapSceneCard(m.scene, media),
    );

// ---------------------------------------------------------------- galleries

GalleryCard mapGalleryCard(Fragment$GalleryCard g, MediaUrlResolver media) =>
    GalleryCard(
      id: g.id,
      title: g.title,
      code: g.code,
      date: PartialDate.tryWrap(g.date),
      rating100: g.rating100,
      organized: g.organized,
      photographer: g.photographer,
      imageCount: g.image_count,
      createdAt: g.created_at,
      updatedAt: g.updated_at,
      coverUrl: media.resolve(g.paths.cover),
      coverWidth: _coverSize(g.cover)?.$1,
      coverHeight: _coverSize(g.cover)?.$2,
      previewUrl: media.resolve(g.paths.preview),
      files: <GalleryFileInfo>[
        for (final Fragment$GalleryCard$files f in g.files)
          if (f is Fragment$GalleryDetail$files)
            GalleryFileInfo(
              id: f.id,
              basename: f.basename,
              path: f.path,
              sizeBytes: f.size,
              modTime: f.mod_time,
              fingerprints: _fingerprints(f.fingerprints.map(
                  (Fragment$GalleryDetail$files$fingerprints x) =>
                      (type: x.type, value: x.value))),
              parentFolderPath: f.parent_folder.path,
            )
          else
            GalleryFileInfo(id: f.id, basename: f.basename),
      ],
      folderPath: g.folder?.path,
      studio: g.studio == null ? null : _studio(g.studio!, media),
      performers: <PerformerRef>[
        for (final Fragment$GalleryCard$performers p in g.performers)
          if (p is Fragment$PerformerRef)
            _performerRef(p as Fragment$PerformerRef, media)
          else
            PerformerRef(
              id: p.id,
              name: p.name,
              imageUrl: media.resolve(p.image_path),
            ),
      ],
      tags: <EntityRef>[for (final Object t in g.tags) _tag(t, media)],
      sceneCount: g.scenes.length,
    );

/// (width, height) of a gallery cover's own file, when the server knows
/// them (D97.1/D97.2). The first visual file wins: a Stash cover is one
/// image.
(int, int)? _coverSize(Fragment$GalleryCard$cover? c) {
  if (c == null) return null;
  for (final Fragment$GalleryCard$cover$visual_files f in c.visual_files) {
    if (f is Fragment$GalleryCard$cover$visual_files$$ImageFile) {
      return (f.width, f.height);
    }
    if (f is Fragment$GalleryCard$cover$visual_files$$VideoFile) {
      return (f.width, f.height);
    }
  }
  return null;
}

GalleryDetail mapGalleryDetail(
        Fragment$GalleryDetail g, MediaUrlResolver media) =>
    GalleryDetail(
      card: mapGalleryCard(g, media),
      details: g.details,
      urls: List<String>.unmodifiable(g.urls),
      chapters: <GalleryChapterInfo>[
        for (final Fragment$GalleryDetail$chapters c in g.chapters)
          GalleryChapterInfo(id: c.id, title: c.title, imageIndex: c.image_index),
      ],
      cover: g.cover == null
          ? null
          : GalleryCoverImage(
              id: g.cover!.id,
              thumbnailUrl: media.resolve(g.cover!.paths.thumbnail),
              previewUrl: media.resolve(g.cover!.paths.preview),
              imageUrl: media.resolve(g.cover!.paths.image),
            ),
      scenes: <EntityRef>[
        for (final Fragment$GalleryDetail$scenes s in g.scenes)
          EntityRef(
            id: s.id,
            name: displayTitleFrom(s.title,
                s.files.map((Fragment$GalleryDetail$scenes$files f) => f.basename)),
            imageUrl: media.resolve(s.paths.screenshot),
          ),
      ],
      customFields: _map(g.custom_fields),
    );

// ---------------------------------------------------------------- images

MediaFileInfo? _visualFile(Fragment$ImageCard$visual_files f) => switch (f) {
      final Fragment$ImageFileFields full => _imageFile(full),
      final Fragment$VideoFileFields full => _videoFile(full),
      Fragment$ImageCard$visual_files$$ImageFile(
        :final String id,
        :final String basename,
        :final int width,
        :final int height
      ) =>
        MediaFileInfo(
            id: id,
            kind: VisualFileKind.image,
            basename: basename,
            width: width,
            height: height),
      Fragment$ImageCard$visual_files$$VideoFile(
        :final String id,
        :final String basename,
        :final int width,
        :final int height,
        :final double duration
      ) =>
        MediaFileInfo(
            id: id,
            kind: VisualFileKind.video,
            basename: basename,
            width: width,
            height: height,
            durationSeconds: duration),
      // A file type added by a newer server: skipped, not fatal.
      _ => null,
    };

ImageCard mapImageCard(Fragment$ImageCard i, MediaUrlResolver media) =>
    ImageCard(
      id: i.id,
      title: i.title,
      code: i.code,
      date: PartialDate.tryWrap(i.date),
      rating100: i.rating100,
      oCounter: i.o_counter ?? 0,
      organized: i.organized,
      createdAt: i.created_at,
      updatedAt: i.updated_at,
      thumbnailUrl: media.resolve(i.paths.thumbnail),
      previewUrl: media.resolve(i.paths.preview),
      imageUrl: media.resolve(i.paths.image),
      files: <MediaFileInfo>[
        for (final Fragment$ImageCard$visual_files f in i.visual_files)
          if (_visualFile(f) case final MediaFileInfo info) info,
      ],
      galleries: <EntityRef>[
        for (final Fragment$ImageCard$galleries g in i.galleries)
          if (g is Fragment$GalleryRef)
            _galleryRef(g as Fragment$GalleryRef, media)
          else
            EntityRef(id: g.id, name: g.title ?? ''),
      ],
      studio: i.studio == null ? null : _studio(i.studio!, media),
      performers: <PerformerRef>[
        for (final Fragment$ImageCard$performers p in i.performers)
          if (p is Fragment$PerformerRef)
            _performerRef(p as Fragment$PerformerRef, media)
          else
            PerformerRef(
              id: p.id,
              name: p.name,
              imageUrl: media.resolve(p.image_path),
            ),
      ],
      tags: <EntityRef>[for (final Object t in i.tags) _tag(t, media)],
    );

ImageDetail mapImageDetail(Fragment$ImageDetail i, MediaUrlResolver media) =>
    ImageDetail(
      card: mapImageCard(i, media),
      details: i.details,
      photographer: i.photographer,
      urls: List<String>.unmodifiable(i.urls),
      customFields: _map(i.custom_fields),
    );

// ---------------------------------------------------------------- performers

PerformerCard mapPerformerCard(
        Fragment$PerformerCard p, MediaUrlResolver media) =>
    PerformerCard(
      id: p.id,
      name: p.name,
      disambiguation: p.disambiguation,
      gender: _gender(p.gender),
      favorite: p.favorite,
      rating100: p.rating100,
      birthdate: PartialDate.tryWrap(p.birthdate),
      deathDate: PartialDate.tryWrap(p.death_date),
      country: p.country,
      imageUrl: media.resolve(p.image_path),
      oCounter: p.o_counter ?? 0,
      sceneCount: p.scene_count,
      imageCount: p.image_count,
      galleryCount: p.gallery_count,
      groupCount: p.group_count,
      performerCount: p.performer_count,
      createdAt: p.created_at,
      updatedAt: p.updated_at,
      tags: <EntityRef>[for (final Object t in p.tags) _tag(t, media)],
    );

PerformerDetail mapPerformerDetail(
        Fragment$PerformerDetail p, MediaUrlResolver media) =>
    PerformerDetail(
      card: mapPerformerCard(p, media),
      urls: List<String>.unmodifiable(p.urls ?? const <String>[]),
      aliases: List<String>.unmodifiable(p.alias_list),
      ethnicity: p.ethnicity,
      eyeColor: p.eye_color,
      hairColor: p.hair_color,
      heightCm: p.height_cm,
      weightKg: p.weight,
      measurements: p.measurements,
      fakeTits: p.fake_tits,
      penisLengthCm: p.penis_length,
      circumcised: _circumcised(p.circumcised),
      careerStart: PartialDate.tryWrap(p.career_start),
      careerEnd: PartialDate.tryWrap(p.career_end),
      tattoos: p.tattoos,
      piercings: p.piercings,
      details: p.details,
      ignoreAutoTag: p.ignore_auto_tag,
      groups: <EntityRef>[
        for (final Fragment$GroupRef g in p.groups) _groupRef(g, media),
      ],
      stashIds: <StashIdLink>[for (final Fragment$StashIdFields x in p.stash_ids) _stashId(x)],
      customFields: _map(p.custom_fields),
    );

// ---------------------------------------------------------------- studios

StudioCard mapStudioCard(Fragment$StudioCard s, MediaUrlResolver media) {
  final Fragment$StudioCard$parent_studio? parent = s.parent_studio;
  return StudioCard(
    id: s.id,
    name: s.name,
    imageUrl: media.resolve(s.image_path),
    favorite: s.favorite,
    rating100: s.rating100,
    organized: s.organized,
    oCounter: s.o_counter ?? 0,
    createdAt: s.created_at,
    updatedAt: s.updated_at,
    sceneCount: s.scene_count,
    imageCount: s.image_count,
    galleryCount: s.gallery_count,
    performerCount: s.performer_count,
    groupCount: s.group_count,
    parent: parent == null
        ? null
        : parent is Fragment$StudioRef
            ? _studio(parent as Fragment$StudioRef, media)
            : EntityRef(id: parent.id, name: parent.name),
    childCount: s.child_studios.length,
    tags: <EntityRef>[for (final Object t in s.tags) _tag(t, media)],
  );
}

StudioDetail mapStudioDetail(Fragment$StudioDetail s, MediaUrlResolver media) =>
    StudioDetail(
      card: mapStudioCard(s, media),
      urls: List<String>.unmodifiable(s.urls),
      aliases: List<String>.unmodifiable(s.aliases),
      details: s.details,
      ignoreAutoTag: s.ignore_auto_tag,
      sceneCountAll: s.scene_count_all,
      imageCountAll: s.image_count_all,
      galleryCountAll: s.gallery_count_all,
      performerCountAll: s.performer_count_all,
      groupCountAll: s.group_count_all,
      children: <EntityRef>[
        for (final Fragment$StudioDetail$child_studios c in s.child_studios)
          _studio(c, media),
      ],
      groups: <EntityRef>[
        for (final Fragment$GroupRef g in s.groups) _groupRef(g, media),
      ],
      stashIds: <StashIdLink>[for (final Fragment$StashIdFields x in s.stash_ids) _stashId(x)],
      customFields: _map(s.custom_fields),
    );

// ---------------------------------------------------------------- tags

TagCard mapTagCard(Fragment$TagCard t, MediaUrlResolver media) => TagCard(
      id: t.id,
      name: t.name,
      sortName: t.sort_name,
      description: t.description,
      favorite: t.favorite,
      imageUrl: media.resolve(t.image_path),
      createdAt: t.created_at,
      updatedAt: t.updated_at,
      sceneCount: t.scene_count,
      sceneMarkerCount: t.scene_marker_count,
      imageCount: t.image_count,
      galleryCount: t.gallery_count,
      performerCount: t.performer_count,
      studioCount: t.studio_count,
      groupCount: t.group_count,
      parentCount: t.parent_count,
      childCount: t.child_count,
      parents: <EntityRef>[for (final Fragment$TagRef p in t.parents) _tag(p, media)],
    );

TagDetail mapTagDetail(Fragment$TagDetail t, MediaUrlResolver media) =>
    TagDetail(
      card: mapTagCard(t, media),
      aliases: List<String>.unmodifiable(t.aliases),
      ignoreAutoTag: t.ignore_auto_tag,
      sceneCountAll: t.scene_count_all,
      sceneMarkerCountAll: t.scene_marker_count_all,
      imageCountAll: t.image_count_all,
      galleryCountAll: t.gallery_count_all,
      performerCountAll: t.performer_count_all,
      studioCountAll: t.studio_count_all,
      groupCountAll: t.group_count_all,
      parents: <EntityRef>[for (final Object x in t.parents) _tag(x, media)],
      children: <EntityRef>[for (final Object x in t.children) _tag(x, media)],
      stashIds: <StashIdLink>[for (final Fragment$StashIdFields x in t.stash_ids) _stashId(x)],
      customFields: _map(t.custom_fields),
    );

// ---------------------------------------------------------------- groups

GroupCard mapGroupCard(Fragment$GroupCard g, MediaUrlResolver media) =>
    GroupCard(
      id: g.id,
      name: g.name,
      aliases: g.aliases,
      durationSeconds: g.duration,
      date: PartialDate.tryWrap(g.date),
      rating100: g.rating100,
      director: g.director,
      frontImageUrl: media.resolve(g.front_image_path),
      backImageUrl: media.resolve(g.back_image_path),
      oCounter: g.o_counter ?? 0,
      sceneCount: g.scene_count,
      performerCount: g.performer_count,
      subGroupCount: g.sub_group_count,
      createdAt: g.created_at,
      updatedAt: g.updated_at,
      studio: g.studio == null ? null : _studio(g.studio!, media),
      tags: <EntityRef>[for (final Object t in g.tags) _tag(t, media)],
      containingGroups: <GroupRelation>[
        for (final Fragment$GroupCard$containing_groups c in g.containing_groups)
          GroupRelation(
            description: c.description,
            group: c.group is Fragment$GroupRef
                ? _groupRef(c.group as Fragment$GroupRef, media)
                : EntityRef(id: c.group.id, name: c.group.name),
          ),
      ],
    );

GroupDetail mapGroupDetail(Fragment$GroupDetail g, MediaUrlResolver media) =>
    GroupDetail(
      card: mapGroupCard(g, media),
      synopsis: g.synopsis,
      urls: List<String>.unmodifiable(g.urls),
      sceneCountAll: g.scene_count_all,
      performerCountAll: g.performer_count_all,
      subGroupCountAll: g.sub_group_count_all,
      subGroups: <GroupRelation>[
        for (final Fragment$GroupDetail$sub_groups c in g.sub_groups)
          GroupRelation(
              description: c.description, group: _groupRef(c.group, media)),
      ],
      customFields: _map(g.custom_fields),
    );

// ---------------------------------------------------------------- saved filters

/// Maps one raw `SavedFilterFields` object. Read from the raw map (not the
/// generated enum) so a mode this client does not know is kept verbatim.
SavedFilterRecord mapSavedFilter(Map<String, dynamic> json) {
  // Typed parse validates the shape (required fields, types).
  Fragment$SavedFilterFields.fromJson(json);
  final Object? ff = json['find_filter'];
  final Object? of = json['object_filter'];
  final Object? ui = json['ui_options'];
  return SavedFilterRecord(
    id: json['id'] as String,
    mode: json['mode'] as String,
    name: json['name'] as String,
    findFilter: ff is Map
        ? SavedFindFilterRecord(
            q: ff['q'] as String?,
            page: ff['page'] as int?,
            perPage: ff['per_page'] as int?,
            sort: ff['sort'] as String?,
            direction: ff['direction'] as String?,
          )
        : null,
    objectFilter: of is Map ? Map<String, dynamic>.from(of) : null,
    uiOptions: ui is Map ? Map<String, dynamic>.from(ui) : null,
  );
}
