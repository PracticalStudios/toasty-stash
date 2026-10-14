import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/session/server_capabilities.dart';
import '../../../core/result.dart';
import '../../../data/graphql/schema_snapshot.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../domain/scrape_mapping.dart';

export '../../../data/repos/entities/entity_repositories.dart'
    show
        EditEntity,
        ScrapeMethod,
        ScrapeRequest,
        ScrapeSourceRef,
        ScraperInfo,
        StashBoxInfo;

/// Scraper reads for one server (P3.4, D7 / D8 / D15): which scrapers and
/// stash-boxes exist, and single-item scrapes. Every call is a read and
/// goes to the Stash server only; the server reaches the scraper sites.
/// The real implementation is [SessionScrapeSource]; tests pass fakes.
abstract class ScrapeSource {
  /// The server's scrapers for [kind].
  Future<Result<List<ScraperInfo>>> scrapers(EditEntity kind);

  /// The server's stash-box endpoints.
  Future<Result<List<StashBoxInfo>>> stashBoxes();

  /// Candidates (or the one match) of [request] from [source].
  Future<Result<List<Map<String, Object?>>>> scrape(
    EditEntity kind,
    ScrapeSourceRef source,
    ScrapeRequest request,
  );

  /// The item a page [url] describes; `Ok(null)` when nothing matched.
  Future<Result<Map<String, Object?>?>> scrapeUrl(EditEntity kind, String url);
}

/// [ScrapeSource] over the active [ServerSession] (`session.run`).
class SessionScrapeSource implements ScrapeSource {
  SessionScrapeSource(this.session);

  final ServerSession session;

  ScrapeRepository get _repo => session.entities.scrapes;

  @override
  Future<Result<List<ScraperInfo>>> scrapers(EditEntity kind) =>
      session.run(() => _repo.scrapers(kind));

  @override
  Future<Result<List<StashBoxInfo>>> stashBoxes() =>
      session.run(_repo.stashBoxes);

  @override
  Future<Result<List<Map<String, Object?>>>> scrape(
    EditEntity kind,
    ScrapeSourceRef source,
    ScrapeRequest request,
  ) => session.run(() => _repo.scrape(kind, source, request));

  @override
  Future<Result<Map<String, Object?>?>> scrapeUrl(
    EditEntity kind,
    String url,
  ) => session.run(() => _repo.scrapeUrl(kind, url));
}

/// The active session's [ScrapeSource]; null while no server is open.
final Provider<ScrapeSource?> scrapeSourceProvider = Provider<ScrapeSource?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  return session == null ? null : SessionScrapeSource(session);
});

/// Whether the server can scrape [kind] into an editor. True for a
/// scrapable kind while capabilities are unknown.
bool scrapeAvailable(ServerCapabilities? caps, EditEntity kind) {
  if (!scrapableKind(kind)) return false;
  final SchemaSnapshot? s = caps?.schema;
  return s == null || s.hasRootField(s.queryType, 'listScrapers');
}

/// Whether a stash-box can be queried for [kind] (the tagger query, D8 /
/// D15): scenes and performers, on a server with a stash-box configured.
/// Unknown capabilities ask the server for its stash-boxes.
bool stashBoxQueryAvailable(ServerCapabilities? caps, EditEntity kind) =>
    stashBoxKind(kind) && (caps?.tagTagger ?? true);
