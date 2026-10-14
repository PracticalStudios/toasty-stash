import 'package:graphql_flutter/graphql_flutter.dart';

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../graphql/__generated/operations/edit/tools.graphql.dart';
import '../../media/media_url.dart';
import '../../models/edit/edit_snapshot.dart' show EditEntity;
import 'entity_repository.dart';

/// One video file of a scene in a duplicate group (D5).
class DuplicateFile {
  const DuplicateFile({
    required this.id,
    required this.path,
    required this.sizeBytes,
    required this.modTime,
    required this.width,
    required this.height,
    required this.durationSeconds,
    required this.videoCodec,
    required this.bitRate,
  });

  final String id;
  final String path;
  final int sizeBytes;
  final DateTime modTime;
  final int width;
  final int height;
  final double durationSeconds;
  final String videoCodec;

  /// Bits per second.
  final int bitRate;

  int get pixels => width * height;
}

/// One scene of a duplicate group: what the finder shows and compares
/// (web UI `SceneDuplicateChecker` columns).
class DuplicateScene {
  const DuplicateScene({
    required this.id,
    required this.title,
    this.screenshotUrl,
    this.files = const <DuplicateFile>[],
    this.organized = false,
    this.oCount = 0,
    this.tagCount = 0,
    this.performerCount = 0,
    this.galleryCount = 0,
    this.markerCount = 0,
    this.groupCount = 0,
  });

  final String id;

  /// The stored title; empty when the scene has none.
  final String title;
  final String? screenshotUrl;
  final List<DuplicateFile> files;
  final bool organized;
  final int oCount;
  final int tagCount;
  final int performerCount;
  final int galleryCount;
  final int markerCount;
  final int groupCount;

  /// The first file (the one the web UI's columns describe).
  DuplicateFile? get primary => files.firstOrNull;

  /// Title, else the first file's name, else empty.
  String get displayName {
    if (title.trim().isNotEmpty) return title;
    final String? path = primary?.path;
    if (path == null) return '';
    final int cut = path.lastIndexOf(RegExp(r'[\\/]'));
    return cut < 0 ? path : path.substring(cut + 1);
  }

  /// Sum of every file's size.
  int get totalBytes {
    int n = 0;
    for (final DuplicateFile f in files) {
      n += f.sizeBytes;
    }
    return n;
  }
}

/// What to export (C13, `exportObjects`): the chosen [ids] of [kind], or
/// every item of [kind] with [all].
class ExportRequest {
  const ExportRequest({
    required this.kind,
    this.ids = const <String>[],
    this.all = false,
    this.includeRelated = true,
  });

  final EditEntity kind;
  final List<String> ids;
  final bool all;

  /// `includeDependencies`: also export the studios, performers, tags...
  /// the items refer to (the web UI's default).
  final bool includeRelated;
}

/// The `ExportObjectsInput` key of [kind]; null for kinds the server
/// does not export (markers).
String? exportKeyOf(EditEntity kind) => switch (kind) {
  EditEntity.scene => 'scenes',
  EditEntity.image => 'images',
  EditEntity.gallery => 'galleries',
  EditEntity.performer => 'performers',
  EditEntity.studio => 'studios',
  EditEntity.tag => 'tags',
  EditEntity.group => 'groups',
  EditEntity.marker => null,
};

/// Longest the duplicate search may run: the server compares every pair
/// of perceptual hashes below "Exact", which takes minutes on large
/// libraries (web UI: "Levels below 'Exact' can take longer").
const Duration duplicateSearchTimeout = Duration(minutes: 10);

/// Library tools (R24): the duplicate scene finder (D5) and export (C13).
class ToolsRepository {
  ToolsRepository(this._client, this._media, {this.log});

  final GraphQLClient _client;
  final MediaUrlResolver _media;
  final RedactingLogger? log;

  /// Duplicate groups: scenes whose perceptual hashes differ by at most
  /// [distance] (0 = exact) and whose durations differ by at most
  /// [durationDiff] seconds (-1 = any). Groups come as the server sends
  /// them. O(S) mapping for S scenes in all groups.
  Future<Result<List<List<DuplicateScene>>>> duplicates({
    required int distance,
    required double durationDiff,
  }) => runRawOperation<List<List<DuplicateScene>>>(
    client: _client,
    log: log,
    document: documentNodeQueryFindDuplicateScenes,
    operationName: 'FindDuplicateScenes',
    variables: <String, dynamic>{
      'distance': distance,
      'duration_diff': durationDiff,
    },
    timeout: duplicateSearchTimeout,
    map: (Map<String, dynamic> d) => <List<DuplicateScene>>[
      for (final List<Fragment$DuplicateSceneData> group
          in Query$FindDuplicateScenes.fromJson(d).findDuplicateScenes)
        <DuplicateScene>[for (final s in group) _scene(s)],
    ],
  );

  DuplicateScene _scene(Fragment$DuplicateSceneData s) => DuplicateScene(
    id: s.id,
    title: s.title ?? '',
    screenshotUrl: _media.resolve(s.paths.screenshot),
    organized: s.organized,
    oCount: s.o_counter ?? 0,
    tagCount: s.tags.length,
    performerCount: s.performers.length,
    galleryCount: s.galleries.length,
    markerCount: s.scene_markers.length,
    groupCount: s.groups.length,
    files: <DuplicateFile>[
      for (final Fragment$DuplicateSceneFile f in s.files)
        DuplicateFile(
          id: f.id,
          path: f.path,
          sizeBytes: f.size,
          modTime: f.mod_time,
          width: f.width,
          height: f.height,
          durationSeconds: f.duration,
          videoCodec: f.video_codec,
          bitRate: f.bit_rate,
        ),
    ],
  );

  /// Scenes with a file but no perceptual hash (the finder can't see
  /// them).
  Future<Result<int>> missingPhashCount() => runRawOperation<int>(
    client: _client,
    log: log,
    document: documentNodeQueryCountScenesMissingPhash,
    operationName: 'CountScenesMissingPhash',
    map: (Map<String, dynamic> d) =>
        Query$CountScenesMissingPhash.fromJson(d).findScenes.count,
  );

  /// Exports [r] to a zip on the server; the download URL (resolved onto
  /// the session origin), or null when the server gave none. A write:
  /// run it through the session's `mutate`.
  Future<Result<Uri?>> export(ExportRequest r) {
    final String? key = exportKeyOf(r.kind);
    if (key == null) {
      return Future<Result<Uri?>>.value(
        Err<Uri?>(CapabilityMissingFailure('${r.kind.name} has no export')),
      );
    }
    return runRawOperation<Uri?>(
      client: _client,
      log: log,
      document: documentNodeMutationExportObjects,
      operationName: 'ExportObjects',
      variables: <String, dynamic>{
        'input': <String, dynamic>{
          key: <String, dynamic>{if (r.all) 'all': true else 'ids': r.ids},
          'includeDependencies': r.includeRelated,
        },
      },
      mutation: true,
      map: (Map<String, dynamic> d) =>
          _media.resolveUri(Mutation$ExportObjects.fromJson(d).exportObjects),
    );
  }
}
