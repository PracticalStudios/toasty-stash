import 'dart:async';
import 'dart:io' show HandshakeException, TlsException;

import 'package:http/http.dart' as http;

import '../../core/logging.dart';
import '../../core/result.dart';
import '../graphql/__generated/operations/system.graphql.dart';
import '../graphql/failure_mapper.dart';
import '../graphql/stash_client.dart' show NoRedirectHttpClient;
import '../models/server_info.dart';
import 'proxy_settings.dart';
import 'raw_graphql.dart';
import 'server_address.dart';
import 'stash_version.dart';
import 'tls_trust.dart';

/// Typed outcome of a connection test (A4). Every variant has its own
/// recovery action in the connection UI.
sealed class ConnectionResult {
  const ConnectionResult();
}

/// Reached a Stash that can be used (v0.30.0 or newer, D31; an older one
/// also connects and gets a notice) with the given credentials.
final class ConnectionSuccess extends ConnectionResult {
  const ConnectionSuccess(this.version);
  final ServerVersionInfo version;
}

/// The server answered but wants an API key or login (HTTP 401/403).
final class ConnectionAuthRequired extends ConnectionResult {
  const ConnectionAuthRequired({this.credentialsRejected = false});

  /// True when credentials were sent and refused (vs. none sent).
  final bool credentialsRejected;
}

/// An `http://` address reached a server that only speaks HTTPS.
/// [redirectTo] is set when the server redirected to `https://` on the
/// same host (D246 Q2): the address to switch to, with the typed folder.
final class ConnectionSslRequired extends ConnectionResult {
  const ConnectionSslRequired({this.redirectTo});
  final ServerAddress? redirectTo;
}

/// HTTPS server whose certificate the system does not trust; the user may
/// pin [certificate] for this server only (A5).
final class ConnectionSelfSignedCertRequired extends ConnectionResult {
  const ConnectionSelfSignedCertRequired(this.certificate);
  final CertificateInfo certificate;
}

/// A Stash older than [kMinimumStashVersion], or one without a readable
/// version. There is no upper limit: newer servers are supported.
final class ConnectionUnsupportedVersion extends ConnectionResult {
  const ConnectionUnsupportedVersion(this.serverVersion, {this.tooOld = false});

  /// Reported version; null for dev builds without a version string.
  final String? serverVersion;

  /// True when the server is older than [kMinimumStashVersion]: the fix is
  /// updating the server.
  final bool tooOld;
}

/// Whether [version] is supported: at least [kMinimumStashVersion], however
/// new. Null or unreadable versions are not supported.
ConnectionResult? checkStashVersion(String? version) {
  final StashVersion? v = StashVersion.tryParse(version);
  if (v == null) return ConnectionUnsupportedVersion(version);
  if (v < StashVersion.tryParse(kMinimumStashVersion)!) {
    return ConnectionUnsupportedVersion(version, tooOld: true);
  }
  return null;
}

/// Anything else, as a typed [Failure].
final class ConnectionError extends ConnectionResult {
  const ConnectionError(this.failure);
  final Failure failure;
}

/// Runs the `version` query against a server exactly as a session would
/// (same trust hook, same `ApiKey` header rules) and classifies the answer.
///
/// A tester made by [withProxy] also sends a server's reverse-proxy
/// headers (D115) — only to their own origin — and tells a proxy's
/// refusal ([ProxyFailure]) from Stash's own.
class ConnectionTester {
  ConnectionTester({
    ServerHttpClientFactory? httpClientFactory,
    this.timeout = const Duration(seconds: 15),
    this.proxyHeaders = ProxyHeaders.none,
  }) : _httpClientFactory = httpClientFactory ?? createServerHttpClient;

  final ServerHttpClientFactory _httpClientFactory;
  final Duration timeout;

  /// Reverse-proxy headers sent with every test to their own origin.
  final ProxyHeaders proxyHeaders;

  /// This tester sending [headers] too; the same tester when there are
  /// none (so an injected fake keeps answering).
  ConnectionTester withProxy(ProxyHeaders headers) =>
      headers.isEmpty && proxyHeaders.isEmpty
      ? this
      : ConnectionTester(
          httpClientFactory: _httpClientFactory,
          timeout: timeout,
          proxyHeaders: headers,
        );

  /// [timeout] overrides [ConnectionTester.timeout] for this call (the
  /// connect screen's parallel probe uses short ones). Completing [abort]
  /// closes the client, which ends a request still in flight.
  Future<ConnectionResult> test({
    required ServerAddress address,
    String? apiKey,
    String? trustedCertSha256,
    String? sessionCookie,
    Duration? timeout,
    Future<void>? abort,
  }) async {
    CertificateInfo? rejected;
    // Never follow a redirect: dart:io would copy the ApiKey header to
    // the target (E2). A 3xx is classified below instead.
    final http.Client client = NoRedirectHttpClient(_httpClientFactory(
      trust: trustFor(address.base, trustedCertSha256),
      onRejectedCertificate: (CertificateInfo c) => rejected = c,
    ));
    bool closed = false;
    void close() {
      if (closed) return;
      closed = true;
      client.close();
    }

    unawaited(abort?.then((_) => close()));
    final bool sentCredentials =
        (apiKey != null && apiKey.isNotEmpty) || sessionCookie != null;
    final Map<String, String> proxy =
        proxyHeaders.forUrl(address.graphqlEndpoint);
    try {
      final RawGraphQLResponse response = await postGraphQL(
        client: client,
        endpoint: address.graphqlEndpoint,
        document: documentNodeQueryVersion,
        headers: <String, String>{
          ...proxy,
          if (apiKey != null && apiKey.isNotEmpty) 'ApiKey': apiKey,
          'Cookie': ?sessionCookie,
        },
        timeout: timeout ?? this.timeout,
      );
      return _classify(address, response, sentCredentials,
          proxySent: proxy.isNotEmpty,
          proxySignInSent: proxy.keys
              .any((String k) => k.toLowerCase() == 'authorization'));
    } on HandshakeException catch (e) {
      return _tlsResult(rejected, trustedCertSha256, e);
    } on TlsException catch (e) {
      return _tlsResult(rejected, trustedCertSha256, e);
    } catch (e) {
      if (rejected != null) {
        return _tlsResult(rejected, trustedCertSha256, e);
      }
      final Failure failure = mapGraphQLFailure(e);
      logger.warn('Connection test to ${address.display} failed: '
          '${failure.id}');
      return ConnectionError(failure);
    } finally {
      close();
    }
  }

  ConnectionResult _tlsResult(
      CertificateInfo? rejected, String? pinned, Object error) {
    if (rejected != null && !_matchesPin(rejected, pinned)) {
      // A pinned certificate that no longer matches is reported the same
      // way: the user must look at the new fingerprint explicitly.
      return ConnectionSelfSignedCertRequired(rejected);
    }
    // The pinned certificate was accepted, so a handshake that still fails
    // is something else (for example a proxy that demands a client
    // certificate, which the app cannot offer). Asking to trust the same
    // certificate again would only loop.
    return ConnectionError(TlsFailure('TLS/certificate error', error));
  }

  static bool _isRoot(ServerAddress a) =>
      a.base.path.isEmpty || a.base.path == '/';

  /// The `https://` address a plain-http [address] redirects to, when the
  /// redirect stays on the same host (another host is a login page and
  /// was classified before). Keeps the typed folder; only the scheme and
  /// port follow the redirect. Null for anything else.
  static ServerAddress? _httpsRedirect(
      ServerAddress address, RawGraphQLResponse r) {
    if (address.isHttps) return null;
    final String location = (r.headers['location'] ?? '').trim();
    if (location.isEmpty) return null;
    final Uri? next = Uri.tryParse(location);
    if (next == null) return null;
    final Uri target = address.graphqlEndpoint.resolveUri(next);
    if (target.scheme.toLowerCase() != 'https' ||
        target.host.toLowerCase() != address.base.host.toLowerCase()) {
      return null;
    }
    return ServerAddress.tryParse(Uri(
      scheme: 'https',
      host: address.base.host,
      port: target.port,
      path: address.base.path,
    ).toString());
  }

  static bool _matchesPin(CertificateInfo c, String? pinned) =>
      pinned != null &&
      c.sha256Fingerprint.toUpperCase() == pinned.toUpperCase();

  ConnectionResult _classify(
      ServerAddress address, RawGraphQLResponse r, bool sentCredentials,
      {bool proxySent = false, bool proxySignInSent = false}) {
    // Stash's own network rules (0.32), before the proxy and sign-in reads.
    final StashBlock? block = stashBlockOf(r.statusCode, r.body);
    if (block != null) return ConnectionError(StashBlockedFailure(block));
    // A reverse proxy's refusal names the proxy, never Stash's sign-in.
    final ProxyFailure? refusal = proxyRefusalOf(
      status: r.statusCode,
      headers: r.headers,
      requestUrl: address.graphqlEndpoint,
      proxyHeadersSent: proxySent,
      graphQLBody: r.isJson,
      stashChallenges: true,
    );
    // D246 Q3: a sign-in that was sent and still gets the challenge was
    // not accepted (wrong, not missing).
    final ProxyFailure? proxy =
        refusal != null && refusal.kind == ProxyRefusal.signIn && proxySignInSent
        ? ProxyFailure(ProxyRefusal.signIn,
            status: refusal.status, signInRejected: true)
        : refusal;
    if (proxy != null) {
      logger.warn('Connection test to ${address.display}: proxy refused '
          '(${proxy.kind.name}, ${r.statusCode})');
      return ConnectionError(proxy);
    }
    if (r.statusCode == 401 || r.statusCode == 403) {
      return ConnectionAuthRequired(credentialsRejected: sentCredentials);
    }
    // Go's HTTPS listener answers plain HTTP with 400 "Client sent an HTTP
    // request to an HTTPS server." (the Android client maps this the same).
    if (r.statusCode == 400 && !address.isHttps && !r.isJson) {
      return const ConnectionSslRequired();
    }
    if (r.statusCode >= 300 && r.statusCode < 400) {
      final ServerAddress? https = _httpsRedirect(address, r);
      if (https != null) return ConnectionSslRequired(redirectTo: https);
      return ConnectionError(UnknownFailure(
          'The server redirected (HTTP ${r.statusCode}); '
          'use the address it redirects to'));
    }
    // D246 Q2: Stash never answers 404 for its GraphQL endpoint, so a 404
    // at an address without a folder means no Stash at that root.
    if (r.statusCode == 404 && _isRoot(address)) {
      return const ConnectionError(StashNotFoundAtRootFailure());
    }
    if (r.statusCode < 200 || r.statusCode >= 300) {
      return ConnectionError(UnknownFailure('Server answered HTTP ${r.statusCode}'));
    }
    final Map<String, dynamic>? data = r.data;
    if (data == null) {
      if (r.errorMessages.isNotEmpty) {
        return ConnectionError(
            GraphQLValidationFailure(logger.redact(r.errorMessages.join('; '))));
      }
      return const ConnectionError(
          UnknownFailure('The address did not answer like a Stash server'));
    }
    final Query$Version parsed;
    try {
      parsed = Query$Version.fromJson(data);
    } catch (e) {
      return ConnectionError(
          UnknownFailure('The address did not answer like a Stash server', e));
    }
    final String? version = parsed.version.version;
    final ConnectionResult? unsupported = checkStashVersion(version);
    // A server older than the minimum still connects: the session's version
    // watch shows a dismissable notice. Only an unreadable version is refused.
    if (unsupported is ConnectionUnsupportedVersion && !unsupported.tooOld) {
      return unsupported;
    }
    return ConnectionSuccess(ServerVersionInfo(
      version: version,
      hash: parsed.version.hash,
      buildTime: parsed.version.build_time,
    ));
  }
}
