part of 'foryou_service.dart';

// Display: the card cache and the per-kind display read for the winners.

extension _ForYouServiceDisplay on EngineForYouService {
  void _remember(FeedItem item) {
    _cards.remove(item.key);
    _cards[item.key] = item;
    while (_cards.length > EngineForYouService.cardCacheCap) {
      _cards.remove(_cards.keys.first);
    }
  }

  /// Cards for [posts] in the same order: cached ones reused, the rest
  /// read in one request per kind; posts the server no longer has are
  /// dropped.
  Future<Result<List<FeedItem>>> _display(List<FeedPost> posts) async {
    final List<String> sceneIds = <String>[];
    final List<String> galleryIds = <String>[];
    for (final FeedPost p in posts) {
      if (_cards.containsKey(p.key)) continue;
      (p.type == FeedItemType.scene ? sceneIds : galleryIds).add(p.id);
    }
    if (sceneIds.isNotEmpty || galleryIds.isNotEmpty) {
      final Result<FeedDisplay> r = await source.display(
        sceneIds: sceneIds,
        galleryIds: galleryIds,
      );
      if (r case Err<FeedDisplay>(:final Failure failure)) {
        return Err<List<FeedItem>>(failure);
      }
      final FeedDisplay d = r.valueOrNull!;
      d.scenes.values.map(FeedItem.scene).forEach(_remember);
      d.galleries.values.map(FeedItem.gallery).forEach(_remember);
    }
    return Ok<List<FeedItem>>(<FeedItem>[
      for (final FeedPost p in posts)
        if (_cards[p.key] case final FeedItem item)
          if (item.hydrated && feedShowsItem(item)) item,
    ]);
  }
}
