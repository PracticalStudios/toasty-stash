/// The rules a draft must pass before it is saved (P3.2 / P3.3 / P3.5).
/// Each broken rule is reported on its field (and row, for list fields) so
/// the editor can show the message under the control. Pure; one pass over
/// the draft is O(F·R) for F fields of at most R rows.
library;

import 'edit_fields.dart';
import 'edit_forms.dart';

/// Why a field's value can't be saved.
enum EditIssueCode {
  /// Empty but required.
  required,

  /// Not `YYYY`, `YYYY-MM` or `YYYY-MM-DD`, or not a real date.
  invalidDate,

  /// Not a full `YYYY-MM-DD` date (the server has no partial dates).
  fullDateNeeded,

  /// Not a whole number.
  notWholeNumber,

  /// Not a number.
  notNumber,

  /// Below zero.
  negative,

  /// Not `h:mm:ss`, `m:ss` or seconds.
  invalidDuration,

  /// Not `m:ss.s` or seconds.
  invalidTime,

  /// A marker's end is not after its start.
  endBeforeStart,

  /// A marker time is past the end of its scene.
  pastSceneEnd,

  /// A link with spaces in it.
  invalidLink,

  /// A stash ID row with only one of endpoint / ID filled.
  incompleteStashId,

  /// A custom field with a value but no name.
  missingFieldName,

  /// Two custom fields with the same name.
  duplicateFieldName,

  /// An item linked to itself (parent studio, parent / child tag,
  /// containing / sub group).
  linkedToItself,

  /// A tag both parent and child of this tag.
  parentAndChild,
}

/// One broken rule: on field [key], on list row [row] when set.
class EditIssue {
  const EditIssue(this.key, this.code, {this.row});

  final String key;
  final EditIssueCode code;
  final int? row;

  @override
  bool operator ==(Object other) =>
      other is EditIssue &&
      other.key == key &&
      other.code == code &&
      other.row == row;

  @override
  int get hashCode => Object.hash(key, code, row);

  @override
  String toString() => 'EditIssue($key, ${code.name}, row: $row)';
}

/// What validation needs besides the draft.
class EditRuleContext {
  const EditRuleContext({
    this.itemId,
    this.creating = false,
    this.partialDates = true,
    this.sceneDurationSeconds,
  });

  /// The edited item's id (null while creating), for self-link checks.
  final String? itemId;
  final bool creating;

  /// The server accepts `YYYY` and `YYYY-MM` dates.
  final bool partialDates;

  /// A marker's scene length, when known.
  final double? sceneDurationSeconds;
}

String _s(Object? v) => v == null ? '' : '$v';

List<Map<String, Object?>> _rows(Object? v) => <Map<String, Object?>>[
  if (v is List)
    for (final Object? x in v)
      if (x is Map) x.cast<String, Object?>(),
];

/// Every broken rule of [draft] (draft form), first field first.
List<EditIssue> validateDraft(
  List<EditFieldSpec> fields,
  Map<String, Object?> draft,
  EditRuleContext ctx,
) {
  final List<EditIssue> issues = <EditIssue>[];
  for (final EditFieldSpec f in fields) {
    final Object? v = draft[f.key];
    final bool required = f.required || (ctx.creating && f.requiredOnCreate);
    if (required && _empty(f, v)) {
      issues.add(EditIssue(f.key, EditIssueCode.required));
      continue;
    }
    issues.addAll(_check(f, v, ctx));
  }
  issues.addAll(_crossChecks(fields, draft, ctx));
  return issues;
}

bool _empty(EditFieldSpec f, Object? v) => switch (f.type) {
  EditFieldType.linkOne => v is! Map,
  EditFieldType.linkMany ||
  EditFieldType.textList ||
  EditFieldType.sceneGroups ||
  EditFieldType.groupLinks ||
  EditFieldType.stashIds ||
  EditFieldType.customFields => v is! List || v.isEmpty,
  EditFieldType.toggle => false,
  EditFieldType.rating => v is! num || v <= 0,
  _ => _s(v).trim().isEmpty,
};

Iterable<EditIssue> _check(
  EditFieldSpec f,
  Object? v,
  EditRuleContext ctx,
) sync* {
  final String text = _s(v).trim();
  switch (f.type) {
    case EditFieldType.date:
      if (text.isEmpty) return;
      if (!isValidEditDate(text)) {
        yield EditIssue(f.key, EditIssueCode.invalidDate);
      } else if (!ctx.partialDates && !isValidEditDate(text, partial: false)) {
        yield EditIssue(f.key, EditIssueCode.fullDateNeeded);
      }
    case EditFieldType.wholeNumber:
      if (text.isEmpty) return;
      final int? n = int.tryParse(text);
      if (n == null) {
        yield EditIssue(f.key, EditIssueCode.notWholeNumber);
      } else if (n < 0) {
        yield EditIssue(f.key, EditIssueCode.negative);
      }
    case EditFieldType.decimal:
      if (text.isEmpty) return;
      final double? n = double.tryParse(text);
      if (n == null || n.isNaN || n.isInfinite) {
        yield EditIssue(f.key, EditIssueCode.notNumber);
      } else if (n < 0) {
        yield EditIssue(f.key, EditIssueCode.negative);
      }
    case EditFieldType.duration:
      if (text.isNotEmpty && parseEditDuration(text) == null) {
        yield EditIssue(f.key, EditIssueCode.invalidDuration);
      }
    case EditFieldType.time:
      if (text.isEmpty) return;
      final double? t = parseEditTime(text);
      final double? max = ctx.sceneDurationSeconds;
      if (t == null) {
        yield EditIssue(f.key, EditIssueCode.invalidTime);
      } else if (max != null && max > 0 && t > max) {
        yield EditIssue(f.key, EditIssueCode.pastSceneEnd);
      }
    case EditFieldType.textList:
      if (f.key != 'urls') return;
      final List<Object?> list = v is List ? v : const <Object?>[];
      for (int i = 0; i < list.length; i++) {
        final String s = _s(list[i]).trim();
        if (s.contains(RegExp(r'\s'))) {
          yield EditIssue(f.key, EditIssueCode.invalidLink, row: i);
        }
      }
    case EditFieldType.sceneGroups:
      final List<Map<String, Object?>> rows = _rows(v);
      for (int i = 0; i < rows.length; i++) {
        final String s = _s(rows[i]['index']).trim();
        if (s.isEmpty) continue;
        final int? n = int.tryParse(s);
        if (n == null) {
          yield EditIssue(f.key, EditIssueCode.notWholeNumber, row: i);
        } else if (n < 0) {
          yield EditIssue(f.key, EditIssueCode.negative, row: i);
        }
      }
    case EditFieldType.stashIds:
      final List<Map<String, Object?>> rows = _rows(v);
      for (int i = 0; i < rows.length; i++) {
        final bool endpoint = _s(rows[i]['endpoint']).trim().isNotEmpty;
        final bool id = _s(rows[i]['stash_id']).trim().isNotEmpty;
        if (endpoint != id) {
          yield EditIssue(f.key, EditIssueCode.incompleteStashId, row: i);
        }
      }
    case EditFieldType.customFields:
      final List<Map<String, Object?>> rows = _rows(v);
      final Set<String> names = <String>{};
      for (int i = 0; i < rows.length; i++) {
        final String name = _s(rows[i]['key']).trim();
        final String value = _s(rows[i]['value']).trim();
        if (name.isEmpty) {
          if (value.isNotEmpty) {
            yield EditIssue(f.key, EditIssueCode.missingFieldName, row: i);
          }
          continue;
        }
        if (!names.add(name)) {
          yield EditIssue(f.key, EditIssueCode.duplicateFieldName, row: i);
        }
      }
    case EditFieldType.linkOne:
    case EditFieldType.linkMany:
    case EditFieldType.groupLinks:
      final String? self = ctx.itemId;
      if (self == null || !_selfKinds.contains(f.key)) return;
      final List<Map<String, Object?>> rows = f.type == EditFieldType.linkOne
          ? <Map<String, Object?>>[if (v is Map) v.cast<String, Object?>()]
          : _rows(v);
      for (int i = 0; i < rows.length; i++) {
        if (rows[i]['id'] == self) {
          yield EditIssue(
            f.key,
            EditIssueCode.linkedToItself,
            row: f.type == EditFieldType.linkOne ? null : i,
          );
        }
      }
    case EditFieldType.text:
    case EditFieldType.multiline:
    case EditFieldType.choice:
    case EditFieldType.toggle:
    case EditFieldType.rating:
      return;
  }
}

/// Link fields whose items are of the edited item's own kind.
const Set<String> _selfKinds = <String>{
  'parent_id',
  'parent_ids',
  'child_ids',
  'containing_groups',
  'sub_groups',
};

Iterable<EditIssue> _crossChecks(
  List<EditFieldSpec> fields,
  Map<String, Object?> draft,
  EditRuleContext ctx,
) sync* {
  final Set<String> keys = <String>{
    for (final EditFieldSpec f in fields) f.key,
  };
  if (keys.contains('seconds') && keys.contains('end_seconds')) {
    final double? start = parseEditTime(_s(draft['seconds']));
    final double? end = parseEditTime(_s(draft['end_seconds']));
    if (start != null && end != null && end <= start) {
      yield const EditIssue('end_seconds', EditIssueCode.endBeforeStart);
    }
  }
  if (keys.contains('parent_ids') && keys.contains('child_ids')) {
    final Set<Object?> parents = <Object?>{
      for (final Map<String, Object?> r in _rows(draft['parent_ids'])) r['id'],
    };
    final List<Map<String, Object?>> children = _rows(draft['child_ids']);
    for (int i = 0; i < children.length; i++) {
      if (parents.contains(children[i]['id'])) {
        yield EditIssue('child_ids', EditIssueCode.parentAndChild, row: i);
      }
    }
  }
}
