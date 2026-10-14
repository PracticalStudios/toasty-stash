import 'package:graphql_flutter/graphql_flutter.dart';

import '../../core/logging.dart';
import '../../core/result.dart';
import 'failure_mapper.dart';

/// Runs one typed GraphQL operation and converts the outcome to a
/// [Result] of a domain model (GRAPHQL-OPERATIONS-MATRIX §2):
///
/// * data, no errors -> `Ok(map(parsed))`;
/// * errors next to data -> `Err(PartialDataFailure)` carrying whatever could
///   be mapped (typed parse first, [mapPartial] on the raw map as fallback)
///   and the error paths as affected fields;
/// * errors without data / transport errors -> typed failure through
///   [mapGraphQLFailure].
///
/// The operation must use `ErrorPolicy.all` (set here) so partial data is
/// kept, and `FetchPolicy.noCache` (ADR-04: normalized cache off). [log] is
/// the session's logger (E21); the app default when not given.
Future<Result<D>> runTypedOperation<T, D>({
  required Future<QueryResult<T>> Function(
    FetchPolicy fetchPolicy,
    ErrorPolicy errorPolicy,
  )
  send,
  required D Function(T parsed) map,
  D? Function(Map<String, dynamic> raw)? mapPartial,
  RedactingLogger? log,
}) async {
  final RedactingLogger l = log ?? logger;
  final QueryResult<T> result;
  try {
    result = await send(FetchPolicy.noCache, ErrorPolicy.all);
  } catch (error) {
    return Err<D>(mapGraphQLFailure(error, log: l));
  }

  final OperationException? exception = result.exception;
  final Map<String, dynamic>? data = result.data;

  if (exception == null) {
    if (data == null) {
      return const Err(UnknownFailure('Server returned no data'));
    }
    try {
      return Ok<D>(map(result.parsedData as T));
    } catch (error) {
      l.error('GraphQL response did not match the operation', error);
      return Err<D>(UnknownFailure('Unexpected server response', error));
    }
  }

  final bool hasData = data != null && data.values.any((v) => v != null);
  if (hasData &&
      exception.linkException == null &&
      exception.graphqlErrors.isNotEmpty) {
    D? partial;
    try {
      partial = map(result.parsedData as T);
    } catch (_) {
      partial = mapPartial?.call(data);
    }
    final List<String> fields = <String>[
      for (final GraphQLError e in exception.graphqlErrors)
        if (e.path != null && e.path!.isNotEmpty) e.path!.join('.'),
    ];
    final String message = exception.graphqlErrors
        .map((GraphQLError e) => e.message)
        .join('; ');
    return Err<D>(
      PartialDataFailure(
        l.redact(message),
        affectedFields: fields,
        partialData: partial,
      ),
    );
  }

  return Err<D>(mapGraphQLFailure(exception, log: l));
}
