import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/entity_detail.dart';
import 'entity_format.dart';
import 'entity_detail_layout.dart';

/// One label / value pair; announced as one node.
class EntityFact {
  const EntityFact(
    this.label,
    this.value, {
    this.onTap,
    this.hint,
    this.spoken,
  });
  final String label;
  final String value;
  final VoidCallback? onTap;
  final String? hint;

  /// What a screen reader says for [value] when it differs (D240).
  final String? spoken;
}

/// Label / value rows (prototype `.kv`). Labels take a fixed share of the
/// width and both sides wrap, so nothing clips at 200% text.
class EntityFactList extends StatelessWidget {
  const EntityFactList({super.key, required this.facts});

  final List<EntityFact> facts;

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
        for (final EntityFact f in facts)
          if (f.value.isNotEmpty) _row(f, label, value, p),
      ],
    );
  }

  Widget _valueText(EntityFact f, TextStyle value, StashPalette p) {
    final Widget text = Text(
      f.value,
      style: f.onTap == null ? value : value.copyWith(color: p.link),
    );
    final String? spoken = f.spoken;
    return spoken == null ? text : Spoken(label: spoken, child: text);
  }

  Widget _row(EntityFact f, TextStyle label, TextStyle value, StashPalette p) {
    final Widget row = Padding(
      padding: const EdgeInsets.symmetric(vertical: StashTokens.space1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: EntityDetailLayout.kvLabelFlex,
            child: Text(f.label, style: label),
          ),
          const SizedBox(width: StashTokens.space3),
          Expanded(
            flex: EntityDetailLayout.kvValueFlex,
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

/// Key facts per kind (prototype attribute tables).
List<EntityFact> entityKeyFacts(
  AppLocalizations l,
  EntityDetail d, {
  DateTime? now,
}) {
  switch (d) {
    case PerformerEntity(:final PerformerDetail detail):
      final PerformerCard c = detail.card;
      return <EntityFact>[
        EntityFact(
          l.entityGender,
          c.gender == null ? '' : EntityFormat.gender(l, c.gender!),
        ),
        if (c.birthdate != null)
          EntityFact(
            l.entityBirthdate,
            EntityFormat.birthdate(
              l,
              c.birthdate!,
              death: c.deathDate,
              now: now,
            ),
          ),
        if (c.deathDate != null)
          EntityFact(
            l.entityDeathDate,
            EntityFormat.partialDate(l, c.deathDate!),
          ),
        EntityFact(l.entityCountry, c.country ?? ''),
        EntityFact(l.entityEthnicity, detail.ethnicity ?? ''),
        EntityFact(l.entityHairColor, detail.hairColor ?? ''),
        EntityFact(l.entityEyeColor, detail.eyeColor ?? ''),
        if (detail.heightCm != null && detail.heightCm! > 0)
          EntityFact(
            l.entityHeight,
            l.entityCentimeters(EntityFormat.number(l, detail.heightCm!)),
          ),
        if (detail.weightKg != null && detail.weightKg! > 0)
          EntityFact(
            l.entityWeight,
            l.entityKilograms(EntityFormat.number(l, detail.weightKg!)),
          ),
        EntityFact(l.entityMeasurements, detail.measurements ?? ''),
        EntityFact(l.entityFakeTits, detail.fakeTits ?? ''),
        if (detail.penisLengthCm != null && detail.penisLengthCm! > 0)
          EntityFact(
            l.entityPenisLength,
            l.entityCentimeters(EntityFormat.number(l, detail.penisLengthCm!)),
          ),
        if (detail.circumcised != null)
          EntityFact(
            l.entityCircumcised,
            EntityFormat.circumcised(l, detail.circumcised!),
          ),
        EntityFact(
          l.entityCareer,
          EntityFormat.career(l, detail.careerStart, detail.careerEnd) ?? '',
          spoken: EntityFormat.careerSpoken(
            l,
            detail.careerStart,
            detail.careerEnd,
          ),
        ),
        EntityFact(l.entityTattoos, detail.tattoos ?? ''),
        EntityFact(l.entityPiercings, detail.piercings ?? ''),
      ];
    case StudioEntity(:final StudioDetail detail):
      return <EntityFact>[
        EntityFact(l.entityParentStudio, detail.card.parent?.name ?? ''),
        EntityFact(
          l.entityChildStudios,
          detail.children.map((EntityRef r) => r.name).join(', '),
        ),
        EntityFact(
          l.browseKindScenes,
          _countWithChildren(l, detail.card.sceneCount, detail.sceneCountAll),
        ),
        EntityFact(
          l.browseKindImages,
          _countWithChildren(l, detail.card.imageCount, detail.imageCountAll),
        ),
        EntityFact(
          l.browseKindGalleries,
          _countWithChildren(
            l,
            detail.card.galleryCount,
            detail.galleryCountAll,
          ),
        ),
        EntityFact(
          l.browseKindPerformers,
          _countWithChildren(
            l,
            detail.card.performerCount,
            detail.performerCountAll,
          ),
        ),
        EntityFact(
          l.browseKindGroups,
          _countWithChildren(l, detail.card.groupCount, detail.groupCountAll),
        ),
      ];
    case TagEntity(:final TagDetail detail):
      final TagCard c = detail.card;
      return <EntityFact>[
        EntityFact(
          l.entityParentTags,
          detail.parents.map((EntityRef r) => r.name).join(', '),
        ),
        EntityFact(
          l.entityChildTags,
          detail.children.map((EntityRef r) => r.name).join(', '),
        ),
        EntityFact(
          l.browseKindScenes,
          _countWithChildren(l, c.sceneCount, detail.sceneCountAll),
        ),
        EntityFact(
          l.browseKindMarkers,
          _countWithChildren(l, c.sceneMarkerCount, detail.sceneMarkerCountAll),
        ),
        EntityFact(
          l.browseKindImages,
          _countWithChildren(l, c.imageCount, detail.imageCountAll),
        ),
        EntityFact(
          l.browseKindGalleries,
          _countWithChildren(l, c.galleryCount, detail.galleryCountAll),
        ),
        EntityFact(
          l.browseKindPerformers,
          _countWithChildren(l, c.performerCount, detail.performerCountAll),
        ),
        EntityFact(
          l.browseKindStudios,
          _countWithChildren(l, c.studioCount, detail.studioCountAll),
        ),
        EntityFact(
          l.browseKindGroups,
          _countWithChildren(l, c.groupCount, detail.groupCountAll),
        ),
      ];
    case GroupEntity(:final GroupDetail detail):
      final GroupCard c = detail.card;
      return <EntityFact>[
        EntityFact(l.sceneFieldDirector, c.director ?? ''),
        if ((c.durationSeconds ?? 0) > 0)
          EntityFact(
            l.entityDuration,
            EntityFormat.duration(c.durationSeconds!.toDouble()),
          ),
        if (c.date != null)
          EntityFact(l.sceneFieldDate, EntityFormat.partialDate(l, c.date!)),
        EntityFact(l.entityStudio, c.studio?.name ?? ''),
        EntityFact(
          l.browseKindScenes,
          _countWithChildren(l, c.sceneCount, detail.sceneCountAll),
        ),
        EntityFact(
          l.browseKindPerformers,
          _countWithChildren(l, c.performerCount, detail.performerCountAll),
        ),
        EntityFact(
          l.entitySubGroups,
          detail.subGroups.isEmpty
              ? ''
              : EntityFormat.number(l, detail.subGroups.length),
        ),
      ];
    case MarkerEntity(:final SceneMarkerDetail detail):
      final SceneMarkerCard m = detail.card;
      final double? end = m.endSeconds;
      return <EntityFact>[
        EntityFact(
          l.browseKindScene,
          detail.scene.displayTitle.isEmpty
              ? l.sceneUntitled
              : detail.scene.displayTitle,
        ),
        EntityFact(l.entityStart, EntityFormat.duration(m.seconds)),
        EntityFact(
          l.entityEnd,
          end == null || end <= m.seconds ? '' : EntityFormat.duration(end),
        ),
        EntityFact(
          l.entityDuration,
          end == null || end <= m.seconds
              ? ''
              : EntityFormat.duration(end - m.seconds),
        ),
        EntityFact(l.entityPrimaryTag, m.primaryTag.name),
        EntityFact(
          l.entityTags,
          m.tags.map((EntityRef r) => r.name).join(', '),
        ),
      ];
  }
}

/// "3" or "3 (5 with children)" when child entities add more.
String _countWithChildren(AppLocalizations l, int own, int all) {
  if (own == 0 && all == 0) return '';
  return all > own
      ? l.entityCountWithChildren(
          EntityFormat.number(l, own),
          EntityFormat.number(l, all),
        )
      : EntityFormat.number(l, own);
}

/// Ignore auto-tag, created / updated and id (prototype "More").
List<EntityFact> entityMoreFacts(AppLocalizations l, EntityDetail d) {
  final (bool? ignore, DateTime? created, DateTime? updated) = switch (d) {
    PerformerEntity(:final PerformerDetail detail) => (
      detail.ignoreAutoTag,
      detail.card.createdAt,
      detail.card.updatedAt,
    ),
    StudioEntity(:final StudioDetail detail) => (
      detail.ignoreAutoTag,
      detail.card.createdAt,
      detail.card.updatedAt,
    ),
    TagEntity(:final TagDetail detail) => (
      detail.ignoreAutoTag,
      detail.card.createdAt,
      detail.card.updatedAt,
    ),
    GroupEntity(:final GroupDetail detail) => (
      null,
      detail.card.createdAt,
      detail.card.updatedAt,
    ),
    MarkerEntity(:final SceneMarkerDetail detail) => (
      null,
      detail.card.createdAt,
      detail.card.updatedAt,
    ),
  };
  return <EntityFact>[
    if (ignore != null)
      EntityFact(l.entityIgnoreAutoTag, ignore ? l.entityYes : l.entityNo),
    if (created != null)
      EntityFact(l.sceneFieldAdded, EntityFormat.dateTime(l, created)),
    if (updated != null)
      EntityFact(l.sceneFieldUpdated, EntityFormat.dateTime(l, updated)),
    EntityFact(l.entityId, d.id),
  ];
}

/// URLs of the entity (copy on tap).
List<String> entityUrls(EntityDetail d) => switch (d) {
  PerformerEntity(:final PerformerDetail detail) => detail.urls,
  StudioEntity(:final StudioDetail detail) => detail.urls,
  GroupEntity(:final GroupDetail detail) => detail.urls,
  _ => const <String>[],
};

List<StashIdLink> entityStashIds(EntityDetail d) => switch (d) {
  PerformerEntity(:final PerformerDetail detail) => detail.stashIds,
  StudioEntity(:final StudioDetail detail) => detail.stashIds,
  TagEntity(:final TagDetail detail) => detail.stashIds,
  _ => const <StashIdLink>[],
};

Map<String, dynamic> entityCustomFields(EntityDetail d) => switch (d) {
  PerformerEntity(:final PerformerDetail detail) => detail.customFields,
  StudioEntity(:final StudioDetail detail) => detail.customFields,
  TagEntity(:final TagDetail detail) => detail.customFields,
  GroupEntity(:final GroupDetail detail) => detail.customFields,
  MarkerEntity() => const <String, dynamic>{},
};

/// Description / details / synopsis text, trimmed; null when empty.
String? entityAbout(EntityDetail d) {
  final String? raw = switch (d) {
    PerformerEntity(:final PerformerDetail detail) => detail.details,
    StudioEntity(:final StudioDetail detail) => detail.details,
    TagEntity(:final TagDetail detail) => detail.card.description,
    GroupEntity(:final GroupDetail detail) => detail.synopsis,
    MarkerEntity() => null,
  };
  final String t = (raw ?? '').trim();
  return t.isEmpty ? null : t;
}
