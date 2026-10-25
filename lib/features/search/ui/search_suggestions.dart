/// Suggestions while typing (D87.3 A, S2/S6/S7, D92): a first "Search “chr”"
/// row, up to 3 recent searches that start with the text, up to 2 scene
/// titles opened lately on this device (D92 Q2 C, local, no server read),
/// then rich name rows (performers, tags, studios) — a 40 dp picture (round
/// for people, 16:9 for scenes), the name with the typed letters in bold,
/// the kind under it, and a 48 dp ↖ arrow that puts the name in the field
/// without searching. Tapping a row opens the item itself. The last list
/// stays on screen while the next one is looked up; a spinner appears only
/// when nothing else is on screen, under the shared spinner rule (D172
/// Q4 C: after 0.3 s, then at least 0.5 s).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_card.dart' show isDefaultStudioImage;
import '../../browse/ui/browse_strings.dart';
import '../data/recent_scenes.dart';
import '../data/search_history.dart';
import '../domain/search_rank.dart';
import '../state/search_controller.dart';

/// Suggestion picture size.
const double searchThumbSize = 40;

/// Height of a rich suggestion row.
const double searchSuggestionRowHeight = 56;

/// The "opened …" part of a recently opened scene's line, from the whole
/// days since [openedAtMs] at [now]: today, yesterday, N days ago, last
/// week, N weeks ago, a while ago.
String searchOpenedWhen(AppLocalizations l, int openedAtMs, DateTime now) {
  final int days = now
      .difference(DateTime.fromMillisecondsSinceEpoch(openedAtMs))
      .inDays;
  if (days <= 0) return l.searchOpenedToday;
  if (days == 1) return l.searchOpenedYesterday;
  if (days < 7) return l.searchOpenedDaysAgo(days);
  if (days < 14) return l.searchOpenedLastWeek;
  if (days <= 60) return l.searchOpenedWeeksAgo(days ~/ 7);
  return l.searchOpenedEarlier;
}

/// "Performer · 6 scenes", "Scene · 24:24 · Chromewell", "Gallery · 14
/// images": the kind in words, then what a card would say.
String searchKindLine(AppLocalizations l, BrowseItem i) {
  final String kind = BrowseStrings.kindOne(l, i.kind);
  return <String>[
    kind,
    ...switch (i.kind) {
      BrowseKind.performer ||
      BrowseKind.studio ||
      BrowseKind.tag ||
      BrowseKind.group when i.sceneCount > 0 => <String>[
        l.browseScenesCount(i.sceneCount),
      ],
      BrowseKind.scene => <String>[
        if ((i.durationSeconds ?? 0) > 0)
          BrowseStrings.duration(i.durationSeconds!),
        if (i.performers.isNotEmpty) i.performers.first.name,
      ],
      BrowseKind.gallery when i.imageCount > 0 => <String>[
        l.browseImagesCount(i.imageCount),
      ],
      _ => const <String>[],
    },
  ].join(' · ');
}

/// An item's picture at [size]: round for performers, a 16:9 frame for
/// scenes and markers, a rounded square for the rest. Without a picture
/// (null, or Stash's generated default) performer circles show initials
/// under 64 dp and the name from 64 dp (D131 Q1 A, shared
/// [MediaPlaceholder] size rule); the rest keep the name as plain text
/// on the neutral fill (D102.3).
class SearchThumb extends ConsumerWidget {
  const SearchThumb({
    super.key,
    required this.item,
    this.size = searchThumbSize,
  });

  final BrowseItem item;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final String? url = isDefaultStudioImage(item.imageUrl)
        ? null
        : item.imageUrl;
    final ImageProvider<Object>? picture = url == null || url.isEmpty
        ? null
        : images?.provider(url);
    if (item.kind == BrowseKind.performer) {
      final Widget name = MediaPlaceholder(
        label: item.title,
        breathing: false,
        circle: true,
      );
      if (picture == null) {
        return SizedBox.square(
          dimension: size,
          child: ClipOval(child: name),
        );
      }
      final ImageProvider<Object> loaded = picture;
      return SizedBox.square(
        dimension: size,
        child: ClipOval(
          child: MediaImage(
            // Like a card avatar (step 2, D150.1): the name/initials while
            // the picture loads, the breathing loading fill once it failed.
            builder: (BuildContext c, MediaDecodeSize decode) => StashPicture(
              image: decode.apply(loaded),
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              frameBuilder: (
                BuildContext c,
                Widget img,
                int? frame,
                bool sync,
              ) => sync || frame != null ? img : name,
              failure: (BuildContext c) => const MediaPlaceholder(),
            ),
          ),
        ),
      );
    }
    final Widget image = url == null || url.isEmpty
        ? MediaPlaceholder(label: item.title, breathing: false)
        : MediaImage(
            image: images?.provider(url),
            placeholderSeed: '${item.kind.segment}-${item.id}',
            placeholderLabel: item.title,
          );
    final bool wide =
        item.kind == BrowseKind.scene || item.kind == BrowseKind.marker;
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            wide ? StashTokens.space1 : StashTokens.space2,
          ),
          child: SizedBox(
            width: size,
            height: wide ? size / StashTokens.aspectLandscape : size,
            child: image,
          ),
        ),
      ),
    );
  }
}

/// [name] with the letters matching [q] in bold.
Widget searchBoldMatch(
  BuildContext context,
  String name,
  String q, {
  TextStyle? style,
  int maxLines = 1,
}) {
  final TextStyle base =
      style ?? Theme.of(context).textTheme.bodyLarge ?? const TextStyle();
  final (String, String, String)? m = searchMatchSpan(name, q);
  return Text.rich(
    m == null
        ? TextSpan(text: name)
        : TextSpan(
            children: <InlineSpan>[
              TextSpan(text: m.$1),
              TextSpan(
                text: m.$2,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: m.$3),
            ],
          ),
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    style: base,
  );
}

/// Whether a suggestion for older text still matches [q]: its title has
/// every word of [q], or matches it by name rank. The last list stays on
/// screen while the new one is looked up; rows that no longer match drop
/// out at once (review r1 #2).
bool searchSuggestionStillMatches(String title, String q) {
  final String t = title.toLowerCase();
  final List<String> words = q
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((String w) => w.isNotEmpty)
      .toList(growable: false);
  return (words.isNotEmpty && words.every(t.contains)) ||
      searchNameRank(title, q) != null;
}

/// The suggestion list while typing.
class SearchSuggestions extends ConsumerWidget {
  const SearchSuggestions({
    super.key,
    required this.state,
    required this.onSearch,
    required this.onFill,
    required this.onOpen,
  });

  final GlobalSearchState state;

  /// Runs the full search for a text (the first row, a recent search).
  final ValueChanged<String> onSearch;

  /// Puts a text in the field.
  final ValueChanged<String> onFill;
  final ValueChanged<SearchSuggestion> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String q = state.text.trim();
    final String lower = q.toLowerCase();
    final List<String> history = <String>[
      for (final String h in ref.watch(searchHistoryProvider))
        if (h.toLowerCase().startsWith(lower) && h.toLowerCase() != lower) h,
    ].take(searchHistorySuggestions).toList();
    final List<SearchSuggestion> rows = <SearchSuggestion>[
      for (final SearchSuggestion s in state.suggestions)
        if (searchSuggestionStillMatches(s.title, q)) s,
    ];
    final List<RecentScene> recent = matchingRecentScenes(
      ref.watch(recentScenesProvider),
      q,
    );
    final DateTime now = DateTime.now();
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: StashTokens.roomyContentWidth,
        ),
        child: ListView(
          key: const ValueKey<String>('search-suggestions'),
          padding: const EdgeInsets.only(bottom: StashTokens.space5),
          children: <Widget>[
            SearchPlainRow(
              key: const ValueKey<String>('search-suggest-submit'),
              icon: Icons.search_rounded,
              label: Text(
                l.searchFor(q),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              semanticLabel: l.searchFor(q),
              onTap: () => onSearch(q),
            ),
            for (final String h in history)
              SearchPlainRow(
                key: ValueKey<String>('search-suggest-history-$h'),
                icon: Icons.history_rounded,
                label: searchBoldMatch(context, h, q),
                semanticLabel: h,
                onTap: () => onSearch(h),
                onFill: () => onFill(h),
                fillSemanticLabel: l.searchFillSemantic(h),
              ),
            for (final RecentScene r in recent)
              SearchSuggestionRow(
                key: ValueKey<String>('search-recent-scene-${r.id}'),
                suggestion: SearchSuggestion(
                  item: r.item,
                  query: searchQueryFor(BrowseKind.scene, ''),
                  index: 0,
                  total: 1,
                ),
                query: q,
                line: <String>[
                  BrowseStrings.kindOne(l, BrowseKind.scene),
                  searchOpenedWhen(l, r.openedAtMs, now),
                ].join(' · '),
                onTap: () => onOpen(
                  SearchSuggestion(
                    item: r.item,
                    query: searchQueryFor(BrowseKind.scene, ''),
                    index: 0,
                    total: 1,
                  ),
                ),
                onFill: () => onFill(r.title),
              ),
            // D172 Q4 C: a list with nothing to show gets its spinner only
            // after 0.3 s, and once shown it stays at least 0.5 s.
            SpinnerGate(
              key: const ValueKey<String>('search-suggestions-gate'),
              loading:
                  rows.isEmpty && recent.isEmpty && !state.suggestionsReady,
              spinner: Padding(
                key: ValueKey<String>('search-spin-$q'),
                padding: const EdgeInsets.all(StashTokens.space5),
                child: Center(
                  child: Semantics(
                    label: l.searchLoading,
                    child: const StashSpinner(),
                  ),
                ),
              ),
              builder: (BuildContext context) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (final SearchSuggestion s in rows)
                    SearchSuggestionRow(
                      key: ValueKey<String>(
                        'search-suggestion-${s.kind.segment}-${s.id}',
                      ),
                      suggestion: s,
                      query: q,
                      onTap: () => onOpen(s),
                      onFill: () => onFill(s.title),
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

/// A 48 dp row with a leading icon (search, history) and an optional ↖.
class SearchPlainRow extends StatelessWidget {
  const SearchPlainRow({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    this.onFill,
    this.fillSemanticLabel,
    this.trailing,
  });

  final IconData icon;
  final Widget label;
  final String semanticLabel;
  final VoidCallback onTap;
  final VoidCallback? onFill;
  final String? fillSemanticLabel;

  /// In place of the ↖ (a recent search's ✕).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return _RowFrame(
      onTap: onTap,
      semanticLabel: semanticLabel,
      minHeight: StashTokens.minTouchTarget,
      leading: SizedBox(
        width: searchThumbSize,
        child: Icon(icon, size: StashTokens.iconSm, color: p.textMuted),
      ),
      body: label,
      trailing:
          trailing ??
          (onFill == null
              ? const SizedBox(width: StashTokens.gutterCompact)
              : _FillArrow(onFill: onFill!, semanticLabel: fillSemanticLabel!)),
    );
  }
}

/// A rich suggestion row: picture, bold match, kind under the name, ↖.
class SearchSuggestionRow extends StatelessWidget {
  const SearchSuggestionRow({
    super.key,
    required this.suggestion,
    required this.query,
    required this.onTap,
    this.onFill,
    this.line,
    this.trailing,
    this.semanticLabel,
  }) : assert(onFill != null || trailing != null);

  final SearchSuggestion suggestion;
  final String query;
  final VoidCallback onTap;

  /// The ↖ arrow (the name goes into the field); null when [trailing]
  /// takes its place.
  final VoidCallback? onFill;

  /// The line under the name, when it is not the kind line (a recently
  /// opened scene: "Scene · opened yesterday").
  final String? line;

  /// In place of the ↖ (the Reels Filter window's tick on a picked name,
  /// D253).
  final Widget? trailing;

  /// What the screen reader says, when it is not the name and the line.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final BrowseItem item = suggestion.item;
    final String line = this.line ?? searchKindLine(l, item);
    return _RowFrame(
      onTap: onTap,
      semanticLabel: semanticLabel ?? '${item.title}, $line',
      minHeight: searchSuggestionRowHeight,
      leading: SearchThumb(item: item),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          searchBoldMatch(context, item.title, query),
          Text(
            line,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (t.bodySmall ?? const TextStyle()).copyWith(
              color: p.textMuted,
            ),
          ),
        ],
      ),
      trailing:
          trailing ??
          _FillArrow(
            key: ValueKey<String>(
              'search-fill-${item.kind.segment}-${item.id}',
            ),
            onFill: onFill!,
            semanticLabel: l.searchFillSemantic(item.title),
          ),
    );
  }
}

class _RowFrame extends StatelessWidget {
  const _RowFrame({
    required this.onTap,
    required this.semanticLabel,
    required this.minHeight,
    required this.leading,
    required this.body,
    required this.trailing,
  });

  final VoidCallback onTap;
  final String semanticLabel;
  final double minHeight;
  final Widget leading;
  final Widget body;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      Expanded(
        child: StashPressable(
          onTap: onTap,
          semanticLabel: semanticLabel,
          pressScale: StashTokens.pressScaleRow,
          borderRadius: BorderRadius.zero,
          excludeSemantics: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                StashTokens.gutterCompact,
                StashTokens.space1,
                0,
                StashTokens.space1,
              ),
              child: Row(
                children: <Widget>[
                  leading,
                  const SizedBox(width: StashTokens.space3),
                  Expanded(child: body),
                ],
              ),
            ),
          ),
        ),
      ),
      trailing,
    ],
  );
}

class _FillArrow extends StatelessWidget {
  const _FillArrow({
    super.key,
    required this.onFill,
    required this.semanticLabel,
  });

  final VoidCallback onFill;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => StashIconButton(
    icon: Icons.north_west_rounded,
    semanticLabel: semanticLabel,
    variant: StashIconButtonVariant.muted,
    onPressed: onFill,
  );
}
