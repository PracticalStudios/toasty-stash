/// A playlist's page (D104 7 A, 6 A, 5 A; D114 Q2 A, Q3 A): a big
/// stacked header cover with the name and the video count over it (the
/// back arrow and the "⋮" float on the cover), then Play all and Shuffle,
/// then the videos in playlist order as YouTube rows. Every row has a
/// drag handle (always shown) and a "⋮" with Move to top, Move to bottom
/// and Remove (toast with Undo). Watch later's page menu holds "Remove
/// watched videos" (never automatic; asks first and offers Undo).
///
/// Reorder writes new numbers for the rows between the old and the new
/// place in ONE `scenesUpdate` (see `playlist_order.dart`); a failed write
/// puts the list back. Tapping a row plays the playlist from that video.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/shell/auto_hide_bars.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart'
    show EntityPage, SceneCard;
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/browse_routes.dart';
import '../../browse/ui/browse_sheet.dart';
import '../../browse/ui/browse_strings.dart';
import '../../browse/ui/scene_card_actions.dart';
import '../../connection/auth_recovery.dart';
import '../data/playlist_source.dart';
import '../domain/playlist_order.dart';
import '../state/playlist_page.dart';
import '../state/playlist_playback.dart';
import '../state/playlist_state.dart';
import 'save_flow.dart' show playlistDisplayName;
import 'delete_playlist_flow.dart';
import 'playlist_hero.dart';

/// Keys of the playlist page.
abstract final class PlaylistKeys {
  static const Key list = ValueKey<String>('playlist-list');
  static const Key playAll = ValueKey<String>('playlist-play-all');
  static const Key shuffle = ValueKey<String>('playlist-shuffle');
  static const Key menu = ValueKey<String>('playlist-menu');
  static const Key removeWatched = ValueKey<String>('playlist-remove-watched');
  static const Key empty = ValueKey<String>('playlist-empty');
  static const Key rowMenuTop = ValueKey<String>('playlist-row-top');
  static const Key rowMenuBottom = ValueKey<String>('playlist-row-bottom');
  static const Key rowMenuRemove = ValueKey<String>('playlist-row-remove');
  static const Key confirmRemove = ValueKey<String>('playlist-confirm-remove');

  static Key row(String sceneId) => ValueKey<String>('playlist-row-$sceneId');
  static Key handle(String sceneId) =>
      ValueKey<String>('playlist-handle-$sceneId');
  static Key rowMenu(String sceneId) =>
      ValueKey<String>('playlist-row-menu-$sceneId');
}

class PlaylistScreen extends ConsumerStatefulWidget {
  const PlaylistScreen({super.key, required this.listId, this.title});

  final String listId;

  /// Name carried by the route, shown until the playlists are read.
  final String? title;

  @override
  ConsumerState<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends ConsumerState<PlaylistScreen> {
  bool _menuBusy = false;

  /// The row being dragged.
  Object? _dragId;

  /// Counts drags: a proxy or fallback frees only its own drag's holds.
  int _dragGen = 0;

  /// The row keys as drawn at drag start, in order, so the list's drop index
  /// always means a place in this list (nothing is added during a drag).
  List<Object> _dragKeys = const <Object>[];

  /// The drag proxy was built since the drag started (a drag cancelled
  /// before its overlay builds never mounts one).
  bool _proxySeen = false;

  // Under a drag: the ids drawn so far, and the last list cut by
  // [_shownItems] (so the tracker gets the same list object until it changes).
  Set<Object>? _shownIds;

  // Rows a page load or refresh added while the drag ran. They wait with the
  // other hidden rows and come in at the drop without motion, even when the
  // drop's own move is the newest (user) change.
  final Set<Object> _loadedDuringDrag = <Object>{};
  List<SceneCard>? _cutFrom;
  List<SceneCard> _cut = const <SceneCard>[];

  /// While a drag runs the list takes no change: rows that were not drawn at
  /// drag start (an undo, a refresh, a page load) wait for the drop, and
  /// closed ghosts of removed rows stay. They come in when the drag ends.
  List<SceneCard> _shownItems(List<SceneCard> items) {
    final Set<Object>? ids = _shownIds;
    if (ids == null) return items;
    if (identical(items, _cutFrom)) return _cut;
    final List<SceneCard> cut = <SceneCard>[
      for (final SceneCard c in items)
        if (ids.contains(c.id)) c,
    ];
    _cutFrom = items;
    _cut = cut;
    return cut;
  }

  /// A drag ended (dropped or cancelled) before its overlay built a proxy:
  /// no proxy will ever report gone, so release the holds after this frame.
  void _releaseIfNoProxy() {
    final int g = _dragGen;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && g == _dragGen && _shownIds != null && !_proxySeen) {
        _releaseDrag();
      }
    });
  }

  /// Ends a drag's holds: the rows that waited for the drop come in.
  void _releaseDrag() {
    if (!mounted) return;
    _dragId = null;
    _dragKeys = const <Object>[];
    _shownIds = null;
    _cutFrom = null;
    _proxySeen = false;
    _rows.holdDrops = false;
    setState(() {});
  }

  late final StashItemsTracker<SceneCard> _rows = StashItemsTracker<SceneCard>(
    keyOf: (SceneCard c) => c.id,
    onChanged: () {
      if (mounted) setState(() {});
    },
  );

  @override
  void dispose() {
    _rows.dispose();
    super.dispose();
  }

  PlaylistPageController get _ctl =>
      ref.read(playlistPageProvider(widget.listId).notifier);

  PlaylistInfo? get _info => ref.read(playlistsNowProvider).byId(widget.listId);

  String _name(AppLocalizations l) {
    final PlaylistInfo? i = _info;
    if (i != null) return playlistDisplayName(l, i);
    final String? t = widget.title;
    return t == null || t.isEmpty ? l.playlistsHeading : t;
  }

  void _failed(AppLocalizations l, Failure f) {
    ref.read(authRecoveryProvider.notifier).report(f);
    if (mounted) showStashToast(context, message: l.playlistChangeFailed);
  }

  /// Plays the playlist from the video at [position].
  void _play(int position, {int? shuffleSeed, String? sceneId}) {
    final PlaylistPageState s = ref.read(playlistPageProvider(widget.listId));
    final String? id =
        sceneId ?? (position < s.items.length ? s.items[position].id : null);
    if (id == null) return;
    final AppLocalizations l = AppLocalizations.of(context);
    ref
        .read(playlistPlayRequestProvider.notifier)
        .request(
          PlaylistPlayRequest(
            listId: widget.listId,
            name: _name(l),
            sceneId: id,
            position: position,
            total: s.total,
            shuffleSeed: shuffleSeed,
          ),
        );
    SceneCardActions.play(context, ref, id);
  }

  Future<void> _shuffle() async {
    final PlaylistSource? source = ref.read(playlistSourceProvider);
    if (source == null) return;
    final int seed = math.Random().nextInt(1 << 30);
    final Result<EntityPage<SceneCard>> r = await source.scenesOf(
      widget.listId,
      page: 1,
      perPage: 1,
      shuffleSeed: seed,
    );
    if (!mounted) return;
    final SceneCard? first = r.valueOrNull?.items.firstOrNull;
    if (first == null) return;
    _play(0, shuffleSeed: seed, sceneId: first.id);
  }

  Future<void> _move(int from, int to) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final Failure? f = await _ctl.move(from, to);
    if (f != null) _failed(l, f);
  }

  Future<void> _remove(int i) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final String name = _name(l);
    final Result<RemovedVideo> r = await _ctl.remove(i);
    if (!mounted) return;
    switch (r) {
      case Ok<RemovedVideo>(:final RemovedVideo value):
        showStashToast(
          context,
          message: l.playlistRemovedFrom(name),
          actionLabel: l.sceneUndo,
          onAction: () => unawaited(() async {
            final Failure? f = await _ctl.restore(value);
            if (!mounted) return;
            if (f != null) return _failed(l, f);
            showStashToast(context, message: l.playlistPutBack);
          }()),
        );
      case Err<RemovedVideo>(:final Failure failure):
        if (failure is! CancelledFailure) _failed(l, failure);
    }
  }

  Future<void> _rowMenu(int i, SceneCard card) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final int last = ref.read(playlistPageProvider(widget.listId)).total - 1;
    await showBrowseSheet<void>(
      context,
      title: card.displayTitle,
      body: (BuildContext sheet) {
        Widget row(Key key, String label, IconData icon, VoidCallback run) =>
            BrowseOptionRow(
              key: key,
              label: label,
              icon: icon,
              selected: false,
              onTap: () {
                Navigator.of(sheet).pop();
                run();
              },
            );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (i > 0)
              row(
                PlaylistKeys.rowMenuTop,
                l.playlistMoveTop,
                Icons.vertical_align_top_rounded,
                () => unawaited(_moveEnd(i, top: true)),
              ),
            if (i < last)
              row(
                PlaylistKeys.rowMenuBottom,
                l.playlistMoveBottom,
                Icons.vertical_align_bottom_rounded,
                () => unawaited(_moveEnd(i, top: false)),
              ),
            row(
              PlaylistKeys.rowMenuRemove,
              l.playlistRemove,
              Icons.playlist_remove_rounded,
              () => unawaited(_remove(i)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _moveEnd(int i, {required bool top}) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final Failure? f = top
        ? await _ctl.moveToTop(i)
        : await _ctl.moveToBottom(i);
    if (f != null) _failed(l, f);
  }

  Future<void> _removeWatched() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final Result<List<WatchedScene>> r = await _ctl.watched();
    if (!mounted) return;
    final List<WatchedScene>? found = r.valueOrNull;
    if (found == null) {
      _failed(l, r.failureOrNull ?? const UnknownFailure('read failed'));
      return;
    }
    if (found.isEmpty) {
      showStashToast(context, message: l.playlistRemoveWatchedNone);
      return;
    }
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: Text(l.playlistRemoveWatchedTitle),
        content: Text(l.playlistRemoveWatchedBody(found.length)),
        actions: <Widget>[
          StashButton(
            label: l.browseCancel,
            variant: StashButtonVariant.text,
            onPressed: () => Navigator.of(c).pop(false),
          ),
          StashButton(
            key: PlaylistKeys.confirmRemove,
            label: l.playlistRemoveWatchedConfirm,
            variant: StashButtonVariant.filled,
            onPressed: () => Navigator.of(c).pop(true),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final Failure? f = await _ctl.removeMany(found);
    if (!mounted) return;
    if (f != null) return _failed(l, f);
    showStashToast(
      context,
      message: l.playlistRemoveWatchedDone(found.length),
      actionLabel: l.sceneUndo,
      onAction: () => unawaited(() async {
        final Failure? u = await _ctl.restoreMany(found);
        if (!mounted) return;
        if (u != null) return _failed(l, u);
        showStashToast(context, message: l.playlistPutBack);
      }()),
    );
  }

  Future<void> _pageMenu() async {
    final PlaylistInfo? info = _info;
    if (_menuBusy || info == null) return;
    _menuBusy = true;
    try {
      if (info.isWatchLater) {
        final AppLocalizations l = AppLocalizations.of(context);
        final bool chosen = await showPlaylistActionSheet(
          context,
          title: _name(l),
          label: l.playlistRemoveWatched,
          icon: Icons.done_all_rounded,
          actionKey: PlaylistKeys.removeWatched,
        );
        if (chosen && mounted) await _removeWatched();
      } else {
        await showDeletePlaylistFlow(
          context,
          ref,
          info,
          onDeleted: () {
            final NavigatorState navigator = Navigator.of(context);
            if (navigator.canPop()) {
              navigator.pop();
            } else {
              GoRouter.of(context).go(BrowseRoutes.saved());
            }
          },
        );
      }
    } finally {
      _menuBusy = false;
    }
  }

  @override
  Widget build(BuildContext context) =>
      AutoHideBarsRegion(reserveBar: true, child: Builder(builder: _page));

  Widget _page(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final PlaylistPageState s = ref.watch(playlistPageProvider(widget.listId));
    final PlaylistLayout layout = ref.watch(playlistsNowProvider);
    final bool loaded = ref.watch(playlistLayoutProvider).value?.isOk ?? false;
    final PlaylistInfo? info = layout.byId(widget.listId);
    // D114 Q2 A: no app bar. The name and the video count sit on the
    // header cover; the back arrow and the "⋮" float on it.
    final bool gone = loaded && info == null;
    // D182 Q2 A: "not found" and the playlist crossfade.
    return Scaffold(
      body: StashStateSwap(
        phase: gone && s.items.isEmpty && !s.loading ? 'gone' : 'content',
        child: _body(l, s, gone: gone),
      ),
    );
  }

  Widget _body(AppLocalizations l, PlaylistPageState s, {required bool gone}) {
    if (gone && s.items.isEmpty && !s.loading) {
      return StateBlock(kind: StateBlockKind.empty, title: l.playlistNotFound);
    }
    final StashPalette p = StashPalette.of(context);
    final PlaylistLayout layout = ref.watch(playlistsNowProvider);
    final PlaylistInfo? shown = layout.byId(widget.listId);
    // A root playlist without the app tag cannot be deleted, so it has no
    // menu (Watch later keeps its own).
    final bool showMenu = shown != null && (shown.isWatchLater || shown.hasTag);
    // Decided by the cause: a page load (first list, next page, refresh) is
    // drawn at once; only a user add / remove / undo / bulk remove moves.
    final Set<Object>? hidden = _shownIds;
    if (hidden != null && s.fromLoad) {
      for (final SceneCard c in s.items) {
        if (!hidden.contains(c.id)) _loadedDuringDrag.add(c.id);
      }
    }
    final List<StashItemEntry<SceneCard>> rows = _rows.update(
      _shownItems(s.items),
      animate: !s.fromLoad,
      duration: StashMotion.of(context, StashTokens.durMicro),
      instant: _loadedDuringDrag.isEmpty ? null : _loadedDuringDrag,
    );
    if (hidden == null) _loadedDuringDrag.clear();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Listener(
          // A cancelled drag never calls onReorderEnd; every pointer end
          // checks that the holds are not left without a proxy.
          onPointerUp: (_) => _releaseIfNoProxy(),
          onPointerCancel: (_) => _releaseIfNoProxy(),
          child: RefreshIndicator(
            onRefresh: _ctl.load,
            child: ReorderableListView.builder(
              key: PlaylistKeys.list,
              buildDefaultDragHandles: false,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: rows.length,
              header: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  PlaylistHero(
                    listId: widget.listId,
                    title: _name(l),
                    total: s.total,
                    showMenu: showMenu,
                    onBack: () => Navigator.of(context).maybePop(),
                    onMenu: () => unawaited(_pageMenu()),
                  ),
                  _Header(
                    total: s.total,
                    onPlayAll: s.items.isEmpty ? null : () => _play(0),
                    onShuffle: s.items.isEmpty
                        ? null
                        : () => unawaited(_shuffle()),
                  ),
                ],
              ),
              // D172 Q4 C: the first page's spinner waits 0.3 s, then stays at
              // least 0.5 s (the shared spinner rule); the hero and its back
              // arrow and menu are up the whole time. The failure and empty
              // blocks follow the first load. D217: the next page's spinner
              // (a list end) waits 0.3 s too, but its cards replace it the
              // moment they land (its own gate, no 0.5 s hold).
              footer: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SpinnerGate(
                    loading: s.loading,
                    spinner: const Padding(
                      padding: EdgeInsets.all(StashTokens.space4),
                      child: Center(child: StashSpinner()),
                    ),
                    builder: (BuildContext context) =>
                        s.failure != null &&
                            s.items.isEmpty &&
                            isAuthRecoveryFailure(s.failure!)
                        ? AuthRecoveryBlock(failure: s.failure!)
                        : s.failure != null && s.items.isEmpty
                        ? StateBlock(
                            kind: StateBlockKind.error,
                            title: l.playlistLoadFailed,
                            actionLabel: l.browseRetry,
                            onAction: () => unawaited(_ctl.load()),
                          )
                        : s.items.isEmpty
                        ? StateBlock(
                            key: PlaylistKeys.empty,
                            kind: StateBlockKind.empty,
                            icon: Icons.playlist_add_rounded,
                            title: l.playlistEmptyTitle,
                            message: l.playlistEmptyBody,
                          )
                        : const SizedBox.shrink(),
                  ),
                  SpinnerGate(
                    loading: s.loadingMore && !s.loading,
                    holdMinimum: false,
                    // D212: no visible words; TalkBack still hears them.
                    spinner: Padding(
                      padding: const EdgeInsets.all(StashTokens.space4),
                      child: Center(
                        child: StashSpinner(semanticLabel: l.homeLoadingMore),
                      ),
                    ),
                    builder: (BuildContext context) => const SizedBox.shrink(),
                  ),
                ],
              ),
              onReorderStart: (int i) {
                // Remember the dragged row and the order at drag start: the
                // list keeps its indices from this moment, rows may come or
                // go under it (undo, bulk remove, a load).
                _dragGen++;
                _dragKeys = <Object>[for (final e in rows) e.key];
                _dragId = i >= 0 && i < rows.length ? rows[i].key : null;
                _shownIds = <Object>{for (final e in rows) e.key};
                _cutFrom = null;
                _loadedDuringDrag.clear();
                _proxySeen = false;
                _rows.holdDrops = true;
              },
              // Fallback: a drag cancelled before its overlay builds never
              // mounts (or removes) a proxy, so nothing else would release the
              // holds. After the drop frame, release if no proxy was ever
              // built; otherwise the proxy's own onGone does it.
              onReorderEnd: (int _) => _releaseIfNoProxy(),
              // The drag proxy is the child captured at drag start; it holds
              // the dragged row's GlobalKey until its drop settle ends (moved
              // or not; onReorderItem is not called for a drop in place).
              // Dropping held rows earlier would draw the same keyed row twice
              // (duplicate GlobalKey). So the hold lets go only once the proxy
              // is gone.
              proxyDecorator: (Widget child, int _, Animation<double> a) {
                _proxySeen = true;
                final int gen = _dragGen;
                return StashDragProxyWatch(
                  // The waiting rows come in now (unless a newer drag began).
                  onGone: () => gen == _dragGen ? _releaseDrag() : null,
                  child: AnimatedBuilder(
                    animation: a,
                    builder: (BuildContext c, Widget? w) => Material(
                      elevation: 6 * Curves.easeInOut.transform(a.value),
                      child: w,
                    ),
                    child: child,
                  ),
                );
              },
              onReorderItem: (int from, int to) {
                // The list's indices are from drag start. Resolve the dragged
                // row by id, in the controller's own list (rows that came in
                // mid-drag are not drawn yet but are in it); if it is gone
                // (removed elsewhere mid-drag) do nothing.
                final Object? id = _dragId;
                if (id == null) return;
                final List<String> ids = <String>[
                  for (final SceneCard c in s.items) c.id,
                ];
                final ({int from, int to})? m = dropTarget(
                  ids: ids,
                  dragged: '$id',
                  drawn: <String>[for (final Object k in _dragKeys) '$k'],
                  dropAt: to,
                );
                if (m != null) unawaited(_move(m.from, m.to));
              },
              itemBuilder: (BuildContext c, int i) {
                // No page load during a drag; the rebuild after the drop starts it.
                if (i >= rows.length - 5 && s.hasMore && _shownIds == null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) unawaited(_ctl.loadMore());
                  });
                }
                final StashItemEntry<SceneCard> e = rows[i];
                final SceneCard card = e.item;
                final int live = _rows.liveBefore(i);
                return StashItemMotion(
                  key: ValueKey<String>('playlist-motion-${card.id}'),
                  entering: e.entering,
                  leaving: e.leaving,
                  snap: e.snap,
                  child: e.closed
                      ? const SizedBox.shrink()
                      : _Row(
                          key: PlaylistKeys.row(card.id),
                          card: card,
                          index: i,
                          handleColor: p.textMuted,
                          onTap: () => _play(live),
                          onMenu: () => unawaited(_rowMenu(live, card)),
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.total,
    required this.onPlayAll,
    required this.onShuffle,
  });

  final int total;
  final VoidCallback? onPlayAll;
  final VoidCallback? onShuffle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsets.all(StashTokens.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l.playlistVideoCount(total),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: p.textMuted),
          ),
          const SizedBox(height: StashTokens.space3),
          Row(
            children: <Widget>[
              Expanded(
                child: StashButton(
                  key: PlaylistKeys.playAll,
                  label: l.playlistPlayAll,
                  icon: Icons.play_arrow_rounded,
                  variant: StashButtonVariant.filled,
                  onPressed: onPlayAll,
                ),
              ),
              const SizedBox(width: StashTokens.space3),
              Expanded(
                child: StashButton(
                  key: PlaylistKeys.shuffle,
                  label: l.playlistShuffle,
                  icon: Icons.shuffle_rounded,
                  variant: StashButtonVariant.tonal,
                  onPressed: onShuffle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row({
    super.key,
    required this.card,
    required this.index,
    required this.handleColor,
    required this.onTap,
    required this.onMenu,
  });

  final SceneCard card;
  final int index;
  final Color handleColor;
  final VoidCallback onTap;
  final VoidCallback onMenu;

  /// A YouTube playlist row (D114 Q3 A): a large 16:9 thumbnail (150 dp
  /// on phones, 210 dp on tablets) with the title, the studio and the
  /// "1080p · 24:10" line beside it. The drag handle and the "⋮" stay on
  /// the row (D104.7).
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme texts = Theme.of(context).textTheme;
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final BrowseItem i = BrowseItem.fromScene(card);
    final String? subtitle = BrowseStrings.subtitle(l, i);
    final List<String> meta = <String>[
      ?BrowseStrings.resolution(i.shortSide),
      if (i.durationSeconds != null && i.durationSeconds! > 0)
        BrowseStrings.duration(i.durationSeconds!),
    ];
    final String? metaLine = meta.isEmpty ? null : meta.join(' · ');
    final List<String> value = <String>[?subtitle, ?metaLine];
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= WindowBreakpoints.medium;
        final double thumbW = wide ? 210 : 150;
        return StashPressable(
          onTap: onTap,
          semanticLabel: i.title,
          semanticValue: value.isEmpty ? null : value.join('\n'),
          pressScale: StashTokens.pressScaleRow,
          borderRadius: BorderRadius.zero,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: StashTokens.space4,
              vertical: StashTokens.space2,
            ),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: p.outlineVariant)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(StashTokens.radiusSm),
                    ),
                    child: SizedBox(
                      width: thumbW,
                      height: thumbW * 9 / 16,
                      child: MediaImage(
                        image: images?.provider(i.imageUrl),
                        placeholderSeed: 'scene-${i.id}',
                        placeholderLabel: i.title,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: StashTokens.space3),
                Expanded(
                  child: ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.only(top: StashTokens.space1),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            i.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: texts.titleSmall,
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: texts.bodySmall?.copyWith(
                                color: p.textMuted,
                              ),
                            ),
                          if (metaLine != null)
                            Text(
                              metaLine,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: texts.labelSmall?.copyWith(
                                color: p.textMuted,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                StashIconButton(
                  key: PlaylistKeys.rowMenu(card.id),
                  icon: Icons.more_vert_rounded,
                  semanticLabel: l.playlistRowMenu,
                  variant: StashIconButtonVariant.muted,
                  small: true,
                  onPressed: onMenu,
                ),
                ReorderableDragStartListener(
                  index: index,
                  child: Semantics(
                    label: l.playlistDragHandle,
                    child: Padding(
                      key: PlaylistKeys.handle(card.id),
                      padding: const EdgeInsets.all(StashTokens.space2),
                      child: Icon(
                        Icons.drag_handle_rounded,
                        color: handleColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
