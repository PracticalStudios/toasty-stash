import 'package:freezed_annotation/freezed_annotation.dart';

import 'server_address.dart';

part 'stash_server.freezed.dart';
part 'stash_server.g.dart';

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
  }) = _StashServer;

  factory StashServer.fromJson(Map<String, dynamic> json) =>
      _$StashServerFromJson(json);

  /// Parsed [baseUrl]; stored values are always normalized.
  ServerAddress get address => ServerAddress.tryParse(baseUrl)!;

  bool get hasTrustedSelfSignedCert => trustedCertSha256 != null;
}
