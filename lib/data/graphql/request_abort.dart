import 'dart:async';

import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:http/http.dart' as http;

import '../connection/tls_trust.dart' show ReplicableHttpClient;

/// Cancels the GraphQL requests sent with it (D88.8, review r1 #1).
///
/// The search controller keeps one token per typed text: [abort] completes
/// when that text is replaced, so every HTTP request still open for the old
/// text is torn down instead of the server finishing work nobody waits
/// for. A request whose token is already aborted is never sent.
///
/// Pass it with `runRawOperation(cancel:)`; the token travels to the HTTP
/// layer through [RequestAbortLink] and [RequestAbortHttpClient].
class RequestAbortToken extends ContextEntry {
  RequestAbortToken();

  /// Unique per token: [ContextEntry.==] deep-compares [fieldsForEquality],
  /// so returning `[this]` (or `[]`, which makes distinct tokens equal)
  /// would break token identity — the abort client's scope map is keyed by
  /// token. A plain id terminates the comparison without collisions.
  static int _nextId = 0;
  final int _id = _nextId++;

  final Completer<void> _aborted = Completer<void>();

  /// Completes when [abort] is called; the HTTP requests made with this
  /// token abort on it.
  Future<void> get whenAborted => _aborted.future;

  bool get isAborted => _aborted.isCompleted;

  /// Supersedes every request made with this token. Idempotent.
  void abort() {
    if (!_aborted.isCompleted) _aborted.complete();
  }

  @override
  List<Object?> get fieldsForEquality => <Object?>[_id];
}

/// Puts the abort token of a request on its HTTP request ([abortHeader]):
/// the token is stored under a short id that [RequestAbortHttpClient] reads
/// back and removes before the request reaches the network.
///
/// Requests without a [RequestAbortToken] in their context pass through
/// untouched.
class RequestAbortLink extends Link {
  /// Internal hop header; never sent to the server.
  static const String abortHeader = 'x-champ-request-abort';

  static final Map<String, RequestAbortToken> _pending =
      <String, RequestAbortToken>{};
  static int _next = 0;

  @override
  Stream<Response> request(Request request, [NextLink? forward]) async* {
    final RequestAbortToken? token = request.context.entry<RequestAbortToken>();
    if (token == null) {
      yield* forward!(request);
      return;
    }
    if (token.isAborted) {
      throw http.RequestAbortedException(null);
    }
    final String id = '${++_next}';
    _pending[id] = token;
    final Request outgoing = request.updateContextEntry<HttpLinkHeaders>(
      (HttpLinkHeaders? headers) => HttpLinkHeaders(
        headers: <String, String>{...?headers?.headers, abortHeader: id},
      ),
    );
    try {
      yield* forward!(outgoing);
    } finally {
      _pending.remove(id);
    }
  }
}

/// Sends the HTTP requests of a [RequestAbortToken] through a short-lived
/// client of their own ([ReplicableHttpClient.newClient]) and closes it
/// when the token is aborted (D88.8, review r1 #1: "use a short-lived HTTP
/// client and close it when the text changes"). Closing the client tears
/// the connection down, so the server stops working on the superseded
/// text; results are dropped by the generation counters besides.
///
/// A client that cannot be replicated (tests, fixtures) falls back to
/// [http.AbortableRequest]: the app stops waiting, the socket is left open.
///
/// Only plain [http.Request]s (the JSON GraphQL body) carry a token;
/// anything else (a multipart upload) is forwarded with the internal
/// header removed.
class RequestAbortHttpClient extends http.BaseClient {
  RequestAbortHttpClient(this._inner);

  final http.Client _inner;

  /// One live client per token; shared by the token's requests so they
  /// reuse its connection, closed together on abort.
  final Map<RequestAbortToken, http.Client> _scopes =
      <RequestAbortToken, http.Client>{};

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    final String? id = request.headers.remove(RequestAbortLink.abortHeader);
    final RequestAbortToken? token = id == null
        ? null
        : RequestAbortLink._pending[id];
    if (token == null) return _inner.send(request);
    if (token.isAborted) {
      throw http.RequestAbortedException(request.url);
    }
    if (request is! http.Request) return _inner.send(request);
    final http.Client? scope = _scopeFor(token);
    return scope == null
        ? _sendAbortable(token, request)
        : _sendInScope(token, request, scope);
  }

  /// The token's own client, or null when the inner client cannot be
  /// replicated.
  http.Client? _scopeFor(RequestAbortToken token) {
    final http.Client inner = _inner;
    if (inner is! ReplicableHttpClient) return null;
    http.Client? scope = _scopes[token];
    if (scope == null) {
      scope = inner.newClient();
      _scopes[token] = scope;
      final http.Client closing = scope;
      unawaited(
        token.whenAborted.then((_) {
          if (identical(_scopes[token], closing)) _scopes.remove(token);
          closing.close();
        }),
      );
    }
    return scope;
  }

  /// Sends through the token's client; a failure caused by the client
  /// being closed on abort reads as [http.RequestAbortedException] (a
  /// cancelled read, never "offline").
  Future<http.StreamedResponse> _sendInScope(
    RequestAbortToken token,
    http.Request request,
    http.Client scope,
  ) async {
    try {
      return await scope.send(request);
    } on Object {
      if (token.isAborted) {
        throw http.RequestAbortedException(request.url);
      }
      rethrow;
    }
  }

  /// Fallback without a replicable client: an [http.AbortableRequest]
  /// stops the app waiting (the socket stays open).
  Future<http.StreamedResponse> _sendAbortable(
    RequestAbortToken token,
    http.Request request,
  ) async {
    final http.AbortableRequest outgoing =
        http.AbortableRequest(
            request.method,
            request.url,
            abortTrigger: token.whenAborted,
          )
          ..followRedirects = request.followRedirects
          ..persistentConnection = request.persistentConnection
          ..headers.addAll(request.headers);
    if (request.bodyBytes.isNotEmpty) outgoing.bodyBytes = request.bodyBytes;
    try {
      return await _inner.send(outgoing);
    } on Object {
      if (token.isAborted) {
        throw http.RequestAbortedException(request.url);
      }
      rethrow;
    }
  }

  @override
  void close() {
    for (final http.Client scope in _scopes.values) {
      scope.close();
    }
    _scopes.clear();
    _inner.close();
  }
}
