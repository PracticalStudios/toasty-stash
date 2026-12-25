/// The player's Up next list (D43, D45.5; YouTube watch page, D52.1,
/// D52.2 and D71.1): For you recommendations for the playing scene, with
/// no title over them, as the Home card (D28.1): a 16:9 frame with the
/// title and meta under it.
///
/// * Under the video on a phone: one card per row, the frame edge to edge
///   (square corners) and the text inset like the page (YouTube).
/// * Under the video on a tablet (portrait): Home's grid columns inside
///   the page gutters.
/// * The side column (tablet landscape) and the fullscreen panel: the
///   same big cards, one per row, as wide as the column.
///
/// The list is endless: a row near its end asks [UpNextFeed.rowBuilt] for
/// the next page; a loading row, or an error row with Retry, ends it.
/// Positions whose cards were dropped from memory (B2-4) show still
/// placeholders of the same size.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SliverConstraints;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/ui/browse_card.dart';
import '../upnext/up_next_feed.dart';
import 'player_play_list.dart';
import 'player_screen_providers.dart' show playerLeaseProvider;
import 'player_tokens.dart';
import 'player_up_next_header.dart';

export 'player_play_list.dart' show PlayRowTap, UpNextListActions;

/// Opens a performer's page from an Up next card's circle (D66.1). The
/// player provides it so the circle takes the same path as the header's
/// performer chips ([_openPage]): the player closes, then the page opens
/// on the stack below. Pushing a page straight from under the open player
/// overlay collides the shell's page keys, so the inherited opener is
/// required for the circle to be tappable.
class UpNextPerformerOpener extends InheritedWidget {
  const UpNextPerformerOpener({
    super.key,
    required this.open,
    required super.child,
  });

  /// Opens the performer's page.
  final ValueChanged<PerformerRef> open;

  static UpNextPerformerOpener? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UpNextPerformerOpener>();

  @override
  bool updateShouldNotify(UpNextPerformerOpener old) => old.open != open;
}

/// The Up next cards as a sliver: skeleton cards while the first page
/// loads, a retry line when it failed, a note when there is nothing.
/// Rows are built lazily.
class UpNextSliver extends ConsumerWidget {
  const UpNextSliver({
    super.key,
    required this.onPick,
    this.side = false,
    this.onPerformer,
    this.inset = EdgeInsets.zero,
    this.pending = false,
    this.onRow,
    this.onSuggestion,
  });

  /// A card was tapped (plays it). While a playlist plays: the next one.
  final ValueChanged<SceneCard> onPick;

  /// While a playlist plays: a row of its opened list, and a suggestion,
  /// were tapped; null falls back to the inherited [UpNextListActions].
  final PlayRowTap? onRow;
  final ValueChanged<SceneCard>? onSuggestion;

  /// The side column or the fullscreen panel: one card per row, as wide
  /// as the column; false: under the video (Home's grid columns, edge to
  /// edge on a phone).
  final bool side;

  /// Opens a performer's page (the circle on a card); null falls back to
  /// the inherited [UpNextPerformerOpener] (the player's own path), and
  /// with neither the circle stays part of the card's tap.
  final ValueChanged<PerformerRef>? onPerformer;

  /// The page gutters (start and end). Cards sit inside them, except the
  /// one-per-row cards under the video on a phone, whose frames run edge
  /// to edge with only the text inset (D71.1).
  final EdgeInsets inset;

  /// The player's scene is loading or loaded: until Up next starts on it
  /// (with a server to read it from), the card slots show as skeletons
  /// from the page's first frame (D83.3: the page slides up whole) instead
  /// of "nothing up next".
  final bool pending;

  /// Skeleton cards while loading.
  static const int skeletonRows = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // D104 6 A: while a playlist plays, its header sits over its next video,
    // and the suggestions follow.
    final UpNextKey key = UpNextScope.of(context);
    if (ref.watch(
          upNextFeedProvider(key).select((UpNextState s) => s.playlist),
        ) ==
        null) {
      return _list(context, ref);
    }
    return SliverLayoutBuilder(
      builder: (BuildContext context, SliverConstraints box) => Consumer(
        builder: (BuildContext context, WidgetRef ref, _) =>
            _playlist(context, ref, box, key),
      ),
    );
  }

  /// The playlist's top, then its next video's card (closed) or its own list
  /// (open), then "Suggestions" and their cards. Under the video on an
  /// upright tablet the two are side by side.
  Widget _playlist(
    BuildContext context,
    WidgetRef ref,
    SliverConstraints box,
    UpNextKey key,
  ) {
    final UpNextState s = ref.watch(upNextFeedProvider(key));
    final PlaylistNow? now = s.playlist;
    if (now == null) return _list(context, ref);
    final UpNextFeed feed = ref.read(upNextFeedProvider(key).notifier);
    final UpNextKey sugKey = feed.suggestionsKey;
    final UpNextState sug = ref.watch(upNextFeedProvider(sugKey));
    final UpNextFeed sugFeed = ref.read(upNextFeedProvider(sugKey).notifier);
    final UpNextListActions? actions = UpNextListActions.maybeOf(context);
    final ValueChanged<SceneCard> pickSuggestion =
        onSuggestion ?? actions?.onSuggestion ?? onPick;
    final PlayRowTap? row = onRow ?? actions?.onRow;

    // The next video: none after the last one.
    final SceneCard? next = s.next;
    final bool last = !now.loop && now.position >= now.total;
    final bool nextComing =
        next == null && !last && (s.loading || s.loadingMore);
    final bool nextFailed = next == null && !last && (s.failed || s.moreFailed);
    // The title and the section come with the first suggestion: none, still
    // loading or failed leaves nothing behind (the whole library playing).
    final bool some = sug.length > 0;
    Widget title(EdgeInsets padding) => Padding(
      padding: padding,
      child: Text(
        AppLocalizations.of(context).playerSuggestions,
        key: const ValueKey<String>('player-suggestions-title'),
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
    final Widget below = title(
      EdgeInsets.fromLTRB(
        inset.left,
        StashTokens.space1,
        inset.right,
        StashTokens.space3,
      ),
    );
    Widget suggestions(UpNextState state) =>
        _list(context, ref, given: state, from: sugKey, pick: pickSuggestion);
    Widget nextCard() => _list(
      context,
      ref,
      given: s.copyWith(
        loading: next == null && nextComing,
        items: <SceneCard>[?next],
        gapAt: 0,
        gap: 0,
        loadingMore: false,
        moreFailed: false,
        exhausted: true,
      ),
      from: key,
      pick: onPick,
      built: (_) {},
      tail: false,
    );

    final double width = box.crossAxisExtent - inset.horizontal;
    final int columns = side
        ? 1
        : MediaGridLayout.of(context, gridWidth: width).columns;
    final bool two =
        columns > 1 &&
        MediaQuery.sizeOf(context).width >= 600 &&
        (next != null || nextComing || s.listOpen);
    if (two) {
      final MediaGridLayout grid = MediaGridLayout.of(
        context,
        gridWidth: width,
      );
      final double col = grid.cardWidth;
      final Widget top = SliverToBoxAdapter(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: inset.left + col,
              child: PlaylistUpNextHeader(
                inset: EdgeInsets.only(left: inset.left),
              ),
            ),
            const SizedBox(width: StashTokens.cardGap),
            if (some) title(const EdgeInsets.only(top: 14)),
          ],
        ),
      );
      if (!s.listOpen) {
        // The next video is the first card of the grid; the suggestions
        // follow it.
        final List<SceneCard> cards = <SceneCard>[?next, ...sug.items];
        return SliverMainAxisGroup(
          slivers: <Widget>[
            top,
            if (!some)
              nextCard()
            else
              _list(
                context,
                ref,
                given: sug.copyWith(
                  items: cards,
                  gapAt: next != null ? 1 + sug.gapAt : 0,
                  // Its place waits for it while it is read.
                  gap: nextComing ? 1 : sug.gap,
                ),
                from: sugKey,
                pick: (SceneCard c) =>
                    c.id == next?.id ? onPick(c) : pickSuggestion(c),
                built: (int i) => sugFeed.rowBuilt(i - 1),
              ),
          ],
        );
      }
      // Open: the list takes the first column, two cards tall; suggestions
      // stand beside it and go on under it.
      final double card = MediaCardMetrics.cardSize(context, col).height;
      final int beside = 2 * (columns - 1);
      Widget beneath(int i) => SizedBox(
        width: col,
        height: card,
        child: i < sug.length
            ? _card(
                context,
                AppLocalizations.of(context),
                sug,
                i,
                bleed: false,
                pick: pickSuggestion,
              )
            : null,
      );
      return SliverMainAxisGroup(
        slivers: <Widget>[
          top,
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(
                left: inset.left,
                right: inset.right,
                bottom: StashTokens.gridRowGap,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: col,
                    child: PlayBox(
                      height: 2 * card + StashTokens.gridRowGap,
                      onRow: row,
                    ),
                  ),
                  const SizedBox(width: StashTokens.cardGap),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        for (int r = 0; r < 2; r++) ...<Widget>[
                          if (r > 0)
                            const SizedBox(height: StashTokens.gridRowGap),
                          Row(
                            children: <Widget>[
                              for (int k = 0; k < columns - 1; k++) ...<Widget>[
                                if (k > 0)
                                  const SizedBox(width: StashTokens.cardGap),
                                beneath(r * (columns - 1) + k),
                              ],
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (sug.length > beside)
            suggestions(
              sug.copyWith(
                items: sug.items.sublist(math.min(beside, sug.items.length)),
                gapAt: math.max(0, sug.gapAt - beside),
              ),
            ),
        ],
      );
    }

    // One column: the header stays over the first column of a tablet grid.
    final bool half = !side && columns > 1;
    final double room =
        box.viewportMainAxisExtent -
        math.min(box.precedingScrollExtent, StashTokens.space3) -
        PlayRows.headerExtent(context) -
        (some && box.viewportMainAxisExtent > 600 ? 104 : StashTokens.space4);
    return SliverMainAxisGroup(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: PlaylistUpNextHeader(
            inset: half
                ? inset.copyWith(
                    right: (box.crossAxisExtent + StashTokens.cardGap) / 2,
                  )
                : inset,
          ),
        ),
        if (s.listOpen)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(
                left: inset.left,
                right: inset.right,
                bottom: StashTokens.gridRowGap,
              ),
              child: PlayBox(
                height: math.max(room, PlayRows.rowExtent(context, 112)),
                onRow: row,
              ),
            ),
          )
        else if (next != null || nextFailed)
          nextFailed
              ? _list(
                  context,
                  ref,
                  given: s.copyWith(
                    items: const <SceneCard>[],
                    gapAt: 0,
                    gap: 0,
                    loading: false,
                    failed: true,
                  ),
                  from: key,
                )
              : nextCard()
        else if (nextComing)
          SliverPadding(
            padding: EdgeInsets.only(left: inset.left, right: inset.right),
            sliver: const SliverToBoxAdapter(child: _CardSkeleton()),
          ),
        if (some) ...<Widget>[
          SliverToBoxAdapter(child: below),
          suggestions(sug),
        ],
      ],
    );
  }

  /// The cards of one list: the player's own, or [given] (read from the
  /// feed [from]) with [pick] as their tap.
  Widget _list(
    BuildContext context,
    WidgetRef ref, {
    UpNextState? given,
    UpNextKey? from,
    ValueChanged<SceneCard>? pick,
    void Function(int last)? built,
    bool tail = true,
  }) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final UpNextKey key = from ?? UpNextScope.of(context);
    final UpNextState s = given ?? ref.watch(upNextFeedProvider(key));
    final UpNextFeed feed = ref.read(upNextFeedProvider(key).notifier);
    final EdgeInsets gutters = EdgeInsets.only(
      left: inset.left,
      right: inset.right,
    );
    if (s.length == 0) {
      final Widget body;
      // Until Up next starts on the scene (the frame after the player
      // opens it), with a server to read it from.
      final bool waiting =
          pending &&
          !feed.started &&
          ref.watch(playerLeaseProvider).value != null;
      if (s.loading || waiting) {
        body = SkeletonRegion(
          semanticLabel: l.playerUpNextLoading,
          child: Column(
            children: <Widget>[
              for (int i = 0; i < skeletonRows; i++) const _CardSkeleton(),
            ],
          ),
        );
      } else if (s.failed) {
        body = Row(
          key: const ValueKey<String>('player-up-next-failed'),
          children: <Widget>[
            Expanded(
              child: Text(
                l.playerUpNextFailed,
                style: t.bodyMedium?.copyWith(color: p.textMuted),
              ),
            ),
            StashButton(
              key: const ValueKey<String>('player-up-next-retry'),
              label: l.playerRetry,
              variant: StashButtonVariant.text,
              onPressed: feed.retry,
            ),
          ],
        );
      } else {
        body = Padding(
          padding: const EdgeInsets.symmetric(vertical: StashTokens.space3),
          child: Text(
            l.playerUpNextNone,
            key: const ValueKey<String>('player-up-next-empty'),
            style: t.bodyMedium?.copyWith(color: p.textMuted),
          ),
        );
      }
      return SliverPadding(
        padding: gutters,
        sliver: SliverToBoxAdapter(child: body),
      );
    }
    // D172 Q4 C: the loading row stays in the list (empty when idle) so
    // its spinner can wait 0.3 s and then stay at least 0.5 s.
    final Widget end = !tail
        ? const SizedBox.shrink()
        : s.moreFailed
        ? _MoreFailedRow(onRetry: feed.loadMore)
        : _LoadingMoreRow(loading: s.loadingMore);
    const int extra = 1;
    // The cards fade in over the skeleton's place (no pop, O-F25).
    return _SliverFadeIn(
      sliver: SliverLayoutBuilder(
        builder: (BuildContext context, SliverConstraints box) {
          final double inner = box.crossAxisExtent - inset.horizontal;
          final MediaGridLayout grid = MediaGridLayout.of(
            context,
            gridWidth: inner,
          );
          final int columns = side ? 1 : grid.columns;
          // A phone: one card per row under the video, edge to edge.
          final bool bleed = !side && columns == 1;
          final double width = bleed
              ? box.crossAxisExtent
              : side
              ? inner
              : grid.cardWidth;
          final double height = MediaCardMetrics.cardSize(
            context,
            width,
          ).height;
          final int rows = (s.length + columns - 1) ~/ columns;
          final EdgeInsets rowPad = EdgeInsets.fromLTRB(
            bleed ? 0 : inset.left,
            0,
            bleed ? 0 : inset.right,
            StashTokens.gridRowGap,
          );
          return SliverList.builder(
            itemCount: rows + extra,
            itemBuilder: (BuildContext context, int r) {
              if (r >= rows) return Padding(padding: gutters, child: end);
              final int last = ((r + 1) * columns).clamp(0, s.length) - 1;
              (built ?? feed.rowBuilt)(last);
              return Padding(
                padding: rowPad,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (int k = 0; k < columns; k++) ...<Widget>[
                      if (k > 0) const SizedBox(width: StashTokens.cardGap),
                      SizedBox(
                        width: width,
                        // D130 Q2 B: one column fits each card to its text.
                        height: MediaCardMetrics.fitsText(columns)
                            ? null
                            : height,
                        child: _slot(
                          _card(
                            context,
                            l,
                            s,
                            r * columns + k,
                            bleed: bleed,
                            pick: pick,
                          ),
                          s.generation,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// D213 Q1 D: a re-ranked list replaces the shown one in one
  /// cross-fade (~0.25 s) slot by slot, so the list keeps its scroll
  /// position; other changes (a page added, Previous) rebuild in place.
  /// Reduced motion swaps at once.
  Widget? _slot(Widget? card, int generation) => card == null
      ? null
      : StashPaneCrossfade(
          contentKey: generation,
          duration: PlayerTokens.upNextSwap,
          child: card,
        );

  Widget? _card(
    BuildContext context,
    AppLocalizations l,
    UpNextState s,
    int i, {
    required bool bleed,
    ValueChanged<SceneCard>? pick,
  }) {
    if (i >= s.length) return null;
    final SceneCard? c = s.cardAt(i);
    if (c == null) {
      return SkeletonMediaCard(
        key: ValueKey<String>('player-up-next-dropped-$i'),
        kind: MediaKind.scene,
      );
    }
    final BrowseItem item = BrowseItem.fromScene(c);
    final Widget card = BrowseItemCard(
      item: item,
      onTap: () => (pick ?? onPick)(c),
      // D213 Q1 D: the card playing now, while the old list waits for the
      // one re-ranked for it, says so where the card line ends (the app's
      // "Now playing" words; a tap on it does nothing).
      value: c.id == s.playingId ? l.playerNowPlaying : null,
      edgeToEdge: bleed,
      textInset: bleed ? inset.left : 0,
    );
    // D66.1: the card's performer circle opens that performer's page,
    // like Home; the card keeps its own tap. The player's opener closes
    // the player first (see [UpNextPerformerOpener]).
    final ValueChanged<PerformerRef>? open =
        onPerformer ?? UpNextPerformerOpener.maybeOf(context)?.open;
    final PerformerRef? who = item.performers.isEmpty
        ? null
        : item.performers.first;
    return KeyedSubtree(
      key: ValueKey<String>('player-up-next-${c.id}'),
      child: who == null || open == null
          ? card
          : CardPerformerTap(
              onTap: () => open(who),
              semanticLabel: l.openPerformerSemantic(who.name),
              child: card,
            ),
    );
  }
}

/// A further page is loading (Home's loading row), under the shared
/// spinner rule (D172 Q4 C: shown after 0.3 s, then at least 0.5 s).
class _LoadingMoreRow extends StatelessWidget {
  const _LoadingMoreRow({required this.loading});

  final bool loading;

  @override
  Widget build(BuildContext context) => SpinnerGate(
    loading: loading,
    spinner: Padding(
      key: const ValueKey<String>('player-up-next-loading-more'),
      padding: const EdgeInsets.symmetric(vertical: StashTokens.space4),
      child: Center(
        child: Semantics(
          label: AppLocalizations.of(context).playerUpNextLoadingMore,
          child: const StashSpinner(),
        ),
      ),
    ),
    builder: (BuildContext context) => const SizedBox.shrink(),
  );
}

/// A further page failed: say so, with Retry.
class _MoreFailedRow extends StatelessWidget {
  const _MoreFailedRow({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return Row(
      key: const ValueKey<String>('player-up-next-more-failed'),
      children: <Widget>[
        Expanded(
          child: Text(
            l.playerUpNextMoreFailed,
            style: t.bodyMedium?.copyWith(color: p.textMuted),
          ),
        ),
        StashButton(
          key: const ValueKey<String>('player-up-next-more-retry'),
          label: l.playerRetry,
          variant: StashButtonVariant.text,
          onPressed: onRetry,
        ),
      ],
    );
  }
}

/// Fades [sliver] in once when it first appears; at once under reduced
/// motion.
class _SliverFadeIn extends StatefulWidget {
  const _SliverFadeIn({required this.sliver});

  final Widget sliver;

  @override
  State<_SliverFadeIn> createState() => _SliverFadeInState();
}

class _SliverFadeInState extends State<_SliverFadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: StashTokens.durFade,
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _c,
    curve: StashTokens.easeSheet,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SliverFadeTransition(opacity: _opacity, sliver: widget.sliver);
}

/// A Home card while the first page loads.
class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(bottom: StashTokens.gridRowGap),
    child: SkeletonMediaCard(kind: MediaKind.scene),
  );
}
