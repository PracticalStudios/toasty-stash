import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_capabilities.dart';
import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/graphql/schema_snapshot.dart';
import '../../../data/repos/entities/entity_repositories.dart';

export '../../../data/repos/entities/entity_repositories.dart'
    show EditEntity, EditSnapshot, MergeRequest, mergeSupportedKind;

/// Merge reads and writes for one server (P3.4): the items' edit fields
/// for the preview and the merge itself. The real implementation is
/// [SessionMergeSource]; tests pass fakes.
abstract class MergeSource {
  /// Edit fields of [ids] (bounded by the caller); gone items are left
  /// out.
  Future<Result<List<EditSnapshot>>> load(EditEntity kind, List<String> ids);

  /// Runs the merge; the destination's id. Blocked while offline.
  Future<Result<String>> merge(MergeRequest request);
}

/// [MergeSource] over the active [ServerSession]: reads through
/// `session.run`, the merge through `session.mutate`; a merge drops the
/// memoized list counts.
class SessionMergeSource implements MergeSource {
  SessionMergeSource(this.session);

  final ServerSession session;

  /// Gone ids are left out (at most [mergeMaxItems] requests when the
  /// server refuses a list with a gone id, see `loadExisting`).
  @override
  Future<Result<List<EditSnapshot>>> load(EditEntity kind, List<String> ids) =>
      session.run(() => session.entities.merges.loadExisting(kind, ids));

  @override
  Future<Result<String>> merge(MergeRequest request) async {
    final Result<String> r = await session.mutate(
      () => session.entities.merges.merge(request),
    );
    // Also after a failure: an answer lost on the way back may still mean
    // the server merged.
    session.entities.invalidateCounts();
    return r;
  }
}

/// The active session's [MergeSource]; null while no server is open.
final Provider<MergeSource?> mergeSourceProvider = Provider<MergeSource?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  return session == null ? null : SessionMergeSource(session);
});

/// Most items one merge takes (the preview reads them all at once).
const int mergeMaxItems = 50;

/// Whether the server can merge [kind] (D31: `performerMerge` is
/// v0.31.0+). True for a supported kind while capabilities are unknown.
bool mergeAvailable(ServerCapabilities? caps, EditEntity kind) {
  if (!mergeSupportedKind(kind)) return false;
  if (caps == null) return true;
  if (kind == EditEntity.performer && !caps.performerMerge) return false;
  final SchemaSnapshot? s = caps.schema;
  final String? field = mergeMutationOf(kind);
  return s == null || field == null || s.hasRootField(s.mutationType, field);
}

/// Whether the server's merge of [kind] takes `values` (v0.31.0+ for
/// tags), i.e. whether the preview can offer a source's values.
bool mergeValuesAvailable(ServerCapabilities? caps, EditEntity kind) {
  final String? input = mergeInputTypeOf(kind);
  if (input == null) return false;
  final Set<String>? keys = caps?.inputKeys(input);
  return keys == null || keys.contains('values');
}

/// Whether [kind] can be merged on the active server.
final mergeAvailableProvider = Provider.family<bool, EditEntity>(
  (Ref ref, EditEntity kind) =>
      mergeAvailable(ref.watch(capabilitiesProvider).value?.valueOrNull, kind),
);
