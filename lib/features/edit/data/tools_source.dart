import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_capabilities.dart';
import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/graphql/schema_snapshot.dart';
import '../../../data/repos/entities/entity_repositories.dart';

export '../../../data/repos/entities/entity_repositories.dart'
    show
        DuplicateFile,
        DuplicateScene,
        EditEntity,
        ExportRequest,
        ScrapedTagMatch,
        TaggerItem,
        TaggerStashId,
        exportKeyOf;

/// Duplicate finder and export reads/writes for one server (R24: D5,
/// C13). The real implementation is [SessionToolsSource]; tests pass
/// fakes.
abstract class ToolsSource {
  /// Duplicate groups at [distance] / [durationDiff] (see
  /// `ToolsRepository.duplicates`).
  Future<Result<List<List<DuplicateScene>>>> duplicates({
    required int distance,
    required double durationDiff,
  });

  /// Scenes the finder can't see (no perceptual hash yet).
  Future<Result<int>> missingPhashCount();

  /// Runs the export; the download URL. Blocked while offline.
  Future<Result<Uri?>> export(ExportRequest request);
}

/// [ToolsSource] over the active [ServerSession].
class SessionToolsSource implements ToolsSource {
  SessionToolsSource(this.session);

  final ServerSession session;

  @override
  Future<Result<List<List<DuplicateScene>>>> duplicates({
    required int distance,
    required double durationDiff,
  }) => session.run(
    () => session.entities.tools.duplicates(
      distance: distance,
      durationDiff: durationDiff,
    ),
  );

  @override
  Future<Result<int>> missingPhashCount() =>
      session.run(session.entities.tools.missingPhashCount);

  @override
  Future<Result<Uri?>> export(ExportRequest request) =>
      session.mutate(() => session.entities.tools.export(request));
}

/// The active session's [ToolsSource]; null while no server is open.
final Provider<ToolsSource?> toolsSourceProvider = Provider<ToolsSource?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  return session == null ? null : SessionToolsSource(session);
});

bool _hasQuery(ServerCapabilities? caps, String field) {
  final SchemaSnapshot? s = caps?.schema;
  return s == null || s.hasRootField(s.queryType, field);
}

bool _hasMutation(ServerCapabilities? caps, String field) {
  final SchemaSnapshot? s = caps?.schema;
  return s == null || s.hasRootField(s.mutationType, field);
}

/// Whether the server has the duplicate finder (`findDuplicateScenes`).
/// True while capabilities are unknown.
bool duplicatesAvailable(ServerCapabilities? caps) =>
    _hasQuery(caps, 'findDuplicateScenes');

/// Whether [kind] can be exported (`exportObjects`; not markers).
bool exportAvailable(ServerCapabilities? caps, EditEntity kind) =>
    exportKeyOf(kind) != null && _hasMutation(caps, 'exportObjects');

/// Whether the tag tagger works on this server: `scrapeSingleTag`
/// exists, tags take stash IDs, and a stash-box is configured.
bool tagTaggerAvailable(ServerCapabilities? caps) {
  if (caps == null) return true;
  final Set<String>? keys = caps.inputKeys('TagUpdateInput');
  return caps.tagTagger &&
      _hasQuery(caps, 'scrapeSingleTag') &&
      (keys == null || keys.contains('stash_ids'));
}

/// Whether the scene batch tagger works on this server: a stash-box is
/// configured and `scrapeMultiScenes` exists.
bool sceneTaggerAvailable(ServerCapabilities? caps) =>
    caps == null || (caps.tagTagger && _hasQuery(caps, 'scrapeMultiScenes'));

/// Tool availability on the active server, from its capabilities.
final Provider<ServerCapabilities?> toolsCapabilitiesProvider =
    Provider<ServerCapabilities?>(
      (Ref ref) => ref.watch(capabilitiesProvider).value?.valueOrNull,
    );
