import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_strings.dart';

/// One tile of a Home shelf (`mockups/home-galleries/`): the cover in a
/// fixed frame ([aspect]), rounded [radius], with the image count on it
/// (galleries), then the title (2 lines) with "⋮" beside it and one
/// muted line under it. No card box and no like button (D45.1).
///
/// Used by the "Photo sets" shelf (2:3, the cover fills the frame, D45.2)
/// and by the web-UI "recently added" gallery and image rows (1b, 4:3,
/// D51.3: the whole cover is shown, and where it does not fill the frame
/// the empty area is the surface colour, D51.4).
///
/// The tile is [width] wide; its height is [height] at the current text
/// scale, so slots never overflow at 200% text. Every control is at least
/// 48 dp.
class HomeShelfTile extends StatelessWidget {
  const HomeShelfTile({
    super.key,
    required this.title,
    required this.width,
    required this.aspect,
    required this.image,
    required this.placeholderSeed,
    required this.onOpen,
    required this.onMenu,
    required this.menuKey,
    this.bestFit = false,
    this.line,
    this.person,
    this.onPersonTap,
    this.personSemanticLabel,
    this.imageCount,
    this.onDetails,
    this.semanticValue,
    this.semanticHint,
  });

  final String title;
  final double width;

  /// Frame shape (width / height).
  final double aspect;
  final ImageProvider<Object>? image;
  final String placeholderSeed;

  /// Whole cover, fitted in the frame (D28.5 best fit) instead of filling
  /// it.
  final bool bestFit;

  /// The muted line under the title (first performer · date). With [person]
  /// set it is only the text after the name (the date); without it, the
  /// whole line.
  final String? line;

  /// The first performer of the item (D84.1 option B): their picture at
  /// [personAvatarSize] leads the line, followed by their name; when
  /// [onPersonTap] is set, the picture and the name open their page while
  /// the rest of the tile keeps its own tap. Null hides the picture.
  final CardPerson? person;
  final VoidCallback? onPersonTap;
  final String? personSemanticLabel;

  /// Size of [person]'s round picture in the line (D84.1 option B: 20 dp,
  /// the 36 dp card avatar shrunk to fit the cover's line).
  static const double personAvatarSize = 20;

  /// Key of the tappable picture+name of a tile showing performer [name].
  static Key personTapKey(String name) =>
      ValueKey<String>('home-shelf-person-$name');

  /// Image count shown on the cover (galleries); null shows none.
  final int? imageCount;

  final VoidCallback onOpen;

  /// Long-press: the item's page.
  final VoidCallback? onDetails;
  final VoidCallback onMenu;
  final Key menuKey;
  final String? semanticValue;
  final String? semanticHint;

  /// Frame corners (prototype `.cv` 10 px).
  static const double radius = StashTokens.radiusMd;

  /// Space between the cover and its title.
  static const double textGap = 7;

  static TextStyle titleStyle(BuildContext context) =>
      (Theme.of(context).textTheme.bodyMedium ?? const TextStyle()).copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.3,
      );

  static TextStyle lineStyle(BuildContext context) =>
      (Theme.of(context).textTheme.bodySmall ?? const TextStyle()).copyWith(
        fontSize: 12,
        color: StashPalette.of(context).textMuted,
      );

  static double _lines(BuildContext context, TextStyle style, int lines) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: List<String>.filled(lines, 'Ag').join('\n'),
        style: style,
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: lines,
    )..layout();
    final double h = tp.height.ceilToDouble();
    tp.dispose();
    return h;
  }

  /// Height of a tile [width] wide with an [aspect] frame (frame, title,
  /// line) at the current text scale. With [person] the line reserves room
  /// for [personAvatarSize]'s picture, so the slot never overflows.
  static double height(
    BuildContext context,
    double width,
    double aspect, {
    bool person = false,
  }) {
    final double lineHeight = _lines(context, lineStyle(context), 1);
    final double line = person
        ? math.max(lineHeight, personAvatarSize)
        : lineHeight;
    final double text = _lines(context, titleStyle(context), 2) + line;
    return width / aspect +
        textGap +
        (text > StashTokens.minTouchTarget ? text : StashTokens.minTouchTarget);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    const BorderRadius corners = BorderRadius.all(Radius.circular(radius));
    final List<Shadow> shadow = <Shadow>[
      Shadow(color: p.mediaShadow, blurRadius: 3),
    ];
    final double coverH = width / aspect;
    final int? count = imageCount;
    // The picture's element: what the tile opens grows out of it (D71.5).
    BuildContext? frame;
    return SizedBox(
      width: width,
      child: Stack(
        children: <Widget>[
          StashPressable(
            onTap: () {
              final BuildContext? f = frame;
              if (f != null) TappedThumbnail.record(f, image: image);
              onOpen();
            },
            onLongPress: onDetails,
            semanticLabel: title,
            semanticValue: semanticValue,
            semanticHint: semanticHint,
            pressScale: StashTokens.pressScaleCard,
            borderRadius: corners,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SizedBox(
                  key: const ValueKey<String>('home-shelf-tile-frame'),
                  width: width,
                  height: coverH,
                  child: Builder(
                    builder: (BuildContext context) {
                      frame = context;
                      // The cover is part of the tile's own semantics; its
                      // overlays are not separate controls.
                      return ExcludeSemantics(
                        child: ClipRRect(
                          borderRadius: corners,
                          child: Stack(
                            fit: StackFit.expand,
                            children: <Widget>[
                              MediaImage(
                                image: image,
                                placeholderSeed: placeholderSeed,
                                bestFit: bestFit,
                              ),
                              if (count != null && count > 0)
                                PositionedDirectional(
                                  top: StashTokens.space2,
                                  start: StashTokens.mediaOverlayInset,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        Icons.photo_library_outlined,
                                        size: StashTokens.iconXs,
                                        color: p.textPrimary,
                                        shadows: shadow,
                                      ),
                                      const SizedBox(width: StashTokens.space1),
                                      Text(
                                        BrowseStrings.number(l, count),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: p.textPrimary,
                                          shadows: shadow,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: textGap),
                ExcludeSemantics(
                  child: Padding(
                    // Room for the "⋮" beside the title.
                    padding: const EdgeInsetsDirectional.only(
                      end: StashTokens.minTouchTarget - StashTokens.space2,
                    ),
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle(context).copyWith(color: p.textPrimary),
                    ),
                  ),
                ),
                if (person != null)
                  _PersonLine(
                    person: person!,
                    text: line,
                    onTap: onPersonTap,
                    semanticLabel: personSemanticLabel,
                    style: lineStyle(context),
                    nameStyle: lineStyle(
                      context,
                    ).copyWith(color: p.textPrimary, fontWeight: FontWeight.w500),
                  )
                else if (line != null && line!.isNotEmpty)
                  ExcludeSemantics(
                    child: Text(
                      line!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: lineStyle(context),
                    ),
                  ),
              ],
            ),
          ),
          PositionedDirectional(
            top: coverH + textGap - StashTokens.space3,
            end: 0,
            child: StashIconButton(
              key: menuKey,
              icon: Icons.more_vert_rounded,
              semanticLabel: l.sceneCardMenu(title),
              variant: StashIconButtonVariant.muted,
              small: true,
              onPressed: onMenu,
            ),
          ),
        ],
      ),
    );
  }
}

/// The line under a shelf tile's title with the first performer's picture
/// (D84.1 option B): a [HomeShelfTile.personAvatarSize] round bubble, their
/// name (which shrinks with an ellipsis), then the muted trailing text. The
/// picture and the name form one link that opens the performer's page; the
/// rest of the tile keeps its own tap.
class _PersonLine extends StatelessWidget {
  const _PersonLine({
    required this.person,
    required this.text,
    required this.onTap,
    required this.semanticLabel,
    required this.style,
    required this.nameStyle,
  });

  final CardPerson person;
  final String? text;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final TextStyle style;
  final TextStyle nameStyle;

  static const double gap = 6;

  @override
  Widget build(BuildContext context) {
    final bool hasText = text != null && text!.isNotEmpty;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        // The date keeps the rest of the line only up to what the picture,
        // the name and the gaps leave; past that it ellipsizes, so the line
        // never overflows at any text scale (D84.1).
        final double dateMax = math.max(
          0.0,
          c.maxWidth - HomeShelfTile.personAvatarSize - gap * 2,
        );
        return Row(
          children: <Widget>[
            Flexible(
              child: StashPressable(
                key: HomeShelfTile.personTapKey(person.name),
                onTap: onTap,
                semanticLabel: semanticLabel,
                // A link, not a button: the line's control is small and must
                // not be held to the 48 dp button target (the tile covers it).
                isLink: true,
                excludeSemantics: true,
                minTarget: Size.zero,
                pressScale: StashTokens.pressScale,
                borderRadius: const BorderRadius.all(
                  Radius.circular(HomeShelfTile.personAvatarSize / 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox.square(
                      dimension: HomeShelfTile.personAvatarSize,
                      child: FittedBox(
                        fit: BoxFit.cover,
                        child: CardAvatar(person: person),
                      ),
                    ),
                    const SizedBox(width: gap),
                    Flexible(
                      child: Text(
                        person.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: nameStyle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (hasText) ...<Widget>[
              const SizedBox(width: gap),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: dateMax),
                child: Text(
                  '· ${text!}',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
