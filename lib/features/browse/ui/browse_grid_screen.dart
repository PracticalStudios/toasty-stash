import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/router/routes.dart';
import '../../../app/router/tab_pages.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../image/data/image_list_ref.dart';
import '../../image/ui/image_viewer_route.dart';
import '../../player/queue/play_queue_holder.dart';
import '../browse_routes.dart';
import '../../home/ui/item_open.dart' show entityLocation;
import '../data/browse_play_list.dart';
import '../data/browse_source.dart';
import '../folders/folder_panel.dart';
import '../folders/folder_source.dart';
import '../model/browse_item.dart';
import '../model/browse_kind.dart';
import '../state/browse_controller.dart';
import '../state/browse_query.dart';
import '../state/browse_restoration.dart';
import '../state/browse_selection.dart';
import '../state/browse_tab_entry.dart';
import 'browse_filter_overlay.dart';
import 'browse_panes.dart';
import 'browse_no_session.dart';
import 'browse_results.dart';
import 'browse_reveal_skeleton.dart';
import 'browse_selection_bar.dart';
import 'browse_sheet.dart';
import 'browse_strings.dart';
import 'browse_toolbar.dart';
import 'card_menu_kinds.dart';
import 'filter_panel.dart';
import 'gallery_card_actions.dart';
import 'play_all.dart';
import 'scene_card_actions.dart';
import '../../../app/shell/auto_hide_bars.dart';

/// Width inside medium below which the search field becomes an icon
/// (tablet NOTES "tight medium").
const double browseTightMediumWidth = 720;

/// Browse list screen (`/browse/grid/<kind>`): the header (back, kind
/// picker, controls — one row when they fit, else two with the controls
/// row hiding on scroll, D80.2 — [BrowseHeaderBar]) and the results at
/// full width;
/// on tablets the Filter button opens the filter panel over the results
/// (owner finding O-F8) (ADAPTIVE-LAYOUT-SPEC §2 Browse row).
///
/// A tap on a scene plays it (owner finding O-F7, [SceneCardActions]);
/// long-press or the card's "⋮" menu opens its details.
///
/// The user's lists live in one [BrowseController] per kind, so switching
/// kinds, destinations or window size keeps each list; their view state
/// (kind, text, criteria, sort, view, density, loaded pages, selection,
/// scroll) is written to the root restoration bucket by
/// [BrowseRestorationHost]. A preset list ([list] from a "See all" query)
/// has its own controller and keeps its view state in this page's own
/// restoration bucket.
class BrowseGridScreen extends ConsumerStatefulWidget {
  const BrowseGridScreen({
    super.key,
    required this.kind,
    this.savedFilterId,
    this.preset,
    this.list,
    this.initialIndex,
  });

  final BrowseKind kind;
  final String? savedFilterId;
  final BrowsePreset? preset;

  /// The list shown; null is the user's list of [kind].
  final BrowseListId? list;

  /// Item index the list opens at (D186: "See all" continues the shelf);
  /// null opens at the top. Used once; a restored scroll offset wins.
  final int? initialIndex;

  BrowseListId get listId => list ?? BrowseListId.user(kind);

  @override
  ConsumerState<BrowseGridScreen> createState() => _BrowseGridScreenState();
}

class _BrowseGridScreenState extends ConsumerState<BrowseGridScreen>
    with RestorationMixin {
  final Map<BrowseListId, GlobalKey<BrowseResultsState>> _resultsKeys =
      <BrowseListId, GlobalKey<BrowseResultsState>>{};

  /// View state of a preset list (snapshot JSON and scroll offset), kept in
  /// this page's restoration bucket.
  final RestorableStringN _presetSnapshot = RestorableStringN(null);
  final RestorableDouble _presetScroll = RestorableDouble(0);
  BrowseScrollMemory? _memory;

  /// Tablet filter panel shown over the results.
  bool _filterOpen = false;

  /// Tablet folders panel (C8) shown over the results, in the same place
  /// as the filter panel (never both).
  bool _foldersOpen = false;

  /// D186 shelf place not yet jumped to (taken from [BrowseGridScreen]
  /// .initialIndex once; a restored scroll offset clears it).
  int? _pendingAt;

  /// D186: the results stay invisible from the first page until the jump
  /// to the shelf's card is done, so the top rows never flash (B6).
  bool _revealHold = false;

  /// Where the stand-in skeleton was measured from the loading frame (R1).
  final RevealStandIn _standIn = RevealStandIn();

  /// The shell's Browse-tab signal (D154); entering the tab reshuffles a
  /// random list on top, never one below a pushed page.
  late final BrowseTabEntryController _tabEntry;

  /// The panel the overlay shows; kept while it slides out, so closing
  /// one never flashes the other.
  bool _foldersPanel = false;

  @override
  String? get restorationId => 'browse-list';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_presetSnapshot, 'preset-snapshot');
    registerForRestoration(_presetScroll, 'preset-scroll');
  }

  @override
  void initState() {
    super.initState();
    final int? at = widget.initialIndex;
    // Junk or no place (at <= 0): no reveal and no gate at all.
    _pendingAt = at != null && at > 0 ? at : null;
    _revealHold = _pendingAt != null;
    _standIn.done = !_revealHold;
    _tabEntry = ref.read(browseTabEntryProvider)..addListener(_onTabEntry);
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  /// D154: the Browse tab was entered from another tab. Only the list on
  /// top draws a fresh seed; a list below a detail keeps its order, so
  /// Back finds the same place. Non-random sorts are untouched.
  void _onTabEntry() {
    // The branch switch settles first; then the top route is known.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;
      final BrowseController ctl = ref.read(
        browseListProvider(widget.listId).notifier,
      );
      // Entry-only: never remembers (F1) — the Reshuffle button keeps
      // using reshuffle().
      if (ref.read(browseListProvider(widget.listId)).query.sort.isRandom) {
        unawaited(ctl.reshuffleOnEntry());
      }
    });
  }

  @override
  void dispose() {
    _tabEntry.removeListener(_onTabEntry);
    _memory?.removeListener(_onScrollMemory);
    if (widget.listId.isPreset) _memory?.forget(widget.listId);
    _presetSnapshot.dispose();
    _presetScroll.dispose();
    super.dispose();
  }

  /// Keeps a preset list's scroll offset in the restoration bucket.
  void _onScrollMemory() {
    final BrowseListId list = widget.listId;
    final BrowseScrollMemory? m = _memory;
    if (!list.isPreset || m == null || !mounted) return;
    final double offset = m.offsetOf(list);
    if (_presetScroll.value != offset) _presetScroll.value = offset;
  }

  @override
  void didUpdateWidget(BrowseGridScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listId != widget.listId ||
        oldWidget.savedFilterId != widget.savedFilterId ||
        oldWidget.preset != widget.preset) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  /// Starts the current list once a server session is open. A view
  /// restored after process death is used first (the user's lists: see
  /// [BrowseRestorationHost]; a preset list: this page's bucket).
  void _start() {
    if (!mounted || ref.read(browseSourceProvider) == null) return;
    final BrowseListId list = widget.listId;
    BrowseSnapshot? snap;
    double offset = 0;
    if (list.isPreset) {
      final String? raw = _presetSnapshot.value;
      if (raw != null && !ref.read(browseListProvider(list)).started) {
        try {
          snap = BrowseSnapshot.fromJson(jsonDecode(raw));
        } on FormatException {
          snap = null;
        }
        if (snap != null && snap.query.kind != list.kind) snap = null;
        if (snap != null) offset = _presetScroll.value;
      }
    } else {
      final RestoredBrowseView? restored = ref
          .read(browseRestoredViewsProvider)
          .take(list.kind);
      snap = restored?.snapshot;
      offset = restored?.scrollOffset ?? 0;
    }
    if (snap != null && offset > 0) {
      ref.read(browseScrollMemoryProvider).restoreLater(list, offset);
      // A restored scroll position wins over the shelf's place (D186).
      _pendingAt = null;
      _releaseReveal();
    }
    ref
        .read(browseListProvider(list).notifier)
        .start(
          restored: snap,
          savedFilterId: widget.savedFilterId,
          preset: widget.preset,
        );
  }

  GlobalKey<BrowseResultsState> _resultsKey(BrowseListId list) =>
      _resultsKeys.putIfAbsent(list, () => GlobalKey<BrowseResultsState>());

  /// D186: opens the list at item [at] (the shelf's card): makes its page
  /// resident, then jumps to it. [at] is on page 1 (shelves clamp to <= 23).
  Future<void> _revealAt(BrowseListId list, int at) async {
    final BrowseController ctl = ref.read(browseListProvider(list).notifier);
    final BrowseListState first = ref.read(browseListProvider(list));
    final int count = first.count ?? first.length;
    if (count <= 0) return _releaseReveal();
    final int target = at.clamp(0, count - 1);
    final int perPage = first.perPage > 0 ? first.perPage : 24;
    try {
      // One page past the card, so a card in the last rows of its page
      // still has a list below it to scroll under (N2).
      final int pages = (count + perPage - 1) ~/ perPage;
      await ctl.loadThroughPage(math.min(target ~/ perPage + 2, pages));
    } on Object {
      // The jump is a nicety; the list shows from its top.
    }
    if (!mounted) return;
    // Inside the gate: jump by the layout's estimate, then measure the
    // card where it really is and move by the difference, so the user only
    // ever sees the landed list (masonry plans and fitted card heights move
    // after the first layout).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final BrowseResultsState? results = _resultsKeys[list]?.currentState;
      if (results == null) return _releaseReveal();
      final double inset = results.widget.topInset;
      results.revealIndex(
        target,
        columns: results.columns,
        rowExtent: results.rowExtent,
        inset: inset,
      );
      WidgetsBinding.instance.scheduleFrame();
      // Up to six corrections, one per frame, inside the gate: a masonry
      // plan can move the card again after each jump.
      void refine(int left) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final String? id = ref
              .read(browseListProvider(list))
              .itemAt(target)
              ?.id;
          final BrowseResultsState? r = _resultsKeys[list]?.currentState;
          bool moved = false;
          if (id != null && r != null) {
            final bool? m = refineReveal(r, id, inset);
            if (m == null) {
              // Not built yet: the plan moved under the jump; jump again.
              r.revealIndex(
                target,
                columns: r.columns,
                rowExtent: r.rowExtent,
                inset: inset,
              );
              moved = true;
            } else {
              moved = m;
            }
          }
          if (moved && left > 1) {
            WidgetsBinding.instance.scheduleFrame();
            refine(left - 1);
          } else {
            _releaseReveal();
          }
        });
      }

      refine(6);
    });
  }

  /// B6: only the LOADED list waits for the jump; the loading look stays
  /// painted behind it, in place (R1), until the cards show: never blank.
  Widget _revealGate(
    Widget child, {
    required bool loaded,
    required BrowseKind kind,
    required double topInset,
    required bool hasMenu,
  }) {
    final bool hidden = _revealHold && loaded;
    if (!hidden) {
      scheduleRevealStandIn(_standIn, _resultsKeys[widget.listId]);
      return child;
    }
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: BrowseRevealSkeleton(
            key: const ValueKey<String>('browse-reveal-skeleton'),
            kind: kind,
            skeletonTop: _standIn.skeletonTop ?? topInset + StashTokens.space3,
            hasMenu: hasMenu,
          ),
        ),
        Opacity(opacity: 0, child: IgnorePointer(child: child)),
      ],
    );
  }

  void _releaseReveal() {
    if (!_revealHold) return;
    _revealHold = false;
    _standIn.done = true;
    if (mounted) setState(() {});
  }

  void _switchKind(BrowseKind kind) {
    // In place: a `go` in Browse as before; a list opened from another
    // tab ("See all" on Home) is swapped there, so Back still returns.
    showTabPageInPlace(GoRouter.of(context), BrowseRoutes.grid(kind));
  }

  /// "Play all" (D27.1, D260): the list plays from its first video, Up
  /// next is the list. With that video loaded the player opens at once;
  /// only an unloaded one is read first.
  Future<void> _playAll() async {
    final BrowsePlayListSource? list = ref
        .read(browseListProvider(widget.listId).notifier)
        .playListSource();
    if (list == null) return;
    await playSceneList(
      context,
      list: list,
      name: BrowseStrings.kindPlural(AppLocalizations.of(context), widget.kind),
      button: widget.listId,
      unchanged: _sameList(),
      sceneId: ref.read(browseListProvider(widget.listId)).itemAt(0)?.id,
    );
  }

  /// Whether this screen still shows the list, filters and order it shows
  /// now.
  bool Function() _sameList() {
    final BrowseListId id = widget.listId;
    final BrowseQuery query = ref.read(browseListProvider(id)).query;
    return () =>
        mounted &&
        widget.listId == id &&
        identical(ref.read(browseListProvider(id)).query, query);
  }

  /// The photo viewer on this list's first image, slideshow running
  /// (D260).
  void _slideshow() {
    final BrowseListState st = ref.read(browseListProvider(widget.listId));
    // The list on screen, also while a new order is still loading.
    final BrowseQuery query = ref
        .read(browseListProvider(widget.listId).notifier)
        .shownQuery;
    final Map<String, dynamic> filter =
        query.filterInput ?? const <String, dynamic>{};
    openImageViewer(
      context,
      ImageListRef(
        filter: filter.isEmpty ? null : filter,
        sort: query.sort,
        q: query.trimmedQ,
        perPage: st.perPage,
        imageId: st.itemAt(0)?.id,
      ),
      slideshow: true,
    );
  }

  /// This list and [item]'s position in it, for continuous playback
  /// (D27.1); null when the list can't be read as a queue.
  SceneInList? _inList(BrowseItem item) {
    final PlayListSource? list = ref
        .read(browseListProvider(widget.listId).notifier)
        .playListSource();
    final int? at = ref
        .read(browseListProvider(widget.listId))
        .pages
        ?.indexOfId(item.id);
    return list == null || at == null ? null : SceneInList(list, at);
  }

  /// A scene plays at once from its resume point, with this list after
  /// it (O-F7).
  void _play(BrowseItem item) =>
      SceneCardActions.play(context, ref, item.id, inList: _inList(item));

  /// Opens an item's page. A scene carries this list and its position,
  /// so Play there plays the list from it (D27.1 continuous playback).
  void _openDetail(BrowseItem item) {
    if (item.kind == BrowseKind.image) {
      _openImage(item);
      return;
    }
    if (item.kind == BrowseKind.scene) {
      SceneCardActions.openDetails(
        ref,
        item.id,
        item.title,
        inList: _inList(item),
      );
      return;
    }
    // In the stack shown now: a list opened by a "See all" in the Home
    // stack keeps its pages there (NAV-BUG-06).
    ref
        .read(navIntentsProvider)
        .push(entityLocation(ref, item.kind, item.id, title: item.title));
  }

  /// A marker on the wall plays its scene from the marker (O-F7).
  void _playMarker(BrowseItem item) {
    final String? scene = item.sceneId;
    if (scene == null) {
      _openDetail(item);
      return;
    }
    ref
        .read(navIntentsProvider)
        .push(AppRoutes.playerScene(scene, startSeconds: item.startSeconds));
  }

  /// A marker tile's "⋮" menu on the wall: its details.
  void _markerMenu(BrowseItem item) {
    final AppLocalizations l = AppLocalizations.of(context);
    unawaited(
      showBrowseSheet<void>(
        context,
        title: item.title,
        body: (BuildContext sheet) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            BrowseOptionRow(
              key: const ValueKey<String>('marker-menu-details'),
              label: l.sceneCardDetails,
              icon: Icons.info_outline_rounded,
              selected: false,
              onTap: () {
                Navigator.of(sheet).pop();
                _openDetail(item);
              },
            ),
            const SizedBox(height: StashTokens.space2),
          ],
        ),
      ),
    );
  }

  /// A gallery card's "⋮" menu: Details, Like (O-F24).
  void _galleryMenu(BrowseItem item) => unawaited(
    GalleryCardActions.showMenu(
      context,
      title: item.title,
      onDetails: () => _openDetail(item),
      likePost: GalleryCardActions.likePostOf(item),
    ),
  );

  /// The other kinds' card menus (D72.2 kind variants): performer,
  /// studio and tag cards, and image cards; none for the rest.
  void Function(BrowseItem)? _kindMenu(BrowseKind kind) => switch (kind) {
    BrowseKind.performer ||
    BrowseKind.studio ||
    BrowseKind.tag => (BrowseItem item) => unawaited(
      showEntityCardMenu(
        context,
        item: item,
        onDetails: () => _openDetail(item),
      ),
    ),
    BrowseKind.image => (BrowseItem item) => unawaited(
      showImageCardMenu(context, item: item, onOpen: () => _openImage(item)),
    ),
    _ => null,
  };

  void _sceneMenu(BrowseItem item) {
    final BrowsePlayListSource? list = ref
        .read(browseListProvider(widget.listId).notifier)
        .playListSource();
    final int? at = ref
        .read(browseListProvider(widget.listId))
        .pages
        ?.indexOfId(item.id);
    unawaited(
      SceneCardActions.showMenu(
        context,
        ref,
        sceneId: item.id,
        title: item.title,
        onDetails: () => _openDetail(item),
        likePost: SceneCardActions.likePostOf(item),
        rating100: item.rating100,
        onPlayFrom: list == null || at == null
            ? null
            : () => unawaited(
                playSceneList(
                  context,
                  list: list,
                  name: BrowseStrings.kindPlural(
                    AppLocalizations.of(context),
                    widget.kind,
                  ),
                  button: widget.listId,
                  unchanged: _sameList(),
                  index: at,
                  sceneId: item.id,
                ),
              ),
      ),
    );
  }

  /// An image opens the viewer on this list at the image's position, so
  /// swiping walks the list in its order (P3.1, D27).
  void _openImage(BrowseItem item) {
    final BrowseListState st = ref.read(browseListProvider(widget.listId));
    final int? at = st.pages?.indexOfId(item.id);
    final Map<String, dynamic> filter =
        st.query.filterInput ?? const <String, dynamic>{};
    openImageViewer(
      context,
      at == null
          ? ImageListRef.single(item.id)
          : ImageListRef(
              filter: filter.isEmpty ? null : filter,
              sort: st.query.sort,
              q: st.query.trimmedQ,
              perPage: st.perPage,
              index: at,
              imageId: item.id,
            ),
    );
  }

  void _onItem(BrowseItem item) {
    if (item.kind == BrowseKind.scene) {
      // A scene tap plays (O-F7).
      _play(item);
      return;
    }
    if (item.kind == BrowseKind.gallery) {
      // A gallery tap opens its images in the viewer (O-F24).
      GalleryCardActions.open(context, item.id);
      return;
    }
    if (item.kind == BrowseKind.marker &&
        ref.read(browseListProvider(widget.listId)).view ==
            BrowseViewMode.wall) {
      // A wall tile plays like a scene card (O-F7, C3).
      _playMarker(item);
      return;
    }
    _openDetail(item);
  }

  void _closePanels() => setState(() {
    _filterOpen = false;
    _foldersOpen = false;
  });

  // D39: the bottom bar auto-hides on this screen too.
  @override
  Widget build(BuildContext context) =>
      AutoHideBarsRegion(reserveBar: true, child: _page(context));

  Widget _page(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseKind kind = widget.kind;
    final BrowseListId list = widget.listId;
    final BrowseSource? source = ref.watch(browseSourceProvider);

    // The session can open after this page (cold start, restore).
    ref.listen<BrowseSource?>(browseSourceProvider, (
      BrowseSource? prev,
      BrowseSource? next,
    ) {
      if (next != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _start());
      }
    });

    if (list.isPreset) {
      // A preset list keeps its view state in this page's bucket.
      ref.listen<BrowseListState>(browseListProvider(list), (
        BrowseListState? prev,
        BrowseListState next,
      ) {
        if (next.started) {
          _presetSnapshot.value = jsonEncode(next.toSnapshot());
        }
      });
      final BrowseScrollMemory memory = ref.watch(browseScrollMemoryProvider);
      if (!identical(memory, _memory)) {
        _memory?.removeListener(_onScrollMemory);
        _memory = memory..addListener(_onScrollMemory);
      }
    }

    // D186: once the first page is in, open at the shelf's card.
    ref.listen<BrowseListState>(browseListProvider(list), (
      BrowseListState? prev,
      BrowseListState next,
    ) {
      final int? at = _pendingAt;
      if (at == null) return;
      if (next.phase != BrowsePhase.ready || next.isEmpty) {
        // A failed or empty first page has nothing to jump to.
        if (next.phase == BrowsePhase.error ||
            next.phase == BrowsePhase.ready) {
          _pendingAt = null;
          WidgetsBinding.instance.addPostFrameCallback((_) => _releaseReveal());
        }
        return;
      }
      _pendingAt = null;
      unawaited(_revealAt(list, at));
    });

    if (source == null) return BrowseNoSession(kind: kind);

    final Size size = MediaQuery.sizeOf(context);
    final WindowClass cls = classifyWindow(size);
    final bool compact = cls == WindowClass.compact;
    final bool expanded = cls == WindowClass.expanded;
    final bool tight = size.width < browseTightMediumWidth;
    final bool filterOpen = !compact && _filterOpen;
    final bool foldersOpen = !compact && _foldersOpen && !filterOpen;
    final bool folders = ref.watch(folderSidebarSupportedProvider(kind));
    final bool scenes = kind == BrowseKind.scene;
    final bool galleries = kind == BrowseKind.gallery;

    // Selection mode (C10): taps choose items; a new query clears the
    // choice; back leaves selection first.
    final BrowseSelection selection = ref.watch(browseSelectionProvider(list));
    ref.listen<int>(
      browseListProvider(list).select((BrowseListState s) => s.generation),
      (int? prev, int next) {
        if (prev != next) {
          ref.read(browseSelectionProvider(list).notifier).clear();
        }
      },
    );

    // The first page is in: the list (not the skeleton) can show (B6).
    final bool loaded = ref.watch(
      browseListProvider(list).select(
        (BrowseListState s) => s.phase == BrowsePhase.ready && !s.isEmpty,
      ),
    );
    // Row 2 of the two-row header floats over the results' top (D80.2):
    // [topInset] is the room they leave for it.
    final void Function(BrowseItem)? menu = scenes
        ? _sceneMenu
        : galleries
        ? _galleryMenu
        : _kindMenu(kind);
    Widget results(double topInset) => _revealGate(
      BrowseResults(
        key: _resultsKey(list),
        list: list,
        topInset: topInset,
        holdReveal: false,
        onOpen: _onItem,
        onDetails: scenes || galleries ? _openDetail : null,
        onMenu: menu,
        onWallMenu: scenes
            ? _sceneMenu
            : galleries
            ? _galleryMenu
            : kind == BrowseKind.marker
            ? _markerMenu
            : null,
        selection: selection.active ? selection.ids : null,
        onToggle: (BrowseItem i) =>
            ref.read(browseSelectionProvider(list).notifier).toggle(i.id),
      ),
      loaded: loaded,
      kind: kind,
      topInset: topInset,
      hasMenu: menu != null,
    );

    // The panel's top stays clear of the header's row 2 while it shows.
    Widget content(double topInset) => compact
        ? results(topInset)
        : BrowseFilterOverlay(
            open: filterOpen || foldersOpen,
            closeLabel: _foldersPanel ? l.browseFoldersClose : null,
            onClose: _closePanels,
            panel: Padding(
              padding: EdgeInsets.only(top: topInset),
              child: _foldersPanel
                  ? BrowseFolderPanel(
                      list: list,
                      width: expanded
                          ? browseFilterSidebarWidth
                          : browseFilterRailWidth,
                      onClose: _closePanels,
                    )
                  : BrowseFilterSidebar(
                      list: list,
                      width: expanded
                          ? browseFilterSidebarWidth
                          : browseFilterRailWidth,
                      onClose: _closePanels,
                    ),
            ),
            child: results(topInset),
          );

    // The header lays out the page: its row(s), then the results; the
    // selection bar takes its place while selecting (C10).
    final Widget page = BrowseHeaderBar(
      key: ValueKey<String>('controls-${kind.segment}'),
      body: (BuildContext _, double topInset) => content(topInset),
      selectionBar: selection.active
          ? BrowseSelectionBar(
              key: ValueKey<String>('selection-${kind.segment}'),
              list: list,
            )
          : null,
      pinControls: filterOpen || foldersOpen,
      list: list,
      inlineSearch: !compact && !tight,
      filterSelected: compact ? null : filterOpen,
      onFilter: compact
          ? () => showFilterSheet(context, ref, list)
          : () => setState(() {
              _filterOpen = !_filterOpen;
              _foldersOpen = false;
              _foldersPanel = false;
            }),
      // Folders (C8) open from "More": a sheet on phones, the
      // filter panel's overlay on tablets (O-F8, O-F15).
      onFolders: !folders
          ? null
          : compact
          ? () => showFolderSheet(context, ref, list)
          : () => setState(() {
              _foldersOpen = true;
              _foldersPanel = true;
              _filterOpen = false;
            }),
      onKind: _switchKind,
      showBack: ModalRoute.of(context)?.impliesAppBarDismissal ?? false,
      actions: <BrowseHeaderAction>[
        if (kind == BrowseKind.scene)
          BrowseHeaderAction(
            id: 'play-all',
            icon: Icons.play_arrow_rounded,
            glyphSize: 22,
            label: l.browsePlayAll,
            loading: ref.watch(playAllWaitingProvider) == widget.listId,
            onPressed: (ref.watch(browseListProvider(list)).count ?? 0) > 0
                ? () => unawaited(_playAll())
                : null,
          ),
        if (kind == BrowseKind.image)
          BrowseHeaderAction(
            id: 'slideshow',
            icon: Icons.slideshow_rounded,
            label: l.imageSlideshowStart,
            onPressed: (ref.watch(browseListProvider(list)).count ?? 0) > 0
                ? _slideshow
                : null,
          ),
      ],
    );

    return PopScope<Object?>(
      canPop: !selection.active,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) ref.read(browseSelectionProvider(list).notifier).exit();
      },
      child: Scaffold(body: page),
    );
  }
}
