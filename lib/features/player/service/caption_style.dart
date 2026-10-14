/// Caption look (YouTube "Caption options": text size and background) and
/// the caption line itself.
///
/// A [CaptionStyleScope] above a player surface sets the look; the main
/// player also sets [CaptionStyleScope.surfaceDraws] to false and draws
/// the line itself outside the zoomed video, so pinch zoom never pushes
/// captions off screen. Surfaces without a scope (Feed, Reels) draw the
/// default look.
library;

import 'package:flutter/widgets.dart';

import '../../../app/theme/tokens.dart';

/// What sits behind caption text.
enum CaptionBackground {
  /// Black at 72 % (the default look).
  box,

  /// Solid black.
  opaque,

  /// No box; the text gets a dark outline shadow.
  none,
}

@immutable
class CaptionStyle {
  const CaptionStyle({this.scale = 1, this.background = CaptionBackground.box});

  /// Text size as a share of [StashTokens.captionFontSize].
  final double scale;
  final CaptionBackground background;

  CaptionStyle copyWith({double? scale, CaptionBackground? background}) =>
      CaptionStyle(
        scale: scale ?? this.scale,
        background: background ?? this.background,
      );

  @override
  bool operator ==(Object other) =>
      other is CaptionStyle &&
      other.scale == scale &&
      other.background == background;

  @override
  int get hashCode => Object.hash(scale, background);
}

/// Caption look for the player surfaces below it.
class CaptionStyleScope extends InheritedWidget {
  const CaptionStyleScope({
    super.key,
    required this.style,
    this.surfaceDraws = true,
    required super.child,
  });

  final CaptionStyle style;

  /// False when the screen draws the caption line itself.
  final bool surfaceDraws;

  static CaptionStyleScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CaptionStyleScope>();

  @override
  bool updateShouldNotify(CaptionStyleScope old) =>
      old.style != style || old.surfaceDraws != surfaceDraws;
}

/// Caption text over the bottom of the video (sidecar captions).
class CaptionLine extends StatelessWidget {
  const CaptionLine(this.caption, {super.key, this.style});

  final String caption;

  /// Null = the nearest [CaptionStyleScope], else the default look.
  final CaptionStyle? style;

  @override
  Widget build(BuildContext context) {
    if (caption.isEmpty) return const SizedBox.shrink();
    final CaptionStyle s =
        style ??
        CaptionStyleScope.maybeOf(context)?.style ??
        const CaptionStyle();
    final bool boxed = s.background != CaptionBackground.none;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.all(StashTokens.captionInset),
        child: DecoratedBox(
          key: ValueKey<String>('caption-${s.background.name}'),
          decoration: BoxDecoration(
            color: switch (s.background) {
              CaptionBackground.box => StashTokens.captionScrim,
              CaptionBackground.opaque => StashTokens.playerBackground,
              CaptionBackground.none => null,
            },
          ),
          child: Padding(
            padding: StashTokens.captionPadding,
            child: Text(
              caption,
              key: const ValueKey<String>('caption-text'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: StashTokens.textPrimary,
                fontSize: StashTokens.captionFontSize * s.scale,
                shadows: boxed
                    ? null
                    : const <Shadow>[
                        Shadow(
                          color: StashTokens.playerBackground,
                          blurRadius: StashTokens.captionInset / 2,
                        ),
                        Shadow(
                          color: StashTokens.playerBackground,
                          offset: Offset(1, 1),
                        ),
                      ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
