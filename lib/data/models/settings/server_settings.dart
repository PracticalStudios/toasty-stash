import 'dart:convert';

/// Which `configure*` mutation writes a server setting (H1, H12).
///
/// [ui] settings live in the free-form `ui` map and are written one key at a
/// time through `configureUISetting` (dot-separated key path).
enum SettingTarget { general, interface, dlna, scraping, defaults, ui }

/// A snapshot of the server's configuration as plain JSON values, read from
/// the `SettingsConfiguration` query (secret fields are never part of it).
///
/// Values are addressed by `(target, dotted path)` — the same address a
/// write uses — so a setting is read and written through one description.
/// Unknown or missing fields read as null (tolerant deserialization,
/// INFORMATION-ARCHITECTURE §7).
class ServerSettings {
  ServerSettings(Map<String, Object?> sections)
    : _sections = _freeze(sections) as Map<String, Object?>;

  /// Builds from the `configuration` object of the query response.
  factory ServerSettings.fromConfigurationJson(Map<String, dynamic> config) {
    Map<String, Object?> section(String key) => config[key] is Map
        ? Map<String, Object?>.from(config[key] as Map)
        : <String, Object?>{};
    return ServerSettings(<String, Object?>{
      'general': section('general'),
      'interface': section('interface'),
      'dlna': section('dlna'),
      'scraping': section('scraping'),
      'defaults': section('defaults'),
      'ui': section('ui'),
    });
  }

  final Map<String, Object?> _sections;

  static String sectionKey(SettingTarget target) => switch (target) {
    SettingTarget.general => 'general',
    SettingTarget.interface => 'interface',
    SettingTarget.dlna => 'dlna',
    SettingTarget.scraping => 'scraping',
    SettingTarget.defaults => 'defaults',
    SettingTarget.ui => 'ui',
  };

  /// The raw value at [path] (dot-separated) inside [target], or null.
  Object? valueAt(SettingTarget target, String path) {
    Object? node = _sections[sectionKey(target)];
    for (final String part in path.split('.')) {
      if (node is! Map) return null;
      node = node[part];
    }
    return node;
  }

  /// Library folders (`general.stashes`).
  List<LibraryPath> get libraryPaths {
    final Object? raw = valueAt(SettingTarget.general, 'stashes');
    if (raw is! List) return const <LibraryPath>[];
    return <LibraryPath>[
      for (final Object? item in raw)
        if (item is Map) LibraryPath.fromJson(item),
    ];
  }

  /// Stash-box instances without their API keys.
  List<StashBoxEntry> get stashBoxes {
    final Object? raw = valueAt(SettingTarget.general, 'stashBoxes');
    if (raw is! List) return const <StashBoxEntry>[];
    return <StashBoxEntry>[
      for (final Object? item in raw)
        if (item is Map) StashBoxEntry.fromJson(item),
    ];
  }

  /// A copy with [value] written at [path] (used for read-back checks and
  /// tests; the server remains the source of truth).
  ServerSettings withValue(SettingTarget target, String path, Object? value) {
    final Map<String, Object?> copy =
        jsonDecode(jsonEncode(_sections)) as Map<String, Object?>;
    Map<String, Object?> node =
        (copy[sectionKey(target)] ??= <String, Object?>{})
            as Map<String, Object?>;
    final List<String> parts = path.split('.');
    for (final String part in parts.take(parts.length - 1)) {
      node =
          (node[part] is Map<String, Object?>
                  ? node[part]
                  : (node[part] = <String, Object?>{}))
              as Map<String, Object?>;
    }
    node[parts.last] = value;
    return ServerSettings(copy);
  }

  static Object? _freeze(Object? value) {
    if (value is Map) {
      return Map<String, Object?>.unmodifiable(<String, Object?>{
        for (final MapEntry<Object?, Object?> e in value.entries)
          e.key.toString(): _freeze(e.value),
      });
    }
    if (value is List) return List<Object?>.unmodifiable(value.map(_freeze));
    return value;
  }
}

/// JSON-level equality used to decide whether an edit differs from the
/// server value and whether a write was kept (read-back). Numbers compare by
/// value (`1` equals `1.0`); lists and maps compare deeply.
bool settingValuesEqual(Object? a, Object? b) {
  if (a is num && b is num) return a == b;
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (!settingValuesEqual(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final Object? key in a.keys) {
      if (!b.containsKey(key) || !settingValuesEqual(a[key], b[key])) {
        return false;
      }
    }
    return true;
  }
  return a == b;
}

/// One library folder (`StashConfig`).
class LibraryPath {
  const LibraryPath({
    required this.path,
    this.excludeVideo = false,
    this.excludeImage = false,
  });

  factory LibraryPath.fromJson(Map<Object?, Object?> json) => LibraryPath(
    path: json['path'] is String ? json['path'] as String : '',
    excludeVideo: json['excludeVideo'] == true,
    excludeImage: json['excludeImage'] == true,
  );

  final String path;
  final bool excludeVideo;
  final bool excludeImage;

  Map<String, Object?> toJson() => <String, Object?>{
    'path': path,
    'excludeVideo': excludeVideo,
    'excludeImage': excludeImage,
  };

  LibraryPath copyWith({
    String? path,
    bool? excludeVideo,
    bool? excludeImage,
  }) => LibraryPath(
    path: path ?? this.path,
    excludeVideo: excludeVideo ?? this.excludeVideo,
    excludeImage: excludeImage ?? this.excludeImage,
  );

  @override
  bool operator ==(Object other) =>
      other is LibraryPath &&
      other.path == path &&
      other.excludeVideo == excludeVideo &&
      other.excludeImage == excludeImage;

  @override
  int get hashCode => Object.hash(path, excludeVideo, excludeImage);
}

/// A stash-box instance as shown in settings. The API key is never part of
/// this model.
class StashBoxEntry {
  const StashBoxEntry({
    required this.endpoint,
    required this.name,
    this.maxRequestsPerMinute = defaultMaxRequestsPerMinute,
  });

  factory StashBoxEntry.fromJson(Map<Object?, Object?> json) => StashBoxEntry(
    endpoint: json['endpoint'] is String ? json['endpoint'] as String : '',
    name: json['name'] is String ? json['name'] as String : '',
    maxRequestsPerMinute: json['max_requests_per_minute'] is int
        ? json['max_requests_per_minute'] as int
        : defaultMaxRequestsPerMinute,
  );

  /// Server default when the field is omitted (`StashBoxInput`).
  static const int defaultMaxRequestsPerMinute = 240;

  final String endpoint;
  final String name;
  final int maxRequestsPerMinute;

  @override
  bool operator ==(Object other) =>
      other is StashBoxEntry &&
      other.endpoint == endpoint &&
      other.name == name &&
      other.maxRequestsPerMinute == maxRequestsPerMinute;

  @override
  int get hashCode => Object.hash(endpoint, name, maxRequestsPerMinute);
}

/// One entry of an edited stash-box list. [keepKeyOf] points at the index of
/// the entry in the current server list whose key is kept when [apiKey] is
/// null (an edit that leaves the key field empty).
class StashBoxEdit {
  const StashBoxEdit({required this.entry, this.apiKey, this.keepKeyOf})
    : assert(
        apiKey != null || keepKeyOf != null,
        'A new stash-box needs an API key',
      );

  final StashBoxEntry entry;
  final String? apiKey;
  final int? keepKeyOf;
}

/// Result of `validateStashBoxCredentials`.
class StashBoxValidation {
  const StashBoxValidation({required this.valid, required this.status});
  final bool valid;
  final String status;
}

/// Read-only DLNA runtime status (`dlnaStatus`, H1 services view-only).
class DlnaRuntimeStatus {
  const DlnaRuntimeStatus({
    required this.running,
    this.until,
    this.recentIps = const <String>[],
    this.allowedIps = const <DlnaAllowedIp>[],
  });

  final bool running;
  final DateTime? until;
  final List<String> recentIps;
  final List<DlnaAllowedIp> allowedIps;
}

class DlnaAllowedIp {
  const DlnaAllowedIp(this.address, this.until);
  final String address;
  final DateTime? until;
}

/// One level of the server's folder tree (`directory` query).
class DirectoryListing {
  const DirectoryListing({
    required this.path,
    this.parent,
    this.directories = const <String>[],
  });

  final String path;
  final String? parent;
  final List<String> directories;
}
