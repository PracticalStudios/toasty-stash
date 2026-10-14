/// Feed index schema (FEED-PORT-SPEC §1): the add-on's tables verbatim
/// (`AO:feed-backend.py:40-138`), its 18 secondary indexes, the staging
/// tables a full build writes into, and the meta keys.
library;

/// `meta.schema_version`; a different stored value drops the REBUILDABLE
/// tables ([feedRebuildableTables]: the library copy and meta) and the
/// build fetches them again from the server (`AO:feed-backend.py:19,386-401`).
///
/// RULE (data safety, 2026-10-03): the user's own data (likes, For you
/// learning, Feed settings, More / Less) does NOT live in this file; it
/// lives in the per-server user store (`feed_user_store.dart`), which a
/// bump here never touches. Bumping this number therefore requires:
///  1. no user data added to the index file (it would be dropped);
///  2. if the change also needs the user store to change, a migration
///     step in `feedUserMigrations` (in place, never a drop) and a bump of
///     `feedUserSchemaVersion`;
///  3. an upgrade test that opens a file of the previous version holding
///     user state and checks the state is still there afterwards.
const int feedIndexSchemaVersion = 1;

/// Largest `IN (…)` list sent in one statement (`AO:feed-backend.py:30-36`).
const int feedMaxSqlVars = 500;

/// Items per server page for build, incremental and sweeps (`:1211-1232`).
const int feedIndexPageSize = 1000;

/// Scenes per page of the routine play sync (D231): three small fields
/// each, so a sync with fewer new plays than this is one ≈ 7 KB request.
const int feedPlaysPageSize = 100;

/// Safety stop of every paged walk, in items (first-load fix): far above
/// any real library (the owner's worst case is ≈ 500,000 scenes), so a
/// walk ends on a short page, never on the cap.
const int feedIndexMaxItems = 10000000;

/// Meta keys (spec §1.3).
abstract final class FeedMetaKeys {
  static const String schemaVersion = 'schema_version';
  static const String sceneCount = 'scene_count';
  static const String galleryCount = 'gallery_count';
  static const String aggVersion = 'agg_version';
  static const String lastUpdated = 'last_updated';
  static const String buildStartedAt = 'build_started_at';
  static const String buildError = 'build_error';
  static const String coverageCache = 'coverage_cache';
  static const String precomputedCache = 'precomputed_cache';
  static const String lastIncrementalAt = 'last_incremental_at';
  static const String lastVerifyAt = 'last_verify_at';

  /// Where an interrupted full build stands (B2-2): JSON of
  /// `FeedBuildCheckpoint`, written with each staging page.
  static const String buildCheckpoint = 'build_checkpoint';

  /// The play sync's mark (D231): every play the server had up to this
  /// instant (UTC, `feedUtc` form, the server's own clock) is in the rows.
  /// Missing on an index built before the play sync: it is caught up once.
  static const String playsSyncedTo = 'plays_synced_to';

  /// Where that one-time catch-up stands: `<last id done>|<mark to set>`,
  /// written with each page.
  static const String playsCatchUp = 'plays_catch_up';
}

/// Data tables in the order a full build swaps them in.
const List<String> feedStagedTables = <String>[
  'scenes',
  'galleries',
  'scenes_tags',
  'performers_scenes',
  'galleries_tags',
  'performers_galleries',
  'performers',
  'studios',
  'tags',
];

String _scenesDdl(String name, {bool ifNotExists = true}) =>
    'CREATE TABLE ${ifNotExists ? 'IF NOT EXISTS ' : ''}$name ('
    'id INTEGER PRIMARY KEY, title TEXT NOT NULL, studio_id INTEGER, '
    'rating INTEGER, play_count INTEGER DEFAULT 0, last_played_at TEXT, '
    'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, duration REAL DEFAULT 0, '
    'folder_path TEXT, has_markers INTEGER DEFAULT 0, organized INTEGER DEFAULT 0, '
    'shuffle_order INTEGER)';

String _galleriesDdl(String name, {bool ifNotExists = true}) =>
    'CREATE TABLE ${ifNotExists ? 'IF NOT EXISTS ' : ''}$name ('
    'id INTEGER PRIMARY KEY, title TEXT NOT NULL, studio_id INTEGER, '
    'rating INTEGER, image_count INTEGER DEFAULT 0, created_at TEXT NOT NULL, '
    'updated_at TEXT NOT NULL, folder_path TEXT, organized INTEGER DEFAULT 0, '
    'shuffle_order INTEGER)';

String _linkDdl(
  String name,
  String a,
  String b,
  String pk, {
  bool ifNotExists = true,
}) =>
    'CREATE TABLE ${ifNotExists ? 'IF NOT EXISTS ' : ''}$name ('
    '$a INTEGER NOT NULL, $b INTEGER NOT NULL, PRIMARY KEY ($pk)) '
    // First-load fix: the key is the table (a rowid table kept every link
    // twice, in the table and in its primary-key index). Tables made
    // before keep their form; a staged rebuild makes them this way.
    'WITHOUT ROWID';

String _lookupDdl(
  String name, {
  bool birthdate = false,
  bool ifNotExists = true,
}) =>
    'CREATE TABLE ${ifNotExists ? 'IF NOT EXISTS ' : ''}$name ('
    'id INTEGER PRIMARY KEY, name TEXT NOT NULL'
    '${birthdate ? ', birthdate TEXT' : ''})';

String _tableDdl(String table, String name, {bool ifNotExists = true}) =>
    switch (table) {
      'scenes' => _scenesDdl(name, ifNotExists: ifNotExists),
      'galleries' => _galleriesDdl(name, ifNotExists: ifNotExists),
      'scenes_tags' => _linkDdl(
        name,
        'scene_id',
        'tag_id',
        'scene_id, tag_id',
        ifNotExists: ifNotExists,
      ),
      'performers_scenes' => _linkDdl(
        name,
        'performer_id',
        'scene_id',
        'scene_id, performer_id',
        ifNotExists: ifNotExists,
      ),
      'galleries_tags' => _linkDdl(
        name,
        'gallery_id',
        'tag_id',
        'gallery_id, tag_id',
        ifNotExists: ifNotExists,
      ),
      'performers_galleries' => _linkDdl(
        name,
        'performer_id',
        'gallery_id',
        'gallery_id, performer_id',
        ifNotExists: ifNotExists,
      ),
      'performers' => _lookupDdl(
        name,
        birthdate: true,
        ifNotExists: ifNotExists,
      ),
      _ => _lookupDdl(name, ifNotExists: ifNotExists),
    };

/// Every table, `IF NOT EXISTS`, re-run on each open.
final List<String> feedTableStatements = <String>[
  for (final String t in feedStagedTables) _tableDdl(t, t),
  'CREATE TABLE IF NOT EXISTS meta (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
];

/// The saved engine state's table in index files written before the user
/// store existed (schema version 1 kept the user's likes here). New files
/// never create it; an old one is copied into the user store once
/// (`importLegacyFeedState`) and only then dropped (never by a schema
/// version change).
const String feedLegacyStateTable = 'state';

/// The 18 secondary indexes (`AOT:python/test_staged_build.py:67-70`).
const List<String> feedIndexStatements = <String>[
  'CREATE INDEX IF NOT EXISTS idx_ps_performer ON performers_scenes(performer_id)',
  'CREATE INDEX IF NOT EXISTS idx_st_tag ON scenes_tags(tag_id)',
  'CREATE INDEX IF NOT EXISTS idx_pg_performer ON performers_galleries(performer_id)',
  'CREATE INDEX IF NOT EXISTS idx_gt_tag ON galleries_tags(tag_id)',
  'CREATE INDEX IF NOT EXISTS idx_s_studio ON scenes(studio_id)',
  'CREATE INDEX IF NOT EXISTS idx_s_rating ON scenes(rating)',
  'CREATE INDEX IF NOT EXISTS idx_s_duration ON scenes(duration)',
  'CREATE INDEX IF NOT EXISTS idx_s_folder ON scenes(folder_path)',
  'CREATE INDEX IF NOT EXISTS idx_s_created ON scenes(created_at)',
  'CREATE INDEX IF NOT EXISTS idx_s_updated ON scenes(updated_at)',
  'CREATE INDEX IF NOT EXISTS idx_s_play_count ON scenes(play_count)',
  'CREATE INDEX IF NOT EXISTS idx_g_studio ON galleries(studio_id)',
  'CREATE INDEX IF NOT EXISTS idx_g_created ON galleries(created_at)',
  'CREATE INDEX IF NOT EXISTS idx_g_updated ON galleries(updated_at)',
  'CREATE INDEX IF NOT EXISTS idx_g_image_count ON galleries(image_count)',
  'CREATE INDEX IF NOT EXISTS idx_s_shuffle ON scenes(shuffle_order)',
  'CREATE INDEX IF NOT EXISTS idx_g_shuffle ON galleries(shuffle_order)',
  'CREATE INDEX IF NOT EXISTS idx_s_last_played ON scenes(last_played_at DESC) '
      'WHERE play_count > 0',
];

/// Per-connection exclusion list for candidate queries
/// (`AO:feed-backend.py:1865-1871`). The index runs on one connection, so
/// a TEMP table is visible to every query (DIVERGENCES D1 does not apply).
const String feedExcludedDdl =
    'CREATE TEMP TABLE IF NOT EXISTS excluded_ids (id INTEGER PRIMARY KEY)';

/// Staging copy of [table] for a full build: same columns and keys, no
/// secondary indexes (`AO:feed-backend.py:1168-1182`).
String feedStagingDdl(String table) =>
    _tableDdl(table, '${table}_new', ifNotExists: false);

/// Every table this schema owns. All of it can be rebuilt from the server.
const List<String> feedAllTables = <String>[...feedStagedTables, 'meta'];

/// What a schema version change drops: the library copy, its leftover
/// build staging and meta. Never the legacy `state` table and never the
/// user store (see [feedIndexSchemaVersion]).
final List<String> feedRebuildableTables = <String>[
  ...feedAllTables,
  for (final String t in feedStagedTables) '${t}_new',
];
