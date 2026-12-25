import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/address_adding.dart';
import '../../../app/session/address_in_use.dart'
    show AddressInUse, addressInUseProvider;
import '../../../app/session/server_identity.dart' show ServerIdentityTarget;
import '../../../app/session/session_providers.dart';
import '../../../core/offline/connectivity.dart' show isConnectivityFailure;
import '../../../core/result.dart';
import '../../../data/connection/address_cleaner.dart';
import '../../../data/connection/connection_tester.dart';
import '../../../data/connection/credential_store.dart' show CredentialStore;
import '../../../data/connection/local_network.dart';
import '../../../data/connection/proxy_check.dart';
import '../../../data/connection/proxy_settings.dart';
import '../../../data/connection/server_address.dart';
import '../../../data/connection/server_probe.dart';
import '../../../data/connection/server_setup_models.dart';
import '../../../data/connection/server_setup_repository.dart';
import '../../../data/connection/stash_server.dart';
import '../../../data/connection/tls_trust.dart';
import '../landing/landing_services.dart';
import '../landing/live_check.dart' show sameSubnetSuggestion;
import '../recent_servers.dart';
import 'server_wizard_state.dart';
import 'setup_state.dart';

part 'saved_match_flow.dart';
part 'server_setup_flow.dart';

/// Which setup flow a controller runs: adding ([editServerId] null) or
/// editing a saved server; [signIn] opens the edit flow on the credentials
/// step (E13 recovery: the server rejected the saved sign-in).
typedef SetupArgs = ({String? editServerId, bool signIn});

/// Runs the one-time server setup (owner finding O-F6): address → automatic
/// check → certificate / unencrypted / credentials only when needed → name
/// → Done. Every check result moves to the step that can fix it, with the
/// problem shown inline there. A server that still needs its own first-run
/// setup or a database migration continues into that branch
/// ([_ServerSetupFlow], P5.6). Widgets only send intents here.
class SetupController extends Notifier<SetupState>
    with _ServerSetupFlow, _SavedMatchFlow {
  SetupController(this.args);

  final SetupArgs args;

  /// The key the last check sent after the user entered credentials in
  /// this flow (typed, or obtained through username/password). Memory
  /// only until saved to the secure store.
  String? _enteredKey;

  /// The user entered credentials in this flow; otherwise an edited
  /// server keeps its saved key.
  bool _keyEntered = false;

  /// Bumped per check, so a check the user backed out of is ignored.
  int _checkToken = 0;

  /// The key the last check sent (entered or saved); the setup branch
  /// talks to the server with it.
  @override
  String? _sentKey;

  /// The probe in flight, cancelled when the user backs out.
  ProbeRun? _run;

  /// `user:pass@` from the typed address (memory only).
  (String?, String?) _signIn = (null, null);

  /// Plain-http candidates to a public host, tried only after the opt-in.
  List<ServerAddress> _cleartext = const <ServerAddress>[];

  /// Reverse-proxy settings entered in this flow (D115); null = not
  /// touched, so an edited server keeps its saved ones. Memory only
  /// until saved to the secure store.
  @override
  ProxySettings? _proxyEntered;

  /// The user changed the Advanced section by hand ([setProxy] `edited`).
  @override
  bool _proxyEdited = false;

  /// The host [_proxyEntered] was entered for: it is sent to, and saved
  /// for, that host only. Lowercase, IPv6 in brackets.
  String? _proxyEnteredHost;

  /// Origin (`scheme://host:port`) of the saved values still inside
  /// [_proxyEntered]; null when none are (review R2-M1).
  @override
  String? _savedValuesOrigin;

  /// [_proxyEntered] without those saved values: all that may go to any
  /// other origin on the entered host.
  @override
  ProxySettings? _proxyWithoutSaved;

  /// The proxy headers the last check sent, bound to its address.
  @override
  ProxyHeaders _proxySent = ProxyHeaders.none;

  @override
  ProxyHeaders get _checkProxy => _proxySent;

  @override
  int get _currentCheck => _checkToken;

  @override
  String? get _lastCheckKey => _sentKey;

  @override
  String? get editServerId => args.editServerId;

  @override
  StashServer? get _editing => editServerId == null
      ? null
      : ref.read(serversProvider).value?.registry.byId(editServerId!);

  /// True when the edited server's saved API key may be used for
  /// [address]: only at the saved server's own origin (scheme, host,
  /// port). B15 / review R4-P1: another origin, including an https to http
  /// downgrade or another port, never gets the saved key, during the check
  /// or after Finish.
  bool _savedKeyAppliesTo(ServerAddress? address) {
    final StashServer? editing = _editing;
    return address != null &&
        editing != null &&
        editing.address.origin == address.origin;
  }

  /// Whether the credentials step may offer "leave empty to keep the saved
  /// key": an edit whose current address has the saved origin.
  ///
  /// Not when the last check withheld the saved key
  /// (a marked address): an empty submit would only repeat that check.
  bool get canKeepSavedKey =>
      _savedKeyAppliesTo(state.address) && !_savedKeyWithheld;

  /// The last check did not send the saved key of its own origin because
  /// the address is marked or not eligible ([_savedMayGo]).
  bool _savedKeyWithheld = false;

  @override
  SetupState build() {
    final StashServer? editing = _editing;
    if (editing == null) return const SetupState();
    final ServerAddress a = editing.address;
    final SetupState base = SetupState(
      address: a,
      // The saved server already had unencrypted access allowed.
      allowUnencrypted: a.needsCleartextOptIn,
      trustedCertSha256: editing.trustedCertSha256,
      suggestedName: editing.name,
    );
    if (!args.signIn) return base;
    return base.copyWith(
      step: SetupStep.credentials,
      history: const <SetupStep>[SetupStep.address, SetupStep.credentials],
    );
  }

  // -------------------------------------------------------------------------
  // Step intents.
  // -------------------------------------------------------------------------

  /// Connect on the address step (D51.1). The typed text is cleaned
  /// ([cleanAddress]), every candidate is probed at once, and the first
  /// that answers as Stash is used. [known] is the live check's winner for
  /// the same text: then nothing is sent twice. [name] is the name
  /// remembered with a picked suggestion (O-F4), if any.
  Future<void> submitAddress(
    String url, {
    String name = '',
    ProbeFound? known,
  }) async {
    if (_busy) return;
    final CleanAccepted clean;
    switch (cleanAddress(url)) {
      case CleanEmpty():
        state = state.copyWith(
          problem: const AddressProblem(ServerAddressProblem.empty),
        );
        return;
      case final CleanRejected r:
        state = state.copyWith(problem: CleanAddressProblem(r));
        return;
      case final CleanAccepted c:
        clean = c;
    }
    _signIn = (clean.username, clean.password);
    _cleartext = clean.cleartextCandidates;
    // B15: an unchanged edit checks exactly the saved address. The field
    // shows it without a default port, and the probe would try :9999
    // first, moving the server (and its saved key) to another origin.
    final StashServer? editing = _editing;
    if (editing != null && ServerAddress.tryParse(url) == editing.address) {
      _select(editing.address, name);
      _remember(editing.address, name);
      await _check();
      return;
    }
    if (known != null && clean.candidates.contains(known.address)) {
      await _useWinner(known, name);
      return;
    }
    final List<ServerAddress> safe = clean.safeCandidates;
    if (safe.isEmpty) {
      // Plain http to a public host: nothing is sent before the explicit
      // opt-in (E12). Remembered whether or not it works (O-F4).
      _select(_cleartext.first, name);
      _remember(_cleartext.first, name);
      if (!state.allowUnencrypted) {
        _goTo(SetupStep.unencrypted);
        return;
      }
      await _probeAndApply(_cleartext, clean, name);
      return;
    }
    _select(safe.first, name);
    await _probeAndApply(safe, clean, name);
  }

  /// Probes [candidates] (checking step) and moves to the step that fits.
  Future<void> _probeAndApply(
    List<ServerAddress> candidates,
    CleanAccepted clean,
    String name,
  ) async {
    final int token = _startCheck();
    final LandingServices services = ref.read(landingServicesProvider);
    final ProbeRun run = services.probe.start(candidates);
    _run = run;
    final ProbeOutcome outcome = await run.outcome;
    if (!ref.mounted || token != _checkToken) {
      run.cancel();
      return;
    }
    _run = null;
    switch (outcome) {
      case final ProbeFound found:
        await _useWinner(found, name, token: token);
        return;
      case ProbeCancelled():
        return;
      // The probe sends no proxy headers: with proxy settings entered, the
      // address that answered at all is checked again with them (D115).
      case ProbeNotStash(:final address, result: ConnectionError())
          when _enteredFor(address)?.isNotEmpty ?? false:
        _select(address, name);
        _remember(address, name);
        await _check();
        return;
      // D246 Q2: plain http that redirects to https on the same host;
      // the address step offers Switch to HTTPS with the target.
      case ProbeNotStash(:final address, result: final ConnectionSslRequired r)
          when r.redirectTo != null:
        _select(address, name);
        _remember(address, name);
        _apply(r, fromCredentials: false, token: token);
        return;
      case ProbeNotStash(:final address, result: ConnectionSslRequired())
          when candidates.length == 1:
        // A typed http:// address that only speaks https: the address
        // step offers "Use https" (the probe had nothing else to try).
        _select(address, name);
        _remember(address, name);
        _apply(
          const ConnectionSslRequired(),
          fromCredentials: false,
          token: token,
        );
        return;
      case ProbeNotStash() || ProbeNothing():
        break;
    }
    final ServerAddress shown = _shownOnFailure(candidates);
    _select(shown, name);
    _remember(shown, name);
    // https didn't answer; plain http to this public host needs the
    // opt-in first (E12).
    if (_cleartext.isNotEmpty &&
        !state.allowUnencrypted &&
        !candidates.first.needsCleartextOptIn) {
      _select(_cleartext.first, name);
      _goTo(SetupStep.unencrypted);
      return;
    }
    final SetupProblem problem;
    if (outcome case ProbeNothing(:final failure)) {
      final LocalNetworkInfo net = await services.network.read();
      if (!ref.mounted || token != _checkToken) return;
      problem = NothingAnsweredProblem(
        clean.host,
        failure,
        suggestion: sameSubnetSuggestion(clean, net.prefix),
        offLocalNetwork: isPrivateHost(clean.host) && net.offLocalNetwork,
      );
    } else {
      problem = NotStashProblem(
        clean.host,
        router: RegExp(r'^\d+\.\d+\.\d+\.1$').hasMatch(clean.host),
        noStashAtRoot: switch (outcome) {
          ProbeNotStash(
            result: ConnectionError(failure: StashNotFoundAtRootFailure()),
          ) =>
            true,
          _ => false,
        },
      );
    }
    _goTo(SetupStep.address, problem: problem);
  }

  /// Uses the probe's winner: its answer moves the flow on directly; an
  /// edited server (saved key), a pinned certificate or proxy settings
  /// are checked once more with them.
  Future<void> _useWinner(ProbeFound found, String name, {int? token}) async {
    _select(found.address, name, found: found);
    _remember(found.address, name);
    if (found.address.needsCleartextOptIn && !state.allowUnencrypted) {
      _goTo(SetupStep.unencrypted);
      return;
    }
    if (editServerId != null ||
        state.trustedCertSha256 != null ||
        (_enteredFor(found.address)?.isNotEmpty ?? false)) {
      await _check();
      return;
    }
    _apply(found.result, fromCredentials: false, token: token ?? _startCheck());
  }

  /// The address a failed probe reports and remembers: plain http on the
  /// local network (what a stock Stash serves), else the first candidate.
  static ServerAddress _shownOnFailure(List<ServerAddress> candidates) =>
      candidates.firstWhere(
        (ServerAddress a) => !a.isHttps && a.isPrivate,
        orElse: () => candidates.first,
      );

  /// Makes [address] the flow's address; a pin or an opt-in belongs to the
  /// address it was given for.
  void _select(ServerAddress address, String name, {ProbeFound? found}) {
    final bool same = address == state.address;
    // R5-I1: a key typed for another origin is not sent to this one. Saved
    // credentials are untouched; they follow only their own origin.
    final ServerAddress? previous = state.address;
    if (previous != null && previous.origin != address.origin) {
      _keyEntered = false;
      _enteredKey = null;
    }
    state = SetupState(
      step: state.step,
      history: state.history,
      forward: state.forward,
      address: address,
      allowUnencrypted: same && state.allowUnencrypted,
      trustedCertSha256: same ? state.trustedCertSha256 : null,
      suggestedName: _nameFor(address, name),
      found: found,
      signInUsername: _signIn.$1,
      signInPassword: _signIn.$2,
    );
  }

  /// Remembered whether or not the connection works (O-F4); only the
  /// normalized address and the name, never a secret.
  void _remember(ServerAddress address, String name) =>
      unawaited(ref.read(recentServersProvider.notifier).record(address, name));

  /// The proxy settings from the Advanced section (D115), used by the next
  /// check and saved with the server. The screen calls this only when the
  /// user edited or opened the section: untouched, an edited server keeps
  /// its saved settings (same origin only, [_proxyFor]).
  ///
  /// [savedOrigin] is the saved server's origin when [settings] still hold
  /// saved values the user did not retype; those go only to that exact
  /// origin (scheme, host and port). Anywhere else on [host] only
  /// [withoutSaved] is sent and saved (review R2-M1).
  ///
  /// [edited]: the user changed the section by hand; an
  /// emptied form is then "cleared on purpose", not "nothing retyped".
  void setProxy(
    ProxySettings settings, {
    required String host,
    String? savedOrigin,
    ProxySettings? withoutSaved,
    bool edited = false,
  }) {
    _proxyEntered = settings;
    _proxyEdited = edited;
    _proxyEnteredHost = host.toLowerCase();
    _savedValuesOrigin = savedOrigin;
    _proxyWithoutSaved = savedOrigin == null ? null : withoutSaved;
  }

  /// What entered settings [address] may get, or null for none: only on
  /// the host they were entered for (or its `.local` candidate, not for
  /// IPv6), and saved values only on their own origin.
  @override
  ProxySettings? _enteredFor(ServerAddress address) {
    final String? h = _proxyEnteredHost;
    if (h == null) return null;
    // hostPart keeps IPv6 brackets, as the cleaner's host does (R2-L1).
    final String host = address.hostPart.toLowerCase();
    final bool onHost = host == h || (!h.startsWith('[') && host == '$h.local');
    if (!onHost) return null;
    final String? savedOrigin = _savedValuesOrigin;
    if (savedOrigin != null && address.origin != savedOrigin) {
      return _proxyWithoutSaved ?? ProxySettings.none;
    }
    return _proxyEntered;
  }

  /// "Change" on the address summary: back to the address step.
  void changeAddress() {
    if (_busy) return;
    _goTo(SetupStep.address);
  }

  /// The user edited the address: an old problem no longer applies.
  void clearProblem() {
    if (state.problem == null || _busy) return;
    state = state.copyWith(clearProblem: true);
  }

  /// Next on the unencrypted step; [allowed] is the explicit opt-in (E12).
  Future<void> submitUnencrypted({required bool allowed}) async {
    if (_busy) return;
    if (!allowed) {
      state = state.copyWith(problem: const CleartextBlockedProblem());
      return;
    }
    state = state.copyWith(allowUnencrypted: true, clearProblem: true);
    final ServerAddress? a = state.address;
    if (_cleartext.length > 1 && a != null && _cleartext.contains(a)) {
      if (cleanAddress(a.display) case final CleanAccepted clean) {
        await _probeAndApply(_cleartext, clean, state.suggestedName);
        return;
      }
    }
    await _check();
  }

  /// Switches the address to `https://` and checks again: to the address
  /// the server redirected to when it did (D246 Q2), else the same one
  /// over https.
  Future<void> useHttps() async {
    final ServerAddress? address = state.address;
    if (address == null || _busy) return;
    final ServerAddress? redirect = switch (state.problem) {
      SslRequiredProblem(:final redirectTo) => redirectTo,
      _ => null,
    };
    final ServerAddress secure = redirect ?? address.withHttps();
    // A key typed here goes no further than the same host and port; a
    // redirect to another port asks for it again (R5-I1).
    if (secure.hostPart != address.hostPart ||
        secure.base.port != address.withHttps().base.port) {
      _keyEntered = false;
      _enteredKey = null;
    }
    state = SetupState(
      history: state.history,
      forward: state.forward,
      address: secure,
      suggestedName: state.suggestedName,
    );
    unawaited(ref.read(recentServersProvider.notifier).record(secure, ''));
    await _check();
  }

  /// Trust the certificate on screen for this server only (A5).
  Future<void> trustCertificate() async {
    final String? fingerprint = state.certificate?.sha256Fingerprint;
    if (fingerprint == null || _busy) return;
    state = state.copyWith(
      trustedCertSha256: fingerprint,
      clearCertificate: true,
    );
    await _check();
  }

  /// "Don't trust": back to the address, the server stays untrusted.
  void declineCertificate() =>
      _goTo(SetupStep.address, problem: const CertificateDeclinedProblem());

  /// Next on the credentials step: API key, or username and password
  /// exchanged for a key (A3). Empty keeps an edited server's saved key.
  Future<void> submitCredentials(SetupCredentials input) async {
    if (_busy) return;
    final ServerAddress? address = state.address;
    if (address == null) return;
    if (input.isEmpty) {
      // Another origin has no saved key to keep: ask for one (R4-P1).
      if (!canKeepSavedKey) {
        state = state.copyWith(problem: const CredentialsMissingProblem());
        return;
      }
      _keyEntered = false;
      _enteredKey = null;
      await _check(fromCredentials: true);
      return;
    }
    if (input.mode == AuthMode.apiKey) {
      _keyEntered = true;
      _enteredKey = input.apiKey.trim();
      await _check(fromCredentials: true);
      return;
    }
    final int token = _startCheck();
    _sentKey = null;
    _proxySent = ProxyHeaders.forServer(address, await _proxyFor(address));
    if (!ref.mounted || token != _checkToken) return;
    final ConnectionTester tester = ref
        .read(connectionTesterProvider)
        .withProxy(_proxySent);
    final String? pin = state.trustedCertSha256;
    ConnectionResult result = await tester.test(
      address: address,
      trustedCertSha256: pin,
    );
    if (result is ConnectionAuthRequired) {
      final Result<String> login = await ref
          .read(loginServiceProvider)
          .withProxy(_proxySent)
          .obtainApiKey(
            address: address,
            username: input.username.trim(),
            password: input.password,
            trustedCertSha256: pin,
          );
      switch (login) {
        case Ok<String>(:final value):
          _keyEntered = true;
          _enteredKey = value;
          _sentKey = value;
          result = await tester.test(
            address: address,
            apiKey: value,
            trustedCertSha256: pin,
          );
        case Err<String>(failure: AuthFailure()):
          result = const ConnectionAuthRequired(credentialsRejected: true);
        case Err<String>(:final failure):
          result = ConnectionError(failure);
      }
    }
    if (!ref.mounted || token != _checkToken) return;
    _apply(result, fromCredentials: true, token: token);
  }

  /// Checks the saved address again right away (the shell's migration
  /// banner opens the edit flow this way): a server that needs a database
  /// update continues into the migration branch.
  Future<void> checkSaved() async {
    if (_busy || state.address == null) return;
    await _check();
  }

  /// Back arrow / system back. Returns false on the first step, where the
  /// screen itself closes.
  bool back() {
    if (state.saving) return true;
    // A server setup or migration can't be cancelled once sent.
    if (state.step == SetupStep.serverRunning ||
        state.step == SetupStep.migrating) {
      return true;
    }
    if (state.step == SetupStep.checking) {
      _checkToken++;
      _run?.cancel();
      _run = null;
      state = state.copyWith(
        step: state.history.last,
        forward: false,
        clearProblem: true,
      );
      return true;
    }
    if (state.history.length <= 1) return false;
    final List<SetupStep> history = state.history.sublist(
      0,
      state.history.length - 1,
    );
    state = state.copyWith(
      step: history.last,
      history: history,
      forward: false,
      clearProblem: true,
      clearCertificate: true,
    );
    return true;
  }

  /// Done on the name step: saves the checked server and makes it active.
  Future<Result<StashServer>> finish(String name) async {
    final ServerAddress? address = state.address;
    if (address == null || state.success == null || state.saving) {
      return const Err(UnknownFailure('Check the server before saving'));
    }
    if (address.needsCleartextOptIn && !state.allowUnencrypted) {
      return const Err(
        UnknownFailure('Unencrypted connection was not allowed'),
      );
    }
    state = state.copyWith(saving: true, clearProblem: true);
    final Result<StashServer> saved = await ref
        .read(serversProvider.notifier)
        .save(
          address: address,
          name: name,
          apiKey: _keyEntered ? _enteredKey : null,
          // R4-P1: the saved key follows the edit only to its own origin.
          keepExistingKey: !_keyEntered && _savedKeyAppliesTo(address),
          // A pinned fingerprint only applies to the https address it was
          // accepted for.
          trustedCertSha256: address.isHttps ? state.trustedCertSha256 : null,
          replacingId: editServerId,
          // Entered values are saved only for the host they were typed
          // for; another host gets none.
          // Saved values of the form never go to a marked address.
          // A listed extra with nothing retyped for it keeps its
          // own saved settings (null: [save] reads and moves them).
          proxy: _proxyEntered == null || _extraUntouched(address)
              ? null
              : (await _enteredProxyFor(address) ?? ProxySettings.none),
        );
    if (!ref.mounted) return saved;
    switch (saved) {
      case Ok<StashServer>():
        _enteredKey = null;
        unawaited(
          ref.read(recentServersProvider.notifier).record(address, name),
        );
        state = state.copyWith(saving: false);
        // Editing keeps the same server id, so the open session would keep
        // the old key: reopen it with the saved one (E13 recovery). An
        // edited server may be a different machine now: its folder tree is
        // not kept (D113.2 r1 P3-5).
        ref.read(credentialsRevisionProvider.notifier).bump(editServerId);
      case Err<StashServer>(:final failure):
        state = state.copyWith(saving: false, problem: SaveProblem(failure));
    }
    return saved;
  }

  // -------------------------------------------------------------------------
  // Internals.
  // -------------------------------------------------------------------------

  bool get _busy => kProgressSteps.contains(state.step) || state.saving;

  /// Shows the checking step; returns the check's token.
  int _startCheck() {
    state = state.copyWith(
      step: SetupStep.checking,
      forward: true,
      clearProblem: true,
    );
    return ++_checkToken;
  }

  @override
  Future<void> _check({bool fromCredentials = false}) async {
    final ServerAddress? address = state.address;
    if (address == null) return;
    final int token = _startCheck();
    String? key = _keyEntered ? _enteredKey : null;
    // B15 (SECURITY-PRIVACY §2): the saved key goes only to the saved
    // server's own origin; another address needs a key entered here.
    bool withheld = false;
    if (!_keyEntered && _savedKeyAppliesTo(address)) {
      if (await _savedMayGo(address)) {
        key =
            (await ref.read(credentialStoreProvider).readApiKey(editServerId!))
                .valueOrNull;
      } else {
        withheld = true;
      }
    }
    _savedKeyWithheld = withheld;
    final ProxySettings proxy = await _proxyFor(address);
    if (!ref.mounted || token != _checkToken) return;
    _sentKey = key;
    _proxySent = ProxyHeaders.forServer(address, proxy);
    final ConnectionResult result = await ref
        .read(connectionTesterProvider)
        .withProxy(_proxySent)
        .test(
          address: address,
          apiKey: key,
          trustedCertSha256: state.trustedCertSha256,
        );
    if (!ref.mounted || token != _checkToken) return;
    _apply(result, fromCredentials: fromCredentials, token: token);
  }

  /// Moves to the step that fits [result], with its inline problem.
  void _apply(
    ConnectionResult result, {
    required bool fromCredentials,
    required int token,
  }) {
    switch (result) {
      case ConnectionSuccess():
        // Still on the checking step while the server's status is read.
        unawaited(_afterConnected(result, token));
      // A proxy's refusal is fixed under Advanced, on the address step.
      case ConnectionError(failure: final ProxyFailure failure):
        _goTo(SetupStep.address, problem: _proxyProblem(failure));
      case ConnectionAuthRequired(:final credentialsRejected):
        _goTo(
          SetupStep.credentials,
          problem: credentialsRejected
              ? const CredentialsRejectedProblem()
              : null,
        );
      case ConnectionSslRequired(:final redirectTo):
        _goTo(
          SetupStep.address,
          problem: SslRequiredProblem(redirectTo: redirectTo),
        );
      case ConnectionSelfSignedCertRequired(:final certificate):
        _goTo(SetupStep.certificate, certificate: certificate);
      case ConnectionUnsupportedVersion(:final serverVersion):
        _goTo(
          SetupStep.address,
          problem: UnsupportedVersionProblem(serverVersion),
        );
      case ConnectionError(:final failure):
        _goTo(
          fromCredentials ? SetupStep.credentials : SetupStep.address,
          problem: ConnectionProblem(failure),
        );
    }
  }

  /// The proxy's refusal. D246 Q3: when the proxy asks for its sign-in,
  /// none was sent and the address held `user:pass@`, that pair becomes
  /// the proxy sign-in (the screen moves it under Advanced) and is no
  /// longer Stash's sign-in. Otherwise the pair stays Stash's, as before.
  ProxyProblem _proxyProblem(ProxyFailure failure) {
    final (String? user, String? password) = _signIn;
    if (failure.kind != ProxyRefusal.signIn ||
        failure.signInRejected ||
        user == null ||
        user.isEmpty) {
      return ProxyProblem(failure);
    }
    // The next Connect reads the address again, now without the pair.
    _signIn = (null, null);
    return ProxyProblem(
      failure,
      movedSignIn: (username: user, password: password ?? ''),
    );
  }

  /// Shows [step]. A step already in the history is returned to (a back
  /// move); a new one is pushed (a forward move).
  @override
  void _goTo(
    SetupStep step, {
    SetupProblem? problem,
    CertificateInfo? certificate,
  }) {
    final int at = state.history.indexOf(step);
    final List<SetupStep> history = at >= 0
        ? state.history.sublist(0, at + 1)
        : <SetupStep>[...state.history, step];
    state = state.copyWith(
      step: step,
      history: history,
      forward: at < 0,
      problem: problem,
      clearProblem: problem == null,
      certificate: certificate,
    );
  }

  /// Name the name step starts with: the edited server's name, the name
  /// remembered with the address, else the server's host name.
  String _nameFor(ServerAddress address, String remembered) {
    final StashServer? editing = _editing;
    if (editing != null && editing.address == address) return editing.name;
    if (remembered.trim().isNotEmpty) return remembered.trim();
    for (final RecentServer r in ref.read(recentServersProvider)) {
      if (r.key == address.canonical && r.name.isNotEmpty) return r.name;
    }
    return address.base.host;
  }
}

/// One controller per setup flow; disposed when the screen closes.
final setupControllerProvider = NotifierProvider.autoDispose
    .family<SetupController, SetupState, SetupArgs>(SetupController.new);
