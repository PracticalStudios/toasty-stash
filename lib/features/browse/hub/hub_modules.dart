/// The user's Browse hub modules (D66.4, D72.3): the ordered list of
/// shelves under the eight library tiles and the Saved filters row, kept
/// on this device per server.
///
/// With nothing stored a server starts with the "Balanced" set (Recently
/// added scenes, Continue watching, Top rated, Library stats; D78: no Saved
/// filters module, the fixed Saved filters row sits right above). Stored as one small JSON value under the server's preference
/// prefix ([ServerRegistry.serverPrefix]), so deleting a server with "wipe
/// local data" removes it too. Nothing reaches the server.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/session/session_providers.dart';
import '../../../core/logging.dart';
import '../../../data/connection/server_registry.dart';
import '../../settings/prefs/app_preferences.dart'
    show appPreferencesStorageProvider;
import '../domain/sort.dart';
import '../model/browse_kind.dart';

/// The thirteen modules the hub offers (D72.3, D82.13), in the decision
/// page's order.
enum HubModuleKind {
  saved('saved'),
  recent('recent'),
  continueWatching('continue'),
  random('random'),
  top('top'),
  performer('performer'),
  shelf('shelf'),
  onThisDay('onthisday'),
  unrated('unrated'),
  stats('stats'),
  galleries('galleries'),
  markers('markers'),
  savedFilter('filter');

  const HubModuleKind(this.wire);

  /// Stored name.
  final String wire;

  /// Needs a pick when it is added — a performer, tag or studio for
  /// [performer] and [shelf], a saved filter for [savedFilter]; such a
  /// module can be added more than once (one per pick).
  bool get needsChoice =>
      this == performer || this == shelf || this == savedFilter;

  static HubModuleKind? fromWire(Object? s) {
    for (final HubModuleKind k in values) {
      if (k.wire == s) return k;
    }
    return null;
  }

  /// Whether the module is one sideways shelf of cards (everything but the
  /// Saved filters cards row and the Library stats block).
  bool get isShelf => this != saved && this != stats;

  /// Whether the module has a per-module settings page (D83.14): every list
  /// module. The Saved filters cards row has nothing to tune.
  bool get hasSettings => this != saved;

  /// Card counts apply to every shelf, including a Saved filter shelf and a
  /// performer, tag or studio shelf.
  bool get hasCardCount => isShelf;

  /// Sorts a module can be re-ordered by (D83.14: "where it makes sense").
  /// The first choice is the module's default.
  bool get hasSort =>
      this == recent ||
      this == top ||
      this == performer ||
      this == shelf ||
      this == unrated ||
      this == markers;

  /// Time ranges an "added at" shelf can be limited to (D83.14: "where it
  /// makes sense"); not on Continue watching, gallery history or On this
  /// day, whose window is fixed.
  bool get hasTimeRange =>
      this == recent ||
      this == top ||
      this == performer ||
      this == shelf ||
      this == unrated;
}

/// One number the Library stats module can show (D83.14, `d82-batch.html`
/// section 14), in the decision page's list order.
enum HubStatKind {
  runtime('runtime'),
  storage('storage'),
  week('week'),
  organized('organized'),
  scenes('scenes'),
  favorites('favorites'),
  galleries('galleries'),
  images('images'),
  performers('performers'),
  unrated('unrated');

  const HubStatKind(this.wire);

  /// Stored name.
  final String wire;

  static HubStatKind? fromWire(Object? s) {
    for (final HubStatKind k in values) {
      if (k.wire == s) return k;
    }
    return null;
  }
}

/// Every stat, in the settings list's default order.
const List<HubStatKind> hubStatOrderDefault = HubStatKind.values;

/// Shown with nothing stored (D72.3, D83.14): today's four cells, so a hub
/// that was never customised looks exactly as before.
const Set<HubStatKind> hubStatsShownDefault = <HubStatKind>{
  HubStatKind.runtime,
  HubStatKind.storage,
  HubStatKind.week,
  HubStatKind.organized,
};

/// Card counts a shelf can show (D83.14).
const List<int> hubCardCountOptions = <int>[6, 12, 24];

/// Cards per shelf with nothing stored (today's 12).
const int hubDefaultCardCount = 12;

/// A shelf's time range (D83.14, `d82-batch.html` section 14).
enum HubTimeRange {
  days30('30d'),
  year('year'),
  all('all');

  const HubTimeRange(this.wire);

  /// Stored name.
  final String wire;

  static HubTimeRange? fromWire(Object? s) {
    for (final HubTimeRange r in values) {
      if (r.wire == s) return r;
    }
    return null;
  }
}

/// One module on the hub. [target] and [targetId] name the pick of a
/// [HubModuleKind.needsChoice] module (a performer, or a tag or studio);
/// a [HubModuleKind.savedFilter] module keeps its saved filter id in
/// [targetId] and its name in [targetName] ([target] is null).
///
/// The optional fields are the module's per-module settings (D83.14): how
/// many cards a shelf shows, an optional sort, an optional time range and,
/// for Library stats, which numbers show and in what order. Null means the
/// module's default (today's behaviour).
@immutable
class HubModule {
  const HubModule(
    this.kind, {
    this.target,
    this.targetId,
    this.targetName,
    this.cards,
    this.sort,
    this.sortDir,
    this.range,
    this.statOrder,
    this.statShown,
  });

  final HubModuleKind kind;
  final BrowseKind? target;
  final String? targetId;
  final String? targetName;

  /// Cards a shelf shows ([hubCardCountOptions]); null: [hubDefaultCardCount].
  final int? cards;

  /// The shelf's sort key (`created_at`, `rating`, ...); null: the module's
  /// own sort.
  final String? sort;
  final SortDirection? sortDir;

  /// The shelf's time range; null: all time.
  final HubTimeRange? range;

  /// Library stats: every stat in the settings list's order. Null: the
  /// default order ([hubStatOrderDefault]).
  final List<HubStatKind>? statOrder;

  /// Library stats: the numbers that show (a subset of [statOrder]). Null:
  /// today's four ([hubStatsShownDefault]); an empty set means none.
  final Set<HubStatKind>? statShown;

  /// Identity on the hub: one of each plain kind, one per pick. Settings do
  /// not change it, so a module keeps its place when they change.
  String get key => '${kind.wire}:${target?.segment ?? ''}:${targetId ?? ''}';

  /// The shelf's card count (the default when unset).
  int get cardCount => cards ?? hubDefaultCardCount;

  /// Library stats: the order of the settings list (the default when unset).
  List<HubStatKind> get orderedStats => statOrder ?? hubStatOrderDefault;

  /// Library stats: the numbers that show (today's four when unset).
  Set<HubStatKind> get shownStats => statShown ?? hubStatsShownDefault;

  /// The same module with no per-module settings (Reset this module).
  HubModule withoutSettings() => HubModule(
    kind,
    target: target,
    targetId: targetId,
    targetName: targetName,
  );

  /// A copy with the given settings replaced (unset ones stay).
  HubModule copyWith({
    int? cards,
    String? sort,
    SortDirection? sortDir,
    HubTimeRange? range,
    List<HubStatKind>? statOrder,
    Set<HubStatKind>? statShown,
  }) => HubModule(
    kind,
    target: target,
    targetId: targetId,
    targetName: targetName,
    cards: cards ?? this.cards,
    sort: sort ?? this.sort,
    sortDir: sortDir ?? this.sortDir,
    range: range ?? this.range,
    statOrder: statOrder ?? this.statOrder,
    statShown: statShown ?? this.statShown,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.wire,
    'target': ?target?.segment,
    'id': ?targetId,
    'name': ?targetName,
    'cards': ?cards,
    'sort': ?sort,
    'sortDir': ?sortDir?.wire,
    'range': ?range?.wire,
    if (statOrder != null)
      'statOrder': <String>[for (final HubStatKind s in statOrder!) s.wire],
    if (statShown != null)
      'statShown': <String>[for (final HubStatKind s in statShown!) s.wire],
  };

  /// Null for anything unreadable, or a pick module without its pick.
  static HubModule? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final HubModuleKind? kind = HubModuleKind.fromWire(raw['kind']);
    if (kind == null) return null;
    final int? cards = _readCards(raw['cards']);
    final String? sort = _readSort(raw['sort']);
    final SortDirection? sortDir = SortDirection.fromWire(raw['sortDir']);
    final HubTimeRange? range = HubTimeRange.fromWire(raw['range']);
    final List<HubStatKind>? statOrder = _readStatOrder(raw['statOrder']);
    final Set<HubStatKind>? statShown = _readStatShown(raw['statShown']);
    HubModule make({
      BrowseKind? target,
      String? targetId,
      String? targetName,
    }) => HubModule(
      kind,
      target: target,
      targetId: targetId,
      targetName: targetName,
      cards: cards,
      sort: sort,
      sortDir: sortDir,
      range: range,
      statOrder: statOrder,
      statShown: statShown,
    );
    if (!kind.needsChoice) return make();
    final Object? name = raw['name'];
    final Object? id = raw['id'];
    // A saved filter shelf carries a saved filter id (not a Browse pick).
    if (kind == HubModuleKind.savedFilter) {
      if (id is! String || id.isEmpty) return null;
      return make(targetId: id, targetName: name is String ? name : null);
    }
    final BrowseKind? target = BrowseKind.fromSegment('${raw['target']}');
    if (target == null || id is! String || id.isEmpty) return null;
    final bool ok = kind == HubModuleKind.performer
        ? target == BrowseKind.performer
        : target == BrowseKind.tag || target == BrowseKind.studio;
    if (!ok) return null;
    return make(
      target: target,
      targetId: id,
      targetName: name is String ? name : null,
    );
  }

  @override
  bool operator ==(Object other) => other is HubModule && other.key == key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() => 'HubModule($key)';
}

int? _readCards(Object? v) =>
    v is int && hubCardCountOptions.contains(v) ? v : null;

String? _readSort(Object? v) => v is String && v.isNotEmpty ? v : null;

/// The full stat order; null when absent, an empty list when the stored one
/// is empty (so "none shown" and the default are told apart).
List<HubStatKind>? _readStatOrder(Object? v) {
  if (v is! List) return null;
  final List<HubStatKind> out = <HubStatKind>[];
  final Set<HubStatKind> seen = <HubStatKind>{};
  for (final Object? e in v) {
    final HubStatKind? k = HubStatKind.fromWire(e);
    if (k != null && seen.add(k)) out.add(k);
  }
  return out;
}

/// The shown stats; null when absent, an empty set when the stored one is
/// empty (so "none shown" and the default are told apart).
Set<HubStatKind>? _readStatShown(Object? v) {
  if (v is! List) return null;
  final Set<HubStatKind> out = <HubStatKind>{};
  for (final Object? e in v) {
    final HubStatKind? k = HubStatKind.fromWire(e);
    if (k != null) out.add(k);
  }
  return out;
}

/// The decision page's recommended "Balanced" set (D72.3), less the Saved
/// filters module (D78: the fixed Saved filters row already shows them; the
/// module stays addable in Edit). A stored set is kept as it is.
const List<HubModule> balancedHubModules = <HubModule>[
  HubModule(HubModuleKind.recent),
  HubModule(HubModuleKind.continueWatching),
  HubModule(HubModuleKind.top),
  HubModule(HubModuleKind.stats),
];

/// One server's hub. Immutable.
class HubModulesState {
  const HubModulesState({
    this.loaded = false,
    this.modules = const <HubModule>[],
    this.customized = false,
  });

  /// False until the stored value has been read (the hub shows no modules
  /// until then, so the default set never flashes before the user's own).
  final bool loaded;
  final List<HubModule> modules;

  /// Whether the user changed the set (false: the Balanced default).
  final bool customized;

  static const int version = 1;

  static const HubModulesState defaults = HubModulesState(
    loaded: true,
    modules: balancedHubModules,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'v': version,
    'modules': <Object?>[for (final HubModule m in modules) m.toJson()],
  };

  /// Reads a stored value; unreadable entries and repeats are dropped.
  static HubModulesState fromJson(Object? raw) {
    if (raw is! Map || raw['modules'] is! List) return defaults;
    final List<HubModule> list = <HubModule>[];
    final Set<String> seen = <String>{};
    for (final Object? e in raw['modules'] as List<Object?>) {
      final HubModule? m = HubModule.fromJson(e);
      if (m != null && seen.add(m.key)) list.add(m);
    }
    return HubModulesState(
      loaded: true,
      modules: List<HubModule>.unmodifiable(list),
      customized: true,
    );
  }
}

/// Reads and writes one server's hub in shared preferences.
class HubModulesStore {
  HubModulesStore(this.serverId, this._preferences);

  final String serverId;
  final Future<SharedPreferences> Function() _preferences;

  static const String keySuffix = 'browse.hub.modules';

  String get key => '${ServerRegistry.serverPrefix(serverId)}$keySuffix';

  Future<HubModulesState> read() async {
    final String? raw = (await _preferences()).getString(key);
    if (raw == null) return HubModulesState.defaults;
    try {
      return HubModulesState.fromJson(jsonDecode(raw));
    } on FormatException {
      return HubModulesState.defaults;
    }
  }

  Future<void> write(HubModulesState s) async {
    final SharedPreferences p = await _preferences();
    if (!s.customized) {
      await p.remove(key);
    } else {
      await p.setString(key, jsonEncode(s.toJson()));
    }
  }
}

/// The active server's hub modules. Without a server it lives in memory
/// only. Writes are chained so the last one wins.
class HubModulesController extends Notifier<HubModulesState> {
  HubModulesStore? _store;
  Future<void> _pending = Future<void>.value();

  @override
  HubModulesState build() {
    final String? id = ref.watch(activeServerProvider.select((s) => s?.id));
    final Future<SharedPreferences> Function() prefs = ref.watch(
      appPreferencesStorageProvider,
    );
    if (id == null) {
      _store = null;
      return HubModulesState.defaults;
    }
    final HubModulesStore store = HubModulesStore(id, prefs);
    _store = store;
    store
        .read()
        .catchError((Object e) {
          logger.warn('Browse hub modules unreadable: $e');
          return HubModulesState.defaults;
        })
        .then((HubModulesState stored) {
          if (!ref.mounted || !identical(_store, store)) return;
          // A change made before the stored value arrived wins.
          if (!state.loaded) state = stored;
        });
    return const HubModulesState();
  }

  /// Replaces the list (the editor's reorder, add and remove).
  void setModules(List<HubModule> modules) {
    final Set<String> seen = <String>{};
    _set(
      HubModulesState(
        loaded: true,
        customized: true,
        modules: List<HubModule>.unmodifiable(<HubModule>[
          for (final HubModule m in modules)
            if (seen.add(m.key)) m,
        ]),
      ),
    );
  }

  /// Adds [m] at the end (nothing when it is already there).
  void add(HubModule m) {
    if (state.modules.contains(m)) return;
    setModules(<HubModule>[...state.modules, m]);
  }

  void remove(HubModule m) => setModules(<HubModule>[
    for (final HubModule x in state.modules)
      if (x != m) x,
  ]);

  /// Replaces [module]'s per-module settings with [next] (same identity;
  /// D83.14), keeping its place in the list.
  void replace(HubModule module, HubModule next) => setModules(<HubModule>[
    for (final HubModule x in state.modules) x == module ? next : x,
  ]);

  /// Moves the module at [from] so it ends up at index [to].
  void move(int from, int to) {
    final List<HubModule> list = <HubModule>[...state.modules];
    if (from < 0 || from >= list.length || from == to) return;
    final HubModule m = list.removeAt(from);
    final int at = to.clamp(0, list.length);
    list.insert(at, m);
    setModules(list);
  }

  /// Back to the Balanced default.
  void reset() => _set(HubModulesState.defaults);

  void _set(HubModulesState next) {
    state = next;
    final HubModulesStore? store = _store;
    if (store == null) return;
    _pending = _pending
        .then((_) => store.write(next))
        .catchError((Object e) => logger.warn('Browse hub not saved: $e'));
  }

  /// Completes when every write so far has finished (tests).
  Future<void> get flushed => _pending;
}

final NotifierProvider<HubModulesController, HubModulesState>
hubModulesProvider = NotifierProvider<HubModulesController, HubModulesState>(
  HubModulesController.new,
);
