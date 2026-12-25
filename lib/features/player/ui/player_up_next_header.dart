/// The header over Up next while a playlist plays (D104 6 A, YouTube's
/// playlist panel): the playlist's name, "3 / 8", the Loop and Shuffle
/// toggles and the arrow that opens and closes the playlist's own list (so
/// does a tap on the name). Nothing shows while For you is the list.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../upnext/up_next_feed.dart';

/// Keys of the playlist header.
abstract final class PlaylistHeaderKeys {
  static const Key header = ValueKey<String>('player-playlist-header');
  static const Key position = ValueKey<String>('player-playlist-position');
  static const Key loop = ValueKey<String>('player-playlist-loop');
  static const Key shuffle = ValueKey<String>('player-playlist-shuffle');
  static const Key list = ValueKey<String>('player-playlist-list');
}

class PlaylistUpNextHeader extends ConsumerWidget {
  const PlaylistUpNextHeader({super.key, this.inset = EdgeInsets.zero});

  final EdgeInsets inset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PlaylistNow? now = ref.watch(
      upNextFeedProvider(UpNextScope.of(context))
          .select((UpNextState s) => s.playlist),
    );
    final bool open = ref.watch(
      upNextFeedProvider(UpNextScope.of(context))
          .select((UpNextState s) => s.listOpen),
    );
    if (now == null) return const SizedBox.shrink();
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final UpNextFeed feed = ref.read(
      upNextFeedProvider(UpNextScope.of(context)).notifier,
    );
    return Padding(
      key: PlaylistHeaderKeys.header,
      padding: EdgeInsets.fromLTRB(
        inset.left,
        StashTokens.space2,
        inset.right,
        StashTokens.space2,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Semantics(
              label: l.playlistPlayingFrom(now.name),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: feed.toggleList,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      now.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall,
                    ),
                    Text(
                      l.playlistPosition(now.position, now.total),
                      key: PlaylistHeaderKeys.position,
                      style: t.bodySmall?.copyWith(color: p.textMuted),
                    ),
                  ],
                ),
              ),
            ),
          ),
          StashIconButton(
            key: PlaylistHeaderKeys.loop,
            icon: Icons.repeat_rounded,
            semanticLabel: l.playlistLoop,
            selected: now.loop,
            variant: StashIconButtonVariant.muted,
            onPressed: () => feed.setPlaylistLoop(!now.loop),
          ),
          StashIconButton(
            key: PlaylistHeaderKeys.shuffle,
            icon: Icons.shuffle_rounded,
            semanticLabel: l.playlistShuffleToggle,
            selected: now.shuffle,
            variant: StashIconButtonVariant.muted,
            onPressed: () => feed.setPlaylistShuffle(!now.shuffle),
          ),
          StashIconButton(
            key: PlaylistHeaderKeys.list,
            icon: open
                ? Icons.keyboard_arrow_up_rounded
                : Icons.keyboard_arrow_down_rounded,
            semanticLabel: open ? l.playlistHideList : l.playlistShowList,
            variant: StashIconButtonVariant.muted,
            onPressed: feed.toggleList,
          ),
        ],
      ),
    );
  }
}
