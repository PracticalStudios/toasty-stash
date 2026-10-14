import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/models/settings/server_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../state/server_actions.dart';
import 'settings_text.dart';

/// Lets the user walk the server's folders (`directory` query) and returns
/// the chosen path, or null when cancelled.
Future<String?> showFolderPicker(BuildContext context, {String? start}) =>
    showDialog<String>(
      context: context,
      builder: (BuildContext c) => FolderPickerDialog(start: start),
    );

class FolderPickerDialog extends ConsumerStatefulWidget {
  const FolderPickerDialog({super.key, this.start});

  final String? start;

  @override
  ConsumerState<FolderPickerDialog> createState() => _FolderPickerDialogState();
}

class _FolderPickerDialogState extends ConsumerState<FolderPickerDialog> {
  DirectoryListing? _listing;
  Failure? _failure;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _open(widget.start, fallbackToRoot: true);
  }

  Future<void> _open(String? path, {bool fallbackToRoot = false}) async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    Result<DirectoryListing> r = await ref
        .read(settingsServerActionsProvider)
        .listFolders(path);
    if (r is Err<DirectoryListing> && fallbackToRoot && path != null) {
      r = await ref.read(settingsServerActionsProvider).listFolders(null);
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      switch (r) {
        case Ok<DirectoryListing>(:final value):
          _listing = value;
        case Err<DirectoryListing>(:final failure):
          _failure = failure;
      }
    });
  }

  String _name(String full) {
    final List<String> parts = full
        .split(RegExp(r'[\\/]'))
        .where((String p) => p.isNotEmpty)
        .toList();
    return parts.isEmpty ? full : parts.last;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final DirectoryListing? listing = _listing;
    return AlertDialog(
      title: Text(l.settingsFolderPickerTitle),
      content: SizedBox(
        width: 480,
        height: (MediaQuery.sizeOf(context).height * 0.5).clamp(160, 420),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (listing != null)
              Padding(
                padding: const EdgeInsets.only(bottom: StashTokens.space2),
                child: SelectableText(
                  listing.path,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            if (_loading) const LinearProgressIndicator(),
            if (_failure != null)
              Padding(
                padding: const EdgeInsets.all(StashTokens.space2),
                child: Text(
                  l.settingsFolderLoadFailed(
                    SettingsText.failure(l, _failure!),
                  ),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Expanded(
              child: listing == null
                  ? const SizedBox.shrink()
                  : ListView(
                      children: <Widget>[
                        if (listing.parent != null)
                          ListTile(
                            key: const ValueKey<String>('folder-up'),
                            leading: const Icon(Icons.arrow_upward),
                            title: Text(l.settingsFolderUp),
                            onTap: _loading
                                ? null
                                : () => _open(listing.parent),
                          ),
                        if (listing.directories.isEmpty)
                          ListTile(title: Text(l.settingsFolderEmpty)),
                        for (final String dir in listing.directories)
                          ListTile(
                            leading: const Icon(Icons.folder_outlined),
                            title: Text(_name(dir)),
                            onTap: _loading ? null : () => _open(dir),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.settingsCancel),
        ),
        FilledButton(
          key: const ValueKey<String>('folder-use'),
          onPressed: listing == null || _loading
              ? null
              : () => Navigator.of(context).pop(listing.path),
          child: Text(l.settingsFolderUse),
        ),
      ],
    );
  }
}
