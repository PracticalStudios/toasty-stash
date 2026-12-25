import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/models/admin/server_tasks.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// Building blocks of the task pages (D105; sizes from the approved page:
/// 16 dp margins and card corners, 56 dp rows, 52 x 32 switches).

IconData taskIcon(ServerTaskKind k) => switch (k) {
  ServerTaskKind.scan => Icons.radar,
  ServerTaskKind.generate => Icons.movie_outlined,
  ServerTaskKind.autoTag => Icons.label_outline,
  ServerTaskKind.clean => Icons.cleaning_services_outlined,
};

/// A group label above a card ("Where to scan", "Options").
class TaskSectionLabel extends StatelessWidget {
  const TaskSectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      StashTokens.space6,
      StashTokens.space5,
      StashTokens.space6,
      StashTokens.space2,
    ),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: StashPalette.of(context).textMuted),
      ),
    ),
  );
}

/// Rows in a rounded card with dividers.
class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(StashTokens.radiusLg),
          border: Border.all(color: p.outlineVariant),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(StashTokens.radiusLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < children.length; i++) ...<Widget>[
                if (i > 0) Divider(height: 1, color: p.outlineVariant),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One 56 dp row: leading, title, optional subtitle and note, trailing.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.title,
    this.subtitle,
    this.note,
    this.leading,
    this.trailing,
    this.onTap,
    this.indent = false,
    this.enabled = true,
    this.accent = false,
    this.semanticsToggled,
    this.semanticsChecked,
  });

  final String title;
  final String? subtitle;

  /// A third, smaller line.
  final String? note;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Indented under the row above (a switch that needs it).
  final bool indent;
  final bool enabled;

  /// Title in the action color ("Add folders…").
  final bool accent;
  final bool? semanticsToggled;
  final bool? semanticsChecked;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final Widget content = Opacity(
      opacity: enabled ? 1 : 0.45,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            indent ? 40 : StashTokens.space4,
            10,
            StashTokens.space4,
            10,
          ),
          child: Row(
            children: <Widget>[
              if (leading case final Widget w) ...<Widget>[
                w,
                const SizedBox(width: StashTokens.space4),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      style: t.bodyLarge?.copyWith(
                        color: accent ? p.accentText : p.textPrimary,
                      ),
                    ),
                    if (subtitle case final String s)
                      Text(
                        s,
                        style: t.bodyMedium?.copyWith(color: p.textMuted),
                      ),
                    if (note case final String n)
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Text(
                          n,
                          style: t.bodySmall?.copyWith(color: p.textTertiary),
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing case final Widget w) ...<Widget>[
                const SizedBox(width: StashTokens.space3),
                w,
              ],
            ],
          ),
        ),
      ),
    );
    return Semantics(
      toggled: semanticsToggled,
      checked: semanticsChecked,
      enabled: enabled,
      child: onTap == null
          ? content
          : InkWell(onTap: enabled ? onTap : null, child: content),
    );
  }
}

/// A switch row; the whole row toggles.
class TaskSwitchRow extends StatelessWidget {
  const TaskSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.indent = false,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool indent;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final bool on = enabled && onChanged != null;
    return TaskRow(
      title: title,
      subtitle: subtitle,
      indent: indent,
      enabled: enabled,
      semanticsToggled: value,
      onTap: on ? () => onChanged!(!value) : null,
      trailing: ExcludeSemantics(
        child: Switch(value: value, onChanged: on ? onChanged : null),
      ),
    );
  }
}

/// A radio row ("Chosen folders", "Whole library").
class TaskRadioRow extends StatelessWidget {
  const TaskRadioRow({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return TaskRow(
      title: title,
      subtitle: subtitle,
      enabled: enabled,
      semanticsChecked: selected,
      onTap: onTap,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: selected ? p.action : p.textMuted,
        size: 22,
      ),
    );
  }
}

/// A folder chip with a remove button; wraps long paths.
class TaskFolderChip extends StatelessWidget {
  const TaskFolderChip({super.key, required this.path, this.onRemove});
  final String path;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final AppLocalizations l = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.outline),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  path,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ),
            if (onRemove != null)
              StashIconButton(
                key: ValueKey<String>('tasks-chip-remove:$path'),
                icon: Icons.close,
                semanticLabel: l.tasksRemoveFolderSemantic(path),
                onPressed: onRemove,
              ),
          ],
        ),
      ),
    );
  }
}

/// Chips of chosen folders.
class TaskChips extends StatelessWidget {
  const TaskChips({
    super.key,
    required this.paths,
    required this.onRemove,
    this.indent = true,
  });

  final List<String> paths;
  final ValueChanged<String> onRemove;
  final bool indent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(
      indent ? 52 : StashTokens.space4,
      StashTokens.space1,
      StashTokens.space4,
      StashTokens.space3,
    ),
    child: Wrap(
      spacing: StashTokens.space2,
      runSpacing: StashTokens.space2,
      children: <Widget>[
        for (final String f in paths)
          TaskFolderChip(path: f, onRemove: () => onRemove(f)),
      ],
    ),
  );
}

/// Muted small text under a card.
class TaskNote extends StatelessWidget {
  const TaskNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      StashTokens.space6,
      StashTokens.space2,
      StashTokens.space6,
      0,
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: StashPalette.of(context).textTertiary),
    ),
  );
}

/// A quiet box of explanation, optionally with a red warning line.
class TaskInfoBox extends StatelessWidget {
  const TaskInfoBox({super.key, required this.text, this.warning, this.child});
  final String text;
  final String? warning;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(text, style: t.bodyMedium?.copyWith(color: p.textMuted)),
              if (warning case final String w)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: TaskWarningLine(w),
                ),
              ?child,
            ],
          ),
        ),
      ),
    );
  }
}

/// A warning icon and text in the danger ink.
class TaskWarningLine extends StatelessWidget {
  const TaskWarningLine(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(Icons.warning_amber_rounded, size: 18, color: p.dangerInk),
        const SizedBox(width: StashTokens.space2),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: p.dangerInk),
          ),
        ),
      ],
    );
  }
}

/// The red "a library folder is missing" box.
class TaskDangerBox extends StatelessWidget {
  const TaskDangerBox({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        10,
        StashTokens.space4,
        0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.danger.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.danger.withValues(alpha: 0.55)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: TaskWarningLine(text),
        ),
      ),
    );
  }
}

/// Filled red button (the real Clean).
class TaskDangerButton extends StatelessWidget {
  const TaskDangerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// What a screen reader says instead of [label] (D151: "Stop Scan").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return FilledButton.icon(
      onPressed: onPressed,
      icon: icon == null ? null : Icon(icon, size: 18),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        semanticsLabel: semanticLabel,
      ),
      style: FilledButton.styleFrom(
        backgroundColor: p.danger,
        foregroundColor: p.onDanger,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(StashTokens.radiusMd),
        ),
      ),
    );
  }
}

/// The scope line of a confirm: "Whole library · …" or "2 folders · …".
class TaskScopeBox extends StatelessWidget {
  const TaskScopeBox({
    super.key,
    required this.scope,
    required this.libraryFolders,
    this.extra,
  });

  final TaskScope scope;
  final List<String> libraryFolders;
  final String? extra;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final AppLocalizations l = AppLocalizations.of(context);
    final TextStyle? base = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: p.textMuted);
    final (String head, List<String> paths) = switch (scope) {
      WholeLibraryScope() => (l.tasksWholeLibrary, libraryFolders),
      ChosenFoldersScope(:final List<String> folders) => (
        l.tasksFolderCount(folders.length),
        folders,
      ),
    };
    return DecoratedBox(
      key: const ValueKey<String>('tasks-confirm-scope'),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(StashTokens.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        child: Text.rich(
          TextSpan(
            style: base,
            children: <InlineSpan>[
              TextSpan(
                text: head,
                style: TextStyle(
                  color: p.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              TextSpan(text: ' · ${paths.join(', ')}'),
              if (extra case final String e) TextSpan(text: '\n$e'),
            ],
          ),
        ),
      ),
    );
  }
}
