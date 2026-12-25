import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/shell/auto_hide_bars.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../edit/ui/edit_entry.dart';
import '../../search/search_routes.dart';
import '../domain/object_filter.dart';
import '../domain/sort.dart';
import '../model/browse_kind.dart';
import '../state/browse_controller.dart';
import '../state/library_counts.dart';
import '../state/browse_selection.dart';
import '../state/server_support.dart';
import 'browse_search_suggestions.dart';
import 'browse_sheet.dart';
import 'browse_sheets.dart';
import 'browse_strings.dart';

part 'browse_toolbar_parts.dart';

/// A header control shown inline when its row has room and otherwise
/// listed under "More" (O-F15), such as "Play all". Inline it is keyed
/// `browse-<id>`, in the menu `browse-menu-<id>`.
class BrowseHeaderAction {
  const BrowseHeaderAction({
    required this.id,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected,
    this.selectedIcon,
    this.glyphSize,
    this.loading = false,
  });

  /// The inline button's icon size when not the button's own.
  final double? glyphSize;

  /// The inline button shows a spinner and takes no taps.
  final bool loading;

  final String id;
  final IconData icon;
  final String label;

  /// Null disables it.
  final VoidCallback? onPressed;

  /// Toggle state; null when the action is not a toggle.
  final bool? selected;
  final IconData? selectedIcon;
}

/// How the Browse header fits its width (D80.2, variant C2).
///
/// One row (tablets, wide windows) when the back button, the kind picker
/// with its name and count whole, search and every control fit: steps,
/// taken in order until they do, move the [BrowseHeaderAction]s into
/// "More", collapse the View & sort pill's label to its icon and close the
/// gaps between the 48 dp targets. When even that does not fit (phones, or
/// a tablet at large text) the header is two rows: row 1 is back and the
/// kind picker (its name never shortened), row 2 a slim row of 48 dp icon
/// buttons — search, View & sort (D140 Q1 B: sort, direction and view in
/// one sheet), filter, More — that slides away while the grid scrolls
/// down. If row 2 is short of
/// room the actions, then Reshuffle, go into "More", and last search moves
/// to the end of row 1. Nothing ever scrolls sideways.
@immutable
class BrowseHeaderPlan {
  const BrowseHeaderPlan({
    required this.actionsInline,
    required this.sortLabel,
    required this.gap,
    this.twoRows = false,
    this.reshuffleInline = true,
    this.searchInControls = true,
    this.stackPicker = false,
    this.trimEnd = false,
  });

  /// One row: the count goes under the name ([keepActions]).
  final bool stackPicker;

  /// One row: the picker's and the row's 4 dp of end padding go.
  final bool trimEnd;

  final bool actionsInline;
  final bool sortLabel;
  final double gap;

  /// Row 1 (back, kind picker) over row 2 (the controls).
  final bool twoRows;

  /// Reshuffle (random sort) sits beside View & sort; false: in "More".
  final bool reshuffleInline;

  /// Two rows: search leads row 2; false: it ends row 1.
  final bool searchInControls;

  /// Width of each icon-only control (the 48 dp touch target).
  static const double target = StashTokens.minTouchTarget;

  /// View & sort, filter and More: the controls every layout shows
  /// (D80.2; D140 Q1 B folded sort, direction and view into View & sort,
  /// so Tags, which have no view, show as many; Q2 A dropped the
  /// saved-filters button).
  static const int fixedControls = 3;

  /// A phone header whose [actions] never go into "More" (D264 A). One row
  /// while it fits, giving up in turn: the gaps; the count beside the name
  /// (it goes under it); the 4 dp of end padding; then Reshuffle (into
  /// "More"). Else two rows with the actions in row 2. [width] is the
  /// header's room inside the safe area, [picker] the picker's width with
  /// the count beside the name, [stackedPicker] with it under the name.
  static BrowseHeaderPlan keepActions({
    required double width,
    required double lead,
    required double picker,
    required double stackedPicker,
    required int actions,
    bool reshuffle = false,
  }) {
    final int base = fixedControls + 1 + actions; // + search
    const double g = BrowseHeaderBar.controlGap;
    for (final bool shuffleIn
        in reshuffle ? <bool>[true, false] : <bool>[false]) {
      final int icons = base + (shuffleIn ? 1 : 0);
      for (final (bool stack, double gap, bool trim)
          in <(bool, double, bool)>[
            (false, g, false),
            (false, 0, false),
            (true, g, false),
            (true, 0, false),
            (true, 0, true),
          ]) {
        final double need =
            lead +
            (stack ? stackedPicker - (trim ? 4 : 0) : picker) +
            icons * (target + gap);
        final double room =
            width -
            BrowseHeaderBar.rowPadding.horizontal -
            (trim ? 0 : BrowseHeaderBar.endPadding);
        if (need <= room) {
          return BrowseHeaderPlan(
            actionsInline: true,
            sortLabel: false,
            gap: gap,
            reshuffleInline: shuffleIn || !reshuffle,
            stackPicker: stack,
            trimEnd: trim,
          );
        }
      }
    }
    final double room = width - BrowseHeaderBar.controlsPadding.horizontal;
    return BrowseHeaderPlan(
      twoRows: true,
      actionsInline: true,
      sortLabel: false,
      gap: 0,
      reshuffleInline: !reshuffle || (base + 1) * target <= room,
      searchInControls: base * target <= room,
    );
  }

  /// The plan for a header [width] wide (its one row's room). [lead] is
  /// the back button (0 when absent), [search] the search control, [picker]
  /// the kind picker's natural width (name and count whole), [sortPill]
  /// the labeled View & sort pill's, [actions] how many
  /// [BrowseHeaderAction]s there are, [reshuffle] whether the random sort's
  /// Reshuffle button sits beside View & sort. [controlsWidth] is row 2's
  /// room (defaults to [width]); [fixed] is how many controls are really
  /// drawn (defaults to [fixedControls]).
  static BrowseHeaderPlan fit({
    required double width,
    required double lead,
    required double search,
    required double picker,
    required double sortPill,
    required int actions,
    double? controlsWidth,
    bool reshuffle = false,
    int fixed = fixedControls,
  }) {
    final int extra = reshuffle ? 1 : 0;
    double need(bool inline, bool label, double gap) {
      final int icons = fixed - 1 + extra + (inline ? actions : 0);
      // A gap before search, sort and each icon.
      return lead +
          picker +
          search +
          (label ? sortPill : target) +
          icons * target +
          (icons + 2) * gap;
    }

    const double g = BrowseHeaderBar.controlGap;
    for (final (bool inline, bool label, double gap) in <(bool, bool, double)>[
      (true, true, g),
      (false, true, g),
      (false, false, g),
      (false, false, 0),
    ]) {
      if (need(inline, label, gap) <= width) {
        return BrowseHeaderPlan(
          actionsInline: inline || actions == 0,
          sortLabel: label,
          gap: gap,
        );
      }
    }
    // Two rows: row 2 holds icon buttons only, target to target.
    final double room = controlsWidth ?? width;
    final int base = fixed + 1; // + search
    final bool allIn = (base + extra + actions) * target <= room;
    final bool reshuffleIn = !reshuffle || (base + 1) * target <= room;
    return BrowseHeaderPlan(
      twoRows: true,
      actionsInline: actions == 0 || allIn,
      sortLabel: false,
      gap: 0,
      reshuffleInline: reshuffleIn,
      searchInControls: base * target <= room,
    );
  }
}

/// Size of [text] in [style] as a one-line [Text] in [context] would lay
/// it out (text scale included), rounded up.
Size _textSize(BuildContext context, String text, TextStyle? style) {
  final TextPainter tp = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final Size size = Size(tp.width.ceilToDouble(), tp.height.ceilToDouble());
  tp.dispose();
  return size;
}

double _textWidth(BuildContext context, String text, TextStyle? style) =>
    _textSize(context, text, style).width;

/// The Browse list header (D80.2, variant C2; [BrowseHeaderPlan] decides
/// the layout from the room it has):
///
/// * one row when everything fits (tablets, wide windows): back (only when
///   the page can go back), the kind picker ("Scenes · 60", opens the list
///   of kinds), then search, View & sort (a pill reading "Date ↓"; D140
///   Q1 B), Reshuffle while the sort is Random, filter (with the
///   active-criteria badge) and "More";
/// * two rows otherwise (phones, large text): row 1 is back and the kind
///   picker, its name never shortened; row 2 ([controlsKey]) a slim row of
///   48 dp icon buttons that slides away while the grid scrolls down and
///   comes back on scroll up, with the shell's auto-hiding bottom bar
///   (D36.1: same threshold, follow and settle; reduced motion jumps). It
///   is shown at the top of the list, while a sheet or menu is up, while
///   search is open and while [pinControls] holds it.
///
/// "More" keeps select, new item, folders, refresh and the controls that
/// had no room ("Search everything" is the search suggestions' last row,
/// D140 Q3 B). Saved filters have no header button
/// (D140 Q2 A): they open from the Filter window's "Saved filters" chip,
/// the Browse home page's chip row, and the applied one shows (and is
/// removed) as a chip under the header.
///
/// With a [body] the header lays out the page: the header, then [body]
/// under it; row 2 floats over the top of [body], which is given the room
/// to leave for it (`topInset`) so nothing is covered at rest. While
/// [selectionBar] is set it takes the header's place (C10).
///
/// Narrow rows open search in place of the controls (the close button
/// brings them back); wide one-row headers ([inlineSearch]) keep the field
/// inline. Typing runs nothing but small name suggestions of this list's
/// kind under the field; Enter or a suggestion filters the list, keeping
/// its criteria and sort (D102.5 A; [BrowseSearchSuggestions]). The
/// panel's last row searches the whole library for the typed words (D140
/// Q3 B).
class BrowseHeaderBar extends ConsumerStatefulWidget {
  const BrowseHeaderBar({
    super.key,
    required this.list,
    required this.inlineSearch,
    required this.onFilter,
    required this.filterSelected,
    required this.onKind,
    this.showBack = false,
    this.actions = const <BrowseHeaderAction>[],
    this.onFolders,
    this.body,
    this.selectionBar,
    this.pinControls = false,
  });

  final BrowseListId list;

  /// Opens the folders sidebar (C8); null when the kind or the server has
  /// none. It lives in "More", never as a header button (O-F15).
  final VoidCallback? onFolders;

  /// Wide layouts show the search field inline; narrow ones open it in
  /// place of the controls.
  final bool inlineSearch;

  /// Opens the filter sheet (phones) or toggles the sidebar (tablets).
  final VoidCallback onFilter;

  /// Tablet sidebar open (the filter button shows as toggled).
  final bool? filterSelected;

  /// A kind was picked in the kind menu.
  final ValueChanged<BrowseKind> onKind;

  /// Shows the back button (the page sits above another one).
  final bool showBack;

  /// Controls after the others when they fit, else items in "More".
  final List<BrowseHeaderAction> actions;

  /// The page under the header, given the room row 2 takes over its top.
  final Widget Function(BuildContext context, double topInset)? body;

  /// Shown instead of the header (selection mode, C10).
  final Widget? selectionBar;

  /// Keeps row 2 shown (a panel opened from it is up).
  final bool pinControls;

  /// Key of the header's first row (tests measure it).
  static const Key rowKey = ValueKey<String>('browse-header');

  /// Key of row 2, the controls row of the two-row header.
  static const Key controlsKey = ValueKey<String>('browse-header-controls');

  /// Height of row 2 (its 48 dp targets; the icon buttons draw 40 dp).
  static const double controlsHeight = StashTokens.minTouchTarget;

  /// Visual height of every control in the row (icon buttons and pills
  /// alike), centered in a 48 dp target.
  static const double controlHeight = StashTokens.buttonHeight;

  /// Gap between controls (prototype `.gt-controls` gap 6) while the row
  /// has room.
  static const double controlGap = 6;

  /// Width of the inline search field.
  static const double searchFieldWidth = 240;

  /// Row padding (prototype `.gt-row` 6/8, less the 48 dp targets' own
  /// room above and below).
  static const EdgeInsetsDirectional rowPadding =
      EdgeInsetsDirectional.fromSTEB(4, 2, 0, 2);

  /// Row 2's side padding: the first target lines up with the back
  /// button; the last one's own 4 dp of room ends the row, so a 390 dp
  /// phone fits eight targets (Random sort's Reshuffle included).
  static const EdgeInsetsDirectional controlsPadding =
      EdgeInsetsDirectional.only(start: 4);

  /// Space after the last control (its 48 dp target adds 4 more).
  static const double endPadding = 4;

  @override
  ConsumerState<BrowseHeaderBar> createState() => _BrowseHeaderBarState();
}

class _BrowseHeaderBarState extends ConsumerState<BrowseHeaderBar> {
  late final TextEditingController _search;
  final FocusNode _searchFocus = FocusNode();
  bool _searchOpen = false;

  /// The search field sits inline in the one row now (wide headers).
  bool _inlineNow = false;

  BrowseController get _ctl =>
      ref.read(browseListProvider(widget.list).notifier);

  // The count the picker last showed, and the text and criteria it was for.
  String? _heldText;
  String? _heldQ;
  ObjectFilter? _heldFilter;

  /// A sort or direction change reloads the list and clears its count for
  /// a moment. The picker's width follows the count, and the header's
  /// layout follows the picker's width, so the controls (View & sort
  /// among them) jumped, on a phone even to the other row, under the menu
  /// that was open on them; the menu stayed where it was opened (D177).
  /// The words and the criteria are the same until the answer comes, so is
  /// the count: it is held through the load. Anything else that reloads
  /// (new text, new criteria) shows no count until it arrives, as before.
  _KindPickerText _heldCount(BrowseListState s, _KindPickerText now) {
    final String? shown = now.count;
    if (shown != null) {
      _heldText = shown;
      _heldQ = s.query.q;
      _heldFilter = s.query.filter;
      return now;
    }
    // A failed reload drops the held count: Retry's load must not show the
    // count of a list that no longer is (D177 review P3-4).
    if (s.phase == BrowsePhase.error || s.failure != null) _heldText = null;
    if (s.phase == BrowsePhase.loading &&
        _heldText != null &&
        _heldQ == s.query.q &&
        identical(_heldFilter, s.query.filter)) {
      return _KindPickerText(now.title, _heldText);
    }
    return now;
  }

  @override
  void initState() {
    super.initState();
    final String q = ref.read(browseListProvider(widget.list)).query.q;
    _search = TextEditingController(text: q);
    _searchOpen = q.isNotEmpty;
  }

  @override
  void didUpdateWidget(BrowseHeaderBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.list != widget.list) _syncFromState();
  }

  void _syncFromState() {
    final String q = ref.read(browseListProvider(widget.list)).query.q;
    if (_search.text != q) _search.text = q;
    _searchOpen = q.isNotEmpty;
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _searchOpen = true);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _searchFocus.requestFocus(),
    );
  }

  void _closeSearch() {
    _search.clear();
    _ctl.setSearch('', immediate: true);
    if (!_inlineNow) setState(() => _searchOpen = false);
  }

  /// Filters the list with [text] now: the keyboard's Search action, the
  /// suggestions panel's first row or one of its names. One list query;
  /// the list's criteria and sort stay (D102.5 A). Nothing runs while
  /// typing itself — only the panel's small name reads (D92 Q1 A).
  void _applySearch(String text) {
    final String q = text.trim();
    if (_search.text != q) {
      _search.value = TextEditingValue(
        text: q,
        selection: TextSelection.collapsed(offset: q.length),
      );
    }
    _ctl.setSearch(q, immediate: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final BrowseListId list = widget.list;
    final BrowseKind kind = list.kind;
    final BrowseListState s = ref.watch(browseListProvider(list));
    // Keep the field in step when the query text changes elsewhere (chip
    // removed, saved filter applied, clear all). OC106: never close the
    // field or drop the keyboard here. An external clear may empty the
    // text, but the row stays open; if the field still has focus the
    // keyboard stays up (the text is only rewritten when the two differ,
    // so the user's own backspace to empty never reaches this branch).
    // Close is the user's call alone: the row's X, system Back, or the
    // keyboard's Search action (which just hides the keyboard).
    ref.listen<String>(
      browseListProvider(list).select((BrowseListState s) => s.query.q),
      (String? prev, String next) {
        if (_search.text != next) setState(() => _search.text = next);
      },
    );
    final int criteria = s.query.criteria.length;
    final SortSpec sort = s.query.sort;
    final bool descending = sort.direction == SortDirection.desc;
    // After an "invalid sort" fallback the list is sorted by the key the
    // server was sent instead (D31), so that is what the pill names.
    final String? sortKey = ref
        .watch(serverBrowseSupportProvider)
        .sortInEffect(kind.entity, sort.key);
    final String sortLabel = sortKey == null
        ? l.browseSortServerDefault
        : BrowseStrings.sortLabel(l, kind, sortKey);
    final bool randomSort = sortKey != null && sortKey.startsWith('random');
    // View & sort (D140 Q1 B): the "tune" symbol; on a wide row a pill
    // naming the sort and its direction (an arrow icon; Random has none).
    final String viewSortLabel = sortLabel;
    final bool? viewSortDescending = randomSort ? null : descending;
    final String viewSortSemantic = randomSort
        ? l.browseViewSortButtonRandom(sortLabel)
        : l.browseViewSortButton(
            sortLabel,
            descending ? l.browseDirectionDesc : l.browseDirectionAsc,
          );
    final _KindPickerText pickerText = _heldCount(
      s,
      _KindPickerText.of(ref, l, list),
    );
    const double t = BrowseHeaderPlan.target;

    Widget searchField() => TextField(
      key: const ValueKey<String>('browse-search'),
      controller: _search,
      focusNode: _searchFocus,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        isDense: true,
        hintText: l.browseSearchHint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _search.text.isEmpty && _inlineNow
            ? null
            : IconButton(
                key: const ValueKey<String>('browse-search-close'),
                tooltip: l.browseSearchClear,
                icon: const Icon(Icons.close_rounded),
                onPressed: _closeSearch,
              ),
      ),
      // Typing only feeds the suggestions panel; the list query runs on
      // Enter or a suggestion (D102.5 A, like Home's search). A wide
      // header's inline field is always shown: its first key counts as
      // opening the search, so the panel under it mounts. Backspacing to
      // empty applies the empty search at once, like the ✕ (review r1
      // B3): the wide field hides its ✕ when empty, so without this an
      // invisible filter would have no way out but Enter.
      onChanged: (String v) {
        if (v.trim().isEmpty &&
            ref.read(browseListProvider(list)).query.q.isNotEmpty) {
          _ctl.setSearch('', immediate: true);
        }
        setState(() => _searchOpen = _searchOpen || v.isNotEmpty);
      },
      onSubmitted: _applySearch,
    );

    final Widget searchButton = StashIconButton(
      key: const ValueKey<String>('browse-search-open'),
      icon: Icons.search_rounded,
      semanticLabel: l.browseSearchOpen,
      onPressed: _openSearch,
    );

    // Under the field while it has text that is not yet the list's own
    // query (D102.5 A).
    Widget suggestionsPanel() => BrowseSearchSuggestions(
      list: list,
      controller: _search,
      focusNode: _searchFocus,
      onApply: _applySearch,
      // D140 Q3 B: "Search everything" moved here from "More".
      onSearchEverything: (String q) => ref
          .read(navIntentsProvider)
          .push(SearchRoutes.location(SearchOrigin.browse, q: q)),
    );

    Widget picker([BrowseHeaderPlan? oneRow]) => _KindPicker(
      kind: kind,
      text: pickerText,
      onKind: widget.onKind,
      stack: oneRow?.stackPicker ?? false,
      trim: oneRow?.trimEnd ?? false,
    );

    // The controls after search, in the D80.2 mockup's order.
    List<Widget> controls(BrowseHeaderPlan plan) => <Widget>[
      // D140 Q1 B: one button and sheet for direction, sort and view.
      if (plan.sortLabel)
        _Pill(
          key: const ValueKey<String>('browse-view-sort'),
          icon: Icons.tune_rounded,
          label: viewSortLabel,
          descending: viewSortDescending,
          semanticLabel: viewSortSemantic,
          onTap: () => showViewSortSheet(context, ref, list),
        )
      else
        StashIconButton(
          key: const ValueKey<String>('browse-view-sort'),
          icon: Icons.tune_rounded,
          semanticLabel: viewSortSemantic,
          onPressed: () => showViewSortSheet(context, ref, list),
        ),
      // D66.3: a Random sort offers a reshuffle (new seed) beside it.
      if (randomSort && plan.reshuffleInline)
        StashIconButton(
          key: const ValueKey<String>('browse-reshuffle'),
          icon: Icons.shuffle_rounded,
          semanticLabel: l.browseReshuffle,
          onPressed: () => _ctl.reshuffle(),
        ),
      StashIconButton(
        key: const ValueKey<String>('browse-filter'),
        icon: Icons.filter_list_rounded,
        semanticLabel: l.browseFilterButton,
        selected: widget.filterSelected,
        badgeCount: criteria,
        badgeSemanticLabel: l.browseFilterBadge(criteria),
        onPressed: widget.onFilter,
      ),
      if (plan.actionsInline)
        for (final BrowseHeaderAction a in widget.actions)
          StashIconButton(
            key: ValueKey<String>('browse-${a.id}'),
            icon: a.icon,
            selectedIcon: a.selectedIcon,
            semanticLabel: a.label,
            glyphSize: a.glyphSize,
            loading: a.loading,
            selected: a.selected,
            onPressed: a.onPressed,
          ),
      _MoreMenu(
        list: list,
        onFolders: widget.onFolders,
        overflow: <BrowseHeaderAction>[
          if (randomSort && !plan.reshuffleInline)
            BrowseHeaderAction(
              id: 'reshuffle',
              icon: Icons.shuffle_rounded,
              label: l.browseReshuffle,
              onPressed: () => _ctl.reshuffle(),
            ),
          if (!plan.actionsInline) ...widget.actions,
        ],
      ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final EdgeInsets safe = MediaQuery.paddingOf(context);
        final double inner = c.maxWidth - safe.left - safe.right;
        final Widget? back = widget.showBack
            ? const SizedBox(
                width: t,
                child: BackButton(key: ValueKey<String>('browse-back')),
              )
            : null;
        BrowseHeaderPlan plan = BrowseHeaderPlan.fit(
          width:
              inner -
              BrowseHeaderBar.rowPadding.horizontal -
              BrowseHeaderBar.endPadding,
          controlsWidth: inner - BrowseHeaderBar.controlsPadding.horizontal,
          lead: back == null ? 0 : t,
          search: widget.inlineSearch ? BrowseHeaderBar.searchFieldWidth : t,
          picker: pickerText.naturalWidth(context),
          sortPill: _Pill.naturalWidth(
            context,
            viewSortLabel,
            hasDirection: viewSortDescending != null,
          ),
          actions: widget.actions.length,
          reshuffle: randomSort,
        );
        // D264 A: on a phone the actions ("Play all") stay in the bar.
        if (!widget.inlineSearch &&
            widget.actions.isNotEmpty &&
            (plan.twoRows || !plan.actionsInline)) {
          plan = BrowseHeaderPlan.keepActions(
            width: inner,
            lead: back == null ? 0 : t,
            picker: pickerText.naturalWidth(context),
            stackedPicker: pickerText.stackedWidth(context),
            actions: widget.actions.length,
            reshuffle: randomSort,
          );
        }
        final bool two = plan.twoRows;
        _inlineNow = widget.inlineSearch && !two;

        final Widget row1;
        if (two) {
          row1 = Row(
            children: <Widget>[
              ?back,
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: picker(),
                ),
              ),
              if (!plan.searchInControls && !_searchOpen) searchButton,
              const SizedBox(width: BrowseHeaderBar.endPadding),
            ],
          );
        } else if (!_inlineNow && _searchOpen) {
          // The picker keeps its place, whole; the field takes the rest.
          row1 = Row(
            children: <Widget>[
              ?back,
              picker(plan),
              const SizedBox(width: BrowseHeaderBar.controlGap),
              Expanded(child: searchField()),
              const SizedBox(width: BrowseHeaderBar.endPadding),
            ],
          );
        } else {
          row1 = Row(
            children: <Widget>[
              ?back,
              Flexible(child: picker(plan)),
              for (final Widget control in <Widget>[
                if (_inlineNow)
                  SizedBox(
                    width: BrowseHeaderBar.searchFieldWidth,
                    child: searchField(),
                  )
                else
                  searchButton,
                ...controls(plan),
              ]) ...<Widget>[SizedBox(width: plan.gap), control],
              SizedBox(width: plan.trimEnd ? 0 : BrowseHeaderBar.endPadding),
            ],
          );
        }

        final Widget top = DecoratedBox(
          key: const ValueKey<String>('browse-header-top'),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            border: Border(bottom: BorderSide(color: p.outlineVariant)),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              key: BrowseHeaderBar.rowKey,
              padding: BrowseHeaderBar.rowPadding,
              child: row1,
            ),
          ),
        );

        final Widget? row2 = !two
            ? null
            : _ControlsRow(
                child: _searchOpen
                    ? Row(children: <Widget>[Expanded(child: searchField())])
                    : Row(
                        children: <Widget>[
                          if (plan.searchInControls) searchButton,
                          ...controls(plan),
                        ],
                      ),
              );
        final Widget Function(BuildContext, double)? body = widget.body;
        if (body == null) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              widget.selectionBar ?? top,
              ?row2,
              // Always mounted: it watches the field from the first frame
              // (a wide header's inline field has no "open" tap) and
              // renders nothing while it has nothing to show.
              suggestionsPanel(),
            ],
          );
        }
        final bool showRow2 = row2 != null && widget.selectionBar == null;
        // Row 2 floats over the body's top while search is open (the
        // field takes its place); the panel hangs right under the field.
        final double panelTop = showRow2 && _searchOpen
            ? BrowseHeaderBar.controlsHeight
            : 0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AnimatedSwitcher(
              duration: StashMotion.of(context, StashTokens.durState),
              child: widget.selectionBar ?? top,
            ),
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  body(context, showRow2 ? BrowseHeaderBar.controlsHeight : 0),
                  if (showRow2)
                    PositionedDirectional(
                      top: 0,
                      start: 0,
                      end: 0,
                      child: _AutoHideRow(
                        pinned: widget.pinControls || _searchOpen,
                        child: row2,
                      ),
                    ),
                  // Always mounted (see the body == null branch): it
                  // listens to the field and shows itself under it. The
                  // bottom: 0 bounds the panel to the room left under the
                  // field and the scroll view keeps its rows reachable at
                  // 200 % text with the keyboard up (review r1 B9).
                  PositionedDirectional(
                    top: panelTop,
                    start: 0,
                    end: 0,
                    bottom: 0,
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: SingleChildScrollView(
                        // Never the page's PrimaryScrollController.
                        primary: false,
                        child: suggestionsPanel(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
