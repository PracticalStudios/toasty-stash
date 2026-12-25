/// The playing list's own videos, opened from the top of Up next ("Play
/// all" and saved playlists): a row per video with its place, the playing
/// one marked. In a box beside the video (and on an upright tablet), and as
/// the panel under the video on a phone.
///
/// The list is read a page at a time as its rows come into view, at most
/// [PlayRows.keptPages] pages kept (6 x 20 cards of ~2 KB: ~240 KB), so a
/// list of thousands is never read or built whole.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/ui/browse_strings.dart';
import '../upnext/up_next_feed.dart';
import 'player_up_next_header.dart';

/// A tap on a row: the video, its place in the play order (0-based) and the
/// number the header shows for it.
typedef PlayRowTap = void Function(SceneCard card, int place, int position);

/// The player's taps on the playing list and on the suggestions beside it.
class UpNextListActions extends InheritedWidget {
  const UpNextListActions({
    super.key,
    required this.onRow,
    required this.onSuggestion,
    required super.child,
  });

  final PlayRowTap onRow;
  final ValueChanged<SceneCard> onSuggestion;

  static UpNextListActions? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UpNextListActions>();

  @override
  bool updateShouldNotify(UpNextListActions old) =>
      old.onRow != onRow || old.onSuggestion != onSuggestion;
}

/// The list in a box of its own, [height] tall, scrolling inside.
class PlayBox extends StatelessWidget {
  const PlayBox({super.key, required this.height, required this.onRow});

  final double height;
  final PlayRowTap? onRow;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusThumb),
    );
    return Container(
      key: const ValueKey<String>('player-playlist-box'),
      height: height,
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: p.outline),
        borderRadius: radius,
      ),
      decoration: const BoxDecoration(borderRadius: radius),
      child: Material(
        color: p.surface,
        child: PlayRows(onRow: onRow),
      ),
    );
  }
}

/// Phone: the top and the list under the video, down to the foot of the
/// screen.
class PlayPanel extends StatelessWidget {
  const PlayPanel({super.key, required this.onRow});

  final PlayRowTap? onRow;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    return Material(
      key: const ValueKey<String>('player-playlist-panel'),
      color: p.surface,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: StashTokens.space1),
            child: PlaylistUpNextHeader(
              inset: EdgeInsets.only(
                left: StashTokens.gutterCompact + safe.left,
                right: StashTokens.gutterCompact + safe.right,
              ),
            ),
          ),
          Divider(
            height: StashTokens.space1 / 4,
            thickness: StashTokens.space1 / 4,
            color: p.outlineVariant,
          ),
          Expanded(
            child: PlayRows(
              onRow: onRow,
              thumb: 128,
              pad: StashTokens.space4,
              bottom: safe.bottom,
            ),
          ),
        ],
      ),
    );
  }
}

/// The rows. They open with the playing video in view (at the top, or as
/// near as the end of the list lets it be) and keep it in view as the list
/// moves on.
class PlayRows extends ConsumerStatefulWidget {
  const PlayRows({
    super.key,
    required this.onRow,
    this.thumb = 112,
    this.pad = StashTokens.space3,
    this.bottom = 0,
  });

  final PlayRowTap? onRow;
  final double thumb, pad, bottom;

  /// Videos read at once, and pages kept.
  static const int pageSize = 20;
  static const int keptPages = 6;

  /// The height of a row with a [thumb] wide picture at this text size: two
  /// title lines and the facts line must fit too.
  static double rowExtent(BuildContext context, double thumb) {
    final TextTheme t = Theme.of(context).textTheme;
    final TextScaler scale = MediaQuery.textScalerOf(context);
    double line(TextStyle? s) =>
        scale.scale(s?.fontSize ?? 14) * (s?.height ?? 1.4);
    final double text = 2 * line(t.titleSmall) + line(t.bodySmall);
    final double picture = thumb * 9 / 16;
    return (text > picture ? text.ceilToDouble() : picture) +
        2 * StashTokens.space2;
  }

  /// The height of the header above the rows.
  static double headerExtent(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    final TextScaler scale = MediaQuery.textScalerOf(context);
    double line(TextStyle? s) =>
        scale.scale(s?.fontSize ?? 14) * (s?.height ?? 1.4);
    final double text = line(t.titleSmall) + line(t.bodySmall);
    return (text > StashTokens.minTouchTarget
            ? text
            : StashTokens.minTouchTarget) +
        2 * StashTokens.space2;
  }

  @override
  ConsumerState<PlayRows> createState() => _PlayRowsState();
}

class _PlayRowsState extends ConsumerState<PlayRows> {
  final Map<int, List<SceneCard>> _pages = <int, List<SceneCard>>{};
  final Set<int> _reading = <int>{};
  final Set<int> _failed = <int>{};
  ScrollController? _scroll;
  Object? _order;
  int _at = -1;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  Future<void> _read(UpNextFeed feed, int page) async {
    final Object? order = _order;
    if (!mounted || _pages.containsKey(page) || !_reading.add(page)) return;
    final Future<Result<EntityPage<SceneCard>>>? read = feed.orderPage(
      page,
      PlayRows.pageSize,
    );
    final Result<EntityPage<SceneCard>>? r = read == null ? null : await read;
    if (!mounted || order != _order) return;
    setState(() {
      _reading.remove(page);
      if (r case Ok<EntityPage<SceneCard>>(
        :final EntityPage<SceneCard> value,
      )) {
        _pages[page] = value.items;
        while (_pages.length > PlayRows.keptPages) {
          _pages.remove(
            _pages.keys.reduce(
              (int a, int b) => (a - page).abs() > (b - page).abs() ? a : b,
            ),
          );
        }
      } else {
        _failed.add(page);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final UpNextKey key = UpNextScope.of(context);
    final UpNextState s = ref.watch(upNextFeedProvider(key));
    final PlaylistNow? now = s.playlist;
    if (now == null) return const SizedBox.shrink();
    final UpNextFeed feed = ref.read(upNextFeedProvider(key).notifier);
    if (_order != feed.orderKey) {
      _order = feed.orderKey;
      _pages.clear();
      _reading.clear();
      _failed.clear();
      _scroll?.dispose();
      _scroll = null;
      _at = -1;
    }
    // The video ahead of the order leads the rows: the playing one when its
    // place is not known, else the one Shuffle started from.
    final int? place = feed.playingPlace;
    final SceneCard? playing = feed.playingCard;
    final SceneCard? first = place == null && playing != null
        ? playing
        : feed.leadCard;
    final int lead = first == null ? 0 : 1;
    final int at = place == null ? 0 : place + lead;
    final int count = now.total + lead;
    // Where the playing row shows: the leading video's own row is left out.
    final int top =
        place != null && first != null && (feed.leadPlace ?? place) < place
        ? at - 1
        : at;
    SceneCard? cardAt(int row) {
      if (row == 0 && first != null) return first;
      if (row == at && playing != null) return playing;
      final int i = row - lead;
      final int page = i ~/ PlayRows.pageSize + 1;
      final List<SceneCard>? cards = _pages[page];
      final int k = i % PlayRows.pageSize;
      return cards == null || k >= cards.length ? null : cards[k];
    }

    final double extent = PlayRows.rowExtent(context, widget.thumb);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double end = count * extent + widget.bottom - box.maxHeight;
        final ScrollController scroll = _scroll ??= ScrollController(
          initialScrollOffset: (top * extent).clamp(0, end < 0 ? 0 : end),
          // A new order opens at its own playing row, not at the old offset.
          keepScrollOffset: false,
        );
        if (_at >= 0 && _at != top) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || !scroll.hasClients) return;
            final ScrollPosition p = scroll.position;
            final double y = top * extent;
            if (y < p.pixels || y + extent > p.pixels + p.viewportDimension) {
              scroll.jumpTo(y.clamp(0, p.maxScrollExtent));
            }
          });
        }
        _at = top;
        // Keyed by the order: the scroll position belongs to it.
        return KeyedSubtree(
          key: ValueKey<Object?>(_order),
          child: ListView.builder(
            key: const ValueKey<String>('player-playlist-rows'),
            controller: scroll,
            primary: false,
            padding: EdgeInsets.only(bottom: widget.bottom),
            itemCount: count,
            // The playing video, leading, is not shown a second time.
            itemExtentBuilder: (int i, _) {
              if (i >= count) return null;
              return i > 0 && first != null && cardAt(i)?.id == first.id
                  ? 0
                  : extent;
            },
            itemBuilder: (BuildContext context, int i) {
              final SceneCard? card = cardAt(i);
              if (card == null) {
                final int page = (i - lead) ~/ PlayRows.pageSize + 1;
                if (_failed.contains(page)) {
                  // Retry on every sixth row: one is always in view.
                  if (i % 6 != 0) return const SizedBox.shrink();
                  return _Failed(
                    onRetry: () => setState(() {
                      _failed.remove(page);
                      _reading.remove(page);
                    }),
                  );
                }
                if (!_reading.contains(page) && !_pages.containsKey(page)) {
                  Future<void>.microtask(() => _read(feed, page));
                }
                return const SizedBox.shrink();
              }
              if (i > 0 && first != null && card.id == first.id) {
                return const SizedBox.shrink();
              }
              final int number = feed.numberAt(card.id, i - lead);
              return PlayRow(
                card: card,
                number: number,
                playing: i == at,
                thumb: widget.thumb,
                pad: widget.pad,
                onTap: i == at || widget.onRow == null
                    ? null
                    : () => widget.onRow!(card, i - lead, number),
              );
            },
          ),
        );
      },
    );
  }
}

/// A page of rows that could not be read.
class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return Center(
      child: StashButton(
        label: l.playerRetry,
        variant: StashButtonVariant.text,
        onPressed: onRetry,
      ),
    );
  }
}

/// One video of the list: its number (a play mark on the playing one),
/// picture, title and "1080p · 24:10".
class PlayRow extends ConsumerWidget {
  const PlayRow({
    super.key,
    required this.card,
    required this.number,
    required this.playing,
    required this.thumb,
    required this.pad,
    required this.onTap,
  });

  final SceneCard card;
  final int number;
  final bool playing;
  final double thumb, pad;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final BrowseItem item = BrowseItem.fromScene(card);
    final String facts = <String>[
      ?BrowseStrings.resolution(item.shortSide),
      if ((item.durationSeconds ?? 0) > 0)
        BrowseStrings.duration(item.durationSeconds!),
    ].join(' · ');
    return Semantics(
      key: ValueKey<String>('player-playlist-row-${card.id}'),
      button: true,
      selected: playing,
      child: InkWell(
        onTap: onTap,
        child: ColoredBox(
          color: playing
              ? p.action.withValues(alpha: StashTokens.accentSoftOpacity)
              : Colors.transparent,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: pad,
              vertical: StashTokens.space2,
            ),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: MediaQuery.textScalerOf(context)
                      .scale(StashTokens.space5 + StashTokens.space1),
                  child: playing
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: Icon(
                            Icons.play_arrow_rounded,
                            size: StashTokens.iconSm,
                            color: p.action,
                          ),
                        )
                      : Text(
                          '$number',
                          maxLines: 1,
                          softWrap: false,
                          style: t.bodySmall?.copyWith(color: p.textMuted),
                        ),
                ),
                ClipRRect(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(StashTokens.radiusSm),
                  ),
                  child: SizedBox(
                    width: thumb,
                    height: thumb * 9 / 16,
                    child: MediaImage(
                      image: ref
                          .watch(sessionImageLoaderProvider)
                          ?.provider(item.imageUrl),
                      placeholderSeed: 'scene-${item.id}',
                      placeholderLabel: item.title,
                    ),
                  ),
                ),
                const SizedBox(width: StashTokens.space3),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.titleSmall,
                      ),
                      Text(
                        playing ? l.playerNowPlaying : facts,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.copyWith(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
