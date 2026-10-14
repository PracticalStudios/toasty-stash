import 'package:http/http.dart' as http;

import '../../core/logging.dart';
import '../../core/result.dart';
import '../graphql/__generated/operations/auth.graphql.dart';
import '../graphql/failure_mapper.dart';
import '../graphql/stash_client.dart' show NoRedirectHttpClient;
import 'proxy_settings.dart';
import 'raw_graphql.dart';
import 'server_address.dart';
import 'tls_trust.dart';

/// Username/password sign-in and API-key rotation (A3, A12).
///
/// Flow (same as the Android client): `POST /login` with form fields ->
/// session cookie -> `Credentials` query reads the server's API key ->
/// when none exists, `generateAPIKey(clear: false)` creates one. The
/// password and cookie live only for the duration of the call and are never
/// logged or stored; the caller saves the returned key in the secure store.
///
/// A service made by [withProxy] also sends a server's reverse-proxy
/// headers (D115) on every request, only to their own origin.
class LoginService {
  LoginService({
    ServerHttpClientFactory? httpClientFactory,
    this.timeout = const Duration(seconds: 15),
    this.proxyHeaders = ProxyHeaders.none,
  }) : _httpClientFactory = httpClientFactory ?? createServerHttpClient;

  final ServerHttpClientFactory _httpClientFactory;
  final Duration timeout;

  /// Reverse-proxy headers sent to their own origin.
  final ProxyHeaders proxyHeaders;

  /// This service sending [headers] too; the same service when there are
  /// none (so an injected fake keeps answering).
  LoginService withProxy(ProxyHeaders headers) =>
      headers.isEmpty && proxyHeaders.isEmpty
      ? this
      : LoginService(
          httpClientFactory: _httpClientFactory,
          timeout: timeout,
          proxyHeaders: headers,
        );

  /// A proxy's refusal of the answer to [url], if it was one.
  ProxyFailure? _proxyRefusal(Uri url, int status, Map<String, String> headers,
          {bool graphQLBody = false}) =>
      proxyRefusalOf(
        status: status,
        headers: headers,
        requestUrl: url,
        proxyHeadersSent: proxyHeaders.appliesTo(url),
        graphQLBody: graphQLBody,
      );

  Future<Result<String>> obtainApiKey({
    required ServerAddress address,
    required String username,
    required String password,
    String? trustedCertSha256,
  }) async {
    // Redirects are never followed (E2): dart:io would copy the ApiKey
    // header to the redirect target.
    final http.Client client = NoRedirectHttpClient(_httpClientFactory(
        trust: trustFor(address.base, trustedCertSha256)));
    try {
      final Map<String, String> proxy =
          proxyHeaders.forUrl(address.loginEndpoint);
      final http.Request login = http.Request('POST', address.loginEndpoint)
        ..followRedirects = false
        ..headers.addAll(proxy)
        ..bodyFields = <String, String>{
          'username': username,
          'password': password,
        };
      final http.StreamedResponse loginResponse =
          await client.send(login).timeout(timeout);
      await loginResponse.stream.drain<void>();
      final int status = loginResponse.statusCode;
      final ProxyFailure? refused = _proxyRefusal(
          address.loginEndpoint, status, loginResponse.headers);
      if (refused != null) return Err(refused);
      if (status == 401 || status == 403) {
        return const Err(AuthFailure('Username or password is incorrect'));
      }
      if (status != 200 && status != 302 && status != 303) {
        return Err(UnknownFailure('Sign-in failed (HTTP $status)'));
      }
      final String? cookie =
          sessionCookieFrom(loginResponse.headers['set-cookie']);
      // A proxy cookie header and Stash's session cookie share one line.
      final String? proxyCookie = _cookieOf(proxy);
      final Map<String, String> headers = <String, String>{
        ...proxy,
        if (cookie != null || proxyCookie != null)
          'Cookie': <String>[?proxyCookie, ?cookie].join('; '),
      };

      final RawGraphQLResponse credentials = await postGraphQL(
        client: client,
        endpoint: address.graphqlEndpoint,
        document: documentNodeQueryCredentials,
        headers: headers,
        timeout: timeout,
      );
      final Failure? credentialsFailure =
          _refusal(address, credentials) ?? _httpFailure(credentials);
      if (credentialsFailure != null) return Err(credentialsFailure);
      String key = '';
      try {
        key = Query$Credentials.fromJson(credentials.data!)
            .configuration
            .general
            .apiKey;
      } catch (e) {
        return Err(UnknownFailure('Unexpected sign-in response', e));
      }
      if (key.isNotEmpty) return Ok(key);

      final RawGraphQLResponse generated = await postGraphQL(
        client: client,
        endpoint: address.graphqlEndpoint,
        document: documentNodeMutationGenerateApiKey,
        variables: Variables$Mutation$GenerateApiKey(clear: false).toJson(),
        headers: headers,
        timeout: timeout,
      );
      final Failure? generateFailure =
          _refusal(address, generated) ?? _httpFailure(generated);
      if (generateFailure != null) return Err(generateFailure);
      try {
        key = Mutation$GenerateApiKey.fromJson(generated.data!).generateAPIKey;
      } catch (e) {
        return Err(UnknownFailure('Unexpected API key response', e));
      }
      if (key.isEmpty) {
        return const Err(UnknownFailure('The server did not create an API key'));
      }
      return Ok(key);
    } catch (e) {
      final Failure failure = mapGraphQLFailure(e);
      logger.warn('Sign-in to ${address.display} failed: ${failure.id}');
      return Err(failure);
    } finally {
      client.close();
    }
  }

  /// Invalidates the server-side API key (`generateAPIKey(clear: true)`).
  /// Every client using that key loses access, so the UI only calls this
  /// on explicit request (A12 "where permitted").
  Future<Result<void>> revokeApiKeyOnServer({
    required ServerAddress address,
    required String apiKey,
    String? trustedCertSha256,
  }) async {
    // Redirects are never followed (E2): dart:io would copy the ApiKey
    // header to the redirect target.
    final http.Client client = NoRedirectHttpClient(_httpClientFactory(
        trust: trustFor(address.base, trustedCertSha256)));
    try {
      final RawGraphQLResponse r = await postGraphQL(
        client: client,
        endpoint: address.graphqlEndpoint,
        document: documentNodeMutationGenerateApiKey,
        variables: Variables$Mutation$GenerateApiKey(clear: true).toJson(),
        headers: <String, String>{
          ...proxyHeaders.forUrl(address.graphqlEndpoint),
          'ApiKey': apiKey,
        },
        timeout: timeout,
      );
      final Failure? failure = _refusal(address, r) ?? _httpFailure(r);
      return failure == null ? const Ok<void>(null) : Err(failure);
    } catch (e) {
      return Err(mapGraphQLFailure(e));
    } finally {
      client.close();
    }
  }

  ProxyFailure? _refusal(ServerAddress address, RawGraphQLResponse r) =>
      _proxyRefusal(address.graphqlEndpoint, r.statusCode, r.headers,
          graphQLBody: r.isJson);

  static String? _cookieOf(Map<String, String> headers) {
    for (final MapEntry<String, String> e in headers.entries) {
      if (e.key.toLowerCase() == 'cookie') return e.value;
    }
    return null;
  }

  static Failure? _httpFailure(RawGraphQLResponse r) {
    if (r.statusCode == 401 || r.statusCode == 403) {
      return const AuthFailure('The server refused the sign-in session');
    }
    if (r.statusCode < 200 || r.statusCode >= 300) {
      return UnknownFailure('Server answered HTTP ${r.statusCode}');
    }
    if (r.data == null) {
      return r.errorMessages.isEmpty
          ? const UnknownFailure('Unexpected server response')
          : GraphQLValidationFailure(logger.redact(r.errorMessages.join('; ')));
    }
    return null;
  }
}

/// Builds a `Cookie` header value from a (possibly comma-joined)
/// `Set-Cookie` header, keeping only `name=value` pairs.
String? sessionCookieFrom(String? setCookie) {
  if (setCookie == null || setCookie.isEmpty) return null;
  final RegExp pair = RegExp(r'^\s*([^=\s;,]+)=([^;]*)');
  final List<String> cookies = <String>[];
  for (final String piece in setCookie.split(',')) {
    final String head = piece.split(';').first;
    final RegExpMatch? m = pair.firstMatch(head);
    if (m != null) cookies.add('${m.group(1)}=${m.group(2)!.trim()}');
  }
  return cookies.isEmpty ? null : cookies.join('; ');
}
