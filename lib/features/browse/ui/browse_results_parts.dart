// The Browse list's chips (active filters, quick filters), inline retry
// and paging footer; split out of browse_results.dart by job (B2-10).
part of 'browse_results.dart';

/// Loading skeleton of the Tags dense list (D102.1): a stack of row-height
/// blocks, not the card grid other kinds show.
Widget _tagSkeleton(AppLocalizations l, String kindLabel, EdgeInsets pad) =>
    SliverPadding(
      padding: pad,
      sliver: SliverToBoxAdapter(
        child: SkeletonRegion(
          semanticLabel: l.browseLoading(kindLabel.toLowerCase()),
          child: Column(
            key: const ValueKey<String>('browse-skeleton'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < 14; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: StashTokens.space1),
                const SkeletonBox(height: StashTokens.minTouchTarget),
              ],
            ],
          ),
        ),
      ),
    );

/// Columns of the dense Tags list (D102.1 A): one on phones, and one per
/// [StashTokens.gridMinCardWidth] that fits on a tablet, at most three
/// (review r1 B4: 1366 dp shows three rows per line).
int _tagColumns(BuildContext context, double width) {
  final Size window = MediaQuery.sizeOf(context);
  if (window.shortestSide < WindowBreakpoints.medium) return 1;
  const double gap = StashTokens.cardGap;
  final int fit = ((width + gap) / (StashTokens.gridMinCardWidth + gap))
      .floor();
  return fit.clamp(1, 3);
}

/// The dense Tags list of [BrowseResultsState] (D102.1 A, D98.3): rows as
/// loaded, or side by side in up to three columns (B4); a slot whose page
/// is not in memory yet is a row-shaped skeleton (B8).
extension _TagListSliver on BrowseResultsState {
  Widget tagListSliver(
    BuildContext context,
    BrowseListState s,
    double width,
    Set<String>? chosen,
  ) {
    final int columns = _tagColumns(context, width);
    _columns = columns;
    _rowExtent = 0;
    if (columns <= 1) {
      return SliverList.builder(
        key: _itemsSliverKey,
        itemCount: s.length,
        itemBuilder: (BuildContext c, int i) => _tagItem(s, i, chosen),
      );
    }
    return SliverList.builder(
      key: _itemsSliverKey,
      itemCount: (s.length + columns - 1) ~/ columns,
      itemBuilder: (BuildContext c, int r) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int col = 0; col < columns; col++) ...<Widget>[
            if (col > 0) const SizedBox(width: StashTokens.cardGap),
            Expanded(child: _tagItem(s, r * columns + col, chosen)),
          ],
        ],
      ),
    );
  }

  Widget _tagItem(BrowseListState s, int i, Set<String>? chosen) {
    // The last line of a multi-column list can have empty cells.
    if (i >= s.length) return const SizedBox.shrink();
    _ctl.noteVisible(i);
    final BrowseItem? it = s.itemAt(i);
    if (it == null) {
      // Page not in memory (E5 window): fetched by noteVisible. The same
      // shape as a loaded row, so nothing jumps when it lands (B8).
      return _TagRowSkeleton(key: ValueKey<String>('row-slot-$i'));
    }
    if (chosen != null) {
      return BrowseItemTagRow(
        key: ValueKey<String>('row-${it.id}'),
        item: it,
        selectionMode: true,
        selected: chosen.contains(it.id),
        onTap: () => widget.onToggle?.call(it),
      );
    }
    return ForYouFoldable(
      key: ValueKey<String>('row-fold-${it.id}'),
      itemKey: forYouFoldKeyOf(it.kind.name, it.id),
      child: BrowseItemTagRow(
        key: ValueKey<String>('row-${it.id}'),
        item: it,
        onTap: () => widget.onOpen(it),
        onLongPress: _details(it),
        onMenu: _menu(it),
      ),
    );
  }
}

/// A dense Tags row before its page is loaded (B8): [BrowseItemTagRow]'s
/// frame and padding with skeleton blocks in place of the name (two
/// lines) and meta lines, so rows keep their height as pages arrive.
class _TagRowSkeleton extends StatelessWidget {
  const _TagRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme texts = Theme.of(context).textTheme;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final double meta = scaler.scale(
      (texts.labelSmall ?? const TextStyle()).fontSize ?? StashTokens.space3,
    );
    return Container(
      constraints: const BoxConstraints(minHeight: StashTokens.minTouchTarget),
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space4,
        vertical: StashTokens.space2,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: StashPalette.of(context).outlineVariant),
        ),
      ),
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SkeletonLines(lines: 2, style: texts.titleSmall),
            const SizedBox(height: StashTokens.space1),
            FractionallySizedBox(
              widthFactor: 0.4,
              child: SkeletonBox(height: meta),
            ),
          ],
        ),
      ),
    );
  }
}

/// Active filter chips (prototype `renderActive`): search text, each
/// criterion, the saved filter, and "Clear all". Only chips that were not
/// there before animate in.
class _ActiveChips extends ConsumerWidget {
  const _ActiveChips({
    required this.list,
    required this.gutter,
    this.hideText = false,
  });
  final BrowseListId list;

  /// Leave out the search-text chip; with nothing else active the row is
  /// empty, and "Clear all" clears only the criteria and saved filter.
  final bool hideText;
  BrowseKind get kind => list.kind;
  final double gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseQuery q = ref.watch(
      browseListProvider(list).select((BrowseListState s) => s.query),
    );
    if (!q.hasActive) return const SizedBox.shrink();
    if (hideText && q.criteria.isEmpty && q.savedFilterId == null) {
      return const SizedBox.shrink();
    }
    final BrowseController ctl = ref.read(browseListProvider(list).notifier);
    // B2-6 (COMPAT §3.2): criteria this server's filter input lacks (e.g.
    // scene custom fields on v0.30) are dropped before sending, so the
    // results are wider than the chips say; mark them and add a note.
    final ServerBrowseSupport support = ref.watch(serverBrowseSupportProvider);
    bool serverDrops(Criterion c) =>
        c.isSupported && !support.acceptsCriterion(kind.entity, c.id);
    final bool anyDropped = q.criteria.any(serverDrops);
    final List<Widget> chips = <Widget>[
      if (q.trimmedQ != null && !hideText)
        _EnterChip(
          key: ValueKey<String>('active-q:${q.trimmedQ}'),
          child: StashChip(
            icon: Icons.search_rounded,
            label: q.trimmedQ!,
            semanticLabel: l.browseChipSearch(q.trimmedQ!),
            small: true,
            onRemove: () => ctl.setSearch('', immediate: true),
            removeSemanticLabel: l.browseChipRemove(
              l.browseChipSearch(q.trimmedQ!),
            ),
          ),
        ),
      for (final Criterion c in q.criteria)
        _EnterChip(
          key: ValueKey<String>('active-c:${c.id}'),
          child: StashChip(
            icon: c.isSupported && !serverDrops(c)
                ? null
                : Icons.report_gmailerrorred_rounded,
            label: serverDrops(c)
                ? l.browseChipUnsupported(
                    BrowseStrings.criterionChip(l, kind, c),
                  )
                : BrowseStrings.criterionChip(l, kind, c),
            small: true,
            onRemove: () => ctl.removeCriterion(c.id),
            removeSemanticLabel: l.browseChipRemove(
              BrowseStrings.criterionChip(l, kind, c),
            ),
          ),
        ),
      if (q.savedFilterId != null)
        _EnterChip(
          key: ValueKey<String>('active-sf:${q.savedFilterId}'),
          child: StashChip(
            icon: Icons.bookmark_rounded,
            savedIcon: true,
            savedFilled: true,
            label: q.savedFilterName ?? q.savedFilterId!,
            semanticLabel: l.browseChipSaved(q.savedFilterName ?? ''),
            small: true,
            onRemove: ctl.clearSaved,
            removeSemanticLabel: l.browseChipRemove(
              l.browseChipSaved(q.savedFilterName ?? ''),
            ),
          ),
        ),
      StashButton(
        key: const ValueKey<String>('active-clear-all'),
        label: l.browseClearAll,
        variant: StashButtonVariant.text,
        size: StashButtonSize.small,
        onPressed: hideText ? ctl.clearCriteria : ctl.clearAll,
      ),
    ];
    final Widget wrap = Wrap(
      spacing: StashTokens.space2,
      runSpacing: StashTokens.space2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: chips,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, StashTokens.space2, gutter, 0),
      child: !anyDropped
          ? wrap
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                wrap,
                Padding(
                  padding: const EdgeInsets.only(top: StashTokens.space1),
                  child: Text(
                    l.browseFiltersServerUnsupported,
                    key: const ValueKey<String>('browse-server-dropped-note'),
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: StashPalette.of(context).textMuted),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Springs a chip in the first time it appears (prototype `chip-enter`);
/// rebuilding the row never replays it. Instant under reduced motion.
class _EnterChip extends StatefulWidget {
  const _EnterChip({super.key, required this.child});
  final Widget child;

  @override
  State<_EnterChip> createState() => _EnterChipState();
}

class _EnterChipState extends State<_EnterChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: StashTokens.durState,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.status == AnimationStatus.dismissed) {
      if (StashMotion.reduced(context)) {
        _c.value = 1;
      } else {
        _c.forward();
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: CurvedAnimation(parent: _c, curve: StashTokens.springPop),
    child: FadeTransition(opacity: _c, child: widget.child),
  );
}

/// Phone quick-filter rail (prototype `.quick-rail`).
class _QuickRail extends ConsumerWidget {
  const _QuickRail({required this.list, required this.gutter});
  final BrowseListId list;
  BrowseKind get kind => list.kind;
  final double gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseQuery q = ref.watch(
      browseListProvider(list).select((BrowseListState s) => s.query),
    );
    final BrowseController ctl = ref.read(browseListProvider(list).notifier);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(gutter, StashTokens.space2, gutter, 0),
      child: Row(
        children: <Widget>[
          for (final QuickChip chip in quickChips(kind))
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: StashTokens.space2,
              ),
              child: StashChip(
                key: ValueKey<String>('rail-${chip.id.name}'),
                label: BrowseStrings.quickChip(l, chip.id),
                selected: chip.isOn(q.filter),
                onSelected: (_) => ctl.setFilter(chip.toggle(q.filter)),
              ),
            ),
        ],
      ),
    );
  }
}

class _InlineRetry extends StatelessWidget {
  const _InlineRetry({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return Semantics(
      liveRegion: true,
      child: Row(
        children: <Widget>[
          Icon(
            Icons.error_outline_rounded,
            size: StashTokens.iconXs,
            color: p.dangerInk,
          ),
          const SizedBox(width: StashTokens.space2),
          Expanded(
            child: Text(message, style: TextStyle(color: p.textMuted)),
          ),
          StashButton(
            label: l.browseRetry,
            icon: Icons.refresh_rounded,
            variant: StashButtonVariant.text,
            size: StashButtonSize.small,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

/// Paging footer: loading-more spinner, load-more retry, end of list, and
/// "Showing X of Y" with scene totals plus "Jump to page".
class _Footer extends StatelessWidget {
  const _Footer({
    required this.kind,
    required this.state,
    required this.gutter,
    required this.onRetryMore,
    required this.onJump,
  });

  final BrowseKind kind;
  final BrowseListState state;
  final double gutter;
  final VoidCallback onRetryMore;
  final VoidCallback onJump;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final BrowseListState s = state;
    final int total = s.count ?? s.length;
    final List<String> line = <String>[
      l.browseShowing(
        BrowseStrings.number(l, s.length),
        BrowseStrings.number(l, total),
      ),
      if (kind == BrowseKind.scene && (s.totals?.durationSeconds ?? 0) > 0)
        BrowseStrings.duration(s.totals!.durationSeconds!),
      if (kind == BrowseKind.scene && (s.totals?.sizeBytes ?? 0) > 0)
        BrowseStrings.bytes(l, s.totals!.sizeBytes!),
    ];
    // D172 Q4 C: "Loading more" shows only once the next page takes
    // longer than 0.3 s, then stays at least 0.5 s; meanwhile the row
    // keeps its height.
    final Widget idle;
    if (s.moreFailure != null && isConnectivityFailure(s.moreFailure!)) {
      // D57.7–8: no note while the server can't be reached; the next page
      // loads when it answers (or on the next scroll).
      idle = const SizedBox(height: StashTokens.minTouchTarget);
    } else if (s.moreFailure != null) {
      idle = _InlineRetry(
        key: const ValueKey<String>('browse-more-failed'),
        message: l.browseLoadMoreFailed,
        onRetry: onRetryMore,
      );
    } else if (!s.hasMore) {
      idle = Center(
        key: const ValueKey<String>('browse-end'),
        child: Text(l.browseEndOfList, style: TextStyle(color: p.textMuted)),
      );
    } else {
      idle = const SizedBox(height: StashTokens.minTouchTarget);
    }
    final Widget status = SpinnerGate(
      loading: s.loadingMore,
      // D217: a list end's next page replaces the spinner at once (no hold).
      holdMinimum: false,
      waiting: const SizedBox(height: StashTokens.minTouchTarget),
      // D212: the delayed spinner alone; the words are its screen-reader label.
      spinner: Center(
        key: const ValueKey<String>('browse-loading-more'),
        child: StashSpinner(semanticLabel: l.browseLoadingMore),
      ),
      builder: (BuildContext context) => idle,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        gutter,
        StashTokens.space4,
        gutter,
        StashTokens.space6 + StashTokens.minTouchTarget,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          status,
          const SizedBox(height: StashTokens.space3),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: StashTokens.space3,
            children: <Widget>[
              Text(
                line.join(' · '),
                key: const ValueKey<String>('browse-showing'),
                style: TextStyle(color: p.textMuted),
              ),
              if (total > s.perPage)
                StashButton(
                  key: const ValueKey<String>('browse-jump'),
                  label: l.browseMenuJumpToPage,
                  variant: StashButtonVariant.text,
                  size: StashButtonSize.small,
                  onPressed: onJump,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The Images list as masonry (D114 Q2 B): each photo keeps its shape. Tile
/// heights come from [MasonryMemory]'s plan, worked out here in build from
/// sizes already loaded, so nothing lays out late (Feed B12/B13). A tile is
/// the wall tile: the photo, its menu button, long-press details, selection.
extension _MasonrySliver on BrowseResultsState {
  Widget _masonrySliver(
    BuildContext context,
    BrowseListState s,
    double width,
    double gutter,
    Set<String>? chosen,
  ) {
    final MediaGridLayout layout = MediaGridLayout.galleryOf(
      context,
      gridWidth: width,
    );
    // The shapes live with the list's controller (review r1 P2-1).
    final MasonryMemory memory = _ctl.masonry;
    final WindowedPages<BrowseItem>? pages = s.pages;
    if (pages != null) memory.observe(pages);
    final MasonryPlan plan = memory.plan(
      columns: layout.columns,
      width: width,
      gap: StashTokens.cardGap,
      count: s.length,
    );
    // A jump to a page lands on the plan's own top of the photo
    // ([revealIndex]); the average step is only a fallback.
    _plan = plan;
    _columns = 1;
    _masonryColumns = layout.columns;
    _rowExtent = plan.averageStep;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(gutter, StashTokens.space3, gutter, 0),
      sliver: MasonrySliverGrid(
        key: _itemsSliverKey,
        gridDelegate: MasonryGridDelegate(plan),
        delegate: SliverChildBuilderDelegate(childCount: s.length, (
          BuildContext c,
          int i,
        ) {
          _ctl.noteVisible(i);
          // D113.1: the tile below is the wall tile, whose picture is
          // item.imageUrl, the same URL the band warms.
          warmBuilt(s, i);
          final BrowseItem? it = s.itemAt(i);
          if (it == null) {
            // Page not in memory (E5 window): fetched by noteVisible; the
            // slot has the planned size, so nothing moves when it lands.
            return ExcludeSemantics(
              child: ClipRRect(
                key: ValueKey<String>('masonry-slot-$i'),
                borderRadius: const BorderRadius.all(
                  Radius.circular(WallLayout.radius),
                ),
                child: const MediaPlaceholder(),
              ),
            );
          }
          if (chosen != null) {
            return BrowseWallTile(
              key: ValueKey<String>('masonry-${it.id}'),
              item: it,
              selectionMode: true,
              selected: chosen.contains(it.id),
              onTap: () => widget.onToggle?.call(it),
            );
          }
          return ForYouFoldable(
            key: ValueKey<String>('masonry-fold-${it.id}'),
            itemKey: forYouFoldKeyOf(it.kind.name, it.id),
            child: BrowseWallTile(
              key: ValueKey<String>('masonry-${it.id}'),
              item: it,
              onTap: () => widget.onOpen(it),
              onLongPress: _details(it),
              onMenu: widget.onMenu == null ? null : () => _menu(it)?.call(),
              standUrl: _hold.urlAt(i),
            ),
          );
        }),
      ),
    );
  }
}

/// Jump to page in a one-column list of cards fitted to their text (D130
/// Q2 B). Cards differ in height, so [BrowseResultsState.revealIndex]'s
/// first jump is an estimate; each following frame moves by the cards
/// laid out, until item [index] is [inset] below the top (at most
/// [tries] frames).
extension _FittedReveal on BrowseResultsState {
  void _settleOn(int index, {int tries = 4, double inset = 0}) {
    if (tries <= 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final RenderObject? ro = _itemsSliverKey.currentContext
          ?.findRenderObject();
      if (ro is! RenderSliverMultiBoxAdaptor) return;
      final RenderBox? first = ro.firstChild;
      if (first == null) return;
      final double before = ro.constraints.precedingScrollExtent;
      final ScrollPosition pos = _scroll.position;
      void go(double offset) => _scroll.jumpTo(
        (offset - inset).clamp(0, pos.maxScrollExtent).toDouble(),
      );
      RenderBox last = first;
      for (RenderBox? ch = first; ch != null; ch = ro.childAfter(ch)) {
        if (ro.indexOf(ch) == index) {
          go(before + ro.childScrollOffset(ch)!);
          return;
        }
        last = ch;
      }
      // Not laid out yet: step by the average height of the cards that
      // are, then look again next frame.
      final int a = ro.indexOf(first);
      final int b = ro.indexOf(last);
      final double top = ro.childScrollOffset(first)!;
      final double end = ro.childScrollOffset(last)! + last.size.height;
      final double avg = (end - top) / (b - a + 1);
      go(
        index > b
            ? before + end + (index - b - 1) * avg
            : before + top - (a - index) * avg,
      );
      WidgetsBinding.instance.scheduleFrame();
      _settleOn(index, tries: tries - 1, inset: inset);
    });
  }
}

/// The Browse list's loading look (D172), split out by job.
extension _BrowseSkeleton on BrowseResultsState {
  /// Loading with nothing to show: the skeleton grid in the real grid's
  /// geometry (rows for Tags, D102.1: the dense list has no cards to
  /// skeleton). Enough cards to cover a tall screen; the sliver builds
  /// only the visible ones.
  Widget _skeleton(
    BuildContext context,
    AppLocalizations l,
    double width,
    double gutter,
  ) {
    final String kindLabel = BrowseStrings.kindPlural(l, widget.kind);
    final EdgeInsets pad = EdgeInsets.fromLTRB(
      gutter,
      StashTokens.space3,
      gutter,
      StashTokens.space3,
    );
    if (widget.kind == BrowseKind.tag) {
      return _tagSkeleton(l, kindLabel, pad);
    }
    final SliverGridDelegate d = _delegate(context, width, record: false);
    return SliverPadding(
      padding: pad,
      sliver: SliverToBoxAdapter(
        child: SkeletonRegion(
          semanticLabel: l.browseLoading(kindLabel.toLowerCase()),
          child: GridView.builder(
            key: const ValueKey<String>('browse-skeleton'),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: d,
            itemCount: _skeletonCards(context, width),
            itemBuilder: (BuildContext c, int i) => SkeletonMediaCard(
              kind: widget.kind.mediaKind,
              portrait: widget.kind.portraitCard,
            ),
          ),
        ),
      ),
    );
  }

  /// Skeleton cards for one screen: six on a phone (as before), a full
  /// screen of rows on wider grids (D172: the loading look has the
  /// list's size). The grid is shrink-wrapped, so this stays small.
  int _skeletonCards(BuildContext context, double width) {
    final int columns = math.max(
      1,
      ((width + StashTokens.cardGap) /
              (StashTokens.gridMinCardWidth + StashTokens.cardGap))
          .floor(),
    );
    return math.max(6, columns * 3);
  }
}
