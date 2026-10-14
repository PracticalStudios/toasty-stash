import 'package:graphql_flutter/graphql_flutter.dart';

import '../../core/logging.dart';
import '../../core/result.dart';
import '../graphql/__generated/operations/front_page.graphql.dart';
import '../graphql/query_runner.dart';

/// Reads and writes the server's free-form UI configuration
/// (`configuration.ui`), which holds the Home front-page rows under
/// `frontPageContent` (P4.1, matrix B2).
///
/// Generated GraphQL types stay inside this file. The write is a plain
/// call; callers route it through `ServerSession.mutate` so it is blocked
/// while offline (O10).
class FrontPageRepository {
  FrontPageRepository(this._client, {this.log});

  final GraphQLClient _client;

  /// Session logger (E21).
  final RedactingLogger? log;

  /// The whole `configuration.ui` map.
  Future<Result<Map<String, dynamic>>> readUi() => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) => _client.query$FrontPageUi(
      Options$Query$FrontPageUi(fetchPolicy: fetch, errorPolicy: errors),
    ),
    map: (Query$FrontPageUi q) => q.configuration.ui,
  );

  /// Replaces the whole UI map with [ui] (`configureUI(input:)`, the web
  /// UI's front-page save) and returns what the server stored.
  Future<Result<Map<String, dynamic>>> writeUi(Map<String, dynamic> ui) =>
      runTypedOperation(
        log: log,
        send: (FetchPolicy fetch, ErrorPolicy errors) =>
            _client.mutate$FrontPageConfigureUi(
              Options$Mutation$FrontPageConfigureUi(
                variables: Variables$Mutation$FrontPageConfigureUi(input: ui),
                fetchPolicy: fetch,
                errorPolicy: errors,
              ),
            ),
        map: (Mutation$FrontPageConfigureUi m) => m.configureUI,
      );
}
