/// Server tasks (D94, D105): Scan, Generate, Auto tag and Clean as the
/// Stash web UI (v0.31.1, `Settings/Tasks/*.tsx`) runs them.
library;

/// The four tasks the app offers, in the web UI's order.
enum ServerTaskKind {
  scan('metadataScan', 'ScanMetadataInput', 'scan'),
  generate('metadataGenerate', 'GenerateMetadataInput', 'generate'),
  autoTag('metadataAutoTag', 'AutoTagMetadataInput', 'autoTag'),
  clean('metadataClean', 'CleanMetadataInput', null);

  const ServerTaskKind(this.mutation, this.inputType, this.defaultsKey);

  /// Mutation root field that queues the task.
  final String mutation;

  /// Input object type of that mutation.
  final String inputType;

  /// Key under `ui.taskDefaults` / `configuration.defaults`; null for
  /// Clean, whose options the web UI never saves.
  final String? defaultsKey;
}

/// One switch of a task, as the web UI lists it.
class TaskSwitchDef {
  const TaskSwitchDef(
    this.key, {
    this.on = false,
    this.parent,
    this.advanced = false,
  });

  /// Input field (and saved-default key).
  final String key;

  /// The web UI's built-in default.
  final bool on;

  /// A switch that only works with [parent] on (shown indented, off
  /// while [parent] is off), as in the web UI.
  final String? parent;

  /// Shown by the web UI only in its Advanced mode; the app always shows
  /// it (D105.2).
  final bool advanced;
}

/// Every switch per task, in the web UI's order with its defaults
/// (`ScanOptions.tsx`, `GenerateOptions.tsx`, `LibraryTasks.tsx` auto tag,
/// `DataManagementTasks.tsx` clean).
const Map<ServerTaskKind, List<TaskSwitchDef>> taskSwitchCatalog =
    <ServerTaskKind, List<TaskSwitchDef>>{
      ServerTaskKind.scan: <TaskSwitchDef>[
        TaskSwitchDef('scanGenerateCovers', on: true),
        TaskSwitchDef('scanGeneratePreviews'),
        TaskSwitchDef(
          'scanGenerateImagePreviews',
          parent: 'scanGeneratePreviews',
          advanced: true,
        ),
        TaskSwitchDef('scanGenerateSprites'),
        TaskSwitchDef('scanGeneratePhashes'),
        TaskSwitchDef('scanGenerateThumbnails'),
        TaskSwitchDef('scanGenerateImagePhashes'),
        TaskSwitchDef('scanGenerateClipPreviews'),
        TaskSwitchDef('rescan'),
      ],
      ServerTaskKind.generate: <TaskSwitchDef>[
        TaskSwitchDef('covers', on: true),
        TaskSwitchDef('previews', on: true),
        TaskSwitchDef('imagePreviews', parent: 'previews', advanced: true),
        TaskSwitchDef('sprites', on: true),
        TaskSwitchDef('markers', on: true),
        TaskSwitchDef('markerImagePreviews', parent: 'markers', advanced: true),
        TaskSwitchDef('markerScreenshots'),
        TaskSwitchDef('transcodes', advanced: true),
        TaskSwitchDef('phashes', on: true),
        TaskSwitchDef('interactiveHeatmapsSpeeds'),
        TaskSwitchDef('clipPreviews'),
        TaskSwitchDef('imageThumbnails'),
        TaskSwitchDef('imagePhashes'),
        TaskSwitchDef('overwrite'),
      ],
      ServerTaskKind.autoTag: <TaskSwitchDef>[
        TaskSwitchDef('performers', on: true),
        TaskSwitchDef('studios', on: true),
        TaskSwitchDef('tags', on: true),
      ],
      ServerTaskKind.clean: <TaskSwitchDef>[
        TaskSwitchDef('ignoreZipFileContents'),
        TaskSwitchDef('dryRun'),
      ],
    };

/// Built-in switch values of [kind] (the web UI's defaults).
Map<String, bool> builtInSwitches(ServerTaskKind kind) => <String, bool>{
  for (final TaskSwitchDef d in taskSwitchCatalog[kind]!) d.key: d.on,
};

/// Which folders a task runs on. There is no default: the user picks
/// [WholeLibraryScope] or [ChosenFoldersScope] explicitly (D105.4), and a
/// chosen-folders scope can never be empty.
sealed class TaskScope {
  const TaskScope();

  /// The `paths` input: null (not sent) for the whole library, the chosen
  /// folders otherwise.
  List<String>? get paths;

  /// Number of folders named, null for the whole library.
  int? get folderCount;
}

/// Every library folder: the mutation is sent without `paths`, exactly as
/// the web UI's plain "Scan" / "Clean…" buttons. Only created from the
/// user's explicit "Whole library" choice.
final class WholeLibraryScope extends TaskScope {
  const WholeLibraryScope();

  @override
  List<String>? get paths => null;

  @override
  int? get folderCount => null;

  @override
  bool operator ==(Object other) => other is WholeLibraryScope;

  @override
  int get hashCode => 0;
}

/// Folders the user added. At least one, none blank; duplicates dropped,
/// order kept. Throws [ArgumentError] otherwise, in release builds too: an
/// empty folder list would read as "whole library" on the server.
final class ChosenFoldersScope extends TaskScope {
  factory ChosenFoldersScope(Iterable<String> folders) {
    final List<String> list = <String>[];
    for (final String f in folders) {
      if (f.trim().isEmpty) {
        throw ArgumentError.value(f, 'folders', 'blank folder');
      }
      if (!list.contains(f)) list.add(f);
    }
    if (list.isEmpty) {
      throw ArgumentError.value(
        folders,
        'folders',
        'a chosen-folders scope needs at least one folder',
      );
    }
    return ChosenFoldersScope._(List<String>.unmodifiable(list));
  }

  const ChosenFoldersScope._(this.folders);

  final List<String> folders;

  @override
  List<String> get paths => folders;

  @override
  int get folderCount => folders.length;

  @override
  bool operator ==(Object other) =>
      other is ChosenFoldersScope &&
      other.folders.length == folders.length &&
      <int>[for (int i = 0; i < folders.length; i++) i]
          .every((int i) => other.folders[i] == folders[i]);

  @override
  int get hashCode => Object.hashAll(folders);
}

/// The server's preview settings (Generate sends them as
/// `previewOptions`, read when the task starts, as the web UI does).
class PreviewSettings {
  const PreviewSettings({
    required this.segments,
    required this.segmentDuration,
    required this.excludeStart,
    required this.excludeEnd,
    required this.preset,
  });

  final int segments;
  final double segmentDuration;
  final String excludeStart;
  final String excludeEnd;

  /// Preset name as the server spells it (`slow`).
  final String preset;

  /// The `GeneratePreviewOptionsInput` value.
  Map<String, Object> toInput() => <String, Object>{
    'previewSegments': segments,
    'previewSegmentDuration': segmentDuration,
    'previewExcludeStart': excludeStart,
    'previewExcludeEnd': excludeEnd,
    'previewPreset': preset,
  };

  /// Nothing cut from the start or end ("0", "0%", "" or "0s").
  bool get excludesNothing => _zero(excludeStart) && _zero(excludeEnd);

  static bool _zero(String v) {
    final String t = v.trim().replaceAll(RegExp(r'[%s]'), '');
    return t.isEmpty || (double.tryParse(t) ?? 1) == 0;
  }
}

/// What the task pages read from the server when they open.
class TaskServerConfig {
  const TaskServerConfig({
    required this.libraryFolders,
    required this.preview,
    required this.logLevel,
    required this.ui,
    this.configDefaults = const <ServerTaskKind, Map<String, bool>>{},
  });

  /// `general.stashes` paths, in the server's order.
  final List<String> libraryFolders;
  final PreviewSettings preview;

  /// `general.logLevel` (Trace, Debug, Info, Warning, Error).
  final String logLevel;

  /// The server's UI configuration (holds `taskDefaults`).
  final Map<String, dynamic> ui;

  /// `configuration.defaults.X` as switch values (older servers saved
  /// task options there); absent when the server has none.
  final Map<ServerTaskKind, Map<String, bool>> configDefaults;

  /// Whether the server logs Info lines (the Clean check reads them).
  bool get logsInfo {
    final String v = logLevel.trim().toLowerCase();
    return v == 'trace' || v == 'debug' || v == 'info' || v.isEmpty;
  }
}

/// D105 r4 P3-3: whether the server runs Windows, decided once from its
/// library folders (a drive letter or a UNC share), never per path: on a
/// Linux server a backslash is an ordinary character in a folder name.
bool serverIsWindows(List<String> libraryFolders) => libraryFolders.any(
  (String f) => RegExp(r'^[A-Za-z]:').hasMatch(f) || f.startsWith(r'\'),
);

/// D105 r4 B1: for one chosen folder, how many items Stash's own path
/// filter (`path EQUALS "<folder><sep>%"`, a SQL `LIKE` where `_` and `%`
/// are wildcards and, on most servers, case is ignored) reaches, and how
/// many of those really lie inside the folder (the exact regex).
class MediaReach {
  const MediaReach({
    required this.scenes,
    required this.scenesInside,
    required this.images,
    required this.imagesInside,
    required this.galleries,
    required this.galleriesInside,
  });

  final int scenes;
  final int scenesInside;
  final int images;
  final int imagesInside;
  final int galleries;
  final int galleriesInside;

  /// Whether Stash would include items from folders that were not chosen.
  /// Each kind is compared on its own (r5 P3-1): a difference on one kind
  /// can never hide one on another. A negative difference (counts that do
  /// not add up, e.g. items added between the sub-queries) counts too.
  bool get reachesOutside =>
      scenes != scenesInside ||
      images != imagesInside ||
      galleries != galleriesInside;

  /// The same for scenes and images only (what Generate works on).
  bool get reachesOutsideScenesImages =>
      scenes != scenesInside || images != imagesInside;
}

/// D105 r5 P1-B: files inside a chosen folder (`exact`), those of them
/// Stash's Clean filter reaches (`reached`), and all files that filter
/// reaches (`like`, look-alike folders included); r6 P3-3: the same for
/// folder rows (`foldersExact`, `foldersLike`), which Clean's folder pass
/// removes together with their folder-based galleries.
typedef FileReach = ({
  int exact,
  int reached,
  int like,
  int foldersExact,
  int foldersLike,
});

/// Whether Stash's Clean filter reaches files or folders outside the
/// chosen folder.
bool fileReachWider(FileReach r) =>
    r.like != r.exact || r.foldersLike != r.foldersExact;
