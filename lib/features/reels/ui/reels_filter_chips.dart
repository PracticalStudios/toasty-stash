/// Chips of the Reels Filter window that carry a mark (D229; mockup
/// `mockups/decisions/reels-filter-demo-2.html`): a picked performer,
/// studio, group or tag with its kind letter and a cross, and a saved
/// filter with a bookmark and a dashed edge. Same size, corners and
/// colours as the small [StashChip] next to them.
library;

import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart';

/// What a [ReelsMarkChip] shows before its label.
enum ReelsChipMark {
  /// Nothing (the "+N more" chip).
  none,

  /// A letter in a small circle: the kind of a pick.
  letter,

  /// The Saved bookmark: a saved filter.
  bookmark,
}

class ReelsMarkChip extends StatelessWidget {
  const ReelsMarkChip({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    this.mark = ReelsChipMark.none,
    this.letter,
    this.removable = false,
    this.selected,
    this.dashed = false,
  }) : assert(mark != ReelsChipMark.letter || letter != null);

  final String label;
  final String semanticLabel;
  final VoidCallback onTap;
  final ReelsChipMark mark;

  /// The kind letter of [ReelsChipMark.letter].
  final String? letter;

  /// Draws the cross after the label; a tap removes the chip's item.
  final bool removable;

  /// Lit or not, for a chip that switches something (a pinned saved
  /// filter); null for a chip that is not a switch.
  final bool? selected;

  /// A dashed edge: the chip is a saved filter.
  final bool dashed;

  /// Size of the mark and of the cross.
  static const double markSize = StashTokens.iconXs;

  static const double _gap = StashTokens.space1;
  static const double _side = StashTokens.space2;
  static const double _edge = 1;

  /// Width the chip takes for a label [textWidth] wide (the "Filter by"
  /// section counts its two lines with it): the label, its mark and
  /// cross, the side padding and the edge, at least one touch target.
  static double widthFor(
    double textWidth, {
    required bool hasMark,
    required bool removable,
  }) => math.max(
    StashTokens.minTouchTarget,
    textWidth +
        (hasMark ? markSize + _gap : 0) +
        (removable ? markSize + _gap : 0) +
        2 * (_side + _edge),
  );

  /// The label's text style (also what [widthFor]'s caller measures).
  static TextStyle labelStyle(BuildContext context, {bool lit = false}) {
    final StashPalette p = StashPalette.of(context);
    return (Theme.of(context).textTheme.labelMedium ?? const TextStyle())
        .copyWith(color: lit ? p.onSelected : p.textPrimary);
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final bool lit = selected ?? false;
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusMd),
    );
    final Color edge = lit ? p.selectedBorder : p.outline;
    final Color markColor = lit ? p.selectedIcon : p.textMuted;
    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (mark == ReelsChipMark.letter) ...<Widget>[
          _LetterMark(letter!),
          const SizedBox(width: _gap),
        ],
        if (mark == ReelsChipMark.bookmark) ...<Widget>[
          SavedNavigationIcon(
            selected: lit,
            size: markSize,
            color: markColor,
            classicIcon: lit
                ? Icons.bookmark_rounded
                : Icons.bookmark_outline_rounded,
          ),
          const SizedBox(width: _gap),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: labelStyle(context, lit: lit),
          ),
        ),
        if (removable) ...<Widget>[
          const SizedBox(width: _gap),
          Icon(Icons.close_rounded, size: markSize, color: p.textMuted),
        ],
      ],
    );
    final Widget visual = AnimatedContainer(
      duration: StashMotion.of(context, StashTokens.durState),
      curve: StashTokens.easeEmphasized,
      constraints: const BoxConstraints(minHeight: StashTokens.chipHeightSm),
      padding: const EdgeInsets.symmetric(horizontal: _side + _edge),
      decoration: BoxDecoration(
        color: lit ? p.selectedFill : Colors.transparent,
        borderRadius: radius,
        border: dashed ? null : Border.all(color: edge, width: _edge),
      ),
      foregroundDecoration: dashed
          ? _DashedEdge(color: edge, radius: StashTokens.radiusMd)
          : null,
      child: Center(widthFactor: 1, heightFactor: 1, child: content),
    );
    return StashPressable(
      stateLayerScale: lit ? p.filledStateLayerScale : 1,
      onTap: onTap,
      semanticLabel: semanticLabel,
      selected: selected,
      borderRadius: radius,
      excludeSemantics: true,
      child: visual,
    );
  }
}

/// The kind letter of a pick in a small filled circle (mockup `.kk`). It
/// is a mark like an icon, so it keeps its size at large text.
class _LetterMark extends StatelessWidget {
  const _LetterMark(this.letter);

  final String letter;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Container(
      width: ReelsMarkChip.markSize,
      height: ReelsMarkChip.markSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: p.fillStrong, shape: BoxShape.circle),
      child: Text(
        letter,
        maxLines: 1,
        textScaler: TextScaler.noScaling,
        style: (Theme.of(context).textTheme.labelSmall ?? const TextStyle())
            .copyWith(
              color: p.textPrimary,
              fontSize: ReelsMarkChip.markSize * 0.6,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
      ),
    );
  }
}

/// A dashed rounded edge (a saved filter's chip).
class _DashedEdge extends Decoration {
  const _DashedEdge({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _DashedEdgePainter(this);

  @override
  bool operator ==(Object other) =>
      other is _DashedEdge && other.color == color && other.radius == radius;

  @override
  int get hashCode => Object.hash(color, radius);
}

class _DashedEdgePainter extends BoxPainter {
  _DashedEdgePainter(this.look);

  final _DashedEdge look;

  static const double _dash = 4;
  static const double _space = 3;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final Size? size = configuration.size;
    if (size == null || size.isEmpty) return;
    final Paint paint = Paint()
      ..color = look.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final Path edge = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (offset & size).deflate(0.5),
          Radius.circular(look.radius),
        ),
      );
    for (final PathMetric m in edge.computeMetrics()) {
      for (double at = 0; at < m.length; at += _dash + _space) {
        canvas.drawPath(
          m.extractPath(at, math.min(at + _dash, m.length)),
          paint,
        );
      }
    }
  }
}
