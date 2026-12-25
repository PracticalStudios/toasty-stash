// The selected Home chip's scrolling list and refresh actions.
part of 'home_root_screen.dart';

/// The selected chip's list: loading, error and empty states of its own,
/// then the YouTube-style list (D28: 1 per row on phones, 2 on tablets,
/// more in landscape) that grows as the end comes near. Pull to refresh
/// works on every chip, subject to the gesture setting (D210).
class HomeChipList extends ConsumerStatefulWidget {
  const HomeChipList({
    super.key,
    required this.chipId,
    required this.spec,
    required this.top,
    required this.onOffset,
    this.toTop = 0,
    this.forYouRetap = 0,
    this.shownAt = 0,
    this.initialOffset,
    this.onRestored,
    this.onKeep,
  });

  final String chipId;

  /// The row; null for "For you".
  final HomeRowSpec? spec;

  /// Space above the list (status bar + chip bar).
  final double top;
  final int toTop;

  /// D141: a short press on the already selected For you chip.
  final int forYouRetap;

  /// Changes each time Home enters this chip: a row list kept alive by
  /// the chip switch starts at its top again (D47; For you keeps its
  /// place).
  final int shownAt;
  final double? initialOffset;
  final VoidCallback? onRestored;
  final ValueChanged<double> onOffset;

  /// Every scroll offset of the list, at once (the chip's kept place).
  final ValueChanged<double>? onKeep;

  static Key listKey(String chip) => ValueKey<String>('home-scroll-$chip');

  /// How close to the end the next page is read (px).
  static const double loadAhead = 1200;

  @override
  ConsumerState<HomeChipList> createState() => _HomeChipListState();
}

class _HomeChipListState extends ConsumerState<HomeChipList> {
  /// D84.15: a rotation keeps the card at the top of the list. Cards are
  /// followed by key: For you rows regroup with the column count.
  final AnchoredScrollController _scroll = AnchoredScrollController(
    isItemKey: (Key key) =>
        key is ValueKey<String> && key.value.startsWith('home-card-'),
  );

  /// D73: the shell pings this on a Home re-tap; the list jumps to top at
  /// once, in the tap handler itself, with no animation and no reload.
  late final HomeRetapController _retap;

  /// The row's items sliver, for the position counter (D52.10).
  final GlobalKey _items = GlobalKey();
  Timer? _flush;
  bool _restored = false;
  int? _generation;

  /// This chip list's fold surface (D85.5); a refresh clears its folds.
  final Object _foldOwner = ForYouFoldSurface.newOwner();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _retap = ref.read(homeRetapProvider)..addListener(_jumpToTop);
  }

  @override
  void didUpdateWidget(HomeChipList old) {
    super.didUpdateWidget(old);
    if (widget.spec == null && old.forYouRetap != widget.forYouRetap) {
      if (_scroll.hasClients && _scroll.offset > 0) {
        unawaited(
          _scroll.animateTo(
            0,
            duration: StashMotion.of(context, StashTokens.durPush),
            curve: StashTokens.easeSheet,
          ),
        );
      } else {
        // Updating a widget happens during build. Refresh changes providers,
        // so start it after the frame instead of modifying them mid-build.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_refresh(dropPrefetched: false));
        });
      }
    }
    if (old.shownAt != widget.shownAt &&
        widget.onKeep == null &&
        _scroll.hasClients) {
      _scroll.jumpTo(0);
    }
    if (old.toTop != widget.toTop && _scroll.hasClients) {
      unawaited(
        _scroll.animateTo(
          0,
          duration: StashMotion.of(context, StashTokens.durPush),
          curve: StashTokens.easeSheet,
        ),
      );
    }
  }

  @override
  void dispose() {
    _retap.removeListener(_jumpToTop);
    _flush?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  /// A Home re-tap: straight to the top, no animation (D73).
  void _jumpToTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  NotifierProvider<HomeListNotifier, HomeListState> get _provider =>
      widget.spec == null
      ? homeForYouProvider
      : homeRowListProvider(widget.spec!);

  HomeListNotifier get _list => ref.read(_provider.notifier);

  void _onScroll() {
    if (!_scroll.hasClients) return;
    widget.onKeep?.call(_scroll.offset);
    if (!_scroll.position.hasContentDimensions) return;
    if (_scroll.position.extentAfter < HomeChipList.loadAhead) {
      unawaited(_list.loadMore());
    }
    if (_flush?.isActive ?? false) return;
    _flush = Timer(const Duration(milliseconds: 250), () {
      if (mounted && _scroll.hasClients) widget.onOffset(_scroll.offset);
    });
  }

  /// [dropPrefetched] false: a re-tap on For you at its top refreshes this
  /// list only; the other chips' prefetched pages and the round's cap stay.
  Future<void> _refresh({bool dropPrefetched = true}) async {
    StashHaptics.light();
    final AppLocalizations l = AppLocalizations.of(context);
    // D85.5: the placeholders of the old list go with it.
    ref.read(forYouFoldsProvider.notifier).clearSurface(_foldOwner);
    // D129: the user's pull on For you brings the index up to date now
    // (other list restarts respect its 2-minute cooldown).
    if (widget.spec == null) {
      final FeedIndexBackground? bg = ref.read(feedIndexBackgroundProvider);
      if (bg != null) unawaited(bg.request(FeedBuildTrigger.refresh));
    }
    // D210 / review B1: a row's total is memoized per query until the browse
    // counts are dropped. A pull must drop it, or a row that gained items from
    // a scan keeps its old total and stops paging early. For you reads no
    // browse counts (its feed has no total), so only row chips do this.
    if (widget.spec != null) {
      ref.read(browseSourceProvider)?.invalidateCounts();
      // D210: a pull refreshes the library book's numbers too.
      unawaited(
        ref.read(libraryCountsProvider.notifier).refresh(dropCounts: false),
      );
    }
    // The prefetched shelf pages are older than this pull: dropped and read
    // again one at a time by the prefetcher, after the user's own reads. (Not
    // on the re-tap of For you: that one refreshes For you only.)
    if (dropPrefetched) homeDropPrefetched(ref);
    final Failure? f = await _list.refresh();
    // D57.7-8: an unreachable server keeps what is shown, quietly, and a
    // load that was dropped instead of answered (the session closed, a
    // newer refresh took over) is not a failure of this list at all. Only
    // a real server error — 5xx, a GraphQL error, a rejected API key — is
    // worth interrupting the owner for.
    if (f != null &&
        !isConnectivityFailure(f) &&
        !isCancelledRead(f) &&
        mounted) {
      showStashToast(context, message: l.homeRefreshFailed);
    }
  }

  void _afterBuild(HomeListState s) {
    final double? offset = widget.initialOffset;
    final bool restore = !_restored && offset != null && s.items.isNotEmpty;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      // Built but not laid out (a page of the Home stack covers Home at
      // start or restore, NAV-BUG-08): try again on a later frame.
      if (!_scroll.position.hasContentDimensions) {
        _afterBuild(s);
        return;
      }
      if (restore) {
        _restored = true;
        _scroll.jumpTo(math.min(offset, _scroll.position.maxScrollExtent));
        widget.onRestored?.call();
      }
      // A short list: read on until it fills the screen.
      if (s.phase == HomeListPhase.ready &&
          _scroll.position.extentAfter < HomeChipList.loadAhead) {
        unawaited(_list.loadMore());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final HomeListState s = ref.watch(_provider);
    // D85.5: a list replaced under the user (a For you style switch, a
    // sort change) starts without the old placeholders.
    ref.listen<int>(
      _provider.select((HomeListState s) => s.generation),
      (int? before, int now) =>
          ref.read(forYouFoldsProvider.notifier).clearSurface(_foldOwner),
    );
    if (_generation != null && s.generation != _generation && !s.keepScroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
      });
    }
    _generation = s.generation;
    _afterBuild(s);
    // Owner 2026-10-18: on a cold start the splash waits for For you to
    // show the saved cards, or its loading look when nothing is saved.
    if (widget.spec == null &&
        s.phase == HomeListPhase.loading &&
        s.savedChecked) {
      LaunchReveal.readyAfterFrame('home-loading');
    }
    final HomeRowSpec? spec = widget.spec;
    final String title = spec == null
        ? l.forYouLabel
        : HomeStrings.rowTitle(l, spec);
    // D210 (replaces D34's pull rule): pull to refresh works on every Home
    // chip, "Recently added" rows included; only the gesture setting decides.
    final bool pullAllowed = ref.watch(
      gesturePreferencesProvider.select(
        (GesturePreferences g) => g.pullToRefresh,
      ),
    );
    final double width = MediaQuery.sizeOf(context).width;
    final double gutter = StashTokens.contentGutter(width);
    final bool menus = spec == null || cardHasMenu(spec.kind);
    // D97.1: a gallery row is the portrait 2:3 card grid (2 per row on
    // phones), like every other gallery grid.
    final bool gallery = spec?.kind == BrowseKind.gallery;
    Widget grid(int count, IndexedWidgetBuilder item) => SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      // Built again only when the width changes, not per scrolled frame.
      sliver: SliverWidthBuilder(
        // D130 Q2 B: one column fits each card to its text.
        builder: (BuildContext c, double crossAxisExtent) => mediaCardSliver(
          gridDelegate: gallery
              ? galleryGridDelegate(c, width: crossAxisExtent, hasMenu: menus)
              : mediaGridDelegate(c, width: crossAxisExtent, hasMenu: menus),
          itemCount: count,
          itemBuilder: item,
        ),
      ),
    );
    // Image rows keep the 1b card (D51.3); galleries are the D97.1
    // portrait 2:3 card now.
    final bool recent = spec != null && RecentRowCard.usedFor(spec.kind);
    // D172: the loading look, shaped like the list (the same top lines
    // and card geometry), shown by the reveal until the visible cards are
    // ready.
    final Widget skeletonBody = recent
        ? RecentRowCard.sliver(
            gutter: gutter,
            // Enough rows to fill a tall screen (only the visible ones
            // are built), so the loading look has the list's size.
            count: 6,
            item: (BuildContext c, int i, double w) => RecentRowSkeleton(
              key: i == 0 ? const ValueKey<String>('home-loading') : null,
              width: w,
            ),
          )
        : grid(
            12,
            (BuildContext c, int i) => SkeletonMediaCard(
              key: i == 0 ? const ValueKey<String>('home-loading') : null,
              kind: (spec?.kind ?? BrowseKind.scene).mediaKind,
              portrait: gallery,
            ),
          );
    final Widget? body = switch (s.phase) {
      HomeListPhase.loading => null,
      HomeListPhase.error => SliverFillRemaining(
        child: _Centered(
          child: _HomeListError(
            failure: s.failure ?? const UnknownFailure(''),
            title: spec == null
                ? l.homeForYouErrorTitle
                : l.homeRowFailed(title),
            onRetry: _list.retry,
          ),
        ),
      ),
      HomeListPhase.empty => SliverFillRemaining(
        child: _Centered(
          child: spec == null
              ? StateBlock(
                  key: const ValueKey<String>('home-empty-foryou'),
                  kind: StateBlockKind.empty,
                  icon: Icons.auto_awesome_outlined,
                  title: l.homeForYouEmptyTitle,
                  message: l.homeForYouEmptyBody,
                )
              : StateBlock(
                  key: ValueKey<String>('home-empty-${widget.chipId}'),
                  kind: StateBlockKind.empty,
                  icon: Icons.view_agenda_outlined,
                  title: l.homeRowEmptyTitle(title),
                  message: l.homeRowEmptyBody,
                  actionLabel: l.homeCustomizeButton,
                  onAction: () => showFrontPageEditor(context, ref),
                ),
        ),
      ),
      HomeListPhase.ready when spec == null => ForYouSliver(
        state: s,
        gutter: gutter,
      ),
      HomeListPhase.ready when recent => RecentRowCard.sliver(
        gutter: gutter,
        count: s.length,
        item: (BuildContext c, int i, double w) => _card(s, i, width: w),
      ),
      HomeListPhase.ready => grid(
        s.length,
        (BuildContext c, int i) => _card(s, i),
      ),
    };
    final Widget list = CustomScrollView(
      key: HomeChipList.listKey(widget.chipId),
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: SizedBox(height: widget.top + HomeChipBar.listTopGap),
        ),
        // D77 paused signal A: a quiet line that scrolls away.
        if (spec == null)
          SliverToBoxAdapter(
            child: ForYouPausedLine(
              padding: EdgeInsetsDirectional.fromSTEB(
                gutter,
                0,
                gutter - StashTokens.space2,
                StashTokens.space1,
              ),
            ),
          ),
        // D195 Q3 A: For you's plain pick says so while the first copy runs.
        if (spec == null)
          SliverToBoxAdapter(
            child: ForYouNotPersonalizedLine(
              padding: EdgeInsetsDirectional.fromSTEB(
                gutter,
                0,
                gutter,
                StashTokens.space2,
              ),
            ),
          ),
        // D85.4 moved-server recovery: the same quiet-line style, only
        // when a locked Stash answered at another address. On every Home
        // chip, not only For you (D89.4, review m7).
        SliverToBoxAdapter(
          child: MovedServerOfferLine(
            padding: EdgeInsetsDirectional.fromSTEB(
              gutter,
              0,
              gutter - StashTokens.space2,
              StashTokens.space1,
            ),
          ),
        ),
        // D172 Q2 B / Q5 C: the visible cards appear as a unit (text with
        // pictures, at most 0.5 s after the data) and fade in over the
        // skeleton (Q3 C, 260 ms); cards further down fill in on their own.
        LoadReveal.sliver(
          placeholder: skeletonBody,
          // The cold start's splash leaves once For you shows (no-op later).
          onShown: widget.spec == null
              ? () => LaunchReveal.ready('home-foryou')
              : null,
          child: body == null ? null : KeyedSubtree(key: _items, child: body),
        ),
        if (s.phase == HomeListPhase.ready)
          SliverToBoxAdapter(
            child: _ListEnd(
              chipId: widget.chipId,
              state: s,
              onRetry: _list.retry,
            ),
          ),
        SliverToBoxAdapter(
          child: SizedBox(height: MediaQuery.paddingOf(context).bottom),
        ),
      ],
    );
    final Widget out = SkeletonRegion(
      semanticLabel: l.homeLoading,
      active: s.phase == HomeListPhase.loading,
      child: list,
    );
    final Widget refreshable = !pullAllowed
        ? out
        : RefreshIndicator(
            key: ValueKey<String>('home-refresh-${widget.chipId}'),
            onRefresh: _refresh,
            edgeOffset: widget.top,
            notificationPredicate: (ScrollNotification n) =>
                n.depth == 0 && s.phase != HomeListPhase.loading,
            child: out,
          );
    // D52.10: row chips count "40 / 10,000" while scrolling (the row's
    // server total); For you has no total and no counter.
    final Widget content = spec == null
        ? refreshable
        : PositionCounter(
            total: s.phase == HomeListPhase.ready &&
                    !s.shownForYou &&
                    s.query?.sort.key != forYouSortKey
                ? s.total
                : null,
            sliverKey: _items,
            child: refreshable,
          );
    // D85.5: this list's fold placeholders go when it is left and entered
    // again or refreshed (one surface per chip list).
    return ForYouFoldSurface(owner: _foldOwner, child: content);
  }

  /// A row chip's card (For you draws its own list: [ForYouSliver]); a
  /// 1b tile [width] wide in a gallery or image row. No Like in its menu
  /// on Home (D45.1).
  Widget _card(HomeListState s, int i, {double? width}) {
    final HomeRowSpec spec = widget.spec!;
    final BrowseItem? kept = s.itemAt(i);
    if (kept == null) {
      // A position whose card was dropped (B2-4): the row reads it again;
      // meanwhile a still placeholder keeps its place.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_list.reviveHead());
      });
      final Key key = ValueKey<String>('home-dropped-${widget.chipId}-$i');
      return width != null
          ? RecentRowSkeleton(key: key, width: width, breathing: false)
          : SkeletonMediaCard(
              key: key,
              kind: spec.kind.mediaKind,
              portrait: spec.kind == BrowseKind.gallery,
            );
    }
    final BrowseItem item = kept;
    final Key key = ValueKey<String>(
      'home-card-${widget.chipId}-${item.kind.segment}-${item.id}',
    );
    // A row sorted by For you has no server order to play on from a card
    // (total 0: no play queue of the row's server list, which would start
    // at the wrong scene).
    final bool forYou = s.shownForYou || s.query?.sort.key == forYouSortKey;
    final ItemInList card = ItemInList(
      item: item,
      query: s.query ?? spec.query,
      index: i,
      total: forYou ? 0 : s.total ?? s.length,
    );
    if (width != null) {
      return RecentRowCard(key: key, card: card, width: width);
    }
    // D85.5: only For you surfaces fold the other cards of a Never show
    // entity; a Home row folds the acted-on card alone (as before R70).
    return ForYouFoldable(
      itemKey: forYouFoldKeyOf(item.kind.name, item.id),
      child: HomeRowCard(
        key: key,
        card: card,
        stack: ItemStack.home,
        likes: false,
      ),
    );
  }
}
