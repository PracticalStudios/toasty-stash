/// Search's state and sizes (P4.2, D82.11, D87). The controller that fills
/// it is [GlobalSearchController] (`search_controller.dart`).
library;

import '../../../core/result.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../domain/search_rank.dart';

/// Pause after the last keystroke that used to start a full search.
/// Typing no longer runs one (D92 Q1 A): a full search starts only on the
/// keyboard's Search key, the "Search …" row, a recent search or a
/// suggestion. Kept for callers that still name the old pause.
const Duration searchDebounce = Duration(milliseconds: 600);

/// After Search, the results page appears all at once (D92 Q3 A): when
/// every read that decides its shape has answered, or after this long,
/// whichever comes first. What has not arrived by then fills its reserved
/// place afterwards.
const Duration searchRevealAfter = Duration(milliseconds: 1200);

/// Cross-fade from the skeleton to the revealed page (the mock's
/// 160–200 ms fade).
const Duration searchRevealFade = Duration(milliseconds: 200);

/// A suggestion list with nothing to show waits this long before its
/// spinner appears (D92 fixes: "a spinner shows only when nothing is on
/// screen after 300 ms").
const Duration searchSpinnerAfter = Duration(milliseconds: 300);

/// Pause after the last keystroke before the light name suggestions run.
/// Long enough to coalesce normal typing into one lookup for the final
/// text (D88.8, review r1 #1: at 180 ms per key the old 120 ms fired a
/// round for every key, and all but the last were wasted); still short
/// enough to feel instant (D82.11).
const Duration searchSuggestionDebounce = Duration(milliseconds: 250);

/// A full search with nothing back after this long says so, once, with
/// Retry (D87.6; D57.7–8 allows it for an action the user started).
const Duration searchStallAfter = Duration(seconds: 4);

/// Items read per kind for "All" (and for "Scenes with X").
const int searchGroupSize = 8;

/// Names read per suggestion kind (few).
const int searchSuggestionSize = 4;

/// Most suggestion names kept across every kind.
const int searchSuggestionLimit = 12;

/// Matching recent searches shown first while typing (S7).
const int searchHistorySuggestions = 3;

/// Kinds in chip order (D87.1): All, then these.
const List<BrowseKind> searchKinds = <BrowseKind>[
  BrowseKind.scene,
  BrowseKind.performer,
  BrowseKind.studio,
  BrowseKind.tag,
  BrowseKind.gallery,
  BrowseKind.image,
  BrowseKind.group,
  BrowseKind.marker,
];

/// Kinds the full search reads right away. Images and markers are left out
/// ([searchDeferredKinds]): a text scan over them is the most expensive
/// read on the server (D88.13), so they load only when their chip is
/// opened (D88.8, review r1 #1).
const List<BrowseKind> searchFirstKinds = <BrowseKind>[
  BrowseKind.scene,
  BrowseKind.performer,
  BrowseKind.studio,
  BrowseKind.tag,
  BrowseKind.gallery,
  BrowseKind.group,
];

/// Kinds read only when their chip is opened (D88.8): their text search
/// and count are full-library scans at 1 PB.
const List<BrowseKind> searchDeferredKinds = <BrowseKind>[
  BrowseKind.image,
  BrowseKind.marker,
];

/// Kinds the instant suggestions draw names from: people, tags and studios
/// (D92 Q2 C). Scene titles come from the device's own history of opened
/// scenes ([recentScenesProvider]); there is no live title scan, which at
/// ~1M scenes takes seconds.
const List<BrowseKind> searchSuggestionKinds = <BrowseKind>[
  BrowseKind.performer,
  BrowseKind.tag,
  BrowseKind.studio,
];

/// What a kind's chip slot holds after the reveal.
enum ChipSlot { count, pending, hole }

/// One row of the instant suggestions: an item and the small list it came
/// from (a scene opened from here plays with that list as its queue).
class SearchSuggestion {
  const SearchSuggestion({
    required this.item,
    required this.query,
    required this.index,
    required this.total,
  });

  final BrowseItem item;
  final BrowseQuery query;
  final int index;
  final int total;

  BrowseKind get kind => item.kind;
  String get id => item.id;
  String get title => item.title;
}

/// The top result (D87.2): a performer, studio, tag or group whose name
/// matched, and its scenes read by id (null while they load).
class SearchTop {
  const SearchTop({required this.item, this.scenes});

  final BrowseItem item;
  final Result<BrowsePage>? scenes;

  BrowseQuery get scenesQuery => searchScenesWith(item);

  BrowsePage? get page => scenes?.valueOrNull;
}

class GlobalSearchState {
  const GlobalSearchState({
    this.text = '',
    this.query = '',
    this.groups = const <BrowseKind, Result<BrowsePage>?>{},
    this.suggestions = const <SearchSuggestion>[],
    this.suggestionsFor = '',
    this.top,
    this.topDecided = false,
    this.scope,
    this.scopeTop = false,
    this.stalled = false,
    this.closest = const <SearchSuggestion>[],
    this.revealed = false,
    this.topLate = false,
    this.latePending = const <BrowseKind>{},
  });

  /// What is in the field.
  final String text;

  /// The text the results are for (trimmed); empty = no search.
  final String query;

  /// Per kind: null while it loads, then its first page or failure.
  final Map<BrowseKind, Result<BrowsePage>?> groups;

  /// Matching items for [suggestionsFor].
  final List<SearchSuggestion> suggestions;

  /// The trimmed text [suggestions] are for; empty = nothing ready yet.
  final String suggestionsFor;

  /// The top result, once one matched.
  final SearchTop? top;

  /// Every name kind answered, so [top] is final for this query.
  final bool topDecided;

  /// The kind chip picked; null = "All".
  final BrowseKind? scope;

  /// [scope] is the top result's own scenes ("Scenes with X").
  final bool scopeTop;

  /// The search has waited [searchStallAfter] with nothing back.
  final bool stalled;

  /// No results: the closest names (a shorter lookup, S9).
  final List<SearchSuggestion> closest;

  /// The results page was revealed (D92 Q3 A): until then it is a skeleton
  /// in its final shape.
  final bool revealed;

  /// The reveal came before the top result was decided (the 1.2 s cap
  /// hit first): the top slot stays a skeleton and the names band goes to
  /// the end of the page, so nothing shown moves when they arrive.
  final bool topLate;

  /// The kinds still loading at the reveal (Scenes above all: the union
  /// read starts only after the names answer, and at 1M scenes the scan
  /// takes seconds). Each keeps a reserved chip slot and, for Scenes and
  /// Galleries, a section placeholder in its final place, so its answer
  /// fills the slot instead of inserting content (D92 Q3 A).
  final Set<BrowseKind> latePending;

  bool get active => query.isNotEmpty;

  bool get loading => groups.values.any((Result<BrowsePage>? r) => r == null);

  /// The full results are for exactly what is in the field now.
  bool get resultsForText => active && query == text.trim();

  /// The suggestion list is ready for exactly what is in the field now.
  bool get suggestionsReady =>
      suggestionsFor.isNotEmpty && suggestionsFor == text.trim();

  /// Kind [k]'s first page, when it arrived.
  BrowsePage? pageOf(BrowseKind k) => groups[k]?.valueOrNull;

  /// Kind [k]'s total, when known.
  int? countOf(BrowseKind k) => pageOf(k)?.count;

  /// Every read that decides the page's shape has answered: all first
  /// kinds, the top result and its scenes (the Scenes union read).
  bool get settled =>
      active && !loading && topDecided && (top == null || top!.scenes != null);

  /// The chip row after the reveal, slot by slot (D92 Q3 A + Q4 A): each
  /// [chipKinds] kind with its count, and, in its sorted place, every kind
  /// that was still loading at the reveal: a [ChipSlot.pending] skeleton
  /// while it loads, its counted chip when it has results, and a
  /// [ChipSlot.hole] (an empty slot the row keeps, or drops when it lies
  /// beyond the visible row) when it turned out empty.
  List<(BrowseKind, ChipSlot)> get chipSlots => <(BrowseKind, ChipSlot)>[
    for (final BrowseKind k in searchKinds)
      if (searchDeferredKinds.contains(k))
        (k, ChipSlot.count)
      else if (latePending.contains(k) && groups[k] == null)
        (k, ChipSlot.pending)
      else if (chipKinds.contains(k))
        (k, ChipSlot.count)
      else if (latePending.contains(k))
        (k, ChipSlot.hole),
  ];

  /// Kind chips the row shows once results are revealed (D92 Q4 A): kinds
  /// with results, in [searchKinds] order, then the deferred kinds (Images,
  /// Markers) whose count is only known when opened. A kind whose read
  /// failed stays (it is not "no results"); the picked kind stays too.
  List<BrowseKind> get chipKinds => <BrowseKind>[
    for (final BrowseKind k in searchKinds)
      if (!searchDeferredKinds.contains(k) &&
          (groups[k] is Err<BrowsePage> ||
              (countOf(k) ?? 0) > 0 ||
              (pageOf(k)?.items.length ?? 0) > 0 ||
              scope == k))
        k,
    for (final BrowseKind k in searchDeferredKinds) k,
  ];

  /// Kinds with at least one result, in [searchKinds] order.
  List<BrowseKind> get found => <BrowseKind>[
    for (final BrowseKind k in searchKinds)
      if ((pageOf(k)?.items.length ?? 0) > 0) k,
  ];

  /// Kinds whose read failed.
  List<BrowseKind> get failed => <BrowseKind>[
    for (final BrowseKind k in searchKinds)
      if (groups[k] is Err<BrowsePage>) k,
  ];

  /// Something to show: a kind with results, or the top result.
  bool get anyFound => found.isNotEmpty || top != null;

  /// The list kind [k]'s chip opens for the current results.
  BrowseQuery queryFor(BrowseKind k) =>
      searchQueryFor(k, query, top: top?.item);

  /// The list the picked chip shows: the top result's own scenes when
  /// [scopeTop], else [queryFor] [scope].
  BrowseQuery? get scopeQuery {
    final BrowseKind? k = scope;
    if (k == null) return null;
    final SearchTop? t = top;
    return scopeTop && t != null ? t.scenesQuery : queryFor(k);
  }

  GlobalSearchState copyWith({
    String? text,
    String? query,
    Map<BrowseKind, Result<BrowsePage>?>? groups,
    List<SearchSuggestion>? suggestions,
    String? suggestionsFor,
    SearchTop? top,
    bool clearTop = false,
    bool? topDecided,
    BrowseKind? scope,
    bool clearScope = false,
    bool? scopeTop,
    bool? stalled,
    List<SearchSuggestion>? closest,
    bool? revealed,
    bool? topLate,
    Set<BrowseKind>? latePending,
  }) => GlobalSearchState(
    text: text ?? this.text,
    query: query ?? this.query,
    groups: groups ?? this.groups,
    suggestions: suggestions ?? this.suggestions,
    suggestionsFor: suggestionsFor ?? this.suggestionsFor,
    top: clearTop ? null : (top ?? this.top),
    topDecided: topDecided ?? this.topDecided,
    scope: clearScope ? null : (scope ?? this.scope),
    scopeTop: scopeTop ?? (clearScope ? false : this.scopeTop),
    stalled: stalled ?? this.stalled,
    closest: closest ?? this.closest,
    revealed: revealed ?? this.revealed,
    topLate: topLate ?? this.topLate,
    latePending: latePending ?? this.latePending,
  );
}
