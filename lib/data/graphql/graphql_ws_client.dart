import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:gql/ast.dart';
import 'package:gql/language.dart' show printNode;

import '../connection/proxy_settings.dart';
import '../connection/server_address.dart';
import '../connection/subscription_probe.dart' show IoHttpClientFactory;
import '../connection/tls_trust.dart';
import 'schema_compat.dart';

/// Why a subscription stopped. Transport problems ([GraphqlWsUnavailable],
/// [GraphqlWsClosed]) mean "use polling"; [GraphqlWsOperationError] is the
/// server rejecting the operation itself.
sealed class GraphqlWsException implements Exception {
  const GraphqlWsException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The WebSocket could not be opened or the server never acknowledged it.
final class GraphqlWsUnavailable extends GraphqlWsException {
  const GraphqlWsUnavailable(super.message);
}

/// The socket closed before the subscription completed.
final class GraphqlWsClosed extends GraphqlWsException {
  const GraphqlWsClosed(super.message);
}

/// The server answered the subscription with GraphQL errors.
final class GraphqlWsOperationError extends GraphqlWsException {
  const GraphqlWsOperationError(super.message);
}

HttpClient _defaultIoClient({required CertificateTrustHook trust}) =>
    createIoHttpClient(trust: trust);

/// GraphQL subscriptions over `graphql-transport-ws` on the session's own
/// origin (`ws(s)://<server>/graphql`, GRAPHQL-OPERATIONS-MATRIX
/// §Subscriptions).
///
/// The socket is opened with the same rules as
/// [WebSocketSubscriptionProbe] (SECURITY-PRIVACY §2): the upgrade request
/// is sent by hand with `followRedirects = false`, so the `ApiKey` header
/// only ever goes to the session origin; any answer other than
/// `101 Switching Protocols` with the right accept hash means "no
/// WebSocket" and is never followed. The server's certificate goes through
/// the server's own trust hook.
///
/// Each [subscribe] opens its own socket and closes it when the listener
/// cancels (a view shows at most two live streams: jobs and logs).
///
/// Subscriptions go through the session's schema-compat layer like every
/// query (B2-14, COMPAT-RANGE §4.7): the document is pruned to the
/// server's schema, unknown variable keys are dropped, and each event's
/// pruned keys are filled back before the generated parser sees them.
class GraphqlWsClient {
  GraphqlWsClient({
    required this.address,
    required this.apiKey,
    this.trustedCertSha256,
    this.timeout = const Duration(seconds: 10),
    this.clientFactory = _defaultIoClient,
    this.compat,
    this.proxyHeaders = ProxyHeaders.none,
    this.pingInterval = const Duration(seconds: 15),
  });

  /// The server's reverse-proxy headers (D115), sent on the upgrade only
  /// when it goes to their own origin.
  final ProxyHeaders proxyHeaders;

  /// The session's schema adapter (from its probe), or null to send
  /// documents unchanged (no probe answer).
  final Future<SchemaCompat?> Function()? compat;

  final ServerAddress address;

  /// Reads the session's API key when a socket opens (null = no key).
  final Future<String?> Function() apiKey;
  final String? trustedCertSha256;

  /// Limit for the upgrade and for the server's `connection_ack`.
  final Duration timeout;
  final IoHttpClientFactory clientFactory;

  /// WebSocket ping interval (RFC 6455 keepalive): a half-open socket
  /// (NAT timeout, host gone without FIN) then fails its ping and reports
  /// `onError`/`onDone`, so callers fall back to polling instead of
  /// looking "live" on stale data.
  final Duration? pingInterval;

  static const String protocol = 'graphql-transport-ws';
  static const String _acceptGuid = '258EAFA5-E914-47DA-95CA-C5AB0DC85B11';
  static const String _id = '1';

  /// Runs [document] as a subscription. The stream emits each `next`
  /// payload's `data`; [onReady] runs once the server has acknowledged
  /// the connection and the subscription was sent. Errors are
  /// [GraphqlWsException]s (or the socket's own error); the stream closes
  /// after an error or when the server completes the operation.
  Stream<Map<String, dynamic>> subscribe(
    DocumentNode document, {
    String? operationName,
    Map<String, dynamic> variables = const <String, dynamic>{},
    void Function()? onReady,
  }) {
    late final StreamController<Map<String, dynamic>> out;
    HttpClient? http;
    WebSocket? socket;
    StreamSubscription<Object?>? incoming;
    Timer? ackTimer;
    bool subscribed = false;
    bool finished = false;
    SchemaCompat? adapter;
    PreparedDocument? prepared;
    Map<String, dynamic> sendVariables = variables;

    Future<void> finish({Object? error}) async {
      if (finished) return;
      finished = true;
      ackTimer?.cancel();
      await incoming?.cancel();
      final WebSocket? s = socket;
      if (s != null) {
        if (subscribed && s.readyState == WebSocket.open) {
          s.add(jsonEncode(<String, String>{'type': 'complete', 'id': _id}));
        }
        unawaited(s.close(WebSocketStatus.normalClosure).catchError((_) {}));
      }
      http?.close(force: true);
      if (!out.isClosed) {
        if (error != null) out.addError(error);
        await out.close();
      }
    }

    void onMessage(Object? raw) {
      if (finished) return;
      final Object? decoded = raw is String ? _tryDecode(raw) : null;
      if (decoded is! Map) {
        unawaited(finish(error: const GraphqlWsClosed('Unreadable message')));
        return;
      }
      switch (decoded['type']) {
        case 'connection_ack':
          ackTimer?.cancel();
          subscribed = true;
          socket!.add(
            jsonEncode(<String, Object?>{
              'type': 'subscribe',
              'id': _id,
              'payload': <String, Object?>{
                'query': printNode(prepared?.document ?? document),
                'operationName': ?operationName,
                'variables': sendVariables,
              },
            }),
          );
          onReady?.call();
        case 'ping':
          socket!.add(jsonEncode(<String, String>{'type': 'pong'}));
        case 'next' when decoded['id'] == _id:
          final Object? payload = decoded['payload'];
          final Object? data = payload is Map ? payload['data'] : null;
          final Object? errors = payload is Map ? payload['errors'] : null;
          if (data is Map) {
            final Map<String, dynamic> event = Map<String, dynamic>.from(data);
            final PreparedDocument? p = prepared;
            out.add(
              adapter != null && p != null
                  ? adapter!.fill(p, event) ?? event
                  : event,
            );
          } else {
            unawaited(
              finish(error: GraphqlWsOperationError(_messages(errors))),
            );
          }
        case 'error' when decoded['id'] == _id:
          unawaited(
            finish(
              error: GraphqlWsOperationError(_messages(decoded['payload'])),
            ),
          );
        case 'complete' when decoded['id'] == _id:
          unawaited(finish());
        default:
          break;
      }
    }

    Future<void> open() async {
      try {
        adapter = await compat?.call();
        if (finished) return;
        final SchemaCompat? a = adapter;
        if (a != null) {
          final PreparedDocument p = a.prepare(document);
          prepared = p;
          sendVariables = a.pruneVariables(p, variables);
        }
        http = clientFactory(trust: trustFor(address.base, trustedCertSha256));
        final String? key = await apiKey();
        if (finished) return;
        socket = await _upgrade(http!, key);
        if (finished) {
          unawaited(socket!.close());
          return;
        }
        socket!.pingInterval = pingInterval;
        incoming = socket!.listen(
          onMessage,
          onError: (Object e) => finish(error: GraphqlWsClosed('$e')),
          onDone: () => finish(
            error: GraphqlWsClosed('Socket closed (${socket?.closeCode})'),
          ),
        );
        socket!.add(
          jsonEncode(<String, Object>{
            'type': 'connection_init',
            'payload': <String, Object>{},
          }),
        );
        ackTimer = Timer(timeout, () {
          unawaited(
            finish(error: const GraphqlWsUnavailable('No acknowledgement')),
          );
        });
      } on GraphqlWsException catch (e) {
        await finish(error: e);
      } catch (e) {
        await finish(error: GraphqlWsUnavailable('$e'));
      }
    }

    out = StreamController<Map<String, dynamic>>(
      onListen: () => unawaited(open()),
      onCancel: () => finish(),
    );
    return out.stream;
  }

  /// Sends the upgrade by hand (no redirects) and checks the answer.
  Future<WebSocket> _upgrade(HttpClient client, String? key) async {
    final Uri ws = address.webSocketEndpoint;
    final Uri url = ws.replace(scheme: ws.isScheme('wss') ? 'https' : 'http');
    final Random random = Random.secure();
    final String nonce = base64Encode(
      List<int>.generate(16, (int _) => random.nextInt(256)),
    );
    final HttpClientRequest request = await client
        .openUrl('GET', url)
        .timeout(timeout);
    request.followRedirects = false;
    request.headers
      ..set(HttpHeaders.connectionHeader, 'Upgrade')
      ..set(HttpHeaders.upgradeHeader, 'websocket')
      ..set('Sec-WebSocket-Key', nonce)
      ..set('Sec-WebSocket-Version', '13')
      ..set('Sec-WebSocket-Protocol', protocol)
      ..set(HttpHeaders.cacheControlHeader, 'no-cache');
    proxyHeaders.forUrl(url).forEach(request.headers.set);
    if (key != null && key.isNotEmpty) request.headers.set('ApiKey', key);
    final HttpClientResponse response = await request.close().timeout(timeout);
    if (response.statusCode != HttpStatus.switchingProtocols) {
      unawaited(response.drain<void>().catchError((_) {}));
      throw GraphqlWsUnavailable('Upgrade refused (${response.statusCode})');
    }
    final String expected = base64Encode(
      sha1.convert(utf8.encode('$nonce$_acceptGuid')).bytes,
    );
    if (response.headers.value('Sec-WebSocket-Accept') != expected) {
      throw const GraphqlWsUnavailable('Bad upgrade answer');
    }
    return WebSocket.fromUpgradedSocket(
      await response.detachSocket(),
      protocol: protocol,
      serverSide: false,
    );
  }

  static Object? _tryDecode(String raw) {
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }

  static String _messages(Object? errors) {
    if (errors is List) {
      final Iterable<String> m = errors.whereType<Map<Object?, Object?>>().map(
        (Map<Object?, Object?> e) => '${e['message'] ?? ''}',
      );
      if (m.isNotEmpty) return m.join('; ');
    }
    return 'Subscription error';
  }
}
