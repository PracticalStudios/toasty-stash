import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_kind.dart';
import '../../home/ui/home_chip_bar.dart';
import 'entity_about_block.dart';
import 'entity_channel_header.dart';

/// The loading look of a performer, studio, tag or group page (D172): the
/// channel header's own shapes (a performer's photo card with the text
/// beside it; otherwise the banner with the avatar over its edge, or
/// beside the text on wide screens), the chip bar and the first cards, so
/// nothing jumps when the page lands. Static at first and breathing only
/// if the wait goes on (Q1 C); decorative (the caller's region announces
/// loading).
class EntityChannelSkeleton extends StatelessWidget {
  const EntityChannelSkeleton({
    super.key,
    required this.kind,
    this.hasPicture = true,
    this.headerHeight,
  });

  final BrowseKind kind;

  /// The height this page's header had when it was last seen (null: not
  /// seen at this window size). The header's shapes are then held to it,
  /// so the chip bar does not move when the real header lands (its height
  /// follows the entity's own text lines).
  final double? headerHeight;

  /// A tag or studio draws the banner and the avatar only when it has a
  /// picture (D102.4 A); false leaves them out like the real page does
  /// (the name, facts and buttons only). Performers and groups ignore it.
  final bool hasPicture;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    final double width = MediaQuery.sizeOf(context).width;
    final bool wide = width >= EntityChannelLayout.wideMinWidth;
    final double gutter = wide
        ? StashTokens.gutterRoomy
        : StashTokens.gutterCompact;
    final bool performer = kind == BrowseKind.performer;
    // D251: a studio has no description line in its header; its folded
    // About row sits under the header instead.
    final bool studio = kind == BrowseKind.studio;
    final bool small = performer && !wide;
    final TextStyle? nameStyle = wide
        ? (performer ? t.headlineSmall : t.headlineMedium)
        : (performer ? t.titleLarge : t.headlineSmall);
    final TextStyle? muted = small ? t.bodySmall : t.bodyMedium;
    // One measured line of the real text's style (D172 r1: not a guessed
    // 1.3 line height).
    Widget bar(TextStyle? style, double widthFactor, {double top = 0}) =>
        Padding(
          padding: EdgeInsets.only(top: top),
          child: SkeletonTextLine(style: style, widthFactor: widthFactor),
        );

    final List<Widget> text = <Widget>[
      bar(nameStyle, performer ? 0.8 : 0.6),
      bar(muted, 0.5, top: performer ? 0 : StashTokens.space1),
      bar(muted, 0.7, top: performer ? StashTokens.space1 / 2 : 0),
      if (!studio) bar(muted, 0.9, top: performer ? 0 : StashTokens.space2),
    ];
    const Widget buttons = SizedBox(
      height: StashTokens.minTouchTarget,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: SkeletonBox(
          width: 168,
          height: EntityChannelLayout.buttonHeight,
          radius: StashTokens.radiusLg,
        ),
      ),
    );
    Widget header;
    if (performer) {
      final Size card = wide
          ? EntityChannelLayout.performerCardWide
          : EntityChannelLayout.performerCardCompact;
      header = Padding(
        padding: EdgeInsets.fromLTRB(
          gutter,
          StashTokens.space3,
          gutter,
          StashTokens.space1 / 2,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SkeletonBox(
              width: card.width,
              height: card.height,
              radius: EntityChannelLayout.performerCardRadius,
            ),
            SizedBox(width: wide ? StashTokens.space4 : StashTokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[...text, buttons],
              ),
            ),
          ],
        ),
      );
    } else if (!hasPicture &&
        (kind == BrowseKind.tag || kind == BrowseKind.studio)) {
      // D102.4 A: no picture, no banner: the name block alone, as the real
      // header (wide: in its gutters; phone: 16 dp under the top, then the
      // text 8 dp from there).
      header = wide
          ? Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                StashTokens.space4,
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
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: StashTokens.space4),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    StashTokens.space2,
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
    } else if (wide) {
      header = Padding(
        padding: EdgeInsets.fromLTRB(
          gutter,
          StashTokens.space4,
          gutter,
          StashTokens.space3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LayoutBuilder(
              builder: (BuildContext c, BoxConstraints box) => SizedBox(
                height: math.min(
                  EntityChannelLayout.bannerMaxHeight,
                  box.maxWidth / EntityChannelLayout.bannerAspectWide,
                ),
                child: const SkeletonBox(radius: StashTokens.radiusLg),
              ),
            ),
            const SizedBox(height: StashTokens.space4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SkeletonBox(
                  width: EntityChannelLayout.avatarWide,
                  height: EntityChannelLayout.avatarWide,
                  shape: BoxShape.circle,
                ),
                const SizedBox(width: StashTokens.space5),
                Expanded(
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
            ),
          ],
        ),
      );
    } else {
      const double avatar = EntityChannelLayout.avatarCompact;
      const double ring = EntityChannelLayout.avatarRing;
      const double half = avatar / 2 + ring;
      final double bannerHeight =
          math.min(width, EntityChannelLayout.maxContentWidth) /
          EntityChannelLayout.bannerAspectCompact;
      header = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: bannerHeight + half,
            child: Stack(
              children: <Widget>[
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: bannerHeight,
                  child: const SkeletonBox(radius: 0),
                ),
                PositionedDirectional(
                  start: gutter,
                  top: bannerHeight - half + ring,
                  child: const SkeletonBox(
                    width: avatar,
                    height: avatar,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              StashTokens.space2,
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
    }
    final double? held = headerHeight;
    if (studio && held == null) {
      // The remembered height already holds the row (it is measured with
      // the folded block).
      header = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          header,
          Padding(
            padding: EdgeInsets.fromLTRB(gutter, 0, gutter, StashTokens.space2),
            child: SkeletonBox(
              height: EntityAboutBlock.foldedRowHeight(context),
              radius: StashTokens.radiusMd,
            ),
          ),
        ],
      );
    }
    if (held != null) {
      // Clipped or padded to the remembered height; the shapes stay at the
      // top, as the real header's content does.
      header = SizedBox(
        height: held,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: 0,
            maxHeight: double.infinity,
            child: header,
          ),
        ),
      );
    }
    final double chip = HomeChipBar.heightOf(context) - StashTokens.space2 * 2;
    final Widget chips = SizedBox(
      height: HomeChipBar.heightOf(context),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter),
        child: Row(
          children: <Widget>[
            for (final double w in const <double>[72, 92, 64]) ...<Widget>[
              SkeletonBox(width: w, height: chip, radius: chip / 2),
              const SizedBox(width: StashTokens.space2),
            ],
          ],
        ),
      ),
    );
    return SingleChildScrollView(
      key: const ValueKey<String>('entity-channel-loading'),
      physics: const NeverScrollableScrollPhysics(),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: EntityChannelLayout.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              header,
              chips,
              const SizedBox(height: HomeChipBar.listTopGap),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: const SkeletonMediaCard(kind: MediaKind.scene),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
