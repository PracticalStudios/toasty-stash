import 'package:graphql_flutter/graphql_flutter.dart';

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../graphql/__generated/operations/edit/scrape.graphql.dart';
import '../../graphql/__generated/operations/edit/tools.graphql.dart';
import '../../media/media_url.dart';
import 'entity_repository.dart';

/// A stash ID: the item's id on one stash-box [endpoint].
class TaggerStashId {
  const TaggerStashId(this.endpoint, this.stashId);

  final String endpoint;
  final String stashId;

  Map<String, Object?> toJson() => <String, Object?>{
    'endpoint': endpoint,
    'stash_id': stashId,
  };
}

/// One scene or tag in a tagger list (D8 / D17).
class TaggerItem {
  const TaggerItem({
    required this.id,
    required this.name,
    this.imageUrl,
    this.path,
    this.description,
    this.aliases = const <String>[],
    this.parentIds = const <String>[],
    this.stashIds = const <TaggerStashId>[],
  });

  final String id;

  /// Title (scenes: else the file name) or name.
  final String name;
  final String? imageUrl;

  /// First file path (scenes).
  final String? path;
  final String? description;
  final List<String> aliases;
  final List<String> parentIds;
  final List<TaggerStashId> stashIds;

  /// The stash ID this item has on [endpoint], if any.
  String? stashIdOn(String endpoint) {
    for (final TaggerStashId s in stashIds) {
      if (s.endpoint == endpoint) return s.stashId;
    }
    return null;
  }
}

/// A stash-box tag found by the tag tagger (`ScrapedTag`).
class ScrapedTagMatch {
  const ScrapedTagMatch({
    required this.name,
    this.remoteId,
    this.storedId,
    this.description,
    this.aliases = const <String>[],
    this.parentName,
    this.parentStoredId,
  });

  final String name;

  /// The tag's id on the stash-box.
  final String? remoteId;

  /// The local tag with this name, when the server matched one.
  final String? storedId;
  final String? description;
  final List<String> aliases;
  final String? parentName;

  /// The local tag matching the parent, when there is one.
  final String? parentStoredId;
}

/// Reads of the taggers (D8 scenes, D17 tags): the items of a list with
/// their stash IDs, stash-box tag searches and the fingerprint match of
/// many scenes. Every call is a read; saving goes through the editors'
/// update path.
class TaggerRepository {
  TaggerRepository(this._client, this._media, {this.log});

  final GraphQLClient _client;
  final MediaUrlResolver _media;
  final RedactingLogger? log;

  /// Most items one tagger list reads at once.
  static const int maxItems = 200;

  /// Scenes [ids] (order kept, gone ids left out).
  Future<Result<List<TaggerItem>>> scenes(List<String> ids) =>
      runRawOperation<List<TaggerItem>>(
        client: _client,
        log: log,
        document: documentNodeQueryFindTaggerScenes,
        operationName: 'FindTaggerScenes',
        variables: _idsVars(ids),
        map: (Map<String, dynamic> d) => _ordered(ids, <TaggerItem>[
          for (final Query$FindTaggerScenes$findScenes$scenes s
              in Query$FindTaggerScenes.fromJson(d).findScenes.scenes)
            TaggerItem(
              id: s.id,
              name: _sceneName(s.title, s.files.firstOrNull?.path),
              imageUrl: _media.resolve(s.paths.screenshot),
              path: s.files.firstOrNull?.path,
              stashIds: _stashIds(s.stash_ids),
            ),
        ]),
      );

  /// Tags [ids] (order kept, gone ids left out).
  Future<Result<List<TaggerItem>>> tags(List<String> ids) =>
      runRawOperation<List<TaggerItem>>(
        client: _client,
        log: log,
        document: documentNodeQueryFindTaggerTags,
        operationName: 'FindTaggerTags',
        variables: _idsVars(ids),
        map: (Map<String, dynamic> d) => _ordered(ids, <TaggerItem>[
          for (final Query$FindTaggerTags$findTags$tags t
              in Query$FindTaggerTags.fromJson(d).findTags.tags)
            TaggerItem(
              id: t.id,
              name: t.name,
              imageUrl: _media.resolve(t.image_path),
              description: t.description,
              aliases: t.aliases,
              parentIds: <String>[
                for (final Query$FindTaggerTags$findTags$tags$parents p
                    in t.parents)
                  p.id,
              ],
              stashIds: _stashIds(t.stash_ids),
            ),
        ]),
      );

  /// Tags on stash-box [endpoint] matching [query] (a name or a stash
  /// ID).
  Future<Result<List<ScrapedTagMatch>>> searchTags(
    String endpoint,
    String query,
  ) => runRawOperation<List<ScrapedTagMatch>>(
    client: _client,
    log: log,
    document: documentNodeQueryScrapeSingleTag,
    operationName: 'ScrapeSingleTag',
    variables: <String, dynamic>{
      'source': <String, dynamic>{'stash_box_endpoint': endpoint},
      'input': <String, dynamic>{'query': query},
    },
    map: (Map<String, dynamic> d) => <ScrapedTagMatch>[
      for (final Fragment$ScrapedTagData t in Query$ScrapeSingleTag.fromJson(
        d,
      ).scrapeSingleTag)
        ScrapedTagMatch(
          name: t.name,
          remoteId: t.remote_site_id,
          storedId: t.stored_id,
          description: t.description,
          aliases: t.alias_list ?? const <String>[],
          parentName: t.parent?.name,
          parentStoredId: t.parent?.stored_id,
        ),
    ],
  );

  /// Stash-box [endpoint]'s candidates for each of [sceneIds] by their
  /// fingerprints, as raw `ScrapedScene` JSON (the editors' scrape
  /// format); one list per id, in order.
  Future<Result<List<List<Map<String, Object?>>>>> matchScenes(
    String endpoint,
    List<String> sceneIds,
  ) => runRawOperation<List<List<Map<String, Object?>>>>(
    client: _client,
    log: log,
    document: documentNodeQueryScrapeMultiScenes,
    operationName: 'ScrapeMultiScenes',
    variables: <String, dynamic>{
      'source': <String, dynamic>{'stash_box_endpoint': endpoint},
      'input': <String, dynamic>{'scene_ids': sceneIds},
    },
    map: (Map<String, dynamic> d) => <List<Map<String, Object?>>>[
      for (final List<Fragment$ScrapedSceneData> list
          in Query$ScrapeMultiScenes.fromJson(d).scrapeMultiScenes)
        <Map<String, Object?>>[
          for (final Fragment$ScrapedSceneData s in list) s.toJson(),
        ],
    ],
  );

  static Map<String, dynamic> _idsVars(List<String> ids) => <String, dynamic>{
    'ids': ids,
    'filter': <String, dynamic>{'per_page': -1},
  };

  static List<TaggerItem> _ordered(List<String> ids, List<TaggerItem> items) {
    final Map<String, TaggerItem> byId = <String, TaggerItem>{
      for (final TaggerItem i in items) i.id: i,
    };
    return <TaggerItem>[
      for (final String id in ids)
        if (byId[id] case final TaggerItem i) i,
    ];
  }

  static List<TaggerStashId> _stashIds(List<Fragment$TaggerStashId> ids) =>
      <TaggerStashId>[
        for (final Fragment$TaggerStashId s in ids)
          TaggerStashId(s.endpoint, s.stash_id),
      ];

  static String _sceneName(String? title, String? path) {
    if (title != null && title.trim().isNotEmpty) return title;
    if (path == null) return '';
    final int cut = path.lastIndexOf(RegExp(r'[\\/]'));
    return cut < 0 ? path : path.substring(cut + 1);
  }
}
