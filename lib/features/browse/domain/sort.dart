import 'filter_entity.dart';

/// `SortDirectionEnum` from the pinned schema.
enum SortDirection {
  asc('ASC'),
  desc('DESC');

  const SortDirection(this.wire);

  final String wire;

  SortDirection get flipped => this == asc ? desc : asc;

  static SortDirection? fromWire(Object? value) {
    if (value == null) return null;
    final s = value.toString();
    for (final d in values) {
      if (d.wire == s) return d;
    }
    return null;
  }
}

/// The pick key of "For you" as a Home chip's sort (owner 2026-12-01). Not
/// a server sort: the row is ranked by the For you engine. It is remembered
/// only for a Home chip of scenes or galleries (`SortMemoryState.rememberableHomeChip`).
const String forYouSortKey = 'foryou';

/// One sort key the server accepts for an entity.
class SortOptionDef {
  const SortOptionDef(
    this.key,
    this.label, {
    this.defaultDirection = SortDirection.desc,
    this.verified = true,
    this.note,
  });

  /// The `sort` string sent to the server.
  final String key;

  /// English label (the web UI message id text).
  final String label;

  /// Direction applied when the user first picks this key.
  final SortDirection defaultDirection;

  /// False for a key not yet confirmed against a v0.31.1 server. Every key
  /// in [SortCatalog] is confirmed.
  final bool verified;

  final String? note;

  bool get isRandom => key == 'random';
}

/// A chosen sort: key, direction and (for random) the seed.
///
/// Random sorts are sent as `random_<seed>` so every page of one listing uses
/// the same shuffle. Mirrors Kotlin `SortAndDirection`.
class SortSpec {
  const SortSpec(this.key, this.direction, {this.randomSeed});

  /// Parses a saved `sort` string. `random_123` becomes key `random` with
  /// seed 123; with [useRandomSeed] false the seed is dropped so a fresh one
  /// is picked later. A missing direction means ascending.
  factory SortSpec.parse(
    String sort,
    SortDirection? direction, {
    bool useRandomSeed = true,
  }) {
    final dir = direction ?? SortDirection.asc;
    if (sort.startsWith('random')) {
      int? seed;
      final i = sort.indexOf('_');
      if (useRandomSeed && i >= 0) {
        final parts = sort.split('_');
        seed = int.tryParse(parts[1]);
      }
      return SortSpec('random', dir, randomSeed: seed);
    }
    return SortSpec(sort, dir);
  }

  final String key;
  final SortDirection direction;
  final int? randomSeed;

  bool get isRandom => key == 'random';

  /// True unless this is a random sort still waiting for a seed.
  bool get isRandomResolved => !isRandom || randomSeed != null;

  /// The `sort` string for the server.
  String get sortKey =>
      isRandom && randomSeed != null ? 'random_$randomSeed' : key;

  /// Exclusive upper bound for seeds, as in Kotlin `getRandomSort()`.
  static const randomSeedLimit = 100000000;

  /// Gives a random sort a seed from [nextSeed] (called with
  /// [randomSeedLimit]); other sorts are returned unchanged. Pure: the caller
  /// supplies the randomness.
  SortSpec withResolvedRandom(int Function(int limit) nextSeed) =>
      isRandom && randomSeed == null
      ? SortSpec(key, direction, randomSeed: nextSeed(randomSeedLimit))
      : this;

  /// A new seed for "reshuffle".
  SortSpec reshuffled(int Function(int limit) nextSeed) => isRandom
      ? SortSpec(key, direction, randomSeed: nextSeed(randomSeedLimit))
      : this;

  /// D154: entering a list draws a fresh random seed, so a stored seed
  /// (restored view, saved filter) is never reused; other sorts unchanged.
  SortSpec freshForEntry() => isRandom ? SortSpec(key, direction) : this;

  SortSpec withDirection(SortDirection d) =>
      SortSpec(key, d, randomSeed: randomSeed);

  @override
  bool operator ==(Object other) =>
      other is SortSpec &&
      other.key == key &&
      other.direction == direction &&
      other.randomSeed == randomSeed;

  @override
  int get hashCode => Object.hash(key, direction, randomSeed);

  @override
  String toString() => 'SortSpec($sortKey ${direction.wire})';
}

/// Sort keys per entity for Stash v0.31.1.
///
/// Source: the web UI sort lists (ui/v2.5/src/models/list-filter/*.ts, which
/// append created_at / updated_at to every list) cross-checked against the
/// server sort whitelists (pkg/sqlite/*.go `sortOptions`), plus the v0.31.0+
/// additions named in FEATURE-PARITY-MATRIX C5. `career_length` is replaced
/// by `career_start` / `career_end`, matching the v0.31.1 performer filter.
abstract final class SortCatalog {
  static const _asc = SortDirection.asc;

  static const _created = SortOptionDef('created_at', 'Created At');
  static const _updated = SortOptionDef('updated_at', 'Updated At');
  static const _random = SortOptionDef(
    'random',
    'Random',
    defaultDirection: _asc,
  );
  static const _title = SortOptionDef('title', 'Title', defaultDirection: _asc);
  static const _name = SortOptionDef('name', 'Name', defaultDirection: _asc);
  static const _path = SortOptionDef('path', 'Path', defaultDirection: _asc);
  static const _rating = SortOptionDef('rating', 'Rating');
  static const _fileModTime = SortOptionDef(
    'file_mod_time',
    'File Modification Time',
  );
  static const _tagCount = SortOptionDef('tag_count', 'Tag Count');
  static const _performerCount = SortOptionDef(
    'performer_count',
    'Performer Count',
  );
  static const _date = SortOptionDef('date', 'Date');
  static const _oCounter = SortOptionDef('o_counter', 'O-Counter');
  static const _scenesCount = SortOptionDef('scenes_count', 'Scene Count');
  static const _imagesCount = SortOptionDef('images_count', 'Image Count');
  static const _galleriesCount = SortOptionDef(
    'galleries_count',
    'Gallery Count',
  );
  static const _scenesDuration = SortOptionDef(
    'scenes_duration',
    'Scenes Duration',
  );
  // v0.31.0+ additions (parity C5), confirmed against the pinned v0.31.1
  // fixture server (test/integration/sort_keys_fixture_test.dart). Tags have
  // no latest_scene sort and galleries have no total file size sort in
  // v0.31.1 (every candidate key returned "invalid sort").
  static const _resolution = SortOptionDef('resolution', 'Resolution');
  static const _latestScene = SortOptionDef('latest_scene', 'Latest Scene');

  /// Web UI "media" block shared by scenes, images and galleries.
  static const _media = [
    _title,
    _path,
    _rating,
    _fileModTime,
    _tagCount,
    _performerCount,
    _random,
  ];

  static const Map<FilterEntity, List<SortOptionDef>> options = {
    FilterEntity.scene: [
      SortOptionDef('organized', 'Organized'),
      _date,
      SortOptionDef('file_count', 'File Count'),
      SortOptionDef('filesize', 'File Size'),
      SortOptionDef('duration', 'Duration'),
      SortOptionDef('framerate', 'Frame Rate'),
      SortOptionDef('bitrate', 'Bit Rate'),
      SortOptionDef('last_played_at', 'Last Played At'),
      SortOptionDef('resume_time', 'Resume Time'),
      SortOptionDef('play_duration', 'Play Duration'),
      SortOptionDef('play_count', 'Play Count'),
      SortOptionDef('interactive', 'Interactive'),
      SortOptionDef('interactive_speed', 'Interactive Speed'),
      SortOptionDef('perceptual_similarity', 'Perceptual Similarity'),
      SortOptionDef('performer_age', 'Performer Age'),
      SortOptionDef('studio', 'Studio', defaultDirection: _asc),
      ..._media,
      _oCounter,
      SortOptionDef('last_o_at', 'Last O At'),
      SortOptionDef(
        'group_scene_number',
        'Scene Number',
        defaultDirection: _asc,
      ),
      SortOptionDef('code', 'Studio Code', defaultDirection: _asc),
      _resolution,
      _created,
      _updated,
    ],
    FilterEntity.image: [
      SortOptionDef('filesize', 'File Size'),
      SortOptionDef('file_count', 'File Count'),
      _date,
      ..._media,
      _oCounter,
      _resolution,
      _created,
      _updated,
    ],
    FilterEntity.gallery: [
      _date,
      ..._media,
      _imagesCount,
      SortOptionDef('file_count', 'Zip File Count'),
      _created,
      _updated,
    ],
    FilterEntity.performer: [
      _name,
      SortOptionDef('height', 'Height'),
      SortOptionDef('birthdate', 'Birthdate'),
      _tagCount,
      _random,
      _rating,
      SortOptionDef('penis_length', 'Penis Length'),
      SortOptionDef('play_count', 'Play Count'),
      SortOptionDef('last_played_at', 'Last Played At'),
      SortOptionDef('career_start', 'Career Start'),
      SortOptionDef('career_end', 'Career End'),
      SortOptionDef('weight', 'Weight'),
      SortOptionDef('measurements', 'Measurements', defaultDirection: _asc),
      _scenesDuration,
      _scenesCount,
      _imagesCount,
      _galleriesCount,
      _oCounter,
      SortOptionDef('last_o_at', 'Last O At'),
      _latestScene,
      _created,
      _updated,
    ],
    FilterEntity.studio: [
      _name,
      _tagCount,
      _random,
      _rating,
      _scenesDuration,
      _galleriesCount,
      _imagesCount,
      _scenesCount,
      SortOptionDef('child_count', 'Subsidiary Studio Count'),
      _latestScene,
      _created,
      _updated,
    ],
    FilterEntity.tag: [
      _name,
      _random,
      _scenesDuration,
      _galleriesCount,
      _imagesCount,
      SortOptionDef('performers_count', 'Performer Count'),
      _scenesCount,
      SortOptionDef('groups_count', 'Group Count'),
      SortOptionDef('scene_markers_count', 'Marker Count'),
      SortOptionDef('studios_count', 'Studio Count'),
      _created,
      _updated,
    ],
    FilterEntity.group: [
      _name,
      _random,
      _date,
      SortOptionDef('duration', 'Duration'),
      _rating,
      _tagCount,
      SortOptionDef(
        'sub_group_order',
        'Sub-Group Order',
        defaultDirection: _asc,
        note: 'Only meaningful when filtered by one containing group',
      ),
      _scenesCount,
      _oCounter,
      _created,
      _updated,
    ],
    FilterEntity.sceneMarker: [
      SortOptionDef('duration', 'Duration'),
      _title,
      SortOptionDef('seconds', 'Seconds', defaultDirection: _asc),
      SortOptionDef('scene_id', 'Scene ID', defaultDirection: _asc),
      _random,
      SortOptionDef('scenes_updated_at', 'Scene Updated At'),
      _created,
      _updated,
    ],
  };

  /// Default sort per entity (Kotlin `DataType.defaultSort`).
  static const Map<FilterEntity, SortSpec> defaults = {
    FilterEntity.scene: SortSpec('date', SortDirection.desc),
    FilterEntity.image: SortSpec('path', SortDirection.asc),
    FilterEntity.gallery: SortSpec('path', SortDirection.asc),
    FilterEntity.performer: SortSpec('name', SortDirection.asc),
    FilterEntity.studio: SortSpec('name', SortDirection.asc),
    FilterEntity.tag: SortSpec('name', SortDirection.asc),
    FilterEntity.group: SortSpec('name', SortDirection.asc),
    FilterEntity.sceneMarker: SortSpec('title', SortDirection.asc),
  };

  static List<SortOptionDef> forEntity(FilterEntity entity) =>
      options[entity] ?? const [];

  /// The definition for [key] (a `random_<seed>` key matches `random`), or
  /// null when the key is not in the catalog (kept as an unknown key).
  static SortOptionDef? lookup(FilterEntity entity, String key) {
    final k = key.startsWith('random') ? 'random' : key;
    for (final o in forEntity(entity)) {
      if (o.key == k) return o;
    }
    return null;
  }

  /// Picking a key from the sort menu: its default direction, and a random
  /// sort starts without a seed (resolved before the first query).
  static SortSpec select(FilterEntity entity, String key) {
    final def = lookup(entity, key);
    return SortSpec(key, def?.defaultDirection ?? SortDirection.asc);
  }
}
