import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/models/settings/server_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/feedback/top_toast.dart';
import '../catalog/setting_definitions.dart';
import '../catalog/settings_strings.dart';
import '../domain/field_values.dart';
import '../state/settings_draft.dart';
import '../state/settings_providers.dart';
import 'folder_picker.dart';
import 'library_paths_editor.dart';
import 'menu_items_editor.dart';
import 'settings_text.dart';

/// One server setting row. Reads the draft (edit) or the server value, and
/// writes every change into [settingsDraftProvider] so nothing typed is lost
/// on rotation or resize.
class ServerFieldTile extends ConsumerWidget {
  const ServerFieldTile({
    super.key,
    required this.def,
    required this.server,
    this.crossError,
  });

  final ServerFieldDef def;
  final ServerSettings server;

  /// Cross-field error computed for the whole section.
  final FieldError? crossError;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final (bool dirty, Object? edit, bool notKept) state = ref.watch(
      settingsDraftProvider.select(
        (SettingsDraft d) =>
            (d.isDirty(def.id), d.edits[def.id], d.notKept.contains(def.id)),
      ),
    );
    final SettingsDraftController draft = ref.read(
      settingsDraftProvider.notifier,
    );
    final Object? raw = state.$1
        ? state.$2
        : FieldValues.rawFromWire(def, def.read(server));
    final FieldError? error =
        (state.$1 ? FieldValues.validate(def, raw) : null) ?? crossError;
    final String label = SettingsStrings.fieldLabel(l, def.id);
    final String? desc = SettingsStrings.fieldDesc(l, def.id);
    final String? errorText = error != null
        ? SettingsText.fieldError(l, error)
        : (state.$3 ? l.settingsSaveNotKept : null);

    void onChanged(Object? value) {
      ref.read(focusedSettingProvider.notifier).set(def.id);
      draft.edit(def.id, value);
    }

    final Widget? revert = state.$1
        ? IconButton(
            key: ValueKey<String>('settings-revert-${def.id}'),
            tooltip: l.settingsFieldRevert,
            icon: const Icon(Icons.undo),
            onPressed: () => draft.revert(def.id),
          )
        : null;

    final Widget body = switch (def.kind) {
      FieldKind.toggle => SwitchListTile(
        key: ValueKey<String>('settings-field-${def.id}'),
        title: _Title(label: label, edited: state.$1),
        subtitle: _Subtitle.maybe(desc, errorText),
        value: raw == true,
        onChanged: (bool v) => onChanged(v),
        secondary: revert,
      ),
      FieldKind.choice => _ChoiceTile(
        def: def,
        label: label,
        desc: desc,
        value: raw as String?,
        edited: state.$1,
        error: errorText,
        revert: revert,
        onChanged: onChanged,
      ),
      FieldKind.readOnly => ListTile(
        key: ValueKey<String>('settings-field-${def.id}'),
        title: Text(label),
        subtitle: SelectableText(
          '${raw ?? ''}'.isEmpty ? l.settingsNotSet : '${raw ?? ''}',
        ),
        trailing: IconButton(
          tooltip: l.settingsReadOnlyCopy,
          icon: const Icon(Icons.copy_outlined),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: '${raw ?? ''}'));
            showStashToast(context, message: l.settingsCopied);
          },
        ),
      ),
      FieldKind.libraryPaths => LibraryPathsEditor(
        key: ValueKey<String>('settings-field-${def.id}'),
        label: label,
        desc: desc,
        paths: raw as List<LibraryPath>? ?? const <LibraryPath>[],
      ),
      FieldKind.menuItems => MenuItemsEditor(
        key: ValueKey<String>('settings-field-${def.id}'),
        label: label,
        desc: desc,
        items: raw as List<String>? ?? const <String>[],
        edited: state.$1,
        error: errorText,
        revert: revert,
        onChanged: onChanged,
      ),
      FieldKind.integer ||
      FieldKind.decimal ||
      FieldKind.text ||
      FieldKind.path ||
      FieldKind.multiline ||
      FieldKind.stringList => DraftTextField(
        key: ValueKey<String>('settings-field-${def.id}'),
        fieldId: def.id,
        kind: def.kind,
        label: label,
        desc: desc,
        value: '${raw ?? ''}',
        edited: state.$1,
        error: errorText,
        revert: revert,
        onChanged: onChanged,
      ),
    };
    return Focus(
      skipTraversal: true,
      onFocusChange: (bool has) {
        if (has) ref.read(focusedSettingProvider.notifier).set(def.id);
      },
      child: body,
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.label, required this.edited});
  final String label;
  final bool edited;

  @override
  Widget build(BuildContext context) {
    if (!edited) return Text(label);
    return Wrap(
      spacing: StashTokens.space2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[Text(label), const EditedMark()],
    );
  }
}

/// Non-color cue for an unsaved edit (ACCESSIBILITY-LOCALIZATION §1).
///
/// The word shrinks (never overflows) when the tile's title column is
/// narrow — a phone with a long choice value in the trailing row.
class EditedMark extends StatelessWidget {
  const EditedMark({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.primary),
        borderRadius: BorderRadius.circular(StashTokens.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.edit, size: 12, color: scheme.primary),
          const SizedBox(width: StashTokens.space1),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l.settingsFieldEdited,
                maxLines: 1,
                softWrap: false,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: StashPalette.of(context).accentText),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle({required this.desc, this.error});

  /// Null when there is neither a description nor an error, so the tile
  /// keeps a single line.
  static Widget? maybe(String? desc, String? error) =>
      desc == null && error == null
      ? null
      : _Subtitle(desc: desc, error: error);

  final String? desc;
  final String? error;

  @override
  Widget build(BuildContext context) {
    if (error == null) return Text(desc!);
    final Color danger = Theme.of(context).colorScheme.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (desc != null) Text(desc!),
        Row(
          children: <Widget>[
            Icon(Icons.error_outline, size: 14, color: danger),
            const SizedBox(width: StashTokens.space1),
            Flexible(
              child: Text(error!, style: TextStyle(color: danger)),
            ),
          ],
        ),
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.def,
    required this.label,
    required this.desc,
    required this.value,
    required this.edited,
    required this.error,
    required this.revert,
    required this.onChanged,
  });

  final ServerFieldDef def;
  final String label;
  final String? desc;
  final String? value;
  final bool edited;
  final String? error;
  final Widget? revert;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String current = value == null
        ? l.settingsNotSet
        : SettingsStrings.choiceLabel(l, def.id, value!);
    return ListTile(
      key: ValueKey<String>('settings-field-${def.id}'),
      title: _Title(label: label, edited: edited),
      subtitle: _Subtitle.maybe(desc, error),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              current,
              textAlign: TextAlign.end,
              style: TextStyle(color: StashPalette.of(context).accentText),
            ),
          ),
          ?revert,
        ],
      ),
      onTap: () async {
        final List<String> options = <String>[
          ...def.choices,
          if (value != null && !def.choices.contains(value)) value!,
        ];
        final String? picked = await showDialog<String>(
          context: context,
          builder: (BuildContext c) => ChoiceDialog(
            title: label,
            options: <(String, String)>[
              for (final String o in options)
                (
                  o,
                  def.choices.contains(o)
                      ? SettingsStrings.choiceLabel(l, def.id, o)
                      : l.settingsCurrentValueUnknown(o),
                ),
            ],
            selected: value,
          ),
        );
        if (picked != null) onChanged(picked);
      },
    );
  }
}

/// Radio list dialog; pops with the chosen value.
class ChoiceDialog<T> extends StatelessWidget {
  const ChoiceDialog({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final List<(T, String)> options;
  final T? selected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(title),
      contentPadding: const EdgeInsets.symmetric(vertical: StashTokens.space3),
      content: SingleChildScrollView(
        child: RadioGroup<T>(
          groupValue: selected,
          onChanged: (T? v) => Navigator.of(context).pop(v),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final (T value, String label) in options)
                RadioListTile<T>(value: value, title: Text(label)),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.settingsCancel),
        ),
      ],
    );
  }
}

/// Text editor bound to a draft value. Keeps its own controller while
/// focused and re-syncs when the value changes from outside (discard,
/// revert, save, server switch).
class DraftTextField extends ConsumerStatefulWidget {
  const DraftTextField({
    super.key,
    required this.fieldId,
    required this.kind,
    required this.label,
    required this.desc,
    required this.value,
    required this.edited,
    required this.error,
    required this.revert,
    required this.onChanged,
  });

  final String fieldId;
  final FieldKind kind;
  final String label;
  final String? desc;
  final String value;
  final bool edited;
  final String? error;
  final Widget? revert;
  final ValueChanged<Object?> onChanged;

  @override
  ConsumerState<DraftTextField> createState() => _DraftTextFieldState();
}

class _DraftTextFieldState extends ConsumerState<DraftTextField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );

  @override
  void didUpdateWidget(DraftTextField old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool multi =
        widget.kind == FieldKind.multiline ||
        widget.kind == FieldKind.stringList;
    final bool numeric =
        widget.kind == FieldKind.integer || widget.kind == FieldKind.decimal;
    final List<Widget> suffix = <Widget>[
      if (widget.kind == FieldKind.path)
        IconButton(
          key: ValueKey<String>('settings-browse-${widget.fieldId}'),
          tooltip: l.settingsBrowseFolders,
          icon: const Icon(Icons.folder_open_outlined),
          onPressed: () async {
            final String? picked = await showFolderPicker(
              context,
              start: _controller.text.trim().isEmpty
                  ? null
                  : _controller.text.trim(),
            );
            if (picked != null) widget.onChanged(picked);
          },
        ),
      ?widget.revert,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space4,
        vertical: StashTokens.space2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.edited)
            Padding(
              padding: const EdgeInsets.only(bottom: StashTokens.space1),
              child: const EditedMark(),
            ),
          TextField(
            controller: _controller,
            onChanged: widget.onChanged,
            minLines: multi ? 3 : 1,
            maxLines: multi ? 8 : 1,
            keyboardType: numeric
                ? TextInputType.numberWithOptions(
                    signed: true,
                    decimal: widget.kind == FieldKind.decimal,
                  )
                : (multi ? TextInputType.multiline : TextInputType.text),
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: widget.label,
              helperText: widget.desc,
              helperMaxLines: 4,
              errorText: widget.error,
              errorMaxLines: 4,
              suffixIcon: suffix.isEmpty
                  ? null
                  : Row(mainAxisSize: MainAxisSize.min, children: suffix),
            ),
          ),
        ],
      ),
    );
  }
}
