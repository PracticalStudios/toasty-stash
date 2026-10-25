import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A saved filter renamed or deleted on the server from some screen. Every
/// screen that shows a saved filter as active (Browse lists, the Feed's
/// picks) listens, so its label follows instead of going stale.
@immutable
class SavedFilterChange {
  const SavedFilterChange({
    required this.seq,
    required this.serverId,
    required this.id,
    required this.name,
  });

  final int seq;

  /// The server the write was made on, read before it started. A listener
  /// on another server ignores the event: ids are small integers there too.
  final String? serverId;
  final String id;

  /// The new name; null when the filter was deleted.
  final String? name;
}

class SavedFilterChanges extends Notifier<SavedFilterChange?> {
  @override
  SavedFilterChange? build() => null;

  void renamed(String? serverId, String id, String name) =>
      state = SavedFilterChange(
        seq: (state?.seq ?? 0) + 1,
        serverId: serverId,
        id: id,
        name: name,
      );

  void deleted(String? serverId, String id) => state = SavedFilterChange(
    seq: (state?.seq ?? 0) + 1,
    serverId: serverId,
    id: id,
    name: null,
  );
}

final NotifierProvider<SavedFilterChanges, SavedFilterChange?>
savedFilterChangesProvider =
    NotifierProvider<SavedFilterChanges, SavedFilterChange?>(
      SavedFilterChanges.new,
    );
