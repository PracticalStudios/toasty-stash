part of 'entity_detail_view.dart';

/// Entity detail: the channel-style page of performers, studios, tags and
/// groups (D52.3). About holds the identity links and every section the
/// page had before (the related shelves that are not chips included). A
/// studio's About is the folding block (D251): its description comes
/// first, without a title of its own (the About row is the title).
extension _EntityDetailViewChannel on _EntityDetailViewState {
  Widget _channel(
    AppLocalizations l,
    EntityDetail d,
    EntityDetailActions actions,
  ) {
    final bool hasChildren = _EntityDetailViewSections._hasChildren(d);
    return EntityChannelPage(
      key: PageStorageKey<String>('entity-channel-$_prefix'),
      detail: d,
      actions: actions,
      specs: _specs(d),
      initialChip: widget.initialChip,
      hasChildren: hasChildren,
      includeChildren: hasChildren && _includeChildren.value,
      onIncludeChildren: (bool v) => _rebuild(() => _includeChildren.value = v),
      showBack: _showBack.value,
      onFlip: () => _rebuild(() => _showBack.value = !_showBack.value),
      onRefresh: _ctl.refresh,
      about: (List<RelatedSpec> shelves, double gutter) {
        final bool block = d is StudioEntity;
        final String? text = block ? entityAbout(d) : null;
        return <Widget>[
          if (text != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                StashTokens.space1,
                gutter,
                StashTokens.space2,
              ),
              child: EntityAbout(text: text),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 0),
            child: EntityIdentity(detail: d, actions: actions),
          ),
          ..._sections(l, d, actions, gutter, shelves: shelves, block: block),
        ];
      },
    );
  }
}
