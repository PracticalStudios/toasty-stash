import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/connection/server_registry.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/domain/filter_entity.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';

export '../../../data/repos/entities/entity_repositories.dart'
    show
        DeleteOptions,
        EditEntity,
        EditMarkerScene,
        EditServerSettings,
        EditSnapshot;

/// One item a picker offers.
class EditPick {
  const EditPick(
    this.id,
    this.name, {
    this.disambiguation,
    this.aliases = const <String>[],
  });
  final String id;
  final String name;

  /// A performer's disambiguation, when the search answer carried one
  /// (D101: the create confirm shows it beside a similar name).
  final String? disambiguation;

  /// Alias names, when a search answer carries them: the similar-name
  /// check looks at them too, with no extra request. The pickers' search
  /// (one page of names) does not load aliases today.
  final List<String> aliases;

  /// A stored linkMany value (`[{id, name}]`, as in `EditSnapshot.values`)
  /// as picker items; rows without an id are left out.
  static List<EditPick> fromStored(Object? stored) => <EditPick>[
    if (stored is List)
      for (final Object? x in stored)
        if (x is Map && x['id'] != null)
          EditPick('${x['id']}', '${x['name'] ?? x['id']}'),
  ];
}

/// One page of picker names, and whether the server holds more.
class PickPage {
  const PickPage(this.items, {required this.hasMore});
  final List<EditPick> items;
  final bool hasMore;
}

/// A source that can read the picker search page by page. The pickers use
/// it when the [EditSource] has it, and show a single page otherwise.
abstract interface class PagedPickSearch {
  Future<Result<PickPage>> searchPage(
    EditEntity kind,
    String query, {
    required int page,
  });
}

/// Everything the editors, pickers and delete confirmations read and
/// write for one server. The real implementation is [SessionEditSource];
/// tests pass fakes.
abstract class EditSource {
  /// Id of the server, for keying stored drafts.
  String get serverId;

  /// The editable fields of [kind] [id]; `Ok(null)` when it's gone.
  Future<Result<EditSnapshot?>> load(EditEntity kind, String id);

  /// A new marker's scene; `Ok(null)` when unknown.
  Future<Result<EditMarkerScene?>> markerScene(String sceneId);

  /// Trash folder, delete defaults and picker create rules.
  Future<Result<EditServerSettings>> settings();

  /// Full update (only the given fields). Blocked while offline.
  Future<Result<EditSnapshot>> update(
    EditEntity kind,
    String id,
    Map<String, Object?> input,
  );

  /// Creates an item. Blocked while offline.
  Future<Result<EditSnapshot>> create(
    EditEntity kind,
    Map<String, Object?> input,
  );

  /// Deletes an item; `Ok(true)` only when the server confirmed it.
  /// Blocked while offline.
  Future<Result<bool>> delete(
    EditEntity kind,
    String id,
    DeleteOptions options,
  );

  /// Name search for pickers (first page, name order).
  Future<Result<List<EditPick>>> search(EditEntity kind, String query);
}

/// Reads how many items link an item, for the undo's "delete only an
/// unused item" check (D101 5 B). Session sources implement it; a source
/// without it makes the undo keep its created items (an unchecked delete
/// is never taken).
abstract interface class ItemUsageReader {
  /// How many items link [kind] [id]. `Ok` with the sum of the item's own
  /// count fields (one read); a missing item reads as 1 (in use), so
  /// nothing is deleted on an unclear answer.
  Future<Result<int>> itemUsage(EditEntity kind, String id);
}

/// [ItemUsageReader] over one session's entity repositories: the item's
/// own counts cover every kind that can link it (scenes, galleries,
/// images, performers, studios, groups, tags, markers). One detail read.
Future<Result<int>> itemUsageCount(
  EntityRepositories entities,
  EditEntity kind,
  String id,
) async {
  switch (kind) {
    case EditEntity.tag:
      final Result<TagDetail?> r = await entities.tags.detail(id);
      return r.map(
        (TagDetail? d) => d == null
            ? 1
            : d.card.sceneCount +
                  d.card.sceneMarkerCount +
                  d.card.imageCount +
                  d.card.galleryCount +
                  d.card.performerCount +
                  d.card.studioCount +
                  d.card.groupCount +
                  d.card.parentCount +
                  d.card.childCount,
      );
    case EditEntity.performer:
      final Result<PerformerDetail?> r = await entities.performers.detail(id);
      return r.map(
        (PerformerDetail? d) => d == null
            ? 1
            : d.card.sceneCount +
                  d.card.imageCount +
                  d.card.galleryCount +
                  d.card.groupCount +
                  d.card.performerCount,
      );
    case EditEntity.studio:
      final Result<StudioDetail?> r = await entities.studios.detail(id);
      return r.map(
        (StudioDetail? d) => d == null
            ? 1
            : d.card.sceneCount +
                  d.card.imageCount +
                  d.card.galleryCount +
                  d.card.performerCount +
                  d.card.groupCount +
                  d.card.childCount +
                  (d.card.parent == null ? 0 : 1),
      );
    case EditEntity.group:
      final Result<GroupDetail?> r = await entities.groups.detail(id);
      return r.map(
        (GroupDetail? d) => d == null
            ? 1
            : d.card.sceneCount +
                  d.card.performerCount +
                  d.card.subGroupCount +
                  (d.card.containingGroups.isEmpty ? 0 : 1),
      );
    case EditEntity.gallery:
      final Result<GalleryDetail?> r = await entities.galleries.detail(id);
      return r.map(
        (GalleryDetail? d) =>
            d == null ? 1 : d.card.imageCount + d.card.sceneCount,
      );
    case EditEntity.scene:
    case EditEntity.image:
    case EditEntity.marker:
      return const Ok<int>(1); // Never created from a picker: keep.
  }
}

/// The Browse filter kind of an edit kind (picker searches).
FilterEntity filterEntityOf(EditEntity kind) => switch (kind) {
  EditEntity.scene => FilterEntity.scene,
  EditEntity.performer => FilterEntity.performer,
  EditEntity.studio => FilterEntity.studio,
  EditEntity.tag => FilterEntity.tag,
  EditEntity.group => FilterEntity.group,
  EditEntity.gallery => FilterEntity.gallery,
  EditEntity.image => FilterEntity.image,
  EditEntity.marker => FilterEntity.sceneMarker,
};

/// [EditSource] over the active [ServerSession]: reads through
/// `session.run` (editors start from the server's current values), writes
/// through `session.mutate` (blocked offline, late answers dropped).
/// Every successful write drops the memoized list counts.
class SessionEditSource
    implements EditSource, PagedPickSearch, ItemUsageReader {
  SessionEditSource(this.session, {BrowseSource? browse})
    : _browse = browse ?? SessionBrowseSource(session);

  final ServerSession session;
  final BrowseSource _browse;

  EditRepository get _repo => session.entities.edits;

  @override
  String get serverId => session.server.id;

  @override
  Future<Result<EditSnapshot?>> load(EditEntity kind, String id) =>
      session.run(() => _repo.load(kind, id));

  @override
  Future<Result<EditMarkerScene?>> markerScene(String sceneId) =>
      session.run(() => _repo.markerScene(sceneId));

  @override
  Future<Result<EditServerSettings>> settings() => session.run(_repo.settings);

  @override
  Future<Result<EditSnapshot>> update(
    EditEntity kind,
    String id,
    Map<String, Object?> input,
  ) => _written(session.mutate(() => _repo.update(kind, id, input)));

  @override
  Future<Result<EditSnapshot>> create(
    EditEntity kind,
    Map<String, Object?> input,
  ) => _written(session.mutate(() => _repo.create(kind, input)));

  @override
  Future<Result<bool>> delete(
    EditEntity kind,
    String id,
    DeleteOptions options,
  ) =>
      _written(session.mutate(() => _repo.destroy(kind, id, options: options)));

  /// Name search for pickers (first page, name order); a performer's
  /// disambiguation comes along so the create confirm can show it (D101).
  @override
  Future<Result<List<EditPick>>> search(EditEntity kind, String query) async {
    final Result<PickPage> r = await searchPage(kind, query, page: 1);
    return r.map((PickPage p) => p.items);
  }

  /// One page of the same search; the pickers ask for page 2, 3, ... as the
  /// list is scrolled, so any number of names stays reachable.
  @override
  Future<Result<PickPage>> searchPage(
    EditEntity kind,
    String query, {
    required int page,
  }) async {
    final BrowseKind? browse = BrowseKind.fromEntity(filterEntityOf(kind));
    if (browse == null) {
      return const Ok<PickPage>(PickPage(<EditPick>[], hasMore: false));
    }
    final Result<BrowsePage> r = await _browse.list(
      browse,
      page: page,
      perPage: SessionBrowseSource.lookupPageSize,
      sort:
          browse == BrowseKind.scene ||
              browse == BrowseKind.image ||
              browse == BrowseKind.gallery ||
              browse == BrowseKind.marker
          ? 'title'
          : 'name',
      direction: 'ASC',
      q: query.trim().isEmpty ? null : query.trim(),
    );
    return r.map(
      (BrowsePage p) => PickPage(
        <EditPick>[
          for (final BrowseItem i in p.items)
            EditPick(i.id, i.title, disambiguation: i.subtitle),
        ],
        hasMore: p.items.isNotEmpty && p.page * p.perPage < p.count,
      ),
    );
  }

  @override
  Future<Result<int>> itemUsage(EditEntity kind, String id) =>
      session.run(() => itemUsageCount(session.entities, kind, id));

  Future<Result<T>> _written<T>(Future<Result<T>> write) async {
    final Result<T> r = await write;
    if (r.isOk) session.entities.invalidateCounts();
    return r;
  }
}

/// The active session's [EditSource]; null while no server is open.
final Provider<EditSource?> editSourceProvider = Provider<EditSource?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  return session == null ? null : SessionEditSource(session);
});

/// The most-used tags by scene count, for the tag picker's "Most used"
/// section (D93 2): one ordinary tag page through the Browse source, using
/// the tag list's own "Scene Count" sort. The card model already carries
/// the name, so a 100k-tag library costs one cached page of 5.
final tagMostUsedProvider = FutureProvider.autoDispose<List<EditPick>>((
  Ref ref,
) async {
  final BrowseSource? source = ref.watch(browseSourceProvider);
  if (source == null) return const <EditPick>[];
  final Result<BrowsePage> r = await source.list(
    BrowseKind.tag,
    page: 1,
    perPage: 5,
    sort: 'scenes_count',
    direction: 'DESC',
  );
  return <EditPick>[
    for (final BrowseItem i in r.valueOrNull?.items ?? const <BrowseItem>[])
      EditPick(i.id, i.title),
  ];
});

/// One build of [editServerSettingsProvider], as the app tracks it. [failed]
/// is null while the read is pending, then true or false once it lands. A new
/// build makes a new record, so an old record never speaks for a newer read.
class SettingsRead {
  /// Null while the read is pending, then whether it failed. Only
  /// [editServerSettingsProvider]'s body writes it. A build with no edit
  /// source (signed out) records false, so an old failure never outlives it.
  bool? failed;
}

/// The latest [SettingsRead] of [editServerSettingsProvider], or null before
/// the first build. A plain mutable holder: the settings provider's body
/// writes it (a plain field, not provider state) on every build and when the
/// read lands. It exists because Riverpod has no public way to look at a
/// provider's state without forcing a build, and an invalidated provider that
/// is rebuilding reports its previous error as a loading state with an error
/// (`hasError` true), which the pickers misread as a fresh failure.
final Provider<SettingsReadHolder> settingsReadHolderProvider =
    Provider<SettingsReadHolder>((Ref ref) => SettingsReadHolder());

class SettingsReadHolder {
  SettingsRead? latest;

  /// True when the newest build's read has landed as a failure. It stays
  /// true after a drop until the next build starts, so a repeated drop is
  /// harmless (an invalidate of a provider already rebuilding).
  bool get lastFailed => latest?.failed == true;
}

/// Server settings for the delete confirmation and pickers, read once per
/// session. A success is kept for the session. A failure is held by the
/// provider until something drops it: the delete dialogs drop it through
/// [readSettingsOrDefaults], and each picker drops it once when it opens
/// through [dropSettingsFailureOnOpen], so the next open asks again. Both
/// find out about a failure from [settingsReadHolderProvider], never by
/// reading this provider. The pickers watch this provider and show the
/// built-in defaults while the read is pending or has failed; they never
/// drop it while it is pending or after a success.
final FutureProvider<EditServerSettings> editServerSettingsProvider =
    FutureProvider<EditServerSettings>((Ref ref) async {
      final SettingsReadHolder holder = ref.read(settingsReadHolderProvider);
      final SettingsRead mine = SettingsRead();
      holder.latest = mine;
      final EditSource? source = ref.watch(editSourceProvider);
      if (source == null) {
        mine.failed = false;
        return const EditServerSettings();
      }
      final Result<EditServerSettings> r;
      try {
        r = await source.settings();
      } catch (_) {
        // A source that throws instead of answering Err still counts as a
        // failure, so it is dropped like any other.
        mine.failed = true;
        rethrow;
      }
      return switch (r) {
        Ok<EditServerSettings>(:final EditServerSettings value) => () {
          mine.failed = false;
          return value;
        }(),
        Err<EditServerSettings>(:final Failure failure) => () {
          mine.failed = true;
          throw failure;
        }(),
      };
    }, retry: (int count, Object error) =>
        // No retries: the delete dialogs and pickers fall back to the
        // defaults at once. Riverpod would otherwise hold the dialog for
        // minutes on an unreachable server (stuck-UI audit item 7).
        null);

/// How long a delete dialog waits for the server settings before it shows
/// the built-in defaults. The read itself keeps running and may still be
/// cached.
const Duration settingsWait = Duration(seconds: 3);

/// Reads [editServerSettingsProvider] for a delete dialog: the settings, or
/// the built-in defaults when the read fails or takes longer than [wait].
/// Takes a [ProviderContainer] captured before any await, so no widget ref
/// is touched after the dialog may be gone. If the newest read is known to
/// have failed (an earlier dialog or a picker), it is dropped first, so this
/// open asks again at once. A failed read is dropped only if it is still the
/// newest build (same [SettingsRead]), so a stale failure can't clear a newer
/// value or another server's cache; the check never reads the provider. The
/// drop is attached to the raw read, so it happens whether the failure lands
/// inside [wait] or after the defaults were returned. A success stays cached;
/// a timeout changes nothing. Call it from a handler, never from a build: its
/// drop is synchronous (the pickers, which open from a build, use
/// [dropSettingsFailureOnOpen], which waits for the build to end).
Future<EditServerSettings> readSettingsOrDefaults(
  ProviderContainer container, {
  Duration wait = settingsWait,
}) async {
  try {
    final SettingsReadHolder holder = container.read(
      settingsReadHolderProvider,
    );
    if (holder.lastFailed) container.invalidate(editServerSettingsProvider);
    final Future<EditServerSettings> read = container.read(
      editServerSettingsProvider.future,
    );
    // The build ran synchronously up to its first await, so this is the
    // record of the build that produced [read] (or the pending one it shares).
    final SettingsRead? mine = holder.latest;
    // This handler also absorbs the raw read's error, so the read never
    // becomes an unhandled async error. Only this handler invalidates; the
    // catch below just returns the defaults, so a failure is dropped once.
    unawaited(read.then<void>((_) {}, onError: (Object _) {
      try {
        if (identical(holder.latest, mine)) {
          container.invalidate(editServerSettingsProvider);
        }
      } catch (_) {}
    }));
    try {
      return await read.timeout(wait);
    } catch (_) {
      // A timeout or a failure: the defaults. A timeout deliberately drops
      // nothing; the read may still land and be kept.
      return const EditServerSettings();
    }
  } catch (_) {
    return const EditServerSettings();
  }
}

/// Called when a picker opens (from its initState). If the newest read of
/// the server settings is known to have failed, invalidates once so this open
/// asks again (the picker's watch does the one read). A pending read or a
/// success is left alone. It never reads [editServerSettingsProvider], so it
/// cannot force a read itself; a read that fails again is not dropped again
/// until the next open, so a dead server cannot loop. Takes a
/// [ProviderContainer] captured before any await, and never throws.
///
/// The drop runs in a microtask, after the build that opened the picker:
/// invalidating during a build would mark another mounted watcher (the
/// editor) dirty mid-build, which Flutter rejects. It drops only the record
/// that failed when the picker opened, so a newer read is never touched.
void dropSettingsFailureOnOpen(ProviderContainer container) {
  try {
    final SettingsReadHolder holder = container.read(
      settingsReadHolderProvider,
    );
    if (!holder.lastFailed) return;
    final SettingsRead? failed = holder.latest;
    scheduleMicrotask(() {
      try {
        if (identical(holder.latest, failed) && holder.lastFailed) {
          container.invalidate(editServerSettingsProvider);
        }
      } catch (_) {}
    });
  } catch (_) {}
}

// ------------------------------------------------------------ drafts

/// A stored draft: the values the editor started from ([base], stored
/// form) and the user's values ([draft], draft form).
class StoredDraft {
  const StoredDraft({required this.base, required this.draft});

  final Map<String, Object?> base;
  final Map<String, Object?> draft;

  String encode() =>
      jsonEncode(<String, Object?>{'v': 1, 'base': base, 'draft': draft});

  /// Null for text that is not a draft of this version.
  static StoredDraft? decode(String? text) {
    if (text == null) return null;
    try {
      final Object? j = jsonDecode(text);
      if (j is! Map || j['v'] != 1) return null;
      final Object? base = j['base'];
      final Object? draft = j['draft'];
      if (base is! Map || draft is! Map) return null;
      return StoredDraft(
        base: base.cast<String, Object?>(),
        draft: draft.cast<String, Object?>(),
      );
    } on FormatException {
      return null;
    }
  }
}

/// Unsaved editor drafts on the device, one per server and item, under the
/// server's own preference prefix (so deleting a server with its data
/// removes them). A draft survives rotation, leaving the editor and a
/// process restart until it is saved or discarded.
class EditDraftStore {
  EditDraftStore(this._prefs);

  final Future<SharedPreferences> Function() _prefs;

  static String keyOf(String serverId, String draftKey) =>
      '${ServerRegistry.serverPrefix(serverId)}edit.draft.$draftKey';

  Future<StoredDraft?> read(String serverId, String draftKey) async {
    try {
      return StoredDraft.decode(
        (await _prefs()).getString(keyOf(serverId, draftKey)),
      );
    } catch (_) {
      return null; // No preferences on this platform: nothing stored.
    }
  }

  Future<void> write(String serverId, String draftKey, StoredDraft d) async {
    try {
      await (await _prefs()).setString(keyOf(serverId, draftKey), d.encode());
    } catch (_) {
      // Storage unavailable: the draft lives only while the editor is open.
    }
  }

  Future<void> clear(String serverId, String draftKey) async {
    try {
      await (await _prefs()).remove(keyOf(serverId, draftKey));
    } catch (_) {
      // Nothing stored.
    }
  }
}

final Provider<EditDraftStore> editDraftStoreProvider =
    Provider<EditDraftStore>(
      (Ref ref) => EditDraftStore(SharedPreferences.getInstance),
    );
