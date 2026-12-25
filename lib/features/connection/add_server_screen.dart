import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/session/session_providers.dart'
    show credentialStoreProvider, serversProvider;
import '../../core/result.dart';
import '../../data/connection/address_cleaner.dart';
import '../../data/connection/proxy_check.dart';
import '../../data/connection/proxy_settings.dart';
import '../../data/connection/server_address.dart';
import '../../data/connection/server_probe.dart';
import '../../data/connection/server_setup_repository.dart';
import '../../data/connection/stash_server.dart';
import '../../l10n/app_localizations.dart';
import 'edit_merge_offer.dart';
import 'landing/connect_address_page.dart';
import 'landing/connected_page.dart';
import 'landing/landing_parts.dart';
import 'landing/status_line.dart' show shortAddress;
import 'recent_servers.dart';
import 'setup/address_step.dart';
import 'setup/credentials_step.dart';
import 'setup/proxy_section.dart';
import 'setup/server_folder_picker.dart';
import 'setup/server_setup_steps.dart';
import 'setup/server_wizard_state.dart';
import 'setup/setup_controller.dart';
import 'setup/setup_messages.dart';
import 'setup/setup_state.dart';
import 'setup/setup_step_page.dart';
import 'setup/setup_steps.dart';

/// One-time server setup (owner finding O-F6), with the D51.1 connect
/// screen (variant A "One field, live answer"): address with a live answer
/// → parallel check → certificate / unencrypted / sign-in only when needed
/// → Connected (about 1 s, Rename there) → Home. A fresh Stash continues into its own
/// first-run setup, and a server whose database is out of date into the
/// migration (P5.6). Also the edit-server flow; [signIn] opens it
/// on the credentials step (E13 recovery). Steps slide forward and back,
/// the keyboard opens on each step's field, Enter moves on.
class AddServerScreen extends ConsumerStatefulWidget {
  const AddServerScreen({
    super.key,
    this.editServerId,
    this.signIn = false,
    this.checkNow = false,
    this.openAdvanced = false,
  });

  /// Server being edited; null when adding a new one.
  final String? editServerId;

  /// Start on the credentials step (the saved sign-in was rejected).
  final bool signIn;

  /// Check the saved server as soon as the screen opens (editing only):
  /// a server that needs a database update goes to the migration step.
  final bool checkNow;

  /// Open on the address step with Advanced open (editing only): the
  /// proxy refused the app mid-session (D246 Q1 A).
  final bool openAdvanced;

  @override
  ConsumerState<AddServerScreen> createState() => _AddServerScreenState();
}

class _AddServerScreenState extends ConsumerState<AddServerScreen> {
  final TextEditingController _url = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _apiKey = TextEditingController();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final FocusNode _urlFocus = FocusNode();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _credentialFocus = FocusNode();
  final FocusNode _stepFocus = FocusNode();

  /// Server edit › Advanced: reverse-proxy settings (D115).
  final ProxyForm _proxy = ProxyForm();

  /// Whether the edited server's saved proxy settings have been read (always
  /// true when adding). Until then, or when the read failed or timed out
  /// (stuck-UI 11), an untouched Advanced section is empty because nothing
  /// was read, not because nothing is saved: it must not be sent as "none",
  /// which the save would write over the saved secrets.
  late bool _savedProxyKnown = widget.editServerId == null;

  /// Username and password first when adding (D51.1); the saved-key edit
  /// flow starts on the API key.
  late AuthMode _mode = widget.editServerId == null
      ? AuthMode.password
      : AuthMode.apiKey;

  /// Explicit opt-in for plain `http://` to a public host (E12).
  bool _allowUnencrypted = false;

  /// The user typed into the address, so a late prefill must not
  /// overwrite it.
  bool _touched = false;

  /// The name last filled in from the suggestion; a different text means
  /// the user typed one, which a later suggestion must not overwrite.
  String _suggestedName = '';

  /// Name remembered with the picked or prefilled suggestion (O-F4).
  String _rememberedName = '';

  late final SetupArgs _args = (
    editServerId: widget.editServerId,
    signIn: widget.signIn,
  );

  SetupController get _controller =>
      ref.read(setupControllerProvider(_args).notifier);

  @override
  void initState() {
    super.initState();
    final SetupState s = ref.read(setupControllerProvider(_args));
    final ServerAddress? address = s.address;
    if (address != null) {
      _url.text = address.display;
      _allowUnencrypted = s.allowUnencrypted;
    } else {
      _prefillFromRecent();
    }
    _urlFocus.addListener(_refresh);
    _proxy.addListener(_onProxy);
    if (widget.openAdvanced) _proxy.expanded = true;
    _focusStep(s.step);
    final String? editId = widget.editServerId;
    if (editId != null) unawaited(_loadSavedProxy(editId, address));
    if (widget.checkNow && widget.editServerId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_controller.checkSaved());
      });
    }
  }

  /// The edited server's saved proxy settings, shown (values hidden)
  /// under Advanced. Bound to the saved server's own address from the
  /// registry, never the flow's current one: a Connect pressed before the
  /// reads return moves the flow to a probed candidate (review R3-L1).
  /// Values that cannot be bound to an address are not loaded at all:
  /// unbound, they would follow whatever address is typed next.
  Future<void> _loadSavedProxy(String editId, ServerAddress? fallback) async {
    ServerAddress? saved;
    try {
      saved = (await ref.read(serversProvider.future)).registry
          .byId(editId)
          ?.address;
    } on Object {
      saved = null;
    }
    final ServerAddress? forAddress = saved ?? fallback;
    if (!mounted || forAddress == null) return;
    final Result<ProxySettings> r = await ref
        .read(credentialStoreProvider)
        .readProxySettings(editId);
    if (!mounted) return;
    if (r case Ok<ProxySettings>(:final value)) {
      _savedProxyKnown = true;
      _proxy.load(value, forAddress: forAddress);
    }
  }

  /// Adding: prefill the address with the last entry typed on this device
  /// (O-F4), once the stored list has loaded.
  Future<void> _prefillFromRecent() async {
    await ref.read(recentServersProvider.notifier).ready;
    if (!mounted || _touched) return;
    final RecentServer? last = ref.read(recentServersProvider).firstOrNull;
    if (last == null) return;
    _fill(last);
  }

  void _fill(RecentServer entry) {
    _url.text = entry.address;
    _url.selection = TextSelection.collapsed(offset: _url.text.length);
    _rememberedName = entry.name;
    _refresh();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _pickRecent(RecentServer entry) {
    _touched = true;
    _fill(entry);
    _urlFocus.unfocus();
  }

  /// Focuses the field (or, without one, the step) of [step] once it is
  /// on screen, so the keyboard opens there.
  void _focusStep(SetupStep step) {
    final FocusNode? node = switch (step) {
      SetupStep.address => _urlFocus,
      SetupStep.credentials => _credentialFocus,
      // The Connected screen opens Home by itself; the keyboard stays
      // down until Rename.
      SetupStep.name => null,
      SetupStep.unencrypted ||
      SetupStep.certificate ||
      SetupStep.serverWelcome ||
      SetupStep.serverLibrary ||
      SetupStep.serverStorage ||
      SetupStep.serverSummary ||
      SetupStep.serverReady ||
      SetupStep.migrate => _stepFocus,
      SetupStep.checking ||
      SetupStep.serverRunning ||
      SetupStep.migrating => null,
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (node == null) {
        FocusManager.instance.primaryFocus?.unfocus();
      } else {
        node.requestFocus();
      }
    });
  }

  /// The form's own problem (a wrong value, or secrets cleared for a new
  /// host) must put the section on the page even when the door was never
  /// used, so Connect never fails without a visible reason (review P1-1).
  bool _proxyProblemShown = false;

  void _onProxy() {
    final bool has = _proxy.problem != null;
    if (has == _proxyProblemShown) return;
    _proxyProblemShown = has;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _proxy.removeListener(_onProxy);
    _urlFocus.removeListener(_refresh);
    for (final ChangeNotifier c in <ChangeNotifier>[
      _url,
      _name,
      _apiKey,
      _username,
      _password,
      _urlFocus,
      _nameFocus,
      _credentialFocus,
      _stepFocus,
      _proxy,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Intents.
  // -------------------------------------------------------------------------

  void _submitAddress([ProbeFound? known]) {
    final AddressClean clean = cleanAddress(_url.text);
    final String? host = clean is CleanAccepted ? clean.host : null;
    // Review M1: secrets never follow the address to another host. Any
    // value saved or typed for another host (or a saved one when the
    // typed scheme or port changed) is cleared, and the section asks for
    // it again before anything is sent.
    if (clean is CleanAccepted && _proxy.dropSecretsNotFor(clean)) return;
    // Proxy settings the user changed, or has open on screen, go with this
    // check (D115); a problem in them stops it here, shown in the open
    // section. Never opened, an edited server's saved ones are used only
    // while its origin stays the same (the controller's rule).
    final bool shown =
        _proxy.expanded ||
        ref.read(setupControllerProvider(_args)).problem is ProxyProblem;
    if ((_proxy.dirty || (shown && _savedProxyKnown)) && host != null) {
      if (!_proxy.validate()) return;
      // Saved values stay bound to the saved origin (review R2-M1): the
      // controller sends only the retyped ones anywhere else.
      final ServerAddress? savedFor = _proxy.loadedFor;
      _controller.setProxy(
        _proxy.read(),
        host: host,
        savedOrigin: _proxy.hasSavedValues ? savedFor?.origin : null,
        withoutSaved: _proxy.readWithoutSaved(),
        edited: _proxy.userEdited,
      );
    }
    final ServerAddress? typed =
        known?.address ?? ServerAddress.tryParse(_url.text);
    final RecentServer? remembered = typed == null
        ? null
        : ref
              .read(recentServersProvider)
              .where((RecentServer r) => r.key == typed.canonical)
              .firstOrNull;
    _controller.submitAddress(
      _url.text,
      name: remembered?.name ?? _rememberedName,
      known: known,
    );
  }

  /// "Use https": the address the user typed becomes the https one. (The
  /// probe's own choices never rewrite the field; the status line names
  /// the address that worked.)
  void _useHttps() {
    unawaited(_controller.useHttps());
    final ServerAddress? now = ref.read(setupControllerProvider(_args)).address;
    if (now != null) _url.text = now.display;
  }

  /// The screen itself is rewriting the address (D246 Q3): not an edit,
  /// so the problem on screen stays.
  bool _rewriting = false;

  /// D246 Q3 A: the proxy asks for its sign-in and the address held
  /// `user:pass@`: the pair moves into Advanced as the proxy sign-in, bound
  /// to that host, and leaves the address field (memory only).
  void _moveSignInToProxy(({String username, String password}) pair) {
    // Once only: the field no longer holds the pair afterwards. Defensive:
    // no current path fires this twice, but a second call must never
    // overwrite a proxy password the user has since corrected.
    if (!_url.text.contains('@')) return;
    final AddressClean clean = cleanAddress(_url.text);
    if (clean is! CleanAccepted) return;
    _proxy.username.text = pair.username;
    _proxy.password.text = pair.password;
    _proxy.passwordFromSaved = false;
    _proxy.passwordHost = clean.host.toLowerCase();
    _proxy.expanded = true;
    _proxy.edited();
    final String bare = _url.text.trim().replaceFirstMapped(
      // Up to the last @ before the path: a password may hold an @.
      RegExp(r'^((?:[a-zA-Z][a-zA-Z0-9+.-]*://)?)[^/]*@'),
      (Match m) => m[1]!,
    );
    _rewriting = true;
    try {
      _url.text = bare;
      _url.selection = TextSelection.collapsed(offset: bare.length);
    } finally {
      _rewriting = false;
    }
    _refresh();
  }

  void _edited() {
    if (_rewriting) return;
    _touched = true;
    _rememberedName = '';
    _controller.clearProblem();
    _refresh();
  }

  /// The found address, collapsed, with "Change" (D51.1 variant A).
  Widget? _summary(
    AppLocalizations l,
    SetupState s, {
    required String title,
    required IconData icon,
  }) {
    final ServerAddress? a = s.address;
    if (a == null) return null;
    return AddressSummary(
      address: a,
      title: title,
      icon: icon,
      onChange: _controller.changeAddress,
    );
  }

  /// Fills the sign-in fields from a typed `user:pass@` (memory only).
  void _prefillSignIn(SetupState s) {
    final String? user = s.signInUsername;
    if (user == null || _username.text.isNotEmpty) return;
    _username.text = user;
    _password.text = s.signInPassword ?? '';
    setState(() => _mode = AuthMode.password);
  }

  void _submitCredentials() => _controller.submitCredentials(
    SetupCredentials(
      mode: _mode,
      apiKey: _apiKey.text,
      username: _username.text,
      password: _password.text,
    ),
  );

  /// A new server may be one already saved reached another way (Tailscale
  /// at one place, the home network at another): the same-server offer
  /// comes first, and "keep as new server" (or No) saves it as before.
  /// Editing an address that turns out to be ANOTHER saved server offers
  /// to merge the two instead; "keep both" (or No) saves the edit as before.
  bool _deciding = false;

  Future<void> _done() async {
    if (!_deciding) {
      setState(() => _deciding = true);
      final bool handled = await offerSameServerOrMerge(
        context,
        ref,
        controller: _controller,
        args: _args,
        editId: widget.editServerId,
      );
      if (!mounted) return;
      setState(() => _deciding = false);
      if (handled) return;
    }
    final Result<StashServer> saved = await _controller.finish(_name.text);
    if (saved.isOk && mounted) context.go(AppRoutes.home);
  }

  // Server-setup branch (P5.6). Every server action is confirmed first.

  Future<String?> _pickFolder(String? start) {
    final ServerAccess? access = _controller.currentAccess;
    if (access == null) return Future<String?>.value();
    final ServerSetupRepository repo = _controller.currentRepository;
    return showServerFolderPicker(
      context,
      start: start,
      list: (String? path) => repo.directory(access, path),
    );
  }

  Future<void> _addLibraryFolder() async {
    final String? picked = await _pickFolder(null);
    if (picked != null && mounted) _controller.addLibraryFolder(picked);
  }

  Future<void> _submitLibrary(ServerWizardState w) async {
    if (w.plan.folders.isEmpty) {
      final AppLocalizations l = AppLocalizations.of(context);
      final bool ok = await confirmServerAction(
        context,
        title: l.serverSetupEmptyLibraryTitle,
        body: l.serverSetupEmptyLibraryBody,
        confirmLabel: l.serverSetupContinue,
      );
      if (!ok || !mounted) return;
    }
    _controller.submitLibrary();
  }

  Future<void> _runServerSetup() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool ok = await confirmServerAction(
      context,
      title: l.serverSetupConfirmTitle,
      body: l.serverSetupConfirmBody,
      confirmLabel: l.serverSetupRun,
    );
    if (ok && mounted) await _controller.runServerSetup();
  }

  Future<void> _runMigration(ServerWizardState w) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool noBackup = !w.backupEnabled || w.backupPath.trim().isEmpty;
    final bool ok = await confirmServerAction(
      context,
      title: l.serverMigrateConfirmTitle,
      body: l.serverMigrateConfirmBody,
      confirmLabel: l.serverMigrateRun,
      warning: noBackup ? l.serverMigrateConfirmNoBackup : null,
    );
    if (ok && mounted) await _controller.runMigration();
  }

  void _back() {
    if (_controller.back()) return;
    if (context.canPop()) context.pop();
  }

  // -------------------------------------------------------------------------
  // Build.
  // -------------------------------------------------------------------------

  /// D157 Q3 Y: while adding, the Connect check right after the address
  /// stays on the landing page (field dimmed, Connect busy) instead of the
  /// separate Checking page, which editing and later steps still use.
  bool _inlineChecking(SetupState s) =>
      widget.editServerId == null &&
      s.step == SetupStep.checking &&
      s.history.lastOrNull == SetupStep.address;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SetupState s = ref.watch(setupControllerProvider(_args));
    ref.listen<SetupStep>(
      setupControllerProvider(_args).select((SetupState x) => x.step),
      (SetupStep? before, SetupStep now) {
        if (now == SetupStep.credentials) {
          _prefillSignIn(ref.read(setupControllerProvider(_args)));
        }
        if (ref.read(setupControllerProvider(_args)).problem case ProxyProblem(
          movedSignIn: final pair?,
        )) {
          _moveSignInToProxy(pair);
        }
        if (now == SetupStep.name && _name.text == _suggestedName) {
          _suggestedName = ref
              .read(setupControllerProvider(_args))
              .suggestedName;
          _name.text = _suggestedName;
        }
        _focusStep(now);
      },
    );
    final bool first = s.history.length <= 1 && s.step != SetupStep.checking;
    // The landing page's busy Connect already shows an inline check.
    final bool busy =
        (kProgressSteps.contains(s.step) && !_inlineChecking(s)) || s.saving;
    // First run opens straight on the connect screen, and the Connected
    // screen stands alone: no bar there (landing round 2). This must not
    // use context.canPop(): a scan or help window open on top is a route
    // too, and it made the bar pop in behind the window (D85.4 §11 side
    // finding). The page's own route stays first under those windows.
    final bool isRoot = ModalRoute.of(context)?.isFirst ?? true;
    final bool bare =
        ((s.step == SetupStep.address || s.step == SetupStep.checking) &&
            s.history.length <= 1 &&
            isRoot) ||
        s.step == SetupStep.name;

    return PopScope(
      canPop: first,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) _controller.back();
      },
      child: Scaffold(
        appBar: bare
            ? null
            : AppBar(
                automaticallyImplyLeading: false,
                leading: first && isRoot
                    ? null
                    : BackButton(
                        key: const ValueKey<String>('setup-back'),
                        onPressed: _back,
                      ),
                title: Text(
                  widget.editServerId == null
                      ? l.connectionAddServerTitle
                      : l.connectionEditServerTitle,
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(2),
                  child: busy
                      ? const LinearProgressIndicator(minHeight: 2)
                      : const SizedBox(height: 2),
                ),
              ),
        body: SafeArea(
          child: SetupStepSwitcher(
            step: _inlineChecking(s) ? SetupStep.address : s.step,
            forward: s.forward,
            child: _step(l, s),
          ),
        ),
      ),
    );
  }

  Widget _advanced(AppLocalizations l, SetupState s) {
    final ServerAddress? typed = ServerAddress.tryParse(_url.text);
    final String text = _url.text.trim().toLowerCase();
    return ProxySettingsSection(
      form: _proxy,
      host: typed?.base.host ?? l.proxyThisServer,
      currentHost: switch (cleanAddress(_url.text)) {
        final CleanAccepted c => c.host.toLowerCase(),
        _ => null,
      },
      forceOpen: s.problem is ProxyProblem,
      // Review L5: from the parsed address, not the typed prefix.
      cleartext: _cleartextTarget(text, typed, s.address),
    );
  }

  /// The address is reached over plain http outside the local network
  /// (D246 Q5 A, only for plain http): typed `http://`, or typed without a
  /// scheme when the check ended on plain http for that host. A
  /// scheme-less address that connects over https shows no line.
  static bool _cleartextTarget(
    String text,
    ServerAddress? typed,
    ServerAddress? checked,
  ) {
    if (typed == null || typed.isPrivate) return false;
    if (text.startsWith('http://')) return true;
    if (text.contains('://')) return false;
    return checked != null &&
        !checked.isHttps &&
        checked.base.host == typed.base.host;
  }

  /// What a proxy didn't let through, for the Connected screen (D115).
  static String? _reachWarning(AppLocalizations l, ProxyReach? reach) {
    if (reach == null) return null;
    final int? media = reach.mediaStatus;
    if (media != null) return l.proxyReachMediaBlocked(media);
    if (!reach.liveUpdates) return l.proxyReachLiveBlocked;
    return null;
  }

  Widget _step(AppLocalizations l, SetupState s) {
    final String? problem = s.problem == null
        ? null
        : setupProblemText(l, s.problem!);
    switch (_inlineChecking(s) ? SetupStep.address : s.step) {
      case SetupStep.address:
        return ConnectAddressPage(
          connecting: _inlineChecking(s),
          connectingAddress: s.address == null
              ? null
              : shortAddress(s.address!),
          controller: _url,
          focusNode: _urlFocus,
          suggestions: recentSuggestions(
            ref.watch(recentServersProvider),
            _url.text,
          ),
          onEdited: _edited,
          onPick: _pickRecent,
          onRemove: (RecentServer r) =>
              ref.read(recentServersProvider.notifier).remove(r),
          onConnect: _submitAddress,
          problem: s.problem,
          onUseHttps: s.problem is SslRequiredProblem ? _useHttps : null,
          editing: widget.editServerId != null,
          // Known only once the saved servers have loaded.
          firstRun: ref.watch(serversProvider).value?.servers.isEmpty ?? false,
          keyboardOpen: MediaQuery.viewInsetsOf(context).bottom > 0,
          advancedBuilder: (BuildContext _) => _advanced(l, s),
          forceOpenAdvanced:
              s.problem is ProxyProblem ||
              _proxy.problem != null ||
              widget.openAdvanced,
          // More options > Advanced (D157) shows the section open.
          onAdvancedOpened: () => _proxy.expanded = true,
          // Several addresses of one server (editing a saved server only).
          addressesBuilder: widget.editServerId == null
              ? null
              : (BuildContext _) =>
                    ServerAddressesSection(serverId: widget.editServerId!),
        );
      case SetupStep.unencrypted:
        return SetupUnencryptedStep(
          allowed: _allowUnencrypted,
          onAllowedChanged: (bool v) => setState(() => _allowUnencrypted = v),
          onNext: () =>
              _controller.submitUnencrypted(allowed: _allowUnencrypted),
          onUseHttps: _useHttps,
          focusNode: _stepFocus,
          problem: problem,
        );
      case SetupStep.checking:
        return SetupCheckingStep(
          address: s.address == null ? '' : shortAddress(s.address!),
        );
      case SetupStep.certificate:
        return SetupCertificateStep(
          certificate: s.certificate!,
          onTrust: _controller.trustCertificate,
          onDecline: _controller.declineCertificate,
          focusNode: _stepFocus,
          summary: _summary(
            l,
            s,
            title: l.landingSummaryOwnCert,
            icon: Icons.lock_outline_rounded,
          ),
        );
      case SetupStep.credentials:
        return SetupCredentialsStep(
          mode: _mode,
          onModeChanged: (AuthMode m) => setState(() => _mode = m),
          apiKey: _apiKey,
          username: _username,
          password: _password,
          firstFocus: _credentialFocus,
          onNext: _submitCredentials,
          // "Leave empty to keep the saved key" only where that key applies.
          editing: _controller.canKeepSavedKey,
          problem: problem,
          summary: _summary(
            l,
            s,
            title: l.landingSummaryLocked,
            icon: Icons.lock_outline_rounded,
          ),
        );
      case SetupStep.serverWelcome:
        return ServerWelcomeStep(
          wizard: s.wizard!,
          onNext: _controller.chooseConfigPlace,
          focusNode: _stepFocus,
        );
      case SetupStep.serverLibrary:
        return ServerLibraryStep(
          wizard: s.wizard!,
          onAdd: _addLibraryFolder,
          onRemove: _controller.removeLibraryFolder,
          onExclusions: _controller.setFolderExclusions,
          onSfwChanged: _controller.setSfwContentMode,
          onNext: () => _submitLibrary(s.wizard!),
          focusNode: _stepFocus,
          problem: problem,
        );
      case SetupStep.serverStorage:
        return ServerStorageStep(
          wizard: s.wizard!,
          onChanged: _controller.updateStorage,
          onBrowse: (StorageField _, String current) =>
              _pickFolder(current.isEmpty ? null : current),
          onNext: _controller.submitStorage,
          focusNode: _stepFocus,
        );
      case SetupStep.serverSummary:
        return ServerSummaryStep(
          wizard: s.wizard!,
          onRun: _runServerSetup,
          focusNode: _stepFocus,
          problem: problem,
        );
      case SetupStep.serverRunning:
        return ServerProgressStep(
          title: l.serverSetupRunningTitle,
          help: l.serverSetupRunningHelp,
        );
      case SetupStep.serverReady:
        return ServerReadyStep(
          wizard: s.wizard!,
          onDownloadChanged: _controller.setDownloadFFmpeg,
          onContinue: _controller.finishServerSetup,
          focusNode: _stepFocus,
          problem: problem,
        );
      case SetupStep.migrate:
        return ServerMigrateStep(
          wizard: s.wizard!,
          onBackupChanged: _controller.setBackup,
          onRun: () => _runMigration(s.wizard!),
          focusNode: _stepFocus,
          problem: problem,
        );
      case SetupStep.migrating:
        return ServerProgressStep(
          title: l.serverMigratingTitle,
          help: l.serverMigratingHelp,
          job: s.wizard?.job,
        );
      case SetupStep.name:
        return ConnectedPage(
          name: _name,
          nameFocus: _nameFocus,
          address: s.address == null ? '' : shortAddress(s.address!),
          version: s.success?.version.version ?? '',
          onDone: _done,
          saving: s.saving || _deciding,
          problem: problem,
          warning: _reachWarning(l, s.proxyReach),
        );
    }
  }
}
