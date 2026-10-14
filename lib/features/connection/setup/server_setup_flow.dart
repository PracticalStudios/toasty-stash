part of 'setup_controller.dart';

/// Talks to the server's own setup and migration operations (P5.6).
/// Tests override it with a fake server.
final Provider<ServerSetupRepository> serverSetupRepositoryProvider =
    Provider<ServerSetupRepository>(
      (Ref ref) => ServerSetupRepository(
        httpClientFactory: ref.watch(serverHttpClientFactoryProvider),
      ),
    );

/// The server-setup and migration branch of the setup flow (P5.6, rows
/// A6/A7; D12/O2), mirroring the Stash web UI's Setup and Migrate pages:
///
/// * `systemStatus` SETUP: welcome + config location → library folders →
///   storage locations → summary → `setup` (progress) → ready (optional
///   ffmpeg download) → the normal check → name.
/// * NEEDS_MIGRATION: explanation + backup → `migrate` (job progress) →
///   the normal check → name.
///
/// Every server action is confirmed in the UI before its intent is sent,
/// re-reads the status first (so it is never sent to an unreachable or
/// already changed server) and reports failures inline on the step that
/// started it.
mixin _ServerSetupFlow on Notifier<SetupState> {
  // Provided by SetupController.
  void _goTo(SetupStep step, {SetupProblem? problem});
  Future<void> _check();
  int get _currentCheck;
  String? get _lastCheckKey;

  /// Proxy headers the last check sent (D115); the branch sends them too.
  ProxyHeaders get _checkProxy;

  ServerSetupRepository? _proxied;
  ProxyHeaders? _proxiedFor;

  /// The setup repository, sending the last check's proxy headers. One
  /// instance per header set, so its reachability state lasts the flow.
  ServerSetupRepository get _repo {
    final ProxyHeaders h = _checkProxy;
    if (_proxied == null || !identical(_proxiedFor, h)) {
      _proxied = ref.read(serverSetupRepositoryProvider).withProxy(h);
      _proxiedFor = h;
    }
    return _proxied!;
  }

  /// The repository the folder browser talks to (same headers).
  ServerSetupRepository get currentRepository => _repo;

  ServerAccess? get _access {
    final ServerAddress? address = state.address;
    if (address == null) return null;
    return (
      address: address,
      apiKey: _lastCheckKey,
      trustedCertSha256: state.trustedCertSha256,
    );
  }

  /// How the branch reaches the server (address, key, pin); null before
  /// an address was accepted.
  ServerAccess? get currentAccess => _access;

  ServerWizardState? get _wizard => state.wizard;

  /// After a successful check (still on the checking step): reads the
  /// server's status and opens the branch it needs, else the name step.
  Future<void> _afterConnected(ConnectionSuccess result, int token) async {
    state = state.copyWith(success: result);
    final ServerAccess? access = _access;
    if (access == null) return;
    final Result<ServerSetupStatus> status = await _repo.status(access);
    if (!ref.mounted || token != _currentCheck) return;
    final ServerSetupStatus? s = status.valueOrNull;
    switch (s?.status) {
      case ServerSystemStatus.setup:
        state = state.copyWith(wizard: ServerWizardState.start(s!));
        _goTo(SetupStep.serverWelcome);
      case ServerSystemStatus.needsMigration:
        state = state.copyWith(wizard: ServerWizardState.start(s!));
        _goTo(SetupStep.migrate);
      case ServerSystemStatus.ok || ServerSystemStatus.unknown || null:
        // Through a proxy (D115): a thumbnail and the live socket too, so
        // a proxy that passes only queries shows up here.
        final ProxyHeaders proxy = _checkProxy;
        if (proxy.isNotEmpty) {
          final ProxyReach reach = await checkProxyReach(
            address: access.address,
            proxyHeaders: proxy,
            httpClientFactory: ref.read(serverHttpClientFactoryProvider),
            apiKey: access.apiKey,
            trustedCertSha256: access.trustedCertSha256,
            probe: ref.read(subscriptionProbeProvider),
          );
          if (!ref.mounted || token != _currentCheck) return;
          state = state.copyWith(proxyReach: reach);
        }
        // A status the app can't read never blocks adding a working
        // server; the session reports real problems later.
        _goTo(SetupStep.name);
    }
  }

  void _setWizard(ServerWizardState w) =>
      state = state.copyWith(wizard: w, clearProblem: true);

  // -------------------------------------------------------------------------
  // Setup branch intents.
  // -------------------------------------------------------------------------

  /// Next on the welcome step with the chosen config location.
  void chooseConfigPlace(ConfigPlace place) {
    final ServerWizardState? w = _wizard;
    if (w == null) return;
    if (place == ConfigPlace.workingFolder && w.status.workingDirUnusable) {
      return;
    }
    _setWizard(
      w.copyWith(
        configPlace: w.status.hasFixedConfig ? ConfigPlace.fixed : place,
      ),
    );
    _goTo(SetupStep.serverLibrary);
  }

  /// Adds [path] from the folder browser; a folder already listed shows
  /// an inline note instead.
  void addLibraryFolder(String path) {
    final ServerWizardState? w = _wizard;
    final String p = path.trim();
    if (w == null || p.isEmpty) return;
    if (w.plan.folders.any((LibraryFolder f) => f.path == p)) {
      state = state.copyWith(problem: LibraryFolderDuplicateProblem(p));
      return;
    }
    _setWizard(
      w.copyWith(
        plan: w.plan.copyWith(
          folders: <LibraryFolder>[...w.plan.folders, LibraryFolder(p)],
        ),
      ),
    );
  }

  void removeLibraryFolder(String path) {
    final ServerWizardState? w = _wizard;
    if (w == null) return;
    _setWizard(
      w.copyWith(
        plan: w.plan.copyWith(
          folders: <LibraryFolder>[
            for (final LibraryFolder f in w.plan.folders)
              if (f.path != path) f,
          ],
        ),
      ),
    );
  }

  /// Changes which media a library folder is scanned for.
  void setFolderExclusions(
    String path, {
    bool? excludeVideo,
    bool? excludeImage,
  }) {
    final ServerWizardState? w = _wizard;
    if (w == null) return;
    _setWizard(
      w.copyWith(
        plan: w.plan.copyWith(
          folders: <LibraryFolder>[
            for (final LibraryFolder f in w.plan.folders)
              f.path == path
                  ? f.copyWith(
                      excludeVideo: excludeVideo,
                      excludeImage: excludeImage,
                    )
                  : f,
          ],
        ),
      ),
    );
  }

  void setSfwContentMode(bool on) {
    final ServerWizardState? w = _wizard;
    if (w == null) return;
    _setWizard(w.copyWith(plan: w.plan.copyWith(sfwContentMode: on)));
  }

  /// Next on the library step (the UI confirms an empty list first).
  void submitLibrary() {
    if (_wizard == null) return;
    _goTo(SetupStep.serverStorage);
  }

  /// Storage fields as typed; empty means the default.
  void updateStorage({
    String? databaseFile,
    String? generatedLocation,
    String? cacheLocation,
    String? blobsLocation,
    bool? storeBlobsInDatabase,
  }) {
    final ServerWizardState? w = _wizard;
    if (w == null) return;
    state = state.copyWith(
      wizard: w.copyWith(
        plan: w.plan.copyWith(
          databaseFile: databaseFile,
          generatedLocation: generatedLocation,
          cacheLocation: cacheLocation,
          blobsLocation: blobsLocation,
          storeBlobsInDatabase: storeBlobsInDatabase,
        ),
      ),
    );
  }

  void submitStorage() {
    if (_wizard == null) return;
    _goTo(SetupStep.serverSummary);
  }

  /// "Set up server" on the summary, after the user confirmed it.
  Future<void> runServerSetup() async {
    final ServerWizardState? w = _wizard;
    final ServerAccess? access = _access;
    if (w == null || access == null || _inProgress) return;
    state = state.copyWith(
      step: SetupStep.serverRunning,
      forward: true,
      clearProblem: true,
    );
    // Re-read first: never send a write to a server that can't be reached
    // or was set up meanwhile.
    final Result<ServerSetupStatus> before = await _repo.status(access);
    if (!ref.mounted) return;
    switch (before) {
      case Err<ServerSetupStatus>(:final failure):
        _goTo(SetupStep.serverSummary, problem: _actionProblem(failure));
        return;
      case Ok<ServerSetupStatus>(:final value)
          when value.status != ServerSystemStatus.setup:
        // Someone finished the setup meanwhile: just connect.
        await _reconnectAfterServerAction();
        return;
      case Ok<ServerSetupStatus>():
        break;
    }
    final Result<void> done = await _repo.setup(access, w.planToSend);
    if (!ref.mounted) return;
    if (done case Err<void>(:final failure)) {
      _goTo(
        SetupStep.serverSummary,
        problem: failure is OfflineFailure || isConnectivityFailure(failure)
            ? const ServerOfflineProblem()
            : ServerSetupFailedProblem(failure),
      );
      return;
    }
    // The setup can't be undone from here: drop its steps from the back
    // history.
    final ServerSetupStatus after =
        (await _repo.status(access)).valueOrNull ?? w.status;
    if (!ref.mounted) return;
    state = state.copyWith(
      wizard: w.copyWith(status: after, downloadFFmpeg: after.ffmpegMissing),
      history: <SetupStep>[state.history.first],
    );
    _goTo(SetupStep.serverReady);
  }

  void setDownloadFFmpeg(bool on) {
    final ServerWizardState? w = _wizard;
    if (w == null) return;
    _setWizard(w.copyWith(downloadFFmpeg: on));
  }

  /// "Continue" on the ready step: starts the ffmpeg download when chosen,
  /// then connects to the now set-up server.
  Future<void> finishServerSetup() async {
    final ServerWizardState? w = _wizard;
    final ServerAccess? access = _access;
    if (w == null || access == null || _inProgress) return;
    if (w.status.ffmpegMissing && w.downloadFFmpeg) {
      final Result<String> started = await _repo.downloadFFMpeg(access);
      if (!ref.mounted) return;
      if (started case Err<String>(:final failure)) {
        state = state.copyWith(problem: FFmpegDownloadProblem(failure));
        return;
      }
    }
    await _reconnectAfterServerAction();
  }

  // -------------------------------------------------------------------------
  // Migration branch intents.
  // -------------------------------------------------------------------------

  void setBackup({bool? enabled, String? path}) {
    final ServerWizardState? w = _wizard;
    if (w == null) return;
    state = state.copyWith(
      wizard: w.copyWith(backupEnabled: enabled, backupPath: path),
      clearProblem: enabled != null,
    );
  }

  /// "Update database" on the migrate step, after the user confirmed it.
  Future<void> runMigration() async {
    final ServerWizardState? w = _wizard;
    final ServerAccess? access = _access;
    if (w == null || access == null || _inProgress) return;
    state = state.copyWith(
      step: SetupStep.migrating,
      forward: true,
      clearProblem: true,
      wizard: w.copyWith(clearJob: true),
    );
    final Result<ServerSetupStatus> before = await _repo.status(access);
    if (!ref.mounted) return;
    switch (before) {
      case Err<ServerSetupStatus>(:final failure):
        _goTo(SetupStep.migrate, problem: _actionProblem(failure));
        return;
      case Ok<ServerSetupStatus>(:final value)
          when value.status != ServerSystemStatus.needsMigration:
        await _reconnectAfterServerAction();
        return;
      case Ok<ServerSetupStatus>():
        break;
    }
    final Result<String> started = await _repo.migrate(
      access,
      w.backupEnabled ? w.backupPath : '',
    );
    if (!ref.mounted) return;
    final String jobId;
    switch (started) {
      case Err<String>(:final failure):
        _goTo(
          SetupStep.migrate,
          problem: isConnectivityFailure(failure) || failure is OfflineFailure
              ? const ServerOfflineProblem()
              : MigrationFailedProblem(failure: failure),
        );
        return;
      case Ok<String>(:final value):
        jobId = value;
    }
    ServerJobProgress? last;
    try {
      await for (final ServerJobProgress p in _repo.watchJob(access, jobId)) {
        if (!ref.mounted) return;
        last = p;
        state = state.copyWith(wizard: state.wizard?.copyWith(job: p));
      }
    } on Failure catch (failure) {
      if (!ref.mounted) return;
      _goTo(
        SetupStep.migrate,
        problem: MigrationFailedProblem(failure: failure),
      );
      return;
    }
    if (!ref.mounted) return;
    if (last != null && last.state != ServerJobState.finished) {
      _goTo(
        SetupStep.migrate,
        problem: MigrationFailedProblem(message: last.error),
      );
      return;
    }
    // Confirm with the server: a job that vanished may not have run.
    final Result<ServerSetupStatus> after = await _repo.status(access);
    if (!ref.mounted) return;
    final ServerSetupStatus? s = after.valueOrNull;
    if (s != null && s.status == ServerSystemStatus.needsMigration) {
      state = state.copyWith(wizard: state.wizard?.copyWith(status: s));
      _goTo(SetupStep.migrate, problem: const MigrationFailedProblem());
      return;
    }
    await _reconnectAfterServerAction();
  }

  // -------------------------------------------------------------------------
  // Shared.
  // -------------------------------------------------------------------------

  bool get _inProgress =>
      state.step == SetupStep.serverRunning ||
      state.step == SetupStep.migrating ||
      state.step == SetupStep.checking;

  /// A write was refused or the pre-check failed.
  SetupProblem _actionProblem(Failure failure) =>
      failure is OfflineFailure || isConnectivityFailure(failure)
      ? const ServerOfflineProblem()
      : ConnectionProblem(failure);

  /// After the server changed: forget the branch, keep only the address
  /// in the back history, and run the normal check (→ name step).
  Future<void> _reconnectAfterServerAction() async {
    state = SetupState(
      history: <SetupStep>[state.history.first],
      forward: true,
      address: state.address,
      allowUnencrypted: state.allowUnencrypted,
      trustedCertSha256: state.trustedCertSha256,
      suggestedName: state.suggestedName,
      step: state.step,
    );
    await _check();
  }
}
