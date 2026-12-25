/// Two hub modules that are not one list (D72.3): Saved filters as cards
/// (each card shows its filter's first match as the cover and its count;
/// one small read per card, made when the card is built) and the Library
/// stats block (runtime, storage, this week, organized share). A saved
/// filter shelf (D82.13) is one saved filter's matches as a regular shelf.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/empty_value.dart';
import '../../../core/result.dart';
import '../../../data/media/session_images.dart' show SessionImageLoader;
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../home/ui/item_open.dart' show openListInBrowse;
import '../browse_routes.dart';
import '../domain/criterion.dart' show Criterion;
import '../domain/filter_entity.dart';
import '../domain/object_filter.dart';
import '../domain/saved_filter.dart';
import '../domain/sort.dart';
import '../model/browse_item.dart';
import '../model/browse_kind.dart';
import '../state/browse_controller.dart' show browseSavedFiltersProvider;
import '../data/browse_source.dart' show browseSourceProvider;
import '../state/browse_query.dart';
import '../state/library_counts.dart';
import '../ui/browse_strings.dart';
import '../ui/library_count_widgets.dart';
import 'hub_module_views.dart';
import 'hub_modules.dart';
import 'hub_queries.dart';
import 'hub_strings.dart';

/// Saved filters as a sideways row of cards; a tap opens that list.
class HubSavedFiltersModule extends ConsumerWidget {
  const HubSavedFiltersModule({super.key, required this.onAllSaved});

  final VoidCallback onAllSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String title = HubStrings.name(l, HubModuleKind.saved);
    final Result<List<SavedFilter>>? r = ref
        .watch(browseSavedFiltersProvider(null))
        .value;
    final List<SavedFilter> filters = <SavedFilter>[
      if (r case Ok<List<SavedFilter>>(:final List<SavedFilter> value))
        for (final SavedFilter f in value)
          if (f.id != null && BrowseKind.fromModeWire(f.modeWire) != null) f,
    ];
    // D172: while the list loads, skeleton cards hold the row's real
    // height (no jump when it lands); the row then appears as a unit.
    final Widget? body = switch (r) {
      null => null,
      Err<List<SavedFilter>>() => HubQuietLine(
        text: l.browseHubLoadFailed,
        onRetry: () => ref.invalidate(browseSavedFiltersProvider(null)),
      ),
      Ok<List<SavedFilter>>() when filters.isEmpty => HubQuietLine(
        key: const ValueKey<String>('hub-empty-saved'),
        text: l.browseHubEmptySaved,
      ),
      Ok<List<SavedFilter>>() => _SavedRow(filters: filters),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        HubModuleHeader(
          id: HubModuleKind.saved.wire,
          title: title,
          // D172: the "See all" row (6 dp taller than the plain header) is
          // reserved while loading, so it does not appear with the data.
          onSeeAll: (r != null && filters.isEmpty) ? null : onAllSaved,
        ),
        LoadReveal(
          placeholder: SkeletonRegion(
            semanticLabel: title,
            child: const _SavedRow(filters: null),
          ),
          child: body,
        ),
      ],
    );
  }
}

class _SavedRow extends StatelessWidget {
  const _SavedRow({required this.filters});

  /// Null: the loading look, skeleton cards in the same geometry.
  final List<SavedFilter>? filters;

  /// Skeleton cards drawn while loading (enough to fill the row).
  static const int skeletonCards = 4;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints c) {
      final double gutter = hubGutter(c.maxWidth);
      final double cardW = c.maxWidth < 600
          ? (c.maxWidth - 2 * gutter - 2 * StashTokens.cardGap) / 2.4
          : 200;
      final TextScaler scale = MediaQuery.textScalerOf(context);
      final double textH =
          scale.scale(_SavedCard.nameSize * _SavedCard.lineHeight) * 2 +
          scale.scale(_SavedCard.kindSize * _SavedCard.lineHeight) +
          StashTokens.space1;
      final double height =
          cardW / StashTokens.aspectLandscape + _SavedCard.gap + textH;
      final List<SavedFilter>? list = filters;
      if (list == null) {
        return SizedBox(
          key: const ValueKey<String>('hub-saved-loading'),
          height: height,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: gutter),
            itemExtent: cardW + StashTokens.cardGap,
            itemCount: skeletonCards,
            itemBuilder: (BuildContext c, int i) => Padding(
              padding: const EdgeInsetsDirectional.only(
                end: StashTokens.cardGap,
              ),
              child: _SavedCard.skeleton(c),
            ),
          ),
        );
      }
      return SizedBox(
        height: height,
        child: ListView.builder(
          key: const PageStorageKey<String>('hub-saved-row'),
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: gutter),
          itemExtent: cardW + StashTokens.cardGap,
          itemCount: list.length,
          itemBuilder: (BuildContext c, int i) => Padding(
            padding: const EdgeInsetsDirectional.only(end: StashTokens.cardGap),
            child: _SavedCard(filter: list[i]),
          ),
        ),
      );
    },
  );
}

class _SavedCard extends ConsumerWidget {
  const _SavedCard({required this.filter});

  final SavedFilter filter;

  static const double nameSize = 14;
  static const double kindSize = 12;
  static const double lineHeight = 1.3;
  static const double gap = 6;

  /// The card's loading look (D172): the 16:9 cover, two name lines and
  /// the kind line, at the card's own sizes.
  static Widget skeleton(BuildContext context) {
    final TextScaler scale = MediaQuery.textScalerOf(context);
    final double nameLine = scale.scale(nameSize * lineHeight);
    final double kindLine = scale.scale(kindSize * lineHeight);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SkeletonBox(
          aspectRatio: StashTokens.aspectLandscape,
          radius: StashTokens.radiusThumb,
        ),
        const SizedBox(height: gap),
        SizedBox(
          height: nameLine,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SkeletonBox(height: scale.scale(nameSize)),
          ),
        ),
        SizedBox(
          height: kindLine,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: SkeletonBox(height: scale.scale(kindSize)),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final BrowseKind kind = BrowseKind.fromModeWire(filter.modeWire)!;
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final HubShelf? cover = ref
        .watch(hubSavedCoverProvider(filter))
        .value
        ?.valueOrNull;
    final BrowseItem? first = cover == null || cover.items.isEmpty
        ? null
        : cover.items.first;
    // The last known count of this filter on this server shows at once and
    // is replaced in place when the read answers (library book).
    final int? total = ref.watch(
      libraryCountsProvider.select(
        (LibraryBook b) => b.count(librarySavedKey(filter)),
      ),
    );
    final String? count = total == null ? null : BrowseStrings.number(l, total);
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusThumb),
    );
    return StashPressable(
      key: ValueKey<String>('hub-saved-card-${filter.id}'),
      onTap: () => ref
          .read(navIntentsProvider)
          .push(BrowseRoutes.grid(kind, savedFilterId: filter.id)),
      semanticLabel: count == null
          ? filter.name
          : l.browseHubSavedCardSemantic(filter.name, count),
      pressScale: StashTokens.pressScaleCard,
      borderRadius: radius,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AspectRatio(
            aspectRatio: StashTokens.aspectLandscape,
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  MediaImage(
                    image: images?.provider(first?.imageUrl),
                    placeholderSeed: 'saved-${filter.id}',
                  ),
                  if (count != null)
                    PositionedDirectional(
                      end: StashTokens.space2,
                      bottom: StashTokens.space2,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: p.mediaPill,
                          borderRadius: BorderRadius.circular(
                            StashTokens.space1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: CountFade(
                            text: count,
                            child: Text(
                              count,
                              key: ValueKey<String>(
                                'hub-saved-count-${filter.id}',
                              ),
                              style: t.labelSmall?.copyWith(
                                color: p.mediaInk,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: gap),
          Text(
            filter.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: (t.bodyMedium ?? const TextStyle()).copyWith(
              fontSize: nameSize,
              height: lineHeight,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            BrowseStrings.kindPlural(l, kind),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (t.bodySmall ?? const TextStyle()).copyWith(
              fontSize: kindSize,
              height: lineHeight,
              color: p.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// One saved filter's matches as a regular hub shelf (D82.13): the filter's
/// own criteria, sort and text, with its name as the heading and "See all"
/// opening it in Browse. The filter is looked up among the server's saved
/// filters, so one deleted on the server shows one quiet line with Remove.
class HubSavedFilterShelf extends ConsumerStatefulWidget {
  const HubSavedFilterShelf({super.key, required this.module});

  final HubModule module;

  @override
  ConsumerState<HubSavedFilterShelf> createState() =>
      _HubSavedFilterShelfState();
}

class _HubSavedFilterShelfState extends ConsumerState<HubSavedFilterShelf> {
  /// Shuffle of a Random filter that carries no seed of its own, so the
  /// shelf and its "See all" (D186) show one order.
  late final int _seed = math.Random().nextInt(SortSpec.randomSeedLimit);

  @override
  Widget build(BuildContext context) {
    final HubModule module = widget.module;
    final AppLocalizations l = AppLocalizations.of(context);
    final String id = module.targetId ?? '';
    final String title = HubStrings.title(l, module);
    final String keyId = 'filter-$id';
    final Result<List<SavedFilter>>? r = ref
        .watch(browseSavedFiltersProvider(null))
        .value;
    SavedFilter? found;
    if (r case Ok<List<SavedFilter>>(:final List<SavedFilter> value)) {
      for (final SavedFilter f in value) {
        if (f.id == id) {
          found = f;
          break;
        }
      }
    }
    if (r == null) {
      return ShelfRow(
        key: ValueKey<String>('hub-shelf-$keyId-loading'),
        header: HubModuleHeader(id: keyId, title: title),
        kind: BrowseKind.scene.mediaKind,
        itemCount: 0,
        itemBuilder: (_, _) => const SizedBox.shrink(),
        gridCards: true,
        loading: true,
        loadingSemanticLabel: title,
        skeletonCount: 3,
      );
    }
    if (r is Err<List<SavedFilter>>) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          HubModuleHeader(id: keyId, title: title),
          HubQuietLine(
            text: l.browseHubLoadFailed,
            onRetry: () => ref.invalidate(browseSavedFiltersProvider(null)),
          ),
        ],
      );
    }
    final BrowseKind? kind = found == null
        ? null
        : BrowseKind.fromModeWire(found.modeWire);
    if (found == null || kind == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          HubModuleHeader(id: keyId, title: title),
          HubQuietLine(
            key: ValueKey<String>('hub-saved-filter-gone-$id'),
            text: l.browseHubSavedFilterGone,
            actionLabel: l.browseHubSavedFilterRemove,
            actionKey: ValueKey<String>('hub-saved-filter-remove-$id'),
            onRetry: () => ref.read(hubModulesProvider.notifier).remove(module),
          ),
        ],
      );
    }
    final SavedFilter filter = found;
    BrowseQuery query = BrowseQuery.fromSaved(kind, filter);
    // A seed stored in the filter is never replayed: the shelf draws its own.
    query = query.copyWith(sort: query.sort.freshForEntry());
    // D186: a saved filter sorted Random IS a Random shelf: its seed goes
    // to "See all" and the list opens at the card the shelf was at.
    final bool random = query.sort.isRandom;
    if (random && query.sort.randomSeed == null) {
      query = query.copyWith(
        sort: SortSpec('random', query.sort.direction, randomSeed: _seed),
      );
    }
    return HubQueryShelf(
      module: module,
      id: keyId,
      spec: HubShelfSpec(query, count: module.cardCount),
      onSeeAll: random
          ? null
          : () => ref
                .read(navIntentsProvider)
                .push(BrowseRoutes.grid(kind, savedFilterId: filter.id)),
    );
  }
}

/// Library stats (D83.14): the numbers the user chose, in their order, three
/// per row; each opens the scenes (or galleries, images, performers) behind
/// it. With nothing stored these are today's four cells.
class HubStatsModule extends ConsumerWidget {
  const HubStatsModule({super.key, required this.module});

  final HubModule module;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final List<HubStatKind> order = <HubStatKind>[
      for (final HubStatKind k in module.orderedStats)
        if (module.shownStats.contains(k)) k,
    ];
    // The read keeps going and records its answers into the library book;
    // the cells show the book's numbers for the active server only, so a
    // value kept from another server while this reloads never shows, and a
    // failed refresh keeps the last numbers (D150).
    final AsyncValue<Result<HubStats>> live = ref.watch(
      hubStatsProvider(HubStatsRequest(order)),
    );
    final LibraryBook s = ref.watch(libraryCountsProvider);
    // An answer (or error) of a source of another server than the book's is
    // that server's: it shows no error block here (A10).
    final String? from = librarySourceServer(ref.watch(browseSourceProvider));
    final bool foreign = from != null && from != s.serverId;
    final Result<HubStats>? r = live.isLoading || foreign ? null : live.value;
    final Widget header = HubModuleHeader(
      id: HubModuleKind.stats.wire,
      title: HubStrings.name(l, HubModuleKind.stats),
    );
    if (r is Err<HubStats> && !order.any((HubStatKind k) => _has(s, k))) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          header,
          HubQuietLine(
            text: l.browseHubLoadFailed,
            onRetry: () =>
                ref.invalidate(hubStatsProvider(HubStatsRequest(order))),
          ),
        ],
      );
    }
    if (order.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          header,
          HubQuietLine(
            key: const ValueKey<String>('hub-empty-stats'),
            text: l.browseHubStatsNoneShown,
          ),
        ],
      );
    }
    final double gutter = hubGutter(MediaQuery.sizeOf(context).width);
    final List<List<_Stat>> rows = <List<_Stat>>[
      for (int i = 0; i < order.length; i += 3)
        <_Stat>[
          for (final HubStatKind k in order.skip(i).take(3))
            _stat(l, ref, context, k, s),
        ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        header,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: Column(
            children: <Widget>[
              for (int r = 0; r < rows.length; r++) ...<Widget>[
                if (r > 0) const SizedBox(height: StashTokens.space2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (int i = 0; i < 3; i++) ...<Widget>[
                      if (i > 0) const SizedBox(width: StashTokens.space2),
                      Expanded(
                        child: i < rows[r].length
                            ? _StatCell(stat: rows[r][i])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  _Stat _stat(
    AppLocalizations l,
    WidgetRef ref,
    BuildContext context,
    HubStatKind kind,
    LibraryBook s,
  ) {
    const String none = emptyValueText;
    String n(String key) {
      final int? v = s.count(key);
      return v == null ? none : BrowseStrings.number(l, v);
    }

    void open(BrowseQuery q) => openListInBrowse(context, ref, q);
    BrowseQuery scenes(
      SortSpec sort, [
      List<Criterion> c = const <Criterion>[],
    ]) => BrowseQuery(
      kind: BrowseKind.scene,
      filter: ObjectFilter(FilterEntity.scene, c),
      sort: sort,
    );
    final String label = HubStrings.statCellLabel(l, kind);
    return switch (kind) {
      HubStatKind.runtime => _Stat(
        kind.wire,
        s.value(libraryRuntimeKey) == null
            ? none
            : l.browseHubHours(
                BrowseStrings.number(
                  l,
                  (s.value(libraryRuntimeKey)! / 3600).round(),
                ),
              ),
        label,
        () => open(scenes(const SortSpec('duration', SortDirection.desc))),
      ),
      HubStatKind.storage => _Stat(
        kind.wire,
        s.value(libraryStorageKey) == null
            ? none
            : BrowseStrings.bytes(l, s.value(libraryStorageKey)!.toDouble()),
        label,
        () => open(scenes(const SortSpec('filesize', SortDirection.desc))),
      ),
      HubStatKind.week => _Stat(
        kind.wire,
        s.count(libraryWeekKey) == null
            ? none
            : l.browseHubWeekValue(n(libraryWeekKey)),
        label,
        () => open(
          scenes(const SortSpec('created_at', SortDirection.desc), <Criterion>[
            createdSince(hubWeekStart(ref.read(hubClockProvider)())),
          ]),
        ),
      ),
      HubStatKind.organized => _Stat(
        kind.wire,
        _organizedPercent(s) == null
            ? none
            : l.browseHubPercent('${_organizedPercent(s)}'),
        label,
        () => open(
          scenes(const SortSpec('created_at', SortDirection.desc), <Criterion>[
            hubOrganizedCriterion,
          ]),
        ),
      ),
      HubStatKind.scenes => _Stat(
        kind.wire,
        n(libraryKindKey(BrowseKind.scene)),
        label,
        () => open(scenes(const SortSpec('created_at', SortDirection.desc))),
      ),
      HubStatKind.favorites => _Stat(
        kind.wire,
        n(libraryFavoritesKey),
        label,
        () => open(
          scenes(const SortSpec('rating', SortDirection.desc), <Criterion>[
            hubFavoritesCriterion,
          ]),
        ),
      ),
      HubStatKind.galleries => _Stat(
        kind.wire,
        n(libraryKindKey(BrowseKind.gallery)),
        label,
        () => open(
          BrowseQuery(
            kind: BrowseKind.gallery,
            sort: const SortSpec('created_at', SortDirection.desc),
          ),
        ),
      ),
      HubStatKind.images => _Stat(
        kind.wire,
        n(libraryKindKey(BrowseKind.image)),
        label,
        () => open(
          BrowseQuery(
            kind: BrowseKind.image,
            sort: const SortSpec('created_at', SortDirection.desc),
          ),
        ),
      ),
      HubStatKind.performers => _Stat(
        kind.wire,
        n(libraryKindKey(BrowseKind.performer)),
        label,
        () => open(
          BrowseQuery(
            kind: BrowseKind.performer,
            sort: const SortSpec('created_at', SortDirection.desc),
          ),
        ),
      ),
      HubStatKind.unrated => _Stat(
        kind.wire,
        n(libraryUnratedKey),
        label,
        () => open(
          scenes(const SortSpec('created_at', SortDirection.desc), <Criterion>[
            hubUnratedCriterion,
          ]),
        ),
      ),
    };
  }
}

class _Stat {
  const _Stat(this.id, this.value, this.label, this.onTap);
  final String id;
  final String value;
  final String label;
  final VoidCallback onTap;
}

/// Book key of the number behind a stats cell (the organized share needs
/// the scene total too).
String _statKey(HubStatKind k) => switch (k) {
  HubStatKind.runtime => libraryRuntimeKey,
  HubStatKind.storage => libraryStorageKey,
  HubStatKind.week => libraryWeekKey,
  HubStatKind.organized => libraryOrganizedKey,
  HubStatKind.scenes => libraryKindKey(BrowseKind.scene),
  HubStatKind.favorites => libraryFavoritesKey,
  HubStatKind.galleries => libraryKindKey(BrowseKind.gallery),
  HubStatKind.images => libraryKindKey(BrowseKind.image),
  HubStatKind.performers => libraryKindKey(BrowseKind.performer),
  HubStatKind.unrated => libraryUnratedKey,
};

bool _has(LibraryBook b, HubStatKind k) => k == HubStatKind.organized
    ? _organizedPercent(b) != null
    : b.value(_statKey(k)) != null;

/// Organized share 0..100 from the book (0 without scenes), or null when
/// either number was never answered.
int? _organizedPercent(LibraryBook b) {
  final int? scenes = b.count(libraryKindKey(BrowseKind.scene));
  final int? organized = b.count(libraryOrganizedKey);
  if (scenes == null || organized == null) return null;
  // Counted at different moments, organized can briefly exceed the total.
  return scenes == 0 ? 0 : (organized * 100 / scenes).round().clamp(0, 100);
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.stat});

  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusMd),
    );
    return StashPressable(
      key: ValueKey<String>('hub-stat-${stat.id}'),
      onTap: stat.onTap,
      semanticLabel: l.browseHubStatSemantic(stat.label, stat.value),
      excludeSemantics: true,
      pressScale: StashTokens.pressScaleCard,
      borderRadius: radius,
      // Fill the cell (the pressable would center a smaller child).
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(
          minHeight: StashTokens.hubSavedMinHeight,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: StashTokens.space2,
          vertical: StashTokens.space3,
        ),
        decoration: BoxDecoration(color: p.card, borderRadius: radius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            FittedBox(
              fit: BoxFit.scaleDown,
              child: CountFade(
                text: stat.value,
                child: Text(
                  stat.value,
                  key: ValueKey<String>('hub-stat-value-${stat.id}'),
                  maxLines: 1,
                  style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: StashTokens.space1),
            Text(
              stat.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: t.labelSmall?.copyWith(color: p.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
