/// Sort defaults and memory (D49), kept on this device per server.
///
/// * Browse lists remember the last sort per kind (scenes, galleries,
///   images, performers, studios, tags, groups, markers). With nothing
///   remembered a list starts from the server's default filter (D41.4).
///   Lists on performer / studio / tag / group pages follow the same
///   per-kind choice.
/// * Gallery images have one default order for every gallery: file name
///   in natural order (`path` ascending; the server sorts it with its
///   `NATURAL_CI` collation, so 2.jpg comes before 10.jpg) until the user
///   picks another with "Use as default". A sort changed inside a gallery
///   applies to that visit only.
/// * For you, Feed and Reels keep no sort memory (Reels has its own
///   filter).
///
/// Stored as one small JSON value under the server's preference prefix
/// ([ServerRegistry.serverPrefix]), so deleting a server with "wipe local
/// data" removes it too. The value carries a version (`v`) for later
/// migrations. Nothing reaches the server: the web UI sees a sort only when
/// the user saves it as the server default filter.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/session/session_providers.dart';
import '../../../core/logging.dart';
import '../../../data/connection/server_registry.dart';
import '../../settings/prefs/app_preferences.dart'
    show appPreferencesStorageProvider;
import '../domain/sort.dart';
import '../model/browse_kind.dart';

/// Default order of a gallery's images: file name, natural order.
const SortSpec galleryFileNameSort = SortSpec('path', SortDirection.asc);

/// The remembered sorts of one server. Immutable.
class SortMemoryState {
  const SortMemoryState({
    this.loaded = false,
    this.browse = const <BrowseKind, SortSpec>{},
    this.galleryImages,
  });

  /// False until the stored value has been read.
  final bool loaded;

  /// Last sort per Browse list kind (random without its seed).
  final Map<BrowseKind, SortSpec> browse;

  /// The user's default for gallery images; null means file name order.
  final SortSpec? galleryImages;

  /// The order a gallery's images start in.
  SortSpec get galleryImagesDefault => galleryImages ?? galleryFileNameSort;

  /// Whether [sort] is the gallery default (a random seed is ignored).
  bool isGalleryDefault(SortSpec sort) =>
      sort.key == galleryImagesDefault.key &&
      sort.direction == galleryImagesDefault.direction;

  static const int version = 1;

  Map<String, Object?> toJson() => <String, Object?>{
    'v': version,
    'browse': <String, Object?>{
      for (final MapEntry<BrowseKind, SortSpec> e in browse.entries)
        e.key.segment: _specJson(e.value),
    },
    'galleryImages': ?_nullableJson(galleryImages),
  };

  /// Reads a stored value; anything unreadable is dropped entry by entry.
  /// A value without `v` (none was written before version 1) is read the
  /// same way.
  static SortMemoryState fromJson(Object? raw) {
    if (raw is! Map) return const SortMemoryState(loaded: true);
    final Map<BrowseKind, SortSpec> browse = <BrowseKind, SortSpec>{};
    final Object? b = raw['browse'];
    if (b is Map) {
      for (final MapEntry<Object?, Object?> e in b.entries) {
        final BrowseKind? kind = BrowseKind.fromSegment('${e.key}');
        final SortSpec? s = _specFrom(e.value);
        if (kind != null && s != null && rememberable(kind, s)) {
          browse[kind] = s;
        }
      }
    }
    final SortSpec? g = _specFrom(raw['galleryImages']);
    return SortMemoryState(
      loaded: true,
      browse: browse,
      galleryImages: g != null && rememberable(BrowseKind.image, g) ? g : null,
    );
  }

  /// Only keys of the kind's sort menu are remembered (a context sort such
  /// as a group's scene number stays with its list).
  static bool rememberable(BrowseKind kind, SortSpec s) =>
      SortCatalog.lookup(kind.entity, s.key) != null &&
      s.key != 'group_scene_number';

  static Map<String, String> _specJson(SortSpec s) => <String, String>{
    'sort': s.key,
    'dir': s.direction.wire,
  };

  static Map<String, String>? _nullableJson(SortSpec? s) =>
      s == null ? null : _specJson(s);

  static SortSpec? _specFrom(Object? raw) {
    if (raw is! Map) return null;
    final Object? key = raw['sort'];
    if (key is! String || key.isEmpty) return null;
    return SortSpec.parse(
      key,
      SortDirection.fromWire(raw['dir']),
      useRandomSeed: false,
    );
  }

  SortMemoryState copyWith({
    Map<BrowseKind, SortSpec>? browse,
    SortSpec? galleryImages,
    bool clearGalleryImages = false,
  }) => SortMemoryState(
    loaded: loaded,
    browse: browse ?? this.browse,
    galleryImages: clearGalleryImages
        ? null
        : (galleryImages ?? this.galleryImages),
  );
}

/// Reads and writes one server's sort memory in shared preferences.
class SortMemoryStore {
  SortMemoryStore(this.serverId, this._preferences);

  final String serverId;
  final Future<SharedPreferences> Function() _preferences;

  static const String keySuffix = 'sort.memory';

  String get key => '${ServerRegistry.serverPrefix(serverId)}$keySuffix';

  Future<SortMemoryState> read() async {
    final String? raw = (await _preferences()).getString(key);
    if (raw == null) return const SortMemoryState(loaded: true);
    try {
      return SortMemoryState.fromJson(jsonDecode(raw));
    } on FormatException {
      return const SortMemoryState(loaded: true);
    }
  }

  Future<void> write(SortMemoryState s) async {
    final SharedPreferences p = await _preferences();
    if (s.browse.isEmpty && s.galleryImages == null) {
      await p.remove(key);
    } else {
      await p.setString(key, jsonEncode(s.toJson()));
    }
  }
}

/// The active server's sort memory. Without a server it lives in memory
/// only. Writes are chained so the last one wins.
class SortMemoryController extends Notifier<SortMemoryState> {
  SortMemoryStore? _store;
  Completer<SortMemoryState> _ready = Completer<SortMemoryState>();
  Future<void> _pending = Future<void>.value();

  @override
  SortMemoryState build() {
    final String? id = ref.watch(activeServerProvider.select((s) => s?.id));
    final Future<SharedPreferences> Function() prefs = ref.watch(
      appPreferencesStorageProvider,
    );
    final Completer<SortMemoryState> previous = _ready;
    final Completer<SortMemoryState> ready = Completer<SortMemoryState>();
    _ready = ready;
    // Anyone still waiting on an earlier server gets this one's answer.
    if (!previous.isCompleted) ready.future.then(previous.complete);
    if (id == null) {
      _store = null;
      const SortMemoryState empty = SortMemoryState(loaded: true);
      ready.complete(empty);
      return empty;
    }
    final SortMemoryStore store = SortMemoryStore(id, prefs);
    _store = store;
    store
        .read()
        .catchError((Object e) {
          logger.warn('Sort memory unreadable: $e');
          return const SortMemoryState(loaded: true);
        })
        .then((SortMemoryState stored) {
          if (!ref.mounted || !identical(_store, store)) return;
          final SortMemoryState early = state;
          if (early.browse.isEmpty && early.galleryImages == null) {
            state = stored;
          } else {
            // Changed before the stored value arrived: keep both.
            _set(
              stored.copyWith(
                browse: <BrowseKind, SortSpec>{
                  ...stored.browse,
                  ...early.browse,
                },
                galleryImages: early.galleryImages,
              ),
            );
          }
          if (!ready.isCompleted) ready.complete(state);
        });
    return const SortMemoryState();
  }

  /// The memory once it has been read (at once when it already has).
  Future<SortMemoryState> ready() =>
      state.loaded ? Future<SortMemoryState>.value(state) : _ready.future;

  /// Remembers [sort] as the last sort of [kind]'s lists.
  void rememberBrowse(BrowseKind kind, SortSpec sort) {
    if (!SortMemoryState.rememberable(kind, sort)) return;
    final SortSpec s = SortSpec(sort.key, sort.direction);
    if (state.browse[kind] == s) return;
    _set(
      state.copyWith(browse: <BrowseKind, SortSpec>{...state.browse, kind: s}),
    );
  }

  /// Seeds [kind] with [sort] when nothing is remembered for it yet (the
  /// sort of a list restored from before sort memory existed).
  Future<void> seedBrowse(BrowseKind kind, SortSpec sort) async {
    await ready();
    if (!ref.mounted || state.browse.containsKey(kind)) return;
    rememberBrowse(kind, sort);
  }

  /// "Reset to default": [kind] starts from the server default again.
  void forgetBrowse(BrowseKind kind) {
    if (!state.browse.containsKey(kind)) return;
    _set(
      state.copyWith(
        browse: <BrowseKind, SortSpec>{...state.browse}..remove(kind),
      ),
    );
  }

  /// "Use as default" in a gallery's sort sheet: [sort] becomes the order
  /// every gallery's images start in.
  void setGalleryImagesDefault(SortSpec sort) {
    final SortSpec s = SortSpec(sort.key, sort.direction);
    if (!SortMemoryState.rememberable(BrowseKind.image, s)) return;
    _set(
      s == galleryFileNameSort
          ? state.copyWith(clearGalleryImages: true)
          : state.copyWith(galleryImages: s),
    );
  }

  void _set(SortMemoryState next) {
    state = next;
    final SortMemoryStore? store = _store;
    if (store == null) return;
    _pending = _pending
        .then((_) => store.write(next))
        .catchError((Object e) => logger.warn('Sort memory not saved: $e'));
  }

  /// Completes when every write so far has finished (tests).
  Future<void> get flushed => _pending;
}

final NotifierProvider<SortMemoryController, SortMemoryState>
sortMemoryProvider = NotifierProvider<SortMemoryController, SortMemoryState>(
  SortMemoryController.new,
);

/// The one order every gallery starts in (D49, OC184): the remembered
/// default with a random seed resolved once, so the Feed card's collage,
/// a tap on one of its photos and the viewer's grid first page read the
/// same order — random included. Recomputed — and the collages with it —
/// when the user picks a new default with "Use as default".
final Provider<SortSpec> galleryImagesDefaultSortProvider =
    Provider<SortSpec>((Ref ref) {
      final SortSpec sort = ref.watch(
        sortMemoryProvider.select(
          (SortMemoryState s) => s.galleryImagesDefault,
        ),
      );
      return sort.withResolvedRandom(math.Random().nextInt);
    });
