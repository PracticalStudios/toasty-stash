part of 'foryou_service.dart';

// Display: the card cache and the per-kind display read for the winners.

extension _ForYouServiceDisplay on EngineForYouService {
  /// [row]: a card a Home row's window read brought; those go to their own
  /// cache so row windows never push out the For you chip's cards.
  void _remember(FeedItem item, int ticket, {bool row = false}) {
    // A copy from a read that started earlier never replaces a newer one
    // (reads land in any order).
    final int? held = _cardTicket[item.key];
    if (held != null && held > ticket) return;
    final bool cached = _cards.containsKey(item.key) ||
        _rowCards.containsKey(item.key);
    // The stamps outlive the cards (an evicted card's stamp still blocks an
    // older read), bounded to 4 x the card cache cap. When the oldest stamp
    // is dropped, `_ticketFloor` keeps the highest dropped ticket: a copy
    // from a read at or below it is older than any stamp that was dropped,
    // so it gets no stamp of its own (no cascade: it cannot push out the
    // next stamp) and it replaces a cached copy only when that copy's own
    // ticket ([_cacheTicket]) is older. Memory stays bounded.
    // Only a key with no stamp meets the floor; a key holding a stamp
    // compares tickets directly (checked above) and is stamped in place.
    // A cached card whose stamp was dropped compares against the ticket
    // kept with the cached copy ([_cacheTicket], at most the two card
    // caches): an older copy never replaces it, a newer one does.
    if (held == null && ticket <= _ticketFloor) {
      if (cached && (_cacheTicket[item.key] ?? ticket) >= ticket) return;
    } else {
      _cardTicket.remove(item.key);
      _cardTicket[item.key] = ticket;
      while (_cardTicket.length > EngineForYouService.cardCacheCap * 4) {
        final int dropped = _cardTicket.remove(_cardTicket.keys.first)!;
        if (dropped > _ticketFloor) _ticketFloor = dropped;
      }
    }
    final LinkedHashMap<String, FeedItem> cache = row ? _rowCards : _cards;
    // The other cache's older copy of this card takes the fresh one too
    // (an update in place keeps its order), so the newest copy is shown.
    final LinkedHashMap<String, FeedItem> other = row ? _cards : _rowCards;
    if (other.containsKey(item.key)) other[item.key] = item;
    cache.remove(item.key);
    cache[item.key] = item;
    _cacheTicket[item.key] = ticket;
    while (cache.length > EngineForYouService.cardCacheCap) {
      final String evicted = cache.keys.first;
      cache.remove(evicted);
      if (!other.containsKey(evicted)) _cacheTicket.remove(evicted);
    }
  }

  FeedItem? _cachedCard(String key) => _cards[key] ?? _rowCards[key];

  /// Cards for [posts] in the same order: cached ones reused, the rest
  /// read in one request per kind; posts the server no longer has are
  /// dropped.
  Future<Result<List<FeedItem>>> _display(
    List<FeedPost> posts, {
    bool row = false,
  }) async {
    final List<String> sceneIds = <String>[];
    final List<String> galleryIds = <String>[];
    for (final FeedPost p in posts) {
      if (_cachedCard(p.key) != null) continue;
      (p.type == FeedItemType.scene ? sceneIds : galleryIds).add(p.id);
    }
    if (sceneIds.isNotEmpty || galleryIds.isNotEmpty) {
      final int ticket = ++_readTicket;
      final Result<FeedDisplay> r = await source.display(
        sceneIds: sceneIds,
        galleryIds: galleryIds,
      );
      if (r case Err<FeedDisplay>(:final Failure failure)) {
        return Err<List<FeedItem>>(failure);
      }
      final FeedDisplay d = r.valueOrNull!;
      for (final FeedItem i in <FeedItem>[
        ...d.scenes.values.map(FeedItem.scene),
        ...d.galleries.values.map(FeedItem.gallery),
      ]) {
        _remember(i, ticket, row: row);
      }
    }
    return Ok<List<FeedItem>>(<FeedItem>[
      for (final FeedPost p in posts)
        if (_cachedCard(p.key) case final FeedItem item)
          if (item.hydrated && feedShowsItem(item)) item,
    ]);
  }
}
