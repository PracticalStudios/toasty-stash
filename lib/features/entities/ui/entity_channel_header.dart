import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/entity_detail.dart';
import 'entity_detail_layout.dart';
import 'entity_favorite_pill.dart';
import 'entity_hero.dart';
import 'entity_identity.dart';
import 'entity_image_viewer.dart';

part 'entity_performer_header.dart';

/// Sizes of the channel-style entity page (D52.3), measured against
/// YouTube's channel page: the Android app (banner about 3:1 edge to edge,
/// 80 dp avatar) and its wide layout (rounded banner about 6.2:1 inside
/// the gutters, avatar beside the name block).
abstract final class EntityChannelLayout {
  /// From this width the page uses the wide (tablet) layout.
  static const double wideMinWidth = 600;

  /// Banner shape on phones (edge to edge).
  static const double bannerAspectCompact = 3;

  /// Banner shape in the wide layout (rounded, inside the gutters).
  static const double bannerAspectWide = 6.2;

  /// Tallest wide banner.
  static const double bannerMaxHeight = 240;

  /// Avatar circle on phones; half of it overlaps the banner's bottom
  /// edge.
  static const double avatarCompact = 80;

  /// Avatar circle in the wide layout, beside the name block.
  static const double avatarWide = 144;

  /// Ring in the page colour around the avatar where it overlaps the
  /// banner.
  static const double avatarRing = 3;

  /// Widest the header content grows (YouTube's channel column).
  static const double maxContentWidth = 1284;

  /// Lines of the short description before "more".
  static const int descriptionLines = 2;

  /// Visible height of the favorite pill (its touch target is 48).
  static const double buttonHeight = EntityFavoritePill.height;

  /// Performer photo card on phones (D65: no banner; a 3:4 portrait card
  /// left of the text, the chips start about 254 dp from the top).
  static const Size performerCardCompact = Size(132, 176);

  /// Performer photo card in the wide layout (chips about 262 dp).
  static const Size performerCardWide = Size(138, 184);

  /// The performer photo card's size: the one thumbnail size of a detail
  /// page header (the gallery page's cover uses it too).
  static Size performerCardSize({required bool wide}) =>
      wide ? performerCardWide : performerCardCompact;

  /// Corner radius of the performer photo card.
  static const double performerCardRadius = StashTokens.radiusThumb;

  /// Where a performer picture is anchored in the card: upper part, where
  /// faces are.
  static const Alignment performerCardAlignment = Alignment(0, -0.6);
}

/// The channel header: banner, avatar over its edge, name, stats line,
/// favorite button, short description with "more" (opens About) and the
/// page's compact action row (rating, O-count, organized; a group's cover
/// side switch sits on the banner). Scrolls away above the pinned chips.
/// Performers have no banner: a portrait photo card with the text beside
/// it (D65, [_PerformerHeader]).
class EntityChannelHeader extends ConsumerWidget {
  const EntityChannelHeader({
    super.key,
    required this.detail,
    required this.actions,
    required this.wide,
    this.stats,
    this.description,
    this.onMore,
    this.showBack = false,
    this.onFlip,
  });

  final EntityDetail detail;
  final EntityDetailActions actions;

  /// Wide (tablet) layout: rounded banner, avatar beside the text.
  final bool wide;

  /// "212 scenes · 14 galleries · 380 images"; null while unknown.
  final String? stats;
  final String? description;

  /// Opens the About chip.
  final VoidCallback? onMore;

  /// Group: the back cover shows.
  final bool showBack;
  final VoidCallback? onFlip;

  static const Key bannerKey = ValueKey<String>('entity-channel-banner');
  static const Key avatarKey = ValueKey<String>('entity-channel-avatar');
  static const Key bannerLogoKey = ValueKey<String>(
    'entity-channel-banner-logo',
  );
  static const Key statsKey = ValueKey<String>('entity-channel-stats');
  static const Key descriptionKey = ValueKey<String>(
    'entity-channel-description',
  );
  static const Key performerCardKey = ValueKey<String>('entity-performer-card');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final EntityDetail d = detail;
    final String? backUrl = d is GroupEntity
        ? d.detail.card.backImageUrl
        : null;
    final bool back = showBack && backUrl != null;
    final String? openedUrl = back ? backUrl : entityImageUrl(d);
    final ImageProvider<Object>? image = images?.provider(openedUrl);
    // A banner or photo card with a picture opens full screen (OC26).
    final String? heroTag = openedUrl == null
        ? null
        : 'entity-image:$openedUrl';
    // The picture's own decode on the page flies, full size after (P2-8).
    final ValueChanged<ImageProvider<Object>?>? openWith = openedUrl == null
        ? null
        : (ImageProvider<Object>? standIn) => openEntityImageViewer(
            context,
            url: openedUrl,
            heroTag: heroTag!,
            standIn: standIn,
          );
    final VoidCallback? onView = openWith == null
        ? null
        : () => openWith(
            d is PerformerEntity && image != null
                ? performerCardDecode(
                    context,
                    image,
                    wide
                        ? EntityChannelLayout.performerCardWide
                        : EntityChannelLayout.performerCardCompact,
                  )
                : null,
          );
    final String? sub = entityHeroSubtitle(l, d);
    final double avatar = wide
        ? EntityChannelLayout.avatarWide
        : EntityChannelLayout.avatarCompact;
    final double gutter = wide
        ? StashTokens.gutterRoomy
        : StashTokens.gutterCompact;
    // D65: a performer's text sits beside the photo card; on phones that
    // column is narrow, so it uses the smaller steps of the type scale.
    final bool performer = d is PerformerEntity;
    final bool small = performer && !wide;
    // D65: with large text the lines beside the photo card wrap rather
    // than cut (the column grows below the card).
    final bool wrapLines =
        performer &&
        MediaQuery.textScalerOf(context).scale(1) >
            EntityActionRow.largeTextScale;
    final TextStyle muted =
        ((small ? t.bodySmall : t.bodyMedium) ?? const TextStyle()).copyWith(
          color: p.textMuted,
        );

    final bool logo = d is StudioEntity || d is TagEntity;
    // D102.4 A: a tag or studio page shows a picture block (banner + its
    // avatar) only when it has one; without it the header is the name,
    // facts and buttons. "Has one" is the entity's own picture
    // ([openedUrl]), not whether the provider is ready yet.
    final bool hasPicture = openedUrl != null;
    final bool pictureless = logo && !hasPicture;
    final Widget banner = _Banner(
      image: image,
      hasPicture: hasPicture,
      logo: logo,
      // Phone: the logo stays clear of the avatar over the banner's edge.
      logoInsets: wide
          ? const EdgeInsets.all(StashTokens.space5)
          : EdgeInsets.fromLTRB(
              gutter,
              StashTokens.space4,
              gutter,
              avatar / 2 + EntityChannelLayout.avatarRing + StashTokens.space3,
            ),
      flipButton: backUrl != null && onFlip != null
          ? StashIconButton(
              key: const ValueKey<String>('entity-hero-flip'),
              icon: Icons.flip_rounded,
              semanticLabel: back ? l.entityShowFront : l.entityShowBack,
              variant: StashIconButtonVariant.tonal,
              onPressed: onFlip,
            )
          : null,
      onView: openWith,
      heroTag: heroTag,
    );
    final Widget circle = _Avatar(image: image, size: avatar, logo: logo);
    final bool? fav = d.favorite;
    final TextStyle? nameStyle =
        (wide
                ? (performer ? t.headlineSmall : t.headlineMedium)
                : (performer ? t.titleLarge : t.headlineSmall))
            ?.copyWith(fontWeight: FontWeight.w700, color: p.textPrimary);
    final Widget name = Semantics(
      header: true,
      child: Text(
        d.name,
        key: const ValueKey<String>('entity-title'),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: nameStyle,
      ),
    );
    final List<Widget> text = <Widget>[
      if (fav == null)
        name
      else
        // D59.6: the compact pill right after the name, centred on it;
        // the heart alone when the label would crowd the name.
        LayoutBuilder(
          builder: (BuildContext c, BoxConstraints box) => Row(
            children: <Widget>[
              Flexible(child: name),
              const SizedBox(width: StashTokens.space3),
              EntityFavoritePill(
                favorite: fav,
                iconOnly: !EntityFavoritePill.fitsLabel(
                  c,
                  performer
                      // D65: the column beside the photo card is narrow;
                      // the label shows whenever the name leaves room.
                      ? math.max(
                          box.maxWidth * EntityFavoritePill.maxShare,
                          box.maxWidth -
                              StashTokens.space3 -
                              _lineWidth(c, d.name, nameStyle),
                        )
                      : box.maxWidth * EntityFavoritePill.maxShare,
                ),
                onChanged: actions.writesEnabled ? actions.setFavorite : null,
              ),
            ],
          ),
        ),
      if (sub != null)
        Padding(
          padding: EdgeInsets.only(top: performer ? 0 : StashTokens.space1),
          child: Text(
            sub,
            key: const ValueKey<String>('entity-hero-sub'),
            maxLines: wrapLines ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        ),
      if (stats != null)
        Padding(
          padding: EdgeInsets.only(
            top: performer ? StashTokens.space1 / 2 : StashTokens.space1,
          ),
          child: Text(
            stats!,
            key: statsKey,
            maxLines: wrapLines ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        ),
      if (description != null)
        Padding(
          padding: EdgeInsets.only(top: performer ? 0 : StashTokens.space2),
          child: _Description(
            text: description!,
            name: d.name,
            onMore: onMore,
            style: muted,
          ),
        ),
    ];
    final Widget buttons = EntityActionRow(
      detail: d,
      actions: actions,
      showFavorite: false,
      fitWidth: performer,
    );

    if (performer) {
      return _PerformerHeader(
        wide: wide,
        gutter: gutter,
        card: _PhotoCard(
          image: image,
          name: d.name,
          size: EntityChannelLayout.performerCardSize(wide: wide),
          onView: onView,
          heroTag: heroTag,
        ),
        text: text,
        buttons: buttons,
      );
    }

    if (wide) {
      return Center(
        key: const ValueKey<String>('entity-channel-header'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: EntityChannelLayout.maxContentWidth,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              StashTokens.space4,
              gutter,
              StashTokens.space3,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (pictureless)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ...text,
                      const SizedBox(height: StashTokens.space3),
                      buttons,
                    ],
                  )
                else ...<Widget>[
                  LayoutBuilder(
                    builder: (BuildContext c, BoxConstraints box) => ClipRRect(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(StashTokens.radiusLg),
                      ),
                      child: SizedBox(
                        height: math.min(
                          EntityChannelLayout.bannerMaxHeight,
                          box.maxWidth / EntityChannelLayout.bannerAspectWide,
                        ),
                        child: banner,
                      ),
                    ),
                  ),
                  const SizedBox(height: StashTokens.space4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      circle,
                      const SizedBox(width: StashTokens.space5),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            ...text,
                            const SizedBox(height: StashTokens.space3),
                            buttons,
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
    return LayoutBuilder(
      key: const ValueKey<String>('entity-channel-header'),
      builder: (BuildContext c, BoxConstraints box) {
        final double bannerHeight =
            box.maxWidth / EntityChannelLayout.bannerAspectCompact;
        // Half the circle (with its ring) hangs below the banner.
        final double half = avatar / 2 + EntityChannelLayout.avatarRing;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (!pictureless)
              SizedBox(
                height: bannerHeight + half,
                child: Stack(
                  children: <Widget>[
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: bannerHeight,
                      child: banner,
                    ),
                    PositionedDirectional(
                      start: gutter - EntityChannelLayout.avatarRing,
                      top: bannerHeight - half,
                      child: circle,
                    ),
                  ],
                ),
              )
            else
              const SizedBox(height: StashTokens.space4),
            Padding(
              // The pill's 48 dp target already spaces the name line.
              padding: EdgeInsets.fromLTRB(
                gutter,
                fav == null ? StashTokens.space2 : 0,
                gutter,
                StashTokens.space3,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ...text,
                  const SizedBox(height: StashTokens.space3),
                  buttons,
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Width of [text] on one line in [style] at [context]'s text scale.
double _lineWidth(BuildContext context, String text, TextStyle? style) {
  final TextPainter tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final double w = tp.width;
  tp.dispose();
  return w;
}

/// The banner: a performer picture or group cover cropped wide (upper
/// part, where faces are); a studio logo or tag image whole, centred
/// inside [logoInsets] on the banner's flat surface (D59.1); a group with
/// no cover is the plain neutral placeholder fill (D102.3): the title
/// under it already names the entity, so the banner does not write it a
/// second time (review r1 B7). A tag or studio with no picture draws no
/// banner at all (D102.4 A; the header skips it).
class _Banner extends StatelessWidget {
  const _Banner({
    required this.image,
    required this.hasPicture,
    required this.logo,
    required this.logoInsets,
    this.flipButton,
    this.onView,
    this.heroTag,
  });

  final ImageProvider<Object>? image;

  /// Whether the entity has its own picture ([image] may still be null
  /// while it loads or when no loader is present).
  final bool hasPicture;
  final bool logo;
  final EdgeInsets logoInsets;
  final Widget? flipButton;

  /// Opens the banner picture full screen with the banner's own decode
  /// as the flight's stand-in; null when there is none.
  final ValueChanged<ImageProvider<Object>?>? onView;

  /// Hero tag matching the full-screen view.
  final String? heroTag;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints c) {
      return _build(context, c.biggest);
    },
  );

  Widget _build(BuildContext context, Size box) {
    final StashPalette p = StashPalette.of(context);
    final AppLocalizations l = AppLocalizations.of(context);
    final ImageProvider<Object>? source = image;
    // Decoded at the banner's size (thumbnail-speed fix 5): a 2000×3000
    // picture was ~23 MB decoded at full size on every page open.
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final ImageProvider<Object>? img = source == null
        ? null
        : logo
        ? MediaDecodeSize.fitBox(logoInsets.deflateSize(box), dpr).apply(source)
        : MediaDecodeSize.forBox(box, dpr).apply(source);
    final Widget stack = Stack(
      key: EntityChannelHeader.bannerKey,
      fit: StackFit.expand,
      children: <Widget>[
        if (!hasPicture && !logo)
          // No name: the header's title line shows it (review r1 B7).
          const MediaPlaceholder(breathing: false)
        else
          ColoredBox(color: p.card),
        if (img != null && logo)
          Padding(
            padding: logoInsets,
            child: ExcludeSemantics(
              // Step 2: claimed, quiet re-requests, no failure look (the
              // card colour stays, D150).
              child: StashPicture(
                key: EntityChannelHeader.bannerLogoKey,
                image: img,
                fit: BoxFit.contain,
              ),
            ),
          )
        else if (img != null)
          ExcludeSemantics(
            child: StashPicture(
              image: img,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.5),
            ),
          ),
        if (flipButton != null)
          PositionedDirectional(
            top: StashTokens.space2,
            end: StashTokens.space2,
            child: flipButton!,
          ),
      ],
    );
    final String? tag = heroTag;
    final ValueChanged<ImageProvider<Object>?>? open = onView;
    if (open == null || tag == null) return stack;
    void view() => open(img);
    return Semantics(
      button: true,
      label: l.entityViewImage,
      onTap: view,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: view,
        child: Hero(tag: tag, child: stack),
      ),
    );
  }
}

/// The avatar circle with a ring in the page colour. A picture or cover
/// fills it (top aligned, faces); a studio logo or tag image fits whole
/// on the card colour (D51.4); none: the plain neutral placeholder fill
/// (D102.3) — the title line names the entity, so the circle does not
/// repeat it (review r1 B7).
class _Avatar extends StatelessWidget {
  const _Avatar({required this.image, required this.size, required this.logo});

  final ImageProvider<Object>? image;
  final double size;
  final bool logo;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final ImageProvider<Object>? source = image;
    // Decoded at the circle's size (thumbnail-speed fix 5).
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final double inner = logo ? size * (1 - 0.12 * 2) : size;
    final ImageProvider<Object>? img = source == null
        ? null
        : logo
        ? MediaDecodeSize.fitBox(Size.square(inner), dpr).apply(source)
        : MediaDecodeSize.forBox(Size.square(size), dpr).apply(source);
    return ExcludeSemantics(
      child: Container(
        key: EntityChannelHeader.avatarKey,
        width: size + EntityChannelLayout.avatarRing * 2,
        height: size + EntityChannelLayout.avatarRing * 2,
        padding: const EdgeInsets.all(EntityChannelLayout.avatarRing),
        decoration: BoxDecoration(color: p.wall, shape: BoxShape.circle),
        child: ClipOval(
          child: ColoredBox(
            color: p.raised,
            child: img == null
                ? const MediaPlaceholder(breathing: false)
                : Padding(
                    padding: EdgeInsets.all(logo ? size * 0.12 : 0),
                    // A failed picture keeps the raised loading fill, never
                    // the "no picture" placeholder (D150.1).
                    child: StashPicture(
                      image: img,
                      fit: logo ? BoxFit.contain : BoxFit.cover,
                      alignment: logo ? Alignment.center : Alignment.topCenter,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// The description cut to [EntityChannelLayout.descriptionLines] lines
/// ending in "… more" (YouTube); the whole block opens About.
class _Description extends StatelessWidget {
  const _Description({
    required this.text,
    required this.name,
    required this.style,
    this.onMore,
  });

  final String text;
  final String name;
  final VoidCallback? onMore;

  /// The muted text style of the header's lines.
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextStyle more = style.copyWith(
      color: p.textPrimary,
      fontWeight: FontWeight.w600,
    );
    final String flat = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextDirection dir = Directionality.of(context);
    return Semantics(
      key: EntityChannelHeader.descriptionKey,
      button: onMore != null,
      label: l.entityDescriptionMoreSemantic(name),
      value: flat,
      onTap: onMore,
      excludeSemantics: true,
      child: InkWell(
        onTap: onMore,
        borderRadius: const BorderRadius.all(
          Radius.circular(StashTokens.radiusSm),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: StashTokens.minTouchTarget,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: LayoutBuilder(
              builder: (BuildContext c, BoxConstraints box) {
                final String shown = _fit(
                  flat,
                  ' ${l.entityDescriptionMore}',
                  style,
                  more,
                  box.maxWidth,
                  scaler,
                  dir,
                );
                return Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      TextSpan(text: shown, style: style),
                      TextSpan(
                        text: ' ${l.entityDescriptionMore}',
                        style: more,
                      ),
                    ],
                  ),
                  maxLines: EntityChannelLayout.descriptionLines,
                  overflow: TextOverflow.clip,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// The longest start of [text] that, with "…" and [tail], fits in the
  /// allowed lines at [width]; the whole text when it fits. O(log n)
  /// layouts of at most two lines.
  static String _fit(
    String text,
    String tail,
    TextStyle style,
    TextStyle tailStyle,
    double width,
    TextScaler scaler,
    TextDirection dir,
  ) {
    bool fits(String s) {
      final TextPainter tp = TextPainter(
        text: TextSpan(
          children: <InlineSpan>[
            TextSpan(text: s, style: style),
            TextSpan(text: tail, style: tailStyle),
          ],
        ),
        textDirection: dir,
        textScaler: scaler,
        maxLines: EntityChannelLayout.descriptionLines,
      )..layout(maxWidth: width);
      final bool ok = !tp.didExceedMaxLines;
      tp.dispose();
      return ok;
    }

    if (!width.isFinite || fits(text)) return text;
    int lo = 0;
    int hi = text.length;
    while (lo < hi) {
      final int mid = (lo + hi + 1) ~/ 2;
      if (fits('${text.substring(0, mid).trimRight()}…')) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return '${text.substring(0, lo).trimRight()}…';
  }
}
