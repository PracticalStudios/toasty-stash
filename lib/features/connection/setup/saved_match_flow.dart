part of 'setup_controller.dart';

/// Multi-address: whether the server just checked is a saved one, and
/// saving it as another address of that server (A7); when editing, whether
/// the edited address is another saved server (the two are then offered a
/// merge, see `AddServerScreen`).
mixin _SavedMatchFlow on Notifier<SetupState> {
  // Provided by SetupController.
  String? get editServerId;
  StashServer? get _editing;
  String? get _sentKey;
  ProxyHeaders get _proxySent;
  ProxySettings? get _proxyEntered;
  bool get _proxyEdited;
  ProxySettings? _enteredFor(ServerAddress address);
  String? get _savedValuesOrigin;
  ProxySettings? get _proxyWithoutSaved;

  /// Rule B: the saved key and proxy go to no marked address.
  Future<bool> _savedMayGo(ServerAddress address) async {
    final StashServer? editing = _editing;
    return editing == null ||
        await ref
            .read(addressInUseProvider.notifier)
            .mayReceiveKey(editing, address.canonical, userTyped: true);
  }

  /// The settings entered in this flow for [address], or null for none.
  /// Saved values still in the form (the primary's) never
  /// go to a marked address; only what the user retyped does.
  Future<ProxySettings?> _enteredProxyFor(ServerAddress address) async {
    final ProxySettings? entered = _enteredFor(address);
    if (entered != null &&
        _savedValuesOrigin == address.origin &&
        !await _savedMayGo(address)) {
      return _proxyWithoutSaved ?? ProxySettings.none;
    }
    return entered;
  }

  /// Whether [address] is one of the edited server's listed
  /// extras and the form holds nothing the user retyped for it (the form was
  /// opened, or cleared for another origin, or still holds the primary's
  /// saved values). Then the extra's own saved settings apply, in the check
  /// and (as null, so [save] reads them) in finish.
  bool _extraUntouched(ServerAddress address) {
    final StashServer? editing = _editing;
    if (editing == null ||
        !editing.more.any(
          (ServerAddressEntry e) => e.baseUrl == address.canonical,
        )) {
      return false;
    }
    // A form the user emptied by hand is a deliberate clear
    // (the extra's own settings do not apply), not "nothing retyped".
    if (_proxyEdited && !(_proxyEntered?.isNotEmpty ?? false)) return false;
    if (_savedValuesOrigin == address.origin) {
      return !(_proxyWithoutSaved?.isNotEmpty ?? false);
    }
    final ProxySettings? entered = _enteredFor(address);
    return entered == null || !entered.isNotEmpty;
  }

  /// The proxy settings a check of [address] sends: the ones entered in
  /// this flow, else an edited server's saved ones (never to a marked
  /// address). An address the edited server lists as an
  /// extra uses its own settings, as the session and [save] do; the primary's
  /// follow only an address of the primary's origin.
  Future<ProxySettings> _proxyFor(ServerAddress address) async {
    if (_proxyEntered != null && !_extraUntouched(address)) {
      return await _enteredProxyFor(address) ?? ProxySettings.none;
    }
    final StashServer? editing = _editing;
    if (editing == null) return ProxySettings.none;
    final bool extra = editing.more.any(
      (ServerAddressEntry e) => e.baseUrl == address.canonical,
    );
    if ((!extra && editing.address.origin != address.origin) ||
        !await _savedMayGo(address)) {
      return ProxySettings.none;
    }
    final CredentialStore store = ref.read(credentialStoreProvider);
    final Result<ProxySettings> saved = extra
        ? await store.readAddressProxySettings(editing.id, address.id)
        : await store.readProxySettings(editing.id);
    return saved.valueOrNull ?? ProxySettings.none;
  }

  /// Multi-address (A7), before a new server is saved: whether the server
  /// just checked is one already saved. Each saved server is asked with its
  /// own remembered identity and the key this flow sent; nothing is sent
  /// that the check did not already send to this address. Editing: only the
  /// OTHER saved servers are asked, and only when the edited address is new
  /// to the edited server.
  ///
  /// Rule A: returns a server only when the proof is a strong
  /// "same" (adding), or a strong "same" for BOTH the edited server and that
  /// server ([mayMergeServers], editing). A weak, partial or unknown proof
  /// offers nothing. An address marked "not this server" for either server
  /// offers nothing. Never merges by itself.
  Future<({StashServer server, AddressProof proof, AddressProof? mine})?>
  findSavedMatch() async {
    final ServerAddress? address = state.address;
    if (address == null || state.success == null) return null;
    final StashServer? editing = _editing;
    if (editServerId != null &&
        (editing == null ||
            editing.allAddresses.any(
              (ServerAddressEntry e) => e.baseUrl == address.canonical,
            ))) {
      return null;
    }
    final List<StashServer> saved =
        ref.read(serversProvider).value?.servers ?? const <StashServer>[];
    final ServerIdentityTarget target = ServerIdentityTarget(
      address: address,
      apiKey: _sentKey,
      proxyHeaders: _proxySent,
      trustedCertSha256: address.isHttps ? state.trustedCertSha256 : null,
    );
    final AddressInUse inUse = ref.read(addressInUseProvider.notifier);
    final ServersController servers = ref.read(serversProvider.notifier);
    final String? editId = editServerId;
    // A stale mark of the edited server at this address ends the offer too.
    if (editId != null &&
        await inUse.isMarked(
          editId,
          address.canonical,
          primaryAddress: editing?.primaryAddress,
        )) {
      return null;
    }
    if (!ref.mounted) return null;
    // The address is ANOTHER saved server's own address. Adding: the
    // save itself re-saves that server (its primary) or refuses (an extra
    // address). Editing: both servers must be proven at the address; then
    // the merge is offered. Otherwise nothing is offered and the save
    // refuses ("That address is saved as ..."): an edit never overwrites
    // another saved server.
    final StashServer? holder = saved
        .where(
          (StashServer s) =>
              s.id != editServerId &&
              s.allAddresses.any(
                (ServerAddressEntry e) => e.baseUrl == address.canonical,
              ),
        )
        .firstOrNull;
    if (holder != null) {
      if (editId == null) return null;
      if (await inUse.isMarked(
        holder.id,
        address.canonical,
        primaryAddress: holder.primaryAddress,
      )) {
        return null;
      }
      if (!ref.mounted) return null;
      final AddressProof mine = await servers.proveAddressOf(editId, target);
      if (!ref.mounted || !mine.isStrongSame) return null;
      final AddressProof theirs = await servers.proveAddressOf(
        holder.id,
        target,
      );
      if (!ref.mounted || !mayMergeServers(mine, theirs)) return null;
      return (
        server: holder,
        proof: theirs.withPrefix(sharedProofPrefix(mine, theirs)),
        mine: mine,
      );
    }
    for (final StashServer s in saved) {
      if (s.id == editId) continue;
      if (s.allAddresses.any(
        (ServerAddressEntry e) => e.baseUrl == address.canonical,
      )) {
        continue;
      }
      if (await inUse.isMarked(
        s.id,
        address.canonical,
        primaryAddress: s.primaryAddress,
      )) {
        continue;
      }
      if (!ref.mounted) return null;
      final AddressProof theirs = await servers.proveAddressOf(s.id, target);
      if (!ref.mounted) return null;
      if (!theirs.isStrongSame) continue;
      if (editId == null) return (server: s, proof: theirs, mine: null);
      // Editing T to an address that proved to be another saved
      // server L says nothing about T: T must be proven there too.
      final AddressProof mine = await servers.proveAddressOf(editId, target);
      if (!ref.mounted) return null;
      if (mayMergeServers(mine, theirs)) {
        return (
          server: s,
          proof: theirs.withPrefix(sharedProofPrefix(mine, theirs)),
          mine: mine,
        );
      }
    }
    return null;
  }

  /// Saves the server just checked as another address of [into] instead of
  /// a server of its own, and (unless [switchActive] is false) makes [into]
  /// the active one. Its proxy
  /// settings (if any were entered) belong to this address only.
  Future<Result<StashServer>> addAsAddress(
    StashServer into, {
    String? proofPrefix,
    // `false` keeps the active server (an edit-flow merge
    // saves the typed address without taking over the active server).
    bool switchActive = true,
  }) async {
    final ServerAddress? address = state.address;
    if (address == null || state.success == null || state.saving) {
      return const Err(UnknownFailure('Check the server before saving'));
    }
    state = state.copyWith(saving: true, clearProblem: true);
    final ServersController servers = ref.read(serversProvider.notifier);
    final Result<StashServer> saved = await servers.addAddress(
      into.id,
      ServerAddressEntry(
        baseUrl: address.canonical,
        trustedCertSha256: address.isHttps ? state.trustedCertSha256 : null,
      ),
      proxy: _proxyEntered == null ? null : _enteredFor(address),
      confirmOnlyOnPrefix: proofPrefix,
    );
    if (!ref.mounted) return saved;
    if (saved.isOk) {
      unawaited(
        ref
            .read(recentServersProvider.notifier)
            .record(address, state.suggestedName),
      );
      if (switchActive) await servers.switchTo(into.id);
      if (!ref.mounted) return saved;
      state = state.copyWith(saving: false);
    } else {
      state = state.copyWith(
        saving: false,
        problem: SaveProblem((saved as Err<StashServer>).failure),
      );
    }
    return saved;
  }

}
