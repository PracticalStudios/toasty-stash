import 'package:graphql_flutter/graphql_flutter.dart';

import '../../core/logging.dart';
import '../../core/result.dart';
import '../connection/server_setup_models.dart' show ServerDirectory;
import '../graphql/__generated/operations/admin/tasks.graphql.dart';
import '../graphql/__generated/operations/server_setup.graphql.dart';
import '../graphql/__generated/schema/types/config.graphql.dart'
    show toJson$Enum$PreviewPreset;
import '../graphql/__generated/schema/types/filters.graphql.dart'
    show
        Input$FileFilterType,
        Input$FolderFilterType,
        Input$GalleryFilterType,
        Input$ImageFilterType,
        Input$SceneFilterType;
import '../graphql/__generated/schema/types/metadata.graphql.dart';
import '../graphql/query_runner.dart';
import '../graphql/schema_probe.dart' show SchemaCompatBypass;
import '../models/admin/server_tasks.dart';

/// Server tasks (D94, D105): reads what the task pages need and sends the
/// four task mutations, Stop, and the shared task defaults.
///
/// Only the app's `TaskRunner` calls the senders. Every mutation goes past
/// the schema compat layer ([SchemaCompatBypass]): the variables reach the
/// server exactly as built, so a `paths` key can never be dropped on the
/// way (which would turn a chosen-folders task into a whole-library one).
/// A server that lacks a key answers with an error and queues nothing.
/// Nothing here retries a mutation.
class ServerTasksRepository {
  ServerTasksRepository(this._client, {this.log});

  final GraphQLClient _client;
  final RedactingLogger? log;

  static final Context _exact = const Context().withEntry(
    const SchemaCompatBypass(),
  );

  /// Library folders, preview settings, log level and saved defaults.
  Future<Result<TaskServerConfig>> configuration() => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) =>
        _client.query$TasksConfiguration(
          Options$Query$TasksConfiguration(
            fetchPolicy: fetch,
            errorPolicy: errors,
          ),
        ),
    map: (Query$TasksConfiguration q) => _config(q.configuration),
  );

  static TaskServerConfig _config(Query$TasksConfiguration$configuration c) {
    final Query$TasksConfiguration$configuration$general g = c.general;
    final Query$TasksConfiguration$configuration$defaults d = c.defaults;
    return TaskServerConfig(
      libraryFolders: <String>[
        for (final Query$TasksConfiguration$configuration$general$stashes s
            in g.stashes)
          s.path,
      ],
      preview: PreviewSettings(
        segments: g.previewSegments,
        segmentDuration: g.previewSegmentDuration,
        excludeStart: g.previewExcludeStart,
        excludeEnd: g.previewExcludeEnd,
        preset: toJson$Enum$PreviewPreset(g.previewPreset),
      ),
      logLevel: g.logLevel,
      ui: c.ui,
      configDefaults: <ServerTaskKind, Map<String, bool>>{
        if (d.scan
            case final Query$TasksConfiguration$configuration$defaults$scan s)
          ServerTaskKind.scan: <String, bool>{
            'scanGenerateCovers': s.scanGenerateCovers,
            'scanGeneratePreviews': s.scanGeneratePreviews,
            'scanGenerateImagePreviews': s.scanGenerateImagePreviews,
            'scanGenerateSprites': s.scanGenerateSprites,
            'scanGeneratePhashes': s.scanGeneratePhashes,
            'scanGenerateThumbnails': s.scanGenerateThumbnails,
            'scanGenerateImagePhashes': s.scanGenerateImagePhashes ?? false,
            'scanGenerateClipPreviews': s.scanGenerateClipPreviews,
            'rescan': s.rescan,
          },
        if (d.generate
            case final Query$TasksConfiguration$configuration$defaults$generate
                s)
          ServerTaskKind.generate: <String, bool>{
            'covers': s.covers ?? false,
            'previews': s.previews ?? false,
            'imagePreviews': s.imagePreviews ?? false,
            'sprites': s.sprites ?? false,
            'markers': s.markers ?? false,
            'markerImagePreviews': s.markerImagePreviews ?? false,
            'markerScreenshots': s.markerScreenshots ?? false,
            'transcodes': s.transcodes ?? false,
            'phashes': s.phashes ?? false,
            'interactiveHeatmapsSpeeds': s.interactiveHeatmapsSpeeds ?? false,
            'clipPreviews': s.clipPreviews ?? false,
            'imageThumbnails': s.imageThumbnails ?? false,
          },
        if (d.autoTag
            case final Query$TasksConfiguration$configuration$defaults$autoTag
                s)
          ServerTaskKind.autoTag: <String, bool>{
            'performers': s.performers?.contains('*') ?? false,
            'studios': s.studios?.contains('*') ?? false,
            'tags': s.tags?.contains('*') ?? false,
          },
      },
    );
  }

  /// One folder on the server (`directory`). Note: for a folder that does
  /// not exist but whose parent does, the server answers with the parent's
  /// entries that start with the name (it does not fail), and a missing
  /// folder with no look-alike sibling answers like an empty one; only a
  /// missing drive or share fails. Check a folder against its parent's
  /// listing to tell it exists.
  Future<Result<ServerDirectory>> directory(String? path) => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) =>
        _client.query$ServerSetupDirectory(
          Options$Query$ServerSetupDirectory(
            variables: Variables$Query$ServerSetupDirectory(path: path),
            fetchPolicy: fetch,
            errorPolicy: errors,
          ),
        ),
    map: (Query$ServerSetupDirectory q) => ServerDirectory(
      path: q.directory.path,
      parent: q.directory.parent,
      directories: q.directory.directories,
    ),
  );

  /// Queues [kind] with exactly [input] and returns the job id.
  ///
  /// [scope] must match [input]: the chosen folders as `paths`, or no
  /// `paths` key at all for the whole library; and (D107) every chosen
  /// folder must be one of [libraryFolders] or inside one. Otherwise this
  /// throws [StateError] before anything is sent (a second guard behind
  /// the runner's).
  Future<Result<String>> start(
    ServerTaskKind kind,
    TaskScope scope,
    Map<String, Object> input, {
    required List<String> libraryFolders,
  }) {
    checkScopeMatches(scope, input, libraryFolders: libraryFolders);
    // D105 r4 P3-4: Clean is only ever sent with an explicit dryRun (a
    // missing key would be a real Clean by the server's default).
    if (kind == ServerTaskKind.clean && input['dryRun'] is! bool) {
      throw StateError('clean must say dryRun explicitly');
    }
    return switch (kind) {
      ServerTaskKind.scan => runTypedOperation(
        log: log,
        send: (FetchPolicy fetch, ErrorPolicy errors) =>
            _client.mutate$TasksScan(
              Options$Mutation$TasksScan(
                variables: Variables$Mutation$TasksScan(
                  input: Input$ScanMetadataInput.fromJson(input),
                ),
                fetchPolicy: fetch,
                errorPolicy: errors,
                context: _exact,
              ),
            ),
        map: (Mutation$TasksScan m) => m.metadataScan,
      ),
      ServerTaskKind.generate => runTypedOperation(
        log: log,
        send: (FetchPolicy fetch, ErrorPolicy errors) =>
            _client.mutate$TasksGenerate(
              Options$Mutation$TasksGenerate(
                variables: Variables$Mutation$TasksGenerate(
                  input: Input$GenerateMetadataInput.fromJson(input),
                ),
                fetchPolicy: fetch,
                errorPolicy: errors,
                context: _exact,
              ),
            ),
        map: (Mutation$TasksGenerate m) => m.metadataGenerate,
      ),
      ServerTaskKind.autoTag => runTypedOperation(
        log: log,
        send: (FetchPolicy fetch, ErrorPolicy errors) =>
            _client.mutate$TasksAutoTag(
              Options$Mutation$TasksAutoTag(
                variables: Variables$Mutation$TasksAutoTag(
                  input: Input$AutoTagMetadataInput.fromJson(input),
                ),
                fetchPolicy: fetch,
                errorPolicy: errors,
                context: _exact,
              ),
            ),
        map: (Mutation$TasksAutoTag m) => m.metadataAutoTag,
      ),
      ServerTaskKind.clean => runTypedOperation(
        log: log,
        send: (FetchPolicy fetch, ErrorPolicy errors) =>
            _client.mutate$TasksClean(
              Options$Mutation$TasksClean(
                variables: Variables$Mutation$TasksClean(
                  input: Input$CleanMetadataInput.fromJson(input),
                ),
                fetchPolicy: fetch,
                errorPolicy: errors,
                context: _exact,
              ),
            ),
        map: (Mutation$TasksClean m) => m.metadataClean,
      ),
    };
  }

  /// Throws [StateError] unless [input]'s `paths` is exactly [scope]'s:
  /// absent for [WholeLibraryScope], the same non-empty list for
  /// [ChosenFoldersScope], every chosen folder inside [libraryFolders]
  /// (D107). ([start] also requires Clean's explicit `dryRun`.)
  static void checkScopeMatches(
    TaskScope scope,
    Map<String, Object> input, {
    required List<String> libraryFolders,
  }) {
    final Object? paths = input['paths'];
    switch (scope) {
      case WholeLibraryScope():
        if (input.containsKey('paths')) {
          throw StateError('whole-library task must not send paths');
        }
      case ChosenFoldersScope(:final List<String> folders):
        if (paths is! List<String> ||
            paths.isEmpty ||
            paths.length != folders.length ||
            <int>[for (int i = 0; i < folders.length; i++) i]
                .any((int i) => paths[i] != folders[i])) {
          throw StateError('chosen-folders task must send exactly its folders');
        }
        for (final String f in folders) {
          if (!_insideLibrary(
            f,
            libraryFolders,
            windows: serverIsWindows(libraryFolders),
          )) {
            throw StateError('chosen folder is outside the library');
          }
        }
    }
  }

  /// Asks the server to stop job [id] (no confirm, as in the web UI).
  Future<Result<bool>> stopJob(String id) => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) =>
        _client.mutate$TasksStopJob(
          Options$Mutation$TasksStopJob(
            variables: Variables$Mutation$TasksStopJob(id: id),
            fetchPolicy: fetch,
            errorPolicy: errors,
            context: _exact,
          ),
        ),
    map: (Mutation$TasksStopJob m) => m.stopJob,
  );

  /// How many files (not inside zip files) Stash tracks in [folder] or
  /// below it. Sent exactly as built ([SchemaCompatBypass]): a server that
  /// lacks a key must fail, not count something else.
  Future<Result<int>> countFiles(String folder, {bool? windows}) =>
      runTypedOperation(
        log: log,
        send: (FetchPolicy fetch, ErrorPolicy errors) =>
            _client.query$TasksCountFiles(
              Options$Query$TasksCountFiles(
                variables: Variables$Query$TasksCountFiles(
                  filter: Input$FileFilterType.fromJson(<String, dynamic>{
                    'path': <String, dynamic>{
                      'value': folderPathRegex(folder, windows: windows),
                      'modifier': 'MATCHES_REGEX',
                    },
                    'zip_file': <String, dynamic>{'modifier': 'IS_NULL'},
                  }),
                ),
                fetchPolicy: fetch,
                errorPolicy: errors,
                context: _exact,
              ),
            ),
        map: (Query$TasksCountFiles q) => q.findFiles.count,
      );

  /// D105 r4 B1: what Stash's path filter for [folder] reaches (scenes,
  /// images, galleries), against how much of it lies inside [folder]
  /// ([folderPathRegex]). The filter is Stash's own, as Auto tag and
  /// Generate build it (`task_autotag.go`, `scene.FilterFromPaths`):
  /// `path EQUALS "<folder><sep>%"`, the separator added only when missing; a SQL
  /// `LIKE`, so `_` and `%` in a name are wildcards and ASCII case is
  /// ignored. [unorganizedOnly] adds Auto tag's `organized: false`.
  ///
  /// Cost: one request, six counts (each one pass over the files table).
  Future<Result<MediaReach>> reachMedia(
    String folder, {
    required bool windows,
    bool unorganizedOnly = false,
  }) {
    Map<String, dynamic> filter({required bool inside}) => <String, dynamic>{
      'path': <String, dynamic>{
        'value': stashPathLike(folder, windows: windows),
        'modifier': 'EQUALS',
      },
      if (unorganizedOnly) 'organized': false,
      if (inside)
        'AND': <String, dynamic>{
          'path': <String, dynamic>{
            'value': folderPathRegex(folder, windows: windows),
            'modifier': 'MATCHES_REGEX',
          },
        },
    };
    return runTypedOperation(
      log: log,
      send: (FetchPolicy fetch, ErrorPolicy errors) =>
          _client.query$TasksReachMedia(
            Options$Query$TasksReachMedia(
              variables: Variables$Query$TasksReachMedia(
                scenes: Input$SceneFilterType.fromJson(filter(inside: false)),
                scenesInside: Input$SceneFilterType.fromJson(
                  filter(inside: true),
                ),
                images: Input$ImageFilterType.fromJson(filter(inside: false)),
                imagesInside: Input$ImageFilterType.fromJson(
                  filter(inside: true),
                ),
                galleries: Input$GalleryFilterType.fromJson(
                  filter(inside: false),
                ),
                galleriesInside: Input$GalleryFilterType.fromJson(
                  filter(inside: true),
                ),
              ),
              fetchPolicy: fetch,
              errorPolicy: errors,
              context: _exact,
            ),
          ),
      map: (Query$TasksReachMedia q) => MediaReach(
        scenes: q.scenes.count,
        scenesInside: q.scenesInside.count,
        images: q.images.count,
        imagesInside: q.imagesInside.count,
        galleries: q.galleries.count,
        galleriesInside: q.galleriesInside.count,
      ),
    );
  }

  /// D105 r4 P3-2 / r5 P1-B: the files inside [folder] (the exact regex),
  /// how many of them Stash's Clean reaches when [folder] is a chosen path
  /// (`pkg/sqlite/file.go` `allInPaths`: `LIKE "<folder><sep>%"` with the
  /// separator always added, or the folder itself), and how many files
  /// that filter reaches in all ([FileReach.like], look-alike folders
  /// included). Fewer reached than exact means a chosen-folder Clean
  /// cannot see inside it (a trailing separator, a drive root, forward
  /// slashes on Windows); more `like` than exact means it also reaches
  /// folders that were not chosen.
  ///
  /// r7 P2-A: the folder counts use `findFolders`, which Stash has only from
  /// v0.29.0; with [withFolders] false (older servers) only files are
  /// counted and the folder counts read 0 / 0.
  Future<Result<FileReach>> reachFiles(
    String folder, {
    required bool windows,
    bool withFolders = true,
  }) async {
    final Map<String, dynamic> exact = <String, dynamic>{
      'path': <String, dynamic>{
        'value': folderPathRegex(folder, windows: windows),
        'modifier': 'MATCHES_REGEX',
      },
    };
    final Map<String, dynamic> like = <String, dynamic>{
      'path': <String, dynamic>{
        'value': stashPathLike(folder, windows: windows, alwaysSeparator: true),
        'modifier': 'EQUALS',
      },
    };
    final Result<({int exact, int reached, int like})> files =
        await runTypedOperation(
          log: log,
          send: (FetchPolicy fetch, ErrorPolicy errors) =>
              _client.query$TasksReachFiles(
                Options$Query$TasksReachFiles(
                  variables: Variables$Query$TasksReachFiles(
                    exact: Input$FileFilterType.fromJson(exact),
                    reached: Input$FileFilterType.fromJson(<String, dynamic>{
                      ...like,
                      'AND': exact,
                    }),
                    like: Input$FileFilterType.fromJson(like),
                  ),
                  fetchPolicy: fetch,
                  errorPolicy: errors,
                  context: _exact,
                ),
              ),
          map: (Query$TasksReachFiles q) => (
            exact: q.exact.count,
            reached: q.reached.count,
            like: q.like.count,
          ),
        );
    final ({int exact, int reached, int like}) f;
    switch (files) {
      case Err<({int exact, int reached, int like})>(:final Failure failure):
        return Err<FileReach>(failure);
      case Ok<({int exact, int reached, int like})>(:final value):
        f = value;
    }
    if (!withFolders) {
      return Ok<FileReach>((
        exact: f.exact,
        reached: f.reached,
        like: f.like,
        foldersExact: 0,
        foldersLike: 0,
      ));
    }
    final Result<({int exact, int like})> folders = await runTypedOperation(
      log: log,
      send: (FetchPolicy fetch, ErrorPolicy errors) =>
          _client.query$TasksReachFolders(
            Options$Query$TasksReachFolders(
              variables: Variables$Query$TasksReachFolders(
                foldersExact: Input$FolderFilterType.fromJson(<String, dynamic>{
                  ...like,
                  'AND': exact,
                }),
                foldersLike: Input$FolderFilterType.fromJson(like),
              ),
              fetchPolicy: fetch,
              errorPolicy: errors,
              context: _exact,
            ),
          ),
      map: (Query$TasksReachFolders q) =>
          (exact: q.foldersExact.count, like: q.foldersLike.count),
    );
    return switch (folders) {
      Err<({int exact, int like})>(:final Failure failure) => Err<FileReach>(
        failure,
      ),
      Ok<({int exact, int like})>(:final value) => Ok<FileReach>((
        exact: f.exact,
        reached: f.reached,
        like: f.like,
        foldersExact: value.exact,
        foldersLike: value.like,
      )),
    };
  }

  /// Stash's own `LIKE` value for [folder]: the folder, the server's
  /// separator (only when missing, unless [alwaysSeparator], as Clean
  /// does), then `%`. Nothing is escaped: it must reach what Stash reaches.
  static String stashPathLike(
    String folder, {
    required bool windows,
    bool alwaysSeparator = false,
  }) {
    final String sep = windows ? r'\' : '/';
    return alwaysSeparator || !folder.endsWith(sep)
        ? '$folder$sep%'
        : '$folder%';
  }

  /// A regex (Go RE2) matching every path inside [folder]: anchored at the
  /// start, the folder's own spelling escaped, then a separator. On a
  /// Windows server ([windows]; when null, guessed from [folder]: drive
  /// letter, UNC or any backslash) paths match without case and with either
  /// slash, as the server's file system does.
  static String folderPathRegex(String folder, {bool? windows}) {
    final bool win =
        windows ??
        (folder.contains('\\') || RegExp(r'^[A-Za-z]:').hasMatch(folder));
    String f = win ? folder.replaceAll('/', '\\') : folder;
    final String sep = win ? '\\' : '/';
    while (f.length > 1 && f.endsWith(sep)) {
      f = f.substring(0, f.length - 1);
    }
    final StringBuffer out = StringBuffer(win ? '(?i)^' : '^');
    for (final int c in f.codeUnits) {
      final String ch = String.fromCharCode(c);
      if (win && (ch == '\\' || ch == '/')) {
        out.write(r'[\\/]');
      } else if (r'\.+*?()|[]{}^$'.contains(ch)) {
        out.write('\\$ch');
      } else {
        out.write(ch);
      }
    }
    // A root (C:\ or /) already ends in its separator.
    final bool root =
        f == '/' || (win && RegExp(r'^[A-Za-z]:\\?$').hasMatch(f));
    if (!root || (win && !f.endsWith('\\'))) {
      out.write(win ? r'[\\/]' : '/');
    }
    return out.toString();
  }

  /// Saves [values] as `ui.taskDefaults.<key>` with a partial UI update the
  /// server deep-merges; nothing else in the UI settings changes.
  Future<Result<void>> saveTaskDefaults(
    String key,
    Map<String, Object> values,
  ) => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) =>
        _client.mutate$TasksSaveDefaults(
          Options$Mutation$TasksSaveDefaults(
            variables: Variables$Mutation$TasksSaveDefaults(
              partial: <String, dynamic>{
                'taskDefaults': <String, dynamic>{key: values},
              },
            ),
            fetchPolicy: fetch,
            errorPolicy: errors,
            context: _exact,
          ),
        ),
    map: (Mutation$TasksSaveDefaults _) {},
  );
}

/// D107: [path] is one of [roots] or inside one. The same normalized rules
/// as the feature's `isInsideLibrary` (Windows-like paths compared without
/// case and with either slash; no trailing separator; `/data/video` is not
/// inside `/data/videos`).
bool _insideLibrary(String path, List<String> roots, {required bool windows}) {
  String norm(String p) {
    final bool win = windows;
    String n = win ? p.replaceAll('/', r'\').toLowerCase() : p;
    final String sep = win ? r'\' : '/';
    if (win && RegExp(r'^[a-z]:$').hasMatch(n)) return '$n$sep';
    while (n.length > 1 && n.endsWith(sep)) {
      final String cut = n.substring(0, n.length - 1);
      if (win && (RegExp(r'^[a-z]:$').hasMatch(cut) || cut == sep)) break;
      n = cut;
    }
    return n;
  }

  if (path.trim().isEmpty) return false;
  // Never a . or .. segment (server listings never produce them).
  if (path
      .split(RegExp(r'[\\/]'))
      .any((String seg) => seg == '.' || seg == '..')) {
    return false;
  }
  final String c = norm(path);
  for (final String root in roots) {
    if (root.trim().isEmpty) continue;
    final String r = norm(root);
    if (c == r) return true;
    final String sep = windows ? r'\' : '/';
    if (c.startsWith(r.endsWith(sep) ? r : '$r$sep')) return true;
  }
  return false;
}
