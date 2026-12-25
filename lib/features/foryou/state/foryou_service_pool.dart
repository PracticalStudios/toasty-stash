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
      // A Home row sorted by For you: its own kind, filter and text; a
      // window of up to 240 matches.
      if (run.scope.kind != null) {
        return run.scopedPool(
          skip,
          EngineForYouService.poolLow,
          () => run.one(() => _fillRow(run, skip, min)),
        );
      }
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
    final int ticket = ++_readTicket;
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
            _remember(i, ticket);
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
            _remember(i, ticket);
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

  /// A Home row sorted by For you ([ForYouScope.kind] set): the next server
  /// page(s) of the row's own kind, in this run's random order, with the
  /// row's filter and text, into [run].pool. The first read of a run is two
  /// parallel pages of [EngineForYouService.serverScenePage] (a window of
  /// up to 240 matching items); later reads are one page. Never the index.
  /// A short page ends the kind. Every page that read is merged; a failure
  /// is reported only when nothing could be added.
  Future<Failure?> _fillRow(
    ForYouRun run,
    Set<String> skip,
    int galleryMin,
  ) async {
    final bool gallery = run.scope.kind == FeedItemType.gallery;
    if (gallery ? run.galleriesDone : run.scenesDone) return null;
    const int per = EngineForYouService.serverScenePage;
    final String sort = 'random_${run.seed}';
    final int ticket = ++_readTicket;
    final int first = (gallery ? run.galleryPage : run.scenePage) + 1;
    final int reads = !run.windowTried && run.pool.isEmpty && first == 1
        ? EngineForYouService.rowWindowReads
        : 1;
    // A failed page is asked again alone, never as another two-page window.
    run.windowTried = true;
    final String? q = run.scope.q;
    final Set<String> have = <String>{for (final FeedPost p in run.pool) p.key};
    // Every read answers with a result and never throws into the list (a
    // throw becomes a failed page), so an abandoned read cannot be unhandled.
    Future<Result<List<Object>>> launch(int page) async {
      try {
        if (gallery) {
          final Result<EntityPage<GalleryCard>> r = await source.galleries(
            page: page,
            perPage: per,
            sort: sort,
            direction: 'DESC',
            q: q,
            filter: run.scope.galleryFilter,
            withCount: false,
          );
          return r.map((EntityPage<GalleryCard> p) => List<Object>.of(p.items));
        }
        final Result<EntityPage<SceneCard>> r = await source.scenes(
          page: page,
          perPage: per,
          sort: sort,
          direction: 'DESC',
          q: q,
          filter: run.scope.sceneFilter,
          withCount: false,
        );
        return r.map((EntityPage<SceneCard> p) => List<Object>.of(p.items));
      } catch (e) {
        return Err<List<Object>>(UnknownFailure('For you read failed', e));
      }
    }

    final List<Result<List<Object>>> results = await Future.wait(
      <Future<Result<List<Object>>>>[
        for (int i = 0; i < reads; i++) launch(first + i),
      ],
    );
    // The page counters (and the end of the kind) move only along the
    // unbroken run of pages that read, so a failed page is asked for again
    // and the repeats of the others are dropped by [have].
    bool contiguous = true;
    bool anyOk = false;
    Failure? failure;
    for (final Result<List<Object>> r in results) {
      switch (r) {
        case Err<List<Object>>(failure: final Failure f):
          contiguous = false;
          failure ??= f;
          continue;
        case Ok<List<Object>>(:final List<Object> value):
          anyOk = true;
          for (final Object c in value) {
            final FeedItem i;
            if (c is GalleryCard) {
              if (c.imageCount < galleryMin) continue;
              i = FeedItem.gallery(c);
            } else {
              i = FeedItem.scene(c as SceneCard);
            }
            _remember(i, ticket, row: true);
            if (!skip.contains(i.key) && have.add(i.key)) run.pool.add(i.post);
          }
          if (!contiguous) continue;
          if (gallery) {
            run.galleryPage++;
          } else {
            run.scenePage++;
          }
          if (value.length < per) {
            if (gallery) {
              run.galleriesDone = true;
            } else {
              run.scenesDone = true;
            }
            // A short page ends the kind; later pages add nothing.
            contiguous = false;
          }
      }
    }
    // Nothing could be added and a page failed: report it (the row shows
    // its error block with Retry), not an empty row.
    return failure != null && (!anyOk || run.pool.isEmpty) ? failure : null;
  }
}
