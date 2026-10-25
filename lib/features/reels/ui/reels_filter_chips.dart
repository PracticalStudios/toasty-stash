/// Chips of the Reels Filter window that carry a mark (D229, D253; mockups
/// `mockups/decisions/reels-filter-demo-2.html` and
/// `reels-filter-prototype.html`): a picked performer, studio, group or
/// tag with its kind letter, any other active filter with its row's icon,
/// each with a cross, and "+N more". Same size, corners and colours as the
/// small [StashChip]. The chip added last has an accent ring until the
/// next tap (D253 prototype).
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

  /// The icon of the filter's row (Title, Length, Rating and the rest).
  icon,
}

class ReelsMarkChip extends StatelessWidget {
  const ReelsMarkChip({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    this.mark = ReelsChipMark.none,
    this.letter,
    this.icon,
    this.removable = false,
    this.onRemove,
    this.removeLabel,
    this.selected,
    this.dashed = false,
    this.ring = false,
  }) : assert(mark != ReelsChipMark.letter || letter != null),
       assert(mark != ReelsChipMark.icon || icon != null);

  final String label;
  final String semanticLabel;
  final VoidCallback onTap;
  final ReelsChipMark mark;

  /// The kind letter of [ReelsChipMark.letter].
  final String? letter;

  /// The icon of [ReelsChipMark.icon].
  final IconData? icon;

  /// Draws the cross after the label. Without [onRemove] a tap anywhere
  /// on the chip is [onTap]; with it, the cross removes and the rest of
  /// the chip is [onTap].
  final bool removable;

  /// The cross's own tap (D253: the chip opens its editor, the cross
  /// removes it).
  final VoidCallback? onRemove;

  /// What the screen reader says for the cross.
  final String? removeLabel;

  /// The accent ring of the chip added last (D253).
  final bool ring;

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
  /// Each side is [_side] + [_edge] of padding plus, on a solid edge, the
  /// 1 dp border, which a [Container] adds to its padding: 10 dp, so 20
  /// for both (D253 review: 18 let a tight strip spill onto a third
  /// line). A dashed edge is painted over the chip and adds nothing.
  static double widthFor(
    double textWidth, {
    required bool hasMark,
    required bool removable,
    bool dashed = false,
  }) => math.max(
    StashTokens.minTouchTarget,
    textWidth +
        (hasMark ? markSize + _gap : 0) +
        (removable ? markSize + _gap : 0) +
        2 * (_side + _edge + (dashed ? 0 : _edge)),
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
        if (mark == ReelsChipMark.icon) ...<Widget>[
          Icon(icon, size: markSize, color: markColor),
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
          // The chip says its [semanticLabel]; the cross says its own.
          child: ExcludeSemantics(
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: labelStyle(context, lit: lit),
            ),
          ),
        ),
        if (removable && onRemove == null) ...<Widget>[
          const SizedBox(width: _gap),
          Icon(Icons.close_rounded, size: markSize, color: p.textMuted),
        ],
        if (removable && onRemove != null)
          // The gap and the cross are the cross's own target, as tall as
          // the chip (D253: the rest of the chip opens its editor).
          Semantics(
            button: true,
            label: removeLabel,
            excludeSemantics: true,
            onTap: onRemove,
            child: GestureDetector(
              key: key is ValueKey<String>
                  ? ValueKey<String>('${(key! as ValueKey<String>).value}-x')
                  : null,
              behavior: HitTestBehavior.opaque,
              onTap: onRemove,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: _gap),
                child: Icon(
                  Icons.close_rounded,
                  size: markSize,
                  color: p.textMuted,
                ),
              ),
            ),
          ),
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
    // The ring sits 2 dp outside the edge, so the chip keeps its size.
    final Widget ringed = !ring
        ? visual
        : Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              visual,
              Positioned(
                left: -2,
                top: -2,
                right: -2,
                bottom: -2,
                child: IgnorePointer(
                  child: DecoratedBox(
                    key: const ValueKey<String>('reels-chip-ring'),
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(StashTokens.radiusMd + 2),
                      ),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
    return StashPressable(
      stateLayerScale: lit ? p.filledStateLayerScale : 1,
      onTap: onTap,
      semanticLabel: semanticLabel,
      selected: selected,
      borderRadius: radius,
      excludeSemantics: onRemove == null,
      child: ringed,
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
