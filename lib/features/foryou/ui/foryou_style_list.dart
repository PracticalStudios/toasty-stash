/// The For you style list (D83.6, option A of
/// `mockups/decisions/d82-batch.html` §6): the four built-ins, then "Your
/// styles", then "New style". Every style has a ⋮:
///
/// * built-ins — Edit · Duplicate · Reset to default (an edited built-in
///   shows an "Edited" badge and what changed);
/// * own styles — Edit · Duplicate · Rename · Delete (with Undo; the
///   active one falls back to Balanced).
///
/// Tapping a card makes it the active style; "New style" names a copy of
/// the active style's values, makes it active and opens its editor.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../feed/engine/feed_engine.dart';
import '../state/foryou_settings.dart';
import 'foryou_controls.dart';
import 'foryou_strings.dart';
import 'foryou_style_editor.dart';

/// Every style's id in list order: the built-ins, then the own styles.
List<String> forYouStyleIds(ForYouKnobs k) => <String>[
  for (final ForYouStyle s in ForYouStyle.builtIns) s.key,
  for (final ForYouOwnStyle o in k.own) o.id,
];

class ForYouStyleList extends ConsumerWidget {
  const ForYouStyleList({super.key});

  /// Key of style [id]'s card (a built-in's key or an own style's id).
  static Key cardKey(String id) => ValueKey<String>('foryou-style-$id');

  /// Key of style [id]'s ⋮.
  static Key moreKey(String id) => ValueKey<String>('foryou-style-more-$id');

  static const Key newKey = ValueKey<String>('foryou-style-new');
  static const Key ownHeadingKey = ValueKey<String>('foryou-own-heading');

  /// Keys of the ⋮ menu's items.
  static const Key editKey = ValueKey<String>('foryou-style-menu-edit');
  static const Key duplicateKey = ValueKey<String>(
    'foryou-style-menu-duplicate',
  );
  static const Key resetKey = ValueKey<String>('foryou-style-menu-reset');
  static const Key renameKey = ValueKey<String>('foryou-style-menu-rename');
  static const Key deleteKey = ValueKey<String>('foryou-style-menu-delete');

  /// The name dialog's field and its confirm button.
  static const Key nameFieldKey = ValueKey<String>('foryou-style-name');
  static const Key nameSaveKey = ValueKey<String>('foryou-style-name-save');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ForYouSettingsView v = ref.watch(forYouSettingsProvider);
    final ForYouSettingsController ctl = ref.read(
      forYouSettingsProvider.notifier,
    );
    final ForYouKnobs k = v.knobs;
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    Widget card(String id) {
      final ForYouStyle? b = ForYouStyle.builtInOf(id);
      final String name = ForYouStrings.styleName(l, k, id);
      return ForYouStyleCard(
        key: cardKey(id),
        name: name,
        line: ForYouStrings.styleLine(l, k, id),
        tag: b != null && k.isEdited(b) ? l.forYouStyleEdited : null,
        selected: k.activeId == id,
        onTap: () => ctl.selectStyle(id),
        moreKey: moreKey(id),
        moreLabel: l.forYouStyleMore(name),
        onMore: (BuildContext anchor) =>
            _menu(context, anchor, ctl, k, id, name),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final ForYouStyle s in ForYouStyle.builtIns) card(s.key),
        if (k.own.isNotEmpty) ...<Widget>[
          Padding(
            key: ownHeadingKey,
            padding: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              StashTokens.space3,
              StashTokens.space4,
              StashTokens.space1,
            ),
            child: Semantics(
              header: true,
              child: Text(
                l.forYouYourStyles.toUpperCase(),
                style: t.labelMedium?.copyWith(
                  color: p.textMuted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
          for (final ForYouOwnStyle o in k.own) card(o.id),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: StashTokens.space2),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: StashButton(
              key: newKey,
              label: l.forYouNewStyle,
              icon: Icons.add_rounded,
              variant: StashButtonVariant.text,
              onPressed: () => _newStyle(context, ctl, k),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _newStyle(
    BuildContext context,
    ForYouSettingsController ctl,
    ForYouKnobs k,
  ) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final String? name = await showForYouStyleNameDialog(
      context,
      title: l.forYouNewStyle,
      line: l.forYouStyleNewSub(ForYouStrings.styleName(l, k, k.activeId)),
      action: l.forYouStyleCreate,
    );
    if (name == null || !context.mounted) return;
    final String id = ctl.newStyle(name);
    await showForYouStyleEditor(context, id);
  }

  Future<void> _menu(
    BuildContext context,
    BuildContext anchor,
    ForYouSettingsController ctl,
    ForYouKnobs k,
    String id,
    String name,
  ) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final ForYouStyle? b = ForYouStyle.builtInOf(id);
    final String? pick = await showStashWindow<String>(
      context,
      kind: StashWindowKind.menu,
      anchor: anchor,
      label: name,
      maxWidth: 260,
      builder: (BuildContext c) {
        final StashPalette p = StashPalette.of(c);
        Widget item(
          Key key,
          String what,
          IconData icon,
          String label, {
          Color? color,
          bool enabled = true,
        }) => AnchoredWindowRow(
          key: key,
          enabled: enabled,
          semanticLabel: label,
          onTap: () => Navigator.of(c).pop(what),
          child: Row(
            children: <Widget>[
              Icon(icon, size: StashTokens.iconSm, color: color),
              const SizedBox(width: StashTokens.space4),
              Expanded(
                child: Text(label, style: TextStyle(color: color)),
              ),
            ],
          ),
        );
        return StashWindowFrame(
          title: b == null ? name : l.forYouStyleBuiltInTitle(name),
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              item(editKey, 'edit', Icons.edit_outlined, l.forYouStyleMenuEdit),
              item(
                duplicateKey,
                'duplicate',
                Icons.content_copy_rounded,
                l.forYouStyleMenuDuplicate,
              ),
              if (b != null)
                item(
                  resetKey,
                  'reset',
                  Icons.restart_alt_rounded,
                  l.forYouStyleMenuReset,
                  enabled: k.isEdited(b),
                )
              else ...<Widget>[
                item(
                  renameKey,
                  'rename',
                  Icons.drive_file_rename_outline_rounded,
                  l.forYouStyleMenuRename,
                ),
                Divider(
                  height: StashTokens.space2,
                  thickness: 1,
                  color: p.outlineVariant,
                ),
                item(
                  deleteKey,
                  'delete',
                  Icons.delete_outline_rounded,
                  l.forYouStyleMenuDelete,
                  color: p.dangerInk,
                ),
              ],
            ],
          ),
        );
      },
    );
    if (pick == null || !context.mounted) return;
    switch (pick) {
      case 'edit':
        await showForYouStyleEditor(context, id);
      case 'duplicate':
        final String copy = l.forYouStyleCopyName(name);
        ctl.duplicateStyle(id, copy);
        showStashToast(context, message: l.forYouStyleAdded(copy));
      case 'reset':
        ctl.resetStyle(b!);
        showStashToast(context, message: l.forYouStyleResetDone(name));
      case 'rename':
        final String? next = await showForYouStyleNameDialog(
          context,
          title: l.forYouStyleRenameTitle,
          initial: name,
          action: l.forYouStyleMenuRename,
        );
        if (next != null) ctl.renameStyle(id, next);
      case 'delete':
        final ForYouDeletedStyle? d = ctl.deleteStyle(id);
        if (d == null) return;
        showStashToast(
          context,
          message: l.forYouStyleDeleted(name),
          actionLabel: l.feedUndo,
          onAction: () => ctl.undoDelete(d),
        );
    }
  }
}

/// Asks for a style name (centred dialog); null when cancelled. Blank
/// names are not accepted.
Future<String?> showForYouStyleNameDialog(
  BuildContext context, {
  required String title,
  required String action,
  String? line,
  String initial = '',
}) => showStashWindow<String>(
  context,
  kind: StashWindowKind.dialog,
  label: title,
  builder: (BuildContext c) =>
      _NameDialog(title: title, action: action, line: line, initial: initial),
);

class _NameDialog extends StatefulWidget {
  const _NameDialog({
    required this.title,
    required this.action,
    required this.line,
    required this.initial,
  });

  final String title;
  final String action;
  final String? line;
  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _text =
      TextEditingController(text: widget.initial)
        ..selection = TextSelection(
          baseOffset: 0,
          extentOffset: widget.initial.length,
        );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final String n = _text.text.trim();
    if (n.isEmpty) return;
    Navigator.of(context).pop(n);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return StashWindowFrame(
      title: widget.title,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (widget.line != null) ...<Widget>[
              Text(widget.line!),
              const SizedBox(height: StashTokens.space3),
            ],
            TextField(
              key: ForYouStyleList.nameFieldKey,
              controller: _text,
              autofocus: true,
              maxLength: 40,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l.forYouStyleNameLabel),
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          StashButton(
            label: l.feedCancel,
            variant: StashButtonVariant.text,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: StashTokens.space2),
          ListenableBuilder(
            listenable: _text,
            builder: (BuildContext _, Widget? _) => StashButton(
              key: ForYouStyleList.nameSaveKey,
              label: widget.action,
              variant: StashButtonVariant.filled,
              onPressed: _text.text.trim().isEmpty ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }
}
