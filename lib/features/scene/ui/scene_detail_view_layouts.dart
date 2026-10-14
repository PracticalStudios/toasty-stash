part of 'scene_detail_view.dart';

/// Scene detail: loading skeleton and the phone, medium and expanded
/// layouts.
extension _SceneDetailViewLayouts on _SceneDetailViewState {
  Widget _skeleton(BuildContext context, AppLocalizations l) {
    final bool wide = windowClassOf(context) != WindowClass.compact;
    final Widget hero = SkeletonBox(
      aspectRatio: StashTokens.aspectLandscape,
      radius: wide ? StashTokens.radiusLg : 0,
    );
    final Widget lines = Padding(
      padding: EdgeInsets.all(wide ? 0 : StashTokens.gutterCompact),
      child: SkeletonLines(
        lines: 6,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
    return SkeletonRegion(
      key: const ValueKey<String>('scene-skeleton'),
      semanticLabel: l.sceneLoading,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: wide
            ? const EdgeInsets.all(StashTokens.gutterRoomy)
            : EdgeInsets.zero,
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: hero),
                  const SizedBox(width: StashTokens.space5),
                  Expanded(child: lines),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[hero, lines],
              ),
      ),
    );
  }

  // ------------------------------------------------------------ layouts

  Widget _identityBlock(
    AppLocalizations l,
    SceneDetail d,
    SceneDetailActions actions, {
    int maxPerformers = SceneDetailLayout.stripPerformers,
    int maxTags = SceneDetailLayout.stripTags,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      SceneIdentity(detail: d, actions: actions),
      const SizedBox(height: StashTokens.space4),
      SceneActionRow(detail: d, actions: actions),
      const SizedBox(height: StashTokens.space3),
      SceneEngagementRow(detail: d, actions: actions),
      const SizedBox(height: StashTokens.space4),
      SceneRibbonStrip(
        detail: d,
        actions: actions,
        maxPerformers: maxPerformers,
        maxTags: maxTags,
      ),
    ],
  );

  Widget _refreshable(Widget scroll) => RefreshIndicator(
    key: const ValueKey<String>('scene-refresh'),
    onRefresh: _ctl.refresh,
    child: scroll,
  );

  Widget _phone(
    BuildContext context,
    AppLocalizations l,
    SceneDetail d,
    SceneDetailActions actions,
    double width,
    double gutter,
  ) {
    final bool side = width >= SceneDetailLayout.compactSideBySideMinWidth;
    final Widget identity = _identityBlock(l, d, actions);
    final List<Widget> top = side
        ? <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, gutter, gutter, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: SceneDetailLayout.heroFlex,
                    child: SceneHero(
                      detail: d,
                      actions: actions,
                      rounded: true,
                    ),
                  ),
                  const SizedBox(width: StashTokens.space5),
                  Expanded(
                    flex: SceneDetailLayout.identityFlex,
                    child: identity,
                  ),
                ],
              ),
            ),
          ]
        : <Widget>[
            SceneHero(detail: d, actions: actions),
            Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                StashTokens.space4,
                gutter,
                0,
              ),
              child: identity,
            ),
          ];
    return _refreshable(
      ListView(
        key: PageStorageKey<String>('scene-phone-${widget.sceneId}'),
        restorationId: 'scene-phone-${widget.sceneId}',
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: StashTokens.space6),
        children: <Widget>[
          KeyedSubtree(
            key: const ValueKey<String>('scene-detail-compact'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: top,
            ),
          ),
          if ((d.details ?? '').trim().isNotEmpty)
            SceneSection(
              title: l.sceneSectionAbout,
              gutter: gutter,
              child: SceneAbout(text: d.details!.trim()),
            ),
          // D26.3: markers sit behind one compact row, and a scene
          // without markers shows no marker section at all.
          if (d.markers.isNotEmpty)
            SceneCollapsibleSection(
              key: const ValueKey<String>('scene-markers-section'),
              title: l.sceneSectionMarkers,
              countLabel: SceneFormat.number(l, d.markers.length),
              open: _markersOpen.value,
              onToggle: () =>
                  _rebuild(() => _markersOpen.value = !_markersOpen.value),
              gutter: gutter,
              child: SceneMarkerList(detail: d, actions: actions),
            ),
          ..._shelves(l, d, actions),
          ..._factSections(l, d, gutter),
          SceneCollapsibleSection(
            key: const ValueKey<String>('scene-files-section'),
            title: l.sceneSectionFiles,
            open: _filesOpen.value,
            onToggle: () =>
                _rebuild(() => _filesOpen.value = !_filesOpen.value),
            gutter: gutter,
            child: SceneFileInfo(detail: d),
          ),
          SceneCollapsibleSection(
            key: const ValueKey<String>('scene-history-section'),
            title: l.sceneSectionHistory,
            open: _historyOpen.value,
            onToggle: () =>
                _rebuild(() => _historyOpen.value = !_historyOpen.value),
            gutter: gutter,
            child: SceneFactList(facts: sceneHistoryFacts(l, d)),
          ),
        ],
      ),
    );
  }

  Widget _medium(
    BuildContext context,
    AppLocalizations l,
    SceneDetail d,
    SceneDetailActions actions,
    double width,
    double gutter,
  ) {
    final bool side = width >= SceneDetailLayout.sideBySideMinWidth;
    final Widget hero = SceneHero(detail: d, actions: actions, rounded: true);
    final Widget identity = _identityBlock(l, d, actions);
    return _refreshable(
      ListView(
        key: PageStorageKey<String>('scene-medium-${widget.sceneId}'),
        restorationId: 'scene-medium-${widget.sceneId}',
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: StashTokens.space6),
        children: <Widget>[
          Padding(
            key: const ValueKey<String>('scene-detail-medium'),
            padding: EdgeInsets.all(gutter),
            child: side
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: SceneDetailLayout.heroFlex, child: hero),
                      const SizedBox(width: StashTokens.space5),
                      Expanded(
                        flex: SceneDetailLayout.identityFlex,
                        child: identity,
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      hero,
                      const SizedBox(height: StashTokens.space4),
                      identity,
                    ],
                  ),
          ),
          ..._tabbed(l, d, actions, gutter),
        ],
      ),
    );
  }

  Widget _expanded(
    BuildContext context,
    AppLocalizations l,
    SceneDetail d,
    SceneDetailActions actions,
  ) {
    final StashPalette p = StashPalette.of(context);
    const double gutter = StashTokens.gutterRoomy;
    return Row(
      key: const ValueKey<String>('scene-detail-expanded'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          width: SceneDetailLayout.identityPaneWidth,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: BorderDirectional(
                end: BorderSide(color: p.outlineVariant),
              ),
            ),
            child: ListView(
              key: PageStorageKey<String>('scene-identity-${widget.sceneId}'),
              restorationId: 'scene-identity-${widget.sceneId}',
              padding: const EdgeInsets.all(gutter),
              children: <Widget>[
                SceneHero(detail: d, actions: actions, rounded: true),
                const SizedBox(height: StashTokens.space4),
                _identityBlock(l, d, actions),
              ],
            ),
          ),
        ),
        Expanded(
          child: _refreshable(
            ListView(
              key: PageStorageKey<String>('scene-pane-${widget.sceneId}'),
              restorationId: 'scene-pane-${widget.sceneId}',
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: StashTokens.space6),
              children: _tabbed(l, d, actions, gutter),
            ),
          ),
        ),
      ],
    );
  }
}
