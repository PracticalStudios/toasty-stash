import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/connection/server_setup_models.dart';
import '../../../l10n/app_localizations.dart';
import 'server_wizard_state.dart';
import 'setup_step_page.dart';

// Steps of the server-setup and migration branch (P5.6, rows A6/A7),
// mirroring the Stash web UI's Setup and Migrate pages in the one-question-
// per-screen layout of the connection setup (O-F6).

/// Asks the user to confirm a server action; true only on the confirm
/// button.
Future<bool> confirmServerAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  String? warning,
}) async {
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (BuildContext c) {
      final AppLocalizations l = AppLocalizations.of(c);
      return AlertDialog(
        key: const ValueKey<String>('server-action-confirm'),
        // Long text at large font sizes scrolls instead of overflowing.
        scrollable: true,
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(body),
            if (warning != null) ...<Widget>[
              const SizedBox(height: StashTokens.space3),
              SetupWarningLine(
                icon: Icons.warning_amber_rounded,
                text: warning,
              ),
            ],
          ],
        ),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('server-action-cancel'),
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            key: const ValueKey<String>('server-action-ok'),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return ok ?? false;
}

/// A path shown as text the user can select, in a mono-ish style.
class _PathText extends StatelessWidget {
  const _PathText(this.path);
  final String path;

  @override
  Widget build(BuildContext context) => SelectableText(
    path,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: StashPalette.of(context).textMuted),
  );
}

/// Welcome + where the server keeps its settings file.
class ServerWelcomeStep extends StatefulWidget {
  const ServerWelcomeStep({
    super.key,
    required this.wizard,
    required this.onNext,
    required this.focusNode,
  });

  final ServerWizardState wizard;
  final ValueChanged<ConfigPlace> onNext;
  final FocusNode focusNode;

  @override
  State<ServerWelcomeStep> createState() => _ServerWelcomeStepState();
}

class _ServerWelcomeStepState extends State<ServerWelcomeStep> {
  late ConfigPlace _place = widget.wizard.configPlace;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ServerSetupStatus s = widget.wizard.status;
    final List<Widget> choice;
    if (s.hasFixedConfig) {
      choice = <Widget>[
        Text(l.serverSetupConfigFixed),
        const SizedBox(height: StashTokens.space2),
        _PathText(s.configPath),
      ];
    } else {
      final String home = s.join(s.homeStashDir, 'config.yml');
      final String work = s.join(s.workingDir, 'config.yml');
      choice = <Widget>[
        Text(
          l.serverSetupConfigQuestion,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        RadioGroup<ConfigPlace>(
          groupValue: _place,
          onChanged: (ConfigPlace? v) {
            if (v != null) setState(() => _place = v);
          },
          child: Column(
            children: <Widget>[
              RadioListTile<ConfigPlace>(
                key: const ValueKey<String>('server-config-home'),
                contentPadding: EdgeInsets.zero,
                value: ConfigPlace.homeFolder,
                title: Text(l.serverSetupConfigHome),
                subtitle: Text(home),
              ),
              RadioListTile<ConfigPlace>(
                key: const ValueKey<String>('server-config-working'),
                contentPadding: EdgeInsets.zero,
                value: ConfigPlace.workingFolder,
                enabled: !s.workingDirUnusable,
                title: Text(l.serverSetupConfigWorking),
                subtitle: Text(
                  s.workingDirUnusable ? l.serverSetupConfigWorkingMac : work,
                ),
              ),
            ],
          ),
        ),
      ];
    }
    return SetupStepPage(
      icon: Icons.auto_fix_high_rounded,
      title: l.serverSetupWelcomeTitle,
      help: l.serverSetupWelcomeHelp,
      primaryLabel: l.setupNext,
      primaryKey: const ValueKey<String>('setup-next'),
      onPrimary: () => widget.onNext(_place),
      enterFocusNode: widget.focusNode,
      children: choice,
    );
  }
}

/// Library folders, picked with the server's folder browser, what each
/// is scanned for, and safe-for-work mode.
class ServerLibraryStep extends StatelessWidget {
  const ServerLibraryStep({
    super.key,
    required this.wizard,
    required this.onAdd,
    required this.onRemove,
    required this.onExclusions,
    required this.onSfwChanged,
    required this.onNext,
    required this.focusNode,
    this.problem,
  });

  final ServerWizardState wizard;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;
  final void Function(String path, {bool? excludeVideo, bool? excludeImage})
  onExclusions;
  final ValueChanged<bool> onSfwChanged;
  final VoidCallback onNext;
  final FocusNode focusNode;
  final String? problem;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final List<LibraryFolder> folders = wizard.plan.folders;
    return SetupStepPage(
      icon: Icons.video_library_outlined,
      title: l.serverSetupLibraryTitle,
      help: l.serverSetupLibraryHelp,
      problem: problem,
      primaryLabel: l.setupNext,
      primaryKey: const ValueKey<String>('setup-next'),
      onPrimary: onNext,
      enterFocusNode: focusNode,
      children: <Widget>[
        if (folders.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: StashTokens.space3),
            child: Text(
              l.serverSetupNoFolders,
              style: text.bodyMedium?.copyWith(
                color: StashPalette.of(context).textMuted,
              ),
            ),
          ),
        for (final LibraryFolder f in folders)
          Card(
            key: ValueKey<String>('server-folder:${f.path}'),
            margin: const EdgeInsets.only(bottom: StashTokens.space2),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                StashTokens.space3,
                StashTokens.space2,
                StashTokens.space1,
                StashTokens.space2,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.folder_outlined,
                        size: StashTokens.iconSm,
                      ),
                      const SizedBox(width: StashTokens.space2),
                      Expanded(child: Text(f.path, style: text.bodyMedium)),
                      IconButton(
                        key: ValueKey<String>('server-folder-remove:${f.path}'),
                        tooltip: l.serverSetupRemoveFolder,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => onRemove(f.path),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: StashTokens.space2,
                    children: <Widget>[
                      FilterChip(
                        key: ValueKey<String>('server-folder-videos:${f.path}'),
                        label: Text(l.serverSetupFolderVideos),
                        selected: !f.excludeVideo,
                        onSelected: (bool on) =>
                            onExclusions(f.path, excludeVideo: !on),
                      ),
                      FilterChip(
                        key: ValueKey<String>('server-folder-images:${f.path}'),
                        label: Text(l.serverSetupFolderImages),
                        selected: !f.excludeImage,
                        onSelected: (bool on) =>
                            onExclusions(f.path, excludeImage: !on),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const ValueKey<String>('server-folder-add'),
            onPressed: onAdd,
            icon: const Icon(Icons.create_new_folder_outlined),
            label: Text(l.serverSetupAddFolder),
          ),
        ),
        const SizedBox(height: StashTokens.space3),
        SwitchListTile(
          key: const ValueKey<String>('server-sfw'),
          contentPadding: EdgeInsets.zero,
          value: wizard.plan.sfwContentMode,
          onChanged: onSfwChanged,
          title: Text(l.serverSetupSfwLabel),
          subtitle: Text(l.serverSetupSfwHelp),
        ),
      ],
    );
  }
}

/// Which storage field the folder browser fills.
enum StorageField { database, generated, cache, blobs }

/// Database, generated, cache and blobs locations, and blob storage. Empty
/// fields use the default next to the settings file; paths fixed by the
/// server are shown read-only.
class ServerStorageStep extends StatefulWidget {
  const ServerStorageStep({
    super.key,
    required this.wizard,
    required this.onChanged,
    required this.onBrowse,
    required this.onNext,
    required this.focusNode,
  });

  final ServerWizardState wizard;

  /// Reports typed values (field, text) and the blob-storage switch.
  final void Function({
    String? databaseFile,
    String? generatedLocation,
    String? cacheLocation,
    String? blobsLocation,
    bool? storeBlobsInDatabase,
  })
  onChanged;

  /// Opens the folder browser for [field]; returns the chosen folder.
  final Future<String?> Function(StorageField field, String current) onBrowse;
  final VoidCallback onNext;
  final FocusNode focusNode;

  @override
  State<ServerStorageStep> createState() => _ServerStorageStepState();
}

class _ServerStorageStepState extends State<ServerStorageStep> {
  late final Map<StorageField, TextEditingController> _text =
      <StorageField, TextEditingController>{
        StorageField.database: TextEditingController(
          text: widget.wizard.plan.databaseFile,
        ),
        StorageField.generated: TextEditingController(
          text: widget.wizard.plan.generatedLocation,
        ),
        StorageField.cache: TextEditingController(
          text: widget.wizard.plan.cacheLocation,
        ),
        StorageField.blobs: TextEditingController(
          text: widget.wizard.plan.blobsLocation,
        ),
      };

  @override
  void dispose() {
    for (final TextEditingController c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _report(StorageField f, String v) => switch (f) {
    StorageField.database => widget.onChanged(databaseFile: v),
    StorageField.generated => widget.onChanged(generatedLocation: v),
    StorageField.cache => widget.onChanged(cacheLocation: v),
    StorageField.blobs => widget.onChanged(blobsLocation: v),
  };

  Future<void> _browse(StorageField f) async {
    final TextEditingController c = _text[f]!;
    String start = c.text.trim();
    if (f == StorageField.database && start.isNotEmpty) {
      start = widget.wizard.status.dirOf(start);
    }
    final String? picked = await widget.onBrowse(f, start);
    if (picked == null || !mounted) return;
    final String value = f == StorageField.database
        ? widget.wizard.status.join(picked, 'stash-go.sqlite')
        : picked;
    c.text = value;
    _report(f, value);
  }

  Widget _field(
    AppLocalizations l, {
    required StorageField field,
    required String label,
    required String fixed,
    required String defaultPath,
    bool enabled = true,
  }) {
    final String key = 'server-storage-${field.name}';
    if (fixed.isNotEmpty) {
      return Padding(
        key: ValueKey<String>(key),
        padding: const EdgeInsets.only(bottom: StashTokens.space4),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            helperText: l.serverSetupFixedByServer,
            enabled: false,
          ),
          child: Text(fixed),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: StashTokens.space4),
      child: TextField(
        key: ValueKey<String>(key),
        controller: _text[field],
        enabled: enabled,
        onChanged: (String v) => _report(field, v),
        decoration: InputDecoration(
          labelText: label,
          hintText: defaultPath,
          helperText: l.serverSetupDefaultHint(defaultPath),
          helperMaxLines: 2,
          suffixIcon: IconButton(
            key: ValueKey<String>('$key-browse'),
            tooltip: l.serverSetupBrowse,
            icon: const Icon(Icons.folder_open_outlined),
            onPressed: enabled ? () => _browse(field) : null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ServerWizardState w = widget.wizard;
    final ServerSetupStatus s = w.status;
    final String dir = s.dirOf(w.configFile);
    final bool inDb = w.plan.storeBlobsInDatabase;
    return SetupStepPage(
      icon: Icons.storage_rounded,
      title: l.serverSetupStorageTitle,
      help: l.serverSetupStorageHelp,
      primaryLabel: l.setupNext,
      primaryKey: const ValueKey<String>('setup-next'),
      onPrimary: widget.onNext,
      enterFocusNode: widget.focusNode,
      children: <Widget>[
        _field(
          l,
          field: StorageField.database,
          label: l.serverSetupDatabaseLabel,
          fixed: s.fixedDatabasePath,
          defaultPath: s.join(dir, 'stash-go.sqlite'),
        ),
        _field(
          l,
          field: StorageField.generated,
          label: l.serverSetupGeneratedLabel,
          fixed: s.fixedGeneratedPath,
          defaultPath: s.join(dir, 'generated'),
        ),
        _field(
          l,
          field: StorageField.cache,
          label: l.serverSetupCacheLabel,
          fixed: s.fixedCachePath,
          defaultPath: s.join(dir, 'cache'),
        ),
        SwitchListTile(
          key: const ValueKey<String>('server-blobs-in-db'),
          contentPadding: EdgeInsets.zero,
          value: inDb,
          onChanged: (bool v) => widget.onChanged(storeBlobsInDatabase: v),
          title: Text(l.serverSetupBlobsInDatabase),
          subtitle: Text(l.serverSetupBlobsInDatabaseHelp),
        ),
        const SizedBox(height: StashTokens.space2),
        _field(
          l,
          field: StorageField.blobs,
          label: l.serverSetupBlobsLabel,
          fixed: s.fixedBlobsPath,
          defaultPath: s.join(dir, 'blobs'),
          enabled: !inDb,
        ),
      ],
    );
  }
}

/// Everything that will be set up, then "Set up server".
class ServerSummaryStep extends StatelessWidget {
  const ServerSummaryStep({
    super.key,
    required this.wizard,
    required this.onRun,
    required this.focusNode,
    this.problem,
  });

  final ServerWizardState wizard;
  final VoidCallback onRun;
  final FocusNode focusNode;
  final String? problem;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final List<LibraryFolder> folders = wizard.plan.folders;
    Widget row(String key, String label, List<String> values) => Padding(
      key: ValueKey<String>('server-summary-$key'),
      padding: const EdgeInsets.only(bottom: StashTokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: text.titleSmall),
          const SizedBox(height: StashTokens.space1),
          for (final String v in values) _PathText(v),
        ],
      ),
    );
    return SetupStepPage(
      icon: Icons.fact_check_outlined,
      title: l.serverSetupSummaryTitle,
      help: l.serverSetupSummaryHelp,
      problem: problem,
      primaryLabel: l.serverSetupRun,
      primaryKey: const ValueKey<String>('server-setup-run'),
      onPrimary: onRun,
      enterFocusNode: focusNode,
      children: <Widget>[
        row('config', l.serverSetupSummaryConfig, <String>[wizard.configFile]),
        row(
          'library',
          l.serverSetupSummaryLibrary,
          folders.isEmpty
              ? <String>[l.serverSetupSummaryNoFolders]
              : <String>[
                  for (final LibraryFolder f in folders) _folderLine(l, f),
                ],
        ),
        row('database', l.serverSetupDatabaseLabel, <String>[
          wizard.databaseFile,
        ]),
        row('generated', l.serverSetupGeneratedLabel, <String>[
          wizard.generatedFolder,
        ]),
        row('cache', l.serverSetupCacheLabel, <String>[wizard.cacheFolder]),
        row('blobs', l.serverSetupBlobsLabel, <String>[
          wizard.blobsFolder ?? l.serverSetupSummaryBlobsInDatabase,
        ]),
        if (wizard.plan.sfwContentMode)
          row('sfw', l.serverSetupSfwLabel, <String>[l.serverSetupSummaryOn]),
      ],
    );
  }

  static String _folderLine(AppLocalizations l, LibraryFolder f) {
    if (f.excludeVideo && f.excludeImage) {
      return l.serverSetupFolderNothing(f.path);
    }
    if (f.excludeVideo) return l.serverSetupFolderImagesOnly(f.path);
    if (f.excludeImage) return l.serverSetupFolderVideosOnly(f.path);
    return f.path;
  }
}

/// A server action in progress (setup, migration). It can't be left; the
/// job's progress and current sub-task show when the server reports them.
class ServerProgressStep extends StatelessWidget {
  const ServerProgressStep({
    super.key,
    required this.title,
    required this.help,
    this.job,
  });

  final String title;
  final String help;
  final ServerJobProgress? job;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final double? value = job?.progress;
    final List<String> tasks = job?.subTasks ?? const <String>[];
    return SetupStepPage(
      key: const ValueKey<String>('server-progress'),
      icon: Icons.hourglass_top_rounded,
      title: title,
      help: help,
      children: <Widget>[
        Semantics(
          label: title,
          value: value == null
              ? null
              : l.serverMigrateProgress((value * 100).round()),
          child: LinearProgressIndicator(value: value),
        ),
        if (value != null) ...<Widget>[
          const SizedBox(height: StashTokens.space2),
          Text(
            l.serverMigrateProgress((value * 100).round()),
            key: const ValueKey<String>('server-progress-percent'),
          ),
        ],
        for (final String t in tasks)
          Padding(
            padding: const EdgeInsets.only(top: StashTokens.space1),
            child: Text(
              t,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: StashPalette.of(context).textMuted),
            ),
          ),
      ],
    );
  }
}

/// The server is set up: optional ffmpeg download, then connect.
class ServerReadyStep extends StatelessWidget {
  const ServerReadyStep({
    super.key,
    required this.wizard,
    required this.onDownloadChanged,
    required this.onContinue,
    required this.focusNode,
    this.problem,
  });

  final ServerWizardState wizard;
  final ValueChanged<bool> onDownloadChanged;
  final VoidCallback onContinue;
  final FocusNode focusNode;
  final String? problem;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return SetupStepPage(
      icon: Icons.task_alt_rounded,
      title: l.serverSetupReadyTitle,
      help: l.serverSetupReadyHelp,
      problem: problem,
      primaryLabel: l.serverSetupContinue,
      primaryKey: const ValueKey<String>('server-ready-continue'),
      onPrimary: onContinue,
      enterFocusNode: focusNode,
      children: <Widget>[
        if (wizard.status.ffmpegMissing) ...<Widget>[
          SetupWarningLine(
            icon: Icons.info_outline_rounded,
            text: l.serverSetupFFmpegMissing,
          ),
          CheckboxListTile(
            key: const ValueKey<String>('server-download-ffmpeg'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: wizard.downloadFFmpeg,
            onChanged: (bool? v) => onDownloadChanged(v ?? false),
            title: Text(l.serverSetupFFmpegDownload),
          ),
        ],
      ],
    );
  }
}

/// The database needs a migration: what it means, the backup, then
/// "Update database".
class ServerMigrateStep extends StatefulWidget {
  const ServerMigrateStep({
    super.key,
    required this.wizard,
    required this.onBackupChanged,
    required this.onRun,
    required this.focusNode,
    this.problem,
  });

  final ServerWizardState wizard;
  final void Function({bool? enabled, String? path}) onBackupChanged;
  final VoidCallback onRun;
  final FocusNode focusNode;
  final String? problem;

  @override
  State<ServerMigrateStep> createState() => _ServerMigrateStepState();
}

class _ServerMigrateStepState extends State<ServerMigrateStep> {
  late final TextEditingController _path = TextEditingController(
    text: widget.wizard.backupPath,
  );

  @override
  void dispose() {
    _path.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ServerWizardState w = widget.wizard;
    final ServerSetupStatus s = w.status;
    return SetupStepPage(
      icon: Icons.upgrade_rounded,
      title: l.serverMigrateTitle,
      help: l.serverMigrateHelp(
        '${s.databaseSchema ?? '?'}',
        '${s.appSchema ?? '?'}',
      ),
      problem: widget.problem,
      primaryLabel: l.serverMigrateRun,
      primaryKey: const ValueKey<String>('server-migrate-run'),
      onPrimary: widget.onRun,
      enterFocusNode: widget.focusNode,
      children: <Widget>[
        SetupWarningLine(
          icon: Icons.warning_amber_rounded,
          text: l.serverMigrateIrreversible,
        ),
        SwitchListTile(
          key: const ValueKey<String>('server-migrate-backup'),
          contentPadding: EdgeInsets.zero,
          value: w.backupEnabled,
          onChanged: (bool v) => widget.onBackupChanged(enabled: v),
          title: Text(l.serverMigrateBackupLabel),
        ),
        TextField(
          key: const ValueKey<String>('server-migrate-backup-path'),
          controller: _path,
          enabled: w.backupEnabled,
          onChanged: (String v) => widget.onBackupChanged(path: v),
          decoration: InputDecoration(
            labelText: l.serverMigrateBackupPath,
            helperText: l.serverMigrateBackupHelp,
            helperMaxLines: 2,
          ),
        ),
      ],
    );
  }
}
