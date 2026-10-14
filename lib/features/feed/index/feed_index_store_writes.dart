// R81 (foryou-slow-load-r1 F3): a small write on a connection readers
// share fails at once while another connection holds the write lock and
// is retried from Dart, so reads queued behind it run in the pauses
// instead of waiting out the connection's busy timeout. Split out of
// `feed_index_store.dart` (size rule).
part of 'feed_index_store.dart';

int _readerWritesWaiting = 0;

/// Screen writes on a readers' connection (this isolate) that found the
/// index busy and are waiting to retry (first-load fix). The build lets
/// them go first: it starts no page write while this is above 0 (for at
/// most 0.5 s, `FeedIndexSync._write`). O(1).
int get feedReaderWritesWaiting => _readerWritesWaiting;

extension FeedIndexReaderWrite on FeedIndexStore {
  /// A small write on a connection readers share (R81, foryou-slow-load-r1
  /// F3). drift runs one connection's statements one after another, and
  /// SQLite's busy wait (`busy_timeout`, 15 s) blocks that connection while
  /// another one (the background build) holds the write lock, so every
  /// read queued behind such a write waited up to 15 s. Here the write
  /// runs with `busy_timeout` 0: drift's transaction takes the write lock
  /// when it begins (before the body runs), so the timeout is taken down
  /// BEFORE the transaction starts — a busy database fails at once and is
  /// tried again from Dart after a short pause (the queued reads run in
  /// between), for up to [feedReaderWriteWait]; the normal timeout is back
  /// in place between attempts.
  ///
  /// First-load fix: the pause grows 10 → 100 ms (it was 50 ms → 1 s, and a
  /// build writing a page every few ms kept a screen write losing for up
  /// to 1.5 s), and while such a write waits the build holds its next page
  /// back ([feedReaderWritesWaiting], read by `FeedIndexSync`), so the
  /// screen's write gets the lock at its next try.
  Future<T> _readerSafeWrite<T>(Future<T> Function() write) async {
    final Stopwatch waited = Stopwatch()..start();
    bool queued = false;
    try {
      for (int attempt = 0; ; attempt++) {
        await db.customStatement('PRAGMA busy_timeout = 0');
        try {
          try {
            return await db.transaction(write);
          } finally {
            await db.customStatement(
              'PRAGMA busy_timeout = $feedBusyTimeoutMs',
            );
          }
        } catch (e) {
          if (!_isBusy(e) || waited.elapsed >= feedReaderWriteWait) rethrow;
          if (!queued) {
            queued = true;
            _readerWritesWaiting++;
          }
          await Future<void>.delayed(
            Duration(milliseconds: math.min(100, 10 << math.min(attempt, 4))),
          );
        }
      }
    } finally {
      if (queued) _readerWritesWaiting--;
    }
  }

  bool _isBusy(Object e) {
    final String t = e.toString().toLowerCase();
    return t.contains('database is locked') || t.contains('sqlite_busy');
  }

  // Split out of `feed_index_store.dart` (size rule, first-load fix).
  //
  // First-load fix: one multi-row statement per table and chunk instead of
  // one statement per row and link. A 100-scene page was ≈ 1,000 batched
  // statements (rows, tag and performer links, the old links' deletes),
  // each built and sent to the writer's isolate from the UI isolate (about
  // half of a page's UI-isolate time on the development PC); now ≈ 10.
  // Same rows, same order, same conflict rules.
  void _writeRows(
    Batch b,
    List<FeedIndexSceneRow> scenes,
    List<FeedIndexGalleryRow> galleries, {
    String suffix = '',
  }) {
    _multiRow(
      b,
      'INSERT OR REPLACE INTO scenes$suffix (id, title, studio_id, rating, '
          'play_count, last_played_at, created_at, updated_at, duration, '
          'folder_path, has_markers, organized, shuffle_order) VALUES ',
      '(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, '
          'COALESCE((SELECT shuffle_order FROM scenes WHERE id = ?), ?))',
      <List<Object?>>[
        for (final FeedIndexSceneRow r in scenes)
          <Object?>[
            r.id,
            r.title,
            r.studioId,
            r.rating,
            r.playCount,
            r.lastPlayedAt,
            r.createdAt,
            r.updatedAt,
            r.duration,
            r.folderPath,
            r.hasMarkers ? 1 : 0,
            r.organized ? 1 : 0,
            r.id,
            _shuffle(),
          ],
      ],
    );
    _multiRow(
      b,
      'INSERT OR IGNORE INTO scenes_tags$suffix (scene_id, tag_id) VALUES ',
      '(?, ?)',
      <List<Object?>>[
        for (final FeedIndexSceneRow r in scenes)
          for (final int t in r.tagIds) <Object?>[r.id, t],
      ],
    );
    _multiRow(
      b,
      'INSERT OR IGNORE INTO performers_scenes$suffix '
          '(performer_id, scene_id) VALUES ',
      '(?, ?)',
      <List<Object?>>[
        for (final FeedIndexSceneRow r in scenes)
          for (final int p in r.performerIds) <Object?>[p, r.id],
      ],
    );
    _multiRow(
      b,
      'INSERT OR REPLACE INTO galleries$suffix (id, title, studio_id, '
          'rating, image_count, created_at, updated_at, folder_path, organized, '
          'shuffle_order) VALUES ',
      '(?, ?, ?, ?, ?, ?, ?, ?, ?, '
          'COALESCE((SELECT shuffle_order FROM galleries WHERE id = ?), ?))',
      <List<Object?>>[
        for (final FeedIndexGalleryRow r in galleries)
          <Object?>[
            r.id,
            r.title,
            r.studioId,
            r.rating,
            r.imageCount,
            r.createdAt,
            r.updatedAt,
            r.folderPath,
            r.organized ? 1 : 0,
            r.id,
            _shuffle(),
          ],
      ],
    );
    _multiRow(
      b,
      'INSERT OR IGNORE INTO galleries_tags$suffix (gallery_id, tag_id) '
          'VALUES ',
      '(?, ?)',
      <List<Object?>>[
        for (final FeedIndexGalleryRow r in galleries)
          for (final int t in r.tagIds) <Object?>[r.id, t],
      ],
    );
    _multiRow(
      b,
      'INSERT OR IGNORE INTO performers_galleries$suffix '
          '(performer_id, gallery_id) VALUES ',
      '(?, ?)',
      <List<Object?>>[
        for (final FeedIndexGalleryRow r in galleries)
          for (final int p in r.performerIds) <Object?>[p, r.id],
      ],
    );
  }

  /// The old links of [scenes] and [galleries] removed (before their rows
  /// are written again): one `IN (…)` statement per table and chunk.
  void _deleteLinks(
    Batch b,
    List<FeedIndexSceneRow> scenes,
    List<FeedIndexGalleryRow> galleries,
  ) {
    void drop(String table, String col, List<int> ids) {
      for (final List<int> chunk in _chunks(ids)) {
        b.customStatement(
          'DELETE FROM $table WHERE $col IN (${_marks(chunk.length)})',
          chunk,
        );
      }
    }

    final List<int> s = <int>[for (final FeedIndexSceneRow r in scenes) r.id];
    final List<int> g = <int>[
      for (final FeedIndexGalleryRow r in galleries) r.id,
    ];
    drop('scenes_tags', 'scene_id', s);
    drop('performers_scenes', 'scene_id', s);
    drop('galleries_tags', 'gallery_id', g);
    drop('performers_galleries', 'gallery_id', g);
  }

  /// `head` + [rows] as `VALUES` tuples of [tuple] + [tail], in statements of at
  /// most [feedMaxSqlVars] × 2 variables (under SQLite's oldest limit of
  /// 999), rows in order. Nothing for no rows.
  void _multiRow(
    Batch b,
    String head,
    String tuple,
    List<List<Object?>> rows, {
    String tail = '',
  }) {
    if (rows.isEmpty) return;
    final int per = math.max(1, (feedMaxSqlVars * 2 - 1) ~/ rows.first.length);
    for (int i = 0; i < rows.length; i += per) {
      final int end = math.min(rows.length, i + per);
      b.customStatement(
        head + List<String>.filled(end - i, tuple).join(', ') + tail,
        <Object?>[for (int k = i; k < end; k++) ...rows[k]],
      );
    }
  }

  /// Names upserted so renames propagate (`AO:feed-backend.py:1114-1127`).
  void _writeLookups(Batch b, FeedIndexLookups l, {String suffix = ''}) {
    void upsert(String table, Map<int, String> names) => _multiRow(
      b,
      'INSERT INTO $table$suffix (id, name) VALUES ',
      '(?, ?)',
      <List<Object?>>[
        for (final MapEntry<int, String> e in names.entries)
          <Object?>[e.key, e.value],
      ],
      tail: ' ON CONFLICT(id) DO UPDATE SET name = excluded.name',
    );

    upsert('performers', l.performers);
    upsert('studios', l.studios);
    upsert('tags', l.tags);
  }
}
