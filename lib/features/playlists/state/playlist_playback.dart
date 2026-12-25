/// Playing a playlist (D104 6 A): "Play all", "Shuffle" or a tap on a row
/// records what is being played; the player's Up next reads it once when
/// it opens on the first video and follows the playlist (see
/// `UpNextFeed.start`). A video opened any other way plays with For you.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The words of a video list that is played (D260): what the list asks the
/// server for, so Up next reads the same videos in the same order.
class SceneListQuery {
  const SceneListQuery({
    this.sort,
    this.direction,
    this.q,
    this.filter,
    this.ids,
  });

  /// Raw sort key; a Random sort carries its seed (`random_<seed>`).
  final String? sort;
  final String? direction;
  final String? q;

  /// The list's `SceneFilterType` input, or null.
  final Map<String, dynamic>? filter;

  /// Non-null: every video of the list in its order at the tap, read once
  /// (a list that playing changes, [changesWhilePlaying]); these are played
  /// instead of reading the list again.
  final List<String>? ids;

  /// Playing a video writes to these, so a sort or filter on one moves or
  /// drops videos of the list being played: reading it by position would
  /// skip some.
  static const Set<String> watchFields = <String>{
    'last_o_at',
    'last_played_at',
    'o_counter',
    'play_count',
    'play_duration',
    'resume_time',
  };

  bool get changesWhilePlaying {
    bool watched(Object? node) => switch (node) {
      final Map<Object?, Object?> m => m.entries.any(
        (MapEntry<Object?, Object?> e) =>
            watchFields.contains(e.key) || watched(e.value),
      ),
      final List<Object?> l => l.any(watched),
      _ => false,
    };
    return watchFields.contains(sort) || watched(filter);
  }
}

/// What the playlist page asked the player for.
class PlaylistPlayRequest {
  const PlaylistPlayRequest({
    required this.listId,
    required this.name,
    required this.sceneId,
    required this.position,
    required this.total,
    this.shuffleSeed,
    this.list,
  });

  /// Non-null: not a saved playlist but a list of videos ("Play all", "Play
  /// from here", D260): these are its words, [listId] is empty, and every
  /// video starts from the beginning.
  final SceneListQuery? list;

  final String listId;
  final String name;

  /// The first video (the player opens on it).
  final String sceneId;

  /// Its place in the play order, 0-based (a row tap: the row's place; a
  /// shuffle: 0).
  final int position;

  /// Videos in the playlist.
  final int total;

  /// Non-null: the playlist plays in this seed's random order.
  final int? shuffleSeed;
}

class PlaylistPlayRequests extends Notifier<PlaylistPlayRequest?> {
  @override
  PlaylistPlayRequest? build() => null;

  void request(PlaylistPlayRequest r) => state = r;

  /// The video list request ("Play all") not taken yet, or null.
  PlaylistPlayRequest? get pendingList => state?.list == null ? null : state;

  /// [r] is over (its player page holds it, or it never will).
  void drop(PlaylistPlayRequest r) {
    if (identical(state, r)) state = null;
  }

  /// The request for [sceneId] (taken once), or null.
  PlaylistPlayRequest? take(String sceneId) {
    final PlaylistPlayRequest? r = state;
    if (r == null) return null;
    state = null;
    return r.sceneId == sceneId ? r : null;
  }
}

final NotifierProvider<PlaylistPlayRequests, PlaylistPlayRequest?>
playlistPlayRequestProvider =
    NotifierProvider<PlaylistPlayRequests, PlaylistPlayRequest?>(
      PlaylistPlayRequests.new,
    );
