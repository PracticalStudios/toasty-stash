part of 'foryou_service.dart';

// Candidates and paging: the index window, the no-index server pool (the
// per-kind page counters) and scoped (Reels quick filter) runs.

String _forYouType(ForYouConsumer c, FeedSettings s) =>
    switch (forYouSettings(c, s).filterMode) {
      FeedFilterMode.scenes => 'scenes',
      FeedFilterMode.galleries => 'galleries',
      FeedFilterMode.all => 'all',
    };

extension _ForYouServicePool on EngineForYouService {
  Future<Result<List<FeedPost>>> _candidates(
    ForYouConsumer consumer,
    _Inputs inputs,
    ForYouRun run,
    FeedSettings live,
  ) async {
    final Set<String> skip = <String>{...run.shown, ...inputs.hidden};
    final FeedIndexStore? s = inputs.store;
    // The live edit, not the saved state: the save may not have landed.
    final String type = _forYouType(consumer, live);
    final int min = live.galleryMinImages;
    // A scope (Reels quick filters): only pages the server filtered.
    if (run.scope.active) {
      return run.scopedPool(
        skip,
        EngineForYouService.poolLow,
        () => run.one(() => _fillPool(run, 'scenes', 0, skip)),
      );
    }
    if (s != null) {
      final List<FeedPost>? rows = await _indexRows(
        s,
        run.seed,
        run.page,
        FeedConstants.candidatePoolSize,
        type,
        min,
        skip,
        run.indexCursor,
      );
      if (rows != null) return Ok<List<FeedPost>>(rows);
    }
    // No index yet: a pool of the server's own random order.
    run.pool.removeWhere((FeedPost p) => skip.contains(p.key));
    if (run.pool.length < EngineForYouService.poolLow) {
      final Failure? f = await run.one(() => _fillPool(run, type, min, skip));
      if (f != null && run.pool.isEmpty) return Err<List<FeedPost>>(f);
    }
    final List<FeedPost> out = List<FeedPost>.of(run.pool);
    // D58.3: a partial index adds its built share (not on Home, D195).
    final FeedIndexStore? partial = inputs.partial;
    final double share = run.plain ? 0 : indexProgress?.call()?.share ?? 0;
    final int n = (FeedConstants.candidatePoolSize * share).round();
    if (partial != null && s == null && n > 0) {
      final List<FeedPost>? more = await _indexRows(
        partial,
        run.seed,
        run.indexPage++,
        n,
        type,
        min,
        skip,
        run.partialCursor,
      );
      final Set<String> have = <String>{for (final FeedPost p in out) p.key};
      for (final FeedPost p in more ?? const <FeedPost>[]) {
        if (have.add(p.key)) out.add(p);
      }
    }
    return Ok<List<FeedPost>>(out);
  }

  /// One page of index rows as scoring posts; null when the index cannot
  /// be read now (busy, closed): the caller uses the server's order.
  Future<List<FeedPost>?> _indexRows(
    FeedIndexStore s,
    int seed,
    int page,
    int perPage,
    String type,
    int min,
    Set<String> skip,
    ShuffleCursor cursor,
  ) async {
    try {
      final List<IndexCandidate> rows = await s.candidates(
        sort: 'random_$seed',
        page: page,
        perPage: perPage,
        type: type,
        excluded: skip.toList(),
        cursor: cursor,
      );
      return <FeedPost>[
        for (final IndexCandidate row in rows)
          if (!skip.contains(feedItemKey(row.type, '${row.id}')) &&
              (row.type == FeedItemType.scene || (row.imageCount ?? 0) >= min))
            row.toScoringPost(),
      ];
    } catch (_) {
      return null;
    }
  }

  /// One server page per kind into [run].pool, scene items appended first.
  /// Both reads start before either is awaited (one round trip saved per
  /// refill while both kinds are still paging; the append order and the
  /// failure precedence stay per kind);
  /// neither asks for a count (it only ever stops the paging).
  Future<Failure?> _fillPool(
    ForYouRun run,
    String type,
    int galleryMin,
    Set<String> skip,
  ) async {
    if (type == 'galleries') run.scenesDone = true;
    if (type == 'scenes') run.galleriesDone = true;
    if (run.scenesDone && run.galleriesDone) return null;
    final String sort = 'random_${run.seed}';
    final Set<String> have = <String>{for (final FeedPost p in run.pool) p.key};
    Failure? failure;
    final Future<Result<EntityPage<SceneCard>>>? scenesFuture = run.scenesDone
        ? null
        : source.scenes(
            page: run.scenePage + 1, // advanced only once read
            perPage: EngineForYouService.serverScenePage,
            sort: sort,
            direction: 'DESC',
            filter: run.scope.sceneFilter,
            ids: run.scope.ids,
            withCount: false,
          );
    final Future<Result<EntityPage<GalleryCard>>>? galleriesFuture =
        run.galleriesDone
        ? null
        : source.galleries(
            page: run.galleryPage + 1,
            perPage: EngineForYouService.serverGalleryPage,
            sort: sort,
            direction: 'DESC',
            withCount: false,
          );
    if (scenesFuture != null) {
      final Result<EntityPage<SceneCard>> r = await scenesFuture;
      switch (r) {
        case Ok<EntityPage<SceneCard>>(:final EntityPage<SceneCard> value):
          run.scenePage++;
          for (final SceneCard c in value.items) {
            final FeedItem i = FeedItem.scene(c);
            _remember(i);
            if (!skip.contains(i.key) && have.add(i.key)) run.pool.add(i.post);
          }
          if (value.items.isEmpty ||
              run.scenePage * EngineForYouService.serverScenePage >=
                  value.count) {
            run.scenesDone = true;
          }
        case Err<EntityPage<SceneCard>>(failure: final Failure f):
          failure = f;
      }
    }
    if (galleriesFuture != null) {
      final Result<EntityPage<GalleryCard>> r = await galleriesFuture;
      switch (r) {
        case Ok<EntityPage<GalleryCard>>(:final EntityPage<GalleryCard> value):
          run.galleryPage++;
          for (final GalleryCard c in value.items) {
            if (c.imageCount < galleryMin) continue;
            final FeedItem i = FeedItem.gallery(c);
            _remember(i);
            if (!skip.contains(i.key) && have.add(i.key)) run.pool.add(i.post);
          }
          if (value.items.isEmpty ||
              run.galleryPage * EngineForYouService.serverGalleryPage >=
                  value.count) {
            run.galleriesDone = true;
          }
        case Err<EntityPage<GalleryCard>>(failure: final Failure f):
          failure ??= f;
      }
    }
    return failure;
  }
}
