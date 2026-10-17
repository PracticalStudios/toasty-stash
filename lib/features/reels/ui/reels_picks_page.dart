/// The Reels picker page (D197, D229; mockup
/// `mockups/decisions/reels-filter-demo-2.html`, slides 4 to 6 and 13):
/// opened by the Filter window's "Add or search" row, a full page on
/// phones and a side panel on tablets (D60.4, D60.5), titled "Filter by".
///
/// A row of kind chips (it scrolls sideways when it does not fit) switches
/// the list between performers, studios, groups, tags and the server's
/// saved filters. The list is the browse filter's name search
/// ([IdPicker]), lazy and read page by page; the search stays inside the
/// selected kind and a new kind starts with an empty search. Performers,
/// studios, groups and tags are ticked (several at once) on rows with a
/// round initial ([ReelsPickRow]); a saved filter
/// is chosen one at a time and has a pin that keeps it in the quick-filter
/// row. Every change applies at once and the page stays open (D57.11);
/// the X, back or a tap on the tablet scrim go back to the Filter window.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show Consumer, WidgetRef;
import 'package:flutter/rendering.dart'
    show RenderAbstractViewport, RenderProxyBox;

import '../../../app/session/image_providers.dart'
    show sessionImageLoaderProvider;
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/data/browse_source.dart' show PickerIdLabel;
import '../../browse/domain/criterion.dart' show IdLabel;
import '../../browse/domain/filter_entity.dart';
import '../../browse/domain/saved_filter.dart';
import '../../browse/ui/criterion_id_picker.dart';
import '../domain/reels_picks.dart';
import '../domain/reels_pins.dart';
import 'reels_filter_by.dart';
import 'reels_pick_row.dart';
import 'reels_picks_saved.dart';
import 'reels_sheets.dart';
import 'reels_windows.dart' show ReelsTapGuard, ReelsTapGuardState;

/// The kinds of the picker, in chip order (D244): the saved filters first,
/// then the four pick kinds.
enum ReelsPickerTab {
  saved(null),
  performer(ReelsPickKind.performer),
  studio(ReelsPickKind.studio),
  tag(ReelsPickKind.tag),
  group(ReelsPickKind.group);

  const ReelsPickerTab(this.kind);

  /// The pick kind the tab lists; null for the saved filters.
  final ReelsPickKind? kind;

  static ReelsPickerTab of(ReelsPickKind? kind) => switch (kind) {
    null => saved,
    ReelsPickKind.performer => performer,
    ReelsPickKind.studio => studio,
    ReelsPickKind.group => group,
    ReelsPickKind.tag => tag,
  };
}

class ReelsPicksPage extends StatefulWidget {
  const ReelsPicksPage({
    super.key,
    required this.picks,
    required this.onChanged,
    required this.onClose,
    this.side = false,
    this.initialTab = ReelsPickerTab.saved,
    this.saved = const ReelsSavedList(),
    this.isSavedActive,
    this.savedActive = false,
    this.pins = ReelsPins.none,
    this.onSavedSelected,
    this.onTogglePin,
    this.onReloadSaved,
    this.onClear,
  });

  final ReelsPicks picks;
  final ValueChanged<ReelsPicks> onChanged;
  final VoidCallback onClose;
  final bool side;

  /// The kind shown first ("+N more" opens on the kind of the first pick
  /// that did not fit in the Filter window).
  final ReelsPickerTab initialTab;

  /// The server's saved scene filters.
  final ReelsSavedList saved;

  /// Whether a saved filter is the active one.
  final bool Function(SavedFilter filter)? isSavedActive;

  /// A saved filter is on (Clear has something to clear).
  final bool savedActive;
  final ReelsPins pins;

  /// A saved filter was chosen (it replaces the active one).
  final ValueChanged<SavedFilter>? onSavedSelected;
  final ValueChanged<SavedFilter>? onTogglePin;

  /// Reads the saved filters again (Retry after a failed read).
  final VoidCallback? onReloadSaved;

  /// Clear: removes the picks and the active saved filter, like Clear
  /// under "Filter by". Without it, Clear removes the picks.
  final VoidCallback? onClear;

  /// Chip label of [tab].
  static String tabLabel(AppLocalizations l, ReelsPickerTab tab) =>
      switch (tab.kind) {
        final ReelsPickKind kind => reelsPickKindLabel(l, kind),
        null => l.reelsKindSaved,
      };

  /// The kind chips and Clear stay above the scrolling part only while
  /// they take at most this share of the page's height; otherwise they
  /// scroll with the rest (D197 review r1: the page is judged by the
  /// height it has, never by the text size).
  static const double pinnedShare = 1 / 3;

  @override
  State<ReelsPicksPage> createState() => _ReelsPicksPageState();
}

class _ReelsPicksPageState extends State<ReelsPicksPage> {
  late ReelsPickerTab _tab = widget.initialTab;

  /// Height of the kind chips row, measured at the last layout.
  double? _headerHeight;

  late final ReelsSavedPages _savedPages = ReelsSavedPages(
    widget.saved,
    onReload: () => widget.onReloadSaved?.call(),
  );
  final GlobalKey<IdPickerState> _savedPicker = GlobalKey<IdPickerState>();

  /// The sideways scroll of the kind chips, and each chip in it.
  final ScrollController _kinds = ScrollController();
  final Map<ReelsPickerTab, GlobalKey> _chips = <ReelsPickerTab, GlobalKey>{
    for (final ReelsPickerTab t in ReelsPickerTab.values) t: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    _revealTab();
  }

  /// Brings the selected kind's chip into view after this frame, by the
  /// smallest move (the row scrolls sideways; a page opened on Tags may
  /// have its chip off the edge). A chip that is in view stays put.
  void _revealTab() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_kinds.hasClients) return;
      final RenderObject? chip = _chips[_tab]!.currentContext
          ?.findRenderObject();
      if (chip == null) return;
      final RenderAbstractViewport viewport = RenderAbstractViewport.of(chip);
      final ScrollPosition position = _kinds.position;
      // The offsets that put the chip at the start and at the end edge.
      final double atStart = viewport.getOffsetToReveal(chip, 0).offset;
      final double atEnd = viewport.getOffsetToReveal(chip, 1).offset;
      final double now = position.pixels;
      final double target = now > atStart
          ? atStart
          : now < atEnd
          ? atEnd
          : now;
      if (target == now) return;
      final double to = target.clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      final Duration d = StashMotion.of(context, StashTokens.durState);
      if (d == Duration.zero) {
        position.jumpTo(to);
      } else {
        position.animateTo(to, duration: d, curve: StashTokens.easeEmphasized);
      }
    });
  }

  void _select(ReelsPickerTab tab) {
    setState(() => _tab = tab);
    _revealTab();
  }

  @override
  void didUpdateWidget(ReelsPicksPage old) {
    super.didUpdateWidget(old);
    if (old.initialTab != widget.initialTab) {
      _tab = widget.initialTab;
      _revealTab();
    }
    final ReelsSavedList was = old.saved;
    final ReelsSavedList now = widget.saved;
    if (identical(was.filters, now.filters) &&
        was.loading == now.loading &&
        was.failure == now.failure &&
        was.reads == now.reads) {
      return;
    }
    _savedPages.update(now);
    if (!identical(was.filters, now.filters)) {
      // The list on screen is read again after this build (the rows stay
      // up meanwhile): a renamed or deleted saved filter shows as it is.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _savedPicker.currentState?.reload();
      });
    }
  }

  @override
  void dispose() {
    _kinds.dispose();
    _savedPages.close();
    super.dispose();
  }

  void _onHeaderSize(Size size) {
    if (size.height == _headerHeight) return;
    // Measured during layout: switch the pinning on the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && size.height != _headerHeight) {
        setState(() => _headerHeight = size.height);
      }
    });
  }

  int _count(ReelsPickerTab tab) => switch (tab.kind) {
    final ReelsPickKind kind => widget.picks.of(kind).length,
    null => widget.savedActive ? 1 : 0,
  };

  Widget _header(AppLocalizations l, ReelsTapGuardState g) => _SizeReporter(
    onSize: _onHeaderSize,
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        0,
        StashTokens.space1,
        StashTokens.space2,
        StashTokens.space1,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            // One line of kinds: it scrolls sideways when it does not
            // fit (narrow phones, large text).
            child: SingleChildScrollView(
              key: const ValueKey<String>('reels-picks-kinds'),
              controller: _kinds,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.only(
                start: ReelsSheetLook.bodySide,
              ),
              child: Row(
                children: <Widget>[
                  for (final ReelsPickerTab t in ReelsPickerTab.values)
                    Padding(
                      key: _chips[t],
                      padding: const EdgeInsetsDirectional.only(
                        end: StashTokens.space2,
                      ),
                      child: ReelsSheetChip(
                        key: ValueKey<String>('reels-picks-kind-${t.name}'),
                        label: ReelsPicksPage.tabLabel(l, t),
                        semanticLabel: l.reelsPickerKindA11y(
                          _count(t),
                          ReelsPicksPage.tabLabel(l, t),
                        ),
                        selected: t == _tab,
                        onTap: g.guard(() => _select(t)),
                      ),
                    ),
                ],
              ),
            ),
          ),
          TextButton(
            key: const ValueKey<String>('reels-picks-clear'),
            onPressed: widget.picks.isEmpty && !widget.savedActive
                ? null
                : g.guard(
                    widget.onClear ?? () => widget.onChanged(ReelsPicks.none),
                  ),
            child: Text(
              l.reelsPicksClear,
              semanticsLabel: l.reelsFilterByClearA11y,
            ),
          ),
        ],
      ),
    ),
  );

  /// The list of a pick kind: the browse picker as a sliver of the page's
  /// one scroll view, so the search box, the count line, the picked
  /// chips and the lazy, paged result rows scroll as one with the page,
  /// at every size and for any number of names.
  Widget _picks(AppLocalizations l, ReelsPickKind kind, ReelsTapGuardState g) {
    // A fresh list each build: the picker ticks it in place, then the
    // controller's copy comes back as [widget.picks].
    final List<IdLabel> selected = List<IdLabel>.of(widget.picks.of(kind));
    return IdPicker(
      key: ValueKey<String>('reels-picks-list-${kind.name}'),
      target: kind.entity,
      selected: selected,
      sliver: true,
      // As drawn: the search box, the count line, the picked chips (two
      // lines, then a "+N more" chip that expands them in place), the rows.
      pickedBelowSearch: true,
      countLabel: (int total, String query) => query.trim().isEmpty
          ? switch (kind) {
              ReelsPickKind.performer => l.reelsPickerPerformers(total),
              ReelsPickKind.studio => l.reelsPickerStudios(total),
              ReelsPickKind.group => l.reelsPickerGroups(total),
              ReelsPickKind.tag => l.reelsPickerTags(total),
            }
          : l.reelsPickerMatches(total),
      tapAllowed: () => !g.multiTouch,
      onChanged: () => widget.onChanged(widget.picks.withKind(kind, selected)),
      pickRowBuilder:
          (
            BuildContext context,
            IdLabel item,
            bool picked,
            VoidCallback onToggle,
          ) => Consumer(
            // The row reads the picture the server named for it: null for
            // no URL and for Stash's generated default (the initial stays).
            builder: (BuildContext context, WidgetRef ref, Widget? _) =>
                ReelsPickRow(
                  name: item.label ?? item.id,
                  image: ref
                      .watch(sessionImageLoaderProvider)
                      ?.provider(item is PickerIdLabel ? item.imageUrl : null),
                  picked: picked,
                  onTap: onToggle,
                ),
          ),
    );
  }

  /// The saved filters in the same picker: round marks and pins instead
  /// of ticks, no picked chips, and a count line.
  Widget _saved(AppLocalizations l, ReelsTapGuardState g) => IdPicker(
    key: _savedPicker,
    target: FilterEntity.scene,
    selected: const <IdLabel>[],
    sliver: true,
    showPicked: false,
    tapAllowed: () => !g.multiTouch,
    loader: _savedPages.page,
    loadingPlaceholder: const ReelsSavedPlaceholder(),
    emptyText: l.reelsSavedNone,
    countLabel: (int total, String query) => query.trim().isEmpty
        ? l.reelsSavedCount(total)
        : l.reelsPickerMatches(total),
    onChanged: () {},
    rowBuilder: (BuildContext context, IdLabel item) {
      final SavedFilter? filter = _savedPages.filter(item.id);
      final bool active =
          filter != null && (widget.isSavedActive?.call(filter) ?? false);
      return ReelsSavedRow(
        id: item.id,
        name: filter?.name ?? item.label ?? item.id,
        active: active,
        pinned: widget.pins.contains(item.id),
        // One choice of a group: the active one stays on when tapped
        // again (its chip or Clear turn it off).
        onSelect: g.guard(() {
          if (filter != null && !active) widget.onSavedSelected?.call(filter);
        }),
        onPin: g.guard(() {
          if (filter != null) widget.onTogglePin?.call(filter);
        }),
      );
    },
  );

  /// The whole page sits in the tap guard of the Filter window (D197
  /// review): a tap that is part of a multi-finger gesture changes
  /// nothing here either (kind chips, Clear, the X, tick rows, picked
  /// chips, Saved rows, pins, Retry).
  @override
  Widget build(BuildContext context) => ReelsTapGuard(
    builder: (BuildContext context, ReelsTapGuardState g) => _page(context, g),
  );

  Widget _page(BuildContext context, ReelsTapGuardState g) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final Widget header = _header(l, g);
    final ReelsPickKind? kind = _tab.kind;
    return ReelsSheetFrame(
      title: l.reelsFilterBy,
      side: widget.side,
      onClose: g.guard(widget.onClose),
      // Over 2x a long title would take the list's room on a small
      // phone; two lines are enough.
      titleMaxLines: scale > 2.0 ? 2 : null,
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double? h = _headerHeight;
          final bool pinned =
              h != null && h <= box.maxHeight * ReelsPicksPage.pinnedShare;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (pinned) header,
              Expanded(
                child: CustomScrollView(
                  // A new kind starts at the top of its list.
                  key: ValueKey<String>('reels-picks-scroll-${_tab.name}'),
                  // The app's own scroll physics (fling, overscroll); as
                  // before, a list shorter than the page does not move.
                  primary: false,
                  slivers: <Widget>[
                    if (!pinned) SliverToBoxAdapter(child: header),
                    if (kind == null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: ReelsSheetLook.bodySide,
                            vertical: StashTokens.space1,
                          ),
                          child: Text(
                            l.reelsSavedNote,
                            key: const ValueKey<String>('reels-saved-note'),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: p.textMuted),
                          ),
                        ),
                      ),
                    if (kind == null) _saved(l, g) else _picks(l, kind, g),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      children: const <Widget>[],
    );
  }
}

/// Reports its child's size after each layout (the kind chips row, to
/// decide whether it stays pinned).
class _SizeReporter extends SingleChildRenderObjectWidget {
  const _SizeReporter({required this.onSize, required super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeReporter(onSize);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSizeReporter renderObject,
  ) => renderObject.onSize = onSize;
}

class _RenderSizeReporter extends RenderProxyBox {
  _RenderSizeReporter(this.onSize);

  ValueChanged<Size> onSize;

  @override
  void performLayout() {
    super.performLayout();
    onSize(size);
  }
}
