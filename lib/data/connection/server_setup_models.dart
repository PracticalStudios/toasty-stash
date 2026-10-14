/// Domain models of the Stash server's own setup and migration (P5.6,
/// rows A6/A7; D12/O2). Plain Dart: widgets and controllers never see
/// generated GraphQL types.
library;

/// `systemStatus.status`: whether the server still needs its first-run
/// setup, a database migration, or is ready.
enum ServerSystemStatus { setup, needsMigration, ok, unknown }

/// What the setup and migration steps need to know about the server.
class ServerSetupStatus {
  const ServerSetupStatus({
    required this.status,
    this.appSchema,
    this.databaseSchema,
    this.databasePath = '',
    this.configPath = '',
    this.os = '',
    this.workingDir = '',
    this.homeDir = '',
    this.ffmpegPath = '',
    this.ffprobePath = '',
    this.fixedDatabasePath = '',
    this.fixedGeneratedPath = '',
    this.fixedCachePath = '',
    this.fixedBlobsPath = '',
  });

  final ServerSystemStatus status;

  /// Database schema this Stash build needs.
  final int? appSchema;

  /// Schema of the existing database (older when a migration is needed).
  final int? databaseSchema;
  final String databasePath;

  /// Config file the server was told to use (`--config`); empty when it
  /// will pick the location during setup.
  final String configPath;

  /// Server operating system (`windows`, `linux`, `darwin`, ...).
  final String os;
  final String workingDir;
  final String homeDir;
  final String ffmpegPath;
  final String ffprobePath;

  /// Paths fixed by the server's environment; the setup cannot change
  /// them (the web UI shows them read-only). Empty when not fixed.
  final String fixedDatabasePath;
  final String fixedGeneratedPath;
  final String fixedCachePath;
  final String fixedBlobsPath;

  bool get isWindows => os == 'windows';

  /// Path separator on the server (not on this device).
  String get separator => isWindows ? r'\' : '/';

  /// ffmpeg or ffprobe is missing on the server.
  bool get ffmpegMissing => ffmpegPath.isEmpty || ffprobePath.isEmpty;

  /// The server was started with a specific config file.
  bool get hasFixedConfig => configPath.isNotEmpty;

  /// A macOS app bundle runs with `/` as its working folder, where the
  /// config cannot be stored (web UI rule).
  bool get workingDirUnusable => os == 'darwin' && workingDir == '/';

  /// Joins [parts] with the server's separator, without doubling it.
  String join(String a, String b) {
    if (a.isEmpty) return b;
    final String s = separator;
    final bool endsWithSep = a.endsWith('/') || a.endsWith(r'\');
    return endsWithSep ? '$a$b' : '$a$s$b';
  }

  /// Folder part of [path] on the server.
  String dirOf(String path) {
    final int at = path.lastIndexOf(separator);
    return at < 0 ? path : path.substring(0, at);
  }

  /// Last part of [path] (either separator).
  static String baseName(String path) {
    final List<String> parts = path.split(RegExp(r'[\\/]'));
    return parts.isEmpty ? path : parts.last;
  }

  /// The server's `.stash` folder in its user's home.
  String get homeStashDir => join(
    homeDir.isNotEmpty ? homeDir : (isWindows ? '%USERPROFILE%' : r'$HOME'),
    '.stash',
  );
}

/// One library folder of the setup (`StashConfigInput`).
class LibraryFolder {
  const LibraryFolder(
    this.path, {
    this.excludeVideo = false,
    this.excludeImage = false,
  });

  final String path;
  final bool excludeVideo;
  final bool excludeImage;

  LibraryFolder copyWith({bool? excludeVideo, bool? excludeImage}) =>
      LibraryFolder(
        path,
        excludeVideo: excludeVideo ?? this.excludeVideo,
        excludeImage: excludeImage ?? this.excludeImage,
      );

  @override
  bool operator ==(Object other) =>
      other is LibraryFolder &&
      other.path == path &&
      other.excludeVideo == excludeVideo &&
      other.excludeImage == excludeImage;

  @override
  int get hashCode => Object.hash(path, excludeVideo, excludeImage);
}

/// Everything the `setup` mutation sends (`SetupInput`). Empty paths mean
/// "the default, next to the config file".
class ServerSetupPlan {
  const ServerSetupPlan({
    this.configLocation = '',
    this.folders = const <LibraryFolder>[],
    this.sfwContentMode = false,
    this.databaseFile = '',
    this.generatedLocation = '',
    this.cacheLocation = '',
    this.storeBlobsInDatabase = false,
    this.blobsLocation = '',
  });

  /// '' = `<home>/.stash/config.yml`; `config.yml` = the server's working
  /// folder; or the config file the server was started with.
  final String configLocation;
  final List<LibraryFolder> folders;
  final bool sfwContentMode;
  final String databaseFile;
  final String generatedLocation;
  final String cacheLocation;
  final bool storeBlobsInDatabase;

  /// Ignored (sent empty) when blobs are stored in the database.
  final String blobsLocation;

  ServerSetupPlan copyWith({
    String? configLocation,
    List<LibraryFolder>? folders,
    bool? sfwContentMode,
    String? databaseFile,
    String? generatedLocation,
    String? cacheLocation,
    bool? storeBlobsInDatabase,
    String? blobsLocation,
  }) => ServerSetupPlan(
    configLocation: configLocation ?? this.configLocation,
    folders: folders ?? this.folders,
    sfwContentMode: sfwContentMode ?? this.sfwContentMode,
    databaseFile: databaseFile ?? this.databaseFile,
    generatedLocation: generatedLocation ?? this.generatedLocation,
    cacheLocation: cacheLocation ?? this.cacheLocation,
    storeBlobsInDatabase: storeBlobsInDatabase ?? this.storeBlobsInDatabase,
    blobsLocation: blobsLocation ?? this.blobsLocation,
  );
}

/// A folder listing from the server's folder browser (`directory`).
class ServerDirectory {
  const ServerDirectory({
    required this.path,
    this.parent,
    this.directories = const <String>[],
  });

  final String path;

  /// Folder above; null at a root.
  final String? parent;

  /// Full paths of the sub-folders.
  final List<String> directories;
}

/// State of a server job (migration, ffmpeg download).
enum ServerJobState { queued, running, finished, failed, cancelled }

/// One reading of a server job's progress.
class ServerJobProgress {
  const ServerJobProgress({
    required this.state,
    this.progress,
    this.subTasks = const <String>[],
    this.description = '',
    this.error,
  });

  final ServerJobState state;

  /// 0..1 when the server reports it.
  final double? progress;
  final List<String> subTasks;
  final String description;

  /// The server's error text for a failed job.
  final String? error;

  bool get isDone =>
      state == ServerJobState.finished ||
      state == ServerJobState.failed ||
      state == ServerJobState.cancelled;
}
