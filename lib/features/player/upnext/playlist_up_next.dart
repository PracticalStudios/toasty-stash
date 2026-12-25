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
  const PlaylistChunk(this.cards, this.places);

  final List<SceneCard> cards;

  /// The place of each card in the play order.
  final List<int> places;
}

/// One page of the videos being played, in list order or in [shuffleSeed]'s
/// random order.
typedef UpNextPageRead = Future<Result<EntityPage<SceneCard>>> Function(
  int page,
  int perPage,
  int? shuffleSeed,
);

class PlaylistUpNext {
  PlaylistUpNext({required this.page, required this.request})
    : shuffleSeed = request.shuffleSeed,
      _next = request.position + 1,
      total = request.total;

  final UpNextPageRead page;
  final PlaylistPlayRequest request;

  /// A video list ("Play all", D260), not a saved playlist: every video
  /// starts from the beginning and one whose file is missing is skipped.
  bool get isList => request.list != null;

  /// Non-null: the videos come in this seed's random order.
  int? shuffleSeed;

  /// Counts the changes of order: a page read for an earlier one is dropped.
  int _turn = 0;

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
    _turn++;
  }

  /// The next [count] videos, or an empty list after the last one. In a
  /// video list, videos without a file are left out.
  Future<Result<PlaylistChunk>> read(int count) async {
    while (true) {
      final int first = _next;
      final int turn = _turn;
      final Result<EntityPage<SceneCard>> r = await page(
        first ~/ count + 1,
        count,
        shuffleSeed,
      );
      if (turn != _turn) {
        return const Err<PlaylistChunk>(
          TimeoutFailure('Playlist page superseded'),
        );
      }
      if (r case Err<EntityPage<SceneCard>>(:final Failure failure)) {
        return Err<PlaylistChunk>(failure);
      }
      final EntityPage<SceneCard> p = (r as Ok<EntityPage<SceneCard>>).value;
      total = p.count;
      final List<SceneCard> read = p.items.skip(first % count).toList();
      _next = first + read.length;
      final List<SceneCard> cards = <SceneCard>[];
      final List<int> places = <int>[];
      for (int i = 0; i < read.length; i++) {
        if (isList && read[i].files.isEmpty) continue;
        cards.add(read[i]);
        places.add(first + i);
      }
      if (cards.isNotEmpty || read.isEmpty || _next >= p.count) {
        return Ok<PlaylistChunk>(PlaylistChunk(cards, places));
      }
    }
  }
}
