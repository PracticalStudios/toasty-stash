/// Search's waiting and empty pages (D87.6, S9): placeholders with the
/// stalled line, and no results with the closest names.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../../home/ui/item_open.dart';
import '../domain/search_rank.dart';
import '../state/search_controller.dart';
import 'search_results.dart' show searchGutter, searchSectionCap;
import 'search_suggestions.dart';

/// The results page's skeleton in its final shape (D92 Q3 A): the top
/// result row (picture, two lines, two buttons), the header of its scenes
/// and, on wide windows, the names beside it. Held until the reveal, or
/// where a top result is still to come after it.
class SearchTopSkeleton extends StatelessWidget {
  const SearchTopSkeleton({super.key, this.wide = false});

  /// Names sit beside the top result (windows of expanded width).
  final bool wide;

  static const Key rowKey = ValueKey<String>('search-top-skeleton');

  @override
  Widget build(BuildContext context) => Column(
    key: rowKey,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      const SizedBox(height: StashTokens.space3),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SkeletonBox(
            width: searchTopSkeletonPicture,
            height: searchTopSkeletonPicture,
            radius: StashTokens.radiusThumb,
          ),
          const SizedBox(width: StashTokens.space3),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SkeletonBox(width: 120, height: 16),
                SizedBox(height: StashTokens.space2),
                SkeletonBox(width: 90, height: 12),
                SizedBox(height: StashTokens.space3),
                Row(
                  children: <Widget>[
                    SkeletonBox(width: 98, height: 36, radius: 18),
                    SizedBox(width: StashTokens.space2),
                    SkeletonBox(width: 65, height: 36, radius: 18),
                  ],
                ),
              ],
            ),
          ),
          if (wide)
            const Padding(
              padding: EdgeInsetsDirectional.only(start: StashTokens.space6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SkeletonBox(width: 110, height: 16),
                  SizedBox(height: StashTokens.space3),
                  SkeletonBox(width: 64, height: 64, shape: BoxShape.circle),
                ],
              ),
            ),
        ],
      ),
      const SizedBox(height: StashTokens.space4),
      const Align(
        alignment: AlignmentDirectional.centerStart,
        child: SkeletonBox(width: 150, height: 14),
      ),
      const SizedBox(height: StashTokens.space3),
    ],
  );
}

/// The top row's picture in the skeleton.
const double searchTopSkeletonPicture = 72;

/// Nothing back yet: the page's skeleton in its final shape (D92 Q3 A);
/// after [searchStallAfter] one line "Couldn't search." + Retry above it
/// (D87.6 A). The results fill in by themselves when the server answers.
class SearchWaiting extends StatelessWidget {
  const SearchWaiting({
    super.key,
    required this.stalled,
    required this.onRetry,
  });

  final bool stalled;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double gutter = searchGutter(box.maxWidth);
        final double innerW = math.max(0, box.maxWidth - gutter * 2);
        final int columns = MediaGridLayout.of(
          context,
          gridWidth: innerW,
        ).columns;
        return CustomScrollView(
          key: const ValueKey<String>('search-loading'),
          physics: const NeverScrollableScrollPhysics(),
          slivers: <Widget>[
            if (stalled)
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    key: const ValueKey<String>('search-stalled'),
                    children: <Widget>[
                      Icon(
                        Icons.error_outline_rounded,
                        size: StashTokens.iconSm,
                        color: p.textMuted,
                      ),
                      const SizedBox(width: StashTokens.space3),
                      Expanded(
                        child: Text(
                          l.searchStalled,
                          style:
                              (Theme.of(context).textTheme.bodyMedium ??
                                      const TextStyle())
                                  .copyWith(color: p.textMuted),
                        ),
                      ),
                      StashButton(
                        key: const ValueKey<String>('search-stalled-retry'),
                        label: l.browseRetry,
                        variant: StashButtonVariant.text,
                        size: StashButtonSize.small,
                        onPressed: onRetry,
                      ),
                    ],
                  ),
                ),
              ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                StashTokens.space3,
                gutter,
                0,
              ),
              sliver: SliverOpacity(
                opacity: stalled ? StashTokens.disabledOpacity : 1,
                sliver: SliverToBoxAdapter(
                  child: SkeletonRegion(
                    semanticLabel: l.searchLoading,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        SearchTopSkeleton(
                          wide: box.maxWidth >= WindowBreakpoints.expanded,
                        ),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: mediaGridDelegate(
                            context,
                            width: innerW,
                            hasMenu: true,
                          ),
                          itemCount: searchSectionCap(columns, 3),
                          itemBuilder: (_, _) =>
                              const SkeletonMediaCard(kind: MediaKind.scene),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// No results (S9): the message, the closest names for the first letters,
/// and "Browse all scenes".
class SearchNoResults extends ConsumerWidget {
  const SearchNoResults({
    super.key,
    required this.state,
    required this.stack,
    required this.onFill,
  });

  final GlobalSearchState state;
  final ItemStack stack;
  final ValueChanged<String> onFill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    return ListView(
      key: const ValueKey<String>('search-empty'),
      padding: const EdgeInsets.only(bottom: StashTokens.space5),
      children: <Widget>[
        StateBlock(
          kind: StateBlockKind.empty,
          icon: Icons.search_off_rounded,
          title: l.searchNoResults(state.query),
          actionLabel: l.searchBrowseAllScenes,
          onAction: () => openListInBrowse(
            context,
            ref,
            BrowseQuery(kind: BrowseKind.scene, sort: searchNewestFirst),
          ),
        ),
        if (state.closest.isNotEmpty) ...<Widget>[
          SectionHeader(title: l.searchClosest),
          for (final SearchSuggestion c in state.closest)
            SearchSuggestionRow(
              key: ValueKey<String>('search-closest-${c.kind.segment}-${c.id}'),
              suggestion: c,
              query: state.query.substring(0, 3),
              onTap: () => ItemOpen.tap(
                context,
                ref,
                ItemInList(
                  item: c.item,
                  query: c.query,
                  index: c.index,
                  total: c.total,
                ),
                stack,
              ),
              onFill: () => onFill(c.title),
            ),
        ],
      ],
    );
  }
}
