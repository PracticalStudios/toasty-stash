/// Feed cards and controls: a card is the engine's post plus, once
/// loaded, its display data (scene or gallery card); the controls are the
/// mode, sort, search and filters that decide what the stream shows
/// (FEED-PORT-SPEC §13, §14 display mapping).
library;

import 'dart:convert' show jsonEncode;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show immutable;

import '../../../data/models/entities/entity_common.dart';
import '../../../data/models/entities/gallery.dart';
import '../../../data/models/entities/scene.dart';
import '../../browse/domain/filter_entity.dart';
import '../../browse/domain/object_filter.dart';
import '../engine/feed_engine.dart';

/// One card of the stream. Cards painted from a saved first page carry no
/// display data until hydration replaces them ([hydrated] false).
@immutable
class FeedItem {
  const FeedItem({required this.post, this.scene, this.gallery});

  /// A loaded scene card.
  factory FeedItem.scene(SceneCard s) =>
      FeedItem(post: feedPostOfScene(s), scene: s);

  /// A loaded gallery card.
  factory FeedItem.gallery(GalleryCard g) =>
      FeedItem(post: feedPostOfGallery(g), gallery: g);

  /// A card from a saved (light) page.
  factory FeedItem.light(FeedPost p) => FeedItem(post: p);

  final FeedPost post;
  final SceneCard? scene;
  final GalleryCard? gallery;

  String get key => post.key;
  String get id => post.id;
  FeedItemType get type => post.type;
  bool get isScene => post.type == FeedItemType.scene;
  bool get hydrated => scene != null || gallery != null;
}

String _iso(DateTime t) => t.toUtc().toIso8601String();

String _withoutExtension(String name) {
  final int dot = name.lastIndexOf('.');
  return dot > 0 ? name.substring(0, dot) : name;
}

NamedRef? _ref(EntityRef? r) => r == null ? null : NamedRef(r.id, r.name);

/// Scene display mapping (`AO:src/features/algorithm/candidates.ts:19-72`):
/// title, else the first file's name without its extension, else
/// "Scene {id}"; aspect `max(w/h, 0.8)` when both are known; duration of
/// the first file.
FeedPost feedPostOfScene(SceneCard s) {
  final MediaFileInfo? f = s.primaryFile;
  final String? title = s.title;
  final String name = title != null && title.isNotEmpty
      ? title
      : (f != null && f.basename.isNotEmpty
            ? _withoutExtension(f.basename)
            : 'Scene ${s.id}');
  return FeedPost(
    type: FeedItemType.scene,
    id: s.id,
    title: name,
    studio: _ref(s.studio),
    performers: <NamedRef>[
      for (final PerformerRef p in s.performers) NamedRef(p.id, p.name),
    ],
    tags: <NamedRef>[for (final EntityRef t in s.tags) NamedRef(t.id, t.name)],
    createdAt: _iso(s.createdAt),
    playCount: s.playCount,
    lastPlayedAt: s.lastPlayedAt == null ? null : _iso(s.lastPlayedAt!),
    duration: s.durationSeconds,
    rating100: s.rating100,
    aspectRatio: f != null && f.width > 0 && f.height > 0
        ? math.max(f.width / f.height, 0.8)
        : null,
    screenshotUrl: s.paths.screenshot,
    previewUrl: s.paths.preview,
  );
}

/// Gallery display mapping: title, else the folder's last segment, else
/// "Gallery {id}".
FeedPost feedPostOfGallery(GalleryCard g) {
  final String? title = g.title;
  final String folder = g.folderPath ?? '';
  final String last = folder.isEmpty
      ? ''
      : folder
                .split(RegExp(r'[/\\]'))
                .where((String s) => s.isNotEmpty)
                .lastOrNull ??
            '';
  return FeedPost(
    type: FeedItemType.gallery,
    id: g.id,
    title: title != null && title.isNotEmpty
        ? title
        : (last.isNotEmpty ? last : 'Gallery ${g.id}'),
    studio: _ref(g.studio),
    performers: <NamedRef>[
      for (final PerformerRef p in g.performers) NamedRef(p.id, p.name),
    ],
    tags: <NamedRef>[for (final EntityRef t in g.tags) NamedRef(t.id, t.name)],
    createdAt: _iso(g.createdAt),
    rating100: g.rating100,
    imageCount: g.imageCount,
    coverUrl: g.coverUrl,
    previewUrl: g.previewUrl,
  );
}

/// Sort choices of the Feed toolbar (`AO:src/features/feed/FeedToolbar.tsx:
/// 92-97`): "For You" is the ranked feed.
enum FeedSort {
  smart('smart'),
  recentlyAdded('created_at'),
  recentlyUpdated('updated_at'),
  mostViewed('play_count'),
  title('title'),
  random('random');

  const FeedSort(this.value);

  /// Stored `settings.sortValue`.
  final String value;

  static FeedSort parse(String? v) => FeedSort.values.firstWhere(
    (FeedSort s) => s.value == v,
    orElse: () => FeedSort.smart,
  );

  bool get ranked => this == FeedSort.smart;
}

/// What the stream shows besides the saved settings: the text search and
/// the scene / gallery filters (kept for the app run, like the add-on's
/// module memory, DIVERGENCES D47).
///
/// D255: a picked saved filter's search text is kept per type
/// ([sceneChip], [galleryChip]; the Filter window strip's search chip).
/// It is that type's search in every request, in place of [search]
/// (Stash takes one search text per request), and never reaches the
/// other type.
@immutable
class FeedFilters {
  FeedFilters({
    this.search = '',
    ObjectFilter? scenes,
    ObjectFilter? galleries,
    String? sceneChip,
    String? galleryChip,
  }) : scenes = scenes ?? ObjectFilter(FilterEntity.scene),
       galleries = galleries ?? ObjectFilter(FilterEntity.gallery),
       sceneChip = _chip(sceneChip),
       galleryChip = _chip(galleryChip);

  final String search;
  final ObjectFilter scenes;
  final ObjectFilter galleries;

  /// The Scenes search chip's text (trimmed), or null when there is none.
  final String? sceneChip;

  /// The Galleries search chip's text (trimmed), or null when there is none.
  final String? galleryChip;

  static String? _chip(String? t) {
    final String v = t?.trim() ?? '';
    return v.isEmpty ? null : v;
  }

  bool get hasFilters => !scenes.isEmpty || !galleries.isEmpty;

  /// Count of applied criteria (toolbar badge).
  int get criteriaCount => scenes.criteria.length + galleries.criteria.length;

  /// Server scene filter input, or null.
  Map<String, dynamic>? get sceneInput {
    if (scenes.isEmpty) return null;
    final Map<String, dynamic> m = scenes.toGraphQL().input;
    return m.isEmpty ? null : m;
  }

  /// Server gallery filter input, or null.
  Map<String, dynamic>? get galleryInput {
    if (galleries.isEmpty) return null;
    final Map<String, dynamic> m = galleries.toGraphQL().input;
    return m.isEmpty ? null : m;
  }

  /// The typed search (the shared box), or null.
  String? get trimmedSearch => search.trim().isEmpty ? null : search.trim();

  /// The search sent with scene requests: the chip, else the typed text.
  String? get sceneQuery => sceneChip ?? trimmedSearch;

  /// The search sent with gallery requests: the chip, else the typed text.
  String? get galleryQuery => galleryChip ?? trimmedSearch;

  /// The search chip of one type ([scenesType] true for Scenes).
  String? chipOf({required bool scenesType}) =>
      scenesType ? sceneChip : galleryChip;

  /// Whether any search (typed or a chip) narrows the stream.
  bool get hasSearch =>
      trimmedSearch != null || sceneChip != null || galleryChip != null;

  /// Searches in effect, for the toolbar badge: the typed text and each
  /// chip count one each.
  int get searchCount =>
      (trimmedSearch == null ? 0 : 1) +
      (sceneChip == null ? 0 : 1) +
      (galleryChip == null ? 0 : 1);

  /// The search part of the cache signature and the pool key: the typed
  /// text alone while there is no chip (keys as before), else all three.
  String? get searchKey => sceneChip == null && galleryChip == null
      ? trimmedSearch
      : jsonEncode(<String?>[trimmedSearch, sceneChip, galleryChip]);

  /// A copy with the fields given changed; the search chips are kept.
  FeedFilters copyWith({
    String? search,
    ObjectFilter? scenes,
    ObjectFilter? galleries,
  }) => FeedFilters(
    search: search ?? this.search,
    scenes: scenes ?? this.scenes,
    galleries: galleries ?? this.galleries,
    sceneChip: sceneChip,
    galleryChip: galleryChip,
  );

  /// A copy with one type's search chip set to [text] (null or blank
  /// removes it).
  FeedFilters withChip({required bool scenesType, String? text}) => FeedFilters(
    search: search,
    scenes: scenes,
    galleries: galleries,
    sceneChip: scenesType ? text : sceneChip,
    galleryChip: scenesType ? galleryChip : text,
  );

  /// A copy without the search chips of the types named.
  FeedFilters withoutChips({bool ofScenes = true, bool ofGalleries = true}) =>
      FeedFilters(
        search: search,
        scenes: scenes,
        galleries: galleries,
        sceneChip: ofScenes ? null : sceneChip,
        galleryChip: ofGalleries ? null : galleryChip,
      );

  @override
  bool operator ==(Object other) =>
      other is FeedFilters &&
      other.search == search &&
      other.sceneChip == sceneChip &&
      other.galleryChip == galleryChip &&
      _json(other.scenes) == _json(scenes) &&
      _json(other.galleries) == _json(galleries);

  @override
  int get hashCode => Object.hash(
    search,
    sceneChip,
    galleryChip,
    _json(scenes),
    _json(galleries),
  );

  static String _json(ObjectFilter f) => f.toSavedJson().toString();
}

/// Galleries with no images show nothing (`GalleryCard.tsx:740`).
bool feedShowsItem(FeedItem item) =>
    item.isScene || (item.post.imageCount ?? item.gallery?.imageCount ?? 1) > 0;
