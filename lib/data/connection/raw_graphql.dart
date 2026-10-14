import 'dart:convert';

import 'package:gql/ast.dart';
import 'package:gql/language.dart' show printNode;
import 'package:http/http.dart' as http;

/// Plain HTTP answer to a GraphQL POST, kept raw so the connection tester
/// and login service can read status codes and bodies that the GraphQL
/// client would hide (A3/A4).
class RawGraphQLResponse {
  const RawGraphQLResponse({
    required this.statusCode,
    required this.body,
    this.data,
    this.errorMessages = const <String>[],
    this.headers = const <String, String>{},
  });

  final int statusCode;
  final String body;

  /// Response headers, lowercase names (`www-authenticate`, `location`):
  /// they tell a reverse proxy's refusal from Stash's own (D115).
  final Map<String, String> headers;

  /// `data` object when the body was GraphQL JSON.
  final Map<String, dynamic>? data;
  final List<String> errorMessages;

  bool get isJson => data != null || errorMessages.isNotEmpty;
}

/// POSTs one operation from a generated [document] to [endpoint].
/// Throws transport exceptions (socket/TLS/timeout) for the caller to map.
Future<RawGraphQLResponse> postGraphQL({
  required http.Client client,
  required Uri endpoint,
  required DocumentNode document,
  Map<String, dynamic> variables = const <String, dynamic>{},
  Map<String, String> headers = const <String, String>{},
  Duration timeout = const Duration(seconds: 15),
}) async {
  final http.Response response = await client
      .post(
        endpoint,
        headers: <String, String>{
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          ...headers,
        },
        body: jsonEncode(<String, Object?>{
          'query': printNode(document),
          'variables': variables,
        }),
      )
      .timeout(timeout);

  Map<String, dynamic>? data;
  final List<String> errors = <String>[];
  try {
    final Object? decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      final Object? d = decoded['data'];
      if (d is Map<String, dynamic>) data = d;
      final Object? e = decoded['errors'];
      if (e is List) {
        for (final Object? item in e) {
          if (item is Map && item['message'] is String) {
            errors.add(item['message'] as String);
          }
        }
      }
    }
  } on FormatException {
    // Not JSON (HTML error page, proxy page, plain text).
  }
  return RawGraphQLResponse(
    statusCode: response.statusCode,
    body: response.body,
    data: data,
    errorMessages: errors,
    headers: response.headers,
  );
}
