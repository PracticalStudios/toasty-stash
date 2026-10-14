import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/connection/server_setup_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'setup_messages.dart';
import 'setup_step_page.dart';

/// Lists one folder on the server.
typedef ServerFolderLister = Future<Result<ServerDirectory>> Function(
  String? path,
);

/// The server's folder browser (the web UI's folder selector): opens at
/// [start] (or the server's home folder), walks folders on the server,
/// takes a typed path, and returns the chosen folder, or null. Long
/// content (D60.5): a full page on phones, a side panel on tablets.
Future<String?> showServerFolderPicker(
  BuildContext context, {
  required ServerFolderLister list,
  String? start,
}) => showStashWindow<String>(
  context,
  kind: StashWindowKind.page,
  label: AppLocalizations.of(context).serverSetupPickerTitle,
  builder: (BuildContext _) => ServerFolderPicker(list: list, start: start),
);

/// Body of the folder browser.
class ServerFolderPicker extends StatefulWidget {
  const ServerFolderPicker({super.key, required this.list, this.start});

  final ServerFolderLister list;
  final String? start;

  @override
  State<ServerFolderPicker> createState() => _ServerFolderPickerState();
}

class _ServerFolderPickerState extends State<ServerFolderPicker> {
  final TextEditingController _path = TextEditingController();
  ServerDirectory? _dir;
  Failure? _failure;
  bool _loading = true;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    final String? start = widget.start;
    _open(start == null || start.trim().isEmpty ? null : start.trim());
  }

  @override
  void dispose() {
    _path.dispose();
    super.dispose();
  }

  Future<void> _open(String? path) async {
    final int request = ++_request;
    setState(() {
      _loading = true;
      _failure = null;
    });
    final Result<ServerDirectory> r = await widget.list(path);
    if (!mounted || request != _request) return;
    setState(() {
      _loading = false;
      switch (r) {
        case Ok<ServerDirectory>(:final value):
          _dir = value;
          _path.text = value.path;
        case Err<ServerDirectory>(:final failure):
          _failure = failure;
      }
    });
  }

  String _name(String full) {
    final String base = ServerSetupStatus.baseName(full);
    return base.isEmpty ? full : base;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final ServerDirectory? dir = _dir;
    return StashWindowFrame(
      title: l.serverSetupPickerTitle,
      footer: Wrap(
        alignment: WrapAlignment.end,
        spacing: StashTokens.space3,
        children: <Widget>[
          StashButton(
            key: const ValueKey<String>('folder-picker-cancel'),
            label: l.commonCancel,
            variant: StashButtonVariant.text,
            onPressed: () => Navigator.of(context).pop(),
          ),
          StashButton(
            key: const ValueKey<String>('folder-picker-use'),
            label: l.serverSetupPickerUse,
            variant: StashButtonVariant.filled,
            onPressed: dir == null || _loading || _failure != null
                ? null
                : () => Navigator.of(context).pop(dir.path),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: StashTokens.space2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: StashTokens.space5),
            child: TextField(
              key: const ValueKey<String>('folder-picker-path'),
              controller: _path,
              textInputAction: TextInputAction.go,
              onSubmitted: (String v) => _open(v.trim()),
              decoration: InputDecoration(
                labelText: l.serverSetupPickerPathLabel,
                suffixIcon: IconButton(
                  key: const ValueKey<String>('folder-picker-go'),
                  tooltip: l.serverSetupPickerGo,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  onPressed: () => _open(_path.text.trim()),
                ),
              ),
            ),
          ),
          if (_loading)
            const LinearProgressIndicator(minHeight: 2)
          else
            const SizedBox(height: 2),
          if (_failure != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space5,
              ),
              child: SetupInlineProblem(
                text: l.serverSetupPickerFailed(
                  connectionFailureText(l, _failure!),
                ),
              ),
            ),
          Expanded(
            child: ListView(
              key: const ValueKey<String>('folder-picker-list'),
              children: <Widget>[
                if (dir?.parent != null)
                  ListTile(
                    key: const ValueKey<String>('folder-picker-up'),
                    leading: const Icon(Icons.arrow_upward_rounded),
                    title: Text(l.serverSetupPickerUp),
                    subtitle: Text(dir!.parent!),
                    onTap: _loading ? null : () => _open(dir.parent),
                  ),
                if (dir != null && dir.directories.isEmpty && !_loading)
                  Padding(
                    padding: const EdgeInsets.all(StashTokens.space5),
                    child: Text(
                      l.serverSetupPickerEmpty,
                      style: text.bodyMedium?.copyWith(
                        color: StashPalette.of(context).textMuted,
                      ),
                    ),
                  ),
                if (dir != null)
                  for (final String sub in dir.directories)
                    ListTile(
                      key: ValueKey<String>('folder-picker-item:$sub'),
                      leading: const Icon(Icons.folder_outlined),
                      title: Text(_name(sub)),
                      onTap: _loading ? null : () => _open(sub),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
