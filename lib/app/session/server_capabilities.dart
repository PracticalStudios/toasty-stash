import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/connection/stash_version.dart';
import '../../data/graphql/schema_snapshot.dart';
import '../../data/models/server_info.dart';

part 'server_capabilities.freezed.dart';

/// Entities whose schema carries `custom_fields`.
enum CustomFieldEntity {
  scene('Scene'),
  image('Image'),
  gallery('Gallery'),
  group('Group'),
  performer('Performer'),
  studio('Studio'),
  tag('Tag');

  const CustomFieldEntity(this.graphqlType);

  /// Object type name in the schema.
  final String graphqlType;
}

/// How live updates (jobs, logs) reach the app.
enum SubscriptionTransport { webSocket, poll }

/// Rating input/display style from the server's UI settings.
enum RatingSystemType { stars, decimal }

enum StarPrecision { full, half, quarter, tenth }

@freezed
abstract class RatingSystem with _$RatingSystem {
  const factory RatingSystem({
    @Default(RatingSystemType.stars) RatingSystemType type,
    @Default(StarPrecision.full) StarPrecision starPrecision,
  }) = _RatingSystem;

  /// Reads `configuration.ui.ratingSystemOptions`
  /// (`{type: stars|decimal, starPrecision: full|half|quarter|tenth}`).
  /// Missing, unknown, or mistyped values fall back to stars / full — the
  /// server web UI's own default.
  factory RatingSystem.fromUi(Map<String, dynamic> ui) {
    final Object? options = ui['ratingSystemOptions'];
    if (options is! Map) return const RatingSystem();
    final Object? type = options['type'];
    final Object? precision = options['starPrecision'];
    return RatingSystem(
      type: type == 'decimal'
          ? RatingSystemType.decimal
          : RatingSystemType.stars,
      starPrecision: switch (precision) {
        'half' => StarPrecision.half,
        'quarter' => StarPrecision.quarter,
        'tenth' => StarPrecision.tenth,
        _ => StarPrecision.full,
      },
    );
  }
}

/// The [RatingSystem] in the server's own `ratingSystemOptions` shape, for
/// keeping it per server between starts (D153).
extension RatingSystemWire on RatingSystem {
  Map<String, Object> toWire() => <String, Object>{
    'type': type.name,
    'starPrecision': starPrecision.name,
  };

  /// Reads [toWire]'s shape (or the server's); unknown values fall back
  /// like [RatingSystem.fromUi].
  static RatingSystem fromWire(Map<Object?, Object?> json) =>
      RatingSystem.fromUi(<String, dynamic>{'ratingSystemOptions': json});
}

/// What the connected server can do (ADR-10, ARCHITECTURE §7, D31). Built
/// once per session from `version` + the schema probe + `configuration` +
/// a WebSocket probe. UI branches on these flags instead of trying a
/// feature and catching errors.
///
/// Schema flags come from the probe's [SchemaSnapshot] (COMPAT-RANGE §3.2).
/// Without a snapshot (probe refused, tests) they follow the version: all
/// on for v0.31.0 and v0.31.1 (the pinned schema), all off otherwise.
@freezed
abstract class ServerCapabilities with _$ServerCapabilities {
  const ServerCapabilities._();

  const factory ServerCapabilities({
    String? serverVersion,

    /// Entities with `custom_fields` read/write support.
    @Default(<CustomFieldEntity>{}) Set<CustomFieldEntity> customFields,

    /// `performerMerge` mutation exists.
    @Default(false) bool performerMerge,

    /// `galleryCreate` stores `organized` (v0.30.0 ignores it, fixed in
    /// v0.30.1 #6418).
    @Default(false) bool galleryCreateOrganized,

    /// Tag tagger usable: at least one stash-box endpoint configured.
    @Default(false) bool tagTagger,

    /// Deletes go to a trash folder (`general.deleteTrashPath` set) instead
    /// of removing files permanently.
    @Default(false) bool trashConfigured,
    @Default(SubscriptionTransport.poll)
    SubscriptionTransport subscriptionTransport,

    /// Server's streaming transcode cap (enum name), null when unset.
    String? maxStreamingTranscodeSize,

    /// Folder browsing (`findFolders`) exists.
    @Default(false) bool folderSidebar,

    /// Date fields accept year or year-month values.
    @Default(false) bool partialDates,
    @Default(RatingSystem()) RatingSystem ratingSystem,

    /// The probed schema; null when the probe did not run.
    SchemaSnapshot? schema,

    /// Sort keys (`entity:key`) the server's release does not accept.
    @Default(<String>{}) Set<String> unsupportedSorts,
  }) = _ServerCapabilities;

  /// Combines the schema probe (or, without one, the version) with live
  /// configuration. Unknown `ui` keys are tolerated.
  factory ServerCapabilities.derive({
    required ServerVersionInfo version,
    required ServerConfigSnapshot config,
    required bool webSocketReachable,
    SchemaSnapshot? schema,
  }) {
    final StashVersion? v = StashVersion.tryParse(version.version);
    final _SchemaFeatures f = schema != null
        ? _SchemaFeatures.fromSchema(schema, v)
        : (v != null &&
              v >= const StashVersion(0, 31, 0) &&
              !(v > const StashVersion(0, 31, 1)))
        ? _SchemaFeatures.pinned
        : const _SchemaFeatures.none();
    return ServerCapabilities(
      serverVersion: version.version,
      customFields: f.customFields,
      performerMerge: f.performerMerge,
      galleryCreateOrganized: v == null || v >= const StashVersion(0, 30, 1),
      tagTagger: config.stashBoxEndpoints.isNotEmpty,
      trashConfigured: f.trashField && config.trashPath.trim().isNotEmpty,
      subscriptionTransport: f.subscriptions && webSocketReachable
          ? SubscriptionTransport.webSocket
          : SubscriptionTransport.poll,
      maxStreamingTranscodeSize: config.maxStreamingTranscodeSize,
      folderSidebar: f.folders,
      partialDates: f.partialDates,
      ratingSystem: RatingSystem.fromUi(config.ui),
      schema: schema,
      unsupportedSorts: unsupportedSortsFor(v),
    );
  }

  bool supportsCustomFields(CustomFieldEntity entity) =>
      customFields.contains(entity);

  /// Whether the server's release accepts sort [key] for [entity] (named
  /// as `FilterEntity.name`: `scene`, `sceneMarker`, ...).
  bool supportsSort(String entity, String key) =>
      !unsupportedSorts.contains('$entity:$key');

  /// Keys of input type [inputType] (e.g. `StudioUpdateInput`), or null
  /// when unknown (no probe); callers then keep every key.
  Set<String>? inputKeys(String inputType) =>
      schema?.inputFieldsOf(inputType)?.keys.toSet();

  /// Whether filter input [filterType] (e.g. `SceneFilterType`) has
  /// criterion [key]. True without a probe.
  bool supportsFilterKey(String filterType, String key) {
    final Map<String, String>? fields = schema?.inputFieldsOf(filterType);
    return fields == null || fields.containsKey(key);
  }

  /// `sceneGenerateScreenshot` exists (cover from the current frame, R22
  /// D3). True without a probe.
  bool get sceneScreenshot {
    final SchemaSnapshot? s = schema;
    return s == null ||
        s.fieldsOf('Mutation').isEmpty ||
        s.hasField('Mutation', 'sceneGenerateScreenshot');
  }

  /// Whether configuration result type [resultType] (e.g.
  /// `ConfigGeneralResult`) has field [field]. True without a probe.
  bool supportsConfigField(String resultType, String field) {
    final SchemaSnapshot? s = schema;
    return s == null ||
        s.fieldsOf(resultType).isEmpty ||
        s.hasField(resultType, field);
  }
}

/// Sort keys and the first release that accepts them (COMPAT-RANGE §3.2,
/// from the servers' own whitelists in `pkg/sqlite/*.go`). Sort keys have
/// no schema signal. Keys are `FilterEntity.name:sortKey`.
const Map<String, StashVersion> sortKeySince = <String, StashVersion>{
  'scene:resolution': StashVersion(0, 31, 0),
  'image:resolution': StashVersion(0, 31, 0),
  'performer:career_start': StashVersion(0, 31, 0),
  'performer:career_end': StashVersion(0, 31, 0),
  'performer:latest_scene': StashVersion(0, 31, 0),
  'studio:latest_scene': StashVersion(0, 31, 0),
  'scene:performer_age': StashVersion(0, 30, 0),
  'scene:studio': StashVersion(0, 30, 0),
  'performer:scenes_duration': StashVersion(0, 30, 0),
  'studio:scenes_duration': StashVersion(0, 30, 0),
  'tag:scenes_duration': StashVersion(0, 30, 0),
  'group:o_counter': StashVersion(0, 30, 0),
  'studio:tag_count': StashVersion(0, 29, 0),
  'scene:code': StashVersion(0, 28, 0),
  'sceneMarker:duration': StashVersion(0, 28, 0),
};

/// `entity:key` sorts that [version] does not accept. None for an unknown
/// version (a dev build counts as current).
Set<String> unsupportedSortsFor(StashVersion? version) => <String>{
  if (version != null)
    for (final MapEntry<String, StashVersion> e in sortKeySince.entries)
      if (version < e.value) e.key,
};

/// Features fixed by a server's schema. Only the flags the app reads
/// (B2-7); the rest of the schema differences are handled per request by
/// the compat layer and by `inputKeys` / `supportsFilterKey`.
class _SchemaFeatures {
  const _SchemaFeatures({
    required this.customFields,
    required this.performerMerge,
    required this.trashField,
    required this.folders,
    required this.partialDates,
    required this.subscriptions,
  });

  const _SchemaFeatures.none()
    : customFields = const <CustomFieldEntity>{},
      performerMerge = false,
      trashField = false,
      folders = false,
      partialDates = false,
      subscriptions = false;

  /// The pinned v0.31.x schema: everything on.
  static const _SchemaFeatures pinned = _SchemaFeatures(
    customFields: <CustomFieldEntity>{...CustomFieldEntity.values},
    performerMerge: true,
    trashField: true,
    folders: true,
    partialDates: true,
    subscriptions: true,
  );

  factory _SchemaFeatures.fromSchema(SchemaSnapshot s, StashVersion? v) {
    final String q = s.queryType;
    final String m = s.mutationType;
    return _SchemaFeatures(
      customFields: <CustomFieldEntity>{
        for (final CustomFieldEntity e in CustomFieldEntity.values)
          if (s.hasField(e.graphqlType, 'custom_fields')) e,
      },
      performerMerge: s.hasRootField(m, 'performerMerge'),
      trashField: s.hasField('ConfigGeneralResult', 'deleteTrashPath'),
      folders: s.hasRootField(q, 'findFolders'),
      // No schema signal for partial dates; the SFW field shipped in the
      // same release (v0.30.0).
      partialDates:
          (v != null && v >= const StashVersion(0, 30, 0)) ||
          s.hasField('ConfigInterfaceResult', 'sfwContentMode'),
      subscriptions: s.hasRootField(s.subscriptionType, 'jobsSubscribe'),
    );
  }

  final Set<CustomFieldEntity> customFields;
  final bool performerMerge;
  final bool trashField;
  final bool folders;
  final bool partialDates;
  final bool subscriptions;
}
