import 'package:gql/ast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../graphql/__generated/operations/edit/scrape.graphql.dart';
import '../../graphql/__generated/schema/types/scraped-performer.graphql.dart';
import '../../graphql/__generated/schema/types/scraper.graphql.dart';
import '../../models/edit/edit_snapshot.dart' show EditEntity;
import 'entity_repository.dart';

/// How a scraper can look an item up (`ScrapeType`).
enum ScrapeMethod {
  /// A text search that lists candidates.
  name,

  /// From the stored item or the editor's values.
  fragment,

  /// From a page URL.
  url,
}

/// One scraper the server has for a kind (`listScrapers`).
class ScraperInfo {
  const ScraperInfo({
    required this.id,
    required this.name,
    this.methods = const <ScrapeMethod>{},
    this.urls = const <String>[],
  });

  final String id;
  final String name;
  final Set<ScrapeMethod> methods;

  /// Site patterns its URL scrape handles.
  final List<String> urls;
}

/// A stash-box endpoint the server is configured with (no API key).
class StashBoxInfo {
  const StashBoxInfo({required this.endpoint, required this.name});

  final String endpoint;
  final String name;

  /// The name, else the endpoint's host.
  String get label {
    if (name.trim().isNotEmpty) return name.trim();
    return Uri.tryParse(endpoint)?.host ?? endpoint;
  }
}

/// Where a scrape goes: a scraper or a stash-box endpoint.
class ScrapeSourceRef {
  const ScrapeSourceRef.scraper(String this.scraperId)
    : stashBoxEndpoint = null;
  const ScrapeSourceRef.stashBox(String this.stashBoxEndpoint)
    : scraperId = null;

  final String? scraperId;
  final String? stashBoxEndpoint;

  bool get isStashBox => stashBoxEndpoint != null;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'scraper_id': ?scraperId,
    'stash_box_endpoint': ?stashBoxEndpoint,
  };

  @override
  bool operator ==(Object other) =>
      other is ScrapeSourceRef &&
      other.scraperId == scraperId &&
      other.stashBoxEndpoint == stashBoxEndpoint;

  @override
  int get hashCode => Object.hash(scraperId, stashBoxEndpoint);
}

/// What a single-item scrape asks for; exactly one is set.
class ScrapeRequest {
  /// Text search (candidates).
  const ScrapeRequest.query(String this.query) : itemId = null, fragment = null;

  /// The stored item ([itemId]): a scraper's lookup by id, or a
  /// stash-box's fingerprint match for scenes.
  const ScrapeRequest.item(String this.itemId) : query = null, fragment = null;

  /// Field values (`Scraped*Input`) the scraper matches on.
  const ScrapeRequest.fragment(Map<String, Object?> this.fragment)
    : query = null,
      itemId = null;

  final String? query;
  final String? itemId;
  final Map<String, Object?>? fragment;
}

/// The `ScrapeContentType` of [kind]; null for kinds without scrapers.
String? scrapeContentTypeOf(EditEntity kind) => switch (kind) {
  EditEntity.scene => 'SCENE',
  EditEntity.performer => 'PERFORMER',
  EditEntity.gallery => 'GALLERY',
  EditEntity.image => 'IMAGE',
  EditEntity.group => 'GROUP',
  _ => null,
};

/// Scraper reads for the editors (P3.4, D7 / D8 / D15). Every call is a
/// query; the scraped items come back as the server's JSON (validated by
/// the generated parsers first) for the editors to map into a draft.
/// Only the server reaches scraper sites and stash-boxes.
class ScrapeRepository {
  ScrapeRepository(this._client, {this.log});

  final GraphQLClient _client;
  final RedactingLogger? log;

  /// The scrapers of [kind]; empty for a kind without scrapers.
  Future<Result<List<ScraperInfo>>> scrapers(EditEntity kind) {
    final String? type = scrapeContentTypeOf(kind);
    if (type == null) {
      return Future<Result<List<ScraperInfo>>>.value(
        const Ok<List<ScraperInfo>>(<ScraperInfo>[]),
      );
    }
    return _run<List<ScraperInfo>>(
      documentNodeQueryScrapeListScrapers,
      'ScrapeListScrapers',
      <String, dynamic>{
        'types': <String>[type],
      },
      (Map<String, dynamic> d) => <ScraperInfo>[
        for (final Query$ScrapeListScrapers$listScrapers s
            in Query$ScrapeListScrapers.fromJson(d).listScrapers)
          if (_specOf(kind, s) case final Fragment$ScrapeSpecData spec)
            ScraperInfo(
              id: s.id,
              name: s.name,
              urls: spec.urls ?? const <String>[],
              methods: <ScrapeMethod>{
                for (final Enum$ScrapeType t in spec.supported_scrapes)
                  ?switch (t) {
                    Enum$ScrapeType.NAME => ScrapeMethod.name,
                    Enum$ScrapeType.FRAGMENT => ScrapeMethod.fragment,
                    Enum$ScrapeType.URL => ScrapeMethod.url,
                    Enum$ScrapeType.$unknown => null,
                  },
              },
            ),
      ],
    );
  }

  static Fragment$ScrapeSpecData? _specOf(
    EditEntity kind,
    Query$ScrapeListScrapers$listScrapers s,
  ) => switch (kind) {
    EditEntity.scene => s.scene,
    EditEntity.performer => s.performer,
    EditEntity.gallery => s.gallery,
    EditEntity.image => s.image,
    EditEntity.group => s.group,
    _ => null,
  };

  /// The configured stash-box endpoints (names and URLs only).
  Future<Result<List<StashBoxInfo>>> stashBoxes() => _run<List<StashBoxInfo>>(
    documentNodeQueryScrapeStashBoxes,
    'ScrapeStashBoxes',
    const <String, dynamic>{},
    (Map<String, dynamic> d) => <StashBoxInfo>[
      for (final Query$ScrapeStashBoxes$configuration$general$stashBoxes b
          in Query$ScrapeStashBoxes.fromJson(d)
              .configuration
              .general
              .stashBoxes)
        if (b.endpoint.trim().isNotEmpty)
          StashBoxInfo(endpoint: b.endpoint, name: b.name),
    ],
  );

  /// A single-item scrape of [kind] from [source]. Scenes and performers
  /// take every request; galleries and images take an item or a fragment
  /// (no search); groups have no single-item scrape (URL only).
  Future<Result<List<Map<String, Object?>>>> scrape(
    EditEntity kind,
    ScrapeSourceRef source,
    ScrapeRequest request,
  ) {
    final Map<String, dynamic> vars;
    final DocumentNode doc;
    final String name;
    final List<Map<String, Object?>> Function(Map<String, dynamic>) read;
    try {
      final Map<String, dynamic> src = Input$ScraperSourceInput.fromJson(
        source.toJson(),
      ).toJson();
      switch (kind) {
        case EditEntity.scene:
          doc = documentNodeQueryScrapeSingleScene;
          name = 'ScrapeSingleScene';
          vars = <String, dynamic>{
            'source': src,
            'input': Input$ScrapeSingleSceneInput.fromJson(<String, dynamic>{
              'query': ?request.query,
              'scene_id': ?request.itemId,
              if (request.fragment != null)
                'scene_input': Input$ScrapedSceneInput.fromJson(
                  request.fragment!,
                ).toJson(),
            }).toJson(),
          };
          read = (Map<String, dynamic> d) => <Map<String, Object?>>[
            for (final Fragment$ScrapedSceneData s
                in Query$ScrapeSingleScene.fromJson(d).scrapeSingleScene)
              s.toJson(),
          ];
        case EditEntity.performer:
          doc = documentNodeQueryScrapeSinglePerformer;
          name = 'ScrapeSinglePerformer';
          vars = <String, dynamic>{
            'source': src,
            'input': Input$ScrapeSinglePerformerInput.fromJson(
              <String, dynamic>{
                'query': ?request.query,
                'performer_id': ?request.itemId,
                if (request.fragment != null)
                  'performer_input': Input$ScrapedPerformerInput.fromJson(
                    request.fragment!,
                  ).toJson(),
              },
            ).toJson(),
          };
          read = (Map<String, dynamic> d) => <Map<String, Object?>>[
            for (final Fragment$ScrapedPerformerData s
                in Query$ScrapeSinglePerformer.fromJson(d)
                    .scrapeSinglePerformer)
              s.toJson(),
          ];
        case EditEntity.gallery:
          doc = documentNodeQueryScrapeSingleGallery;
          name = 'ScrapeSingleGallery';
          vars = <String, dynamic>{
            'source': src,
            'input': Input$ScrapeSingleGalleryInput.fromJson(<String, dynamic>{
              'query': ?request.query,
              'gallery_id': ?request.itemId,
              if (request.fragment != null)
                'gallery_input': Input$ScrapedGalleryInput.fromJson(
                  request.fragment!,
                ).toJson(),
            }).toJson(),
          };
          read = (Map<String, dynamic> d) => <Map<String, Object?>>[
            for (final Fragment$ScrapedGalleryData s
                in Query$ScrapeSingleGallery.fromJson(d).scrapeSingleGallery)
              s.toJson(),
          ];
        case EditEntity.image:
          doc = documentNodeQueryScrapeSingleImage;
          name = 'ScrapeSingleImage';
          vars = <String, dynamic>{
            'source': src,
            'input': Input$ScrapeSingleImageInput.fromJson(<String, dynamic>{
              'query': ?request.query,
              'image_id': ?request.itemId,
              if (request.fragment != null)
                'image_input': Input$ScrapedImageInput.fromJson(
                  request.fragment!,
                ).toJson(),
            }).toJson(),
          };
          read = (Map<String, dynamic> d) => <Map<String, Object?>>[
            for (final Fragment$ScrapedImageData s
                in Query$ScrapeSingleImage.fromJson(d).scrapeSingleImage)
              s.toJson(),
          ];
        case EditEntity.group:
        case EditEntity.studio:
        case EditEntity.tag:
        case EditEntity.marker:
          return Future<Result<List<Map<String, Object?>>>>.value(
            Err<List<Map<String, Object?>>>(
              CapabilityMissingFailure('${kind.name} has no single scrape'),
            ),
          );
      }
    } catch (e) {
      return Future<Result<List<Map<String, Object?>>>>.value(
        Err<List<Map<String, Object?>>>(
          GraphQLValidationFailure('Bad scrape input: $e'),
        ),
      );
    }
    return _run<List<Map<String, Object?>>>(doc, name, vars, read);
  }

  /// A scrape of [kind] from a page [url] (the server picks the scraper
  /// whose URL patterns match); `Ok(null)` when nothing was found.
  Future<Result<Map<String, Object?>?>> scrapeUrl(EditEntity kind, String url) {
    final Map<String, dynamic> vars = <String, dynamic>{'url': url};
    return switch (kind) {
      EditEntity.scene => _run<Map<String, Object?>?>(
        documentNodeQueryScrapeSceneFromUrl,
        'ScrapeSceneFromUrl',
        vars,
        (Map<String, dynamic> d) =>
            Query$ScrapeSceneFromUrl.fromJson(d).scrapeSceneURL?.toJson(),
      ),
      EditEntity.performer => _run<Map<String, Object?>?>(
        documentNodeQueryScrapePerformerFromUrl,
        'ScrapePerformerFromUrl',
        vars,
        (Map<String, dynamic> d) =>
            Query$ScrapePerformerFromUrl.fromJson(d).scrapePerformerURL
                ?.toJson(),
      ),
      EditEntity.gallery => _run<Map<String, Object?>?>(
        documentNodeQueryScrapeGalleryFromUrl,
        'ScrapeGalleryFromUrl',
        vars,
        (Map<String, dynamic> d) =>
            Query$ScrapeGalleryFromUrl.fromJson(d).scrapeGalleryURL?.toJson(),
      ),
      EditEntity.image => _run<Map<String, Object?>?>(
        documentNodeQueryScrapeImageFromUrl,
        'ScrapeImageFromUrl',
        vars,
        (Map<String, dynamic> d) =>
            Query$ScrapeImageFromUrl.fromJson(d).scrapeImageURL?.toJson(),
      ),
      EditEntity.group => _run<Map<String, Object?>?>(
        documentNodeQueryScrapeGroupFromUrl,
        'ScrapeGroupFromUrl',
        vars,
        (Map<String, dynamic> d) =>
            Query$ScrapeGroupFromUrl.fromJson(d).scrapeGroupURL?.toJson(),
      ),
      _ => Future<Result<Map<String, Object?>?>>.value(
        Err<Map<String, Object?>?>(
          CapabilityMissingFailure('${kind.name} has no URL scrape'),
        ),
      ),
    };
  }

  Future<Result<T>> _run<T>(
    DocumentNode document,
    String operationName,
    Map<String, dynamic> variables,
    T Function(Map<String, dynamic> data) map,
  ) => runRawOperation<T>(
    client: _client,
    log: log,
    document: document,
    operationName: operationName,
    variables: variables,
    map: map,
  );
}
