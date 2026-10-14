part of 'entity_detail_view.dart';

/// Entity detail: loading skeleton, hero, and the phone, medium and
/// expanded layouts.
extension _EntityDetailViewLayouts on _EntityDetailViewState {
  /// Whether the skeleton of a tag or studio draws a banner: that very
  /// page's picture when it was seen before, else the last tag / studio's,
  /// else yes (most have one). Other kinds do not depend on it.
  bool _expectPicture() {
    final String seg = widget.kind.segment;
    return ref
        .read(loadShapeProvider)
        .recallFlag(
          LoadShapeMemory.entityPicture(seg, widget.id),
          orKey: LoadShapeMemory.entityPictureLast(seg),
          fallback: true,
        );
  }

  /// Remembers whether the loaded tag / studio has a picture, for the next
  /// skeleton. Runs in `build` on purpose: it is idempotent and O(1) and
  /// asks for no rebuild, and because the reveal's placeholder is built in
  /// the same frame after it, a first visit's skeleton re-shapes ONCE, the
  /// moment the data lands, to the now-known shape (banner or not) while
  /// the real page is still hidden under the hold. Snapping the placeholder
  /// beats cross-fading two mismatched layouts (D172 review r1); every
  /// later visit starts in the right shape and does not re-shape.
  void _rememberPicture(EntityDetail d) {
    if (d is! TagEntity && d is! StudioEntity) return;
    final String seg = widget.kind.segment;
    final bool has = entityImageUrl(d) != null;
    final LoadShapeMemory m = ref.read(loadShapeProvider);
    m.rememberFlag(LoadShapeMemory.entityPicture(seg, widget.id), has);
    m.rememberFlag(LoadShapeMemory.entityPictureLast(seg), has);
  }

  Widget _skeleton(BuildContext context, AppLocalizations l, String kind) {
    // D172: a channel page (performer, studio, tag, group) loads in its
    // own shape: header, chip bar, first card.
    if (isChannelKind(widget.kind)) {
      return SkeletonRegion(
        key: const ValueKey<String>('entity-skeleton'),
        semanticLabel: l.entityLoading(kind),
        child: EntityChannelSkeleton(
          kind: widget.kind,
          hasPicture: _expectPicture(),
          headerHeight: ref
              .read(loadShapeProvider)
              .recall(
                LoadShapeMemory.entityHeader(
                  widget.kind.segment,
                  widget.id,
                  MediaQuery.sizeOf(context).width,
                  MediaQuery.textScalerOf(context).scale(1),
                ),
              ),
        ),
      );
    }
    final bool wide = windowClassOf(context) != WindowClass.compact;
    final bool portrait =
        widget.kind == BrowseKind.performer || widget.kind == BrowseKind.group;
    final Widget hero = portrait
        ? SizedBox(
            height: EntityDetailLayout.portraitHeroMaxHeight,
            child: SkeletonBox(radius: wide ? StashTokens.radiusLg : 0),
          )
        : SkeletonBox(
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
      key: const ValueKey<String>('entity-skeleton'),
      semanticLabel: l.entityLoading(kind),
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

  Widget _hero(EntityDetail d, EntityDetailActions actions, bool rounded) {
    if (d is MarkerEntity) {
      return MarkerHero(marker: d.detail, actions: actions, rounded: rounded);
    }
    return EntityHero(
      detail: d,
      rounded: rounded,
      showBack: _showBack.value,
      onFlip: () => _rebuild(() => _showBack.value = !_showBack.value),
    );
  }

  Widget _identityBlock(EntityDetail d, EntityDetailActions actions) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      EntityIdentity(detail: d, actions: actions),
      const SizedBox(height: StashTokens.space3),
      EntityActionRow(detail: d, actions: actions),
    ],
  );

  Widget _refreshable(Widget scroll) => RefreshIndicator(
    key: const ValueKey<String>('entity-refresh'),
    onRefresh: _ctl.refresh,
    child: scroll,
  );

  Widget _phone(
    AppLocalizations l,
    EntityDetail d,
    EntityDetailActions actions,
    double width,
    double gutter,
  ) {
    final bool side = width >= EntityDetailLayout.compactSideBySideMinWidth;
    final Widget identity = _identityBlock(d, actions);
    final Widget top = side
        ? Padding(
            padding: EdgeInsets.fromLTRB(gutter, gutter, gutter, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  flex: EntityDetailLayout.heroFlex,
                  child: _hero(d, actions, true),
                ),
                const SizedBox(width: StashTokens.space5),
                Expanded(
                  flex: EntityDetailLayout.identityFlex,
                  child: identity,
                ),
              ],
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _hero(d, actions, false),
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
    return _refreshable(
      ListView(
        key: PageStorageKey<String>('entity-phone-$_prefix'),
        restorationId: 'entity-phone-$_prefix',
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: StashTokens.space6),
        children: <Widget>[
          KeyedSubtree(
            key: const ValueKey<String>('entity-detail-compact'),
            child: top,
          ),
          ..._sections(l, d, actions, gutter),
        ],
      ),
    );
  }

  Widget _medium(
    AppLocalizations l,
    EntityDetail d,
    EntityDetailActions actions,
    double width,
    double gutter,
  ) {
    final bool side = width >= EntityDetailLayout.sideBySideMinWidth;
    final Widget hero = _hero(d, actions, true);
    final Widget identity = _identityBlock(d, actions);
    return _refreshable(
      ListView(
        key: PageStorageKey<String>('entity-medium-$_prefix'),
        restorationId: 'entity-medium-$_prefix',
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: StashTokens.space6),
        children: <Widget>[
          Padding(
            key: const ValueKey<String>('entity-detail-medium'),
            padding: EdgeInsets.all(gutter),
            child: side
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: EntityDetailLayout.heroFlex, child: hero),
                      const SizedBox(width: StashTokens.space5),
                      Expanded(
                        flex: EntityDetailLayout.identityFlex,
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
          ..._sections(l, d, actions, gutter),
        ],
      ),
    );
  }

  Widget _expanded(
    AppLocalizations l,
    EntityDetail d,
    EntityDetailActions actions,
  ) {
    final StashPalette p = StashPalette.of(context);
    const double gutter = StashTokens.gutterRoomy;
    return Row(
      key: const ValueKey<String>('entity-detail-expanded'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          width: EntityDetailLayout.identityPaneWidth,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: BorderDirectional(
                end: BorderSide(color: p.outlineVariant),
              ),
            ),
            child: ListView(
              key: PageStorageKey<String>('entity-identity-$_prefix'),
              restorationId: 'entity-identity-$_prefix',
              padding: const EdgeInsets.all(gutter),
              children: <Widget>[
                _hero(d, actions, true),
                const SizedBox(height: StashTokens.space4),
                _identityBlock(d, actions),
              ],
            ),
          ),
        ),
        Expanded(
          child: _refreshable(
            ListView(
              key: PageStorageKey<String>('entity-pane-$_prefix'),
              restorationId: 'entity-pane-$_prefix',
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: StashTokens.space6),
              children: _sections(l, d, actions, gutter),
            ),
          ),
        ),
      ],
    );
  }
}
