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
/// * Home's row chips remember a pick per chip (owner 2026-11-26, D257
///   mirror): keyed by the chip's content ([homeChipContentKey]), not its
///   place, so reordering rows keeps every pick. The row's stored sort
///   stays its default; nothing is written to Stash.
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
    this.homeChips = const <String, SortSpec>{},
  });

  /// False until the stored value has been read.
  final bool loaded;

  /// Last sort per Browse list kind (random without its seed).
  final Map<BrowseKind, SortSpec> browse;

  /// The user's default for gallery images; null means file name order.
  final SortSpec? galleryImages;

  /// A Home row chip's picked sort per chip content key
  /// ([homeChipContentKey]); random without its seed.
  final Map<String, SortSpec> homeChips;

  /// Most Home chip picks kept; the oldest go first.
  static const int homeChipsLimit = 60;

  /// [picks] without the oldest ones past [homeChipsLimit] (map order is
  /// write order).
  static Map<String, SortSpec> capHomeChips(Map<String, SortSpec> picks) {
    if (picks.length <= homeChipsLimit) return picks;
    final Map<String, SortSpec> next = <String, SortSpec>{...picks};
    while (next.length > homeChipsLimit) {
      next.remove(next.keys.first);
    }
    return next;
  }

  /// The order a gallery's images start in.
  SortSpec get galleryImagesDefault => galleryImages ?? galleryFileNameSort;

  /// Whether [sort] is the gallery default (a random seed is ignored).
  bool isGalleryDefault(SortSpec sort) =>
      sort.key == galleryImagesDefault.key &&
      sort.direction == galleryImagesDefault.direction;

  static const int version = 2;

  Map<String, Object?> toJson() => <String, Object?>{
    'v': version,
    'browse': <String, Object?>{
      for (final MapEntry<BrowseKind, SortSpec> e in browse.entries)
        e.key.segment: _specJson(e.value),
    },
    'galleryImages': ?_nullableJson(galleryImages),
    if (homeChips.isNotEmpty)
      'homeChips': <String, Object?>{
        for (final MapEntry<String, SortSpec> e in homeChips.entries)
          e.key: _specJson(e.value),
      },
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
    final Map<String, SortSpec> homeChips = <String, SortSpec>{};
    final Object? h = raw['homeChips'];
    if (h is Map) {
      for (final MapEntry<Object?, Object?> e in h.entries) {
        final String key = '${e.key}';
        final BrowseKind? kind = BrowseKind.fromSegment(key.split('|').first);
        final SortSpec? s = _specFrom(e.value);
        if (kind != null && s != null && rememberableHomeChip(kind, s)) {
          homeChips[key] = s;
        }
      }
    }
    return SortMemoryState(
      loaded: true,
      browse: browse,
      homeChips: capHomeChips(homeChips),
      galleryImages: g != null && rememberable(BrowseKind.image, g) ? g : null,
    );
  }

  /// Only keys of the kind's sort menu are remembered (a context sort such
  /// as a group's scene number stays with its list).
  static bool rememberable(BrowseKind kind, SortSpec s) =>
      SortCatalog.lookup(kind.entity, s.key) != null &&
      s.key != 'group_scene_number';

  /// What a Home chip remembers: [rememberable] sorts, and For you on a
  /// scenes or galleries chip (the direction is stored but ignored).
  static bool rememberableHomeChip(BrowseKind kind, SortSpec s) =>
      s.key == forYouSortKey
      ? kind == BrowseKind.scene || kind == BrowseKind.gallery
      : rememberable(kind, s);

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
    Map<String, SortSpec>? homeChips,
  }) => SortMemoryState(
    loaded: loaded,
    homeChips: homeChips ?? this.homeChips,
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
    if (s.browse.isEmpty && s.galleryImages == null && s.homeChips.isEmpty) {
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

  /// False until the stored record of the active server has been read: an
  /// early change is not written before then (it would replace the record
  /// the read is about to merge it into).
  bool _storedRead = false;

  /// Home chips whose pick was reset before the stored record arrived: the
  /// merge drops their stored picks too.
  final Set<String> _earlyForgot = <String>{};

  /// Stored picks the merge dropped because of [_earlyForgot], for an Undo.
  final Map<String, SortSpec> _droppedByForget = <String, SortSpec>{};

  @override
  SortMemoryState build() {
    final String? id = ref.watch(activeServerProvider.select((s) => s?.id));
    final Future<SharedPreferences> Function() prefs = ref.watch(
      appPreferencesStorageProvider,
    );
    final Completer<SortMemoryState> previous = _ready;
    final Completer<SortMemoryState> ready = Completer<SortMemoryState>();
    _ready = ready;
    _storedRead = false;
    _earlyForgot.clear();
    _droppedByForget.clear();
    // Anyone still waiting on an earlier server gets this one's answer.
    if (!previous.isCompleted) {
      ready.future.then(previous.complete);
    }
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
          // A read that lands after a server switch is a no-op.
          if (!ref.mounted || !identical(_store, store)) return;
          _storedRead = true;
          final SortMemoryState early = state;
          for (final MapEntry<String, SortSpec> e in stored.homeChips.entries) {
            if (_earlyForgot.contains(e.key)) _droppedByForget[e.key] = e.value;
          }
          if (early.browse.isEmpty &&
              early.galleryImages == null &&
              early.homeChips.isEmpty &&
              _earlyForgot.isEmpty) {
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
                homeChips: SortMemoryState.capHomeChips(<String, SortSpec>{
                  for (final MapEntry<String, SortSpec> e
                      in stored.homeChips.entries)
                    if (!_earlyForgot.contains(e.key) &&
                        !early.homeChips.containsKey(e.key))
                      e.key: e.value,
                  // Early picks go last: each is the newest.
                  ...early.homeChips,
                }),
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

  /// Remembers [sort] as the pick of the Home chip with content key [key]
  /// (a chip of [kind]); the oldest picks go past [SortMemoryState.homeChipsLimit].
  void rememberHomeChip(BrowseKind kind, String key, SortSpec sort) {
    if (!SortMemoryState.rememberableHomeChip(kind, sort)) return;
    final SortSpec s = SortSpec(sort.key, sort.direction);
    if (state.homeChips[key] == s) return;
    final Map<String, SortSpec> next = <String, SortSpec>{...state.homeChips}
      ..remove(key)
      ..[key] = s;
    _set(state.copyWith(homeChips: SortMemoryState.capHomeChips(next)));
  }

  /// Drops the picks of Home chips that are not among [live] content keys
  /// (a row deleted or edited meanwhile), so they do not count against the
  /// cap or come back on a row that happens to match later. Does nothing
  /// until the stored memory has been read.
  void pruneHomeChips(Set<String> live) {
    if (!state.loaded) return;
    final Map<String, SortSpec> kept = <String, SortSpec>{
      for (final MapEntry<String, SortSpec> e in state.homeChips.entries)
        if (live.contains(e.key)) e.key: e.value,
    };
    if (kept.length == state.homeChips.length) return;
    _set(state.copyWith(homeChips: kept));
  }

  /// "Reset to default" on a Home chip: it shows its stored sort again.
  void forgetHomeChip(String key) {
    // Before the stored read the map may lack a stored pick: note it anyway.
    if (!_storedRead) _earlyForgot.add(key);
    if (!state.homeChips.containsKey(key)) return;
    _set(
      state.copyWith(
        homeChips: <String, SortSpec>{...state.homeChips}..remove(key),
      ),
    );
  }

  /// Takes back a [forgetHomeChip] made before the stored read arrived (the
  /// editor's Undo of a delete): the stored pick of [key] survives the merge.
  void unforgetHomeChip(BrowseKind kind, String key) {
    if (!_storedRead) {
      // The merge has not run: it will now keep the stored pick.
      _earlyForgot.remove(key);
      return;
    }
    // The merge has run: restore the pick it dropped, if it dropped one.
    _earlyForgot.remove(key);
    final SortSpec? dropped = _droppedByForget.remove(key);
    if (dropped != null) rememberHomeChip(kind, key, dropped);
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
    if (!_storedRead) return;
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
final Provider<SortSpec> galleryImagesDefaultSortProvider = Provider<SortSpec>((
  Ref ref,
) {
  final SortSpec sort = ref.watch(
    sortMemoryProvider.select((SortMemoryState s) => s.galleryImagesDefault),
  );
  return sort.withResolvedRandom(math.Random().nextInt);
});
