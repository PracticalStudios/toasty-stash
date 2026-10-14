/// The last Home "For you" page kept between starts (bandwidth review r1
/// #6, D145): a cold start paints it at once and keeps its order until an
/// explicit refresh. A [BrowseItem] as plain JSON, and back; an older entry
/// reads as no snapshot.
library;

import '../../../data/repos/entities/entity_repositories.dart'
    show EntityRef, PerformerRef;
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';

/// Cards kept (one Home page).
const int homeSnapshotCards = 24;

/// Bump when the JSON below changes shape: older snapshots are ignored.
const int homeSnapshotVersion = 1;

Map<String, Object?> homeSnapshotJson(List<BrowseItem> items) =>
    <String, Object?>{
      'v': homeSnapshotVersion,
      'items': <Object?>[
        for (final BrowseItem i in items.take(homeSnapshotCards)) _itemJson(i),
      ],
    };

/// The cards of [json], or null when it is not a current snapshot.
List<BrowseItem>? homeSnapshotItems(Object? json) {
  try {
    if (json is! Map || json['v'] != homeSnapshotVersion) return null;
    final Object? list = json['items'];
    if (list is! List) return null;
    final List<BrowseItem> out = <BrowseItem>[
      for (final Object? e in list) _item(e as Map<Object?, Object?>),
    ];
    return out.isEmpty ? null : out;
  } on Object {
    return null;
  }
}

Map<String, Object?> _itemJson(BrowseItem i) => <String, Object?>{
  'id': i.id,
  'kind': i.kind.segment,
  'title': i.title,
  'subtitle': i.subtitle,
  'imageUrl': i.imageUrl,
  'coverWidth': i.coverWidth,
  'coverHeight': i.coverHeight,
  'rating100': i.rating100,
  'studioName': i.studioName,
  'studioImageUrl': i.studioImageUrl,
  'shortSide': i.shortSide,
  'durationSeconds': i.durationSeconds,
  'resumeSeconds': i.resumeSeconds,
  'startSeconds': i.startSeconds,
  'date': i.date,
  'favorite': i.favorite,
  'organized': i.organized,
  'interactive': i.interactive,
  'oCounter': i.oCounter,
  'tagCount': i.tagCount,
  'markerCount': i.markerCount,
  'performerCount': i.performerCount,
  'galleryCount': i.galleryCount,
  'groupCount': i.groupCount,
  'imageCount': i.imageCount,
  'sceneCount': i.sceneCount,
  'playCount': i.playCount,
  'fileSizeBytes': i.fileSizeBytes,
  'performers': <Object?>[
    for (final PerformerRef p in i.performers)
      <String, Object?>{
        'id': p.id,
        'name': p.name,
        'disambiguation': p.disambiguation,
        'gender': p.gender,
        'favorite': p.favorite,
        'imageUrl': p.imageUrl,
      },
  ],
  'studioId': i.studioId,
  'tags': <Object?>[for (final EntityRef t in i.tags) _refJson(t)],
  'createdAt': i.createdAt?.toIso8601String(),
  'updatedAt': i.updatedAt?.toIso8601String(),
  'lastPlayedAt': i.lastPlayedAt?.toIso8601String(),
  'previewVideoUrl': i.previewVideoUrl,
  'sceneId': i.sceneId,
  'spriteVttUrl': i.spriteVttUrl,
  'gallery': i.gallery == null ? null : _refJson(i.gallery!),
};

Map<String, Object?> _refJson(EntityRef r) => <String, Object?>{
  'id': r.id,
  'name': r.name,
  'imageUrl': r.imageUrl,
};

EntityRef _ref(Object? o) {
  final Map<Object?, Object?> m = o! as Map<Object?, Object?>;
  return EntityRef(
    id: m['id']! as String,
    name: m['name']! as String,
    imageUrl: m['imageUrl'] as String?,
  );
}

DateTime? _time(Object? s) => s is String ? DateTime.tryParse(s) : null;

int _int(Object? o) => (o as num?)?.toInt() ?? 0;

double? _double(Object? o) => (o as num?)?.toDouble();

BrowseItem _item(Map<Object?, Object?> m) {
  final String kind = m['kind']! as String;
  return BrowseItem(
    id: m['id']! as String,
    kind: BrowseKind.values.firstWhere((BrowseKind k) => k.segment == kind),
    title: m['title']! as String,
    subtitle: m['subtitle'] as String?,
    imageUrl: m['imageUrl'] as String?,
    coverWidth: (m['coverWidth'] as num?)?.toInt(),
    coverHeight: (m['coverHeight'] as num?)?.toInt(),
    rating100: (m['rating100'] as num?)?.toInt(),
    studioName: m['studioName'] as String?,
    studioImageUrl: m['studioImageUrl'] as String?,
    shortSide: (m['shortSide'] as num?)?.toInt(),
    durationSeconds: _double(m['durationSeconds']),
    resumeSeconds: _double(m['resumeSeconds']),
    startSeconds: _double(m['startSeconds']),
    date: m['date'] as String?,
    favorite: m['favorite'] == true,
    organized: m['organized'] == true,
    interactive: m['interactive'] == true,
    oCounter: _int(m['oCounter']),
    tagCount: _int(m['tagCount']),
    markerCount: _int(m['markerCount']),
    performerCount: _int(m['performerCount']),
    galleryCount: _int(m['galleryCount']),
    groupCount: _int(m['groupCount']),
    imageCount: _int(m['imageCount']),
    sceneCount: _int(m['sceneCount']),
    playCount: _int(m['playCount']),
    fileSizeBytes: (m['fileSizeBytes'] as num?)?.toInt(),
    performers: <PerformerRef>[
      for (final Object? p
          in (m['performers'] as List<Object?>? ?? <Object?>[]))
        PerformerRef(
          id: (p! as Map<Object?, Object?>)['id']! as String,
          name: (p as Map<Object?, Object?>)['name']! as String,
          disambiguation: p['disambiguation'] as String?,
          gender: p['gender'] as String?,
          favorite: p['favorite'] == true,
          imageUrl: p['imageUrl'] as String?,
        ),
    ],
    studioId: m['studioId'] as String?,
    tags: <EntityRef>[
      for (final Object? t in (m['tags'] as List<Object?>? ?? <Object?>[]))
        _ref(t),
    ],
    createdAt: _time(m['createdAt']),
    updatedAt: _time(m['updatedAt']),
    lastPlayedAt: _time(m['lastPlayedAt']),
    previewVideoUrl: m['previewVideoUrl'] as String?,
    sceneId: m['sceneId'] as String?,
    spriteVttUrl: m['spriteVttUrl'] as String?,
    gallery: m['gallery'] == null ? null : _ref(m['gallery']),
  );
}
