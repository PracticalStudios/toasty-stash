/// How a scene's playlist links read where a group chip would be (D104 8):
/// "In Watch later", "In Road trips", "In 3 playlists". Playlist groups are
/// never shown as groups.
library;

import '../../../data/models/entities/scene.dart' show SceneGroupLink;
import '../../../l10n/app_localizations.dart';
import '../data/playlist_source.dart' show PlaylistInfo, PlaylistLayout;

/// The links of [groups] that are ordinary groups (not the root, not a
/// playlist).
List<SceneGroupLink> ordinaryGroups(
  Iterable<SceneGroupLink> groups,
  Set<String> playlistGroupIds,
) => <SceneGroupLink>[
  for (final SceneGroupLink g in groups)
    if (!playlistGroupIds.contains(g.group.id)) g,
];

/// The line for the playlists among [groups], or null when the scene is in
/// none.
String? playlistLineOf(
  AppLocalizations l,
  Iterable<SceneGroupLink> groups,
  PlaylistLayout layout,
) {
  final List<PlaylistInfo> in_ = <PlaylistInfo>[
    for (final SceneGroupLink g in groups)
      if (layout.byId(g.group.id) case final PlaylistInfo p) p,
  ];
  if (in_.isEmpty) return null;
  if (in_.length > 1) return l.playlistInLists(in_.length);
  final PlaylistInfo p = in_.first;
  return l.playlistInList(p.isWatchLater ? l.playlistWatchLater : p.name);
}
