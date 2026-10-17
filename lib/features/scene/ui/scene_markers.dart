import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'scene_format.dart';
import 'scene_detail_layout.dart';

/// Marker rows: colour dot, title with primary tag, time. Tapping a row
/// opens the player at the marker (seek target).
class SceneMarkerList extends StatelessWidget {
  const SceneMarkerList({
    super.key,
    required this.detail,
    required this.actions,
  });

  final SceneDetail detail;
  final SceneDetailActions actions;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    if (detail.markers.isEmpty) {
      return Text(
        l.sceneNoMarkers,
        style: (t.bodySmall ?? const TextStyle()).copyWith(color: p.textMuted),
      );
    }
    final List<SceneMarkerCard> sorted =
        List<SceneMarkerCard>.of(detail.markers)..sort(
          (SceneMarkerCard a, SceneMarkerCard b) =>
              a.seconds.compareTo(b.seconds),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final SceneMarkerCard m in sorted)
          StashPressable(
            key: ValueKey<String>('scene-marker-${m.id}'),
            semanticLabel: l.sceneMarkerSemantic(
              m.displayTitle,
              SceneFormat.markerTimeSpoken(l, m),
            ),
            semanticHint: l.sceneMarkerHint,
            excludeSemantics: true,
            pressScale: StashTokens.pressScaleRow,
            borderRadius: const BorderRadius.all(
              Radius.circular(StashTokens.radiusMd),
            ),
            onTap: () => actions.play(m.seconds),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space2,
                vertical: StashTokens.space3,
              ),
              child: Row(
                children: <Widget>[
                  SizedBox.square(
                    dimension: SceneDetailLayout.markerDot,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.marker(SceneFormat.markerColor(m)),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: StashTokens.space3),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          TextSpan(text: m.displayTitle),
                          if (m.primaryTag.name.isNotEmpty &&
                              m.primaryTag.name != m.displayTitle)
                            TextSpan(
                              text: ' · ${m.primaryTag.name}',
                              style: TextStyle(color: p.textMuted),
                            ),
                        ],
                      ),
                      style: t.bodyMedium,
                    ),
                  ),
                  const SizedBox(width: StashTokens.space2),
                  Text(
                    SceneFormat.markerTime(l, m),
                    style: (t.labelMedium ?? const TextStyle()).copyWith(
                      color: p.textMuted,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  const SizedBox(width: StashTokens.space1),
                  Icon(
                    Icons.play_arrow_rounded,
                    size: StashTokens.iconXs,
                    color: p.textMuted,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Markers tab timeline: marker ranges above the ribbon.
class SceneMarkerTimeline extends StatelessWidget {
  const SceneMarkerTimeline({super.key, required this.detail});

  final SceneDetail detail;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final double? dur = detail.card.durationSeconds;
    final List<SceneMarkerCard> spans = <SceneMarkerCard>[
      for (final SceneMarkerCard m in detail.markers)
        if (m.endSeconds != null && m.endSeconds! > m.seconds) m,
    ];
    final MetadataRibbon ribbon = MetadataRibbon(
      progress: SceneFormat.progress(detail.card),
      markers: SceneFormat.ribbonMarkers(detail.markers, dur),
      semanticLabel: SceneFormat.ribbonLabel(l, detail),
      placement: RibbonPlacement.strip,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (dur != null && dur > 0 && spans.isNotEmpty)
          ExcludeSemantics(
            child: SizedBox(
              height: SceneDetailLayout.markerSpanHeight,
              child: CustomPaint(
                painter: _SpanPainter(
                  spans: <(double, double, Color)>[
                    for (final SceneMarkerCard m in spans)
                      (
                        m.seconds / dur,
                        m.endSeconds! / dur,
                        p.marker(SceneFormat.markerColor(m)),
                      ),
                  ],
                  rtl: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
          ),
        if (!ribbon.isEmpty) ...<Widget>[
          const SizedBox(height: StashTokens.space1),
          ribbon,
        ],
      ],
    );
  }
}

class _SpanPainter extends CustomPainter {
  _SpanPainter({required this.spans, required this.rtl});

  final List<(double, double, Color)> spans;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (double a, double b, Color c) in spans) {
      final double x0 = a.clamp(0.0, 1.0) * size.width;
      final double x1 = b.clamp(0.0, 1.0) * size.width;
      final Rect r = rtl
          ? Rect.fromLTRB(size.width - x1, 0, size.width - x0, size.height)
          : Rect.fromLTRB(x0, 0, x1, size.height);
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, Radius.circular(size.height / 2)),
        Paint()..color = c,
      );
    }
  }

  @override
  bool shouldRepaint(_SpanPainter old) => old.spans != spans || old.rtl != rtl;
}
