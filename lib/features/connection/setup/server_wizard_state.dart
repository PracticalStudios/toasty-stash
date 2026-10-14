import '../../../data/connection/server_setup_models.dart';

/// Where the new server keeps its config file (web UI welcome step).
enum ConfigPlace {
  /// `<home>/.stash/config.yml` on the server.
  homeFolder,

  /// `config.yml` in the server's working folder.
  workingFolder,

  /// The config file the server was started with (`--config`).
  fixed,
}

/// Choices made in the server-setup and migration branch (P5.6, A6/A7).
class ServerWizardState {
  const ServerWizardState({
    required this.status,
    this.configPlace = ConfigPlace.homeFolder,
    this.plan = const ServerSetupPlan(),
    this.downloadFFmpeg = true,
    this.backupEnabled = true,
    this.backupPath = '',
    this.job,
  });

  /// The server as last read.
  final ServerSetupStatus status;
  final ConfigPlace configPlace;
  final ServerSetupPlan plan;

  /// Download ffmpeg after setup (offered only when it is missing).
  final bool downloadFFmpeg;

  /// Back up the database before migrating.
  final bool backupEnabled;
  final String backupPath;

  /// Progress of the running migration.
  final ServerJobProgress? job;

  /// Starts a wizard for [status]: the fixed config file when the server
  /// has one, and the default backup name for a migration.
  factory ServerWizardState.start(ServerSetupStatus status, {DateTime? now}) =>
      ServerWizardState(
        status: status,
        configPlace: status.hasFixedConfig
            ? ConfigPlace.fixed
            : ConfigPlace.homeFolder,
        plan: ServerSetupPlan(configLocation: status.configPath),
        backupPath: defaultBackupPath(status, now ?? DateTime.now()),
      );

  /// `<database file name>.<schema>.<yyyyMMdd_HHmmss>`, like the web UI;
  /// the server puts it next to the database.
  static String defaultBackupPath(ServerSetupStatus s, DateTime now) {
    final String db = ServerSetupStatus.baseName(s.databasePath);
    if (db.isEmpty) return '';
    String two(int v) => v.toString().padLeft(2, '0');
    final DateTime u = now.toUtc();
    final String stamp =
        '${u.year}${two(u.month)}${two(u.day)}_'
        '${two(u.hour)}${two(u.minute)}${two(u.second)}';
    return '$db.${s.databaseSchema ?? 0}.$stamp';
  }

  /// `configLocation` sent to `setup`.
  String get configLocation => switch (configPlace) {
    ConfigPlace.fixed => status.configPath,
    ConfigPlace.workingFolder => 'config.yml',
    ConfigPlace.homeFolder => '',
  };

  /// Where the config file will end up.
  String get configFile => switch (configPlace) {
    ConfigPlace.fixed => status.configPath,
    ConfigPlace.workingFolder => status.join(status.workingDir, 'config.yml'),
    ConfigPlace.homeFolder => status.join(status.homeStashDir, 'config.yml'),
  };

  String get _configDir => status.dirOf(configFile);

  String _resolved(String chosen, String fixed, String defaultName) {
    if (fixed.isNotEmpty) return fixed;
    if (chosen.trim().isNotEmpty) return chosen.trim();
    return status.join(_configDir, defaultName);
  }

  /// The paths the summary shows (chosen, fixed by the server, or the
  /// default next to the config file).
  String get databaseFile =>
      _resolved(plan.databaseFile, status.fixedDatabasePath, 'stash-go.sqlite');
  String get generatedFolder =>
      _resolved(plan.generatedLocation, status.fixedGeneratedPath, 'generated');
  String get cacheFolder =>
      _resolved(plan.cacheLocation, status.fixedCachePath, 'cache');

  /// Null when blobs are stored in the database.
  String? get blobsFolder => plan.storeBlobsInDatabase
      ? null
      : _resolved(plan.blobsLocation, status.fixedBlobsPath, 'blobs');

  /// The plan exactly as `setup` receives it.
  ServerSetupPlan get planToSend =>
      plan.copyWith(configLocation: configLocation);

  ServerWizardState copyWith({
    ServerSetupStatus? status,
    ConfigPlace? configPlace,
    ServerSetupPlan? plan,
    bool? downloadFFmpeg,
    bool? backupEnabled,
    String? backupPath,
    ServerJobProgress? job,
    bool clearJob = false,
  }) => ServerWizardState(
    status: status ?? this.status,
    configPlace: configPlace ?? this.configPlace,
    plan: plan ?? this.plan,
    downloadFFmpeg: downloadFFmpeg ?? this.downloadFFmpeg,
    backupEnabled: backupEnabled ?? this.backupEnabled,
    backupPath: backupPath ?? this.backupPath,
    job: clearJob ? null : (job ?? this.job),
  );
}
