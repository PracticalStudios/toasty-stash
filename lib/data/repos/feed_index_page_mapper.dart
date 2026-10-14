/// For you index pages mapped off the UI isolate (first-load fix).
///
/// A build page of 100 scenes is ≈ 60 KB of JSON. Its decode already ran
/// in a short-lived isolate (`decodeStashResponse`), but the decoded maps
/// came back to the UI isolate, where the generated `fromJson` and the
/// `FeedServerScene` mapping ran (≈ 0.5 ms of a page's ≈ 2 ms there on a
/// development PC, several times that on a TV) and the maps themselves
/// were garbage for the UI isolate's collector. These mappers run in the
/// decode isolate instead: only the finished `FeedServerScene` /
/// `FeedServerGallery` list comes back (moved by `Isolate.exit`).
///
/// **Same result or none.** A mapper reads exactly what the generated
/// parser reads, with the same casts (`timeFromJson` for timestamps), and
/// returns null on ANY difference (a missing or mistyped field, an
/// `errors` list, a schema-compat answer with pruned fields). Null means
/// "not mapped here": the decoded answer then goes through graphql and the
/// generated parser exactly as before, so failures and compat fills keep
/// their old path. O(page) time and memory; runs on any isolate.
library;

import '../graphql/scalars.dart' show timeFromJson;
import '../models/feed_index_records.dart';

/// A mapped page and the stand-in `data` that travels through graphql in
/// place of the full answer (an empty list of the same shape).
typedef FeedMappedPage = ({Map<String, dynamic> stub, Object page});

/// Operation name → mapper of a decoded answer body.
const Map<String, FeedMappedPage? Function(Map<String, dynamic> body)>
feedIndexPageMappers = <String, FeedMappedPage? Function(Map<String, dynamic>)>{
  'FeedIndexScenes': mapFeedIndexScenesBody,
  'FeedIndexGalleries': mapFeedIndexGalleriesBody,
};

class _Mismatch implements Exception {
  const _Mismatch();
}

T _as<T>(Object? v) => v is T ? v : throw const _Mismatch();

Map<String, dynamic> _map(Object? v) => _as<Map<String, dynamic>>(v);

List<dynamic> _list(Object? v) => _as<List<dynamic>>(v);

/// A `{ id }` object (tags, performers, markers) as the generated parser
/// reads it: `id` and `__typename` strings.
String _idOf(Object? v) {
  final Map<String, dynamic> m = _map(v);
  _as<String>(m['__typename']);
  return _as<String>(m['id']);
}

/// `{ id name }` (a studio), or null.
FeedServerRef? _studio(Object? v) {
  if (v == null) return null;
  final Map<String, dynamic> m = _map(v);
  _as<String>(m['__typename']);
  return FeedServerRef(_as<String>(m['id']), _as<String>(m['name']));
}

DateTime _time(Object? v) {
  try {
    return timeFromJson(v);
  } on Object {
    throw const _Mismatch();
  }
}

/// The list at `body.data.<find>.<list>`, after the same checks the
/// generated root parsers make; throws [_Mismatch] otherwise.
List<dynamic> _items(Map<String, dynamic> body, String find, String list) {
  final Object? errors = body['errors'];
  if (errors is List && errors.isNotEmpty) throw const _Mismatch();
  final Map<String, dynamic> data = _map(body['data']);
  _as<String>(data['__typename']);
  final Map<String, dynamic> found = _map(data[find]);
  _as<String>(found['__typename']);
  return _list(found[list]);
}

/// Key set on every stand-in `data` map: a stand-in that reaches a
/// repository without its page is an error, never an empty page (which
/// would end a build walk early).
const String feedMappedPageMarker = '__champMappedPage';

Map<String, dynamic> _stub(String find, String list, String type) =>
    <String, dynamic>{
      '__typename': 'Query',
      feedMappedPageMarker: true,
      find: <String, dynamic>{'__typename': type, list: <dynamic>[]},
    };

/// `FeedIndexScenes` → `List<FeedServerScene>`, as `FeedRepository` maps
/// the generated `Query$FeedIndexScenes`; null when anything differs.
FeedMappedPage? mapFeedIndexScenesBody(Map<String, dynamic> body) {
  try {
    final List<FeedServerScene> out = <FeedServerScene>[
      for (final Object? e in _items(body, 'findScenes', 'scenes'))
        _scene(_map(e)),
    ];
    return (
      stub: _stub('findScenes', 'scenes', 'FindScenesResultType'),
      page: out,
    );
  } on _Mismatch {
    return null;
  }
}

FeedServerScene _scene(Map<String, dynamic> s) {
  _as<String>(s['__typename']);
  final Object? lastPlayed = s['last_played_at'];
  final List<String> tags = <String>[
    for (final Object? t in _list(s['tags'])) _idOf(t),
  ];
  final List<String> performers = <String>[
    for (final Object? p in _list(s['performers'])) _idOf(p),
  ];
  final List<dynamic> markers = _list(s['scene_markers']);
  for (final Object? m in markers) {
    _idOf(m);
  }
  double? duration;
  String? path;
  bool first = true;
  for (final Object? f in _list(s['files'])) {
    final Map<String, dynamic> file = _map(f);
    _as<String>(file['__typename']);
    final double d = _as<num>(file['duration']).toDouble();
    final String p = _as<String>(file['path']);
    if (first) {
      duration = d;
      path = p;
      first = false;
    }
  }
  return FeedServerScene(
    updatedAtOffset: stashTimeOffset(s['updated_at']),
    id: _as<String>(s['id']),
    title: _as<String?>(s['title']),
    rating100: _as<int?>(s['rating100']),
    playCount: _as<int?>(s['play_count']),
    lastPlayedAt: lastPlayed == null ? null : _time(lastPlayed),
    createdAt: _time(s['created_at']),
    updatedAt: _time(s['updated_at']),
    organized: _as<bool>(s['organized']),
    studio: _studio(s['studio']),
    tags: <FeedServerRef>[for (final String id in tags) FeedServerRef(id, '')],
    performers: <FeedServerRef>[
      for (final String id in performers) FeedServerRef(id, ''),
    ],
    markerCount: markers.length,
    firstFileDuration: duration,
    firstFilePath: path,
  );
}

/// `FeedIndexGalleries` → `List<FeedServerGallery>`, as `FeedRepository`
/// maps the generated `Query$FeedIndexGalleries`; null when anything
/// differs.
FeedMappedPage? mapFeedIndexGalleriesBody(Map<String, dynamic> body) {
  try {
    final List<FeedServerGallery> out = <FeedServerGallery>[
      for (final Object? e in _items(body, 'findGalleries', 'galleries'))
        _gallery(_map(e)),
    ];
    return (
      stub: _stub('findGalleries', 'galleries', 'FindGalleriesResultType'),
      page: out,
    );
  } on _Mismatch {
    return null;
  }
}

FeedServerGallery _gallery(Map<String, dynamic> g) {
  _as<String>(g['__typename']);
  final Object? folder = g['folder'];
  String? folderPath;
  if (folder != null) {
    final Map<String, dynamic> f = _map(folder);
    _as<String>(f['__typename']);
    folderPath = _as<String>(f['path']);
  }
  return FeedServerGallery(
    updatedAtOffset: stashTimeOffset(g['updated_at']),
    id: _as<String>(g['id']),
    title: _as<String?>(g['title']),
    rating100: _as<int?>(g['rating100']),
    imageCount: _as<int>(g['image_count']),
    createdAt: _time(g['created_at']),
    updatedAt: _time(g['updated_at']),
    organized: _as<bool>(g['organized']),
    studio: _studio(g['studio']),
    tags: <FeedServerRef>[
      for (final Object? t in _list(g['tags'])) FeedServerRef(_idOf(t), ''),
    ],
    performers: <FeedServerRef>[
      for (final Object? p in _list(g['performers']))
        FeedServerRef(_idOf(p), ''),
    ],
    folderPath: folderPath,
  );
}
