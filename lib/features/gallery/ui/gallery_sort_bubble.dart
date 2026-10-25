/// Gallery grid sort as one bubble (D72.4, owner pick A): a pill at the
/// grid header's end showing the current order ("Newest ↓"). Tapping it
/// opens the size-capped anchored window under it with the Direction
/// toggle and the Sort by list; picking keeps the window open and updates
/// the bubble and the grid. Same sorts and persistence as the "Sort
/// images" window (D49); the image viewer's action-row Sort button is
/// unchanged.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/domain/sort.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_sheet.dart';
import '../../browse/ui/browse_strings.dart';
import '../../image/ui/image_sheets.dart';

/// Plain word of what [key]'s [ascending] direction means ("Newest",
/// "A–Z", "Largest"); the random sort reads "Random".
String gallerySortOrderLabel(
  AppLocalizations l,
  String key,
  bool ascending, {
  bool spoken = false,
}) => switch (key) {
  'date' ||
  'file_mod_time' ||
  'updated_at' => ascending ? l.gallerySortOldest : l.gallerySortNewest,
  'created_at' =>
    ascending ? l.gallerySortFirstAdded : l.gallerySortRecentlyAdded,
  'title' || 'path' || 'name' =>
    spoken
        ? (ascending ? l.gallerySortAzSpoken : l.gallerySortZaSpoken)
        : (ascending ? l.gallerySortAz : l.gallerySortZa),
  'filesize' ||
  'file_count' => ascending ? l.gallerySortSmallest : l.gallerySortLargest,
  'random' => l.gallerySortRandom,
  _ => ascending ? l.gallerySortLowest : l.gallerySortHighest,
};

/// Bubble text of [sort]: its plain-word order and a direction arrow
/// ("Newest ↓", "A–Z ↑"); the random sort has no arrow.
String gallerySortBubbleText(AppLocalizations l, SortSpec sort) {
  final bool ascending = sort.direction == SortDirection.asc;
  final String word = gallerySortOrderLabel(l, sort.key, ascending);
  return sort.key == 'random'
      ? word
      : '$word ${ascending ? '\u2191' : '\u2193'}';
}

/// Screen-reader label of the bubble, e.g. "Sort: Newest, descending".
String gallerySortBubbleSemantics(AppLocalizations l, SortSpec sort) {
  final bool ascending = sort.direction == SortDirection.asc;
  return l.gallerySortSemantics(
    gallerySortOrderLabel(l, sort.key, ascending, spoken: true),
    ascending ? l.gallerySortDirectionAsc : l.gallerySortDirectionDesc,
  );
}

/// The pill that opens the sort window. Its [label] and [semanticLabel]
/// are the current order (computed by the page, D31 fallback included).
class GallerySortBubble extends StatelessWidget {
  const GallerySortBubble({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    const BorderRadius radius = BorderRadius.all(Radius.circular(999));
    return StashPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      tooltip: semanticLabel,
      borderRadius: radius,
      child: Container(
        height: StashTokens.chipHeight,
        padding: const EdgeInsetsDirectional.fromSTEB(10, 0, 8, 0),
        decoration: BoxDecoration(
          color: p.raised,
          borderRadius: radius,
          border: Border.all(color: p.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.sort_rounded,
              size: StashTokens.iconXs,
              color: p.textMuted,
            ),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    (Theme.of(context).textTheme.labelMedium ??
                            const TextStyle())
                        .copyWith(
                          color: p.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              size: StashTokens.iconSm,
              color: p.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the gallery grid's sort window (D72.4) anchored under the bubble.
/// [onChanged] runs on every pick so the bubble and the grid follow; the
/// window stays open until a tap outside or back. "Use as default" (D49)
/// stays in the title row for a gallery's images.
Future<void> showGallerySortWindow(
  BuildContext context, {
  required SortSpec current,
  required bool galleryDefault,
  required ValueChanged<SortSpec> onChanged,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showStashWindow<void>(
    context,
    kind: StashWindowKind.menu,
    label: l.imageSortTitle,
    builder: (BuildContext window) => _GallerySortWindow(
      current: current,
      galleryDefault: galleryDefault,
      onChanged: onChanged,
    ),
  );
}

class _GallerySortWindow extends StatefulWidget {
  const _GallerySortWindow({
    required this.current,
    required this.galleryDefault,
    required this.onChanged,
  });

  final SortSpec current;
  final bool galleryDefault;
  final ValueChanged<SortSpec> onChanged;

  @override
  State<_GallerySortWindow> createState() => _GallerySortWindowState();
}

class _GallerySortWindowState extends State<_GallerySortWindow> {
  late SortSpec _current = widget.current;

  void _apply(SortSpec next) {
    if (next == _current) return;
    setState(() => _current = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final List<SortOptionDef> options = imageSortOptions(context, l);
    return StashWindowFrame(
      title: l.imageSortTitle,
      trailing: widget.galleryDefault
          ? GalleryDefaultSortAction(_current)
          : null,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          BrowseSectionLabel(l.browseSortDirection),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: StashSegmented<SortDirection>(
                segments: <StashSegment<SortDirection>>[
                  StashSegment<SortDirection>(
                    value: SortDirection.asc,
                    label: l.browseDirectionAsc,
                    icon: Icons.arrow_upward_rounded,
                  ),
                  StashSegment<SortDirection>(
                    value: SortDirection.desc,
                    label: l.browseDirectionDesc,
                    icon: Icons.arrow_downward_rounded,
                  ),
                ],
                selected: _current.direction,
                onChanged: (SortDirection d) => _apply(
                  SortSpec(_current.key, d, randomSeed: _current.randomSeed),
                ),
              ),
            ),
          ),
          BrowseSectionLabel(l.browseSortBy),
          for (final SortOptionDef o in options)
            BrowseOptionRow(
              key: ValueKey<String>('image-sort-${o.key}'),
              label: BrowseStrings.sortLabel(l, BrowseKind.image, o.key),
              icon: o.isRandom ? Icons.shuffle_rounded : null,
              selected: _current.key == o.key,
              onTap: () => _apply(SortSpec(o.key, o.defaultDirection)),
            ),
          const SizedBox(height: StashTokens.space4),
        ],
      ),
    );
  }
}
