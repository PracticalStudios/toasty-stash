/// The hub's module list (D66.4, D72.3): under the eight library tiles and
/// the Saved filters row, a "Your hub" heading with the Edit button and
/// then the user's modules in order. Each module is a sideways shelf of
/// the app's YouTube-style cards (or the Library stats block), with a
/// title-and-arrow header opening the matching Browse list.
///
/// Modules sit in a lazy sliver list, so a module reads its data only
/// when it is built near the screen. Nothing animates once a module has
/// loaded (no previews on the hub): no idle frames (R32). An empty module
/// is one quiet line under its heading.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../foryou/ui/foryou_card_feedback.dart';
import '../../gallery/ui/gallery_shelf.dart';
import '../../home/ui/home_shelf.dart';
import '../../home/ui/item_open.dart';
import '../domain/sort.dart';
import '../model/browse_item.dart';
import '../model/browse_kind.dart';
import '../state/browse_query.dart';
import '../ui/browse_card.dart';
import '../ui/card_menu_kinds.dart' show cardHasMenu;
import 'hub_edit_page.dart';
import 'hub_modules.dart';
import 'hub_queries.dart';
import 'hub_saved_stats.dart';
import 'hub_strings.dart';
import 'recent_galleries.dart';

/// Side gutter of a module row [width] wide (the shelves' own rule).
double hubGutter(double width) => width < StashTokens.roomyContentWidth
    ? StashTokens.gutterCompact
    : StashTokens.gutterRoomy;

/// The "Your hub" heading with Edit, then the modules. [onAllSaved] opens
/// every saved filter (the Saved filters module's "See all").
class HubModulesSliver extends ConsumerWidget {
  const HubModulesSliver({super.key, required this.onAllSaved});

  final VoidCallback onAllSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final HubModulesState s = ref.watch(hubModulesProvider);
    if (!s.loaded) return const SliverToBoxAdapter(child: SizedBox.shrink());
    final List<HubModule> modules = s.modules;
    return SliverMainAxisGroup(
      slivers: <Widget>[
        const SliverToBoxAdapter(child: _EditHeading()),
        if (modules.isEmpty)
          SliverToBoxAdapter(
            child: HubQuietLine(
              key: const ValueKey<String>('hub-no-modules'),
              text: l.browseHubNoModules,
            ),
          ),
        SliverList.builder(
          itemCount: modules.length,
          itemBuilder: (BuildContext c, int i) => Padding(
            padding: const EdgeInsets.only(bottom: StashTokens.space3),
            child: HubModuleView(
              key: ValueKey<String>('hub-module-${modules[i].key}'),
              module: modules[i],
              onAllSaved: onAllSaved,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: StashTokens.space5)),
      ],
    );
  }
}

class _EditHeading extends StatelessWidget {
  const _EditHeading();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final double gutter = MediaQuery.sizeOf(context).width >= 600
        ? StashTokens.gutterRoomy
        : StashTokens.gutterCompact;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        gutter,
        0,
        gutter - StashTokens.space2,
        0,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                l.browseHubModulesHeading.toUpperCase(),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: StashPalette.of(context).textMuted,
                ),
              ),
            ),
          ),
          StashButton(
            key: const ValueKey<String>('hub-edit'),
            label: l.browseHubEdit,
            semanticLabel: l.browseHubEditSemantic,
            icon: Icons.edit_outlined,
            variant: StashButtonVariant.text,
            size: StashButtonSize.small,
            onPressed: () => showHubEditor(context),
          ),
        ],
      ),
    );
  }
}

/// One quiet line (an empty or failed module): muted, never an error
/// block; [onRetry] adds an action link (Retry by default, or
/// [actionLabel], keyed [actionKey]).
class HubQuietLine extends StatelessWidget {
  const HubQuietLine({
    super.key,
    required this.text,
    this.onRetry,
    this.actionLabel,
    this.actionKey,
  });

  final String text;
  final VoidCallback? onRetry;
  final String? actionLabel;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final double gutter = hubGutter(MediaQuery.sizeOf(context).width);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        gutter,
        StashTokens.space1,
        gutter,
        StashTokens.space2,
      ),
      child: Row(
        children: <Widget>[
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: p.textMuted),
            ),
          ),
          if (onRetry != null)
            StashButton(
              key: actionKey ?? const ValueKey<String>('hub-retry'),
              label: actionLabel ?? l.browseRetry,
              variant: StashButtonVariant.text,
              size: StashButtonSize.small,
              onPressed: onRetry,
            ),
        ],
      ),
    );
  }
}

/// Gap between a hub heading's title and its "›" (hub-arrows.html).
const double hubArrowGap = 6;

/// Size of the "›" (about 1.25 x the 16 sp title; scales with text).
const double hubArrowFontSize = 20;

/// D155 / D164.1: title followed by › when [onSeeAll] is set, with the
/// whole title line opening the list. [extra] remains a separate action.
class HubModuleHeader extends StatelessWidget {
  const HubModuleHeader({
    super.key,
    required this.id,
    required this.title,
    this.onSeeAll,
    this.extra,
  });

  final String id;
  final String title;
  final VoidCallback? onSeeAll;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final double gutter = hubGutter(MediaQuery.sizeOf(context).width);
    final EdgeInsetsGeometry padding = EdgeInsetsDirectional.fromSTEB(
      gutter,
      StashTokens.space3,
      gutter - StashTokens.space2,
      StashTokens.space2,
    );
    if (onSeeAll == null) {
      return SectionHeader(
        key: ValueKey<String>('hub-header-$id'),
        title: title,
        padding: padding,
        trailing: extra,
      );
    }
    final TextStyle style =
        (Theme.of(context).textTheme.titleMedium ?? const TextStyle()).copyWith(
          fontWeight: FontWeight.w600,
        );
    return Row(
      key: ValueKey<String>('hub-header-$id'),
      children: <Widget>[
        Expanded(
          child: StashPressable(
            key: ValueKey<String>('hub-see-all-$id'),
            onTap: onSeeAll,
            semanticLabel: l.browseHubSeeAllSemantic(title),
            isHeader: true,
            excludeSemantics: true,
            pressScale: StashTokens.pressScaleCard,
            child: Padding(
              padding: padding,
              child: Row(
                children: <Widget>[
                  // Loose flex keeps the arrow beside short titles, while
                  // reserving its width before a long title is ellipsized.
                  Flexible(
                    child: Text(
                      title,
                      style: style,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // The approved arrow (hub-arrows.html .chv): regular
                  // weight, about 1.25 x the title, the palette's muted
                  // text colour (a theme token), 6 dp after the title.
                  const SizedBox(width: hubArrowGap),
                  Text(
                    '›',
                    key: ValueKey<String>('hub-arrow-$id'),
                    style: style.copyWith(
                      fontWeight: FontWeight.w400,
                      fontSize: hubArrowFontSize,
                      color: StashPalette.of(context).textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (extra != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: StashTokens.space2),
            child: extra,
          ),
      ],
    );
  }
}

/// One module on the hub.
class HubModuleView extends ConsumerWidget {
  const HubModuleView({
    super.key,
    required this.module,
    required this.onAllSaved,
  });

  final HubModule module;
  final VoidCallback onAllSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    switch (module.kind) {
      case HubModuleKind.saved:
        return HubSavedFiltersModule(onAllSaved: onAllSaved);
      case HubModuleKind.savedFilter:
        return HubSavedFilterShelf(module: module);
      case HubModuleKind.stats:
        return HubStatsModule(module: module);
      case HubModuleKind.random:
        return _RandomModule(module: module);
      case HubModuleKind.galleries:
        final RecentGalleriesState g = ref.watch(recentGalleriesProvider);
        final List<String> ids = g.ids.take(hubRecentGalleriesShown).toList();
        final BrowseQuery? q = hubModuleQuery(
          module,
          now: ref.watch(hubClockProvider)(),
          galleryIds: ids,
        );
        if (q == null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              HubModuleHeader(
                id: module.kind.wire,
                title: HubStrings.title(l, module),
              ),
              HubQuietLine(text: HubStrings.empty(l, module.kind)),
            ],
          );
        }
        return HubQueryShelf(
          module: module,
          spec: HubShelfSpec(q, order: ids, count: module.cardCount),
          seeAll: false,
        );
      case _:
        final BrowseQuery? q = hubModuleQuery(
          module,
          now: ref.watch(hubClockProvider)(),
        );
        if (q == null) return const SizedBox.shrink();
        return HubQueryShelf(
          module: module,
          spec: HubShelfSpec(q, count: module.cardCount),
        );
    }
  }
}

/// Random picks: a random-sorted shelf with Reshuffle beside its header
/// (D66.3); Reshuffle reads a new order.
class _RandomModule extends ConsumerStatefulWidget {
  const _RandomModule({required this.module});

  final HubModule module;

  @override
  ConsumerState<_RandomModule> createState() => _RandomModuleState();
}

class _RandomModuleState extends ConsumerState<_RandomModule> {
  static final math.Random _rng = math.Random();
  int _seed = _rng.nextInt(SortSpec.randomSeedLimit);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseQuery q = hubModuleQuery(
      widget.module,
      now: ref.watch(hubClockProvider)(),
      seed: _seed,
    )!;
    return HubQueryShelf(
      module: widget.module,
      spec: HubShelfSpec(q, count: widget.module.cardCount),
      extra: StashIconButton(
        key: const ValueKey<String>('hub-reshuffle'),
        icon: Icons.shuffle_rounded,
        semanticLabel: l.browseReshuffle,
        onPressed: () => setState(() {
          int next = _rng.nextInt(SortSpec.randomSeedLimit);
          if (next == _seed) next = (next + 1) % SortSpec.randomSeedLimit;
          _seed = next;
        }),
      ),
    );
  }
}

/// A module that is one list: its first [hubShelfSize] cards, a "See all"
/// end tile when more match, and a tappable arrow heading ([seeAll]).
/// [id] overrides the key prefix (a saved filter shelf passes one per
/// filter, so several may coexist); [onSeeAll] overrides what "See all"
/// opens.
class HubQueryShelf extends ConsumerStatefulWidget {
  const HubQueryShelf({
    super.key,
    required this.module,
    required this.spec,
    this.id,
    this.seeAll = true,
    this.onSeeAll,
    this.extra,
  });

  final HubModule module;
  final HubShelfSpec spec;
  final String? id;
  final bool seeAll;
  final VoidCallback? onSeeAll;
  final Widget? extra;

  @override
  ConsumerState<HubQueryShelf> createState() => _HubQueryShelfState();
}

class _HubQueryShelfState extends ConsumerState<HubQueryShelf> {
  /// The shelf's scroll, so "See all" can continue where the user was
  /// (D186: the list opens at the card the shelf was at).
  final ScrollController _shelf = ScrollController();

  /// Width the shelf was last laid out with (set by [build]'s
  /// LayoutBuilder).
  double? _rowW;

  @override
  void dispose() {
    _shelf.dispose();
    super.dispose();
  }

  /// Width of one shelf slot (card + gap): the same rule the shelf row
  /// lays out with (both rows run with `gridCards` here).
  double _slotWidth(BrowseKind kind) {
    final Size window = MediaQuery.sizeOf(context);
    // The shelf's own width (what ShelfRow/GalleryShelf lay out with), so
    // insets never skew `at`; the window only before the first layout.
    final double rowW = _rowW ?? window.width;
    final double gutter = rowW < StashTokens.roomyContentWidth
        ? StashTokens.gutterCompact
        : StashTokens.gutterRoomy;
    final double? gridW = kind == BrowseKind.gallery
        ? GalleryShelf.gridCardWidth(window, rowW, gutter)
        : ShelfRow.gridCardWidth(window, rowW, gutter);
    return (gridW ?? MediaCardMetrics.shelfCardWidth(rowW)) +
        StashTokens.cardGap;
  }

  /// Index of the card at the shelf's leading edge, or null at the start
  /// (then the list opens at the top and carries no `at`).
  int? _leadingIndex(BrowseKind kind, int itemCount) {
    if (itemCount <= 0 || !_shelf.hasClients) return null;
    final double offset = _shelf.offset;
    if (offset <= 0) return null;
    final int i = (offset / _slotWidth(kind)).floor();
    if (i <= 0) return null;
    return i.clamp(0, itemCount - 1);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints c) {
      _rowW = c.maxWidth.isFinite ? c.maxWidth : null;
      return _buildShelf(context);
    },
  );

  Widget _buildShelf(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String title = HubStrings.title(l, widget.module);
    final String id = widget.id ?? widget.module.kind.wire;
    final BrowseQuery query = widget.spec.query;
    final MediaKind kind = query.kind.mediaKind;
    final bool menu = cardHasMenu(query.kind);
    void openAll({int? itemCount}) => openListInBrowse(
      context,
      ref,
      query,
      at: itemCount == null ? null : _leadingIndex(query.kind, itemCount),
    );
    final Result<HubShelf>? r = ref.watch(hubShelfProvider(widget.spec)).value;
    Widget header({int? itemCount}) => HubModuleHeader(
      id: id,
      title: title,
      extra: widget.extra,
      onSeeAll: widget.seeAll
          ? (widget.onSeeAll ?? () => openAll(itemCount: itemCount))
          : null,
    );
    // D97.1: a gallery shelf is portrait 2:3 cards, whose slot is taller
    // than ShelfRow's 16:9 one, so it uses [GalleryShelf].
    Widget shelf({
      required Key key,
      required Widget header,
      required int itemCount,
      required IndexedWidgetBuilder itemBuilder,
      bool loading = false,
      String? loadingSemanticLabel,
      int skeletonCount = 4,
      Widget? empty,
      Widget? seeMore,
    }) => query.kind == BrowseKind.gallery
        ? GalleryShelf(
            key: key,
            header: header,
            itemCount: itemCount,
            itemBuilder: itemBuilder,
            hasMenu: menu,
            controller: _shelf,
            gridCards: true,
            loading: loading,
            loadingSemanticLabel: loadingSemanticLabel,
            skeletonCount: skeletonCount,
            empty: empty,
            seeMore: seeMore,
          )
        : ShelfRow(
            key: key,
            header: header,
            kind: kind,
            itemCount: itemCount,
            itemBuilder: itemBuilder,
            hasMenu: menu,
            controller: _shelf,
            gridCards: true,
            loading: loading,
            loadingSemanticLabel: loadingSemanticLabel,
            skeletonCount: skeletonCount,
            empty: empty,
            seeMore: seeMore,
          );
    Widget none(Widget child) => shelf(
      key: ValueKey<String>('hub-shelf-$id-state'),
      header: header(),
      itemCount: 0,
      itemBuilder: (_, _) => const SizedBox.shrink(),
      empty: child,
    );
    switch (r) {
      case null:
        return shelf(
          key: ValueKey<String>('hub-shelf-$id-loading'),
          header: header(),
          itemCount: 0,
          itemBuilder: (_, _) => const SizedBox.shrink(),
          loading: true,
          loadingSemanticLabel: title,
          skeletonCount: 3,
        );
      case Err<HubShelf>():
        return none(
          HubQuietLine(
            text: l.browseHubLoadFailed,
            onRetry: () => ref.invalidate(hubShelfProvider(widget.spec)),
          ),
        );
      case Ok<HubShelf>(value: final HubShelf v) when v.items.isEmpty:
        return none(
          HubQuietLine(
            key: ValueKey<String>('hub-empty-$id'),
            text: HubStrings.empty(l, widget.module.kind),
          ),
        );
      case Ok<HubShelf>(value: final HubShelf v):
        final int more = v.total - v.items.length;
        return KeyedSubtree(
          key: PageStorageKey<String>('hub-shelf-${widget.module.key}'),
          child: shelf(
            key: ValueKey<String>('hub-shelf-$id'),
            header: header(itemCount: v.items.length),
            itemCount: v.items.length,
            itemBuilder: (BuildContext c, int i) =>
                _card(c, ref, v.items[i], query, i, v.total, id),
            seeMore: widget.seeAll && more > 0
                ? SeeMoreTile(
                    key: ValueKey<String>('hub-more-$id'),
                    label: l.entitySeeAll,
                    sublabel: l.entityMoreCount(more),
                    onTap:
                        widget.onSeeAll ??
                        () => openAll(itemCount: v.items.length),
                  )
                : null,
          ),
        );
    }
  }

  Widget _card(
    BuildContext context,
    WidgetRef ref,
    BrowseItem item,
    BrowseQuery query,
    int index,
    int total,
    String id,
  ) {
    final AppLocalizations l = AppLocalizations.of(context);
    final Key key = ValueKey<String>('hub-card-$id-${item.id}');
    if (item.kind == BrowseKind.marker) {
      // A marker plays its scene from the marker; long press: its page.
      void details() => ref
          .read(navIntentsProvider)
          .push(
            itemDetailLocation(
              ItemStack.browse,
              item.kind,
              item.id,
              title: item.title,
            ),
          );
      return BrowseItemCard(
        key: key,
        item: item,
        sortKey: query.sort.key,
        semanticHint: l.sceneCardPlayHint,
        onTap: () {
          final String? scene = item.sceneId;
          if (scene == null) return details();
          ref
              .read(navIntentsProvider)
              .push(
                AppRoutes.playerScene(scene, startSeconds: item.startSeconds),
              );
        },
        onLongPress: details,
      );
    }
    return ForYouFoldable(
      key: ValueKey<String>('hub-fold-$id-${item.id}'),
      itemKey: forYouFoldKeyOf(item.kind.name, item.id),
      child: HomeRowCard(
        key: key,
        card: ItemInList(item: item, query: query, index: index, total: total),
        stack: ItemStack.browse,
      ),
    );
  }
}
