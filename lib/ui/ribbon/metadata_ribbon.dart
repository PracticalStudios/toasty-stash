import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';

/// One marker on a ribbon or seek bar.
class RibbonMarker {
  const RibbonMarker({required this.position, this.colorIndex = 0, this.label});

  /// 0–1 along the media's duration.
  final double position;

  /// Index into the six-color marker set (prototype `--marker-0..5`), for
  /// marker lists; the ribbon and seek bar draw only gaps (D26).
  final int colorIndex;

  /// Marker name (used by the seek bar's time bubble).
  final String? label;
}

/// Where a ribbon is drawn; picks thickness and track tone.
enum RibbonPlacement {
  /// Bottom edge of a card thumbnail (4 dp).
  card,

  /// Feed media edge, queue and search rows (3 dp).
  feed,

  /// Detail context strip (5 dp).
  strip,
}

/// The metadata ribbon — Stash Champ's signature element (DESIGN-SYSTEM
/// §3; tablet `.ribbon`): resume progress (accent fill) on a track split
/// into chapter segments at each marker by a small transparent gap (D26,
/// YouTube style; no dots or ticks). No markers: one unbroken track.
///
/// * Hidden entirely (zero size) when there is neither progress nor a
///   marker — [isEmpty].
/// * [linked] = a linked card: thicker, brighter track and a glow on the
///   fill (tablet `.mcard.linked`).
/// * Graphical, so it carries [semanticLabel] (caller text such as
///   "Watched 40%, 3 markers").
/// * Mirrors in right-to-left layouts.
/// * Progress above zero never renders under 2% so it stays visible
///   (prototype resume bar rule).
class MetadataRibbon extends StatelessWidget {
  const MetadataRibbon({
    super.key,
    required this.semanticLabel,
    this.progress,
    this.markers = const <RibbonMarker>[],
    this.placement = RibbonPlacement.card,
    this.linked = false,
  });

  /// 0–1 watched fraction; null or 0 = not started.
  final double? progress;
  final List<RibbonMarker> markers;
  final String semanticLabel;
  final RibbonPlacement placement;
  final bool linked;

  /// True when there is nothing to show.
  bool get isEmpty => (progress ?? 0) <= 0 && markers.isEmpty;

  /// Track thickness for this placement and link state.
  double get thickness => linked
      ? StashTokens.ribbonLinked
      : switch (placement) {
          RibbonPlacement.card => StashTokens.ribbonCard,
          RibbonPlacement.feed => StashTokens.ribbonFeed,
          RibbonPlacement.strip => StashTokens.ribbonStrip,
        };

  /// Full painted height: the track only (marker gaps take no height,
  /// D26).
  double get extent => thickness;

  @override
  Widget build(BuildContext context) {
    if (isEmpty) return const SizedBox.shrink();
    final StashPalette p = StashPalette.of(context);
    final double shown = (progress ?? 0) <= 0
        ? 0
        : (progress!.clamp(0.02, 1.0)).toDouble();
    return Semantics(
      container: true,
      image: true,
      label: semanticLabel,
      child: SizedBox(
        height: extent,
        width: double.infinity,
        child: CustomPaint(
          painter: RibbonPainter(
            progress: shown,
            markers: markers,
            thickness: thickness,
            track: linked ? p.ribbonTrackLinked : p.ribbonTrack,
            fill: p.action,
            glow: linked,
            rtl: Directionality.of(context) == TextDirection.rtl,
            rounded: placement == RibbonPlacement.strip,
          ),
        ),
      ),
    );
  }
}

/// Horizontal spans (left, right in pixels) of a bar [width] wide split at
/// each marker by a transparent [gap] (D26 chapter segments). Markers at
/// the ends of the bar, or closer than [gap] to another cut, add no gap.
/// No markers -> one span over the whole bar. O(M log M) for M markers.
List<(double, double)> segmentSpans(
  Iterable<double> positions,
  double width, {
  required double gap,
  bool rtl = false,
}) {
  final List<double> cuts = <double>[
    for (final double t in positions)
      (rtl ? 1 - t.clamp(0.0, 1.0) : t.clamp(0.0, 1.0)) * width,
  ]..sort();
  final List<(double, double)> spans = <(double, double)>[];
  double start = 0;
  for (final double x in cuts) {
    final double left = x - gap / 2;
    final double right = x + gap / 2;
    if (left - start < gap || width - right < gap) continue;
    spans.add((start, left));
    start = right;
  }
  spans.add((start, width));
  return spans;
}

/// Paints a ribbon track at the bottom of its box and the progress fill,
/// both split into chapter segments at the markers by a small transparent
/// gap (D26: never dots or ticks). Exposed for tests.
class RibbonPainter extends CustomPainter {
  RibbonPainter({
    required this.progress,
    required this.markers,
    required this.thickness,
    required this.track,
    required this.fill,
    this.gap = StashTokens.ribbonMarkerGap,
    this.glow = false,
    this.rtl = false,
    this.rounded = false,
  });

  final double progress;
  final List<RibbonMarker> markers;
  final double thickness;
  final Color track;
  final Color fill;

  /// Transparent gap at each marker.
  final double gap;
  final bool glow;
  final bool rtl;
  final bool rounded;

  /// The segments this painter draws for a bar [width] wide.
  List<(double, double)> spansFor(double width) => segmentSpans(
    markers.map((RibbonMarker m) => m.position),
    width,
    gap: gap,
    rtl: rtl,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final double top = size.height - thickness;
    final Radius r = rounded ? Radius.circular(thickness / 2) : Radius.zero;
    final List<(double, double)> spans = spansFor(size.width);
    final Paint trackPaint = Paint()..color = track;
    for (final (double a, double b) in spans) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(a, top, b, size.height), r),
        trackPaint,
      );
    }
    if (progress <= 0) return;
    final double w = progress * size.width;
    final double from = rtl ? size.width - w : 0;
    final double to = rtl ? size.width : w;
    final Paint fillPaint = Paint()..color = fill;
    final Paint? glowPaint = glow
        ? (Paint()
            ..color = fill
            ..maskFilter = const MaskFilter.blur(
              BlurStyle.outer,
              StashTokens.ribbonGlowBlur / 2,
            ))
        : null;
    for (final (double a, double b) in spans) {
      final double left = a < from ? from : a;
      final double right = b > to ? to : b;
      if (right <= left) continue;
      final Rect bar = Rect.fromLTRB(left, top, right, size.height);
      if (glowPaint != null) canvas.drawRect(bar, glowPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(bar, r), fillPaint);
    }
  }

  @override
  bool shouldRepaint(RibbonPainter old) =>
      old.progress != progress ||
      old.markers != markers ||
      old.thickness != thickness ||
      old.track != track ||
      old.fill != fill ||
      old.gap != gap ||
      old.glow != glow ||
      old.rtl != rtl ||
      old.rounded != rounded;
}

/// Ribbon strip — the ribbon plus a compact context line and entity chips
/// (tablet `.ribbon-strip`): scene detail under the hero, Feed side rail,
/// Reels details rail.
///
/// [contextItems] are short caller strings ("Resume 12:04", "3 markers",
/// a studio name) joined by a middle-dot separator; [chips] are usually
/// `ContextChip`s. [linked] adds the accent start edge. When the ribbon has
/// nothing to show only the text and chips remain (DESIGN-SYSTEM §3: hidden
/// entirely when empty).
class RibbonStrip extends StatelessWidget {
  const RibbonStrip({
    super.key,
    required this.ribbon,
    this.contextItems = const <String>[],
    this.chips = const <Widget>[],
    this.linked = false,
  });

  final MetadataRibbon ribbon;
  final List<String> contextItems;
  final List<Widget> chips;
  final bool linked;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextStyle style =
        (Theme.of(context).textTheme.bodySmall ?? const TextStyle()).copyWith(
          color: p.textMuted,
        );
    final List<Widget> rows = <Widget>[
      if (!ribbon.isEmpty) ribbon,
      if (contextItems.isNotEmpty)
        Wrap(
          spacing: StashTokens.space1,
          runSpacing: StashTokens.space1,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            for (int i = 0; i < contextItems.length; i++) ...<Widget>[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: StashTokens.space1 / 2,
                  ),
                  child: SizedBox.square(
                    dimension: StashTokens.space1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.textMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              Text(contextItems[i], style: style),
            ],
          ],
        ),
      if (chips.isNotEmpty)
        Wrap(
          spacing: StashTokens.space1,
          runSpacing: 0,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: chips,
        ),
    ];
    Widget strip = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < rows.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: StashTokens.space2),
          rows[i],
        ],
      ],
    );
    if (linked) {
      strip = DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: p.action, width: StashTokens.linkedEdge),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: StashTokens.space3),
          child: strip,
        ),
      );
    }
    return strip;
  }
}
