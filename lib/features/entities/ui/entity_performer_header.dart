part of 'entity_channel_header.dart';

/// A performer's channel header (D65): no banner; a portrait photo card
/// on the start side with the name and Favorite pill, meta line, stats,
/// short description and rating/O-count beside it. The card keeps its
/// size; with large text the column grows below it. The chip bar follows
/// right after (about 254 dp from the top on a 390×844 phone).
class _PerformerHeader extends StatelessWidget {
  const _PerformerHeader({
    required this.wide,
    required this.gutter,
    required this.card,
    required this.text,
    required this.buttons,
  });

  final bool wide;
  final double gutter;
  final Widget card;
  final List<Widget> text;
  final Widget buttons;

  @override
  Widget build(BuildContext context) {
    final Widget row = Padding(
      // Only a hair below: the chip bar's own inset spaces the chips.
      padding: EdgeInsets.fromLTRB(
        gutter,
        StashTokens.space3,
        gutter,
        StashTokens.space1 / 2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          card,
          SizedBox(width: wide ? StashTokens.space4 : StashTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ...text,
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: buttons,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Center(
      key: const ValueKey<String>('entity-channel-header'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: EntityChannelLayout.maxContentWidth,
        ),
        child: row,
      ),
    );
  }
}

/// The performer's photo card: the picture cover-cropped to its upper
/// part (faces) with rounded corners; the neutral placeholder fill when
/// there is no picture or it fails to load (D102.3) — the header's title
/// line names the performer, so the card does not write it a second time
/// (review r1 B7).
/// The performer card's decode of [image] at [size] (cover crop, device
/// pixels): the card and the full-screen view's flight share it.
ImageProvider<Object> performerCardDecode(
  BuildContext context,
  ImageProvider<Object> image,
  Size size,
) => MediaDecodeSize.forBox(
  size,
  MediaQuery.devicePixelRatioOf(context),
).apply(image);

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.image,
    required this.size,
    this.onView,
    this.heroTag,
    this.name,
  });

  final ImageProvider<Object>? image;
  final Size size;

  /// Without a picture the card shows these initials in large type
  /// (D135 Q1 C); the full name is the title beside it.
  final String? name;

  /// Opens the picture full screen; null when there is none.
  final VoidCallback? onView;

  /// Hero tag matching the full-screen view.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final AppLocalizations l = AppLocalizations.of(context);
    final ImageProvider<Object>? img = image;
    final Widget placeholder = MediaPlaceholder(
      breathing: false,
      label: name,
      initialsAtAnySize: true,
    );
    // The D135 initials are the look of a performer with NO picture only;
    // a picture that is loading or failed keeps the card's loading look
    // (the raised fill), endlessly at worst (D150.1). StashPicture claims
    // the picture itself (it no longer borrows the opener's claim, the
    // CM-001 rotation case of fix/performer-rotate) and asks again quietly.
    Widget picture = img == null
        ? placeholder
        : StashPicture(
            // ux-motion r1 P2-8: decoded at the card's size (a 2000×3000
            // photo was ~24 MB decoded during the page's open); the
            // full-screen view flies this same decode, then swaps.
            image: performerCardDecode(context, img, size),
            fit: BoxFit.cover,
            alignment: EntityChannelLayout.performerCardAlignment,
            width: size.width,
            height: size.height,
          );
    final String? tag = heroTag;
    if (onView != null && tag != null) {
      picture = Hero(tag: tag, child: picture);
    }
    final Widget card = SizedBox.fromSize(
      key: EntityChannelHeader.performerCardKey,
      size: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          EntityChannelLayout.performerCardRadius,
        ),
        child: ColoredBox(color: p.raised, child: picture),
      ),
    );
    if (onView == null) return ExcludeSemantics(child: card);
    return Semantics(
      button: true,
      label: l.entityViewImage,
      onTap: onView,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onView,
        child: card,
      ),
    );
  }
}
