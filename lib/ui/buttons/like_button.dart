import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/haptics.dart';
import '../foundation/motion.dart';
import '../foundation/pressable.dart';

/// Favorite / like toggle (prototype `.heart`). Liked = filled heart in
/// `accent/like`; not liked = outline heart in muted ink, so the state has
/// a shape cue as well as a color cue. Turning it on pops 1 → 1.25 → 1 on
/// the spring curve (MOTION-SPEC §4); reduced motion skips the pop.
///
/// States: default, pressed, focused, hovered, selected (liked, announced
/// as toggled), disabled ([onChanged] null).
class LikeButton extends StatefulWidget {
  const LikeButton({
    super.key,
    required this.liked,
    required this.onChanged,
    required this.semanticLabel,
    this.size = StashTokens.iconSm,
    this.onMedia = false,
  });

  final bool liked;
  final ValueChanged<bool>? onChanged;

  /// Caller text, for example "Favorite".
  final String semanticLabel;
  final double size;

  /// Draw on a scrim pill for use on top of media.
  final bool onMedia;

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: StashTokens.durLikePop,
  );

  late final Animation<double> _scale = TweenSequence<double>(
    <TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 1,
          end: StashTokens.likePopScale,
        ).chain(CurveTween(curve: StashTokens.easeSheet)),
        weight: 1,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: StashTokens.likePopScale,
          end: 1,
        ).chain(CurveTween(curve: StashTokens.springPop)),
        weight: 1,
      ),
    ],
  ).animate(_pop);

  @override
  void didUpdateWidget(LikeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.liked && widget.liked && !StashMotion.reduced(context)) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    Widget glyph = ScaleTransition(
      key: const ValueKey<String>('like-pop'),
      scale: _scale,
      child: Icon(
        widget.liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        size: widget.size,
        color: widget.liked
            ? p.like
            : widget.onMedia
            ? p.textPrimary
            : p.textMuted,
      ),
    );
    if (widget.onMedia) {
      glyph = DecoratedBox(
        decoration: BoxDecoration(
          color: p.mediaPill,
          borderRadius: const BorderRadius.all(
            Radius.circular(StashTokens.radiusLg),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(StashTokens.space1),
          child: glyph,
        ),
      );
    }
    return StashPressable(
      onTap: widget.onChanged == null
          ? null
          : () {
              StashHaptics.light();
              widget.onChanged!(!widget.liked);
            },
      semanticLabel: widget.semanticLabel,
      toggled: widget.liked,
      tooltip: widget.semanticLabel,
      pressScale: StashTokens.pressScale,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.radiusLg),
      ),
      excludeSemantics: true,
      child: glyph,
    );
  }
}
