/// Small indicators over the video (owner finding O-F10): the
/// press-and-hold "2x" badge and a brief flash for zoom, mute and similar
/// one-off changes ("Zoomed to fill", "Original", "Muted").
///
/// Both are plain shadowed text with an icon, never a box behind the text
/// (D18). Motion: the hold badge pops in over 180 ms (spring) and leaves
/// over 140 ms (MOTION-SPEC §4 Player); the flash fades. Instant under
/// reduced motion.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart';
import 'player_tokens.dart';

List<Shadow> _shadow(StashPalette p) => <Shadow>[
  Shadow(color: p.mediaShadow, blurRadius: StashTokens.mediaShadowBlur * 2),
];

/// One flash; a new [serial] shows it again.
@immutable
class PlayerFlash {
  const PlayerFlash(this.icon, this.text, this.serial);
  final IconData icon;
  final String text;
  final int serial;
}

Widget _badgeContent(BuildContext context, IconData icon, String text) {
  final StashPalette p = StashPalette.of(context);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: p.mediaInk,
            fontWeight: FontWeight.w600,
            shadows: _shadow(p),
          ),
        ),
      ),
      const SizedBox(width: StashTokens.space1),
      Icon(
        icon,
        color: p.mediaInk,
        size: StashTokens.iconMd,
        shadows: _shadow(p),
      ),
    ],
  );
}

/// "2x ▶▶" while the video is held.
class PlayerHoldBadge extends StatelessWidget {
  const PlayerHoldBadge({
    super.key,
    required this.visible,
    required this.text,
    required this.announcement,
  });

  final bool visible;
  final String text;

  /// Read by screen readers when it appears.
  final String announcement;

  @override
  Widget build(BuildContext context) {
    final Duration d = StashMotion.of(
      context,
      visible ? PlayerTokens.badgeIn : PlayerTokens.badgeOut,
    );
    return IgnorePointer(
      child: Semantics(
        liveRegion: visible,
        label: visible ? announcement : null,
        child: ExcludeSemantics(
          child: AnimatedOpacity(
            key: const ValueKey<String>('player-hold-badge'),
            opacity: visible ? 1 : 0,
            duration: d,
            curve: visible ? StashTokens.easeSheet : StashTokens.easeOut,
            child: AnimatedScale(
              scale: visible ? 1 : StashTokens.pressScale,
              duration: d,
              curve: visible ? StashTokens.springPop : StashTokens.easeOut,
              child: _badgeContent(context, Icons.fast_forward_rounded, text),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows [flash] for [PlayerTokens.flashDwell], then fades it out.
class PlayerFlashBadge extends StatefulWidget {
  const PlayerFlashBadge({super.key, required this.flash});

  final PlayerFlash? flash;

  @override
  State<PlayerFlashBadge> createState() => _PlayerFlashBadgeState();
}

class _PlayerFlashBadgeState extends State<PlayerFlashBadge> {
  bool _shown = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.flash != null) _show();
  }

  @override
  void didUpdateWidget(PlayerFlashBadge old) {
    super.didUpdateWidget(old);
    if (widget.flash != null && widget.flash!.serial != old.flash?.serial) {
      _show();
    }
  }

  void _show() {
    _timer?.cancel();
    _shown = true;
    _timer = Timer(PlayerTokens.flashDwell, () {
      if (mounted) setState(() => _shown = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PlayerFlash? f = widget.flash;
    if (f == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: Semantics(
        liveRegion: _shown,
        label: _shown ? f.text : null,
        child: ExcludeSemantics(
          child: AnimatedOpacity(
            key: const ValueKey<String>('player-flash'),
            opacity: _shown ? 1 : 0,
            duration: StashMotion.of(context, StashTokens.durFade),
            curve: _shown ? StashTokens.easeSheet : StashTokens.easeOut,
            child: _badgeContent(context, f.icon, f.text),
          ),
        ),
      ),
    );
  }
}
