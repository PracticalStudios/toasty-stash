import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart' show retryCredentialReadProvider;
import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/feedback/top_toast.dart';
import '../state/server_actions.dart';
import '../state/settings_providers.dart';
import 'settings_text.dart';

void _toast(BuildContext context, String text) =>
    showStashToast(context, message: text);

/// Asks for confirmation; true when confirmed.
Future<bool> confirmAction(
  BuildContext context, {
  required String body,
  required String confirm,
  bool danger = false,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (BuildContext c) => AlertDialog(
      content: Text(body),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(c).pop(false),
          child: Text(l.settingsCancel),
        ),
        FilledButton(
          key: const ValueKey<String>('settings-confirm'),
          style: danger
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(c).colorScheme.error,
                  foregroundColor: Theme.of(c).colorScheme.onError,
                )
              : null,
          onPressed: () => Navigator.of(c).pop(true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Server login (username/password) — set, change, remove.
class LoginPanel extends ConsumerStatefulWidget {
  const LoginPanel({super.key});

  @override
  ConsumerState<LoginPanel> createState() => _LoginPanelState();
}

class _LoginPanelState extends ConsumerState<LoginPanel> {
  bool _busy = false;

  Future<void> _set(
    String username,
    String password, {
    required bool removing,
  }) async {
    final AppLocalizations l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final Result<LoginChangeResult> r = await ref
        .read(settingsServerActionsProvider)
        .setLogin(username: username, password: password);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (r) {
      case Ok<LoginChangeResult>(value: LoginChangeResult(:final keyFailure)):
        _toast(
          context,
          keyFailure != null
              ? l.settingsLoginKeyFailed(SettingsText.failure(l, keyFailure))
              : (removing ? l.settingsLoginRemoved : l.settingsLoginSaved),
        );
      case Err<LoginChangeResult>(:final failure):
        _toast(context, SettingsText.failure(l, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AsyncValue<Result<String>?> login = ref.watch(loginNameProvider);
    final String? name = login.value?.valueOrNull;
    final Failure? failure = login.value?.failureOrNull;
    final bool hasLogin = name != null && name.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ListTile(
          key: const ValueKey<String>('login-status'),
          leading: Icon(hasLogin ? Icons.lock_outline : Icons.lock_open),
          title: Text(
            login.isLoading
                ? '…'
                : failure != null
                ? SettingsText.failure(l, failure)
                : hasLogin
                ? l.settingsLoginAs(name)
                : l.settingsLoginNone,
          ),
        ),
        if (_busy) const LinearProgressIndicator(),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            0,
            StashTokens.space4,
            StashTokens.space3,
          ),
          child: Wrap(
            spacing: StashTokens.space2,
            runSpacing: StashTokens.space2,
            children: <Widget>[
              OutlinedButton(
                key: const ValueKey<String>('login-set'),
                onPressed: _busy || name == null
                    ? null
                    : () async {
                        final (String, String)? creds =
                            await showDialog<(String, String)>(
                              context: context,
                              builder: (BuildContext c) => _LoginDialog(
                                initialName: name,
                                adding: !hasLogin,
                              ),
                            );
                        if (creds != null) {
                          await _set(creds.$1, creds.$2, removing: false);
                        }
                      },
                child: Text(
                  hasLogin ? l.settingsLoginChange : l.settingsLoginSet,
                ),
              ),
              if (hasLogin)
                OutlinedButton(
                  key: const ValueKey<String>('login-remove'),
                  onPressed: _busy
                      ? null
                      : () async {
                          if (await confirmAction(
                            context,
                            body: l.settingsLoginRemoveConfirm,
                            confirm: l.settingsLoginRemove,
                            danger: true,
                          )) {
                            await _set('', '', removing: true);
                          }
                        },
                  child: Text(l.settingsLoginRemove),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoginDialog extends StatefulWidget {
  const _LoginDialog({required this.initialName, required this.adding});
  final String initialName;
  final bool adding;

  @override
  State<_LoginDialog> createState() => _LoginDialogState();
}

class _LoginDialogState extends State<_LoginDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initialName,
  );
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  String? _nameError;
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l) {
    setState(() {
      _nameError = _name.text.trim().isEmpty ? l.settingsErrorRequired : null;
      _passwordError = _password.text.isEmpty ? l.settingsErrorRequired : null;
      _confirmError = _password.text != _confirm.text
          ? l.settingsLoginMismatch
          : null;
    });
    if (_nameError != null || _passwordError != null || _confirmError != null) {
      return;
    }
    Navigator.of(context).pop((_name.text.trim(), _password.text));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.adding ? l.settingsLoginSet : l.settingsLoginChange),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (widget.adding)
              Padding(
                padding: const EdgeInsets.only(bottom: StashTokens.space3),
                child: Text(l.settingsLoginEnableNote),
              ),
            TextField(
              key: const ValueKey<String>('login-username'),
              controller: _name,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l.settingsLoginUsername,
                errorText: _nameError,
              ),
            ),
            TextField(
              key: const ValueKey<String>('login-password'),
              controller: _password,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: l.settingsLoginPassword,
                errorText: _passwordError,
              ),
            ),
            TextField(
              key: const ValueKey<String>('login-confirm'),
              controller: _confirm,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: l.settingsLoginPasswordConfirm,
                errorText: _confirmError,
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
          key: const ValueKey<String>('login-ok'),
          onPressed: () => _submit(l),
          child: Text(l.settingsSave),
        ),
      ],
    );
  }
}

/// This app's API key for the server: show/copy, create new, remove.
class ApiKeyPanel extends ConsumerStatefulWidget {
  const ApiKeyPanel({super.key});

  @override
  ConsumerState<ApiKeyPanel> createState() => _ApiKeyPanelState();
}

class _ApiKeyPanelState extends ConsumerState<ApiKeyPanel> {
  String? _shown;
  bool _retrying = false;
  bool _busy = false;

  Future<void> _run(Future<Result<void>> Function() action, String done) async {
    final AppLocalizations l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _shown = null;
    });
    final Result<void> r = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    _toast(
      context,
      r.failureOrNull == null
          ? done
          : SettingsText.failure(l, r.failureOrNull!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AsyncValue<bool> keyState = ref.watch(hasStoredApiKeyProvider);
    // A failed read is unknown, not "no key" (stuck-UI 11): say so and
    // offer Retry instead of the no-key line.
    final bool keyUnread = keyState.hasError;
    final bool hasKey = !keyUnread && (keyState.value ?? false);
    final String? login = ref.watch(loginNameProvider).value?.valueOrNull;
    final bool hasLogin = login != null && login.isNotEmpty;
    final SettingsServerActions actions = ref.read(
      settingsServerActionsProvider,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ListTile(
          key: const ValueKey<String>('api-key-status'),
          leading: const Icon(Icons.vpn_key_outlined),
          title: Text(
            keyUnread
                ? l.settingsFailureGeneric
                : hasKey
                ? l.settingsApiKeyInUse
                : l.settingsApiKeyNone,
          ),
          subtitle: _shown != null
              ? SelectableText(
                  _shown!,
                  key: const ValueKey<String>('api-key-value'),
                )
              : (!hasLogin ? Text(l.settingsApiKeyNeedsLogin) : null),
          trailing: keyUnread
              ? IconButton(
                  key: const ValueKey<String>('api-key-retry'),
                  tooltip: l.settingsRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  // Reopens the session too when the key answers (D223).
                  onPressed: _retrying
                      ? null
                      : () async {
                          setState(() => _retrying = true);
                          await ref.read(retryCredentialReadProvider)();
                          if (!mounted) return;
                          setState(() => _retrying = false);
                          ref.invalidate(hasStoredApiKeyProvider);
                        },
                )
              : hasKey
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    IconButton(
                      key: const ValueKey<String>('api-key-show'),
                      tooltip: _shown == null
                          ? l.settingsApiKeyShow
                          : l.settingsApiKeyHide,
                      icon: Icon(
                        _shown == null
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () async {
                        if (_shown != null) {
                          setState(() => _shown = null);
                          return;
                        }
                        final Result<String?> key = await actions
                            .storedApiKey();
                        if (!context.mounted) return;
                        if (key case Err<String?>()) {
                          _toast(context, l.settingsFailureGeneric);
                          return;
                        }
                        setState(() => _shown = key.valueOrNull);
                      },
                    ),
                    IconButton(
                      key: const ValueKey<String>('api-key-copy'),
                      tooltip: l.settingsApiKeyCopy,
                      icon: const Icon(Icons.copy_outlined),
                      onPressed: () async {
                        final Result<String?> read = await actions
                            .storedApiKey();
                        if (!context.mounted) return;
                        if (read case Err<String?>()) {
                          _toast(context, l.settingsFailureGeneric);
                          return;
                        }
                        final String? key = read.valueOrNull;
                        if (key == null) return;
                        await Clipboard.setData(ClipboardData(text: key));
                        if (context.mounted) {
                          _toast(context, l.settingsApiKeyCopied);
                        }
                      },
                    ),
                  ],
                )
              : null,
        ),
        if (_busy) const LinearProgressIndicator(),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            0,
            StashTokens.space4,
            StashTokens.space3,
          ),
          child: Wrap(
            spacing: StashTokens.space2,
            runSpacing: StashTokens.space2,
            children: <Widget>[
              OutlinedButton(
                key: const ValueKey<String>('api-key-generate'),
                onPressed: _busy || !hasLogin
                    ? null
                    : () async {
                        if (await confirmAction(
                          context,
                          body: l.settingsApiKeyGenerateConfirm,
                          confirm: l.settingsApiKeyGenerate,
                        )) {
                          await _run(
                            actions.regenerateApiKey,
                            l.settingsApiKeyGenerated,
                          );
                        }
                      },
                child: Text(l.settingsApiKeyGenerate),
              ),
              OutlinedButton(
                key: const ValueKey<String>('api-key-clear'),
                onPressed: _busy || !hasLogin
                    ? null
                    : () async {
                        if (await confirmAction(
                          context,
                          body: l.settingsApiKeyClearConfirm,
                          confirm: l.settingsApiKeyClear,
                          danger: true,
                        )) {
                          await _run(
                            actions.clearApiKey,
                            l.settingsApiKeyCleared,
                          );
                        }
                      },
                child: Text(l.settingsApiKeyClear),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
