part of 'entity_detail_view.dart';

/// Entity detail: related shelves and sections.
extension _EntityDetailViewSections on _EntityDetailViewState {
  static bool _hasChildren(EntityDetail d) => switch (d) {
    StudioEntity(:final StudioDetail detail) => detail.children.isNotEmpty,
    TagEntity(:final TagDetail detail) => detail.children.isNotEmpty,
    _ => false,
  };

  List<RelatedSpec> _specs(EntityDetail d) => relatedSpecsFor(
    d,
    includeChildren: _hasChildren(d) && _includeChildren.value,
    sorts: ref.watch(sortMemoryProvider.select((s) => s.browse)),
  );

  /// About, include-children switch, related shelves, key facts, links,
  /// custom fields, stash IDs and More (empty ones left out). [block]: a
  /// studio's About block (D251), which shows the description itself and
  /// leaves the switch to the page.
  List<Widget> _sections(
    AppLocalizations l,
    EntityDetail d,
    EntityDetailActions actions,
    double gutter, {
    List<RelatedSpec>? shelves,
    bool block = false,
  }) {
    final String? about = entityAbout(d);
    final bool hasChildren = _hasChildren(d);
    final bool includeChildren = hasChildren && _includeChildren.value;
    final List<RelatedSpec> specs = shelves ?? _specs(d);
    final List<String> urls = entityUrls(d);
    final Map<String, dynamic> custom = entityCustomFields(d);
    final List<String> keys = custom.keys.toList()..sort();
    final List<StashIdLink> stashIds = entityStashIds(d);
    final List<EntityFact> facts = entityKeyFacts(l, d);
    return <Widget>[
      if (about != null && !block)
        EntitySection(
          key: const ValueKey<String>('entity-about-section'),
          title: d is TagEntity
              ? l.entitySectionDescription
              : d is GroupEntity
              ? l.entitySectionSynopsis
              : l.sceneSectionAbout,
          gutter: gutter,
          child: EntityAbout(text: about),
        ),
      if (hasChildren && !block)
        EntityIncludeChildrenRow(
          label: d is StudioEntity
              ? l.entityIncludeSubStudios
              : l.entityIncludeSubTags,
          value: includeChildren,
          gutter: gutter,
          onChanged: (bool v) => _rebuild(() => _includeChildren.value = v),
        ),
      for (final RelatedSpec s in specs)
        EntityRelatedShelf(
          key: ValueKey<String>('shelf-${s.key}'),
          spec: s,
          actions: actions,
          open: _markersOpen.value,
          onToggle: () =>
              _rebuild(() => _markersOpen.value = !_markersOpen.value),
        ),
      if (facts.any((EntityFact f) => f.value.isNotEmpty))
        EntitySection(
          key: const ValueKey<String>('entity-facts'),
          title: l.sceneSectionDetails,
          gutter: gutter,
          child: EntityFactList(facts: facts),
        ),
      if (urls.isNotEmpty)
        EntitySection(
          key: const ValueKey<String>('entity-links'),
          title: l.sceneSectionLinks,
          gutter: gutter,
          child: EntityFactList(
            facts: <EntityFact>[
              for (final String u in urls) EntityFact(EntityFormat.host(u), u),
            ],
          ),
        ),
      if (keys.isNotEmpty)
        EntitySection(
          key: const ValueKey<String>('entity-custom-fields'),
          title: l.sceneSectionCustomFields,
          gutter: gutter,
          child: EntityFactList(
            facts: <EntityFact>[
              for (final String k in keys)
                EntityFact(k, EntityFormat.customValue(custom[k])),
            ],
          ),
        ),
      if (stashIds.isNotEmpty)
        EntitySection(
          key: const ValueKey<String>('entity-stash-ids'),
          title: l.sceneSectionStashIds,
          gutter: gutter,
          child: EntityFactList(
            facts: <EntityFact>[
              for (final StashIdLink s in stashIds)
                EntityFact(EntityFormat.host(s.endpoint), s.stashId),
            ],
          ),
        ),
      EntityCollapsibleSection(
        key: const ValueKey<String>('entity-more-section'),
        title: l.entitySectionMore,
        open: _moreOpen.value,
        onToggle: () => _rebuild(() => _moreOpen.value = !_moreOpen.value),
        gutter: gutter,
        child: EntityFactList(facts: entityMoreFacts(l, d)),
      ),
    ];
  }
}
