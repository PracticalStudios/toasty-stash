part of 'scene_detail_view.dart';

/// Scene detail: tabs, shelves and fact sections.
extension _SceneDetailViewSections on _SceneDetailViewState {
  /// The scene's groups without playlists (D104 8).
  List<SceneGroupLink> _ordinaryGroups(SceneDetail d) =>
      ordinaryGroups(d.card.groups, ref.watch(playlistGroupIdsProvider));

  List<Widget> _tabbed(
    AppLocalizations l,
    SceneDetail d,
    SceneDetailActions actions,
    double gutter,
  ) {
    // D26.3: the Markers tab exists only when the scene has markers.
    final List<SceneTab> tabs = <SceneTab>[
      SceneTab(_tabDetails, l.sceneTabDetails),
      if (d.markers.isNotEmpty)
        SceneTab(_tabMarkers, l.sceneTabMarkers(d.markers.length)),
      SceneTab(_tabFiles, l.sceneTabFiles),
      SceneTab(_tabGalleries, l.sceneTabGalleries(d.galleries.length)),
      SceneTab(_tabGroups, l.sceneTabGroups(_ordinaryGroups(d).length)),
    ];
    final int found = tabs.indexWhere((SceneTab t) => t.id == _tab.value);
    final int tab = found < 0 ? 0 : found;
    final EdgeInsets pad = EdgeInsets.fromLTRB(
      gutter,
      StashTokens.space4,
      gutter,
      0,
    );
    final List<Widget> body = switch (tabs[tab].id) {
      _tabDetails => <Widget>[
        if ((d.details ?? '').trim().isNotEmpty)
          SceneSection(
            title: l.sceneSectionAbout,
            gutter: gutter,
            child: SceneAbout(text: d.details!.trim()),
          ),
        SceneRelationShelf(
          title: l.sceneSectionPerformers,
          items: SceneRelation.performers(d),
          actions: actions,
          mediaKind: MediaKind.performer,
        ),
        SceneTagSection(
          items: SceneRelation.tags(d),
          actions: actions,
          sceneId: d.card.id,
          gutter: gutter,
        ),
        ..._factSections(l, d, gutter),
        SceneSection(
          title: l.sceneSectionHistory,
          gutter: gutter,
          child: SceneFactList(facts: sceneHistoryFacts(l, d)),
        ),
      ],
      _tabMarkers => <Widget>[
        Padding(
          padding: pad,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SceneMarkerTimeline(detail: d),
              const SizedBox(height: StashTokens.space3),
              SceneMarkerList(detail: d, actions: actions),
            ],
          ),
        ),
      ],
      _tabFiles => <Widget>[
        Padding(
          padding: pad,
          child: SceneFileInfo(detail: d),
        ),
      ],
      _tabGalleries => <Widget>[
        Padding(
          padding: pad,
          child: SceneRelationGrid(
            items: SceneRelation.galleries(d),
            actions: actions,
            mediaKind: MediaKind.gallery,
            emptyTitle: l.sceneNoGalleries,
          ),
        ),
      ],
      _ => <Widget>[
        Padding(
          padding: pad,
          child: SceneRelationGrid(
            items: SceneRelation.groups(
              l,
              d,
              hide: ref.watch(playlistGroupIdsProvider),
            ),
            actions: actions,
            mediaKind: MediaKind.group,
            emptyTitle: l.sceneNoGroups,
          ),
        ),
      ],
    };
    return <Widget>[
      SceneTabBar(
        tabs: tabs,
        selected: tab,
        gutter: gutter,
        onSelected: (int i) => _rebuild(() => _tab.value = tabs[i].id),
      ),
      // D91 P7: the changing tab body crossfades over 150 ms; the tab
      // bar stays put.
      StashPaneCrossfade(
        contentKey: tabs[tab].id,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: body,
        ),
      ),
    ];
  }

  List<Widget> _shelves(
    AppLocalizations l,
    SceneDetail d,
    SceneDetailActions actions,
  ) => <Widget>[
    SceneRelationShelf(
      title: l.sceneSectionPerformers,
      items: SceneRelation.performers(d),
      actions: actions,
      mediaKind: MediaKind.performer,
    ),
    SceneTagSection(
      items: SceneRelation.tags(d),
      actions: actions,
      sceneId: d.card.id,
    ),
    SceneRelationShelf(
      title: l.sceneSectionGroups,
      items: SceneRelation.groups(
        l,
        d,
        hide: ref.watch(playlistGroupIdsProvider),
      ),
      actions: actions,
      mediaKind: MediaKind.group,
    ),
    SceneRelationShelf(
      title: l.sceneSectionGalleries,
      items: SceneRelation.galleries(d),
      actions: actions,
      mediaKind: MediaKind.gallery,
    ),
  ];

  /// Details, Links, Custom fields and Stash IDs (empty ones left out).
  List<Widget> _factSections(AppLocalizations l, SceneDetail d, double gutter) {
    String host(String url) {
      final Uri? u = Uri.tryParse(url);
      return (u == null || u.host.isEmpty) ? url : u.host;
    }

    final List<String> keys = d.customFields.keys.toList()..sort();
    return <Widget>[
      SceneSection(
        title: l.sceneSectionDetails,
        gutter: gutter,
        child: SceneFactList(facts: sceneDetailFacts(l, d)),
      ),
      if (d.urls.isNotEmpty)
        SceneSection(
          key: const ValueKey<String>('scene-links'),
          title: l.sceneSectionLinks,
          gutter: gutter,
          child: SceneFactList(
            facts: <SceneFact>[
              for (final String u in d.urls) SceneFact(host(u), u),
            ],
          ),
        ),
      if (keys.isNotEmpty)
        SceneSection(
          key: const ValueKey<String>('scene-custom-fields'),
          title: l.sceneSectionCustomFields,
          gutter: gutter,
          child: SceneFactList(
            facts: <SceneFact>[
              for (final String k in keys)
                SceneFact(k, SceneFormat.customValue(d.customFields[k])),
            ],
          ),
        ),
      // D109 M10 A: collapsed like Files and History.
      if (d.stashIds.isNotEmpty)
        SceneCollapsibleSection(
          key: const ValueKey<String>('scene-stash-ids'),
          title: l.sceneSectionStashIds,
          open: _stashIdsOpen.value,
          onToggle: () =>
              _rebuild(() => _stashIdsOpen.value = !_stashIdsOpen.value),
          gutter: gutter,
          child: SceneFactList(
            facts: <SceneFact>[
              for (final StashIdLink s in d.stashIds)
                SceneFact(host(s.endpoint), s.stashId),
            ],
          ),
        ),
    ];
  }
}
