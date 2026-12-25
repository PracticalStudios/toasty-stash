import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart' show StashPalette;
import 'setup_state.dart';
import 'setup_step_page.dart';

/// Sign-in step, only when the server asks for it (A3, D51.1): username
/// and password first (exchanged for a key; the password is never kept),
/// "Use an API key instead" second (show/hide, paste, and where to find
/// it in Stash). Under the address summary with "Change". Enter moves on;
/// the last field's Enter submits.
class SetupCredentialsStep extends StatefulWidget {
  const SetupCredentialsStep({
    super.key,
    required this.mode,
    required this.onModeChanged,
    required this.apiKey,
    required this.username,
    required this.password,
    required this.firstFocus,
    required this.onNext,
    required this.editing,
    this.problem,
    this.summary,
  });

  final AuthMode mode;
  final ValueChanged<AuthMode> onModeChanged;
  final TextEditingController apiKey;
  final TextEditingController username;
  final TextEditingController password;

  /// Focus of the first field of the chosen mode (key or username).
  final FocusNode firstFocus;
  final VoidCallback onNext;

  /// Editing a saved server: an empty key keeps the saved one.
  final bool editing;
  final String? problem;

  /// The found address, collapsed, with "Change" (adding a server).
  final Widget? summary;

  @override
  State<SetupCredentialsStep> createState() => _SetupCredentialsStepState();
}

class _SetupCredentialsStepState extends State<SetupCredentialsStep> {
  final FocusNode _passwordFocus = FocusNode();
  bool _showKey = false;
  bool _showPassword = false;

  @override
  void dispose() {
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    final String? text = data?.text?.trim();
    if (text == null || text.isEmpty || !mounted) return;
    widget.apiKey.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  Widget _toggle({
    required String keyName,
    required bool shown,
    required VoidCallback onPressed,
  }) {
    final AppLocalizations l = AppLocalizations.of(context);
    return IconButton(
      key: ValueKey<String>(keyName),
      tooltip: shown ? l.setupHideSecret : l.setupShowSecret,
      icon: Icon(
        shown ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      ),
      onPressed: onPressed,
    );
  }

  void _switch(AuthMode mode) {
    widget.onModeChanged(mode);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.firstFocus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool key = widget.mode == AuthMode.apiKey;
    final TextTheme text = Theme.of(context).textTheme;
    final Color muted = StashPalette.of(context).textMuted;
    return SetupStepPage(
      icon: widget.summary == null ? Icons.lock_outline_rounded : null,
      leading: widget.summary,
      title: l.landingSignInTitle,
      help: widget.editing ? l.setupCredentialsEditHelp : l.landingSignInHelp,
      problem: widget.problem,
      primaryLabel: l.landingSignIn,
      primaryKey: const ValueKey<String>('setup-next'),
      onPrimary: widget.onNext,
      children: <Widget>[
        if (key) ...<Widget>[
          TextField(
            key: const ValueKey<String>('connection-apikey'),
            controller: widget.apiKey,
            focusNode: widget.firstFocus,
            obscureText: !_showKey,
            autocorrect: false,
            enableSuggestions: false,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => widget.onNext(),
            decoration: InputDecoration(
              labelText: l.setupApiKeyLabel,
              helperText: widget.editing
                  ? l.connectionApiKeyKeepHint
                  : l.landingApiKeyWhere,
              helperMaxLines: 2,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    key: const ValueKey<String>('setup-paste'),
                    tooltip: l.setupPaste,
                    icon: const Icon(Icons.content_paste_rounded),
                    onPressed: _paste,
                  ),
                  _toggle(
                    keyName: 'setup-toggle-key',
                    shown: _showKey,
                    onPressed: () => setState(() => _showKey = !_showKey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: StashTokens.space2),
          _Link(
            key: const ValueKey<String>('setup-use-password'),
            label: l.landingUsePassword,
            onPressed: () => _switch(AuthMode.password),
          ),
        ] else ...<Widget>[
          TextField(
            key: const ValueKey<String>('connection-username'),
            controller: widget.username,
            focusNode: widget.firstFocus,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.username],
            onSubmitted: (_) => _passwordFocus.requestFocus(),
            decoration: InputDecoration(
              labelText: l.connectionUsernameLabel,
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: StashTokens.space3),
          TextField(
            key: const ValueKey<String>('connection-password'),
            controller: widget.password,
            focusNode: _passwordFocus,
            obscureText: !_showPassword,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.password],
            onSubmitted: (_) => widget.onNext(),
            decoration: InputDecoration(
              labelText: l.connectionPasswordLabel,
              prefixIcon: const Icon(Icons.password_rounded),
              suffixIcon: _toggle(
                keyName: 'setup-toggle-password',
                shown: _showPassword,
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
          ),
          const SizedBox(height: StashTokens.space2),
          _Link(
            key: const ValueKey<String>('setup-use-apikey'),
            label: l.landingUseApiKey,
            onPressed: () => _switch(AuthMode.apiKey),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: StashTokens.space2,
            ),
            child: Text(
              l.landingApiKeyWhere,
              style: text.bodySmall?.copyWith(color: muted),
            ),
          ),
        ],
      ],
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: StashTokens.space2),
        foregroundColor: StashPalette.of(context).accentText,
      ),
      onPressed: onPressed,
      child: Text(label),
    ),
  );
}
