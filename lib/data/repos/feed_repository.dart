import 'package:gql/ast.dart';
import 'package:gql/language.dart' show parseString;
import 'package:graphql_flutter/graphql_flutter.dart';

import '../../core/logging.dart';
import '../../core/result.dart';
import '../graphql/__generated/operations/entities/galleries.graphql.dart';
import '../graphql/__generated/operations/entities/images.graphql.dart';
import '../graphql/__generated/operations/feed.graphql.dart';
import '../media/media_url.dart';
import '../models/entities/gallery.dart';
import '../models/entities/image.dart';
import '../models/feed_index_records.dart';
import 'entities/entity_mappers.dart';
import '../graphql/stash_client.dart' show stashMappedPage;
import 'entities/entity_repository.dart' show runRawOperation;

export '../models/feed_index_records.dart';

/// Server reads of the Feed (P4.3, FEED-PORT-SPEC §3-§5, §14): the index
/// build (keyset pages by id), the incremental update (pages of items
/// changed after the cursor), the deep verify's id sweeps, the absence
/// check before a prune, and gallery cards by id for display.
///
/// Generated GraphQL types stay in this file. Every read is one request;
/// callers run it through the session (`ServerSession.run`) so late
/// answers from a closed session are dropped.
class FeedRepository {
  FeedRepository(this._client, this._media, {this.log});

  final GraphQLClient _client;
  final MediaUrlResolver _media;

  /// Session logger (E21).
  final RedactingLogger? log;

  /// The index's own reads (build, update, verify, prune checks): never
  /// counted as foreground traffic, so the build can wait for the screens'
  /// reads without waiting for itself (first-load fix).
  static const Set<String> backgroundOperations = <String>{
    'FeedIndexScenes',
    'FeedIndexGalleries',
    'FeedTagNames',
    'FeedPerformerNames',
    'FeedMaxUpdated',
    'FeedSceneIds',
    'FeedGalleryIds',
    'FeedScenePlays',
  };

  /// Server message for an unknown scene / gallery id; group 1 is the id
  /// (`AO:src/features/algorithm/candidates.ts:308-364`).
  static final RegExp notFound = RegExp(
    r'\b(scene|gallery) with id (\S+) not found',
    caseSensitive: false,
  );

  static Map<String, dynamic> _keyset(int lastId, int perPage) =>
      <String, dynamic>{
        'filter': <String, dynamic>{
          'per_page': perPage,
          'sort': 'id',
          'direction': 'ASC',
        },
        '_f': <String, dynamic>{
          'id': <String, dynamic>{'value': lastId, 'modifier': 'GREATER_THAN'},
        },
      };

  static Map<String, dynamic> _pageOf(int page, int perPage) =>
      <String, dynamic>{
        'filter': <String, dynamic>{
          'per_page': perPage,
          'page': page,
          'sort': 'id',
          'direction': 'ASC',
        },
      };

  static Map<String, dynamic> _changed(String cursor, int page, int perPage) =>
      <String, dynamic>{
        'filter': <String, dynamic>{
          'per_page': perPage,
          'page': page,
          'sort': 'updated_at',
          'direction': 'ASC',
        },
        '_f': <String, dynamic>{
          'updated_at': <String, dynamic>{
            'value': cursor,
            'modifier': 'GREATER_THAN',
          },
        },
      };

  /// The UTC offset in the raw `updated_at` text of item [i] of
  /// `d[find][list]` (R81: the generated parser keeps only the instant);
  /// null when missing.
  static Duration? _offsetAt(
    Map<String, dynamic> d,
    String find,
    String list,
    int i,
  ) {
    final Object? items = (d[find] as Map<String, dynamic>?)?[list];
    if (items is! List || i >= items.length) return null;
    final Object? item = items[i];
    return item is Map ? stashTimeOffset(item['updated_at']) : null;
  }

  static Map<String, dynamic> _named(Map<String, dynamic> v, String filter) =>
      <String, dynamic>{
        for (final MapEntry<String, dynamic> e in v.entries)
          e.key == '_f' ? filter : e.key: e.value,
      };

  // ------------------------------------------------------------ scenes

  /// Scenes with id > [lastId], by id ascending, [perPage] at most
  /// (build keyset page, `AO:feed-backend.py:1211-1232`).
  Future<Result<List<FeedServerScene>>> scenesAfterId(
    int lastId,
    int perPage,
  ) => _scenes(_named(_keyset(lastId, perPage), 'scene_filter'));

  /// Page [page] (1-based) of scenes changed after [cursor], oldest change
  /// first (incremental, `AO:feed-backend.py:300-335`).
  Future<Result<List<FeedServerScene>>> scenesChangedAfter(
    String cursor,
    int page,
    int perPage,
  ) => _scenes(_named(_changed(cursor, page, perPage), 'scene_filter'));

  /// Scenes by id with the index fields (deep verify backfill).
  Future<Result<List<FeedServerScene>>> scenesByIds(List<String> ids) =>
      _scenes(<String, dynamic>{
        'filter': <String, dynamic>{'per_page': ids.length},
        'ids': ids,
      });

  Future<Result<List<FeedServerScene>>> _scenes(Map<String, dynamic> vars) =>
      runRawOperation(
        client: _client,
        log: log,
        document: documentNodeQueryFeedIndexScenes,
        operationName: 'FeedIndexScenes',
        variables: vars,
        // First-load fix: a large page was mapped in the decode isolate.
        map: (Map<String, dynamic> d) => switch (stashMappedPage(d)) {
          final List<FeedServerScene> page => page,
          final Object _ => throw StateError(
            'Mapped index page is not a scene list',
          ),
          null => _scenesOf(d),
        },
      );

  static List<FeedServerScene> _scenesOf(
    Map<String, dynamic> d,
  ) => <FeedServerScene>[
    for (final (int i, Query$FeedIndexScenes$findScenes$scenes s)
        in Query$FeedIndexScenes.fromJson(d).findScenes.scenes.indexed)
      FeedServerScene(
        updatedAtOffset: _offsetAt(d, 'findScenes', 'scenes', i),
        id: s.id,
        title: s.title,
        rating100: s.rating100,
        playCount: s.play_count,
        lastPlayedAt: s.last_played_at,
        createdAt: s.created_at,
        updatedAt: s.updated_at,
        organized: s.organized,
        studio: s.studio == null
            ? null
            : FeedServerRef(s.studio!.id, s.studio!.name),
        tags: <FeedServerRef>[
          for (final Query$FeedIndexScenes$findScenes$scenes$tags t in s.tags)
            FeedServerRef(t.id, ''),
        ],
        performers: <FeedServerRef>[
          for (final Query$FeedIndexScenes$findScenes$scenes$performers p
              in s.performers)
            FeedServerRef(p.id, ''),
        ],
        markerCount: s.scene_markers.length,
        firstFileDuration: s.files.isEmpty ? null : s.files.first.duration,
        firstFilePath: s.files.isEmpty ? null : s.files.first.path,
      ),
  ];

  // ------------------------------------------------------------- plays

  static const Map<String, dynamic> _played = <String, dynamic>{
    'value': 0,
    'modifier': 'GREATER_THAN',
  };

  /// Play data of the played scenes with id > [lastId], by id ascending
  /// (D231: the one-time catch-up of an index built before the play sync).
  Future<Result<List<FeedServerPlay>>> scenePlaysAfterId(
    int lastId,
    int perPage,
  ) async {
    final Map<String, dynamic> v = _keyset(lastId, perPage);
    final Result<FeedServerPlayPage> r = await _plays(<String, dynamic>{
      'filter': v['filter'],
      'scene_filter': <String, dynamic>{
        ...v['_f'] as Map<String, dynamic>,
        'play_count': _played,
      },
    });
    // The catch-up walks by id and does not use the total.
    return r.map((FeedServerPlayPage p) => p.plays);
  }

  /// Page [page] (1-based) of the played scenes' play data, last played
  /// first, with the total of played scenes (D231: the routine play sync
  /// reads from the top down to its mark). The same sort and filter as For
  /// you's own history read.
  Future<Result<FeedServerPlayPage>> recentScenePlayPage(
    int page,
    int perPage,
  ) => _plays(<String, dynamic>{
    'filter': <String, dynamic>{
      'per_page': perPage,
      'page': page,
      'sort': 'last_played_at',
      'direction': 'DESC',
    },
    'scene_filter': <String, dynamic>{'play_count': _played},
  });

  /// [recentScenePlayPage]'s rows without the total (the call the play
  /// data tests use).
  Future<Result<List<FeedServerPlay>>> recentScenePlays(
    int page,
    int perPage,
  ) async {
    final Result<FeedServerPlayPage> r = await recentScenePlayPage(
      page,
      perPage,
    );
    return r.map((FeedServerPlayPage p) => p.plays);
  }

  /// Three scalar fields per scene and the total; no generated type (the
  /// selection is a subset of `FeedIndexScenes`, read from the raw answer).
  static final DocumentNode _playsDocument = parseString(
    'query FeedScenePlays(\$filter: FindFilterType, '
    '\$scene_filter: SceneFilterType) { '
    'findScenes(filter: \$filter, scene_filter: \$scene_filter) '
    '{ count scenes { id play_count last_played_at } } }',
  );

  Future<Result<FeedServerPlayPage>> _plays(Map<String, dynamic> vars) =>
      runRawOperation<FeedServerPlayPage>(
        client: _client,
        log: log,
        document: _playsDocument,
        operationName: 'FeedScenePlays',
        variables: vars,
        map: (Map<String, dynamic> d) {
          final Map<String, dynamic>? found =
              d['findScenes'] as Map<String, dynamic>?;
          return (
            plays: <FeedServerPlay>[
              for (final Object? s
                  in (found?['scenes'] as List<Object?>? ?? const <Object?>[]))
                if (s is Map<String, dynamic>)
                  FeedServerPlay(
                    id: '${s['id']}',
                    playCount: (s['play_count'] as num?)?.toInt() ?? 0,
                    lastPlayedAt: switch (s['last_played_at']) {
                      final String t => DateTime.tryParse(t),
                      _ => null,
                    },
                  ),
            ],
            count: (found?['count'] as num?)?.toInt(),
          );
        },
      );

  // --------------------------------------------------------- galleries

  /// Galleries with id > [lastId], by id ascending.
  Future<Result<List<FeedServerGallery>>> galleriesAfterId(
    int lastId,
    int perPage,
  ) => _galleries(_named(_keyset(lastId, perPage), 'gallery_filter'));

  /// Page [page] (1-based) of galleries changed after [cursor].
  Future<Result<List<FeedServerGallery>>> galleriesChangedAfter(
    String cursor,
    int page,
    int perPage,
  ) => _galleries(_named(_changed(cursor, page, perPage), 'gallery_filter'));

  /// Galleries by id with the index fields (deep verify backfill).
  Future<Result<List<FeedServerGallery>>> galleriesByIds(List<String> ids) =>
      _galleries(<String, dynamic>{
        'filter': <String, dynamic>{'per_page': ids.length},
        'ids': ids,
      });

  Future<Result<List<FeedServerGallery>>> _galleries(
    Map<String, dynamic> vars,
  ) => runRawOperation(
    client: _client,
    log: log,
    document: documentNodeQueryFeedIndexGalleries,
    operationName: 'FeedIndexGalleries',
    variables: vars,
    map: (Map<String, dynamic> d) => switch (stashMappedPage(d)) {
      final List<FeedServerGallery> page => page,
      final Object _ => throw StateError(
        'Mapped index page is not a gallery list',
      ),
      null => _galleriesOf(d),
    },
  );

  static List<FeedServerGallery> _galleriesOf(
    Map<String, dynamic> d,
  ) => <FeedServerGallery>[
    for (final (int i, Query$FeedIndexGalleries$findGalleries$galleries g)
        in Query$FeedIndexGalleries.fromJson(d).findGalleries.galleries.indexed)
      FeedServerGallery(
        updatedAtOffset: _offsetAt(d, 'findGalleries', 'galleries', i),
        id: g.id,
        title: g.title,
        rating100: g.rating100,
        imageCount: g.image_count,
        createdAt: g.created_at,
        updatedAt: g.updated_at,
        organized: g.organized,
        studio: g.studio == null
            ? null
            : FeedServerRef(g.studio!.id, g.studio!.name),
        tags: <FeedServerRef>[
          for (final Query$FeedIndexGalleries$findGalleries$galleries$tags t
              in g.tags)
            FeedServerRef(t.id, ''),
        ],
        performers: <FeedServerRef>[
          for (final Query$FeedIndexGalleries$findGalleries$galleries$performers
              p
              in g.performers)
            FeedServerRef(p.id, ''),
        ],
        folderPath: g.folder?.path,
      ),
  ];

  // ------------------------------------------------------------- names

  /// The index rows carry tag and performer ids only; these sweeps give
  /// their names (`{ id name }`: ~40 B each). Page [page] (1-based) of all
  /// tags, by id (a tag filter has no id criterion to key on).
  Future<Result<List<FeedServerRef>>> tagNames(int page, int perPage) =>
      _tagNames(_pageOf(page, perPage));

  /// Page [page] (1-based) of tags changed after [cursor].
  Future<Result<List<FeedServerRef>>> tagsChangedAfter(
    String cursor,
    int page,
    int perPage,
  ) => _tagNames(_named(_changed(cursor, page, perPage), 'tag_filter'));

  Future<Result<List<FeedServerRef>>> _tagNames(Map<String, dynamic> vars) =>
      runRawOperation(
        client: _client,
        log: log,
        document: documentNodeQueryFeedTagNames,
        operationName: 'FeedTagNames',
        variables: vars,
        map: (Map<String, dynamic> d) => <FeedServerRef>[
          for (final Query$FeedTagNames$findTags$tags t
              in Query$FeedTagNames.fromJson(d).findTags.tags)
            FeedServerRef(t.id, t.name),
        ],
      );

  /// Page [page] (1-based) of all performers, by id.
  Future<Result<List<FeedServerRef>>> performerNames(int page, int perPage) =>
      _performerNames(_pageOf(page, perPage));

  /// Page [page] (1-based) of performers changed after [cursor].
  Future<Result<List<FeedServerRef>>> performersChangedAfter(
    String cursor,
    int page,
    int perPage,
  ) => _performerNames(
    _named(_changed(cursor, page, perPage), 'performer_filter'),
  );

  Future<Result<List<FeedServerRef>>> _performerNames(
    Map<String, dynamic> vars,
  ) => runRawOperation(
    client: _client,
    log: log,
    document: documentNodeQueryFeedPerformerNames,
    operationName: 'FeedPerformerNames',
    variables: vars,
    map: (Map<String, dynamic> d) => <FeedServerRef>[
      for (final Query$FeedPerformerNames$findPerformers$performers p
          in Query$FeedPerformerNames.fromJson(d).findPerformers.performers)
        FeedServerRef(p.id, p.name),
    ],
  );

  // -------------------------------------------------------------- misc

  /// Newest change of each kind (build cursor anchor).
  Future<Result<FeedServerMaxUpdated>> maxUpdated() => runRawOperation(
    client: _client,
    log: log,
    document: documentNodeQueryFeedMaxUpdated,
    operationName: 'FeedMaxUpdated',
    map: (Map<String, dynamic> d) {
      final Query$FeedMaxUpdated q = Query$FeedMaxUpdated.fromJson(d);
      return FeedServerMaxUpdated(
        scene: q.findScenes.scenes.firstOrNull?.updated_at,
        gallery: q.findGalleries.galleries.firstOrNull?.updated_at,
        sceneOffset: _offsetAt(d, 'findScenes', 'scenes', 0),
        galleryOffset: _offsetAt(d, 'findGalleries', 'galleries', 0),
      );
    },
  );

  /// Scene ids > [lastId], ascending (deep verify sweep).
  Future<Result<List<String>>> sceneIdsAfter(int lastId, int perPage) =>
      runRawOperation(
        client: _client,
        log: log,
        document: documentNodeQueryFeedSceneIds,
        operationName: 'FeedSceneIds',
        variables: _named(_keyset(lastId, perPage), 'scene_filter'),
        map: (Map<String, dynamic> d) => <String>[
          for (final Query$FeedSceneIds$findScenes$scenes s
              in Query$FeedSceneIds.fromJson(d).findScenes.scenes)
            s.id,
        ],
      );

  /// Gallery ids > [lastId], ascending (deep verify sweep).
  Future<Result<List<String>>> galleryIdsAfter(int lastId, int perPage) =>
      runRawOperation(
        client: _client,
        log: log,
        document: documentNodeQueryFeedGalleryIds,
        operationName: 'FeedGalleryIds',
        variables: _named(_keyset(lastId, perPage), 'gallery_filter'),
        map: (Map<String, dynamic> d) => <String>[
          for (final Query$FeedGalleryIds$findGalleries$galleries g
              in Query$FeedGalleryIds.fromJson(d).findGalleries.galleries)
            g.id,
        ],
      );

  /// Which of [ids] (scenes, or galleries when [galleries]) still exist.
  /// Stash rejects a whole id list when one id is unknown, naming it
  /// ("scene with id N not found"): that id is verified absent and the
  /// rest are asked again. Any other failure leaves the remaining ids
  /// unchecked (kept). O(m + 1) requests for m absent ids.
  Future<FeedIdCheck> checkIds(
    List<String> ids, {
    bool galleries = false,
  }) async {
    final List<String> left = <String>{...ids}.toList();
    final Set<String> absent = <String>{};
    while (left.isNotEmpty) {
      final Result<List<String>> r = await runRawOperation(
        client: _client,
        log: log,
        document: galleries
            ? documentNodeQueryFeedGalleryIds
            : documentNodeQueryFeedSceneIds,
        operationName: galleries ? 'FeedGalleryIds' : 'FeedSceneIds',
        variables: <String, dynamic>{
          'filter': <String, dynamic>{'per_page': left.length},
          'ids': left,
        },
        map: (Map<String, dynamic> d) => galleries
            ? <String>[
                for (final Query$FeedGalleryIds$findGalleries$galleries g
                    in Query$FeedGalleryIds.fromJson(d).findGalleries.galleries)
                  g.id,
              ]
            : <String>[
                for (final Query$FeedSceneIds$findScenes$scenes s
                    in Query$FeedSceneIds.fromJson(d).findScenes.scenes)
                  s.id,
              ],
      );
      switch (r) {
        case Ok<List<String>>(:final List<String> value):
          final Set<String> got = value.toSet();
          for (final String id in left) {
            if (!got.contains(id)) absent.add(id);
          }
          return FeedIdCheck(present: got, absent: absent);
        case Err<List<String>>(:final Failure failure):
          final String? gone = notFound.firstMatch(failure.message)?.group(2);
          if (gone != null && left.remove(gone)) {
            absent.add(gone);
            continue;
          }
          return FeedIdCheck(absent: absent);
      }
    }
    return FeedIdCheck(absent: absent);
  }

  /// Gallery cards for [ids] in one request (display data for ranked
  /// galleries). An unknown id is left out and the rest asked again; the
  /// left-out ids are returned in `missing` so the index can prune them
  /// (`AO:src/features/algorithm/candidates.ts:308-364`).
  Future<Result<({List<GalleryCard> cards, List<String> missing})>>
  galleryCardsByIds(List<String> ids) async {
    final List<String> left = <String>{...ids}.toList();
    final List<String> missing = <String>[];
    while (left.isNotEmpty) {
      final Result<List<GalleryCard>> r = await runRawOperation(
        client: _client,
        log: log,
        document: documentNodeQueryFeedGalleryCardsByIds,
        operationName: 'FeedGalleryCardsByIds',
        variables: Variables$Query$FeedGalleryCardsByIds(
          ids: left,
          per_page: left.length,
        ).toJson(),
        map: (Map<String, dynamic> d) => <GalleryCard>[
          for (final Fragment$GalleryCard g
              in Query$FeedGalleryCardsByIds.fromJson(d)
                  .findGalleries
                  .galleries)
            mapGalleryCard(g, _media),
        ],
      );
      switch (r) {
        case Ok<List<GalleryCard>>(:final List<GalleryCard> value):
          return Ok((cards: value, missing: missing));
        case Err<List<GalleryCard>>(:final Failure failure):
          final String? gone = notFound.firstMatch(failure.message)?.group(2);
          if (gone != null && left.remove(gone)) {
            missing.add(gone);
            continue;
          }
          return Err(failure);
      }
    }
    return Ok((cards: const <GalleryCard>[], missing: missing));
  }

  /// Galleries per batch request ([galleryImageBatch]).
  static const int galleryImageBatchSize = 16;

  /// The first [perPage] images of each of [galleryIds] (at most
  /// [galleryImageBatchSize]) in [sort] / [direction], in ONE request: one
  /// aliased `findImages` per gallery (`g0`..), each the same `ImageCard`
  /// selection and filter as a gallery's own image page (the Feed gallery
  /// card's collage, feed-gallery-card fix). The server has no "first N
  /// images per gallery" field that honours the user's image order, hence
  /// the aliases. A gallery the answer lacks is left out of the map.
  Future<Result<Map<String, List<ImageCard>>>> galleryImageBatch(
    List<String> galleryIds, {
    required int perPage,
    required String sort,
    required String direction,
  }) {
    final List<String> ids = galleryIds
        .take(galleryImageBatchSize)
        .toList(growable: false);
    if (ids.isEmpty) {
      return Future<Result<Map<String, List<ImageCard>>>>.value(
        const Ok<Map<String, List<ImageCard>>>(<String, List<ImageCard>>{}),
      );
    }
    final Map<String, dynamic> filter = <String, dynamic>{
      'page': 1,
      'per_page': perPage,
      'sort': sort,
      'direction': direction.toUpperCase(),
    };
    return runRawOperation<Map<String, List<ImageCard>>>(
      client: _client,
      log: log,
      document: _galleryImageBatchDocument(ids.length),
      operationName: 'FeedGalleryImagesBatch',
      variables: <String, dynamic>{
        for (int i = 0; i < ids.length; i++) ...<String, dynamic>{
          'f$i': filter,
          'i$i': <String, dynamic>{
            'galleries': <String, dynamic>{
              'value': <String>[ids[i]],
              'modifier': 'INCLUDES',
            },
          },
        },
      },
      map: (Map<String, dynamic> d) => <String, List<ImageCard>>{
        for (int i = 0; i < ids.length; i++)
          if (d['g$i'] case final Map<String, dynamic> one)
            ids[i]: <ImageCard>[
              for (final Object? raw
                  in (one['images'] as List<Object?>? ?? const <Object?>[]))
                if (raw is Map<String, dynamic>)
                  mapImageCard(Fragment$ImageCard.fromJson(raw), _media),
            ],
      },
    );
  }

  /// Batch documents by gallery count (built once per count).
  static final Map<int, DocumentNode> _batchDocuments = <int, DocumentNode>{};

  static DocumentNode _galleryImageBatchDocument(int n) =>
      _batchDocuments.putIfAbsent(n, () {
        final StringBuffer b = StringBuffer('query FeedGalleryImagesBatch(');
        b.writeAll(<String>[
          for (int i = 0; i < n; i++)
            '\$f$i: FindFilterType, \$i$i: ImageFilterType',
        ], ', ');
        b.write(') {');
        for (int i = 0; i < n; i++) {
          b.write(
            ' g$i: findImages(filter: \$f$i, image_filter: \$i$i) '
            '{ images { ...ImageCard } }',
          );
        }
        b.write(' }');
        return DocumentNode(
          definitions: <DefinitionNode>[
            ...parseString(b.toString()).definitions,
            // The ImageCard fragment and the fragments it spreads, exactly
            // as the gallery image page sends them.
            ...documentNodeQueryFindImagesCards.definitions
                .whereType<FragmentDefinitionNode>(),
          ],
        );
      });
}
