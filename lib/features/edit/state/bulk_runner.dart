/// Running bulk writes (C11 / C12): the ids are sent in chunks so a
/// refusal costs one chunk, not the whole selection, and the outcome
/// lists what failed and why (SECURITY-PRIVACY §6: per-item outcome,
/// result checked against the server's answer, never optimistic).
///
/// Cost: ⌈N / [bulkChunkSize]⌉ requests in sequence for N ids; memory
/// O(N) ids. A bulk edit of at most [bulkUndoLimit] items can be undone:
/// the edited fields of those items are read first (one request) and put
/// back item by item ([bulkUndoParallel] at a time).
library;

import 'dart:async';
import 'dart:math' as math;

import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../data/content_edit_source.dart';
import '../data/edit_source.dart' show ItemUsageReader;
import '../domain/bulk_fields.dart' show bulkCustomFieldsAfter;
import '../domain/edit_fields.dart';
import '../domain/edit_forms.dart';
import 'edit_events.dart';

/// Ids per bulk request.
const int bulkChunkSize = 100;

/// Largest bulk edit that gets an undo.
const int bulkUndoLimit = 100;

/// Undo writes in flight at once.
const int bulkUndoParallel = 4;

/// Ids that failed together, and why.
class BulkFailure {
  const BulkFailure(this.ids, this.failure);

  final List<String> ids;
  final Failure failure;
}

/// Why an item the server left out of its answer failed (deleted
/// meanwhile, or not changed).
const Failure bulkItemMissing = GraphQLValidationFailure('Item not found');

/// What a bulk write did.
class BulkOutcome {
  const BulkOutcome({
    required this.requested,
    this.done = const <String>[],
    this.failures = const <BulkFailure>[],
  });

  final int requested;

  /// Ids the server confirmed.
  final List<String> done;
  final List<BulkFailure> failures;

  int get failedCount =>
      failures.fold<int>(0, (int n, BulkFailure f) => n + f.ids.length);

  bool get allDone => failures.isEmpty && done.length == requested;

  /// Every failed id (for "retry failed").
  List<String> get failedIds => <String>[
    for (final BulkFailure f in failures) ...f.ids,
  ];

  /// The first connectivity failure, when the write stopped offline.
  bool get stoppedOffline =>
      failures.any((BulkFailure f) => isConnectivityFailure(f.failure));
}

/// Sends [ids] in chunks of [chunk] through [write]; a connectivity
/// failure stops the rest (they are reported with it). [confirmed] reads
/// the ids a chunk's answer confirms.
Future<BulkOutcome> _chunked<T>(
  List<String> ids,
  int chunk,
  Future<Result<T>> Function(List<String> part) write,
  List<String> Function(List<String> part, T answer) confirmed,
) async {
  final List<String> done = <String>[];
  final List<BulkFailure> failures = <BulkFailure>[];
  for (int at = 0; at < ids.length; at += chunk) {
    final List<String> part = ids.sublist(at, math.min(ids.length, at + chunk));
    final Result<T> r = await write(part);
    switch (r) {
      case Ok<T>(:final T value):
        final List<String> ok = confirmed(part, value);
        done.addAll(ok);
        final Set<String> okSet = ok.toSet();
        final List<String> missing = <String>[
          for (final String id in part)
            if (!okSet.contains(id)) id,
        ];
        if (missing.isNotEmpty) {
          failures.add(BulkFailure(missing, bulkItemMissing));
        }
      case Err<T>(:final Failure failure):
        if (isConnectivityFailure(failure)) {
          failures.add(BulkFailure(ids.sublist(at), failure));
          return BulkOutcome(
            requested: ids.length,
            done: done,
            failures: failures,
          );
        }
        failures.add(BulkFailure(part, failure));
    }
  }
  return BulkOutcome(requested: ids.length, done: done, failures: failures);
}

/// Bulk update of [ids] with [input] (bulk input without `ids`).
Future<BulkOutcome> runBulkUpdate(
  ContentEditSource source,
  EditEntity kind,
  List<String> ids,
  Map<String, Object?> input, {
  int chunk = bulkChunkSize,
}) => _chunked<List<String>>(
  ids,
  chunk,
  (List<String> part) => source.bulkUpdate(kind, part, input),
  (List<String> part, List<String> answer) {
    final Set<String> back = answer.toSet();
    return <String>[
      for (final String id in part)
        if (back.contains(id)) id,
    ];
  },
);

/// Bulk delete of [ids].
Future<BulkOutcome> runBulkDelete(
  ContentEditSource source,
  EditEntity kind,
  List<String> ids,
  DeleteOptions options, {
  int chunk = bulkChunkSize,
}) => _chunked<bool>(
  ids,
  chunk,
  (List<String> part) => source.bulkDelete(kind, part, options),
  (List<String> part, bool _) => part,
);

/// Puts the fields a bulk edit changed back on each item, from what the
/// items held before it.
class BulkUndo {
  BulkUndo({
    required this.source,
    required this.kind,
    required Map<String, Map<String, Object?>> inputs,
    this.created = const <PickerCreation>[],
    this.events,
  }) : inputs = Map<String, Map<String, Object?>>.unmodifiable(inputs);

  final ContentEditSource source;
  final EditEntity kind;

  /// Item id → single-item update input.
  final Map<String, Map<String, Object?>> inputs;

  /// Items this bulk edit created from a picker and added (D101 5 B); the
  /// undo deletes them once the fields it changed are back. Only items
  /// this same write added are in here, and only ones anything else still
  /// uses are kept (one usage read per item).
  final List<PickerCreation> created;

  /// Reports the created items' deletes so open pages reload.
  final EditEvents? events;

  /// From [before] (the items as read before the edit), for the items in
  /// [done] and the single-item fields [keys]. [input] is the bulk input
  /// that was sent: custom fields are put back name by name from what it
  /// changed. [records] are the picker creations to check against it.
  /// Null when nothing to do.
  static BulkUndo? of({
    required ContentEditSource source,
    required EditEntity kind,
    required List<EditSnapshot> before,
    required Iterable<String> keys,
    required Iterable<String> done,
    Map<String, Object?> input = const <String, Object?>{},
    List<PickerCreation> records = const <PickerCreation>[],
    String serverId = '',
    Object? form,
    EditEvents? events,
  }) {
    final Set<String> ok = done.toSet();
    final List<String> wanted = keys.toList();
    if (wanted.isEmpty) return null;
    final List<EditFieldSpec> fields = editFieldsFor(kind);
    final Map<String, Map<String, Object?>> inputs =
        <String, Map<String, Object?>>{
          for (final EditSnapshot s in before)
            if (ok.contains(s.id))
              s.id: restoreInput(
                fields,
                bulkCustomFieldsAfter(s.values, input),
                s.values,
                wanted,
              ),
        }..removeWhere((String _, Map<String, Object?> i) => i.isEmpty);
    if (inputs.isEmpty) return null;
    return BulkUndo(
      source: source,
      kind: kind,
      inputs: inputs,
      created: createdIn(records, input, serverId: serverId, form: form),
      events: events,
    );
  }

  /// The picker creations [input] added as a link on [serverId]'s form
  /// [form] (add or set mode only). A link field is `{ids, mode}` (lists),
  /// `{groups, mode}` (a group's containing / sub groups), or the id
  /// itself (studio).
  static List<PickerCreation> createdIn(
    List<PickerCreation> records,
    Map<String, Object?> input, {
    String serverId = '',
    Object? form,
  }) {
    final List<PickerCreation> out = <PickerCreation>[];
    for (final PickerCreation c in records) {
      if (!pickerCreationOf(c, serverId, form)) continue;
      for (final String key in _pickerKeys[c.kind] ?? const <String>[]) {
        if (_adds(input[key], c.pick.id)) {
          out.add(c);
          break;
        }
      }
    }
    return out;
  }

  /// Whether a bulk input value adds the item [id].
  static bool _adds(Object? field, String id) {
    if (field is Map) {
      final Object? mode = field['mode'];
      if (mode != 'ADD' && mode != 'SET') return false;
      final Object? ids = field['ids'];
      if (ids is List) return ids.any((Object? x) => '$x' == id);
      final Object? groups = field['groups'];
      return groups is List &&
          groups.any((Object? g) => g is Map && '${g['group_id']}' == id);
    }
    return field != null && '$field' == id;
  }

  /// Restores every item, [bulkUndoParallel] at a time, then deletes the
  /// created items (each in its own kind). [onKept] hears the name of each
  /// created item kept because something else still uses it.
  Future<BulkOutcome> run({void Function(String name)? onKept}) async {
    final List<MapEntry<String, Map<String, Object?>>> todo = inputs.entries
        .toList();
    final List<String> done = <String>[];
    final List<BulkFailure> failures = <BulkFailure>[];
    int next = 0;
    Future<void> worker() async {
      while (next < todo.length) {
        final MapEntry<String, Map<String, Object?>> e = todo[next++];
        final Result<EditSnapshot> r = await source.update(
          kind,
          e.key,
          e.value,
        );
        switch (r) {
          case Ok<EditSnapshot>():
            done.add(e.key);
          case Err<EditSnapshot>(:final Failure failure):
            failures.add(BulkFailure(<String>[e.key], failure));
        }
      }
    }

    await Future.wait(<Future<void>>[
      for (int i = 0; i < math.min(bulkUndoParallel, todo.length); i++)
        worker(),
    ]);
    for (final PickerCreation c in created) {
      if (!await _unused(c)) {
        onKept?.call(c.pick.name);
        continue;
      }
      final Result<bool> d = await source.bulkDelete(
        c.kind,
        <String>[c.pick.id],
        const DeleteOptions(),
      );
      if (d.isOk) events?.report(EditEventType.deleted, c.kind, c.pick.id);
    }
    return BulkOutcome(requested: todo.length, done: done, failures: failures);
  }

  /// Whether [c]'s item is verifiably unused: a source without a usage
  /// read, a failed read, or any remaining link means keep.
  Future<bool> _unused(PickerCreation c) async {
    final Object s = source;
    if (s is! ItemUsageReader) return false;
    final Result<int> u = await s.itemUsage(c.kind, c.pick.id);
    return u.valueOrNull == 0;
  }
}

/// The bulk input fields that link each creatable kind: a group also
/// through a group's containing / sub-group lists.
const Map<EditEntity, List<String>> _pickerKeys = <EditEntity, List<String>>{
  EditEntity.performer: <String>['performer_ids'],
  EditEntity.studio: <String>['studio_id', 'parent_id'],
  EditEntity.tag: <String>['tag_ids', 'parent_ids', 'child_ids'],
  EditEntity.group: <String>['group_ids', 'containing_groups', 'sub_groups'],
  EditEntity.gallery: <String>['gallery_ids'],
};
