/// "For you" as a Home Sort option (owner 2026-12-01; plan
/// HOME-PARITY-AND-FORYOU-SORT.md section 2.2, the plugin's
/// `src/home/foryouSort.ts` is the reference): which rows offer it, and the
/// pick key it is remembered under. Pure: no storage, no network.
///
/// The rule: a row gets the For you sort when it lists scenes or galleries
/// and its order is not the point of the row, meaning its STORED sort is
/// not a time order, or it narrows the library with a content filter or
/// text. The check uses the stored sort, never the current pick, so the
/// Sort window shows the same entries whatever is picked.
library;

import '../../browse/domain/criterion.dart';
import '../../browse/domain/criterion_modifier.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/domain/sort.dart' show forYouSortKey;
import 'home_rows.dart';

export '../../browse/domain/sort.dart' show forYouSortKey;

/// Kinds the For you engine can rank (it scores scenes and galleries only).
const Set<BrowseKind> forYouSortKinds = <BrowseKind>{
  BrowseKind.scene,
  BrowseKind.gallery,
};

/// Sorts that are a time order: a row stored with one of these is "about"
/// its order.
const Set<String> forYouTimeSorts = <String>{
  'date',
  'created_at',
  'updated_at',
  'last_played_at',
  'last_o_at',
  'file_mod_time',
  'resume_time',
};

/// Criteria that do not say what the row is about (time and play
/// history): they never count as a content filter.
const Set<String> forYouHistoryFields = <String>{
  'date',
  'created_at',
  'updated_at',
  'last_played_at',
  'last_o_at',
  'file_mod_time',
  'resume_time',
  'play_count',
  'play_duration',
  'o_counter',
};

/// The pick is the For you sort.
bool isForYouSortKey(String key) => key == forYouSortKey;

/// Whether [c] carries a value the server would use (the plugin's
/// `criterionHasValue`): a null check counts for the text, id, number, date, enum,
/// phash and stash id criteria; an empty text, an empty id list, a number or date with no
/// value and an empty enum list do not. Current behavior: a
/// `StringValueCriterion` (has_markers) ignores the modifier, so
/// `has_markers: IS_NULL` does not count (pinned in empty_value_rule_test).
/// Open product question for the owner: whether it should count.
bool _hasValue(Criterion c) {
  bool nullCheck(CriterionModifier? m) => m != null && m.isNullCheck;
  switch (c) {
    case UnsupportedCriterion():
      return false;
    case StringCriterion():
      return nullCheck(c.modifier) || (c.value != null && c.value != '');
    case NumberCriterion():
      return nullCheck(c.modifier) || c.value != null;
    case DateCriterion():
      return nullCheck(c.modifier) || (c.value != null && c.value != '');
    case BooleanCriterion():
      return true;
    case StringValueCriterion():
      return c.value != null && c.value != '';
    case IdsCriterion():
      return nullCheck(c.modifier) ||
          (c.items != null && c.items!.isNotEmpty) ||
          (c.excluded != null && c.excluded!.isNotEmpty);
    case ResolutionCriterion():
      return c.label != '';
    case EnumListCriterion():
      return nullCheck(c.modifier) || c.labels.isNotEmpty;
    case DuplicationCriterion():
      return c.hasValue && c.value != null;
    case PhashDistanceCriterion():
      return nullCheck(c.modifier) || (c.value != null && c.value != '');
    case StashIdCriterion():
      return nullCheck(c.modifier) ||
          c.endpoint != null ||
          (c.stashIds != null && c.stashIds!.isNotEmpty);
    case CustomFieldsCriterion():
      return c.fields.any(
        (CustomFieldValue f) =>
            nullCheck(f.modifier) || (f.value != null && f.value!.isNotEmpty),
      );
    case FingerprintsCriterion():
      return c.raw.isNotEmpty;
    case SubFilterCriterion():
      return c.filter.criteria.any(_hasValue);
  }
}

/// A criterion the server would use: supported, with a value, and producing
/// a query part. A nested AND / OR / NOT or related-entity group counts by
/// what is inside it.
bool _contributes(Criterion c) {
  if (c is SubFilterCriterion) return c.filter.criteria.any(_contributes);
  return c.isSupported && _hasValue(c) && c.toGraphQL() != null;
}

/// [ownLevel]: the criteria belong to the row's own scene or gallery (a
/// logical AND / OR / NOT group keeps the level). Inside a related-entity
/// filter (performers_filter, studios_filter...) a field such as play_count
/// is a content filter on that entity, not the row's own history.
bool _hasContentCriterion(Iterable<Criterion> criteria, {bool ownLevel = true}) {
  for (final Criterion c in criteria) {
    if (c is SubFilterCriterion) {
      if (_hasContentCriterion(
        c.filter.criteria,
        ownLevel: ownLevel && c.isLogical,
      )) {
        return true;
      }
    } else if ((!ownLevel || !forYouHistoryFields.contains(c.id)) &&
        _contributes(c)) {
      return true;
    }
  }
  return false;
}

/// The row has a text query or a criterion with a value that is not a
/// history field.
bool homeRowNarrows(HomeRowSpec row) =>
    row.query.trimmedQ != null ||
    _hasContentCriterion(row.query.filter.criteria);

/// Whether [row]'s Sort window offers For you: scenes and galleries only;
/// a time-ordered row only when it narrows the library.
bool allowsForYouSort(HomeRowSpec row) {
  if (!forYouSortKinds.contains(row.kind)) return false;
  return !forYouTimeSorts.contains(row.query.sort.key) || homeRowNarrows(row);
}
