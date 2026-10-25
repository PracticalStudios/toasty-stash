import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/domain/filter_entity.dart';
import '../../browse/domain/sort.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/server_support.dart';
import '../../browse/state/sort_memory.dart';
import '../../browse/ui/browse_sheet.dart';
import '../../browse/ui/browse_strings.dart';
import '../data/image_source.dart';

/// The image sort keys the connected server accepts, in label order. Shared
/// by the viewer's sort sheet and the gallery grid's sort bubble (D72.4),
/// so both list exactly the same sorts.
List<SortOptionDef> imageSortOptions(BuildContext context, AppLocalizations l) {
  final ServerBrowseSupport support = ProviderScope.containerOf(context)
      .read(serverBrowseSupportProvider);
  return SortCatalog.forEntity(FilterEntity.image)
      .where(
        (SortOptionDef o) =>
            o.verified && support.acceptsSort(FilterEntity.image, o.key),
      )
      .toList()
    ..sort(
      (SortOptionDef a, SortOptionDef b) =>
          BrowseStrings.sortLabel(
            l,
            BrowseKind.image,
            a.key,
          ).toLowerCase().compareTo(
            BrowseStrings.sortLabel(l, BrowseKind.image, b.key).toLowerCase(),
          ),
    );
}

/// Sort sheet of the viewer and the gallery grid (fork `SortByButton`):
/// direction plus the image sort keys. Returns the chosen sort, or null.
/// A chosen sort applies to this visit; with [galleryDefault] (a gallery's
/// images) the header offers "Use as default", which makes [current] the
/// order every gallery starts in (D49) and turns into a check once it is.
Future<SortSpec?> showImageSortSheet(
  BuildContext context,
  SortSpec current, {
  bool galleryDefault = false,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<SortSpec>(
    context,
    title: l.imageSortTitle,
    trailing: galleryDefault ? GalleryDefaultSortAction(current) : null,
    body: (BuildContext context) {
      final List<SortOptionDef> options = imageSortOptions(context, l);
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            BrowseSectionLabel(l.browseSortDirection),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
              ),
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
                  selected: current.direction,
                  onChanged: (SortDirection d) => Navigator.of(context).pop(
                    SortSpec(current.key, d, randomSeed: current.randomSeed),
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
                selected: current.key == o.key,
                onTap: () =>
                    Navigator.of(context)
                        .pop(SortSpec(o.key, o.defaultDirection)),
              ),
            const SizedBox(height: StashTokens.space4),
          ],
        ),
      );
    },
  );
}

/// "Use as default" in the header of a gallery's sort sheet (D49): a text
/// button while [current] is not the gallery default, a check with
/// "Default" once it is. The sheet stays open.
class GalleryDefaultSortAction extends ConsumerWidget {
  const GalleryDefaultSortAction(this.current, {super.key});

  final SortSpec current;

  static const Key useKey = ValueKey<String>('image-sort-use-default');
  static const Key isDefaultKey = ValueKey<String>('image-sort-is-default');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SortMemoryState memory = ref.watch(sortMemoryProvider);
    if (!memory.loaded) return const SizedBox.shrink();
    if (memory.isGalleryDefault(current)) {
      final Color c = StashPalette.of(context).textMuted;
      return Semantics(
        key: isDefaultKey,
        label: l.gallerySortIsDefaultSemantics,
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: StashTokens.space3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.check_rounded, size: 18, color: c),
              const SizedBox(width: StashTokens.space1),
              Text(
                l.gallerySortIsDefault,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: c),
              ),
            ],
          ),
        ),
      );
    }
    return TextButton(
      key: useKey,
      onPressed: () => ref
          .read(sortMemoryProvider.notifier)
          .setGalleryImagesDefault(current),
      child: Text(l.gallerySortUseAsDefault),
    );
  }
}

/// O-counter long-press menu (fork: increment / decrement / reset).
Future<OCountChange?> showImageOMenu(BuildContext context) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<OCountChange>(
    context,
    title: l.imageOMenuTitle,
    body: (BuildContext context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final (OCountChange c, String label, IconData icon)
            in <(OCountChange, String, IconData)>[
              (OCountChange.increment, l.imageOIncrement, Icons.add_rounded),
              (OCountChange.decrement, l.imageODecrement, Icons.remove_rounded),
              (OCountChange.reset, l.imageOReset, Icons.restart_alt_rounded),
            ])
          BrowseOptionRow(
            key: ValueKey<String>('image-o-${c.name}'),
            label: label,
            icon: icon,
            selected: false,
            onTap: () => Navigator.of(context).pop(c),
          ),
        const SizedBox(height: StashTokens.space4),
      ],
    ),
  );
}

/// Items of the viewer's More sheet (D160 Q1 A, "minimal More"): Rotate
/// (left or right, a step), Reset view only while the photo is zoomed or
/// rotated, Color filters (D225; second line says On while one applies),
/// Slideshow delay (opens the glass menu's delay row), Edit
/// (performers, tags and the other fields inside) and, set apart, Delete.
/// Zoom has no rows: pinch, double tap and the keys zoom.
enum ImageMoreChoice {
  rotate,
  resetView,
  filters,
  slideshowDelay,
  edit,
  delete,
}

/// A row of the viewer's sheets: icon, label, an optional second line,
/// 48 dp tall; [danger] draws it in the danger color under a hairline
/// that sets it apart.
class ImageSheetRow extends StatelessWidget {
  const ImageSheetRow({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.sub,
    this.danger = false,
    this.selected,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final String? sub;
  final bool danger;

  /// Non-null: the row is a toggle and this is its state.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme tt = Theme.of(context).textTheme;
    final Color? ink = danger ? p.dangerInk : null;
    final Widget row = StashPressable(
      onTap: onTap,
      semanticLabel: sub == null ? label : '$label, $sub',
      excludeSemantics: true,
      selected: selected,
      toggled: selected,
      pressScale: StashTokens.pressScaleRow,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: StashTokens.minTouchTarget,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space4,
            vertical: StashTokens.space2,
          ),
          child: Row(
            children: <Widget>[
              Icon(icon, size: StashTokens.iconSm, color: ink ?? p.textMuted),
              const SizedBox(width: StashTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(label, style: tt.bodyLarge?.copyWith(color: ink)),
                    if (sub != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          sub!,
                          style: tt.bodySmall?.copyWith(color: p.textMuted),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!danger) return row;
    return Padding(
      padding: const EdgeInsets.only(top: StashTokens.space2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: p.outlineVariant)),
        ),
        child: row,
      ),
    );
  }
}

/// The More sheet. [viewChanged]: the photo is zoomed or rotated (Reset
/// view shows); [delaySeconds]: the slideshow delay its row shows.
Future<ImageMoreChoice?> showImageMoreSheet(
  BuildContext context, {
  required bool writesEnabled,
  bool stillImage = true,
  bool viewChanged = false,
  bool filtersOn = false,
  int delaySeconds = 5,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<ImageMoreChoice>(
    context,
    title: l.imageMore,
    body: (BuildContext context) {
      void pick(ImageMoreChoice c) => Navigator.of(context).pop(c);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (stillImage) ...<Widget>[
            ImageSheetRow(
              key: const ValueKey<String>('image-more-rotate'),
              label: l.imageActionRotate,
              sub: l.imageMoreRotateSub,
              icon: Icons.rotate_right_rounded,
              onTap: () => pick(ImageMoreChoice.rotate),
            ),
            if (viewChanged)
              ImageSheetRow(
                key: const ValueKey<String>('image-reset-view'),
                label: l.imageResetView,
                icon: Icons.undo_rounded,
                onTap: () => pick(ImageMoreChoice.resetView),
              ),
            ImageSheetRow(
              key: const ValueKey<String>('image-more-filters'),
              label: l.imageActionFilters,
              sub: filtersOn
                  ? '${l.imageFilters} · ${l.playerOn}'
                  : l.imageFilters,
              icon: Icons.tune_rounded,
              selected: filtersOn,
              onTap: () => pick(ImageMoreChoice.filters),
            ),
          ],
          ImageSheetRow(
            key: const ValueKey<String>('image-more-slideshow-delay'),
            label: l.imageSlideshowDelay,
            sub: l.imageDelaySeconds(delaySeconds),
            icon: Icons.timer_outlined,
            onTap: writesEnabled
                ? () => pick(ImageMoreChoice.slideshowDelay)
                : null,
          ),
          ImageSheetRow(
            key: const ValueKey<String>('image-more-edit'),
            label: l.editMenuEdit,
            sub: l.imageMoreEditSub,
            icon: Icons.edit_outlined,
            onTap: () => pick(ImageMoreChoice.edit),
          ),
          ImageSheetRow(
            key: const ValueKey<String>('image-more-delete'),
            label: l.editMenuDelete,
            icon: Icons.delete_outline_rounded,
            danger: true,
            onTap: writesEnabled ? () => pick(ImageMoreChoice.delete) : null,
          ),
          const SizedBox(height: StashTokens.space4),
        ],
      );
    },
  );
}

/// More → Rotate (D160 Q1 A): left, right, and Reset view while the
/// photo is zoomed or rotated ([viewChanged]).
enum ImageRotateChoice { left, right, reset }

Future<ImageRotateChoice?> showImageRotateSheet(
  BuildContext context, {
  bool viewChanged = false,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<ImageRotateChoice>(
    context,
    title: l.imageActionRotate,
    body: (BuildContext context) {
      void pick(ImageRotateChoice c) => Navigator.of(context).pop(c);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ImageSheetRow(
            key: const ValueKey<String>('image-rotate-left'),
            label: l.imageRotateLeft,
            icon: Icons.rotate_left_rounded,
            onTap: () => pick(ImageRotateChoice.left),
          ),
          ImageSheetRow(
            key: const ValueKey<String>('image-rotate-right-row'),
            label: l.imageRotateRight,
            icon: Icons.rotate_right_rounded,
            onTap: () => pick(ImageRotateChoice.right),
          ),
          if (viewChanged)
            ImageSheetRow(
              key: const ValueKey<String>('image-rotate-reset'),
              label: l.imageResetView,
              icon: Icons.undo_rounded,
              onTap: () => pick(ImageRotateChoice.reset),
            ),
          const SizedBox(height: StashTokens.space4),
        ],
      );
    },
  );
}

/// More → Edit (D160 Q1 A): performers and tags (add or remove, one save
/// each with Undo) and every other field in the editor.
enum ImageEditChoice { performers, tags, metadata }

Future<ImageEditChoice?> showImageEditSheet(
  BuildContext context, {
  required bool writesEnabled,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<ImageEditChoice>(
    context,
    title: l.editMenuEdit,
    body: (BuildContext context) {
      void pick(ImageEditChoice c) => Navigator.of(context).pop(c);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ImageSheetRow(
            key: const ValueKey<String>('image-edit-performers'),
            label: l.sceneSectionPerformers,
            sub: l.imageEditAddRemove,
            icon: Icons.person_add_alt_outlined,
            onTap: writesEnabled
                ? () => pick(ImageEditChoice.performers)
                : null,
          ),
          ImageSheetRow(
            key: const ValueKey<String>('image-edit-tags'),
            label: l.sceneSectionTags,
            sub: l.imageEditAddRemove,
            icon: Icons.sell_outlined,
            onTap: writesEnabled ? () => pick(ImageEditChoice.tags) : null,
          ),
          ImageSheetRow(
            key: const ValueKey<String>('image-edit-metadata'),
            label: l.imageEditMetadata,
            icon: Icons.edit_outlined,
            onTap: () => pick(ImageEditChoice.metadata),
          ),
          const SizedBox(height: StashTokens.space4),
        ],
      );
    },
  );
}

/// Long press on a tag or performer chip (fork: "Go to" / "Remove").
enum ImageChipChoice { open, remove }

Future<ImageChipChoice?> showImageChipMenu(BuildContext context, String name) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<ImageChipChoice>(
    context,
    title: name,
    body: (BuildContext context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BrowseOptionRow(
          key: const ValueKey<String>('image-chip-open'),
          label: l.imageOpenItem,
          icon: Icons.open_in_new_rounded,
          selected: false,
          onTap: () => Navigator.of(context).pop(ImageChipChoice.open),
        ),
        BrowseOptionRow(
          key: const ValueKey<String>('image-chip-remove'),
          label: l.imageRemove,
          icon: Icons.remove_circle_outline_rounded,
          selected: false,
          onTap: () => Navigator.of(context).pop(ImageChipChoice.remove),
        ),
        const SizedBox(height: StashTokens.space4),
      ],
    ),
  );
}

/// Full description (fork: tap on the 3-line description).
Future<void> showImageDetailsSheet(BuildContext context, String text) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.sceneSectionAbout,
    tall: true,
    body: (BuildContext context) => SingleChildScrollView(
      padding: const EdgeInsets.all(StashTokens.space4),
      child: SelectableText(
        text,
        key: const ValueKey<String>('image-details-full'),
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ),
  );
}
