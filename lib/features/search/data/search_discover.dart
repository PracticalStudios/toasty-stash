/// What search shows before anything is typed (D87.4, S5): your performers
/// (favourites first, then the most played) and the top tags by scene
/// count. Three small reads (≤ 12 items each) the first time search opens
/// on a server, kept for the session (a new session reads again). A read
/// that fails leaves its section out, quietly (D57.7–8).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';

/// Pictures in "Your performers".
const int searchDiscoverPeople = 12;

/// Chips in "Top tags".
const int searchDiscoverTags = 12;

class SearchDiscover {
  const SearchDiscover({
    this.performers = const <BrowseItem>[],
    this.tags = const <BrowseItem>[],
  });

  final List<BrowseItem> performers;
  final List<BrowseItem> tags;
}

/// Favourites (most played first), then other played performers, at most
/// [searchDiscoverPeople], each once. O(24).
List<BrowseItem> searchYourPerformers(
  List<BrowseItem> favourites,
  List<BrowseItem> played,
) {
  final Set<String> seen = <String>{};
  return <BrowseItem>[
    for (final BrowseItem p in <BrowseItem>[...favourites, ...played])
      if (seen.add(p.id)) p,
  ].take(searchDiscoverPeople).toList(growable: false);
}

Future<SearchDiscover> _read(BrowseSource src) async {
  Future<List<BrowseItem>> list(
    BrowseKind kind,
    String sort,
    Map<String, dynamic>? filter,
  ) async {
    final Result<BrowsePage> r = await src.list(
      kind,
      page: 1,
      perPage: searchDiscoverPeople,
      sort: sort,
      direction: 'DESC',
      filter: filter,
    );
    return r.valueOrNull?.items ?? const <BrowseItem>[];
  }

  final List<List<BrowseItem>> got = await Future.wait(
    <Future<List<BrowseItem>>>[
      list(BrowseKind.performer, 'play_count', <String, dynamic>{
        'filter_favorites': true,
      }),
      list(BrowseKind.performer, 'play_count', <String, dynamic>{
        'play_count': <String, dynamic>{'value': 0, 'modifier': 'GREATER_THAN'},
      }),
      list(BrowseKind.tag, 'scenes_count', <String, dynamic>{
        'scene_count': <String, dynamic>{
          'value': 0,
          'modifier': 'GREATER_THAN',
        },
      }),
    ],
  );
  return SearchDiscover(
    performers: searchYourPerformers(got[0], got[1]),
    tags: got[2].take(searchDiscoverTags).toList(growable: false),
  );
}

/// The active session's before-typing sections; empty without a session.
final FutureProvider<SearchDiscover> searchDiscoverProvider =
    FutureProvider<SearchDiscover>((Ref ref) async {
      final BrowseSource? src = ref.watch(browseSourceProvider);
      if (src == null) return const SearchDiscover();
      return _read(src);
    });
