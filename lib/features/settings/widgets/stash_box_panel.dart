import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/models/settings/server_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/feedback/top_toast.dart';
import '../state/server_actions.dart';
import 'security_panels.dart';
import 'settings_text.dart';

/// Stash-box instances (`general.stashBoxes`): add, edit, delete, test.
/// Each change is written at once (the list carries API keys, so it is not
/// kept in the section draft); keys of untouched entries are preserved.
class StashBoxPanel extends ConsumerStatefulWidget {
  const StashBoxPanel({super.key, required this.boxes});

  final List<StashBoxEntry> boxes;

  @override
  ConsumerState<StashBoxPanel> createState() => _StashBoxPanelState();
}

class _StashBoxPanelState extends ConsumerState<StashBoxPanel> {
  bool _busy = false;

  List<StashBoxEdit> _keepAll() => <StashBoxEdit>[
    for (int i = 0; i < widget.boxes.length; i++)
      StashBoxEdit(entry: widget.boxes[i], keepKeyOf: i),
  ];

  Future<void> _save(List<StashBoxEdit> edits) async {
    final AppLocalizations l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final Result<void> r = await ref
        .read(settingsServerActionsProvider)
        .saveStashBoxes(edits);
    if (!mounted) return;
    setState(() => _busy = false);
    showStashToast(
      context,
      message: r.failureOrNull == null
          ? l.settingsStashBoxSaved
          : SettingsText.failure(l, r.failureOrNull!),
    );
  }

  Future<void> _edit(int? index) async {
    final StashBoxEdit? edit = await showDialog<StashBoxEdit>(
      context: context,
      builder: (BuildContext c) => StashBoxDialog(
        index: index,
        initial: index == null ? null : widget.boxes[index],
        takenNames: <String>{
          for (int i = 0; i < widget.boxes.length; i++)
            if (i != index) widget.boxes[i].name.trim(),
        },
      ),
    );
    if (edit == null) return;
    final List<StashBoxEdit> list = _keepAll();
    if (index == null) {
      list.add(edit);
    } else {
      list[index] = edit;
    }
    await _save(list);
  }

  Future<void> _delete(int index) async {
    final AppLocalizations l = AppLocalizations.of(context);
    if (!await confirmAction(
      context,
      body: l.settingsStashBoxDeleteConfirm(widget.boxes[index].name),
      confirm: l.settingsStashBoxDelete,
      danger: true,
    )) {
      return;
    }
    await _save(_keepAll()..removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (_busy) const LinearProgressIndicator(),
        if (widget.boxes.isEmpty) ListTile(title: Text(l.settingsStashBoxNone)),
        for (int i = 0; i < widget.boxes.length; i++)
          ListTile(
            key: ValueKey<String>('stash-box-$i'),
            leading: const Icon(Icons.cloud_outlined),
            title: Text(widget.boxes[i].name),
            subtitle: Text(widget.boxes[i].endpoint),
            onTap: _busy ? null : () => _edit(i),
            trailing: IconButton(
              key: ValueKey<String>('stash-box-delete-$i'),
              tooltip: l.settingsStashBoxDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _busy ? null : () => _delete(i),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space1,
            StashTokens.space4,
            StashTokens.space3,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: const ValueKey<String>('stash-box-add'),
              onPressed: _busy ? null : () => _edit(null),
              icon: const Icon(Icons.add),
              label: Text(l.settingsStashBoxAdd),
            ),
          ),
        ),
      ],
    );
  }
}

/// Add/edit dialog for one stash-box instance. Pops with a [StashBoxEdit].
class StashBoxDialog extends ConsumerStatefulWidget {
  const StashBoxDialog({
    super.key,
    required this.index,
    required this.initial,
    required this.takenNames,
  });

  /// Index in the server list when editing; null when adding.
  final int? index;
  final StashBoxEntry? initial;
  final Set<String> takenNames;

  @override
  ConsumerState<StashBoxDialog> createState() => _StashBoxDialogState();
}

class _StashBoxDialogState extends ConsumerState<StashBoxDialog> {
  late final TextEditingController _endpoint = TextEditingController(
    text: widget.initial?.endpoint ?? '',
  );
  late final TextEditingController _name = TextEditingController(
    text: widget.initial?.name ?? '',
  );
  final TextEditingController _key = TextEditingController();
  late final TextEditingController _rate = TextEditingController(
    text:
        '${widget.initial?.maxRequestsPerMinute ?? StashBoxEntry.defaultMaxRequestsPerMinute}',
  );
  final Map<String, String> _errors = <String, String>{};
  String? _testResult;
  bool _testing = false;

  bool get _adding => widget.index == null;

  @override
  void dispose() {
    _endpoint.dispose();
    _name.dispose();
    _key.dispose();
    _rate.dispose();
    super.dispose();
  }

  StashBoxEdit? _validate(AppLocalizations l) {
    _errors.clear();
    final Uri? uri = Uri.tryParse(_endpoint.text.trim());
    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      _errors['endpoint'] = l.settingsStashBoxEndpointInvalid;
    }
    final String name = _name.text.trim();
    if (name.isEmpty) {
      _errors['name'] = l.settingsErrorRequired;
    } else if (widget.takenNames.contains(name)) {
      _errors['name'] = l.settingsStashBoxNameTaken;
    }
    final String key = _key.text.trim();
    if (_adding && key.isEmpty) _errors['key'] = l.settingsErrorRequired;
    final int? rate = int.tryParse(_rate.text.trim());
    if (rate == null || rate < 1 || rate > 10000) {
      _errors['rate'] = l.settingsErrorRange('1', '10000');
    }
    setState(() {});
    if (_errors.isNotEmpty) return null;
    return StashBoxEdit(
      entry: StashBoxEntry(
        endpoint: _endpoint.text.trim(),
        name: name,
        maxRequestsPerMinute: rate!,
      ),
      apiKey: key.isEmpty ? null : key,
      keepKeyOf: key.isEmpty ? widget.index : null,
    );
  }

  Future<void> _test(AppLocalizations l) async {
    final StashBoxEdit? edit = _validate(l);
    if (edit == null) return;
    setState(() {
      _testing = true;
      _testResult = null;
    });
    final Result<StashBoxValidation> r = await ref
        .read(settingsServerActionsProvider)
        .validateStashBox(
          edit.entry,
          apiKey: edit.apiKey,
          keepKeyOf: edit.keepKeyOf,
        );
    if (!mounted) return;
    setState(() {
      _testing = false;
      _testResult = switch (r) {
        Ok<StashBoxValidation>(:final value) =>
          value.valid
              ? l.settingsStashBoxValid
              : l.settingsStashBoxInvalid(value.status),
        Err<StashBoxValidation>(:final failure) => SettingsText.failure(
          l,
          failure,
        ),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(_adding ? l.settingsStashBoxAdd : l.settingsStashBoxEdit),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              key: const ValueKey<String>('stash-box-endpoint'),
              controller: _endpoint,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l.settingsStashBoxEndpoint,
                hintText: l.settingsStashBoxEndpointHint,
                errorText: _errors['endpoint'],
              ),
            ),
            TextField(
              key: const ValueKey<String>('stash-box-name'),
              controller: _name,
              decoration: InputDecoration(
                labelText: l.settingsStashBoxName,
                errorText: _errors['name'],
              ),
            ),
            TextField(
              key: const ValueKey<String>('stash-box-key'),
              controller: _key,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: l.settingsStashBoxApiKey,
                helperText: _adding ? null : l.settingsStashBoxApiKeyKeep,
                errorText: _errors['key'],
              ),
            ),
            TextField(
              key: const ValueKey<String>('stash-box-rate'),
              controller: _rate,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l.settingsStashBoxRate,
                errorText: _errors['rate'],
              ),
            ),
            if (_testing)
              const Padding(
                padding: EdgeInsets.only(top: StashTokens.space3),
                child: LinearProgressIndicator(),
              ),
            if (_testResult != null)
              Padding(
                padding: const EdgeInsets.only(top: StashTokens.space3),
                child: Text(
                  _testResult!,
                  key: const ValueKey<String>('stash-box-test-result'),
                ),
              ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('stash-box-test'),
          onPressed: _testing ? null : () => _test(l),
          child: Text(l.settingsStashBoxValidate),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.settingsCancel),
        ),
        FilledButton(
          key: const ValueKey<String>('stash-box-ok'),
          onPressed: () {
            final StashBoxEdit? edit = _validate(l);
            if (edit != null) Navigator.of(context).pop(edit);
          },
          child: Text(l.settingsSave),
        ),
      ],
    );
  }
}
