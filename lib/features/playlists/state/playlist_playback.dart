/// Playing a playlist (D104 6 A): "Play all", "Shuffle" or a tap on a row
/// records what is being played; the player's Up next reads it once when
/// it opens on the first video and follows the playlist (see
/// `UpNextFeed.start`). A video opened any other way plays with For you.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the playlist page asked the player for.
class PlaylistPlayRequest {
  const PlaylistPlayRequest({
    required this.listId,
    required this.name,
    required this.sceneId,
    required this.position,
    required this.total,
    this.shuffleSeed,
  });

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
