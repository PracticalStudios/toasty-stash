import 'dart:async' show TimeoutException;
import 'dart:io' show SocketException, TlsException;

import 'package:champ/core/logging.dart';
import 'package:champ/core/result.dart';
import 'package:champ/data/connection/proxy_settings.dart';
import 'package:champ/data/graphql/stash_client.dart'
    show kProxyHeadersSentMarker;
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:http/http.dart' as http;

/// Maps any GraphQL client/transport error to the typed [Failure] taxonomy
/// (ARCHITECTURE-FLUTTER §5, ADR-04, GRAPHQL-OPERATIONS-MATRIX §2).
///
/// Every message derived from an error is redacted through [RedactingLogger]
/// before it is embedded in a [Failure] (SECURITY-PRIVACY §3). The
/// [Failure.cause] is a [FailureCauseSummary] (error type + HTTP status),
/// never the original error: HTTP exceptions hold the request and response,
/// whose headers carry the `ApiKey`.
///
/// [log] defaults to the app-wide logger.
Failure mapGraphQLFailure(Object error, {RedactingLogger? log}) =>
    _mapFailure(error, log ?? logger);

/// Redacted stand-in for the error behind a [Failure]: only the error's
/// type name and, for HTTP errors, the status code.
final class FailureCauseSummary {
  const FailureCauseSummary(this.type, [this.statusCode]);

  factory FailureCauseSummary.of(Object error) =>
      FailureCauseSummary(error.runtimeType.toString(), _statusCodeOf(error));

  final String type;
  final int? statusCode;

  @override
  bool operator ==(Object other) =>
      other is FailureCauseSummary &&
      other.type == type &&
      other.statusCode == statusCode;

  @override
  int get hashCode => Object.hash(type, statusCode);

  @override
  String toString() =>
      statusCode == null ? type : '$type(status: $statusCode)';
}

int? _statusCodeOf(Object error) => switch (error) {
      HttpLinkParserException(:final response) => response.statusCode,
      HttpLinkServerException(:final response) => response.statusCode,
      ServerException(:final statusCode) => statusCode,
      _ => null,
    };

const List<String> _dnsMarkers = [
  'failed host lookup',
  'getaddrinfo',
  'name or service not known',
  'no such host',
  'host not found',
  'host_not_found',
  'nodename nor servname',
];

const List<String> _timeoutMarkers = [
  'timeoutexception',
  'timed out',
];

/// dart:io's own message for its connect limit (nothing was sent yet).
const String _connectTimeoutMarker = 'http connection timed out';

const List<String> _tlsMarkers = [
  'handshakeexception',
  'certificateexception',
  'handshake',
  'certificate',
  'ssl error',
  'tls error',
  'badcertificate',
];

const List<String> _offlineMarkers = [
  'connection refused',
  'network is unreachable',
  'host is unreachable',
  'connection reset',
  'connection closed',
  'failed to connect',
  'connection failed',
];

bool _containsAny(String haystack, List<String> markers) =>
    markers.any(haystack.contains);

Failure _mapFailure(Object current, RedactingLogger log) {
  final FailureCauseSummary cause = FailureCauseSummary.of(current);

  if (current is OperationException) {
    if (current.graphqlErrors.isNotEmpty) {
      final joined = current.graphqlErrors
          .map((graphQLError) => graphQLError.message)
          .join('; ');
      return GraphQLValidationFailure(log.redact(joined), cause);
    }
    final linkException = current.linkException;
    if (linkException != null) {
      return _mapFailure(linkException, log);
    }
    return UnknownFailure(log.redact(current.toString()), cause);
  }

  if (current is TimeoutException) {
    return TimeoutFailure('Request timed out', cause);
  }

  // A superseded request was aborted on purpose (D88.8); it is not a
  // reachability failure and must not flip connectivity to offline. The
  // abort arrives directly or wrapped in a graphql `NetworkException`
  // ("Failed to connect ..."), which the offline text markers below would
  // otherwise match.
  if (_isAborted(current)) {
    return CancelledFailure('Request superseded', cause);
  }

  if (current is SocketException) {
    return _mapSocket(current, cause);
  }

  if (current is TlsException) {
    return TlsFailure('TLS/certificate error', cause);
  }

  // A reverse proxy's refusal (D115: its own sign-in, another challenge
  // than Stash's `FormBased`, or a login page on another host) names the
  // proxy, so recovery opens the proxy settings, not Stash's sign-in.
  final http.Response? raw = switch (current) {
    HttpLinkParserException(:final response) => response,
    HttpLinkServerException(:final response) => response,
    _ => null,
  };
  if (raw != null) {
    final StashBlock? block = stashBlockOf(raw.statusCode, raw.body);
    if (block != null) return StashBlockedFailure(block);
    final ProxyFailure? proxy = proxyRefusalOf(
      status: raw.statusCode,
      headers: raw.headers,
      requestUrl: raw.request?.url ?? Uri(),
      proxyHeadersSent: raw.headers[kProxyHeadersSentMarker] == '1',
      graphQLBody: _looksLikeGraphQL(raw),
    );
    if (proxy != null) return proxy;
  }

  // A non-JSON body (e.g. plain "Unauthorized") fails parsing before the
  // status code is checked; the raw response still carries it.
  if (current is HttpLinkParserException) {
    final int status = current.response.statusCode;
    if (status == 401) return AuthFailure('Authentication required', cause);
    if (status == 403) return ForbiddenFailure('Not permitted', cause);
    if (status >= 300) {
      return UnknownFailure('Unexpected server response (HTTP $status)', cause);
    }
  }

  if (current is ServerException) {
    if (current.statusCode == 401) {
      return AuthFailure('Authentication required', cause);
    }
    if (current.statusCode == 403) {
      return ForbiddenFailure('Not permitted', cause);
    }
    // Stash answers query validation errors with HTTP 400 + GraphQL errors.
    final List<GraphQLError>? errors = current.parsedResponse?.errors;
    if (errors != null && errors.isNotEmpty) {
      return GraphQLValidationFailure(
          log.redact(errors.map((GraphQLError e) => e.message).join('; ')),
          cause);
    }
  }

  // Flattened transport errors (e.g. http ClientException) only carry text.
  final text = current.toString().toLowerCase();
  if (_containsAny(text, _timeoutMarkers)) {
    return _timeout(text, cause);
  }
  if (_containsAny(text, _dnsMarkers)) {
    return DnsFailure('Host not found', cause);
  }
  if (_containsAny(text, _tlsMarkers)) {
    return TlsFailure('TLS/certificate error', cause);
  }
  if (_containsAny(text, _offlineMarkers)) {
    return OfflineFailure('No network connection', cause);
  }

  if (current is LinkException) {
    final original = current.originalException;
    if (original != null && !identical(original, current)) {
      return _mapFailure(original, log);
    }
  }

  if (current is HttpLinkServerException) {
    return UnknownFailure(
        'Unexpected server response (HTTP ${current.response.statusCode})',
        cause);
  }

  return UnknownFailure(log.redact(current.toString()), cause);
}

/// Whether the body reads like a GraphQL answer (Stash's own).
bool _looksLikeGraphQL(http.Response r) {
  try {
    final String body = r.body.trimLeft();
    return body.startsWith('{') &&
        (body.contains('"data"') || body.contains('"errors"'));
  } catch (_) {
    return false;
  }
}

/// Whether [error] is a [http.RequestAbortedException], directly or as the
/// original exception of a graphql link exception.
bool _isAborted(Object error) {
  if (error is http.RequestAbortedException) return true;
  if (error is LinkException) {
    final Object? original = error.originalException;
    return original != null &&
        !identical(original, error) &&
        _isAborted(original);
  }
  return false;
}

TimeoutFailure _timeout(String text, FailureCauseSummary cause) =>
    text.contains(_connectTimeoutMarker)
    ? TimeoutFailure.neverSent('Request timed out', cause)
    : TimeoutFailure('Request timed out', cause);

Failure _mapSocket(SocketException error, FailureCauseSummary cause) {
  final text = error.toString().toLowerCase();
  if (_containsAny(text, _dnsMarkers)) {
    return DnsFailure('Host not found', cause);
  }
  if (_containsAny(text, _timeoutMarkers)) {
    return _timeout(text, cause);
  }
  return OfflineFailure('No network connection', cause);
}
