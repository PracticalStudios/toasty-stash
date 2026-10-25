/// The Reels Filter window (D60.4, D229, D253; mockup
/// `mockups/decisions/reels-filter-prototype.html`, picks Q1 A, Q2 A,
/// Q3 B, Q4 A, Q5 A, Q6 A). It stays the anchored window under the Filter
/// pill; every view opens inside it, one step in, with a back arrow (no
/// page, panel or bar of its own, owner rule).
///
/// * On top, one search field finds titles, performers, studios, tags and
///   groups at once (Q1 A, Q6 A; `reels_filter_search.dart`). While the
///   keyboard is up the "Filter by" heading steps aside; while the field
///   has text the suggestions take the window.
/// * "Filter by": Clear all, Browse's Saved chip and the active filters as
///   chips (`reels_filter_by.dart`; Q3 B, Q4 A).
/// * The rows: Title, Performers, Studios, Tags, Groups (Q5 A after
///   Saved), Length, Orientation, Favorites, Unwatched, Recently added
///   (Q2 A: the old quick toggles) and More filters, then Playback.
/// * A tap on a blank part of the window closes the keyboard; back goes
///   one view back, then closes the window. Every change applies at once.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/domain/criterion.dart' show IdLabel;
import '../../browse/domain/filter_entity.dart';
import '../../browse/domain/object_filter.dart';
import '../../browse/domain/saved_filter.dart';
import '../domain/reels_domain.dart';
import 'reels_filter_by.dart';
import 'reels_filter_editors.dart';
import 'reels_filter_kinds.dart';
import 'reels_filter_labels.dart';
import 'reels_filter_menu.dart';
import 'reels_filter_saved.dart';
import 'reels_filter_search.dart';
import 'reels_picks_saved.dart';
import 'reels_windows.dart';

class ReelsFilterWindow extends StatefulWidget {
  const ReelsFilterWindow({
    super.key,
    required this.state,
    required this.onPicks,
    required this.onClearAll,
    required this.onSavedSelected,
    required this.onOpenSaved,
    required this.onReloadSaved,
    required this.onSavedNew,
    required this.onSavedDeleted,
    required this.onToggleLoop,
    required this.onToggleAutoAdvance,
  });

  final ReelsState state;

  /// Any filter changed (the list reloads; the window stays).
  final ValueChanged<ReelsPicks> onPicks;

  /// Clear all: every filter and the saved filter.
  final VoidCallback onClearAll;

  /// A saved filter was chosen (it replaces the active one).
  final ValueChanged<SavedFilter> onSavedSelected;

  /// The saved-filter list opened (they are read again).
  final VoidCallback onOpenSaved;

  /// Retry after a failed read of the saved filters, and after a rename.
  final VoidCallback onReloadSaved;

  /// The window saved what it applies (Save current filter).
  final ValueChanged<SavedFilter> onSavedNew;

  /// A saved filter was deleted from the window.
  final ValueChanged<String> onSavedDeleted;
  final VoidCallback onToggleLoop;
  final VoidCallback onToggleAutoAdvance;

  @override
  State<ReelsFilterWindow> createState() => ReelsFilterWindowState();
}

class ReelsFilterWindowState extends State<ReelsFilterWindow> {
  /// The views open, the main list first.
  final List<ReelsFilterView> _stack = <ReelsFilterView>[ReelsFilterView.main];

  final TextEditingController _q = TextEditingController();
  final FocusNode _focus = FocusNode();
  final GlobalKey<ReelsFilterSuggestionsState> _suggest =
      GlobalKey<ReelsFilterSuggestionsState>();

  /// The main list's scroll, kept while a view is open over it.
  final ScrollController _main = ScrollController();
  double _mainOffset = 0;

  /// Every chip shows ("+N more").
  bool _expanded = false;

  /// The chip added last, and whether its ring shows (until the next tap).
  String? _lastAdded;
  bool _ring = false;

  /// The window's menu layer (its open Condition menu) and the Saved
  /// list (its open question), for system back.
  final GlobalKey<ReelsWindowMenuLayerState> _menus =
      GlobalKey<ReelsWindowMenuLayerState>();
  final GlobalKey<ReelsSavedViewState> _saved =
      GlobalKey<ReelsSavedViewState>();

  ReelsFilterView get view => _stack.last;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
    _q.addListener(_typed);
  }

  @override
  void dispose() {
    _focus.removeListener(_focusChanged);
    _q.removeListener(_typed);
    _q.dispose();
    _focus.dispose();
    _main.dispose();
    super.dispose();
  }

  void _focusChanged() {
    if (mounted) setState(() {});
  }

  String _lastText = '';

  void _typed() {
    // Only an empty / not empty switch changes the window's body.
    final bool was = _lastText.isEmpty;
    _lastText = _q.text.trim();
    if (was != _lastText.isEmpty && mounted) setState(() {});
  }

  /// System back: one view back (true), or nothing left to go back to
  /// (false: the window closes).
  bool back() {
    // D47: what is open on top of the view closes first: a Condition
    // menu, then a save, rename or delete question. The next back leaves
    // the view.
    final ReelsWindowMenuLayerState? menus = _menus.currentState;
    if (menus != null && menus.hasOpen) {
      menus.close();
      return true;
    }
    if (_saved.currentState?.cancelAsk() ?? false) return true;
    if (_stack.length <= 1) return false;
    setState(_stack.removeLast);
    if (_stack.length == 1) _restoreMain();
    return true;
  }

  void _restoreMain() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _main.hasClients) {
        _main.jumpTo(
          _mainOffset.clamp(0, _main.position.maxScrollExtent).toDouble(),
        );
      }
    });
  }

  void _open(ReelsFilterView v) {
    if (v == ReelsFilterView.main) return;
    if (_stack.length == 1 && _main.hasClients) _mainOffset = _main.offset;
    _focus.unfocus();
    _q.clear();
    setState(() => _stack.add(v));
    if (v == ReelsFilterView.saved) widget.onOpenSaved();
  }

  void _home() {
    if (_stack.length == 1) return;
    setState(() => _stack.removeRange(1, _stack.length));
    _restoreMain();
  }

  /// What the window applies, as a saved scene filter named [name] (over
  /// [id] when given): the active saved filter narrowed by the picks, or
  /// the picks alone, in the shape the Reels query sends, with the Reels
  /// sort (For you is the app's own order: no sort is stored then).
  /// Favorites is the app's like list and cannot be stored on the server.
  SavedFilter _draft(String name, String? id) {
    final ReelsState s = widget.state;
    final ObjectFilter filter = s.picks.narrow(
      s.filter.sceneFilter ?? ObjectFilter(FilterEntity.scene),
      now: DateTime.now(),
    );
    return SavedFilter.parse(<String, dynamic>{
      'id': ?id,
      'mode': 'SCENES',
      'name': name,
      'find_filter': <String, dynamic>{
        if (s.sort.key != ReelsSort.forYouKey) ...<String, dynamic>{
          'sort': s.sort.key,
          'direction': s.sort.direction.wire,
        },
      },
      'object_filter': filter.toSavedJson(),
    });
  }

  /// A change from the window; [added] names the chip added (it gets the
  /// ring and never hides behind "+N more").
  void _picks(ReelsPicks next, [String? added]) {
    if (added != null) {
      setState(() {
        _lastAdded = added;
        _ring = true;
      });
    }
    widget.onPicks(next);
  }

  /// A suggestion: adds it, or takes it off when it is there. The text
  /// clears and the keyboard stays.
  void _suggested(ReelsPickKind kind, IdLabel item) {
    final ReelsPicks p = widget.state.picks;
    if (p.has(kind, item.id)) {
      _picks(p.without(kind, item.id));
    } else {
      _picks(p.adding(kind, item), reelsPickChipKey(kind, item.id));
    }
    _q.clear();
  }

  void _title(String text) {
    final ReelsPicks p = widget.state.picks;
    if (p.hasTitle(text)) {
      _picks(p.withoutTitle(text));
    } else {
      _picks(p.addingTitle(text), reelsTitleChipKey(text));
    }
    _q.clear();
  }

  /// An Enter is being answered (its names may still be on the way).
  bool _submitting = false;

  Future<void> _submitted(String text) async {
    if (text.trim().isEmpty) {
      _focus.unfocus();
      return;
    }
    // A second Enter while the first waits for the names does nothing: it
    // would decide with the picks from before the first one and write
    // over what the first one added.
    if (_submitting) return;
    _submitting = true;
    try {
      ReelsFilterSuggestionsState? suggestions = _suggest.currentState;
      if (suggestions == null) {
        // Enter right after the first key: the suggestions come with the
        // next frame; they decide (the exact name, or the title).
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted) return;
        suggestions = _suggest.currentState;
      }
      if (suggestions != null) {
        await suggestions.submit(text);
      } else {
        _title(text.trim());
      }
    } finally {
      _submitting = false;
    }
    if (!mounted) return;
    _q.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) => ReelsTapGuard(
    builder: (BuildContext context, ReelsTapGuardState g) => Listener(
      // The new chip's ring lasts until the next tap.
      onPointerDown: (_) {
        if (_ring) setState(() => _ring = false);
      },
      child: GestureDetector(
        // A tap on a blank part of the window closes the keyboard.
        behavior: HitTestBehavior.translucent,
        onTap: () {
          if (_focus.hasFocus) _focus.unfocus();
        },
        child: _window(context, g),
      ),
    ),
  );

  /// The keyboard's height at the last build.
  double _keyboard = 0;

  /// The keyboard was put away with its own key (or back): the field
  /// loses focus too, so the heading comes back (prototype: the hide key
  /// closes the keyboard like Enter on an empty field).
  void _watchKeyboard(BuildContext context) {
    final double now = MediaQuery.viewInsetsOf(context).bottom;
    final bool closed = _keyboard > 0 && now == 0;
    _keyboard = now;
    if (closed && _focus.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && MediaQuery.viewInsetsOf(context).bottom == 0) {
          _focus.unfocus();
        }
      });
    }
  }

  Widget _window(BuildContext context, ReelsTapGuardState g) {
    _watchKeyboard(context);
    final AppLocalizations l = AppLocalizations.of(context);
    final ReelsFilterView v = view;
    final bool main = v == ReelsFilterView.main;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l.reelsFilterTitle,
      // The Condition menus float over the content (prototype `.menu`).
      child: ReelsWindowMenuLayer(
        key: _menus,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (main)
              ReelsFilterSearchPill(
                controller: _q,
                focus: _focus,
                onSubmitted: _submitted,
                onClear: _q.clear,
              )
            else
              _ViewHeader(
                title: reelsFilterViewTitle(l, v),
                onBack: g.guard(back),
                onClear: switch (_clearOf(v)) {
                  final VoidCallback clear => g.guard(clear),
                  null => null,
                },
              ),
            Flexible(child: _body(context, l, g, v)),
          ],
        ),
      ),
    );
  }

  /// The view's own Clear (its filter is set), or null.
  VoidCallback? _clearOf(ReelsFilterView v) {
    final ReelsPicks p = widget.state.picks;
    final ReelsPicks? cleared = switch (v) {
      ReelsFilterView.main ||
      ReelsFilterView.more ||
      ReelsFilterView.saved => null,
      ReelsFilterView.title when p.titles.isNotEmpty => p.copyWith(
        titles: const <String>[],
      ),
      ReelsFilterView.length when p.length != null => p.copyWith(length: null),
      ReelsFilterView.orientation when p.orientation != null => p.copyWith(
        orientation: null,
      ),
      ReelsFilterView.recent when p.recentDays != null => p.copyWith(
        recentDays: null,
      ),
      ReelsFilterView.rating when p.rating != null => p.copyWith(rating: null),
      ReelsFilterView.resolution when p.resolution != null => p.copyWith(
        resolution: null,
      ),
      _ when v.kind != null && p.of(v.kind!).isNotEmpty => p.withKind(
        v.kind!,
        const <IdLabel>[],
      ),
      _ when v.flag != null && p.flags.containsKey(v.flag) => p.withFlag(
        v.flag!,
        null,
      ),
      _ => null,
    };
    return cleared == null ? null : () => _picks(cleared);
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l,
    ReelsTapGuardState g,
    ReelsFilterView v,
  ) {
    final ReelsState s = widget.state;
    final ReelsPicks p = s.picks;
    bool tapAllowed() => !g.multiTouch;
    void picks(ReelsPicks next, [String? added]) {
      if (!g.multiTouch) _picks(next, added);
    }

    Widget list(String key, List<Widget> children) => ListView(
      key: ValueKey<String>('reels-filter-scroll-$key'),
      shrinkWrap: true,
      padding: const EdgeInsets.only(top: 2, bottom: 6),
      children: children,
    );
    if (v.kind case final ReelsPickKind kind) {
      return CustomScrollView(
        key: ValueKey<String>('reels-filter-scroll-${v.name}'),
        shrinkWrap: true,
        primary: false,
        slivers: reelsKindSlivers(
          context: context,
          kind: kind,
          picks: p,
          onPicks: picks,
          tapAllowed: tapAllowed,
        ),
      );
    }
    if (v.flag case final ReelsFlag flag) {
      return list(v.name, <Widget>[
        ReelsFlagEditor(flag: flag, picks: p, onPicks: picks),
      ]);
    }
    return switch (v) {
      ReelsFilterView.main => _mainBody(context, l, g),
      ReelsFilterView.saved => ReelsSavedView(
        key: _saved,
        saved: ReelsSavedList(
          filters: s.savedFilters,
          loading: s.savedFiltersLoading,
          failure: s.savedFiltersFailure,
          reads: s.savedFiltersReads,
        ),
        isActive: s.isSavedFilterSelected,
        activeName: s.filter.isSaved ? s.filter.name : null,
        tapAllowed: tapAllowed,
        onReload: widget.onReloadSaved,
        draft: _draft,
        onSavedNew: (SavedFilter f) {
          widget.onSavedNew(f);
          _home();
        },
        onDeleted: widget.onSavedDeleted,
        onSelected: (SavedFilter f) {
          // D253 Q3 B: the saved filter applies as one block; the picks
          // stay on top of it (D197 Q3 A). The window goes back to the
          // list to show it.
          widget.onSavedSelected(f);
          _home();
        },
      ),
      ReelsFilterView.title => list(v.name, <Widget>[
        ReelsTitleEditor(picks: p, onPicks: picks),
      ]),
      ReelsFilterView.length => list(v.name, <Widget>[
        ReelsLengthEditor(picks: p, onPicks: picks),
      ]),
      ReelsFilterView.orientation => list(v.name, <Widget>[
        ReelsOrientationEditor(picks: p, onPicks: picks),
      ]),
      ReelsFilterView.recent => list(v.name, <Widget>[
        ReelsRecentEditor(picks: p, onPicks: picks),
      ]),
      ReelsFilterView.more => list(v.name, <Widget>[
        ReelsMoreList(picks: p, onOpen: g.guardValue(_open)),
      ]),
      ReelsFilterView.rating => list(v.name, <Widget>[
        ReelsRatingEditor(picks: p, onPicks: picks),
      ]),
      ReelsFilterView.resolution => list(v.name, <Widget>[
        ReelsResolutionEditor(picks: p, onPicks: picks),
      ]),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _mainBody(
    BuildContext context,
    AppLocalizations l,
    ReelsTapGuardState g,
  ) {
    final ReelsState s = widget.state;
    final ReelsPicks p = s.picks;
    if (_q.text.trim().isNotEmpty) {
      // The suggestions take the window; their list starts at the top.
      return ListView(
        key: const ValueKey<String>('reels-filter-scroll-suggestions'),
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 6),
        children: <Widget>[
          ReelsFilterSuggestions(
            key: _suggest,
            controller: _q,
            picks: p,
            onTitle: g.guardValue(_title),
            onPick: (ReelsPickKind k, IdLabel i) {
              if (!g.multiTouch) _suggested(k, i);
            },
          ),
        ],
      );
    }
    final bool any = !p.isEmpty || s.filter.isSaved;
    void toggle(ReelsPicks next) {
      if (!g.multiTouch) _picks(next);
    }

    return ListView(
      key: const ValueKey<String>('reels-filter-scroll'),
      controller: _main,
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 6),
      children: <Widget>[
        ReelsFilterBySection(
          picks: p,
          savedName: s.filter.isSaved
              ? s.filter.name ?? l.reelsKindSaved
              : null,
          showLabel: !_focus.hasFocus,
          expanded: _expanded,
          lastAdded: _lastAdded,
          ring: _ring,
          onClearAll: any
              ? g.guard(() {
                  setState(() {
                    _lastAdded = null;
                    _expanded = false;
                  });
                  widget.onClearAll();
                })
              : null,
          onOpenSaved: g.guard(() => _open(ReelsFilterView.saved)),
          onOpen: g.guardValue(_open),
          onPicks: toggle,
          onExpand: g.guardValue((bool e) => setState(() => _expanded = e)),
        ),
        ReelsFilterNavRow(
          key: const ValueKey<String>('reels-row-title'),
          icon: ReelsFilterIcons.title,
          label: l.browseCritTitle,
          set: p.titles.isNotEmpty,
          onTap: g.guard(() => _open(ReelsFilterView.title)),
        ),
        for (final ReelsPickKind k in ReelsPickKind.values)
          ReelsFilterNavRow(
            key: ValueKey<String>('reels-row-${k.name}'),
            icon: ReelsFilterIcons.kind(k),
            label: reelsPickKindLabel(l, k),
            set: p.of(k).isNotEmpty,
            onTap: g.guard(() => _open(ReelsFilterView.ofKind(k))),
          ),
        ReelsFilterNavRow(
          key: const ValueKey<String>('reels-row-length'),
          icon: ReelsFilterIcons.length,
          label: l.reelsFilterLength,
          set: p.length != null && !p.length!.isEmpty,
          onTap: g.guard(() => _open(ReelsFilterView.length)),
        ),
        ReelsFilterNavRow(
          key: const ValueKey<String>('reels-row-orientation'),
          icon: ReelsFilterIcons.orientation,
          label: l.browseCritOrientation,
          set: p.orientation != null,
          onTap: g.guard(() => _open(ReelsFilterView.orientation)),
        ),
        ReelsFilterNavRow(
          key: const ValueKey<String>('reels-row-favorites'),
          icon: ReelsFilterIcons.favorites,
          label: l.reelsQuickFavorites,
          sub: l.reelsFilterFavoritesSub,
          switchValue: p.favorites,
          onTap: () => toggle(p.copyWith(favorites: !p.favorites)),
        ),
        ReelsFilterNavRow(
          key: const ValueKey<String>('reels-row-unwatched'),
          icon: ReelsFilterIcons.unwatched,
          label: l.reelsQuickUnwatched,
          switchValue: p.unwatched,
          onTap: () => toggle(p.copyWith(unwatched: !p.unwatched)),
        ),
        ReelsFilterNavRow(
          key: const ValueKey<String>('reels-row-recent'),
          icon: ReelsFilterIcons.recent,
          label: l.reelsQuickRecentName,
          set: p.recentDays != null,
          onTap: g.guard(() => _open(ReelsFilterView.recent)),
        ),
        ReelsFilterNavRow(
          key: const ValueKey<String>('reels-row-more'),
          icon: ReelsFilterIcons.more,
          label: l.reelsFilterMore,
          sub: l.reelsFilterMoreSub(ReelsFilterView.moreRows.length - 2),
          set: p.hasMore,
          onTap: g.guard(() => _open(ReelsFilterView.more)),
        ),
        ReelsWindowSection(l.reelsPlayback),
        ReelsWindowSwitch(
          key: const ValueKey<String>('reels-loop'),
          label: l.reelsLoop,
          sub: l.reelsLoopSub,
          value: s.loop,
          onTap: g.guard(widget.onToggleLoop),
        ),
        // Auto-advance acts only while Loop is off (fork
        // `ReelsPage.kt:364-372`), so it reads off then.
        ReelsWindowSwitch(
          key: const ValueKey<String>('reels-auto-advance'),
          label: l.reelsAutoAdvance,
          sub: s.loop ? l.reelsAutoAdvanceLoopOn : l.reelsAutoAdvanceSub,
          value: s.autoAdvance && !s.loop,
          enabled: !s.loop,
          onTap: g.guard(widget.onToggleAutoAdvance),
        ),
      ],
    );
  }
}

/// A view's heading: back, the view's name, and its Clear while its
/// filter is set; a line under it.
class _ViewHeader extends StatelessWidget {
  const _ViewHeader({required this.title, required this.onBack, this.onClear});

  final String title;
  final VoidCallback onBack;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.outlineVariant)),
      ),
      child: Row(
        children: <Widget>[
          StashIconButton(
            key: const ValueKey<String>('reels-filter-back'),
            icon: Icons.arrow_back_rounded,
            semanticLabel: l.reelsFilterBack,
            onPressed: onBack,
          ),
          const SizedBox(width: StashTokens.space1),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          if (onClear != null)
            TextButton(
              key: const ValueKey<String>('reels-filter-view-clear'),
              onPressed: onClear,
              child: Text(l.reelsQuickClear, maxLines: 1, softWrap: false),
            ),
        ],
      ),
    );
  }
}
