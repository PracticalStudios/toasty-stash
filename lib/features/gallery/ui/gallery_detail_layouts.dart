part of 'gallery_detail_view.dart';

/// Gallery detail: the one-column (phone, medium) and the expanded
/// layouts.
extension _GalleryDetailLayouts on _GalleryDetailViewState {
  /// This gallery's header height (cover card plus the column beside it)
  /// at this window width and text size, when it was seen before; null:
  /// the skeleton uses its default stand-in (D172).
  double? _expectedHeaderHeight() => ref
      .read(loadShapeProvider)
      .recall(
        LoadShapeMemory.galleryHeader(
          widget.id,
          MediaQuery.sizeOf(context).width,
          MediaQuery.textScalerOf(context).scale(1),
        ),
      );

  /// After this frame, remembers the laid-out header's height for the next
  /// skeleton of this gallery when it changed (key or height); O(1), no
  /// rebuild. The height follows the title's lines, the performers and the
  /// studio, which a skeleton cannot know. A window resized by dragging
  /// gives a new width key every frame: a key replaced within 300 ms of
  /// being written is forgotten, so one drag keeps one entry (as the
  /// channel pages do).
  void _rememberHeaderHeight() {
    final String key = LoadShapeMemory.galleryHeader(
      widget.id,
      MediaQuery.sizeOf(context).width,
      MediaQuery.textScalerOf(context).scale(1),
    );
    WidgetsBinding.instance.addPostFrameCallback((Duration now) {
      if (!mounted) return;
      final RenderObject? r = _heroBox.currentContext?.findRenderObject();
      if (r is! RenderBox || !r.hasSize) return;
      final double h = r.size.height;
      if (h <= 0 || (key == _headerKey && h == _headerHeight)) return;
      final LoadShapeMemory memory = ref.read(loadShapeProvider);
      final String? before = _headerKey;
      if (before != null &&
          before != key &&
          now - _headerAt < const Duration(milliseconds: 300)) {
        memory.forget(before);
      }
      memory.remember(key, h);
      _headerKey = key;
      _headerHeight = h;
      _headerAt = now;
    });
  }

  /// The header, keyed so its height can be measured.
  Widget _hero(GalleryDetail d, GalleryActions actions, bool rounded) =>
      KeyedSubtree(
        key: _heroBox,
        child: GalleryHero(detail: d, actions: actions, rounded: rounded),
      );

  Widget _identity(
    AppLocalizations l,
    GalleryDetail d,
    GalleryActions actions,
  ) => GalleryIdentity(detail: d, actions: actions);

  /// D83.7: the one-line summary line and, expanded in place, every
  /// detail section under it.
  Widget _detailsPanel(
    AppLocalizations l,
    GalleryDetail d,
    GalleryActions actions,
    double gutter,
  ) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(
      gutter,
      StashTokens.space4,
      gutter,
      0,
    ),
    child: GalleryDetailsPanel(
      summary: galleryDetailsSummary(l, d),
      gutter: gutter,
      open: ref.watch(galleryDetailsOpenProvider).contains(widget.id),
      onToggle: () =>
          ref.read(galleryDetailsOpenProvider.notifier).toggle(widget.id),
      body: _gallerySections(
        l,
        d,
        actions,
        gutter,
        moreOpen: _moreOpen.value,
        performersAnchor: _performersAnchor,
        onToggleMore: () =>
            _rebuildWith(() => _moreOpen.value = !_moreOpen.value),
      ),
    ),
  );

  /// The grid's sort bubble (D72.4): the current order, named by the sort
  /// actually in effect (D31 fallback), opening the anchored sort window.
  Widget _sortBubble(
    AppLocalizations l,
    GalleryActions actions,
    ImagePagedList images,
  ) {
    final SortSpec current = images.list.sort;
    final (bool serverOrder, SortSpec effective) = _effectiveSort(current);
    return GallerySortBubble(
      key: const ValueKey<String>('gallery-images-sort'),
      label: serverOrder
          ? l.browseSortServerDefault
          : gallerySortBubbleText(l, effective),
      semanticLabel: serverOrder
          ? l.browseSortButton(l.browseSortServerDefault)
          : gallerySortBubbleSemantics(l, effective),
      onTap: actions.sortImages,
    );
  }

  /// The sort actually in effect for [current] (D31 fallback) and whether
  /// the server's own order is used instead.
  (bool, SortSpec) _effectiveSort(SortSpec current) {
    final String? key = ref
        .watch(serverBrowseSupportProvider)
        .sortInEffect(FilterEntity.image, current.key);
    final bool serverOrder = key == null;
    return (
      serverOrder,
      serverOrder || key == current.key
          ? current
          : SortSpec(key, current.direction, randomSeed: current.randomSeed),
    );
  }

  /// The sort bubble's text as the grid header will show it, for the
  /// skeleton's hidden stand-in (the bubble's width decides how the
  /// header's title wraps at large text sizes).
  String _expectedSortLabel(AppLocalizations l) {
    final (bool serverOrder, SortSpec effective) = _effectiveSort(
      _images?.list.sort ?? _gridSort,
    );
    return serverOrder
        ? l.browseSortServerDefault
        : gallerySortBubbleText(l, effective);
  }

  List<Widget> _grid(
    AppLocalizations l,
    GalleryActions actions,
    ImagePagedList? images,
    double gutter,
  ) => images == null
      ? const <Widget>[]
      : galleryImagesSlivers(
          context: context,
          images: images,
          actions: actions,
          sortControl: _sortBubble(l, actions, images),
          gutter: gutter,
          serverBack: ref.watch(serverBackCountProvider),
        );

  /// Phone and medium: hero + identity (side by side when wide enough),
  /// sections, then the images grid.
  Widget _column(
    AppLocalizations l,
    GalleryDetail d,
    GalleryActions actions,
    ImagePagedList? images,
    double width,
    double gutter,
  ) {
    final bool compact = windowClassOf(context) == WindowClass.compact;
    final bool side =
        width >=
        (compact
            ? GalleryLayout.compactSideBySideMinWidth
            : GalleryLayout.sideBySideMinWidth);
    final bool rounded = side || !compact;
    final Widget hero = _hero(d, actions, rounded);
    final Widget identity = _identity(l, d, actions);
    final Widget top = side
        ? Padding(
            padding: EdgeInsets.fromLTRB(gutter, gutter, gutter, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(flex: GalleryLayout.heroFlex, child: hero),
                const SizedBox(width: StashTokens.space5),
                Expanded(flex: GalleryLayout.identityFlex, child: identity),
              ],
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (rounded)
                Padding(
                  padding: EdgeInsets.fromLTRB(gutter, gutter, gutter, 0),
                  child: hero,
                )
              else
                hero,
              Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  StashTokens.space4,
                  gutter,
                  0,
                ),
                child: identity,
              ),
            ],
          );
    return PositionCounter(
      total: _imagesTotal(images),
      child: RefreshIndicator(
        key: const ValueKey<String>('gallery-refresh'),
        onRefresh: _refresh,
        child: CustomScrollView(
          key: PageStorageKey<String>('gallery-column-${widget.id}'),
          restorationId: 'gallery-column-${widget.id}',
          physics: const AlwaysScrollableScrollPhysics(),
          // R64: a screen of rows above and below is built ahead, so the
          // next rows' thumbnails load before they scroll in.
          scrollCacheExtent: galleryScrollCacheExtent,
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: KeyedSubtree(
                key: const ValueKey<String>('gallery-detail-column'),
                child: top,
              ),
            ),
            SliverToBoxAdapter(child: _detailsPanel(l, d, actions, gutter)),
            ..._grid(l, actions, images, gutter),
            const SliverToBoxAdapter(
              child: SizedBox(height: StashTokens.space6),
            ),
          ],
        ),
      ),
    );
  }

  /// The images' server total for the position counter (D52.10); none
  /// until the first page answered.
  int? _imagesTotal(ImagePagedList? images) =>
      images != null && images.phase == ImageListPhase.ready
      ? images.count
      : null;

  /// Expanded: identity pane with the sections + the images grid.
  Widget _expanded(
    AppLocalizations l,
    GalleryDetail d,
    GalleryActions actions,
    ImagePagedList? images,
  ) {
    final StashPalette p = StashPalette.of(context);
    const double gutter = StashTokens.gutterRoomy;
    return Row(
      key: const ValueKey<String>('gallery-detail-expanded'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          width: GalleryLayout.identityPaneWidth,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: BorderDirectional(
                end: BorderSide(color: p.outlineVariant),
              ),
            ),
            child: ListView(
              key: PageStorageKey<String>('gallery-identity-${widget.id}'),
              restorationId: 'gallery-identity-${widget.id}',
              padding: const EdgeInsets.only(bottom: StashTokens.space6),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(gutter),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _hero(d, actions, true),
                      const SizedBox(height: StashTokens.space4),
                      _identity(l, d, actions),
                    ],
                  ),
                ),
                _detailsPanel(l, d, actions, gutter),
              ],
            ),
          ),
        ),
        Expanded(
          child: PositionCounter(
            total: _imagesTotal(images),
            child: RefreshIndicator(
              key: const ValueKey<String>('gallery-refresh'),
              onRefresh: _refresh,
              child: CustomScrollView(
                key: PageStorageKey<String>('gallery-grid-${widget.id}'),
                restorationId: 'gallery-grid-${widget.id}',
                physics: const AlwaysScrollableScrollPhysics(),
                scrollCacheExtent: galleryScrollCacheExtent,
                slivers: <Widget>[
                  ..._grid(l, actions, images, gutter),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: StashTokens.space6),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The gallery's sections before the images grid (description, chips,
/// chapters, scenes, details, file info, links, More), empty ones left
/// out. The look follows the image viewer's details sheet (O-F36): sheet
/// headers, wrapping [StashChip]s and label / value fact rows.
List<Widget> _gallerySections(
  AppLocalizations l,
  GalleryDetail d,
  GalleryActions actions,
  double gutter, {
  required bool moreOpen,
  required VoidCallback onToggleMore,
  Key? performersAnchor,
}) {
  final String about = (d.details ?? '').trim();
  final Map<String, dynamic> custom = d.customFields;
  final List<String> keys = custom.keys.toList()..sort();
  final List<SceneFact> files = galleryFileFacts(l, d);
  return <Widget>[
    GalleryMetaChips(detail: d, actions: actions),
    if (about.isNotEmpty)
      GalleryInfoSection(
        key: const ValueKey<String>('gallery-about'),
        title: l.sceneSectionAbout,
        gutter: gutter,
        child: EntityAbout(text: about),
      ),
    if (d.card.performers.isNotEmpty)
      KeyedSubtree(
        key: performersAnchor,
        child: GalleryChipSection(
          key: const ValueKey<String>('gallery-section-performers'),
          title: l.sceneSectionPerformers,
          kind: BrowseKind.performer,
          items: <EntityRef>[
            for (final PerformerRef r in d.card.performers)
              EntityRef(id: r.id, name: r.name),
          ],
          actions: actions,
          gutter: gutter,
        ),
      ),
    // Tags: the chips, then "+ Add tag" (D93 1 C); an untagged gallery still
    // shows the section when it can be tagged.
    Consumer(
      builder: (BuildContext _, WidgetRef ref, Widget? _) {
        if (d.card.tags.isEmpty && !canEditTags(ref)) {
          return const SizedBox.shrink();
        }
        return GalleryChipSection(
          key: const ValueKey<String>('gallery-section-tags'),
          title: l.sceneSectionTags,
          kind: BrowseKind.tag,
          items: d.card.tags,
          actions: actions,
          gutter: gutter,
          galleryId: d.card.id,
        );
      },
    ),
    if (d.chapters.isNotEmpty)
      GalleryInfoSection(
        key: const ValueKey<String>('gallery-chapters'),
        title: l.galleryChapters,
        gutter: gutter,
        child: GalleryChapters(chapters: d.chapters, actions: actions),
      ),
    if (d.scenes.isNotEmpty)
      GalleryScenesShelf(scenes: d.scenes, actions: actions),
    GalleryInfoSection(
      key: const ValueKey<String>('gallery-facts'),
      title: l.sceneSectionDetails,
      gutter: gutter,
      child: SceneFactList(facts: galleryFacts(l, d)),
    ),
    if (files.isNotEmpty)
      GalleryInfoSection(
        key: const ValueKey<String>('gallery-files'),
        title: l.sceneSectionFiles,
        gutter: gutter,
        child: SceneFactList(facts: files),
      ),
    if (d.urls.isNotEmpty)
      GalleryInfoSection(
        key: const ValueKey<String>('gallery-links'),
        title: l.sceneSectionLinks,
        gutter: gutter,
        child: SceneFactList(
          facts: <SceneFact>[
            for (final String u in d.urls) SceneFact(EntityFormat.host(u), u),
          ],
        ),
      ),
    if (keys.isNotEmpty)
      GalleryInfoSection(
        key: const ValueKey<String>('gallery-custom-fields'),
        title: l.sceneSectionCustomFields,
        gutter: gutter,
        child: SceneFactList(
          facts: <SceneFact>[
            for (final String k in keys)
              SceneFact(k, EntityFormat.customValue(custom[k])),
          ],
        ),
      ),
    GalleryInfoSection(
      key: const ValueKey<String>('gallery-more'),
      title: l.entitySectionMore,
      gutter: gutter,
      open: moreOpen,
      onToggle: onToggleMore,
      child: SceneFactList(facts: galleryMoreFacts(l, d)),
    ),
  ];
}
