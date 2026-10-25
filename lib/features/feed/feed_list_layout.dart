part of 'feed_root_screen.dart';

extension _FeedListLayout on _FeedViewState {
  /// The list, [top] clear of the status bar and the header, and clear of
  /// the bottom bar at the end, in [columns] columns (D100.1).
  Widget _list(FeedViewState st, double cardWidth, int columns, double top) {
    _pruneReparentKeys(st.items);
    _columnPlaces = null;
    // D172: the skeleton is the reveal's placeholder; the list fades in over
    // it as a unit (at most 0.5 s). The build banner has its own sliver.
    final Widget skeleton = SliverFillRemaining(
      hasScrollBody: true,
      child: FeedSkeleton(cardWidth: cardWidth, columns: columns),
    );
    final Widget? body = switch (st.phase) {
      FeedPhase.idle ||
      FeedPhase.starting ||
      FeedPhase.loading ||
      FeedPhase.building => null,
      FeedPhase.error => SliverFillRemaining(
        child: FeedErrorBlock(failure: st.failure ?? const UnknownFailure('')),
      ),
      FeedPhase.empty => SliverFillRemaining(
        child: FeedEmptyBlock(
          constrained: st.constrained,
          onClear: () {
            ref.read(feedSavedPicksProvider.notifier).clear();
            ref.read(feedControllerProvider.notifier).setFilters(FeedFilters());
          },
        ),
      ),
      FeedPhase.ready => SliverPadding(
        padding: const EdgeInsets.only(top: StashTokens.space3),
        sliver: columns == 1
            ? SliverList.builder(
                itemCount: st.items.length + 1,
                // B2-4: when old cards leave the head, the cards on screen
                // keep their elements and layout offsets (scroll anchor).
                findChildIndexCallback: (Key key) =>
                    _positionInList(st, key),
                itemBuilder: (BuildContext context, int i) =>
                    i == st.items.length
                    ? _listEnd(st)
                    : _card(st.items[i], i, cardWidth, st),
              )
            : _twoColumns(st, cardWidth),
      ),
    };
    return ForYouFoldSurface(
      child: RefreshIndicator(
        key: const ValueKey<String>('feed-refresh'),
        onRefresh: () async {
          StashHaptics.light();
          ref.read(feedControllerProvider.notifier).shuffle();
        },
        // Also from the empty state: a pull reloads with the shown history
        // cleared (shuffle resets).
        notificationPredicate: (ScrollNotification n) =>
            n.depth == 0 &&
            (st.phase == FeedPhase.ready || st.phase == FeedPhase.empty),
        edgeOffset: top,
        child: CustomScrollView(
          key: FeedView.listKey,
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Builder(
                // Inside the scroll view, to follow it (D177).
                builder: (BuildContext c) {
                  _thumbs.follow(c, st);
                  return SizedBox(height: top);
                },
              ),
            ),
            // D77 paused signal A: a quiet line over the For You list.
            if (st.sort.ranked)
              SliverToBoxAdapter(
                child: Center(
                  child: SizedBox(
                    width: cardWidth,
                    child: const ForYouPausedLine(
                      padding: EdgeInsets.only(top: StashTokens.space2),
                    ),
                  ),
                ),
              ),
            FeedBuildBannerSliver(
              building: st.phase == FeedPhase.building,
              progress: st.build,
            ),
            LoadReveal.sliver(placeholder: skeleton, child: body),
            SliverToBoxAdapter(
              child: SizedBox(height: MediaQuery.paddingOf(context).bottom),
            ),
          ],
        ),
      ),
    );
  }

  Widget _listEnd(FeedViewState st) => FeedListEnd(
    loading: st.loadingMore,
    failure: st.moreFailure,
    exhausted: st.exhausted,
    constrained: st.constrained,
  );

  /// One card: the same "Twitter feed" card in every column. The inner
  /// card carries the card's stable key (Bug B): the outer Center keeps
  /// its ValueKey (scroll anchor, sliver child matching), while the keyed
  /// card below it reparents across the one/two-column sliver change with
  /// its state and video surface intact.
  Widget _card(FeedItem item, int i, double w, FeedViewState st) {
    final FeedSort sort = st.sort;
    final double cardWidth = w;
    final int index = i;
    final GlobalKey reparent = _reparentKey(item.key);
    _thumbs.built(index, st);
    return Center(
      key: ValueKey<String>('feed-card-${item.key}'),
      child: SizedBox(
        width: cardWidth,
        child: Padding(
          padding: const EdgeInsets.only(bottom: StashTokens.feedCardGap),
          child: FeedTracked(
            itemKey: item.key,
            index: index,
            register: _register,
            unregister: _unregister,
            child: ForYouFoldable(
              itemKey: item.key,
              // dd-r3 N8: Never show from a post folds that entity's
              // other posts on the Feed too (D77 S1).
              neverKeys: forYouNeverFoldKeysOfPost(item.post),
              child: item.isScene
                  ? FeedSceneCard(key: reparent, item: item, sort: sort)
                  : FeedGalleryCard(key: reparent, item: item, sort: sort),
            ),
          ),
        ),
      ),
    );
  }

  /// Card name of a card key, or null for anything else.
  static String? _cardName(Key key) {
    if (key is! ValueKey<String>) return null;
    final String v = key.value;
    return v.startsWith('feed-card-') ? v.substring('feed-card-'.length) : null;
  }

  /// The one-column list's key -> index (B2-4, scroll anchor).
  int? _positionInList(FeedViewState st, Key key) {
    final String? name = _cardName(key);
    return name == null ? null : _positionsOf(st.items)[name];
  }

  /// The two-column land of a wide landscape tablet (D100.1): each card
  /// goes to the column its key was first assigned (the shorter one then),
  /// so a page leaving the head never moves a card across. The columns
  /// flow independently (masonry); the end note spans both.
  Widget _twoColumns(FeedViewState st, double cardWidth) {
    final List<List<FeedItem>> items = <List<FeedItem>>[
      <FeedItem>[],
      <FeedItem>[],
    ];
    final List<List<int>> indexes = <List<int>>[<int>[], <int>[]];
    final List<Map<String, int>> position = <Map<String, int>>[
      <String, int>{},
      <String, int>{},
    ];
    for (int i = 0; i < st.items.length; i++) {
      final FeedItem item = st.items[i];
      final int c = _columnFor(item, cardWidth);
      position[c][item.key] = items[c].length;
      items[c].add(item);
      indexes[c].add(i);
    }
    _columnPlaces = position;
    return SliverMainAxisGroup(
      slivers: <Widget>[
        SliverCrossAxisGroup(
          slivers: <Widget>[
            for (int c = 0; c < 2; c++)
              SliverList.builder(
                itemCount: items[c].length,
                findChildIndexCallback: (Key key) {
                  final String? name = _cardName(key);
                  return name == null ? null : position[c][name];
                },
                itemBuilder: (BuildContext context, int k) =>
                    _card(items[c][k], indexes[c][k], cardWidth, st),
              ),
          ],
        ),
        SliverToBoxAdapter(child: _listEnd(st)),
      ],
    );
  }
}
