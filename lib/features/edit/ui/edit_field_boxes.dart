// The input boxes of an edit field row (text, date, lists, pairs, links); split
// out of edit_field_widgets.dart by job (B2-10).
part of 'edit_field_widgets.dart';

/// A text field that follows its [value] from outside (restored drafts,
/// removed rows) without losing the cursor while the user types.
class EditTextBox extends StatefulWidget {
  const EditTextBox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.hint,
    this.enabled = true,
    this.minLines,
    this.maxLines = 1,
    this.keyboard,
    this.error,
    this.suffix,
  });

  final String value;
  final ValueChanged<String> onChanged;

  /// Announced name of the field (the visible label sits beside it).
  final String label;
  final String? hint;
  final bool enabled;
  final int? minLines;
  final int? maxLines;
  final TextInputType? keyboard;
  final String? error;
  final Widget? suffix;

  @override
  State<EditTextBox> createState() => _EditTextBoxState();
}

class _EditTextBoxState extends State<EditTextBox> {
  late final TextEditingController _c = TextEditingController(
    text: widget.value,
  );

  @override
  void didUpdateWidget(EditTextBox old) {
    super.didUpdateWidget(old);
    if (widget.value != _c.text) {
      _c.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    textField: true,
    child: TextField(
      controller: _c,
      enabled: widget.enabled,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      keyboardType:
          widget.keyboard ??
          (widget.maxLines == 1 ? TextInputType.text : TextInputType.multiline),
      inputFormatters: <TextInputFormatter>[
        LengthLimitingTextInputFormatter(widget.maxLines == 1 ? 1000 : 20000),
      ],
      decoration: InputDecoration(
        isDense: true,
        hintText: widget.hint,
        errorText: widget.error,
        errorMaxLines: 3,
        suffixIcon: widget.suffix,
      ),
      onChanged: widget.onChanged,
    ),
  );
}

/// Date text (partial dates allowed) plus a calendar button that fills a
/// full date.
class _DateBox extends StatelessWidget {
  const _DateBox({
    super.key,
    required this.value,
    required this.label,
    required this.enabled,
    required this.partial,
    required this.onChanged,
  });

  final String value;
  final String label;
  final bool enabled;
  final bool partial;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return EditTextBox(
      value: value,
      label: label,
      hint: partial ? l.editHintDate : l.editHintFullDate,
      enabled: enabled,
      keyboard: TextInputType.datetime,
      onChanged: onChanged,
      suffix: IconButton(
        tooltip: l.editPickDate,
        icon: const Icon(Icons.calendar_today_outlined),
        iconSize: StashTokens.iconSm,
        onPressed: enabled
            ? () async {
                final DateTime now = DateTime.now();
                final DateTime? parsed = isValidEditDate(value)
                    ? _parse(value)
                    : null;
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: parsed ?? now,
                  firstDate: DateTime(1800),
                  lastDate: DateTime(now.year + 20, 12, 31),
                );
                if (picked != null) {
                  onChanged(DateFormat('yyyy-MM-dd').format(picked));
                }
              }
            : null,
      ),
    );
  }

  static DateTime _parse(String s) {
    final List<int> parts = s.split('-').map(int.parse).toList();
    return DateTime(
      parts[0],
      parts.length > 1 ? parts[1] : 1,
      parts.length > 2 ? parts[2] : 1,
    );
  }
}

Widget _rowMessage(BuildContext context, String? message, String key) {
  if (message == null) return const SizedBox.shrink();
  final StashPalette p = StashPalette.of(context);
  return Padding(
    padding: const EdgeInsets.only(top: StashTokens.space1),
    child: Text(
      message,
      key: ValueKey<String>(key),
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: p.dangerInk),
    ),
  );
}

Widget _addButton(
  BuildContext context,
  String key,
  String label,
  VoidCallback? onPressed,
) => Align(
  alignment: AlignmentDirectional.centerStart,
  child: StashButton(
    key: ValueKey<String>(key),
    label: label,
    icon: Icons.add_rounded,
    variant: StashButtonVariant.outline,
    size: StashButtonSize.small,
    onPressed: onPressed,
  ),
);

Widget _removeButton(
  String key,
  String semanticLabel,
  VoidCallback? onPressed,
) => StashIconButton(
  key: ValueKey<String>(key),
  icon: Icons.close_rounded,
  semanticLabel: semanticLabel,
  variant: StashIconButtonVariant.muted,
  small: true,
  onPressed: onPressed,
);

/// Text rows (links, aliases) with remove buttons and an add button.
class _TextListBox extends StatelessWidget {
  const _TextListBox({
    super.key,
    required this.spec,
    required this.values,
    required this.label,
    required this.enabled,
    required this.rowIssue,
    required this.onChanged,
  });

  final EditFieldSpec spec;
  final List<String> values;
  final String label;
  final bool enabled;
  final String? Function(int row) rowIssue;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String k = spec.key;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < values.length; i++)
          Padding(
            key: ValueKey<String>('edit-$k-row-$i'),
            padding: const EdgeInsets.only(bottom: StashTokens.space2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: EditTextBox(
                        key: ValueKey<String>('edit-$k-text-$i'),
                        value: values[i],
                        label: '$label ${i + 1}',
                        enabled: enabled,
                        keyboard: k == 'urls' ? TextInputType.url : null,
                        onChanged: (String v) =>
                            onChanged(<String>[...values]..[i] = v),
                      ),
                    ),
                    _removeButton(
                      'edit-$k-remove-$i',
                      l.editRemoveRow(i + 1),
                      enabled
                          ? () => onChanged(<String>[...values]..removeAt(i))
                          : null,
                    ),
                  ],
                ),
                _rowMessage(context, rowIssue(i), 'edit-issue-$k-$i'),
              ],
            ),
          ),
        _addButton(
          context,
          'edit-$k-add',
          EditStrings.addRow(l, spec),
          enabled ? () => onChanged(<String>[...values, '']) : null,
        ),
      ],
    );
  }
}

/// Two-text rows (stash IDs: endpoint + ID; custom fields: name + value).
class _PairListBox extends StatelessWidget {
  const _PairListBox({
    super.key,
    required this.spec,
    required this.rows,
    required this.firstKey,
    required this.secondKey,
    required this.firstLabel,
    required this.secondLabel,
    required this.enabled,
    required this.rowIssue,
    required this.onChanged,
    this.newRow,
  });

  final EditFieldSpec spec;
  final List<Map<String, Object?>> rows;
  final String firstKey;
  final String secondKey;
  final String firstLabel;
  final String secondLabel;
  final bool enabled;
  final String? Function(int row) rowIssue;
  final ValueChanged<Object?> onChanged;
  final Map<String, Object?>? newRow;

  void _set(int i, String key, String v) {
    final List<Map<String, Object?>> next = <Map<String, Object?>>[
      for (final Map<String, Object?> r in rows) <String, Object?>{...r},
    ];
    next[i][key] = v;
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String k = spec.key;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final bool large = MediaQuery.textScalerOf(context).scale(10) > 15;
        final bool stack = large || box.maxWidth < 360;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < rows.length; i++)
              Padding(
                key: ValueKey<String>('edit-$k-row-$i'),
                padding: const EdgeInsets.only(bottom: StashTokens.space2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Flex(
                            direction: stack ? Axis.vertical : Axis.horizontal,
                            crossAxisAlignment: stack
                                ? CrossAxisAlignment.stretch
                                : CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              _flexible(
                                stack,
                                2,
                                EditTextBox(
                                  key: ValueKey<String>('edit-$k-first-$i'),
                                  value: '${rows[i][firstKey] ?? ''}',
                                  label: firstLabel,
                                  hint: firstLabel,
                                  enabled: enabled,
                                  onChanged: (String v) => _set(i, firstKey, v),
                                ),
                              ),
                              const SizedBox(
                                width: StashTokens.space2,
                                height: StashTokens.space2,
                              ),
                              _flexible(
                                stack,
                                3,
                                EditTextBox(
                                  key: ValueKey<String>('edit-$k-second-$i'),
                                  value: '${rows[i][secondKey] ?? ''}',
                                  label: secondLabel,
                                  hint: secondLabel,
                                  enabled: enabled,
                                  onChanged: (String v) =>
                                      _set(i, secondKey, v),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _removeButton(
                          'edit-$k-remove-$i',
                          l.editRemoveRow(i + 1),
                          enabled
                              ? () => onChanged(
                                  <Map<String, Object?>>[...rows]..removeAt(i),
                                )
                              : null,
                        ),
                      ],
                    ),
                    _rowMessage(context, rowIssue(i), 'edit-issue-$k-$i'),
                  ],
                ),
              ),
            _addButton(
              context,
              'edit-$k-add',
              EditStrings.addRow(l, spec),
              enabled
                  ? () => onChanged(<Map<String, Object?>>[
                      ...rows,
                      newRow ?? <String, Object?>{firstKey: '', secondKey: ''},
                    ])
                  : null,
            ),
          ],
        );
      },
    );
  }

  static Widget _flexible(bool stack, int flex, Widget child) =>
      stack ? child : Expanded(flex: flex, child: child);
}

/// One linked item: its name (or "None"), Choose and Clear.
class _LinkOneBox extends StatelessWidget {
  const _LinkOneBox({
    super.key,
    required this.fieldKey,
    required this.value,
    required this.enabled,
    required this.onChoose,
    required this.onClear,
  });

  final String fieldKey;
  final Map<String, Object?>? value;
  final bool enabled;
  final VoidCallback onChoose;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final String? name = value == null ? null : '${value!['name']}';
    return Wrap(
      spacing: StashTokens.space2,
      runSpacing: StashTokens.space2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(
          name ?? l.editNone,
          key: ValueKey<String>('edit-$fieldKey-value'),
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: name == null ? p.textMuted : p.textPrimary),
        ),
        StashButton(
          key: ValueKey<String>('edit-$fieldKey-choose'),
          label: l.editChoose,
          variant: StashButtonVariant.outline,
          size: StashButtonSize.small,
          onPressed: enabled ? onChoose : null,
        ),
        if (name != null)
          StashButton(
            key: ValueKey<String>('edit-$fieldKey-clear'),
            label: l.editClear,
            variant: StashButtonVariant.text,
            size: StashButtonSize.small,
            onPressed: enabled ? onClear : null,
          ),
      ],
    );
  }
}

/// Several linked items as removable chips (plain links), or rows with a
/// scene number (a scene's groups) or a description (group links).
class _LinkManyBox extends StatelessWidget {
  const _LinkManyBox({
    super.key,
    required this.spec,
    required this.rows,
    required this.enabled,
    required this.rowIssue,
    required this.onChanged,
    required this.onAdd,
  });

  final EditFieldSpec spec;
  final List<Map<String, Object?>> rows;
  final bool enabled;
  final String? Function(int row) rowIssue;
  final ValueChanged<Object?> onChanged;
  final Future<void> Function(List<Map<String, Object?>> rows) onAdd;

  void _setRow(int i, String key, String v) {
    final List<Map<String, Object?>> next = <Map<String, Object?>>[
      for (final Map<String, Object?> r in rows) <String, Object?>{...r},
    ];
    next[i][key] = v;
    onChanged(next);
  }

  void _remove(int i) =>
      onChanged(<Map<String, Object?>>[...rows]..removeAt(i));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String k = spec.key;
    final Widget add = _addButton(
      context,
      'edit-$k-add',
      l.editAdd,
      enabled ? () => onAdd(rows) : null,
    );
    if (spec.type == EditFieldType.linkMany) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (rows.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: StashTokens.space2),
              child: Wrap(
                spacing: StashTokens.space2,
                runSpacing: StashTokens.space2,
                children: <Widget>[
                  for (int i = 0; i < rows.length; i++)
                    StashChip(
                      key: ValueKey<String>('edit-$k-chip-${rows[i]['id']}'),
                      label: '${rows[i]['name']}',
                      onRemove: enabled ? () => _remove(i) : null,
                      removeSemanticLabel: l.editRemove('${rows[i]['name']}'),
                    ),
                ],
              ),
            ),
          for (int i = 0; i < rows.length; i++)
            if (rowIssue(i) case final String m)
              _rowMessage(context, m, 'edit-issue-$k-$i'),
          add,
        ],
      );
    }
    final bool groups = spec.type == EditFieldType.sceneGroups;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < rows.length; i++)
          Padding(
            key: ValueKey<String>('edit-$k-row-$i'),
            padding: const EdgeInsets.only(bottom: StashTokens.space2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${rows[i]['name']}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (groups)
                      SizedBox(
                        width: 96,
                        child: EditTextBox(
                          key: ValueKey<String>('edit-$k-index-$i'),
                          value: '${rows[i]['index'] ?? ''}',
                          label: l.editSceneNumber,
                          hint: l.editSceneNumber,
                          enabled: enabled,
                          keyboard: TextInputType.number,
                          onChanged: (String v) => _setRow(i, 'index', v),
                        ),
                      ),
                    _removeButton(
                      'edit-$k-remove-$i',
                      l.editRemove('${rows[i]['name']}'),
                      enabled ? () => _remove(i) : null,
                    ),
                  ],
                ),
                if (!groups)
                  EditTextBox(
                    key: ValueKey<String>('edit-$k-description-$i'),
                    value: '${rows[i]['description'] ?? ''}',
                    label: l.editGroupDescription,
                    hint: l.editGroupDescription,
                    enabled: enabled,
                    onChanged: (String v) => _setRow(i, 'description', v),
                  ),
                _rowMessage(context, rowIssue(i), 'edit-issue-$k-$i'),
              ],
            ),
          ),
        add,
      ],
    );
  }
}
