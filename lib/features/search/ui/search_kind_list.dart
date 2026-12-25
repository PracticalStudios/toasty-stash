/// A kind chip's own list inside search (D87.1 A, S4): Browse's own results
/// list — the same grid, cards, paging, sort sheet and filter sheet as
/// Browse — for the kind with the typed text (scenes: with the top
/// result's scenes too). The list is a preset Browse list of its own,
/// disposed with it; the user's Browse lists are untouched.
///
/// One bar (D92 Q5 A): Sort and Filter sit at the end of the kind chip row
/// ([SearchKindBarEnd], drawn by the search screen); the count is already
/// on the chip and the query row is gone (the text is in the field). The
/// chip row of the list shows only when the user added criteria.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/data/browse_play_list.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_controller.dart';
import '../../browse/domain/sort.dart';
import '../../browse/state/browse_query.dart';
import '../../browse/ui/browse_results.dart';
import '../../browse/ui/browse_sheets.dart' show showSortSheet;
import '../../browse/ui/browse_strings.dart';
import '../../browse/ui/card_menu_kinds.dart';
import '../../browse/ui/filter_panel.dart' show showFilterSheet;
import '../../browse/ui/play_all.dart';
import '../../home/ui/item_open.dart';
import '../search_routes.dart';
import 'search_chips.dart' show searchChipMaxTextScale;
import 'search_results.dart' show searchGutter;

/// The preset list a kind chip shows for [query] in search of [origin].
BrowseListId searchKindListId(BrowseQuery query, SearchOrigin origin) =>
    BrowseListId.preset(query, instance: 'search-${origin.wire}');

class SearchKindList extends ConsumerStatefulWidget {
  const SearchKindList({
    super.key,
    required this.query,
    required this.origin,
    required this.onOpened,
    this.title,
  });

  final BrowseQuery query;

  /// What the list is, when it isn't a whole kind ("Scenes with X").
  final String? title;
  final SearchOrigin origin;

  /// Before an item opens (remembers the search).
  final VoidCallback onOpened;

  @override
  ConsumerState<SearchKindList> createState() => _SearchKindListState();
}

class _SearchKindListState extends ConsumerState<SearchKindList> {
  BrowseListId get _list => searchKindListId(widget.query, widget.origin);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void didUpdateWidget(SearchKindList old) {
    super.didUpdateWidget(old);
    if (searchKindListId(old.query, old.origin) != _list) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  void _start() {
    if (!mounted || ref.read(browseSourceProvider) == null) return;
    unawaited(ref.read(browseListProvider(_list).notifier).start());
  }

  ItemInList _card(BrowseItem item) {
    final BrowseListState st = ref.read(browseListProvider(_list));
    return ItemInList(
      item: item,
      query: st.query,
      index: st.pages?.indexOfId(item.id) ?? 0,
      total: st.count ?? 1,
    );
  }

  /// "Play from here" (D260): this list from [item], in the order shown (a
  /// Random list keeps its seed). Null until the list can be played.
  VoidCallback? _playFrom(BrowseItem item) {
    final BrowsePlayListSource? list = ref
        .read(browseListProvider(_list).notifier)
        .playListSource();
    final int? at = ref
        .read(browseListProvider(_list))
        .pages
        ?.indexOfId(item.id);
    if (list == null || at == null) return null;
    return () {
      widget.onOpened();
      final BrowseListId id = _list;
      final BrowseQuery query = ref.read(browseListProvider(id)).query;
      unawaited(
        playSceneList(
          context,
          list: list,
          name: BrowseStrings.kindPlural(
            AppLocalizations.of(context),
            BrowseKind.scene,
          ),
          button: id,
          unchanged: () =>
              mounted &&
              _list == id &&
              identical(ref.read(browseListProvider(id)).query, query),
          index: at,
          sceneId: item.id,
        ),
      );
    };
  }

  ItemOpenHooks get _hooks => ItemOpenHooks(opening: widget.onOpened);

  void _open(BrowseItem item) => ItemOpen.tap(
    context,
    ref,
    _card(item),
    widget.origin.stack,
    hooks: _hooks,
  );

  void _details(BrowseItem item) =>
      ItemOpen.details(ref, _card(item), widget.origin.stack, hooks: _hooks);

  void Function(BrowseItem)? _menu(BrowseKind kind) => switch (kind) {
    BrowseKind.scene => (BrowseItem i) => ItemOpen.sceneMenu(
      context,
      ref,
      _card(i),
      widget.origin.stack,
      hooks: _hooks,
      onPlayFrom: _playFrom(i),
    ),
    BrowseKind.gallery => (BrowseItem i) => ItemOpen.galleryMenu(
      context,
      ref,
      _card(i),
      widget.origin.stack,
      hooks: _hooks,
    ),
    BrowseKind.performer ||
    BrowseKind.studio ||
    BrowseKind.tag => (BrowseItem i) => unawaited(
      showEntityCardMenu(context, item: i, onDetails: () => _details(i)),
    ),
    BrowseKind.image => (BrowseItem i) => unawaited(
      showImageCardMenu(context, item: i, onOpen: () => _open(i)),
    ),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final BrowseKind kind = widget.query.kind;
    final bool media = kind == BrowseKind.scene || kind == BrowseKind.gallery;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.title != null) _TitleLine(title: widget.title!),
        Expanded(
          child: BrowseResults(
            key: ValueKey<BrowseListId>(_list),
            list: _list,
            hideSearchText: true,
            onOpen: _open,
            onDetails: media ? _details : null,
            onMenu: _menu(kind),
          ),
        ),
      ],
    );
  }
}

/// The sort button's words: "Newest" / "Oldest" for a date order (the
/// mock's plain wording, review r2 P3-5), else the sort's name.
String searchSortLabel(AppLocalizations l, BrowseKind kind, SortSpec sort) =>
    switch (sort.key) {
      'date' || 'created_at' || 'updated_at' =>
        sort.direction == SortDirection.desc
            ? l.searchSortNewest
            : l.searchSortOldest,
      _ => BrowseStrings.sortLabel(l, kind, sort.key),
    };

/// What a list is when it is not a whole kind ("Scenes with D. Rook"): one
/// muted line over it. Only the top result's own scenes have one.
class _TitleLine extends StatelessWidget {
  const _TitleLine({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: searchGutter(MediaQuery.sizeOf(context).width),
        vertical: StashTokens.space1,
      ),
      child: Text(
        title,
        key: const ValueKey<String>('search-kind-count'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: (Theme.of(context).textTheme.bodyMedium ?? const TextStyle())
            .copyWith(color: p.textMuted),
      ),
    );
  }
}

/// The fixed end of the kind chip row (D92 Q5 A): the Sort pill (icon,
/// "Newest", ▾) and the Filter icon (with the number of the user's own
/// criteria when there are any). Sort and Filter open Browse's own sheets
/// for [list]; search's own text and base filter are never counted.
class SearchKindBarEnd extends ConsumerWidget {
  const SearchKindBarEnd({
    super.key,
    required this.list,
    required this.onOpened,
  });

  final BrowseListId list;

  /// Before the list plays (remembers the search).
  final VoidCallback onOpened;

  /// "Play all" (D260): the list on screen, in its order.
  void _playAll(BuildContext context, WidgetRef ref) {
    final BrowsePlayListSource? source = ref
        .read(browseListProvider(list).notifier)
        .playListSource();
    if (source == null) return;
    onOpened();
    final BrowseQuery query = ref.read(browseListProvider(list)).query;
    unawaited(
      playSceneList(
        context,
        list: source,
        name: BrowseStrings.kindPlural(AppLocalizations.of(context), list.kind),
        button: list,
        unchanged: () =>
            context.mounted &&
            (context.widget as SearchKindBarEnd).list == list &&
            identical(ref.read(browseListProvider(list)).query, query),
        sceneId: ref.read(browseListProvider(list)).itemAt(0)?.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseListState st = ref.watch(browseListProvider(list));
    final String sort = searchSortLabel(l, list.kind, st.query.sort);
    final int criteria = st.query.criteria.length;
    // Text at most 1.3x like the chips beside it (D85 N12, review F7).
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: searchChipMaxTextScale,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _OutlinedChip(
            key: const ValueKey<String>('search-kind-sort'),
            icon: Icons.sort_rounded,
            label: sort,
            trailing: Icons.arrow_drop_down_rounded,
            semanticLabel: l.searchSortSemantic(sort),
            onTap: () => unawaited(showSortSheet(context, ref, list)),
          ),
          if (list.kind == BrowseKind.scene) ...<Widget>[
            const SizedBox(width: StashTokens.space2),
            _OutlinedChip(
              key: const ValueKey<String>('search-kind-play-all'),
              icon: Icons.play_arrow_rounded,
              semanticLabel: l.browsePlayAll,
              loading: ref.watch(playAllWaitingProvider) == list,
              onTap: (st.count ?? 0) > 0 ? () => _playAll(context, ref) : null,
            ),
          ],
          const SizedBox(width: StashTokens.space2),
          _OutlinedChip(
            key: const ValueKey<String>('search-kind-filter'),
            icon: Icons.tune_rounded,
            label: criteria == 0 ? null : BrowseStrings.number(l, criteria),
            semanticLabel: criteria == 0
                ? l.searchFilterLabel
                : l.browseFilterBadge(criteria),
            onTap: () => unawaited(showFilterSheet(context, ref, list)),
          ),
        ],
      ),
    );
  }
}

/// An outlined 32 dp chip in a 48 dp touch target.
class _OutlinedChip extends StatelessWidget {
  const _OutlinedChip({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.label,
    this.trailing,
    this.loading = false,
  });

  final IconData icon;

  /// Null: an icon-only chip (the Filter icon).
  final String? label;
  final String semanticLabel;

  /// Null: greyed out, nothing to tap yet.
  final VoidCallback? onTap;
  final IconData? trailing;

  /// The working sign in place of the icon.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextStyle style =
        (Theme.of(context).textTheme.labelLarge ?? const TextStyle()).copyWith(
          color: p.textPrimary,
          fontWeight: FontWeight.w500,
        );
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(StashTokens.space2),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: StashTokens.minTouchTarget,
          ),
          child: Center(
            widthFactor: 1,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: StashTokens.chipHeight,
              ),
              padding: const EdgeInsetsDirectional.fromSTEB(
                StashTokens.space2,
                0,
                StashTokens.space2,
                0,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(StashTokens.space2),
                border: Border.all(color: p.outline),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (loading)
                    StashSpinner(size: StashTokens.iconXs, color: p.textPrimary)
                  else
                    Icon(
                      icon,
                      size: StashTokens.iconXs,
                      color: onTap != null
                          ? p.textPrimary
                          : p.textPrimary.withValues(
                              alpha: StashTokens.disabledOpacity,
                            ),
                    ),
                  if (label != null) ...<Widget>[
                    const SizedBox(width: StashTokens.space1),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: StashTokens.gridMinCardWidth / 3,
                      ),
                      child: Text(
                        label!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style,
                      ),
                    ),
                  ],
                  if (trailing != null)
                    Icon(
                      trailing,
                      size: StashTokens.iconSm,
                      color: p.textMuted,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
