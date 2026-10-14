/// The playlist convention's plain data (D104): names and markers, the
/// layout found on the server, and the membership changes a write applies.
library;

/// Names the app looks for and creates (D104 1 A). The tag and the root
/// are found by these names only when the ids are not known; renaming a
/// playlist or Watch later never breaks them (see [PlaylistRepository]).
abstract final class PlaylistNames {
  static const String tag = 'Playlist';
  static const String root = 'Playlists';
  static const String watchLater = 'Watch later';

  /// Caption on the root-to-Watch-later link: how Watch later is found
  /// again after the owner renames it in the web UI.
  static const String watchLaterCaption = 'watch-later';

  /// Used when the owner already has a tag called "Playlist" of their own.
  static const String tagAlt = 'Playlist (Stash Champ)';

  /// The app's marker: only a tag whose description starts with
  /// [tagMarker] and a group whose synopsis starts with [rootMarker] are
  /// adopted, so the owner's own "Playlist" tag or "Playlists" group is
  /// never taken over. Once found, the ids are cached, so renaming (or
  /// editing the text) is safe.
  static const String tagMarker = 'Used by Stash Champ for playlists.';
  static const String rootMarker = 'Playlists made in Stash Champ.';

  /// Written by older builds of this branch only. Nothing writes it any
  /// more: the app tag on the child authorizes a delete, never this text
  /// (D147 r2 P4). Kept as the name of that legacy marker.
  static const String playlistMarker = 'Playlist created by Toasty Stash.';

  static const String tagDescription =
      '$tagMarker Safe to rename; deleting it un-hides the playlists.';
  static const String rootSynopsis =
      '$rootMarker Each sub-group is one playlist.';
}

/// The ids found once and kept per server (a rename never loses them).
class PlaylistIds {
  const PlaylistIds({this.tagId, this.rootId, this.watchLaterId});

  final String? tagId;
  final String? rootId;
  final String? watchLaterId;

  @override
  bool operator ==(Object other) =>
      other is PlaylistIds &&
      other.tagId == tagId &&
      other.rootId == rootId &&
      other.watchLaterId == watchLaterId;

  @override
  int get hashCode => Object.hash(tagId, rootId, watchLaterId);
}

/// Where [PlaylistIds] are kept (the feature layer stores them per server
/// on the device).
abstract interface class PlaylistIdStore {
  Future<PlaylistIds?> read();
  Future<void> write(PlaylistIds ids);
}

/// One playlist: a sub-group of the root.
class PlaylistInfo {
  const PlaylistInfo({
    required this.id,
    required this.name,
    this.sceneCount = 0,
    this.hasTag = true,
    this.isWatchLater = false,
    this.tagIds = const <String>[],
  });

  /// The virtual Watch later that exists before the first save: no group
  /// on the server yet (`id` empty). Nothing is written until a save.
  const PlaylistInfo.virtualWatchLater()
    : id = '',
      name = PlaylistNames.watchLater,
      sceneCount = 0,
      hasTag = true,
      isWatchLater = true,
      tagIds = const <String>[];

  final String id;
  final String name;
  final int sceneCount;

  /// The group carries the Playlist tag.
  final bool hasTag;
  final bool isWatchLater;
  final List<String> tagIds;

  bool get isVirtual => id.isEmpty;
}

/// What the server holds of the convention: the tag, the root and the
/// playlists in order (Watch later first). All fields are null / empty
/// before the first save.
class PlaylistLayout {
  const PlaylistLayout({
    this.tagId,
    this.rootId,
    this.rootTagIds = const <String>[],
    this.playlists = const <PlaylistInfo>[],
    this.orphans = const <PlaylistInfo>[],
  });

  static const PlaylistLayout none = PlaylistLayout();

  final String? tagId;
  final String? rootId;

  /// Tags on the root group (the Playlist tag is put back when missing).
  final List<String> rootTagIds;
  final List<PlaylistInfo> playlists;

  /// Tagged groups that sit in no group while the root is gone (the owner
  /// deleted it in the web UI): "Restore playlists" links them back.
  final List<PlaylistInfo> orphans;

  bool get canRestore => rootId == null && orphans.isNotEmpty;

  /// Real Watch later, or null when it does not exist yet.
  PlaylistInfo? get watchLater {
    for (final PlaylistInfo p in playlists) {
      if (p.isWatchLater) return p;
    }
    return null;
  }

  /// Ids of every playlist group and the root: what the app hides from its
  /// Groups views and what a scene's group chips leave out.
  Set<String> get groupIds => <String>{
    ?rootId,
    for (final PlaylistInfo p in playlists) p.id,
  };

  PlaylistInfo? byId(String id) {
    for (final PlaylistInfo p in playlists) {
      if (p.id == id) return p;
    }
    return null;
  }
}

/// One scene's change of playlist links: [put] sets the number in a
/// playlist (adds it when the scene is not in it), [drop] removes it.
class MembershipChange {
  const MembershipChange(
    this.sceneId, {
    this.put = const <String, int>{},
    this.add = const <String, int>{},
    this.drop = const <String>{},
  });

  final String sceneId;

  /// Numbers set only where the scene is NOT in that playlist yet (a save:
  /// a video already there keeps its place, never renumbered).
  final Map<String, int> add;
  final Map<String, int> put;
  final Set<String> drop;
}

/// A played scene of Watch later ("Remove watched videos").
class WatchedScene {
  const WatchedScene({
    required this.sceneId,
    required this.sceneIndex,
    required this.playCount,
    required this.resumeSeconds,
  });

  final String sceneId;
  final int? sceneIndex;
  final int playCount;
  final double resumeSeconds;
}
