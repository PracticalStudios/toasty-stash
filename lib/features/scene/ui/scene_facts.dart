import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'scene_format.dart';
import 'scene_detail_layout.dart';

/// One label / value pair; announced as one node ("Path, /media/x.mp4").
class SceneFact {
  const SceneFact(this.label, this.value, {this.onTap, this.hint, this.spoken});
  final String label;
  final String value;
  final VoidCallback? onTap;
  final String? hint;

  /// What a screen reader says for [value] when it differs (D240).
  final String? spoken;
}

/// Label / value rows (prototype `.kv`). Labels take a fixed share of the
/// width and both sides wrap, so nothing clips at 200% text.
class SceneFactList extends StatelessWidget {
  const SceneFactList({super.key, required this.facts});

  final List<SceneFact> facts;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final TextStyle label = (t.bodySmall ?? const TextStyle()).copyWith(
      color: p.textMuted,
    );
    final TextStyle value = t.bodyMedium ?? const TextStyle();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final SceneFact f in facts)
          if (f.value.isNotEmpty) _row(f, label, value, p),
      ],
    );
  }

  Widget _valueText(SceneFact f, TextStyle value, StashPalette p) {
    final Widget text = Text(
      f.value,
      style: f.onTap == null ? value : value.copyWith(color: p.link),
    );
    final String? spoken = f.spoken;
    return spoken == null ? text : Spoken(label: spoken, child: text);
  }

  Widget _row(SceneFact f, TextStyle label, TextStyle value, StashPalette p) {
    final Widget row = Padding(
      padding: const EdgeInsets.symmetric(vertical: StashTokens.space1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: SceneDetailLayout.kvLabelFlex,
            child: Text(f.label, style: label),
          ),
          const SizedBox(width: StashTokens.space3),
          Expanded(
            flex: SceneDetailLayout.kvValueFlex,
            child: _valueText(f, value, p),
          ),
        ],
      ),
    );
    if (f.onTap != null) {
      return StashPressable(
        semanticLabel: '${f.label}, ${f.spoken ?? f.value}',
        semanticHint: f.hint,
        isLink: true,
        excludeSemantics: true,
        pressScale: StashTokens.pressScaleRow,
        minTarget: const Size(0, StashTokens.minTouchTarget),
        onTap: f.onTap,
        child: row,
      );
    }
    return Semantics(container: true, child: MergeSemantics(child: row));
  }
}

/// Every file of the scene (primary first, marked), then streams and
/// captions.
class SceneFileInfo extends StatelessWidget {
  const SceneFileInfo({super.key, required this.detail});

  final SceneDetail detail;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final List<MediaFileInfo> files = detail.card.files;
    final List<Widget> children = <Widget>[];
    for (int i = 0; i < files.length; i++) {
      final MediaFileInfo f = files[i];
      final String? res = SceneFormat.resolution(f);
      children.add(
        KeyedSubtree(
          key: ValueKey<String>('scene-file-${f.id}'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (i > 0) const SizedBox(height: StashTokens.space4),
              Semantics(
                header: true,
                child: Wrap(
                  spacing: StashTokens.space2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      l.sceneFileTitle(i + 1),
                      style: (t.titleSmall ?? const TextStyle()).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (i == 0)
                      MediaBadge(
                        key: const ValueKey<String>('scene-primary-file'),
                        icon: Icons.star_rounded,
                        label: l.scenePrimaryFile,
                        tone: MediaBadgeTone.action,
                        semanticLabel: l.scenePrimaryFile,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: StashTokens.space1),
              SceneFactList(
                facts: <SceneFact>[
                  SceneFact(l.sceneFilePath, f.path ?? f.basename),
                  if (f.sizeBytes != null)
                    SceneFact(
                      l.sceneFileSize,
                      SceneFormat.bytes(l, f.sizeBytes!),
                    ),
                  if (f.durationSeconds != null && f.durationSeconds! > 0)
                    SceneFact(
                      l.sceneFileDuration,
                      SceneFormat.duration(f.durationSeconds!),
                    ),
                  if (res != null)
                    SceneFact(
                      l.sceneFileResolution,
                      l.sceneFileResolutionValue(f.width, f.height, res),
                      spoken:
                          '${SpokenForms.dimensions(l, f.width, f.height)} ($res)',
                    ),
                  SceneFact(l.sceneFileFormat, f.format ?? ''),
                  SceneFact(l.sceneFileVideoCodec, f.videoCodec ?? ''),
                  SceneFact(l.sceneFileAudioCodec, f.audioCodec ?? ''),
                  if (f.frameRate != null && f.frameRate! > 0)
                    SceneFact(
                      l.sceneFileFrameRate,
                      l.sceneFileFrameRateValue(
                        SceneFormat.number(l, f.frameRate!),
                      ),
                    ),
                  if (f.bitRate != null && f.bitRate! > 0)
                    SceneFact(
                      l.sceneFileBitRate,
                      l.sceneFileBitRateValue(
                        SceneFormat.number(
                          l,
                          (f.bitRate! / 100000).round() / 10,
                        ),
                      ),
                    ),
                  if (f.modTime != null)
                    SceneFact(
                      l.sceneFileModified,
                      SceneFormat.dateTime(l, f.modTime!),
                    ),
                  for (final MapEntry<String, String> fp
                      in f.fingerprints.entries)
                    SceneFact(l.sceneFileFingerprint(fp.key), fp.value),
                ],
              ),
            ],
          ),
        ),
      );
    }
    final List<String> captions = <String>[
      for (final SceneCaption c in detail.captions)
        '${c.languageCode} (${c.captionType})',
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ...children,
        if (detail.streams.isNotEmpty || captions.isNotEmpty) ...<Widget>[
          const SizedBox(height: StashTokens.space4),
          SceneFactList(
            facts: <SceneFact>[
              if (detail.streams.isNotEmpty)
                SceneFact(
                  l.sceneStreams,
                  <String>[
                    for (final SceneStream s in detail.streams)
                      <String>[?s.label, ?s.mimeType].join(' · '),
                  ].join('\n'),
                ),
              if (captions.isNotEmpty)
                SceneFact(l.sceneCaptions, captions.join(', ')),
            ],
          ),
        ],
      ],
    );
  }
}

/// Code, director, date, studio, interactive speed, added / updated.
List<SceneFact> sceneDetailFacts(AppLocalizations l, SceneDetail d) {
  final SceneCard c = d.card;
  return <SceneFact>[
    SceneFact(l.sceneFieldCode, c.code ?? ''),
    SceneFact(l.sceneFieldDirector, d.director ?? ''),
    if (c.date != null)
      SceneFact(l.sceneFieldDate, SceneFormat.partialDate(l, c.date!)),
    SceneFact(l.sceneFieldStudio, c.studio?.name ?? ''),
    if (c.interactive && d.interactiveSpeed != null)
      SceneFact(
        l.sceneFieldInteractive,
        SceneFormat.number(l, d.interactiveSpeed!),
      ),
    SceneFact(l.sceneFieldAdded, SceneFormat.dateTime(l, c.createdAt)),
    SceneFact(l.sceneFieldUpdated, SceneFormat.dateTime(l, c.updatedAt)),
  ];
}

/// Play count, time watched, resume point, last played, O-count and the
/// play / O dates.
List<SceneFact> sceneHistoryFacts(AppLocalizations l, SceneDetail d) {
  final SceneCard c = d.card;
  List<DateTime> newestFirst(List<DateTime> v) =>
      List<DateTime>.of(v)..sort((DateTime a, DateTime b) => b.compareTo(a));
  return <SceneFact>[
    SceneFact(l.sceneHistoryPlayCount, SceneFormat.number(l, c.playCount)),
    SceneFact(
      l.sceneHistoryPlayDuration,
      SceneFormat.duration(c.playDurationSeconds ?? 0),
    ),
    SceneFact(
      l.sceneHistoryResume,
      (c.resumeTimeSeconds ?? 0) > 0
          ? SceneFormat.duration(c.resumeTimeSeconds!)
          : l.sceneNotStarted,
    ),
    SceneFact(
      l.sceneHistoryLastPlayed,
      c.lastPlayedAt == null
          ? l.sceneHistoryNever
          : SceneFormat.dateTime(l, c.lastPlayedAt!),
    ),
    SceneFact(l.sceneHistoryOCount, SceneFormat.number(l, c.oCounter)),
    if (d.playHistory.isNotEmpty)
      SceneFact(
        l.sceneHistoryPlays,
        newestFirst(d.playHistory)
            .map((DateTime t) => SceneFormat.dateTime(l, t))
            .join('\n'),
      ),
    if (d.oHistory.isNotEmpty)
      SceneFact(
        l.sceneHistoryOs,
        newestFirst(d.oHistory)
            .map((DateTime t) => SceneFormat.dateTime(l, t))
            .join('\n'),
      ),
  ];
}
