import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../badges/badges.dart';
import '../buttons/like_button.dart';
import '../buttons/stash_icon_button.dart';
import '../foundation/motion.dart';
import '../foundation/pressable.dart';
import '../foundation/surface.dart';
import '../ribbon/metadata_ribbon.dart';
import 'card_avatar.dart';
import 'card_line.dart';
import 'media_card_metrics.dart';
import 'media_card_scrub.dart';
import 'media_image.dart';
import 'tapped_thumbnail.dart';

export 'card_avatar.dart';
export 'card_line.dart';
export 'media_card_metrics.dart' show MediaKind, MediaCardMetrics;
export 'media_card_skeleton.dart';

/// A media layer that retains the card's own image above loading output.
abstract interface class MediaPosterLayer {
  Widget withPoster(Widget poster);
}

/// The action a card's small performer circle does: open that performer's
/// page (D66.1, like YouTube's channel avatar). A screen showing cards
/// provides it so [StashMediaCard] can turn the circle into a button of
/// its own; [semanticLabel] names the performer the circle shows
/// (`Open <name>`). Without it the circle stays part of the card's tap
/// target.
class CardPerformerTap extends InheritedWidget {
  const CardPerformerTap({
    super.key,
    required this.onTap,
    required this.semanticLabel,
    required super.child,
  });

  /// Opens the circled performer's page; null leaves the circle inert.
  final VoidCallback? onTap;

  /// Screen-reader label of the circle button.
  final String? semanticLabel;

  static CardPerformerTap? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CardPerformerTap>();

  @override
  bool updateShouldNotify(CardPerformerTap old) =>
      old.onTap != onTap || old.semanticLabel != semanticLabel;
}

/// Media card for every browsable entity, YouTube style (D28.1, owner
/// mockup `mockups/youtube-style/c-performer-picture.html`).
///
/// * No card box: the thumbnail and the text under it sit on the page.
/// * Thumbnail: a fixed 16:9 frame for every kind (D28.5), rounded
///   [StashTokens.radiusThumb], the media best-fitted inside it
///   ([MediaImage.bestFit]; empty sides take the surface colour, D51.4);
///   the Stash web text on it (D18): studio name
///   or logo (top-end), interactive speed (bottom-start), resolution and
///   duration (bottom-end); progress and marker segments on its bottom
///   edge only when there are any (D26, [ribbon]). With [portrait]
///   (gallery cards, D83.10) the frame is a 2:3 cover the picture fills
///   with a cover crop.
/// * Under it: the first of [people]'s picture as a 36 dp circle (only
///   when there is a performer), the title (2 lines), and ONE line: up to
///   two performer names, "+N" for the rest, then [sortValue]. The names
///   shrink with an ellipsis; [sortValue] is never cut (it scales down
///   only when it alone is wider than the line). Without people the line
///   leads with [subtitle] instead.
/// * "⋮" ([onMenu]) at the end of the title row; [onLongPress] is the
///   card's long-press (owner finding O-F7).
/// * Thumbnail players (D54): with [scrub], press and hold the thumbnail
///   and slide to flip through the video's frames ([CardScrubRegion]; a
///   hold without sliding is still [onLongPress]); [mediaLayer] draws over
///   the image (a preview clip; a long press starts it and it keeps
///   playing, D84.7; the next tap on the card only stops it, through the
///   list's [CardHoldHost]).
/// * Never a rating (D20).
///
/// All text is caller-supplied. Images are passed in, never fetched.
///
/// States: default · pressed (0.97 + state layer) · hovered (specs fade)
/// · focused · selected (accent outline on the thumbnail + check mark in
/// selection mode) · linked (outline + thick glowing ribbon) · disabled
/// ([enabled] false) · image loading (breathing
/// placeholder, then fade) · image error (placeholder + glyph) · loading
/// (use [SkeletonMediaCard]).
///
/// Width comes from the parent. In a fixed-height slot (shelf, grid) the
/// block under the thumbnail fits the slot sized by [MediaCardMetrics];
/// without a height bound the card sizes to its content: a one-line
/// title takes one line and an empty line under it takes no room, so a
/// one-column list fits each card to its text (D130 Q2 B).
class StashMediaCard extends StatelessWidget {
  const StashMediaCard({
    super.key,
    required this.kind,
    required this.title,
    this.placeholderSeed,
    this.subtitle,
    this.people = const <CardPerson>[],
    this.sortValue,
    this.image,
    this.standIn,
    this.imageBuilder,
    this.onTap,
    this.onLongPress,
    this.onMenu,
    this.menuSemanticLabel,
    this.enabled = true,
    this.selected = false,
    this.selectionMode = false,
    this.linked = false,
    this.ribbon,
    this.studioLabel,
    this.onStudioTap,
    this.resolutionLabel,
    this.durationLabel,
    this.interactiveLabel,
    this.studioLogo,
    this.mediaBadge,
    this.favorite,
    this.onFavoriteChanged,
    this.favoriteSemanticLabel,
    this.semanticLabel,
    this.semanticHint,
    this.scrub,
    this.mediaLayer,
    this.edgeToEdge = false,
    this.textInset = 0,
    this.portrait = false,
    this.logoPlate = false,
  });

  final MediaKind kind;
  final String title;

  /// Identity of the item (entity id). Not drawn: the image placeholder is
  /// one solid color (O-F9).
  final String? placeholderSeed;

  /// Leads the line under the title when there are no [people] (a
  /// performer's scene count, a gallery's image count...).
  final String? subtitle;

  /// Performers of the item, in order.
  final List<CardPerson> people;

  /// The value the list is sorted by, already formatted ("2024-05-01",
  /// "12 plays", "Added 2026-09-12"); ends the line, never cut.
  final String? sortValue;

  final ImageProvider<Object>? image;

  /// See [MediaImage.standIn].
  final ImageProvider<Object>? standIn;
  final MediaImageBuilder? imageBuilder;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Opens the card's menu from the "⋮" button (shown with
  /// [menuSemanticLabel]).
  final VoidCallback? onMenu;
  final String? menuSemanticLabel;
  final bool enabled;
  final bool selected;

  /// Bulk-select mode: shows the check mark on every card.
  final bool selectionMode;

  /// Linked card (tablet `.mcard.linked`).
  final bool linked;

  /// Progress + markers; drawn on the thumbnail's bottom edge.
  final MetadataRibbon? ribbon;

  final String? studioLabel;

  /// D216: opens the studio when the studio name is tapped (the name is
  /// then its own button). Null: the name is not a tap target.
  final VoidCallback? onStudioTap;

  /// Shown exactly as given, e.g. "1080p" or "4K" (D130 Q1: lowercase p).
  final String? resolutionLabel;
  final String? durationLabel;
  final String? interactiveLabel;

  /// Studio logo shown top-end instead of [studioLabel] when present, as
  /// the Stash web UI does.
  final ImageProvider<Object>? studioLogo;

  /// Extra bottom-end badge on the media.
  final Widget? mediaBadge;

  /// Favorite state. With [onFavoriteChanged] a heart toggle sits at the
  /// end of the title row; without it a liked item shows a heart badge on
  /// the media.
  final bool? favorite;
  final ValueChanged<bool>? onFavoriteChanged;
  final String? favoriteSemanticLabel;

  /// Overrides the announced label (defaults to [title]).
  final String? semanticLabel;
  final String? semanticHint;

  /// Sprite scrub of the thumbnail (D54.1); null: none.
  final CardScrub? scrub;

  /// Drawn over the image, under the text (a muted preview clip, D54.2).
  final Widget? mediaLayer;

  /// The thumbnail spans the screen edge to edge (the player's Up next on
  /// phones, YouTube, D71.1): square corners, the text under it inset by
  /// [textInset] on both sides.
  final bool edgeToEdge;
  final double textInset;

  /// Portrait 2:3 cover instead of the 16:9 frame (D83.10, gallery cards):
  /// the picture fills the frame with a cover crop, and the block under it
  /// keeps its [MediaCardMetrics] shape.
  final bool portrait;

  /// A studio card (D114): the picture is a logo, shown whole and centred
  /// on a dark plate ([StashPalette.logoPlate]) instead of filling the
  /// frame. No picture: the name on the gray placeholder as everywhere.
  final bool logoPlate;

  double get _thumbAspect => MediaCardMetrics.aspectFor(portrait: portrait);

  BorderRadius get _radius => edgeToEdge
      ? BorderRadius.zero
      : const BorderRadius.all(Radius.circular(StashTokens.radiusThumb));

  bool get _hasToggle =>
      onFavoriteChanged != null && favoriteSemanticLabel != null;

  bool get _hasMenu => onMenu != null && menuSemanticLabel != null;

  /// Whether the block under the thumbnail holds a 48 dp button.
  bool get hasButton => _hasToggle || _hasMenu;

  /// The names part of the line: up to two names, and how many more.
  (String?, int) get _names {
    if (people.isEmpty) return (null, 0);
    final String shown = people
        .take(2)
        .map((CardPerson p) => p.name)
        .join(', ');
    return (shown, people.length > 2 ? people.length - 2 : 0);
  }

  /// Slot size for this card at [width] (for shelves and grids).
  Size slotSize(BuildContext context, double width) =>
      MediaCardMetrics.cardSize(
        context,
        width,
        hasMenu: hasButton,
        portrait: portrait,
      );

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = _radius;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        // The thumbnail's element, for the open that grows out of it
        // (D71.5, [TappedThumbnail]).
        BuildContext? thumbContext;
        final Widget thumb = AspectRatio(
          aspectRatio: _thumbAspect,
          child: Builder(
            builder: (BuildContext context) {
              thumbContext = context;
              return _Thumb(card: this, width: c.maxWidth);
            },
          ),
        );
        // D130 Q2 B: without a height bound (one-column lists) the block
        // fits its text; in a fixed slot it keeps the reserved line.
        final bool fit = !c.hasBoundedHeight;
        final Widget below = textInset > 0
            ? Padding(
                padding: EdgeInsets.symmetric(horizontal: textInset),
                child: _Below(card: this, fit: fit),
              )
            : _Below(card: this, fit: fit);

        final Widget body = c.hasBoundedHeight
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  thumb,
                  Expanded(
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: AlignmentDirectional.topStart,
                        minHeight: 0,
                        maxHeight: double.infinity,
                        child: below,
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[thumb, below],
              );

        final List<String> value = <String>[
          if (people.isNotEmpty)
            people.map((CardPerson p) => p.name).join(', ')
          else
            ?subtitle,
          ?sortValue,
          if (ribbon != null && !ribbon!.isEmpty) ribbon!.semanticLabel,
        ];

        final VoidCallback? tap = onTap;
        return StashPressable(
          onTap: enabled && tap != null
              ? () {
                  final BuildContext thumbAt = thumbContext!;
                  // D84.7: a tap on a card whose long-press preview plays
                  // only stops it; any other card's tap also stops it and
                  // then goes on as usual.
                  if (CardHoldHostScope.tapped(thumbAt)) return;
                  TappedThumbnail.record(thumbAt, image: image);
                  tap();
                }
              : null,
          onLongPress: enabled ? onLongPress : null,
          semanticLabel: semanticLabel ?? title,
          semanticValue: value.isEmpty ? null : value.join('\n'),
          semanticHint: semanticHint,
          selected: selectionMode || selected ? selected : null,
          pressScale: StashTokens.pressScaleCard,
          borderRadius: radius,
          minTarget: Size.zero,
          child: body,
        );
      },
    );
  }
}

class _Thumb extends StatefulWidget {
  const _Thumb({required this.card, required this.width});

  final StashMediaCard card;
  final double width;

  @override
  State<_Thumb> createState() => _ThumbState();
}

class _ThumbState extends State<_Thumb> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final StashMediaCard card = widget.card;
    final double width = widget.width;
    final StashPalette p = StashPalette.of(context);
    final TextTheme texts = Theme.of(context).textTheme;
    final List<Shadow> shadow = <Shadow>[
      Shadow(color: p.mediaShadow, blurRadius: StashTokens.mediaShadowBlur),
    ];
    // Stash web UI thumbnail text: plain text, `text-shadow: 0 0 3px #000`,
    // no box behind it, 1rem, letter-spacing -0.03rem.
    final TextStyle overlay = (texts.labelMedium ?? const TextStyle()).copyWith(
      color: p.mediaInk,
      fontSize: StashTokens.mediaOverlayFontSize,
      fontWeight: FontWeight.w400,
      letterSpacing: StashTokens.mediaOverlayLetterSpacing,
      shadows: shadow,
    );

    // D102.3: no picture — the placeholder is the name as plain text on
    // one neutral gray (MediaPlaceholder), for every kind.
    final bool onPlate =
        card.logoPlate && (card.image != null || card.imageBuilder != null);
    final Widget picture = MediaImage(
      image: card.image,
      standIn: card.standIn,
      builder: card.imageBuilder,
      placeholderSeed: card.placeholderSeed,
      placeholderLabel: card.title,
      // D83.10: a portrait gallery cover fills its 2:3 frame (cover
      // crop, D28.5 best fit otherwise). A logo (D114) is shown whole.
      bestFit: !card.portrait || onPlate,
    );
    final Widget media = onPlate
        ? StashSurface(
            color: p.logoPlate,
            child: ColoredBox(
              key: const ValueKey<String>('media-card-logo-plate'),
              color: p.logoPlate,
              child: Padding(
                padding: const EdgeInsets.all(StashTokens.space4),
                child: picture,
              ),
            ),
          )
        : picture;

    final bool showHeartBadge =
        card.favorite == true && card.onFavoriteChanged == null;
    final List<Widget> bottomEnd = <Widget>[
      if (card.resolutionLabel != null || card.durationLabel != null)
        Text.rich(
          TextSpan(
            children: <InlineSpan>[
              if (card.resolutionLabel != null)
                TextSpan(
                  text: card.resolutionLabel,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              if (card.resolutionLabel != null && card.durationLabel != null)
                const WidgetSpan(
                  child: SizedBox(width: StashTokens.mediaOverlayGap),
                ),
              if (card.durationLabel != null)
                TextSpan(text: card.durationLabel),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: overlay,
        ),
      ?card.mediaBadge,
    ];

    const double inset = StashTokens.mediaOverlayInset;
    const double ribbonLift = StashTokens.mediaOverlayBottom;
    final BorderRadius radius = card._radius;
    final bool outlined = card.selected || card.linked;

    // D216: the picture's overlays are excluded from semantics one by one
    // (below) so the studio name can be its own button.
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: DecoratedBox(
        key: const ValueKey<String>('media-card-thumb'),
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: outlined
              ? Border.all(color: p.action, width: StashTokens.focusRingWidth)
              : null,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: _scrubbable(
            card,
            Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,
              children: <Widget>[
                if (card.mediaLayer case final MediaPosterLayer layer)
                  ExcludeSemantics(child: layer.withPoster(media))
                else ...<Widget>[
                  ExcludeSemantics(child: media),
                  if (card.mediaLayer != null)
                    ExcludeSemantics(child: card.mediaLayer!),
                ],
                if (card.studioLogo != null && !card.selectionMode)
                  PositionedDirectional(
                    top: inset,
                    end: inset,
                    start: width * (1 - StashTokens.overlayMaxFraction),
                    child: ExcludeSemantics(
                      child: MediaStudioLogo(
                        image: card.studioLogo!,
                        maxWidth: width * StashTokens.overlayMaxFraction,
                      ),
                    ),
                  )
                else if (card.studioLabel != null && !card.selectionMode)
                  _studioName(card, overlay, width),
                ExcludeSemantics(
                  child: Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.hardEdge,
                    children: <Widget>[
                      if (showHeartBadge && !card.selectionMode)
                        PositionedDirectional(
                          top: StashTokens.space2,
                          end: StashTokens.space2,
                          child: const MediaBadge(
                            icon: Icons.favorite_rounded,
                            tone: MediaBadgeTone.like,
                          ),
                        ),
                      if (card.interactiveLabel != null)
                        PositionedDirectional(
                          start: inset,
                          bottom: ribbonLift,
                          end: width / 2,
                          child: Text(
                            card.interactiveLabel!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: overlay,
                          ),
                        ),
                      if (bottomEnd.isNotEmpty)
                        PositionedDirectional(
                          end: inset,
                          bottom: ribbonLift,
                          start: card.interactiveLabel != null
                              ? width / 2
                              : inset,
                          // The web UI hides the specs while the pointer is over
                          // the card.
                          child: AnimatedOpacity(
                            opacity: _hovered ? 0 : 1,
                            duration: StashMotion.of(
                              context,
                              StashTokens.mediaSpecsHoverFade,
                            ),
                            child: Wrap(
                              alignment: WrapAlignment.end,
                              spacing: StashTokens.mediaOverlayGap,
                              children: bottomEnd,
                            ),
                          ),
                        ),
                      if (card.ribbon != null && !card.ribbon!.isEmpty)
                        PositionedDirectional(
                          start: 0,
                          end: 0,
                          bottom: 0,
                          child: MetadataRibbon(
                            progress: card.ribbon!.progress,
                            markers: card.ribbon!.markers,
                            semanticLabel: card.ribbon!.semanticLabel,
                            placement: RibbonPlacement.card,
                            linked: card.linked,
                          ),
                        ),
                      if (card.selectionMode)
                        PositionedDirectional(
                          top: StashTokens.space2,
                          end: StashTokens.space2,
                          child: _SelectionMark(selected: card.selected),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// D216: the studio name at the top end of the picture. With
  /// [StashMediaCard.onStudioTap] the name is its own button. Its hit area
  /// hugs the text: the text width plus [StashTokens.mediaOverlayInset] on each
  /// side, and at least 44 dp tall from the top edge. The rest of the picture
  /// still opens the video. Without [StashMediaCard.onStudioTap] it is plain
  /// text, left out of semantics as before.
  Widget _studioName(StashMediaCard card, TextStyle overlay, double width) {
    const double inset = StashTokens.mediaOverlayInset;
    final StashPalette p = StashPalette.of(context);
    final Widget name = Text(
      card.studioLabel!,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.end,
      style: overlay.copyWith(
        fontWeight: FontWeight.w900,
        color: p.mediaInk.withValues(alpha: StashTokens.mediaLabelOpacity),
      ),
    );
    final VoidCallback? open = card.onStudioTap;
    final double start = width * (1 - StashTokens.overlayMaxFraction);
    if (open == null) {
      return PositionedDirectional(
        top: inset,
        end: inset,
        start: start,
        child: ExcludeSemantics(child: name),
      );
    }
    // The text keeps its place: its right edge sits one inset in from the end
    // edge and its top one inset down. The box is only the text plus an inset
    // on each side. It hugs the name because the PositionedDirectional sets no
    // start edge, so it gives its child loose width and the Text takes only its
    // own width. The ConstrainedBox caps that width, so the name still ends,
    // with an ellipsis, at the same limit as the plain text: 40% of the picture
    // less one inset. Height is at least 44 dp, anchored at the top edge because
    // the picture clips anything above it.
    return PositionedDirectional(
      top: 0,
      end: 0,
      child: StashPressable(
        onTap: open,
        semanticLabel: AppLocalizations.of(context)
            .mediaCardStudioTap(card.studioLabel!),
        showStateLayer: false,
        pressScale: 1,
        minTarget: Size.zero,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.all(inset),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: width * StashTokens.overlayMaxFraction - inset,
              ),
              child: name,
            ),
          ),
        ),
      ),
    );
  }

  /// The thumbnail with the sprite scrub (D54.1) and hold to preview
  /// (D68.3, a [mediaLayer] that is a [CardHoldTarget]) when the card has
  /// either and is not selecting.
  static Widget _scrubbable(StashMediaCard card, Widget thumb) {
    final CardScrub? scrub = card.scrub;
    if ((scrub == null && card.mediaLayer == null) ||
        card.selectionMode ||
        !card.enabled) {
      return thumb;
    }
    return CardScrubRegion(
      scrub: scrub,
      onHoldStill: card.onLongPress,
      child: thumb,
    );
  }
}

class _SelectionMark extends StatelessWidget {
  const _SelectionMark({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Container(
      key: const ValueKey<String>('media-card-selection-mark'),
      width: StashTokens.selectionMark,
      height: StashTokens.selectionMark,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? p.action : p.mediaPill,
        border: Border.all(
          color: p.mediaInk,
          width: StashTokens.focusRingWidth,
        ),
      ),
      child: selected
          ? Icon(
              Icons.check_rounded,
              size: StashTokens.iconXs,
              color: p.onAction,
            )
          : null,
    );
  }
}

/// Picture, title, line and buttons under the thumbnail. With [fit]
/// (no height bound, D130 Q2 B) an empty line under the title is left
/// out instead of keeping its height; the "⋮" keeps its 48 dp target.
class _Below extends StatelessWidget {
  const _Below({required this.card, this.fit = false});
  final StashMediaCard card;
  final bool fit;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final (String? names, int more) = card._names;
    final bool noLine =
        fit &&
        (names ?? card.subtitle ?? '').isEmpty &&
        more == 0 &&
        (card.sortValue ?? '').isEmpty;
    final Widget text = ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            card.title,
            key: const ValueKey<String>('media-card-title'),
            maxLines: MediaCardMetrics.titleLines,
            overflow: TextOverflow.ellipsis,
            style: MediaCardMetrics.titleStyle(context),
          ),
          if (!noLine) ...<Widget>[
            const SizedBox(height: StashTokens.cardLineGap),
            CardLine(
              lead: names ?? card.subtitle,
              more: more,
              value: card.sortValue,
              style: MediaCardMetrics.lineStyle(context)
                  .copyWith(color: p.textMuted),
            ),
          ],
        ],
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (card.people.isNotEmpty) ...<Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(
              top: StashTokens.cardMetaGap,
            ),
            child: _AvatarTarget(
              person: card.people.first,
              tap: CardPerformerTap.maybeOf(context),
            ),
          ),
          const SizedBox(width: StashTokens.cardMetaGap),
        ],
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              top: StashTokens.cardMetaGap,
            ),
            child: text,
          ),
        ),
        if (card._hasToggle)
          LikeButton(
            liked: card.favorite ?? false,
            onChanged: card.enabled ? card.onFavoriteChanged : null,
            semanticLabel: card.favoriteSemanticLabel!,
            size: StashTokens.iconXs,
          ),
        if (card._hasMenu)
          StashIconButton(
            key: const ValueKey<String>('media-card-menu'),
            icon: Icons.more_vert_rounded,
            semanticLabel: card.menuSemanticLabel!,
            variant: StashIconButtonVariant.muted,
            small: true,
            onPressed: card.enabled ? card.onMenu : null,
          ),
      ],
    );
  }
}

/// The first performer's circle as a button when the screen provides
/// [CardPerformerTap] (D66.1). The 36 dp circle is centred in a 48 dp hit
/// target, so the target grows without the circle changing size; without a
/// tap it is a plain [CardAvatar].
class _AvatarTarget extends StatelessWidget {
  const _AvatarTarget({required this.person, required this.tap});

  final CardPerson person;
  final CardPerformerTap? tap;

  @override
  Widget build(BuildContext context) {
    final Widget circle = CardAvatar(person: person);
    if (tap?.onTap == null) return circle;
    return StashPressable(
      key: const ValueKey<String>('media-card-avatar-tap'),
      onTap: tap!.onTap,
      semanticLabel: tap!.semanticLabel,
      pressScale: StashTokens.pressScale,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.cardAvatar),
      ),
      minTarget: const Size.square(StashTokens.minTouchTarget),
      child: circle,
    );
  }
}
