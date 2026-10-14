import 'package:freezed_annotation/freezed_annotation.dart';

part 'server_info.freezed.dart';

/// Server build identity from the `version` query (A4/A8/A9).
@freezed
abstract class ServerVersionInfo with _$ServerVersionInfo {
  const factory ServerVersionInfo({
    /// e.g. `v0.31.1`; null on dev builds of Stash.
    required String? version,
    required String hash,
    required String buildTime,
  }) = _ServerVersionInfo;
}

/// Where the server is in its own setup life cycle (A6/A7).
enum ServerSetupState { ok, setupRequired, migrationRequired, unknown }

/// `systemStatus` mapped to domain terms.
@freezed
abstract class SystemStatusInfo with _$SystemStatusInfo {
  const factory SystemStatusInfo({
    required ServerSetupState state,
    required int appSchema,
    int? databaseSchema,
    required String os,
  }) = _SystemStatusInfo;
}

/// One installed server plugin (for plugin capability detection).
@freezed
abstract class PluginSummary with _$PluginSummary {
  const factory PluginSummary({
    required String id,
    required String name,
    required bool enabled,
  }) = _PluginSummary;
}

/// The subset of server configuration the app reads (general / interface /
/// defaults / ui). Secret fields (API key, username, password, stash-box
/// keys) are never fetched.
@freezed
abstract class ServerConfigSnapshot with _$ServerConfigSnapshot {
  const factory ServerConfigSnapshot({
    /// Empty when deleted files are removed permanently.
    @Default('') String trashPath,

    /// Server enum name, e.g. `FULL_HD`; null when unset.
    String? maxStreamingTranscodeSize,
    @Default(false) bool createGalleriesFromFolders,
    @Default(<String>[]) List<String> stashBoxEndpoints,
    @Default(false) bool sfwContentMode,
    @Default(<String>[]) List<String> menuItems,
    @Default(false) bool showStudioAsText,
    String? language,
    @Default(false) bool disableCustomizations,
    @Default(false) bool deleteFileDefault,
    @Default(false) bool deleteGeneratedDefault,

    /// Free-form `configuration.ui` map (front page rows, rating system,
    /// ...). Kept raw; readers must tolerate unknown or missing keys.
    @Default(<String, dynamic>{}) Map<String, dynamic> ui,
    @Default(<PluginSummary>[]) List<PluginSummary> plugins,
  }) = _ServerConfigSnapshot;
}

/// Library totals from the `stats` query.
@freezed
abstract class LibraryStats with _$LibraryStats {
  const factory LibraryStats({
    required int sceneCount,
    required double scenesSizeBytes,
    required double scenesDurationSeconds,
    required int imageCount,
    required double imagesSizeBytes,
    required int galleryCount,
    required int performerCount,
    required int studioCount,
    required int groupCount,
    required int tagCount,
    required int totalOCount,
    required double totalPlayDurationSeconds,
    required int totalPlayCount,
    required int scenesPlayed,
  }) = _LibraryStats;
}
