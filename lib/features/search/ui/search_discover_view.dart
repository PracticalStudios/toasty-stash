/// Search before anything is typed (D87.4, S5/S8): recent searches (5 +
/// "Show all"), "Search in" kind chips, your performers as 56 dp pictures
/// (favourites first, then the most played) and the top tags as chips.
/// No studios (owner). A text shorter than the minimum shows the hint on
/// top.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_strings.dart';
import '../data/search_discover.dart';
import '../data/search_history.dart';
import '../state/search_controller.dart';
import 'search_chips.dart';
import 'search_suggestions.dart';

/// Recent searches shown before "Show all".
const int searchRecentShown = 5;

/// "Your performers" picture size (D87.4).
const double searchPersonSize = 56;

class SearchDiscoverView extends ConsumerStatefulWidget {
  const SearchDiscoverView({
    super.key,
    required this.text,
    required this.onSearch,
    required this.onFill,
    required this.onScope,
    required this.onOpen,
  });

  final String text;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onFill;
  final ValueChanged<BrowseKind> onScope;
  final ValueChanged<BrowseItem> onOpen;

  @override
  ConsumerState<SearchDiscoverView> createState() => _SearchDiscoverViewState();
}

class _SearchDiscoverViewState extends ConsumerState<SearchDiscoverView> {
  bool _allRecent = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final List<String> history = ref.watch(searchHistoryProvider);
    final SearchDiscover discover =
        ref.watch(searchDiscoverProvider).value ?? const SearchDiscover();
    final List<String> shown = _allRecent
        ? history
        : history.take(searchRecentShown).toList();
    const EdgeInsets gutters = EdgeInsets.symmetric(
      horizontal: StashTokens.gutterCompact,
    );
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: StashTokens.roomyContentWidth,
        ),
        child: ListView(
          key: const ValueKey<String>('search-recents'),
          padding: const EdgeInsets.only(bottom: StashTokens.space5),
          children: <Widget>[
            if (history.isNotEmpty) ...<Widget>[
              SectionHeader(
                title: l.searchRecentTitle,
                trailing: StashButton(
                  key: const ValueKey<String>('search-recents-clear'),
                  label: l.searchRecentClear,
                  variant: StashButtonVariant.text,
                  size: StashButtonSize.small,
                  onPressed: () {
                    ref.read(searchHistoryProvider.notifier).clear();
                    showStashToast(context, message: l.searchHistoryCleared);
                  },
                ),
              ),
              for (final String q in shown)
                SearchPlainRow(
                  key: ValueKey<String>('search-recent-$q'),
                  icon: Icons.history_rounded,
                  label: Text(
                    q,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyLarge,
                  ),
                  semanticLabel: q,
                  onTap: () => widget.onSearch(q),
                  trailing: StashIconButton(
                    key: ValueKey<String>('search-recent-remove-$q'),
                    icon: Icons.close_rounded,
                    semanticLabel: l.searchRecentRemove(q),
                    variant: StashIconButtonVariant.muted,
                    onPressed: () =>
                        ref.read(searchHistoryProvider.notifier).remove(q),
                  ),
                ),
              if (history.length > searchRecentShown)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: StashTokens.space6 + StashTokens.space3,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: StashButton(
                      key: const ValueKey<String>('search-recents-all'),
                      label: _allRecent
                          ? l.searchRecentShowFewer
                          : l.searchRecentShowAll(history.length),
                      variant: StashButtonVariant.text,
                      size: StashButtonSize.small,
                      onPressed: () => setState(() => _allRecent = !_allRecent),
                    ),
                  ),
                ),
            ],
            SectionHeader(title: l.searchInTitle),
            Padding(
              padding: gutters,
              child: Wrap(
                spacing: StashTokens.space2,
                children: <Widget>[
                  for (final BrowseKind k in searchKinds)
                    SearchChip(
                      key: ValueKey<String>('search-in-${k.segment}'),
                      icon: searchKindIcon(k),
                      label: BrowseStrings.kindPlural(l, k),
                      onTap: () => widget.onScope(k),
                    ),
                ],
              ),
            ),
            if (discover.performers.isNotEmpty) ...<Widget>[
              SectionHeader(
                title: l.searchYourPerformers,
                trailing: StashButton(
                  key: const ValueKey<String>('search-people-all'),
                  label: l.searchChipAll,
                  semanticLabel: l.searchAllSemantic(
                    BrowseStrings.kindPlural(l, BrowseKind.performer),
                  ),
                  variant: StashButtonVariant.text,
                  size: StashButtonSize.small,
                  onPressed: () => widget.onScope(BrowseKind.performer),
                ),
              ),
              SearchPeopleRow(
                people: discover.performers,
                size: searchPersonSize,
                keyPrefix: 'search-person',
                onOpen: widget.onOpen,
              ),
            ],
            if (discover.tags.isNotEmpty) ...<Widget>[
              SectionHeader(title: l.searchTopTags),
              Padding(
                padding: gutters,
                child: Wrap(
                  spacing: StashTokens.space2,
                  children: <Widget>[
                    for (final BrowseItem tag in discover.tags)
                      SearchChip(
                        key: ValueKey<String>('search-top-tag-${tag.id}'),
                        label: tag.title,
                        count: tag.sceneCount > 0
                            ? BrowseStrings.number(l, tag.sceneCount)
                            : null,
                        onTap: () => widget.onOpen(tag),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A sideways row of round pictures with the name under each (your
/// performers before typing; the matching performers in "All").
class SearchPeopleRow extends StatelessWidget {
  const SearchPeopleRow({
    super.key,
    required this.people,
    required this.size,
    required this.keyPrefix,
    required this.onOpen,
    this.gutter = StashTokens.gutterCompact,
  });

  final List<BrowseItem> people;
  final double size;
  final String keyPrefix;
  final ValueChanged<BrowseItem> onOpen;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    final TextStyle name = t.bodySmall ?? const TextStyle();
    // Picture, gap and up to two lines of the name at the current text
    // scale.
    final TextPainter lines = TextPainter(
      text: TextSpan(text: 'Ag\nAg', style: name),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: TextDirection.ltr,
      maxLines: 2,
    )..layout();
    final double height = (size + StashTokens.space2 + lines.height)
        .ceilToDouble();
    lines.dispose();
    final double width = size + StashTokens.space3;
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: gutter),
        itemCount: people.length,
        separatorBuilder: (_, _) => const SizedBox(width: StashTokens.space1),
        itemBuilder: (BuildContext c, int i) {
          final BrowseItem who = people[i];
          return StashPressable(
            key: ValueKey<String>('$keyPrefix-${who.id}'),
            onTap: () => onOpen(who),
            semanticLabel: who.title,
            excludeSemantics: true,
            child: SizedBox(
              width: width,
              child: Column(
                children: <Widget>[
                  SearchThumb(item: who, size: size),
                  const SizedBox(height: StashTokens.space2),
                  Text(
                    who.title,
                    // Two lines only when every word fits a line: a name
                    // never breaks mid-word (review r2 P3-3).
                    maxLines: _wordsFit(context, who.title, name, width)
                        ? 2
                        : 1,
                    softWrap: _wordsFit(context, who.title, name, width),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: name,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Whether each word of [text] fits [width] on its own at the current
/// text scale. O(words).
bool _wordsFit(BuildContext context, String text, TextStyle style, double w) {
  final TextScaler scale = MediaQuery.textScalerOf(context);
  for (final String word in text.split(RegExp(r'\s+'))) {
    final TextPainter tp = TextPainter(
      text: TextSpan(text: word, style: style),
      textScaler: scale,
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final bool fits = tp.width <= w;
    tp.dispose();
    if (!fits) return false;
  }
  return true;
}
