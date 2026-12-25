import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/connection/address_cleaner.dart' show CleanAccepted;
import '../../../data/connection/proxy_settings.dart';
import '../../../data/connection/server_address.dart';
import '../../../data/media/media_url.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// One custom-header row of the Advanced section.
class ProxyHeaderRow {
  ProxyHeaderRow([String name = '', String value = ''])
    : name = TextEditingController(text: name),
      value = TextEditingController(text: value);

  final TextEditingController name;
  final TextEditingController value;

  /// The value came from the saved settings and was not retyped.
  bool fromSaved = false;

  /// Host the value was saved or typed for (lowercase, IPv6 in brackets);
  /// null = typed before any address, bound at the next Connect.
  String? valueHost;

  /// The value is shown instead of dots (the eye toggle).
  bool revealed = false;

  void dispose() {
    name.dispose();
    value.dispose();
  }
}

/// State of the server's Advanced section (D115): proxy sign-in and custom
/// headers. Owned by the setup screen; values stay in memory until the
/// server is saved to the secure store.
class ProxyForm extends ChangeNotifier {
  final TextEditingController username = TextEditingController();
  final TextEditingController password = TextEditingController();
  final List<ProxyHeaderRow> rows = <ProxyHeaderRow>[];

  /// The user changed something here in this flow; untouched, an edited
  /// server keeps its saved settings.
  bool dirty = false;

  /// The user changed a field by hand (not the automatic clearing of values
  /// that belong to another host, which sets only [dirty]).
  bool userEdited = false;

  bool expanded = false;
  bool passwordRevealed = false;

  /// The password came from the saved settings and was not retyped.
  bool passwordFromSaved = false;

  /// Host the password was saved or typed for (see
  /// [ProxyHeaderRow.valueHost]).
  String? passwordHost;

  /// The saved server address the loaded values belong to; null once
  /// they were cleared or when nothing was loaded (review M1).
  ServerAddress? loadedFor;

  /// Why the last Connect was refused; cleared by the next edit.
  ProxySettingsProblem? problem;

  /// Fills the form with [settings] saved for [forAddress] (not an edit).
  void load(ProxySettings settings, {ServerAddress? forAddress}) {
    if (dirty) return;
    username.text = settings.username;
    password.text = settings.password;
    passwordFromSaved = settings.password.isNotEmpty;
    final String? savedHost = forAddress?.hostPart.toLowerCase();
    passwordHost = savedHost;
    for (final ProxyHeaderRow r in rows) {
      r.dispose();
    }
    rows
      ..clear()
      ..addAll(<ProxyHeaderRow>[
        for (final ProxyHeader h in settings.headers)
          ProxyHeaderRow(h.name, h.value)
            ..fromSaved = true
            ..valueHost = savedHost,
      ]);
    loadedFor = settings.isEmpty ? null : forAddress;
    notifyListeners();
  }

  /// Whether a saved value (not retyped) is still in the form.
  bool get hasSavedValues =>
      (passwordFromSaved && password.text.isNotEmpty) ||
      rows.any((ProxyHeaderRow r) => r.fromSaved && r.value.text.isNotEmpty);

  /// [read] without the saved values that were not retyped (their header
  /// rows, and the sign-in when its password is a saved one): what may go
  /// to an origin other than [loadedFor]'s (review R2-M1).
  ProxySettings readWithoutSaved() {
    final bool keepSignIn = !(passwordFromSaved && password.text.isNotEmpty);
    return ProxySettings(
      username: keepSignIn ? username.text.trim() : '',
      password: keepSignIn ? password.text : '',
      headers: <ProxyHeader>[
        for (final ProxyHeaderRow r in rows)
          if (!(r.fromSaved && r.value.text.isNotEmpty) &&
              (r.name.text.trim().isNotEmpty || r.value.text.trim().isNotEmpty))
            ProxyHeader(r.name.text.trim(), r.value.text.trim()),
      ],
    );
  }

  /// Whether [typed] can name another origin than [saved] (review R2-M1):
  /// another host, or a scheme or port that differs once a missing port
  /// is read as the typed scheme's default. A missing scheme stays open
  /// here; the setup controller binds saved values to the exact saved
  /// origin whatever the probe picks.
  static bool movedFrom(CleanAccepted typed, ServerAddress saved) {
    if (typed.host.toLowerCase() != saved.hostPart.toLowerCase()) return true;
    final String? scheme = typed.scheme;
    if (scheme != null && scheme != saved.base.scheme) return true;
    final int? port =
        typed.port ?? (scheme == null ? null : (scheme == 'https' ? 443 : 80));
    return port != null && port != saved.base.port;
  }

  /// Before a Connect to [typed] (review M1): every secret value (proxy
  /// password, header values) saved or typed for another host is cleared
  /// — header names and the username stay — and the section asks for
  /// them again. A saved value is also cleared when [typed] names another
  /// origin than [loadedFor] ([movedFrom]; a missing port reads as the
  /// scheme's default). Values typed before any address are bound to
  /// [typed]'s host. So a secret is never sent to, or saved for, a host
  /// it was not entered for. Returns whether anything was cleared.
  bool dropSecretsNotFor(CleanAccepted typed) {
    final String host = typed.host.toLowerCase();
    final ServerAddress? saved = loadedFor;
    final bool savedMoved = saved != null && movedFrom(typed, saved);
    bool stale(String? fieldHost, bool fromSaved) =>
        (fieldHost != null && fieldHost != host) || (fromSaved && savedMoved);
    bool cleared = false;
    if (password.text.isNotEmpty && stale(passwordHost, passwordFromSaved)) {
      password.clear();
      passwordFromSaved = false;
      cleared = true;
    }
    passwordHost = host;
    for (final ProxyHeaderRow r in rows) {
      if (r.value.text.isNotEmpty && stale(r.valueHost, r.fromSaved)) {
        r.value.clear();
        r.fromSaved = false;
        cleared = true;
      }
      r.valueHost = host;
    }
    if (savedMoved || (saved != null && saved.hostPart.toLowerCase() != host)) {
      loadedFor = null;
    }
    if (cleared) {
      problem = ProxySettingsProblem(
        ProxyProblemKind.reenterValues,
        host: host,
      );
      expanded = true;
      dirty = true;
    }
    notifyListeners();
    return cleared;
  }

  /// What the form holds (empty header rows are left out).
  ProxySettings read() => ProxySettings(
    username: username.text.trim(),
    password: password.text,
    headers: <ProxyHeader>[
      for (final ProxyHeaderRow r in rows)
        if (r.name.text.trim().isNotEmpty || r.value.text.trim().isNotEmpty)
          ProxyHeader(r.name.text.trim(), r.value.text.trim()),
    ],
  );

  /// Checks the form before Connect; opens the section on a problem.
  bool validate() {
    problem = read().validate();
    if (problem != null) expanded = true;
    notifyListeners();
    return problem == null;
  }

  void edited() {
    dirty = true;
    userEdited = true;
    problem = null;
    notifyListeners();
  }

  void toggle() {
    expanded = !expanded;
    notifyListeners();
  }

  void addRow() {
    rows.add(ProxyHeaderRow());
    edited();
  }

  void removeRow(ProxyHeaderRow row) {
    rows.remove(row);
    row.dispose();
    edited();
  }

  void reveal(ProxyHeaderRow? row) {
    if (row == null) {
      passwordRevealed = !passwordRevealed;
    } else {
      row.revealed = !row.revealed;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    username.dispose();
    password.dispose();
    for (final ProxyHeaderRow r in rows) {
      r.dispose();
    }
    super.dispose();
  }
}

/// Server edit › Advanced (D115 Q2 A): closed by default, for servers
/// behind a reverse proxy. Proxy sign-in (basic auth), custom headers with
/// hidden values, where they are sent, and the "How?" note for login-page
/// proxies.
class ProxySettingsSection extends StatelessWidget {
  const ProxySettingsSection({
    super.key,
    required this.form,
    required this.host,
    this.forceOpen = false,
    this.cleartext = false,
    this.currentHost,
  });

  /// The cleaned host of the address field now (lowercase, IPv6 in
  /// brackets): a secret typed now belongs to it (review M1).
  final String? currentHost;

  final ProxyForm form;

  /// The host the headers go to (named in the help line).
  final String host;

  /// A proxy refused the last check: the section opens by itself.
  final bool forceOpen;

  /// The address is plain `http://` outside the local network.
  final bool cleartext;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: form,
    builder: (BuildContext context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final bool open = form.expanded || forceOpen || form.problem != null;
    final Widget header = Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        key: const ValueKey<String>('proxy-advanced'),
        onTap: form.toggle,
        borderRadius: BorderRadius.circular(StashTokens.radiusMd),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: StashTokens.minTouchTarget,
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.shield_outlined, color: p.textMuted),
              const SizedBox(width: StashTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(l.proxyAdvancedTitle, style: text.titleSmall),
                    Text(
                      l.proxyAdvancedSubtitle,
                      style: text.bodySmall?.copyWith(color: p.textMuted),
                    ),
                  ],
                ),
              ),
              AnimatedRotation(
                turns: open ? 0.5 : 0,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : StashTokens.durMicro,
                child: Icon(Icons.expand_more_rounded, color: p.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
    if (!open) return header;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        header,
        _label(context, l.proxySignInHeader),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: TextField(
                key: const ValueKey<String>('proxy-username'),
                controller: form.username,
                autocorrect: false,
                enableSuggestions: false,
                onChanged: (_) => form.edited(),
                decoration: InputDecoration(labelText: l.proxyUsernameLabel),
              ),
            ),
            const SizedBox(width: StashTokens.space3),
            Expanded(
              child: TextField(
                key: const ValueKey<String>('proxy-password'),
                controller: form.password,
                obscureText: !form.passwordRevealed,
                autocorrect: false,
                enableSuggestions: false,
                onChanged: (_) {
                  form.passwordFromSaved = false;
                  form.passwordHost = currentHost;
                  form.edited();
                },
                decoration: InputDecoration(
                  labelText: l.proxyPasswordLabel,
                  suffixIcon: _eye(l, form.passwordRevealed, () {
                    form.reveal(null);
                  }),
                ),
              ),
            ),
          ],
        ),
        _help(context, l.proxySignInHelp),
        _label(context, l.proxyHeadersHeader),
        for (int i = 0; i < form.rows.length; i++) _row(context, l, i),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: StashButton(
            key: const ValueKey<String>('proxy-add-header'),
            label: l.proxyAddHeader,
            icon: Icons.add_rounded,
            variant: StashButtonVariant.outline,
            size: StashButtonSize.small,
            onPressed: form.addRow,
          ),
        ),
        if (form.problem != null)
          Padding(
            padding: const EdgeInsets.only(top: StashTokens.space2),
            child: Semantics(
              liveRegion: true,
              child: Text(
                proxySettingsProblemText(l, form.problem!, form.read()),
                key: const ValueKey<String>('proxy-problem'),
                style: text.bodyMedium?.copyWith(color: p.dangerInk),
              ),
            ),
          ),
        if (cleartext) _help(context, l.proxyCleartextWarning),
        _help(context, l.proxyScopeHelp(host)),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const ValueKey<String>('proxy-how-link'),
            style: TextButton.styleFrom(
              minimumSize: const Size(
                StashTokens.minTouchTarget,
                StashTokens.minTouchTarget,
              ),
              foregroundColor: p.accentText,
            ),
            onPressed: () => showProxyHow(context),
            icon: const Icon(
              Icons.help_outline_rounded,
              size: StashTokens.iconSm,
            ),
            label: Text(l.proxyHowLink),
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, AppLocalizations l, int i) {
    final ProxyHeaderRow r = form.rows[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: StashTokens.space2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: TextField(
              key: ValueKey<String>('proxy-header-name-$i'),
              controller: r.name,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (_) => form.edited(),
              decoration: InputDecoration(labelText: l.proxyHeaderNameLabel),
            ),
          ),
          const SizedBox(width: StashTokens.space2),
          Expanded(
            child: TextField(
              key: ValueKey<String>('proxy-header-value-$i'),
              controller: r.value,
              obscureText: !r.revealed,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (_) {
                r.fromSaved = false;
                r.valueHost = currentHost;
                form.edited();
              },
              decoration: InputDecoration(
                labelText: l.proxyHeaderValueLabel,
                suffixIcon: _eye(l, r.revealed, () => form.reveal(r)),
              ),
            ),
          ),
          IconButton(
            key: ValueKey<String>('proxy-header-remove-$i'),
            tooltip: l.proxyRemoveHeaderSemantic(r.name.text.trim()),
            icon: const Icon(Icons.close_rounded),
            onPressed: () => form.removeRow(r),
          ),
        ],
      ),
    );
  }

  static Widget _eye(AppLocalizations l, bool revealed, VoidCallback onTap) =>
      IconButton(
        tooltip: revealed ? l.proxyHideValueSemantic : l.proxyShowValueSemantic,
        icon: Icon(
          revealed ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        ),
        onPressed: onTap,
      );

  static Widget _label(BuildContext context, String label) => Padding(
    padding: const EdgeInsets.only(
      top: StashTokens.space4,
      bottom: StashTokens.space2,
    ),
    child: Semantics(
      header: true,
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: StashPalette.of(context).textMuted),
      ),
    ),
  );

  static Widget _help(BuildContext context, String line) => Padding(
    padding: const EdgeInsets.only(top: StashTokens.space2),
    child: Text(
      line,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: StashPalette.of(context).textMuted),
    ),
  );
}

/// Plain words for a proxy-settings problem (the row's header name when
/// there is one).
String proxySettingsProblemText(
  AppLocalizations l,
  ProxySettingsProblem problem,
  ProxySettings settings,
) {
  final int? row = problem.row;
  final String name = row != null && row < settings.headers.length
      ? settings.headers[row].name
      : '';
  return switch (problem.kind) {
    ProxyProblemKind.emptyName => l.proxyProblemEmptyName,
    ProxyProblemKind.badName => l.proxyProblemBadName,
    ProxyProblemKind.reservedName => l.proxyProblemReserved(name),
    ProxyProblemKind.duplicateName => l.proxyProblemDuplicate(name),
    ProxyProblemKind.authorizationWithSignIn => l.proxyProblemAuthorization,
    ProxyProblemKind.emptyValue => l.proxyProblemEmptyValue(name),
    ProxyProblemKind.badValue => l.proxyProblemBadValue,
    ProxyProblemKind.colonInUsername => l.proxyProblemColon,
    ProxyProblemKind.passwordWithoutUser => l.proxyProblemNoUser,
    ProxyProblemKind.reenterValues => l.proxyProblemReenter(problem.host ?? ''),
  };
}

/// The paths the app needs past a login page: queries (and the live
/// updates socket, same path) plus every Stash media route.
final String proxyAppPaths = <String>[
  '/graphql',
  for (final String r in MediaUrlResolver.stashMediaRoutes) '/$r',
].join(', ');

/// "How to let the app through" (D115 Q4 A): what the owner of a
/// login-page proxy (Authelia, Authentik, Cloudflare Access, oauth2-proxy)
/// can change so the app gets in.
Future<void> showProxyHow(BuildContext context) {
  final AppLocalizations l = AppLocalizations.of(context);
  final TextTheme text = Theme.of(context).textTheme;
  Widget line(String s) => Padding(
    padding: const EdgeInsets.only(bottom: StashTokens.space3),
    child: Text(s, style: text.bodyMedium),
  );
  return showDialog<void>(
    context: context,
    builder: (BuildContext c) => AlertDialog(
      title: Text(l.proxyHowTitle),
      content: SingleChildScrollView(
        child: Column(
          key: const ValueKey<String>('proxy-how'),
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            line(l.proxyHowIntro),
            line(l.proxyHowPaths(proxyAppPaths)),
            line(l.proxyHowToken),
            line(l.proxyHowCloudflare),
            line(l.proxyHowKeepPassword),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('proxy-how-close'),
          onPressed: () => Navigator.of(c).pop(),
          child: Text(l.landingWhereClose),
        ),
      ],
    ),
  );
}
