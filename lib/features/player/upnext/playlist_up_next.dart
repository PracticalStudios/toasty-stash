/// Up next while a playlist plays (D104 6 A): the playlist replaces For
/// you as the list that follows the video. The playlist is read 20 videos
/// at a time from the video that started it, in playlist order or in a
/// random order (Shuffle: the server's own `random_<seed>` sort, so a
/// 1000-video playlist is never read whole); it stops after the last one
/// unless Loop is on.
///
/// This class only knows how to read the next videos; the feed
/// (`UpNextFeed`) owns the list the player shows.
library;

import 'dart:math';

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart'
    show EntityPage, SceneCard;
import '../../playlists/data/playlist_source.dart' show PlaylistSource;
import '../../playlists/state/playlist_playback.dart';

/// What the player's Up next header shows while a playlist plays.
class PlaylistNow {
  const PlaylistNow({
    required this.name,
    required this.position,
    required this.total,
    required this.loop,
    required this.shuffle,
  });

  final String name;

  /// 1-based place of the playing video in the play order.
  final int position;
  final int total;
  final bool loop;
  final bool shuffle;

  PlaylistNow copyWith({
    int? position,
    int? total,
    bool? loop,
    bool? shuffle,
  }) => PlaylistNow(
    name: name,
    position: position ?? this.position,
    total: total ?? this.total,
    loop: loop ?? this.loop,
    shuffle: shuffle ?? this.shuffle,
  );
}

/// Videos read at once and the place of the first one in the play order.
class PlaylistChunk {
  const PlaylistChunk(this.cards, this.first);

  final List<SceneCard> cards;
  final int first;
}

class PlaylistUpNext {
  PlaylistUpNext({required this.source, required this.request})
    : shuffleSeed = request.shuffleSeed,
      _next = request.position + 1,
      total = request.total;

  final PlaylistSource source;
  final PlaylistPlayRequest request;

  String get listId => request.listId;

  /// Non-null: the videos come in this seed's random order.
  int? shuffleSeed;

  int total;
  bool loop = false;

  /// Place in the play order of the next video to read.
  int _next;

  bool get shuffled => shuffleSeed != null;

  /// A fresh random order (the seed is kept for the page-by-page reads).
  static int newSeed() => Random().nextInt(1 << 30);

  /// Starts again from the first video (Loop reached the end).
  void rewind() => _next = 0;

  /// Changes the order: [seed] non-null shuffles, null is playlist order
  /// again, reading on from place [from].
  void reorder(int? seed, {int from = 0}) {
    shuffleSeed = seed;
    _next = from;
  }

  /// The next [count] videos, or an empty list after the last one.
  Future<Result<PlaylistChunk>> read(int count) async {
    final int first = _next;
    final Result<EntityPage<SceneCard>> r = await source.scenesOf(
      listId,
      page: first ~/ count + 1,
      perPage: count,
      shuffleSeed: shuffleSeed,
    );
    return r.map((EntityPage<SceneCard> p) {
      total = p.count;
      final List<SceneCard> cards = p.items.skip(first % count).toList();
      _next = first + cards.length;
      return PlaylistChunk(cards, first);
    });
  }
}
