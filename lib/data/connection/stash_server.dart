import 'package:freezed_annotation/freezed_annotation.dart';

import 'server_address.dart';

part 'stash_server.freezed.dart';
part 'stash_server.g.dart';

/// One extra address of a server (multi-address, A1): the same Stash reached
/// another way (home network, Tailscale, internet). Holds **no secrets**; its
/// proxy settings live in the credential store under the address id.
@freezed
abstract class ServerAddressEntry with _$ServerAddressEntry {
  const ServerAddressEntry._();

  const factory ServerAddressEntry({
    /// Normalized base URL (`scheme://host:port/path`).
    required String baseUrl,

    /// Self-signed certificate the user trusted for this address only.
    String? trustedCertSha256,

    /// Optional user label.
    String? label,

    /// When this address last answered as this server (UTC).
    DateTime? lastGoodAt,

    /// The phone's /24 prefix (e.g. `192.168.1`) when [lastGoodAt] was
    /// recorded; used by the ranking and the key-safety rule.
    String? lastPrefix,
  }) = _ServerAddressEntry;

  factory ServerAddressEntry.fromJson(Map<String, dynamic> json) =>
      _$ServerAddressEntryFromJson(json);

  /// Parsed [baseUrl]; stored values are always normalized.
  ServerAddress get address => ServerAddress.tryParse(baseUrl)!;
}

/// One configured Stash server (A1). Persisted in shared_preferences —
/// holds **no secrets** (SECURITY-PRIVACY §1): the API key lives only in the
/// secure credential store under `servers/<id>/apiKey`.
@freezed
abstract class StashServer with _$StashServer {
  const StashServer._();

  const factory StashServer({
    /// SHA-256 of the normalized address (see [ServerAddress.id]).
    required String id,

    /// Normalized base URL (`scheme://host:port/path`).
    required String baseUrl,

    /// User-facing label; defaults to the address.
    required String name,

    /// SHA-256 fingerprint (colon-separated uppercase hex) of a self-signed
    /// certificate the user explicitly trusted for this server only (A5).
    /// Null = system trust only. Revocable from the server list.
    String? trustedCertSha256,

    /// Further addresses of the same server (multi-address). Absent in JSON
    /// saved by older builds; then empty. The [id] never changes when an
    /// address is added or removed.
    @JsonKey(toJson: _entriesToJson) @Default(<ServerAddressEntry>[])
    List<ServerAddressEntry> more,

    /// Set only on a copy made by [atAddress]: the persisted primary
    /// [baseUrl]. Never saved or loaded.
    @JsonKey(includeFromJson: false, includeToJson: false)
    String? primaryBaseUrl,
  }) = _StashServer;

  factory StashServer.fromJson(Map<String, dynamic> json) =>
      _$StashServerFromJson(json);

  /// Parsed [baseUrl]; stored values are always normalized.
  ServerAddress get address => ServerAddress.tryParse(baseUrl)!;

  bool get hasTrustedSelfSignedCert => trustedCertSha256 != null;

  /// The persisted primary address (differs from [baseUrl] on a copy made by
  /// [atAddress]).
  String get primaryAddress => primaryBaseUrl ?? baseUrl;

  /// Every address of this server, primary first, each with its own
  /// certificate pin. On an [atAddress] copy the order is still primary first.
  List<ServerAddressEntry> get allAddresses {
    final List<ServerAddressEntry> out = <ServerAddressEntry>[];
    if (primaryBaseUrl == null) {
      out.add(ServerAddressEntry(
          baseUrl: baseUrl, trustedCertSha256: trustedCertSha256));
      out.addAll(more);
    } else {
      // The copy holds the chosen address in baseUrl and the others in more
      // (the primary among them): put the primary first again.
      final ServerAddressEntry chosen = ServerAddressEntry(
          baseUrl: baseUrl, trustedCertSha256: trustedCertSha256);
      for (final ServerAddressEntry e in <ServerAddressEntry>[chosen, ...more]) {
        if (e.baseUrl == primaryBaseUrl) out.insert(0, e);
      }
      for (final ServerAddressEntry e in <ServerAddressEntry>[chosen, ...more]) {
        if (e.baseUrl != primaryBaseUrl) out.add(e);
      }
    }
    return out;
  }

  /// The origins that may receive this server's API key: one per address.
  Set<String> get allOrigins =>
      <String>{for (final ServerAddressEntry e in allAddresses) e.address.origin};

  /// True when the address in use is not the persisted primary.
  bool get isOnExtraAddress =>
      primaryBaseUrl != null && primaryBaseUrl != baseUrl;

  /// Id of the address in use for per-address secrets (its proxy settings):
  /// null for the primary (legacy key `servers/<id>/proxy`), the address id
  /// (see [ServerAddress.id]) for an extra one.
  String? get proxyAddressId =>
      isOnExtraAddress ? address.id : null;

  /// A copy that talks to [url] (one of [allAddresses]) with the same [id].
  /// `server.address` then answers [url], so image, stream and relay URLs
  /// follow with no change at their call sites. Not for saving: use
  /// [persisted]. Null when [url] is not one of this server's addresses.
  StashServer? atAddress(String url) {
    final List<ServerAddressEntry> all = allAddresses;
    final int at = all.indexWhere((ServerAddressEntry e) => e.baseUrl == url);
    if (at < 0) return null;
    final ServerAddressEntry chosen = all[at];
    return StashServer(
      id: id,
      baseUrl: chosen.baseUrl,
      name: name,
      trustedCertSha256: chosen.trustedCertSha256,
      more: <ServerAddressEntry>[
        for (int i = 0; i < all.length; i++)
          if (i != at) all[i],
      ],
      primaryBaseUrl: all.first.baseUrl,
    );
  }

  /// The record to save: the primary back in [baseUrl], the rest in [more].
  StashServer get persisted {
    if (primaryBaseUrl == null) return this;
    final List<ServerAddressEntry> all = allAddresses;
    return StashServer(
      id: id,
      baseUrl: all.first.baseUrl,
      name: name,
      trustedCertSha256: all.first.trustedCertSha256,
      more: all.sublist(1),
    );
  }

  /// A copy with [entry] added as an extra address (ignored when its address
  /// is already one of this server's).
  StashServer withAddedAddress(ServerAddressEntry entry) {
    final StashServer base = persisted;
    if (base.allAddresses.any((ServerAddressEntry e) => e.baseUrl == entry.baseUrl)) {
      return base;
    }
    return base.copyWith(more: <ServerAddressEntry>[...base.more, entry]);
  }

  /// A copy without the extra address [url]; the primary cannot be removed
  /// this way.
  StashServer withoutAddress(String url) {
    final StashServer base = persisted;
    return base.copyWith(more: <ServerAddressEntry>[
      for (final ServerAddressEntry e in base.more)
        if (e.baseUrl != url) e,
    ]);
  }
}

List<Map<String, dynamic>> _entriesToJson(List<ServerAddressEntry> v) =>
    <Map<String, dynamic>>[for (final ServerAddressEntry e in v) e.toJson()];
