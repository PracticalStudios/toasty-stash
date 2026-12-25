/// Markers as chapters (YouTube chapters; D26 segment gaps on the bar,
/// owner finding O-F10): the current chapter's title sits next to the
/// time, and a chapter list jumps to a marker.
///
/// A chapter runs from its marker to the next marker (or the end); before
/// the first marker there is no chapter title. Scenes without markers get
/// nothing (D27.3).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../scene/ui/scene_format.dart';
import 'player_side_sheet.dart';
import 'player_tokens.dart';

/// A scene's markers sorted by start, with an O(log M) lookup.
@immutable
class PlayerChapters {
  PlayerChapters(List<SceneMarkerCard> markers)
    : source = markers,
      markers = List<SceneMarkerCard>.of(markers)
        ..sort(
          (SceneMarkerCard a, SceneMarkerCard b) =>
              a.seconds.compareTo(b.seconds),
        );

  static final PlayerChapters none = PlayerChapters(const <SceneMarkerCard>[]);

  /// The list this was built from (to rebuild only when it changes).
  final List<SceneMarkerCard> source;
  final List<SceneMarkerCard> markers;

  bool get isEmpty => markers.isEmpty;

  /// The chapter playing at [t]: the last marker at or before it.
  SceneMarkerCard? at(Duration t) {
    final int ms = t.inMilliseconds;
    int lo = 0, hi = markers.length - 1;
    SceneMarkerCard? found;
    while (lo <= hi) {
      final int mid = (lo + hi) >> 1;
      if (markers[mid].seconds * 1000 <= ms) {
        found = markers[mid];
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return found;
  }
}

/// The chapter list; returns the marker picked (null = dismissed). A list
/// of any length, so a player panel (D60.5): a full page on phones, a
/// side panel on tablets and wide fullscreen windows.
Future<SceneMarkerCard?> showChapterList(
  BuildContext context, {
  required PlayerChapters chapters,
  required Duration position,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  final SceneMarkerCard? current = chapters.at(position);
  return showPlayerPanel<SceneMarkerCard>(
    context,
    title: l.playerChapters,
    body: (BuildContext sheet) => ListView(
      key: const ValueKey<String>('player-chapter-list'),
      children: <Widget>[
        for (final SceneMarkerCard m in chapters.markers)
          ChapterRow(
            key: ValueKey<String>('player-option-marker-${m.id}'),
            marker: m,
            current: identical(m, current),
            onTap: () => Navigator.of(sheet).pop(m),
          ),
      ],
    ),
  );
}

/// One chapter: its frame, title and time; the playing one in accent.
class ChapterRow extends ConsumerWidget {
  const ChapterRow({
    super.key,
    required this.marker,
    required this.current,
    required this.onTap,
  });

  final SceneMarkerCard marker;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String title = marker.displayTitle;
    final String time = SceneFormat.markerTime(l, marker);
    final String spokenTime = SceneFormat.markerTimeSpoken(l, marker);
    final Color ink = current ? p.accentText : p.textPrimary;
    return StashPressable(
      onTap: onTap,
      semanticLabel: current
          ? '$title, $spokenTime, ${l.playerNowPlaying}'
          : '$title, $spokenTime',
      selected: current,
      excludeSemantics: true,
      borderRadius: BorderRadius.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: StashTokens.space4,
          vertical: StashTokens.space2,
        ),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: PlayerTokens.chapterThumbWidth,
              child: ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(StashTokens.radiusSm),
                ),
                child: AspectRatio(
                  aspectRatio: StashTokens.aspectLandscape,
                  child: MediaImage(
                    image: ref
                        .watch(sessionImageLoaderProvider)
                        ?.provider(marker.screenshotUrl),
                    placeholderSeed: 'marker-${marker.id}',
                    placeholderLabel: title,
                  ),
                ),
              ),
            ),
            const SizedBox(width: StashTokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyLarge?.copyWith(
                      color: ink,
                      fontWeight: current ? FontWeight.w600 : null,
                    ),
                  ),
                  Text(
                    time,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall?.copyWith(
                      color: current ? p.accentText : p.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
