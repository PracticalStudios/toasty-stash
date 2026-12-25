import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/edit_kinds.dart';
import '../../browse/ui/browse_strings.dart';
import '../../entities/ui/entity_format.dart';
import '../data/edit_source.dart';
import '../domain/bulk_fields.dart';
import '../domain/edit_fields.dart';
import '../domain/edit_validation.dart';

export '../domain/edit_kinds.dart';

/// Text of the editors, pickers and delete confirmations.
abstract final class EditStrings {
  /// "performer", "scene", ...
  static String kind(AppLocalizations l, EditEntity k) =>
      BrowseStrings.kindOne(l, browseKindOf(k)).toLowerCase();

  /// "performers", "scenes", ...
  static String kinds(AppLocalizations l, EditEntity k) =>
      BrowseStrings.kindPlural(l, browseKindOf(k)).toLowerCase();

  /// A number as the app writes it ("1,234").
  static String number(AppLocalizations l, int n) => BrowseStrings.number(l, n);

  /// "1 scene", "12 scenes", ...
  static String count(AppLocalizations l, EditEntity k, int n) =>
      l.editCountItems(n, number(l, n), kind(l, k), kinds(l, k));

  /// Why a write failed, in plain words for "Couldn't save: {reason}" and
  /// the bulk reason lines. The server's own validation text is kept (it
  /// names the field); transport details never reach the user (O-F14),
  /// and an unreachable server reads as a plain failure (D57.7–8).
  static String failureReason(AppLocalizations l, Failure f) => switch (f) {
    TimeoutFailure() => l.failureReasonTimeout,
    StashBlockedFailure(block: StashBlock.publicAccess) =>
      l.stashPublicBlockedTitle,
    StashBlockedFailure() => l.stashUntrustedProxyTitle,
    AuthFailure() || ForbiddenFailure() => l.failureReasonDenied,
    // Review L2: the proxy in front of the server said no, not Stash.
    ProxyFailure() => l.failureReasonProxy,
    StaleEditFailure() => l.failureReasonChanged,
    GraphQLValidationFailure(:final String message) ||
    PartialDataFailure(:final String message) when message.isNotEmpty =>
      message,
    _ => l.failureReasonGeneric,
  };

  /// [failureReason] as a sentence, for the body of an error block.
  static String failureMessage(AppLocalizations l, Failure f) {
    final String r = failureReason(l, f);
    return r.isEmpty ? r : '${r[0].toUpperCase()}${r.substring(1)}.';
  }

  /// Label of a bulk change.
  static String bulkMode(AppLocalizations l, BulkMode m) => switch (m) {
    BulkMode.leave => l.editBulkModeLeave,
    BulkMode.set => l.editBulkModeSet,
    BulkMode.clear => l.editBulkModeClear,
    BulkMode.add => l.editBulkModeAdd,
    BulkMode.remove => l.editBulkModeRemove,
  };

  static String section(AppLocalizations l, EditSection s) => switch (s) {
    EditSection.basics => l.editSectionBasics,
    EditSection.appearance => l.editSectionAppearance,
    EditSection.career => l.editSectionCareer,
    EditSection.people => l.editSectionPeople,
    EditSection.tags => l.editSectionTags,
    EditSection.relations => l.editSectionRelations,
    EditSection.links => l.editSectionLinks,
    EditSection.stashIds => l.editSectionStashIds,
    EditSection.customFields => l.editSectionCustomFields,
    EditSection.notes => l.editSectionNotes,
  };

  /// Label of field [key] (server input name).
  static String field(AppLocalizations l, String key) => switch (key) {
    'title' => l.editFieldTitle,
    'code' => l.editFieldCode,
    'date' => l.editFieldDate,
    'director' => l.editFieldDirector,
    'rating100' => l.editFieldRating,
    'organized' => l.editFieldOrganized,
    'studio_id' => l.editFieldStudio,
    'performer_ids' => l.editFieldPerformers,
    'tag_ids' => l.editFieldTags,
    'groups' || 'group_ids' => l.editFieldGroups,
    'gallery_ids' => l.editFieldGalleries,
    'scene_ids' => l.editFieldScenes,
    'urls' => l.editFieldUrls,
    'stash_ids' => l.editFieldStashIds,
    'custom_fields' => l.editFieldCustomFields,
    'details' => l.editFieldDetails,
    'name' => l.editFieldName,
    'disambiguation' => l.editFieldDisambiguation,
    'alias_list' || 'aliases' => l.editFieldAliases,
    'gender' => l.editFieldGender,
    'birthdate' => l.editFieldBirthdate,
    'death_date' => l.editFieldDeathDate,
    'country' => l.editFieldCountry,
    'ethnicity' => l.editFieldEthnicity,
    'favorite' => l.editFieldFavorite,
    'ignore_auto_tag' => l.editFieldIgnoreAutoTag,
    'hair_color' => l.editFieldHairColor,
    'eye_color' => l.editFieldEyeColor,
    'height_cm' => l.editFieldHeight,
    'weight' => l.editFieldWeight,
    'measurements' => l.editFieldMeasurements,
    'fake_tits' => l.editFieldFakeTits,
    'penis_length' => l.editFieldPenisLength,
    'circumcised' => l.editFieldCircumcised,
    'tattoos' => l.editFieldTattoos,
    'piercings' => l.editFieldPiercings,
    'career_start' => l.editFieldCareerStart,
    'career_end' => l.editFieldCareerEnd,
    'parent_id' => l.editFieldParentStudio,
    'sort_name' => l.editFieldSortName,
    'parent_ids' => l.editFieldParentTags,
    'child_ids' => l.editFieldChildTags,
    'description' => l.editFieldDescription,
    'duration' => l.editFieldDuration,
    'containing_groups' => l.editFieldContainingGroups,
    'sub_groups' => l.editFieldSubGroups,
    'synopsis' => l.editFieldSynopsis,
    'photographer' => l.editFieldPhotographer,
    'seconds' => l.editFieldStart,
    'end_seconds' => l.editFieldEnd,
    'primary_tag_id' => l.editFieldPrimaryTag,
    _ => key,
  };

  /// Display name of a choice value (gender, circumcision).
  static String choice(AppLocalizations l, String key, String wire) =>
      key == 'circumcised'
      ? EntityFormat.circumcised(l, wire)
      : BrowseStrings.gender(l, wire);

  static String issue(AppLocalizations l, EditIssueCode c) => switch (c) {
    EditIssueCode.required => l.editIssueRequired,
    EditIssueCode.invalidDate => l.editIssueInvalidDate,
    EditIssueCode.fullDateNeeded => l.editIssueFullDate,
    EditIssueCode.notWholeNumber => l.editIssueWholeNumber,
    EditIssueCode.notNumber => l.editIssueNumber,
    EditIssueCode.negative => l.editIssueNegative,
    EditIssueCode.invalidDuration => l.editIssueDuration,
    EditIssueCode.invalidTime => l.editIssueTime,
    EditIssueCode.endBeforeStart => l.editIssueEndBeforeStart,
    EditIssueCode.pastSceneEnd => l.editIssuePastEnd,
    EditIssueCode.invalidLink => l.editIssueLink,
    EditIssueCode.incompleteStashId => l.editIssueStashId,
    EditIssueCode.missingFieldName => l.editIssueFieldName,
    EditIssueCode.duplicateFieldName => l.editIssueDuplicateName,
    EditIssueCode.linkedToItself => l.editIssueSelf,
    EditIssueCode.parentAndChild => l.editIssueParentAndChild,
  };

  /// The add-row button of a list field.
  static String addRow(AppLocalizations l, EditFieldSpec f) => switch (f.type) {
    EditFieldType.textList when f.key == 'urls' => l.editAddLink,
    EditFieldType.textList => l.editAddAlias,
    EditFieldType.stashIds => l.editAddStashId,
    EditFieldType.customFields => l.editAddCustomField,
    _ => l.editAdd,
  };
}
