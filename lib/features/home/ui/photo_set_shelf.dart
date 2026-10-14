import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart'
    show PerformerRef;
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import 'item_open.dart';
import 'shelf_tile.dart';

/// The "Photo sets" shelf of Home For you (D45.2, `mockups/home-galleries/`
/// variant B): an untitled (D52.4, D58.4) sideways row of tall 2:3 gallery
/// covers, like YouTube's Shorts shelf. Covers fill their frame (no blurred
/// sides: the approved exception to D28.5 for this shelf only), with the
/// image count on the cover, the title (2 lines) and "⋮" under it, then the
/// first performer and the date. No like button on Home (D45.1).
///
/// It carries no title and no "See all" (D58.4): a user who wants more just
/// keeps scrolling For you, which loads endlessly.
///
/// A tap opens the gallery's images in the viewer at image 1 (O-F24);
/// long-press and "⋮" → Details open its page. Screen readers hear one
/// list named "Photo sets"; every control is at least 48 dp.
/// Built lazily (`ListView.builder`): only the covers on screen exist.
class PhotoSetShelf extends ConsumerWidget {
  const PhotoSetShelf({
    super.key,
    required this.items,
    required this.gutter,
    required this.onOpen,
    required this.onDetails,
    required this.onMenu,
    this.coverKey,
  });

  /// The sets in the engine's order; null for a position whose card was
  /// dropped from memory (B2-4), shown as a still placeholder cover.
  final List<BrowseItem?> items;

  final double gutter;
  final ValueChanged<BrowseItem> onOpen;
  final ValueChanged<BrowseItem> onDetails;
  final ValueChanged<BrowseItem> onMenu;

  /// Key of a cover's tile.
  final Key Function(BrowseItem item)? coverKey;

  /// Cover width on phones and on tablets (prototype `.pt` 148 / 166 px).
  static const double coverWidthPhone = 148;
  static const double coverWidthTablet = 166;

  /// Space between covers (prototype `.hs` gap 10 / 12 px).
  static const double coverGapPhone = 10;
  static const double coverGapTablet = 12;

  /// Cover shape: 2:3 portrait, the shape most photos are taken in.
  static const double coverAspect = 2 / 3;
  static const double coverRadius = HomeShelfTile.radius;

  /// Space between the cover and its title.
  static const double textGap = HomeShelfTile.textGap;

  static const Key listKey = ValueKey<String>('home-photo-sets');
  static const Key menuKey = ValueKey<String>('home-cover-menu');

  static bool _tablet(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide >= WindowBreakpoints.medium;

  /// Width of one cover at the window of [context].
  static double coverWidth(BuildContext context) =>
      _tablet(context) ? coverWidthTablet : coverWidthPhone;

  static TextStyle titleStyle(BuildContext context) =>
      HomeShelfTile.titleStyle(context);

  static TextStyle lineStyle(BuildContext context) =>
      HomeShelfTile.lineStyle(context);

  /// Height of one cover tile (cover, title, line) at the current text
  /// scale, so tiles never overflow at 200% text.
  static double tileHeight(BuildContext context) => HomeShelfTile.height(
    context,
    coverWidth(context),
    coverAspect,
    person: true,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool tablet = _tablet(context);
    final double w = coverWidth(context);
    final double gap = tablet ? coverGapTablet : coverGapPhone;
    // D58.4: no title and no "See all" on the shelf; the list's Semantic
    // label (its TalkBack name) still says "Photo sets".
    final String title = l.homePhotoSetsTitle;
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.list,
      label: title,
      child: Padding(
        padding: const EdgeInsets.only(
          top: StashTokens.space1,
          bottom: StashTokens.gridRowGap + StashTokens.space2,
        ),
        child: SizedBox(
          height: tileHeight(context),
          child: ListView.separated(
            key: listKey,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            itemCount: items.length,
            separatorBuilder: (_, _) => SizedBox(width: gap),
            itemBuilder: (BuildContext c, int i) {
              final BrowseItem? item = items[i];
              if (item == null) {
                return SizedBox(
                  width: w,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(coverRadius),
                      ),
                      child: SizedBox(
                        width: w,
                        height: w / coverAspect,
                        child: const MediaPlaceholder(breathing: false),
                      ),
                    ),
                  ),
                );
              }
              // D84.1 option B: the first performer's picture and name lead
              // the line and open their page; the rest opens the gallery.
              final PerformerRef? who = item.performers.isEmpty
                  ? null
                  : item.performers.first;
              return HomeShelfTile(
                key: coverKey?.call(item),
                title: item.title,
                width: w,
                aspect: coverAspect,
                image: images?.provider(item.imageUrl),
                placeholderSeed: 'gallery-${item.id}',
                imageCount: item.imageCount,
                person: who == null
                    ? null
                    : CardPerson(
                        name: who.name,
                        image: images?.provider(
                          who.imageUrl,
                          priority: ImageFetchPriority.background,
                        ),
                      ),
                onPersonTap: who == null
                    ? null
                    : () => openPerformer(
                        ref,
                        who.id,
                        who.name,
                        fromCard: BrowseKind.gallery,
                      ),
                personSemanticLabel: who == null
                    ? null
                    : l.openPerformerSemantic(who.name),
                line: _monthDay(item.date),
                semanticValue: l.browseImagesCount(item.imageCount),
                semanticHint: l.galleryCardOpenHint,
                menuKey: menuKey,
                onOpen: () => onOpen(item),
                onDetails: () => onDetails(item),
                onMenu: () => onMenu(item),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A full `YYYY-MM-DD` date as `MM-DD` (D84.1 option B: the year gives way
/// to the performer's picture and name); a partial date stays as it is.
String? _monthDay(String? raw) =>
    raw != null && raw.length >= 10 ? raw.substring(5) : raw;
