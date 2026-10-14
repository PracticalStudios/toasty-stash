/// The editor's controls (prototype `editors.css` `.ed-field` rows): one
/// row per field with its label, its control and the messages of broken
/// rules. Rows put the label beside short controls on wide windows and
/// above everything on phones and at large text sizes.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../data/edit_source.dart';
import '../domain/edit_fields.dart';
import '../domain/edit_forms.dart';
import '../domain/edit_validation.dart';
import 'edit_strings.dart';
import '../../scene/ui/scene_rating.dart';

part 'edit_field_boxes.dart';

/// Opens a picker for [kind] with [selected] already chosen; returns the
/// new choice (null when cancelled).
typedef EditLinkPicker = Future<List<EditPick>?> Function(
  EditEntity kind,
  List<EditPick> selected, {
  required bool multiple,
  Set<String> exclude,
});

/// Widest the label column gets beside a short control (prototype 38%).
const double _labelShare = 0.38;

/// Below this row width, or at large text, labels sit above controls.
const double _sideBySideMinWidth = 520;

/// One field: label, control, rule messages.
class EditFieldRow extends StatelessWidget {
  const EditFieldRow({
    super.key,
    required this.spec,
    required this.value,
    required this.onChanged,
    required this.issues,
    required this.pickLinks,
    this.enabled = true,
    this.itemId,
    this.partialDates = true,
  });

  final EditFieldSpec spec;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final List<EditIssue> issues;
  final EditLinkPicker pickLinks;
  final bool enabled;

  /// The edited item's id (left out of its own pickers).
  final String? itemId;
  final bool partialDates;

  bool get _short => switch (spec.type) {
    EditFieldType.text ||
    EditFieldType.date ||
    EditFieldType.wholeNumber ||
    EditFieldType.decimal ||
    EditFieldType.duration ||
    EditFieldType.time ||
    EditFieldType.choice ||
    EditFieldType.rating ||
    EditFieldType.linkOne => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String label = EditStrings.field(l, spec.key);
    final bool required = spec.required;
    final List<String> rowless = <String>[
      for (final EditIssue i in issues)
        if (i.row == null) EditStrings.issue(l, i.code),
    ];

    if (spec.type == EditFieldType.toggle) {
      return _RowFrame(
        fieldKey: spec.key,
        child: SwitchListTile(
          key: ValueKey<String>('edit-field-${spec.key}'),
          contentPadding: EdgeInsets.zero,
          title: Text(label, style: t.bodyMedium),
          value: value == true,
          onChanged: enabled ? (bool v) => onChanged(v) : null,
        ),
      );
    }

    final Widget control = _control(context, l, label);
    final Widget labelText = Text(
      required ? '$label *' : label,
      style: t.bodyMedium?.copyWith(color: p.textMuted),
    );
    final Widget messages = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final String m in rowless)
          Padding(
            padding: const EdgeInsets.only(top: StashTokens.space1),
            child: Text(
              m,
              key: ValueKey<String>('edit-issue-${spec.key}'),
              style: t.bodySmall?.copyWith(color: p.dangerInk),
            ),
          ),
      ],
    );

    return _RowFrame(
      fieldKey: spec.key,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final bool large = MediaQuery.textScalerOf(context).scale(10) > 15;
          final bool side =
              _short && !large && box.maxWidth >= _sideBySideMinWidth;
          if (!side) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Semantics(header: false, child: labelText),
                const SizedBox(height: StashTokens.space2),
                control,
                messages,
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: box.maxWidth * _labelShare,
                child: Padding(
                  padding: const EdgeInsets.only(top: StashTokens.space3),
                  child: labelText,
                ),
              ),
              const SizedBox(width: StashTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[control, messages],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String? _rowIssue(AppLocalizations l, int row) {
    for (final EditIssue i in issues) {
      if (i.row == row) return EditStrings.issue(l, i.code);
    }
    return null;
  }

  Widget _control(BuildContext context, AppLocalizations l, String label) {
    final String k = spec.key;
    switch (spec.type) {
      case EditFieldType.text:
        return EditTextBox(
          key: ValueKey<String>('edit-field-$k'),
          value: '${value ?? ''}',
          label: label,
          enabled: enabled,
          onChanged: onChanged,
        );
      case EditFieldType.multiline:
        return EditTextBox(
          key: ValueKey<String>('edit-field-$k'),
          value: '${value ?? ''}',
          label: label,
          enabled: enabled,
          minLines: 3,
          maxLines: 8,
          onChanged: onChanged,
        );
      case EditFieldType.date:
        return _DateBox(
          key: ValueKey<String>('edit-field-$k'),
          value: '${value ?? ''}',
          label: label,
          enabled: enabled,
          partial: partialDates,
          onChanged: onChanged,
        );
      case EditFieldType.wholeNumber:
      case EditFieldType.decimal:
        return EditTextBox(
          key: ValueKey<String>('edit-field-$k'),
          value: '${value ?? ''}',
          label: label,
          enabled: enabled,
          keyboard: TextInputType.numberWithOptions(
            decimal: spec.type == EditFieldType.decimal,
          ),
          onChanged: onChanged,
        );
      case EditFieldType.duration:
        return EditTextBox(
          key: ValueKey<String>('edit-field-$k'),
          value: '${value ?? ''}',
          label: label,
          hint: l.editHintDuration,
          enabled: enabled,
          keyboard: TextInputType.datetime,
          onChanged: onChanged,
        );
      case EditFieldType.time:
        return EditTextBox(
          key: ValueKey<String>('edit-field-$k'),
          value: '${value ?? ''}',
          label: label,
          hint: spec.required ? l.editHintTime : l.editHintOptional,
          enabled: enabled,
          keyboard: TextInputType.datetime,
          onChanged: onChanged,
        );
      case EditFieldType.toggle:
        return const SizedBox.shrink();
      case EditFieldType.rating:
        final int r = value is num ? (value! as num).round() : 0;
        return Wrap(
          key: ValueKey<String>('edit-field-$k'),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            SceneRatingInput(
              controlKey: ValueKey<String>('edit-rating-$k'),
              rating100: r,
              semanticLabel: label,
              onChanged: enabled ? (int v) => onChanged(v) : null,
              enabled: enabled,
            ),
            if (r > 0)
              TextButton(
                key: ValueKey<String>('edit-clear-$k'),
                onPressed: enabled ? () => onChanged(0) : null,
                child: Text(l.editClear),
              ),
          ],
        );
      case EditFieldType.choice:
        final String v = '${value ?? ''}';
        return DropdownButtonFormField<String>(
          key: ValueKey<String>('edit-field-$k'),
          initialValue: spec.choices.contains(v) ? v : '',
          isExpanded: true,
          decoration: const InputDecoration(isDense: true),
          items: <DropdownMenuItem<String>>[
            DropdownMenuItem<String>(value: '', child: Text(l.editNone)),
            for (final String c in spec.choices)
              DropdownMenuItem<String>(
                value: c,
                child: Text(
                  EditStrings.choice(l, k, c),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: enabled ? (String? c) => onChanged(c ?? '') : null,
        );
      case EditFieldType.textList:
        return _TextListBox(
          key: ValueKey<String>('edit-field-$k'),
          spec: spec,
          values: <String>[
            if (value is List)
              for (final Object? x in value! as List) '${x ?? ''}',
          ],
          label: label,
          enabled: enabled,
          rowIssue: (int i) => _rowIssue(l, i),
          onChanged: onChanged,
        );
      case EditFieldType.linkOne:
        final Map<String, Object?>? v = value is Map
            ? (value! as Map).cast<String, Object?>()
            : null;
        return _LinkOneBox(
          key: ValueKey<String>('edit-field-$k'),
          fieldKey: k,
          value: v,
          enabled: enabled,
          onChoose: () async {
            final List<EditPick>? picked = await pickLinks(
              spec.target!,
              <EditPick>[if (v != null) EditPick('${v['id']}', '${v['name']}')],
              multiple: false,
              exclude: <String>{if (_selfTarget && itemId != null) itemId!},
            );
            if (picked == null) return;
            onChanged(
              picked.isEmpty
                  ? null
                  : <String, Object?>{
                      'id': picked.first.id,
                      'name': picked.first.name,
                    },
            );
          },
          onClear: () => onChanged(null),
        );
      case EditFieldType.linkMany:
      case EditFieldType.sceneGroups:
      case EditFieldType.groupLinks:
        return _LinkManyBox(
          key: ValueKey<String>('edit-field-$k'),
          spec: spec,
          rows: _maps(value),
          enabled: enabled,
          rowIssue: (int i) => _rowIssue(l, i),
          onChanged: onChanged,
          onAdd: (List<Map<String, Object?>> rows) async {
            final List<EditPick> current = <EditPick>[
              for (final Map<String, Object?> r in rows)
                EditPick('${r['id']}', '${r['name']}'),
            ];
            final List<EditPick>? picked = await pickLinks(
              spec.target!,
              current,
              multiple: true,
              exclude: <String>{if (_selfTarget && itemId != null) itemId!},
            );
            if (picked == null) return;
            final Map<String, Map<String, Object?>> byId =
                <String, Map<String, Object?>>{
                  for (final Map<String, Object?> r in rows) '${r['id']}': r,
                };
            onChanged(<Map<String, Object?>>[
              for (final EditPick p in picked)
                byId[p.id] ??
                    <String, Object?>{
                      'id': p.id,
                      'name': p.name,
                      if (spec.type == EditFieldType.sceneGroups) 'index': '',
                      if (spec.type == EditFieldType.groupLinks)
                        'description': '',
                    },
            ]);
          },
        );
      case EditFieldType.stashIds:
        return _PairListBox(
          key: ValueKey<String>('edit-field-$k'),
          spec: spec,
          rows: _maps(value),
          firstKey: 'endpoint',
          secondKey: 'stash_id',
          firstLabel: l.editStashEndpoint,
          secondLabel: l.editStashId,
          enabled: enabled,
          rowIssue: (int i) => _rowIssue(l, i),
          onChanged: onChanged,
        );
      case EditFieldType.customFields:
        return _PairListBox(
          key: ValueKey<String>('edit-field-$k'),
          spec: spec,
          rows: _maps(value),
          firstKey: 'key',
          secondKey: 'value',
          firstLabel: l.editCustomName,
          secondLabel: l.editCustomValue,
          enabled: enabled,
          rowIssue: (int i) => _rowIssue(l, i),
          onChanged: onChanged,
          newRow: const <String, Object?>{
            'key': '',
            'value': '',
            'type': CustomFieldType.text,
          },
        );
    }
  }

  /// Links of the item's own kind (parent studio, parent / child tags,
  /// containing / sub groups) never offer the item itself.
  bool get _selfTarget => const <String>{
    'parent_id',
    'parent_ids',
    'child_ids',
    'containing_groups',
    'sub_groups',
  }.contains(spec.key);

  static List<Map<String, Object?>> _maps(Object? v) => <Map<String, Object?>>[
    if (v is List)
      for (final Object? x in v)
        if (x is Map) <String, Object?>{...x.cast<String, Object?>()},
  ];
}

/// Card-surface frame of one row (prototype `.ed-field`).
class _RowFrame extends StatelessWidget {
  const _RowFrame({required this.fieldKey, required this.child});

  final String fieldKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    // A Material surface, so switches and list tiles show their ink.
    return Material(
      key: ValueKey<String>('edit-row-$fieldKey'),
      color: p.card,
      shape: Border(top: BorderSide(color: p.outlineVariant)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: StashTokens.space4,
          vertical: StashTokens.space2,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: StashTokens.minTouchTarget,
          ),
          child: Align(alignment: Alignment.centerLeft, child: child),
        ),
      ),
    );
  }
}
