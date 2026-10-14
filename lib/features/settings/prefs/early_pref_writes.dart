/// D132 follow-up 1: preference writes made before the first load of the
/// stored preferences has finished.
///
/// The load must not replace them. [takeInto] lays them over the loaded
/// values. [takeStored] gives the ones that were persisted, so the controller
/// can store them on disk again after the load's own migrations (a migration
/// may have rewritten the same key). That replay never changes memory, and a
/// persisted write made after [takeStored] supersedes the replay of its key.
class EarlyPrefWrites {
  final Map<String, Object> _values = <String, Object>{};
  final Map<String, Object> _stored = <String, Object>{};
  final Set<String> _superseded = <String>{};

  /// Records a write made before the load ended. [persist] is false for a
  /// write that only changes memory (a slider drag).
  void record(String id, Object value, {required bool persist}) {
    _values[id] = value;
    if (persist) _stored[id] = value;
  }

  /// Notes a persisted write to [id] made after [takeStored]. The replay of
  /// [id] is then skipped, because that write stores its own value.
  void supersede(String id) => _superseded.add(id);

  /// True when a persisted write to [id] was made after [takeStored].
  bool isSuperseded(String id) => _superseded.contains(id);

  /// Lays the early writes over [loaded] (changed in place, and returned)
  /// and forgets them.
  Map<String, Object> takeInto(Map<String, Object> loaded) {
    loaded.addAll(_values);
    _values.clear();
    return loaded;
  }

  /// The early writes that were persisted, in the order they were made.
  /// Forgets them, and starts counting [supersede] calls afresh.
  List<MapEntry<String, Object>> takeStored() {
    final List<MapEntry<String, Object>> stored = _stored.entries.toList();
    _stored.clear();
    _superseded.clear();
    return stored;
  }
}
