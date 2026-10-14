import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// Facts about a server certificate the system trust store rejected, shown
/// on the self-signed accept screen (A5).
class CertificateInfo {
  const CertificateInfo({
    required this.sha256Fingerprint,
    required this.host,
    required this.port,
    this.subject = '',
    this.issuer = '',
    this.validFrom,
    this.validUntil,
  });

  factory CertificateInfo.fromX509(X509Certificate cert, String host, int port) =>
      CertificateInfo(
        sha256Fingerprint: formatFingerprint(sha256.convert(cert.der).bytes),
        host: host,
        port: port,
        subject: cert.subject,
        issuer: cert.issuer,
        validFrom: cert.startValidity,
        validUntil: cert.endValidity,
      );

  /// Colon-separated uppercase hex, e.g. `AB:01:...` (32 bytes).
  final String sha256Fingerprint;
  final String host;
  final int port;
  final String subject;
  final String issuer;
  final DateTime? validFrom;
  final DateTime? validUntil;
}

/// `[0xab, 0x01]` -> `AB:01`.
String formatFingerprint(List<int> digest) => digest
    .map((int b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
    .join(':');

/// Decides whether a certificate that failed system validation may still
/// be used. Called only after system trust rejected it — valid certificates
/// never reach this hook, so it can only widen trust for one server.
abstract interface class CertificateTrustHook {
  bool trustsRejectedCertificate(CertificateInfo certificate);
}

/// Default: system trust only, nothing else accepted.
class SystemTrustOnly implements CertificateTrustHook {
  const SystemTrustOnly();

  @override
  bool trustsRejectedCertificate(CertificateInfo certificate) => false;
}

/// Per-server self-signed exception (A5, SECURITY-PRIVACY §2): accepts a
/// rejected certificate only when host, port, and SHA-256 fingerprint all
/// match what the user explicitly trusted. Never a global trust-all.
class PinnedFingerprintTrust implements CertificateTrustHook {
  const PinnedFingerprintTrust({
    required this.host,
    required this.port,
    required this.sha256Fingerprint,
  });

  final String host;
  final int port;
  final String sha256Fingerprint;

  @override
  bool trustsRejectedCertificate(CertificateInfo certificate) =>
      certificate.host.toLowerCase() == host.toLowerCase() &&
      certificate.port == port &&
      certificate.sha256Fingerprint.toUpperCase() ==
          sha256Fingerprint.toUpperCase();
}

/// Builds the HTTP client used for one server.
typedef ServerHttpClientFactory = http.Client Function({
  required CertificateTrustHook trust,
  void Function(CertificateInfo certificate)? onRejectedCertificate,
});

/// An [http.Client] that can build sibling clients with the same server
/// trust (certificate hook, rejected-certificate reporting).
///
/// Cancellable request scopes use this to get a short-lived client of their
/// own and close it when superseded (D88.8, `request_abort.dart`): closing
/// an [IOClient] tears its in-flight requests down at the socket, where
/// [http.AbortableRequest] only stops waiting for the answer.
abstract interface class ReplicableHttpClient implements http.Client {
  /// A new client with this client's trust configuration.
  http.Client newClient();
}

class _ReplicableIOClient extends http.BaseClient
    implements ReplicableHttpClient {
  _ReplicableIOClient(this._inner, this._build);

  final http.Client _inner;
  final http.Client Function() _build;

  /// Live `newClient()` clients, closed with this one (a session switch
  /// must not leave a search scope's connection open).
  final Set<_ChildClient> _children = <_ChildClient>{};

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      _inner.send(request);

  @override
  http.Client newClient() {
    final _ChildClient child = _ChildClient(_build(), _children.remove);
    _children.add(child);
    return child;
  }

  @override
  void close() {
    for (final _ChildClient child in List<_ChildClient>.of(_children)) {
      child.close();
    }
    _children.clear();
    _inner.close();
  }
}

/// A child client that removes itself from its parent when closed.
class _ChildClient extends http.BaseClient {
  _ChildClient(this._inner, this._onClose);

  final http.Client _inner;
  final void Function(_ChildClient) _onClose;
  bool _closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      _inner.send(request);

  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _inner.close();
    _onClose(this);
  }
}

/// How long the PICTURE client ([createPictureHttpClient]) keeps an unused
/// keep-alive connection (thumbnail-speed fix 6; dart:io's default is 15 s).
/// Scrolling back after a pause then reuses the sockets instead of
/// reconnecting (a TLS handshake on HTTPS servers). At most ~6 idle sockets.
/// The GraphQL/session client keeps 15 s: it has no retry for a socket a
/// proxy closed under it, and a stale one would show as offline.
const Duration kServerIdleTimeout = Duration(seconds: 60);

/// dart:io [HttpClient] whose bad-certificate callback goes through [trust]
/// and reports each rejected certificate to [onRejectedCertificate].
/// [idleTimeout]: how long an unused keep-alive connection stays open.
HttpClient createIoHttpClient({
  required CertificateTrustHook trust,
  void Function(CertificateInfo certificate)? onRejectedCertificate,
  Duration connectTimeout = const Duration(seconds: 10),
  Duration idleTimeout = const Duration(seconds: 15),
}) {
  return HttpClient()
    ..connectionTimeout = connectTimeout
    ..idleTimeout = idleTimeout
    ..badCertificateCallback = (X509Certificate cert, String host, int port) {
      final CertificateInfo info = CertificateInfo.fromX509(cert, host, port);
      onRejectedCertificate?.call(info);
      return trust.trustsRejectedCertificate(info);
    };
}

/// Default [ServerHttpClientFactory] over dart:io. The returned client is
/// [ReplicableHttpClient]: `newClient()` builds another client with the
/// same trust, for a cancellable request scope.
http.Client createServerHttpClient({
  required CertificateTrustHook trust,
  void Function(CertificateInfo certificate)? onRejectedCertificate,
}) => _replicableClient(
  trust,
  onRejectedCertificate,
  const Duration(seconds: 15),
);

/// Same as [createServerHttpClient] but keeps idle connections for
/// [kServerIdleTimeout]; used only by the picture loader.
http.Client createPictureHttpClient({
  required CertificateTrustHook trust,
  void Function(CertificateInfo certificate)? onRejectedCertificate,
}) => _replicableClient(trust, onRejectedCertificate, kServerIdleTimeout);

http.Client _replicableClient(
  CertificateTrustHook trust,
  void Function(CertificateInfo certificate)? onRejectedCertificate,
  Duration idleTimeout,
) {
  http.Client build() => IOClient(
    createIoHttpClient(
      trust: trust,
      onRejectedCertificate: onRejectedCertificate,
      idleTimeout: idleTimeout,
    ),
  );
  return _ReplicableIOClient(build(), build);
}

/// Trust hook for a server with an optional user-pinned fingerprint.
CertificateTrustHook trustFor(Uri base, String? pinnedSha256) =>
    pinnedSha256 == null
        ? const SystemTrustOnly()
        : PinnedFingerprintTrust(
            host: base.host,
            port: base.port,
            sha256Fingerprint: pinnedSha256);
