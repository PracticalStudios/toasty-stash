import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../states/skeleton.dart';
import 'media_card_metrics.dart';

/// Loading placeholder with the same geometry as a [StashMediaCard]: a
/// breathing 16:9 block ([portrait]: a 2:3 cover, D83.10), the picture
/// circle (when [hasAvatar]) and the title and line bars, all breathing in
/// one phase (O-F9). Decorative: wrap the loading region in a
/// `SkeletonRegion` so screen readers hear it.
class SkeletonMediaCard extends StatelessWidget {
  const SkeletonMediaCard({
    super.key,
    required this.kind,
    this.hasAvatar,
    this.portrait = false,
  });

  final MediaKind kind;

  /// Whether the circle is drawn; null: for kinds that carry performers
  /// (scenes, galleries, images).
  final bool? hasAvatar;

  /// Portrait 2:3 cover geometry (D83.10, gallery grids); no avatar.
  final bool portrait;

  bool get _avatar =>
      !portrait &&
      (hasAvatar ??
          (kind == MediaKind.scene ||
              kind == MediaKind.gallery ||
              kind == MediaKind.image));

  @override
  Widget build(BuildContext context) {
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final double titleH = scaler.scale(
      MediaCardMetrics.titleStyle(context).fontSize ?? StashTokens.space4,
    );
    final double lineH = scaler.scale(
      MediaCardMetrics.lineStyle(context).fontSize ?? StashTokens.space3,
    );
    return ClipRect(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SkeletonBox(
            aspectRatio: MediaCardMetrics.aspectFor(portrait: portrait),
            radius: StashTokens.radiusThumb,
          ),
          const SizedBox(height: StashTokens.cardMetaGap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (_avatar) ...<Widget>[
                const SkeletonBox(
                  width: StashTokens.cardAvatar,
                  height: StashTokens.cardAvatar,
                  shape: BoxShape.circle,
                ),
                const SizedBox(width: StashTokens.cardMetaGap),
              ],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SkeletonBox(height: titleH),
                    const SizedBox(height: StashTokens.space2),
                    FractionallySizedBox(
                      widthFactor: 0.6,
                      child: SkeletonBox(height: lineH),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
