/// The top of "All" (D87.2 A, S1/S3): the top result row — a 72 dp
/// picture, the name, "Performer · 4 scenes" and two 36 dp buttons, Play
/// all (her scenes newest first as the queue) and Open (her page) — and
/// the other matching names as a compact band: people as 64 dp pictures,
/// studios, groups and tags as chips.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_strings.dart';
import '../state/search_controller.dart';
import 'search_chips.dart';
import 'search_discover_view.dart' show SearchPeopleRow;
import 'search_suggestions.dart';

/// Top result picture.
const double searchTopPicture = 72;

/// Pictures in the "Performers" band of "All".
const double searchBandPerson = 64;

/// Width of the top result on wide windows, where the other names sit
/// beside it (7-A: people from x≈560).
const double searchTopResultWidth = 536;

/// The heading of the top result's own scenes, worded for its kind
/// (review r2 P3-2): "Scenes with D. Rook", "Scenes tagged chrome",
/// "Scenes from Chrome & Co.", "Scenes in The Chrome Collection".
String searchScenesOfTitle(AppLocalizations l, BrowseItem item) =>
    switch (item.kind) {
      BrowseKind.tag => l.searchScenesTagged(item.title),
      BrowseKind.studio => l.searchScenesFrom(item.title),
      BrowseKind.group => l.searchScenesIn(item.title),
      _ => l.searchScenesWith(item.title),
    };

class SearchTopResult extends StatelessWidget {
  const SearchTopResult({
    super.key,
    required this.top,
    required this.onOpen,
    required this.onPlayAll,
    this.waiting = false,
    this.gutter = StashTokens.gutterCompact,
  });

  final SearchTop top;
  final double gutter;
  final VoidCallback onOpen;

  /// Null while her scenes are loading or when she has none.
  final VoidCallback? onPlayAll;

  /// Play all is reading its list: the working sign on it.
  final bool waiting;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final BrowseItem item = top.item;
    final int scenes = top.page?.count ?? item.sceneCount;
    final String sub = <String>[
      BrowseStrings.kindOne(l, item.kind),
      if (scenes > 0) l.browseScenesCount(scenes),
    ].join(' · ');
    return Padding(
      key: ValueKey<String>('search-top-${item.kind.segment}-${item.id}'),
      padding: EdgeInsets.fromLTRB(
        gutter,
        StashTokens.space3,
        gutter,
        StashTokens.space3,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          StashPressable(
            onTap: onOpen,
            semanticLabel: l.searchTopResultSemantic(item.title),
            excludeSemantics: true,
            child: SearchThumb(item: item, size: searchTopPicture),
          ),
          const SizedBox(width: StashTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (t.titleMedium ?? const TextStyle()).copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (t.bodyMedium ?? const TextStyle()).copyWith(
                    color: p.textMuted,
                  ),
                ),
                const SizedBox(height: StashTokens.space2),
                Wrap(
                  spacing: StashTokens.space2,
                  runSpacing: StashTokens.space2,
                  children: <Widget>[
                    _PillButton(
                      key: const ValueKey<String>('search-top-play'),
                      label: l.browsePlayAll,
                      semanticLabel: l.searchPlayAllSemantic(item.title),
                      icon: Icons.play_arrow_rounded,
                      primary: true,
                      loading: waiting,
                      onTap: onPlayAll,
                    ),
                    _PillButton(
                      key: const ValueKey<String>('search-top-open'),
                      label: l.searchTopOpen,
                      semanticLabel: l.searchTopResultSemantic(item.title),
                      onTap: onOpen,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A 36 dp pill: [primary] light with dark text (Play all), otherwise the
/// raised fill (Open).
class _PillButton extends StatelessWidget {
  const _PillButton({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    this.icon,
    this.primary = false,
    this.loading = false,
  });

  final String label;
  final String semanticLabel;
  final IconData? icon;
  final bool primary;
  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final Color bg = primary ? p.inverseSurface : p.raised;
    final Color fg = primary ? p.onInverseSurface : p.textPrimary;
    final Widget pill = Container(
      constraints: const BoxConstraints(minHeight: StashTokens.buttonHeightSm),
      padding: EdgeInsetsDirectional.fromSTEB(
        icon == null ? StashTokens.space4 : StashTokens.space3,
        0,
        StashTokens.space4,
        0,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(StashTokens.buttonHeightSm / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            if (loading)
              StashSpinner(size: StashTokens.iconSm, color: fg)
            else
              Icon(icon, size: StashTokens.iconSm, color: fg),
            const SizedBox(width: StashTokens.space1),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  (Theme.of(context).textTheme.labelLarge ?? const TextStyle())
                      .copyWith(color: fg, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: Opacity(
        opacity: onTap == null ? StashTokens.disabledOpacity : 1,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(StashTokens.buttonHeightSm / 2),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: StashTokens.minTouchTarget,
            ),
            child: Center(widthFactor: 1, child: pill),
          ),
        ),
      ),
    );
  }
}

/// The other matching names under the top result: a "Performers" band of
/// pictures, then studios, groups and tags as one sideways row of chips.
class SearchEntityBand extends StatelessWidget {
  const SearchEntityBand({
    super.key,
    required this.people,
    required this.others,
    required this.peopleCount,
    required this.onOpen,
    required this.onAllPeople,
    this.gutter = StashTokens.gutterCompact,
  });

  final double gutter;
  final List<BrowseItem> people;
  final List<BrowseItem> others;
  final int peopleCount;
  final ValueChanged<BrowseItem> onOpen;
  final VoidCallback onAllPeople;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String title = BrowseStrings.kindPlural(l, BrowseKind.performer);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (people.isNotEmpty) ...<Widget>[
          SectionHeader(
            key: const ValueKey<String>('search-group-performer'),
            padding: EdgeInsetsDirectional.fromSTEB(
              gutter,
              StashTokens.space3,
              gutter,
              StashTokens.space2,
            ),
            title: title,
            countLabel: BrowseStrings.number(l, peopleCount),
            trailing: peopleCount > people.length
                ? searchAllLink(
                    l,
                    key: const ValueKey<String>('search-performer-see-all'),
                    count: peopleCount,
                    kind: title,
                    onTap: onAllPeople,
                  )
                : null,
          ),
          SearchPeopleRow(
            people: people,
            size: searchBandPerson,
            keyPrefix: 'search-performer',
            onOpen: onOpen,
            gutter: gutter,
          ),
        ],
        if (others.isNotEmpty)
          SizedBox(
            key: const ValueKey<String>('search-entity-chips'),
            height: StashTokens.minTouchTarget,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: gutter),
              itemCount: others.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: StashTokens.space2),
              itemBuilder: (_, int i) {
                final BrowseItem e = others[i];
                return SearchChip(
                  key: ValueKey<String>('search-${e.kind.segment}-${e.id}'),
                  icon: searchKindIcon(e.kind),
                  label: e.title,
                  count: e.sceneCount > 0
                      ? BrowseStrings.number(l, e.sceneCount)
                      : null,
                  semanticLabel: searchKindLine(l, e).isEmpty
                      ? e.title
                      : '${e.title}, ${searchKindLine(l, e)}',
                  onTap: () => onOpen(e),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// "All 8 ›": a section's link to its whole list.
Widget searchAllLink(
  AppLocalizations l, {
  required Key key,
  required int count,
  required String kind,
  required VoidCallback onTap,
}) => StashButton(
  key: key,
  label: l.searchAllCount(BrowseStrings.number(l, count)),
  semanticLabel: l.searchAllSemantic(kind),
  variant: StashButtonVariant.text,
  size: StashButtonSize.small,
  onPressed: onTap,
);
