import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_capabilities.dart';
import '../../../app/session/session_providers.dart';
import '../../../data/graphql/schema_probe.dart';
import '../domain/filter_entity.dart';

/// Which sort keys and filter criteria the connected server accepts (D31).
/// Sort keys: the per-release table in [ServerCapabilities] plus keys the
/// server refused this session ("invalid sort", recorded by the schema
/// compat link). Criteria: the server's filter input types. Everything is
/// accepted while capabilities are unknown.
class ServerBrowseSupport {
  const ServerBrowseSupport(this._caps, this._probe);

  final ServerCapabilities? _caps;
  final SchemaProbe? _probe;

  bool acceptsSort(FilterEntity entity, String key) =>
      (_caps?.supportsSort(entity.name, key) ?? true) &&
      !(_probe?.isSortRefused(entity.name, key) ?? false);

  /// The sort the server actually uses when a list asks for [key]: [key]
  /// itself, or after an "invalid sort" fallback the key sent in its place
  /// (null: no sort, the server's own order).
  String? sortInEffect(FilterEntity entity, String key) {
    final String base = key.startsWith('random_') ? 'random' : key;
    final SchemaProbe? probe = _probe;
    if (probe == null || !probe.isSortRefused(entity.name, base)) return key;
    return probe.sortUsedInstead(entity.name, base);
  }

  bool acceptsCriterion(FilterEntity entity, String id) =>
      _caps?.supportsFilterKey(entity.graphqlInputType, id) ?? true;
}

final Provider<ServerBrowseSupport> serverBrowseSupportProvider =
    Provider<ServerBrowseSupport>(
      (Ref ref) => ServerBrowseSupport(
        ref.watch(capabilitiesProvider).value?.valueOrNull,
        ref.watch(serverSessionProvider).value?.schemaProbe,
      ),
    );
