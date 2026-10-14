import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'proxy_settings.dart';
import 'server_address.dart';
import 'tls_trust.dart';

/// Checks whether GraphQL subscriptions can run over WebSocket for a
/// server; when not, features poll instead (GRAPHQL-OPERATIONS-MATRIX
/// §Subscriptions).
abstract interface class SubscriptionProbe {
  /// [proxyHeaders] (D115) are added to the upgrade request only when
  /// it goes to their own origin.
  Future<bool> webSocketReachable(
    ServerAddress address, {
    String? apiKey,
    String? trustedCertSha256,
    ProxyHeaders proxyHeaders = ProxyHeaders.none,
  });
}

/// Builds the dart:io client the probe opens its handshake with.
typedef IoHttpClientFactory = HttpClient Function({
  required CertificateTrustHook trust,
});

HttpClient _defaultIoClient({required CertificateTrustHook trust}) =>
    createIoHttpClient(trust: trust);

/// Opens `ws(s)://<server>/graphql` with the `graphql-transport-ws`
/// protocol, sends `connection_init`, and waits for `connection_ack`.
///
/// The upgrade handshake is sent by hand with `followRedirects = false`
/// (SECURITY-PRIVACY §2): `WebSocket.connect` follows redirects and copies
/// the `ApiKey` header to the redirect target. Any answer other than
/// `101 Switching Protocols` means "no WebSocket" and is never followed.
class WebSocketSubscriptionProbe implements SubscriptionProbe {
  const WebSocketSubscriptionProbe({
    this.timeout = const Duration(seconds: 5),
    this.clientFactory = _defaultIoClient,
  });

  final Duration timeout;
  /// Builds the client for each probe (tests inject one).
  final IoHttpClientFactory clientFactory;

  static const String _protocol = 'graphql-transport-ws';
  static const String _acceptGuid = '258EAFA5-E914-47DA-95CA-C5AB0DC85B11';

  @override
  Future<bool> webSocketReachable(
    ServerAddress address, {
    String? apiKey,
    String? trustedCertSha256,
    ProxyHeaders proxyHeaders = ProxyHeaders.none,
  }) async {
    final HttpClient client =
        clientFactory(trust: trustFor(address.base, trustedCertSha256));
    WebSocket? socket;
    try {
      final Uri ws = address.webSocketEndpoint;
      final Uri url = ws.replace(scheme: ws.isScheme('wss') ? 'https' : 'http');
      final Random random = Random.secure();
      final String nonce = base64Encode(
          List<int>.generate(16, (int _) => random.nextInt(256)));
      final HttpClientRequest request =
          await client.openUrl('GET', url).timeout(timeout);
      request.followRedirects = false;
      request.headers
        ..set(HttpHeaders.connectionHeader, 'Upgrade')
        ..set(HttpHeaders.upgradeHeader, 'websocket')
        ..set('Sec-WebSocket-Key', nonce)
        ..set('Sec-WebSocket-Version', '13')
        ..set('Sec-WebSocket-Protocol', _protocol)
        ..set(HttpHeaders.cacheControlHeader, 'no-cache');
      proxyHeaders.forUrl(url).forEach(request.headers.set);
      if (apiKey != null && apiKey.isNotEmpty) {
        request.headers.set('ApiKey', apiKey);
      }
      final HttpClientResponse response = await request.close().timeout(timeout);
      if (response.statusCode != HttpStatus.switchingProtocols) return false;
      final String expected = base64Encode(
          sha1.convert(utf8.encode('$nonce$_acceptGuid')).bytes);
      if (response.headers.value('Sec-WebSocket-Accept') != expected) {
        return false;
      }
      socket = WebSocket.fromUpgradedSocket(
        await response.detachSocket(),
        protocol: _protocol,
        serverSide: false,
      );
      socket.add(jsonEncode(<String, Object>{
        'type': 'connection_init',
        'payload': <String, Object>{},
      }));
      final Object? first = await socket.first.timeout(timeout);
      if (first is! String) return false;
      final Object? decoded = jsonDecode(first);
      return decoded is Map && decoded['type'] == 'connection_ack';
    } catch (_) {
      return false;
    } finally {
      await socket?.close();
      client.close(force: true);
    }
  }
}
