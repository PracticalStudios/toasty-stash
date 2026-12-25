import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/address_adding.dart';
import '../../../app/session/address_in_use.dart'
    show AddressInUse, addressInUseProvider;
import '../../../app/session/server_identity.dart' show ServerIdentityTarget;
import '../../../app/session/session_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/connection/address_cleaner.dart';
import '../../../data/connection/address_ranking.dart'
    show AddressKind, addressKindOf;
import '../../../data/connection/connection_tester.dart';
import '../../../data/connection/proxy_settings.dart';
import '../../../data/connection/server_address.dart';
import '../../../data/connection/server_probe.dart';
import '../../../data/connection/stash_server.dart';
import '../../../data/connection/tls_trust.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../landing/landing_services.dart';
import '../same_server_offer.dart';
import '../server_merge_dialogs.dart';
import 'proxy_section.dart';
import 'setup_messages.dart';
import 'setup_state.dart';

/// The body of the add-address window: one field, the same connection
/// check as the address step, then the identity proof (spec Q1). A different
/// Stash is refused; when nothing can be compared the user is asked only
/// when the library there is empty, and the default answer is No; a proof
/// that matched only part of the record asks too. The saved API key is the
/// one shared key; a self-signed certificate is trusted for this address
/// only; the Advanced section (the same one as the address step) holds this
/// address's own reverse-proxy settings, saved under this address only.
///
/// An address that is (or proves to be) ANOTHER saved server offers a merge
/// of that server into this one instead (never silent); an address is never
/// saved under two servers. An extra LAN address already listed can be
/// checked again, which confirms it on the phone's current network.
class AddAddressPanel extends ConsumerStatefulWidget {
  const AddAddressPanel({super.key, required this.serverId});

  final String serverId;

  @override
  ConsumerState<AddAddressPanel> createState() => _AddAddressPanelState();
}

class _AddAddressPanelState extends ConsumerState<AddAddressPanel> {
  final TextEditingController _text = TextEditingController();
  final ProxyForm _proxy = ProxyForm();
  bool _busy = false;
  String? _message;
  String? _checking;

  /// A self-signed certificate waiting for the user's trust (this address
  /// only), with the proxy settings of that check.
  CertificateInfo? _cert;
  ServerAddress? _certAddress;
  ProxySettings _certProxy = ProxySettings.none;

  StashServer? get _server =>
      ref.read(serversProvider).value?.registry.byId(widget.serverId);

  @override
  void initState() {
    super.initState();
    _proxy.addListener(_onProxy);
  }

  @override
  void dispose() {
    _proxy.removeListener(_onProxy);
    _proxy.dispose();
    _text.dispose();
    super.dispose();
  }

  void _onProxy() {
    if (mounted) setState(() {});
  }

  Future<void> _add() async {
    if (_busy) return;
    final AppLocalizations l = AppLocalizations.of(context);
    final StashServer? server = _server;
    if (server == null) return;
    final AddressClean clean = cleanAddress(_text.text);
    final SetupProblem? refused = switch (clean) {
      CleanEmpty() => const AddressProblem(ServerAddressProblem.empty),
      final CleanRejected r => CleanAddressProblem(r),
      CleanAccepted(:final safeCandidates) when safeCandidates.isEmpty =>
        const CleartextBlockedProblem(),
      _ => null,
    };
    if (refused != null) {
      setState(() => _message = setupProblemText(l, refused));
      return;
    }
    final CleanAccepted accepted = clean as CleanAccepted;
    // A proxy secret never follows the address to another host.
    if (_proxy.dropSecretsNotFor(accepted)) return;
    ProxySettings proxy = ProxySettings.none;
    if (_proxy.dirty || _proxy.expanded) {
      if (!_proxy.validate()) return;
      proxy = _proxy.read();
    }
    setState(() {
      _busy = true;
      _message = null;
      _cert = null;
      _checking = accepted.safeCandidates.first.display;
    });
    final ProbeOutcome outcome = await ref
        .read(landingServicesProvider)
        .probe
        .start(accepted.safeCandidates)
        .outcome;
    if (!mounted) return;
    switch (outcome) {
      case final ProbeFound found:
        await _found(server, found.address, found.result, null, proxy);
      case ProbeCancelled():
        setState(() => _busy = false);
      // The probe sends no proxy headers: with settings entered, the
      // address that answered at all is checked again with them (D115).
      case ProbeNotStash(:final address, result: ConnectionError())
          when proxy.isNotEmpty:
        // Rule B: the typed proxy headers go only
        // after the mark check; a marked address is re-tested without them.
        final bool headersAllowed = await ref
            .read(addressInUseProvider.notifier)
            .mayReceiveKey(server, address.canonical, userTyped: true);
        if (!mounted) return;
        final ConnectionResult again = await ref
            .read(connectionTesterProvider)
            .withProxy(
              headersAllowed
                  ? ProxyHeaders.forServer(address, proxy)
                  : ProxyHeaders.none,
            )
            .test(address: address);
        if (!mounted) return;
        await _found(server, address, again, null, proxy);
      case ProbeNotStash(:final address) || ProbeNothing(:final address):
        setState(() {
          _busy = false;
          _message = l.addrNoAnswer(address.display);
        });
    }
  }

  Future<void> _found(
    StashServer server,
    ServerAddress address,
    ConnectionResult result,
    String? pin,
    ProxySettings proxy,
  ) async {
    final AppLocalizations l = AppLocalizations.of(context);
    // Already listed: only an extra LAN address is checked again, so it can
    // be confirmed on the network the phone is on now (a new router).
    final bool listed = server.allAddresses.any(
      (ServerAddressEntry e) => e.baseUrl == address.canonical,
    );
    // A listed address that carries a "not this server" mark is
    // checked again too, whatever its kind: a proof that it is this server
    // ends the mark (it could not be cleared any other way).
    final bool marked = listed &&
        address.canonical != server.primaryAddress &&
        await ref
            .read(addressInUseProvider.notifier)
            .isMarked(
              server.id,
              address.canonical,
              primaryAddress: server.primaryAddress,
            );
    if (!mounted) return;
    if (listed &&
        !marked &&
        (address.canonical == server.primaryAddress ||
            addressKindOf(address.canonical) != AddressKind.lan)) {
      setState(() {
        _busy = false;
        _message = l.addrAlready;
      });
      return;
    }
    if (result case ConnectionSelfSignedCertRequired(:final certificate)) {
      setState(() {
        _busy = false;
        _cert = certificate;
        _certAddress = address;
        _certProxy = proxy;
      });
      return;
    }
    if (result case ConnectionUnsupportedVersion(:final serverVersion)) {
      setState(() {
        _busy = false;
        _message = setupProblemText(
          l,
          UnsupportedVersionProblem(serverVersion),
        );
      });
      return;
    }
    // A proxy that refused the headers is told apart from "nothing there".
    if (result case ConnectionError(:final failure)) {
      setState(() {
        _busy = false;
        if (failure is ProxyFailure) {
          _proxy.expanded = true;
          _message = setupProblemText(l, ProxyProblem(failure));
        } else {
          _message = l.addrNoAnswer(address.display);
        }
      });
      return;
    }
    final AddressInUse inUse = ref.read(addressInUseProvider.notifier);
    // The address may be ANOTHER saved server's own address. Then
    // this server and that one are the same Stash only if both are proven
    // there and the user agrees to merge them (rule A); the address is never
    // added to both.
    final StashServer? holder = listed
        ? null
        : _savedServers()
              .where(
                (StashServer s) =>
                    s.id != server.id &&
                    s.allAddresses.any(
                      (ServerAddressEntry e) => e.baseUrl == address.canonical,
                    ),
              )
              .firstOrNull;
    // Rule B: a holder marked "not this server" here is never
    // asked, and nothing is sent, before anything else happens.
    if (holder != null &&
        await inUse.isMarked(
          holder.id,
          address.canonical,
          primaryAddress: holder.primaryAddress,
        )) {
      if (mounted) _stop(l.addrNotSame);
      return;
    }
    if (!mounted) return;
    // Rule B: the key and the typed proxy headers go to a marked
    // address never; the proof is then made without them.
    final bool keyAllowed = await inUse.mayReceiveKey(
      server,
      address.canonical,
      userTyped: true,
    );
    if (!mounted) return;
    final ProxyHeaders headers = keyAllowed
        ? ProxyHeaders.forServer(address, proxy)
        : ProxyHeaders.none;
    final String? key = keyAllowed
        ? (await ref.read(credentialStoreProvider).readApiKey(server.id))
              .valueOrNull
        : null;
    if (!mounted) return;
    final ServerIdentityTarget target = ServerIdentityTarget(
      address: address,
      apiKey: key,
      proxyHeaders: headers,
      trustedCertSha256: pin,
    );
    final AddressProof proof = await ref
        .read(serversProvider.notifier)
        .proveAddressOf(server.id, target);
    if (!mounted) return;
    // Another Stash there (a remembered scene with another creation time):
    // never added, never offered as a merge.
    if (proof.standing == AddressStanding.different) {
      _stop(l.addrNotSame);
      return;
    }
    // The holder is proven there too (its own record). One that proves to be
    // another Stash is never offered anything.
    final AddressProof? holderProof = holder == null
        ? null
        : await ref
              .read(serversProvider.notifier)
              .proveAddressOf(holder.id, target);
    if (!mounted) return;
    if (holderProof != null &&
        (holderProof.standing == AddressStanding.different ||
            (holderProof.standing != AddressStanding.same &&
                !holderProof.askIsFair))) {
      _stop(l.addrNotSame);
      return;
    }
    final ServerAddressEntry entry = ServerAddressEntry(
      baseUrl: address.canonical,
      trustedCertSha256: address.isHttps ? pin : null,
    );
    // This address is marked "not this server" and the
    // user adds it again. Only a strong "same" (asked without the key) ends
    // the mark by itself; anything else asks the plain question (default
    // No). A Yes saves the address, which ends the mark. Nothing merges.
    if (!keyAllowed) {
      // As the keyed branch below: a scene this
      // server cannot have, or nothing to compare and no fair reason to ask,
      // is another server.
      // A count that could not be read (a key-protected
      // Stash answers a keyless read with 401) is not a reason to refuse: it
      // is the way back for a wrongly marked address. The plain question
      // asks (default No); Yes saves the address, which ends the mark, and
      // the next connect proves it. The key is never sent to it before.
      if (!proof.isStrongSame &&
          (proof.check.otherScenesThere ||
              (proof.standing != AddressStanding.same &&
                  proof.sceneCount != null &&
                  !proof.askIsFair))) {
        _stop(l.addrNotSame);
        return;
      }
      if (!proof.isStrongSame &&
          !await showSameServerQuestion(
            context,
            name: server.name,
            address: address.display,
            sceneCount: proof.sceneCount,
            partly: proof.standing == AddressStanding.same,
          )) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      if (!mounted) return;
      await _save(server, entry, proxy, onlyOnPrefix: proof.phonePrefix ?? '');
      return;
    }
    if (proof.standing == AddressStanding.same) {
      // A proof that matched only part of what was remembered asks,
      // default No.
      if (!proof.isStrongSame &&
          !await showSameServerQuestion(
            context,
            name: server.name,
            address: address.display,
            sceneCount: null,
            partly: true,
          )) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      if (!mounted) return;
      if (holder != null && holderProof != null) {
        // Rule A: a merge needs a strong "same" for both servers.
        if (!mayMergeServers(proof, holderProof)) {
          _stop(l.addrSavedAs(holder.name));
          return;
        }
        final bool merge = await showMergeOffer(
          context,
          name: holder.name,
          into: server.name,
          address: address.display,
        );
        if (!mounted) return;
        if (!merge) {
          _stop(l.addrSavedAs(holder.name));
          return;
        }
        await _merge(
          server,
          holder,
          address,
          // The typed proxy and the pin trusted now are saved
          // for the address (the merge keeps the holder's old ones).
          entry,
          proxy,
          sharedProofPrefix(proof, holderProof),
          proof,
          holderProof,
        );
        return;
      }
      final ({StashServer server, AddressProof proof})? other =
          listed || !proof.isStrongSame
          ? null
          : await _sameAsAnother(server, proof, target);
      if (!mounted) return;
      if (other != null &&
          await showMergeOffer(
            context,
            name: other.server.name,
            into: server.name,
            address: address.display,
          )) {
        if (!mounted) return;
        await _merge(
          server,
          other.server,
          address,
          entry,
          proxy,
          sharedProofPrefix(proof, other.proof),
          proof,
          other.proof,
        );
        return;
      }
      if (!mounted) return;
      await _save(
        server,
        entry,
        proxy,
        onlyOnPrefix: proof.phonePrefix ?? '',
      );
      return;
    }
    // Unknown: nothing of this server could be compared there. An address
    // that is another saved server's is never merged on this (rule A): it is
    // refused. Else the question is asked only when an empty library is the
    // reason; an address with scenes of its own, none of this
    // server's, is another server.
    // An address with a scene this server cannot have is another
    // server.
    if (proof.check.otherScenesThere || (holder == null && !proof.askIsFair)) {
      _stop(l.addrNotSame);
      return;
    }
    if (holder != null) {
      _stop(l.addrSavedAs(holder.name));
      return;
    }
    final bool yes = await showSameServerQuestion(
      context,
      name: server.name,
      address: address.display,
      sceneCount: proof.sceneCount,
    );
    if (!mounted) return;
    if (!yes) {
      setState(() => _busy = false);
      return;
    }
    await _save(server, entry, proxy, onlyOnPrefix: proof.phonePrefix ?? '');
  }

  List<StashServer> _savedServers() =>
      ref.read(serversProvider).value?.servers ?? const <StashServer>[];

  void _stop(String message) {
    setState(() {
      _busy = false;
      _message = message;
    });
  }

  /// Adds [entry] to [server] (or confirms it here when it is listed) and
  /// closes the window.
  Future<void> _save(
    StashServer server,
    ServerAddressEntry entry,
    ProxySettings proxy, {
    String? onlyOnPrefix,
  }) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final Result<StashServer> saved = await ref
        .read(serversProvider.notifier)
        .addAddress(
          server.id,
          entry,
          proxy: proxy.isEmpty ? null : proxy,
          confirmOnlyOnPrefix: onlyOnPrefix,
        );
    if (!mounted) return;
    if (saved.isOk) {
      Navigator.of(context).pop();
      return;
    }
    _stop(switch ((saved as Err<StashServer>).failure) {
      AddressSavedElsewhereFailure(:final serverName) => l.addrSavedAs(
        serverName,
      ),
      _ => l.addrSaveFailed,
    });
  }

  /// The first OTHER saved server (not holding the address) that is proven
  /// there too, strongly, with its own remembered identity (rule A: a merge
  /// needs a strong "same" for both, [mayMergeServers] with this server's
  /// proof [mine]). A server marked "not this server" at the address is
  /// skipped, and the key is the one already sent for this address (rule B:
  /// [target]); another server's key is never read for this.
  Future<({StashServer server, AddressProof proof})?> _sameAsAnother(
    StashServer server,
    AddressProof mine,
    ServerIdentityTarget target,
  ) async {
    final AddressInUse inUse = ref.read(addressInUseProvider.notifier);
    for (final StashServer s in _savedServers()) {
      if (s.id == server.id) continue;
      if (await inUse.isMarked(
        s.id,
        target.address.canonical,
        primaryAddress: s.primaryAddress,
      )) {
        continue;
      }
      if (!mounted) return null;
      final AddressProof proof = await ref
          .read(serversProvider.notifier)
          .proveAddressOf(s.id, target);
      if (!mounted) return null;
      if (mayMergeServers(mine, proof)) return (server: s, proof: proof);
    }
    return null;
  }

  /// Merges [merged] into [server] inside the progress dialog (this
  /// server's id survives, spec 3.2: merging from one server's row). Then
  /// [entry], when given (the address was not [merged]'s own), is added to
  /// the merged server. Closes the window when it all finished.
  Future<void> _merge(
    StashServer server,
    StashServer merged,
    ServerAddress address,
    ServerAddressEntry? entry,
    ProxySettings proxy,
    String? proofPrefix,
    AddressProof survivorProof,
    AddressProof mergedProof,
  ) async {
    final bool done = await showServerMergeRun(
      context,
      mergedName: merged.name,
      intoName: server.name,
      run: () => ref
          .read(serversProvider.notifier)
          .mergeInto(
            server.id,
            merged.id,
            provenAddress: address.canonical,
            proofPrefix: proofPrefix,
            survivorProof: survivorProof,
            mergedProof: mergedProof,
          ),
    );
    if (!mounted) return;
    if (!done) {
      setState(() => _busy = false);
      return;
    }
    if (entry != null) {
      // The list was read again after the merge: add to that one.
      await ref.read(serversProvider.future);
      if (!mounted) return;
      await _save(server, entry, proxy, onlyOnPrefix: proofPrefix);
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _trust() async {
    final CertificateInfo? cert = _cert;
    final ServerAddress? address = _certAddress;
    final StashServer? server = _server;
    if (cert == null || address == null || server == null || _busy) return;
    final ProxySettings proxy = _certProxy;
    setState(() {
      _busy = true;
      _cert = null;
    });
    // Rule B: the typed proxy headers go only after
    // the mark check; a marked address is re-tested without them.
    final bool headersAllowed = await ref
        .read(addressInUseProvider.notifier)
        .mayReceiveKey(server, address.canonical, userTyped: true);
    if (!mounted) return;
    final ConnectionResult again = await ref
        .read(connectionTesterProvider)
        .withProxy(
          headersAllowed
              ? ProxyHeaders.forServer(address, proxy)
              : ProxyHeaders.none,
        )
        .test(address: address, trustedCertSha256: cert.sha256Fingerprint);
    if (!mounted) return;
    await _found(server, address, again, cert.sha256Fingerprint, proxy);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final StashPalette p = StashPalette.of(context);
    final CertificateInfo? cert = _cert;
    final ServerAddress? typed = ServerAddress.tryParse(_text.text);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l.addrAddHelp,
          style: text.bodyMedium?.copyWith(color: p.textMuted),
        ),
        const SizedBox(height: StashTokens.space3),
        TextField(
          key: const ValueKey<String>('address-add-field'),
          controller: _text,
          enabled: !_busy,
          autofocus: true,
          keyboardType: TextInputType.url,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.go,
          onChanged: (_) {
            if (_message != null) setState(() => _message = null);
          },
          onSubmitted: (_) => unawaited(_add()),
          decoration: InputDecoration(
            labelText: l.landingAddressLabel,
            hintText: l.landingAddressExample,
          ),
        ),
        const SizedBox(height: StashTokens.space3),
        // This address's own proxy settings (D115, D246): the same section
        // as the address step, saved under this address only.
        ProxySettingsSection(
          key: const ValueKey<String>('address-add-proxy'),
          form: _proxy,
          host: typed?.base.host ?? l.proxyThisServer,
          currentHost: switch (cleanAddress(_text.text)) {
            final CleanAccepted c => c.host.toLowerCase(),
            _ => null,
          },
          cleartext:
              typed != null &&
              !typed.isPrivate &&
              _text.text.trim().toLowerCase().startsWith('http://'),
        ),
        const SizedBox(height: StashTokens.space3),
        if (_busy && _checking != null)
          Row(
            children: <Widget>[
              const StashSpinner(size: 16),
              const SizedBox(width: StashTokens.space3),
              Expanded(
                child: Text(
                  l.addrChecking(_checking!),
                  style: text.bodyMedium?.copyWith(color: p.textMuted),
                ),
              ),
            ],
          )
        else if (_message != null)
          Text(
            _message!,
            key: const ValueKey<String>('address-add-message'),
            style: text.bodyMedium?.copyWith(color: p.dangerInk),
          ),
        if (cert != null) ...<Widget>[
          Text(
            '${l.trustFingerprintLabel}: ${cert.sha256Fingerprint}',
            key: const ValueKey<String>('address-add-fingerprint'),
            style: text.bodySmall,
          ),
          const SizedBox(height: StashTokens.space2),
          StashButton(
            key: const ValueKey<String>('address-add-trust'),
            label: l.addrTrustCert,
            onPressed: () => unawaited(_trust()),
          ),
        ],
        const SizedBox(height: StashTokens.space3),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: StashButton(
            key: const ValueKey<String>('address-add-go'),
            label: l.addrAddAction,
            variant: StashButtonVariant.filled,
            loading: _busy,
            onPressed: _busy ? null : () => unawaited(_add()),
          ),
        ),
      ],
    );
  }
}
