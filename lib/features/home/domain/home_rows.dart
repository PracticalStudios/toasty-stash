/// Home front-page rows (P4.1, matrix B2): what the server's
/// `configuration.ui.frontPageContent` asks for, resolved into Browse
/// queries, plus the pure edits the row editor makes. Row JSON keeps the
/// Stash web UI's shape (`FrontPage/FrontPageConfig.tsx`, `core/config.ts`)
/// so the web UI and this app read each other's rows.
library;

import 'dart:convert';
import 'dart:math' as math;

import '../../browse/domain/filter_entity.dart';
import '../../browse/domain/front_page.dart';
import '../../browse/domain/json_utils.dart';
import '../../browse/domain/saved_filter.dart';
import '../../browse/domain/sort.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';

/// Cards read per row: the collapsed shelf's window (PERFORMANCE-BUDGETS
/// "Home row V=20").
const int homeRowWindow = 20;

/// Key of the rows inside `configuration.ui`.
const String frontPageContentKey = 'frontPageContent';

/// How a built-in row is titled.
enum HomeRowMessage { recentlyAdded, recentlyReleased, other }

/// One row of the Home page ready to list: its place in the stored
/// content, its title and the Browse query it shows. The same query opens
/// the row in Browse ("See more") and becomes the play queue.
class HomeRowSpec {
  HomeRowSpec({
    required this.index,
    required this.query,
    required this.message,
    this.name,
  });

  /// Position in `frontPageContent`.
  final int index;
  final BrowseQuery query;
  final HomeRowMessage message;

  /// Saved filter name, or a custom row's own title.
  final String? name;

  BrowseKind get kind => query.kind;

  /// Identity of the row's content (provider family key): kind, criteria,
  /// text and sort (a random sort's seed included).
  late final String key = '${query.kind.segment}|${jsonEncode(query.toJson())}';

  /// Identity of the chip's content for a remembered sort pick: kind, text,
  /// criteria (and base criteria), the saved filter's id and the row's
  /// stored sort key and direction (no random seed). Not part of it: the
  /// place in the row list (reordering rows in Customize keeps every pick)
  /// and the saved filter's name (renaming it keeps the pick); a row whose
  /// criteria or stored sort are edited is a new chip. Identical rows share
  /// one pick (by design).
  late final String contentKey = homeChipContentKey(query);

  @override
  bool operator ==(Object other) =>
      other is HomeRowSpec && other.key == key && other.index == index;

  @override
  int get hashCode => Object.hash(key, index);
}

/// The stored rows of [ui], or the web UI's default rows when the server
/// has none yet (`generateDefaultFrontPageContent`). Shown, not written:
/// the default is only saved when the user saves the editor.
List<Map<String, dynamic>> frontPageContentOf(Map<String, dynamic> ui) {
  final Object? content = getCaseInsensitive(ui, frontPageContentKey);
  if (content is! List) return defaultFrontPageContent();
  return <Map<String, dynamic>>[
    for (final Object? e in content)
      if (e is Map) deepCopyMap(e) else <String, dynamic>{},
  ];
}

/// [ui] with its rows replaced by [content] (the web UI's
/// `{...configuration.ui, frontPageContent: content}`). Other letter-case
/// spellings of the key are dropped so only one copy remains.
Map<String, dynamic> uiWithFrontPageContent(
  Map<String, dynamic> ui,
  List<Map<String, dynamic>> content,
) {
  final Map<String, dynamic> out = deepCopyMap(ui)
    ..removeWhere(
      (String k, _) => k.toLowerCase() == frontPageContentKey.toLowerCase(),
    );
  out[frontPageContentKey] = <Map<String, dynamic>>[
    for (final Map<String, dynamic> r in content) deepCopyMap(r),
  ];
  return out;
}

/// Rows of [content] that can be listed, in order. Unknown row types,
/// rows naming a missing saved filter and saved filters of an unknown
/// kind are left out (the web UI shows nothing for them either). A random
/// sort gets its seed here, once, so the shelf and its play queue list the
/// same order.
List<HomeRowSpec> resolveHomeRows(
  List<Map<String, dynamic>> content,
  List<SavedFilter> savedFilters, {
  int Function(int limit)? nextSeed,
}) {
  final int Function(int) seed = nextSeed ?? math.Random().nextInt;
  final Map<String, SavedFilter> byId = <String, SavedFilter>{
    for (final SavedFilter f in savedFilters)
      if (f.id != null) f.id!: f,
  };
  final List<FrontPageRow> rows = FrontPageParser.parse(content);
  final List<HomeRowSpec> out = <HomeRowSpec>[];
  for (int i = 0; i < rows.length; i++) {
    switch (rows[i]) {
      case CustomFilterRow(
        :final FilterEntity entity,
        :final SortSpec sort,
        :final String messageId,
        :final Map<String, dynamic> raw,
      ):
        final BrowseKind? kind = BrowseKind.fromEntity(entity);
        if (kind == null) continue;
        out.add(
          HomeRowSpec(
            index: i,
            query: BrowseQuery(
              kind: kind,
              sort: sort.freshForEntry().withResolvedRandom(seed),
            ),
            message: homeRowMessageOf(messageId),
            name: _customTitle(raw),
          ),
        );
      case SavedFilterRow(:final String savedFilterId):
        final SavedFilter? f = byId[savedFilterId];
        final BrowseKind? kind = f == null
            ? null
            : BrowseKind.fromModeWire(f.modeWire);
        if (f == null || kind == null) continue;
        final BrowseQuery q = BrowseQuery.fromSaved(kind, f);
        out.add(
          HomeRowSpec(
            index: i,
            query: q.copyWith(
              sort: q.sort.freshForEntry().withResolvedRandom(seed),
            ),
            message: HomeRowMessage.other,
            name: f.name,
          ),
        );
      case UnsupportedFrontPageRow() || InvalidFrontPageRow():
        continue;
    }
  }
  return out;
}

/// How a built-in row with web UI message id [messageId] is titled.
HomeRowMessage homeRowMessageOf(String messageId) => switch (messageId) {
  'recently_added_objects' => HomeRowMessage.recentlyAdded,
  'recently_released_objects' => HomeRowMessage.recentlyReleased,
  _ => HomeRowMessage.other,
};

/// A custom row's own title (`title`), else its `message.values.objects`.
String? _customTitle(Map<String, dynamic> raw) {
  final Object? title = raw['title'];
  if (title is String && title.trim().isNotEmpty) return title;
  final Object? msg = raw['message'];
  final Object? values = msg is Map ? msg['values'] : null;
  final Object? objects = values is Map ? values['objects'] : null;
  return objects is String ? objects : null;
}

/// Saved-filter id as the web UI stores it (a number when it is one).
Object savedFilterIdValue(String id) => int.tryParse(id) ?? id;

/// A row showing saved filter [id].
Map<String, dynamic> savedFilterRowJson(String id) => <String, dynamic>{
  '__typename': 'SavedFilter',
  'savedFilterId': savedFilterIdValue(id),
};

/// The web UI's "objects" word for [kind] (stored data the web UI shows;
/// the app shows its own localized words).
String _objectsWord(BrowseKind kind) => switch (kind) {
  BrowseKind.scene => 'Scenes',
  BrowseKind.gallery => 'Galleries',
  BrowseKind.image => 'Images',
  BrowseKind.performer => 'Performers',
  BrowseKind.studio => 'Studios',
  BrowseKind.tag => 'Tags',
  BrowseKind.group => 'Groups',
  BrowseKind.marker => 'Markers',
};

/// A built-in row (`recentlyAdded` / `recentlyReleased` in `config.ts`).
Map<String, dynamic> premadeRowJson(BrowseKind kind, HomeRowMessage message) {
  final bool added = message == HomeRowMessage.recentlyAdded;
  return <String, dynamic>{
    '__typename': 'CustomFilter',
    'message': <String, dynamic>{
      'id': added ? 'recently_added_objects' : 'recently_released_objects',
      'values': <String, dynamic>{'objects': _objectsWord(kind)},
    },
    'mode': kind.mode.wire,
    'sortBy': added ? 'created_at' : 'date',
    'direction': SortDirection.desc.wire,
  };
}

/// One built-in row the editor offers.
typedef PremadeRow = ({BrowseKind kind, HomeRowMessage message});

/// The web UI's premade rows, in its order
/// (`generatePremadeFrontPageContent`).
const List<PremadeRow> premadeRows = <PremadeRow>[
  (kind: BrowseKind.scene, message: HomeRowMessage.recentlyReleased),
  (kind: BrowseKind.scene, message: HomeRowMessage.recentlyAdded),
  (kind: BrowseKind.gallery, message: HomeRowMessage.recentlyReleased),
  (kind: BrowseKind.gallery, message: HomeRowMessage.recentlyAdded),
  (kind: BrowseKind.image, message: HomeRowMessage.recentlyAdded),
  (kind: BrowseKind.group, message: HomeRowMessage.recentlyReleased),
  (kind: BrowseKind.group, message: HomeRowMessage.recentlyAdded),
  (kind: BrowseKind.studio, message: HomeRowMessage.recentlyAdded),
  (kind: BrowseKind.performer, message: HomeRowMessage.recentlyAdded),
  (kind: BrowseKind.marker, message: HomeRowMessage.recentlyAdded),
];

/// The web UI's rows for a server that has none
/// (`generateDefaultFrontPageContent`).
List<Map<String, dynamic>> defaultFrontPageContent() => <Map<String, dynamic>>[
  premadeRowJson(BrowseKind.scene, HomeRowMessage.recentlyReleased),
  premadeRowJson(BrowseKind.studio, HomeRowMessage.recentlyAdded),
  premadeRowJson(BrowseKind.group, HomeRowMessage.recentlyReleased),
  premadeRowJson(BrowseKind.performer, HomeRowMessage.recentlyAdded),
  premadeRowJson(BrowseKind.gallery, HomeRowMessage.recentlyReleased),
];

/// Saved-filter id of a stored row, or null for other row types.
String? savedFilterIdOfRow(Map<String, dynamic> row) {
  if (row['__typename']?.toString().toLowerCase() != 'savedfilter') {
    return null;
  }
  return getCaseInsensitive(row, 'savedFilterId')?.toString();
}

/// Rows the editor starts from: [content] without rows naming a saved
/// filter that no longer exists (the web editor drops them the same way).
List<Map<String, dynamic>> editableContent(
  List<Map<String, dynamic>> content,
  List<SavedFilter> savedFilters,
) {
  final Set<String> ids = <String>{
    for (final SavedFilter f in savedFilters)
      if (f.id != null) f.id!,
  };
  return <Map<String, dynamic>>[
    for (final Map<String, dynamic> r in content)
      if (savedFilterIdOfRow(r) == null || ids.contains(savedFilterIdOfRow(r)))
        r,
  ];
}

/// [content] with the row at [from] moved so it ends up at index [to].
List<Map<String, dynamic>> moveRow(
  List<Map<String, dynamic>> content,
  int from,
  int to,
) {
  final List<Map<String, dynamic>> out = List<Map<String, dynamic>>.of(content);
  if (from < 0 || from >= out.length) return out;
  final Map<String, dynamic> row = out.removeAt(from);
  out.insert(to.clamp(0, out.length), row);
  return out;
}

/// Whether two row lists are the same (order and content).
bool sameContent(List<Map<String, dynamic>> a, List<Map<String, dynamic>> b) =>
    jsonEncode(a) == jsonEncode(b);

/// The content key of a chip showing [query] ([HomeRowSpec.contentKey]).
String homeChipContentKey(BrowseQuery query) {
  final Map<String, Object?> json = query.toJson()
    ..remove('sfName')
    ..remove('sortMem');
  json['sort'] = query.sort.key;
  return '${query.kind.segment}|${jsonEncode(json)}';
}
