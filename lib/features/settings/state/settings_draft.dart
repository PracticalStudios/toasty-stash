import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_capabilities.dart';
import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/connection/stash_server.dart';
import '../../../data/models/settings/server_settings.dart';
import '../../../data/repos/settings/settings_repository.dart';
import '../catalog/setting_definitions.dart';
import '../catalog/settings_catalog.dart';
import '../domain/field_values.dart';
import 'settings_providers.dart';

/// Looks up a server field by id.
ServerFieldDef serverFieldById(String id) =>
    serverFields.firstWhere((ServerFieldDef d) => d.id == id);

/// Server settings of one section.
Iterable<ServerFieldDef> serverFieldsOf(SettingsSectionId section) =>
    serverFields.where((ServerFieldDef d) => d.section == section);

/// Whether the connected server has setting [def] (D31): a setting added
/// after the server's release (the sprite settings on v0.30.x) is hidden.
/// True while capabilities are unknown and for `ui` settings.
bool serverFieldSupported(ServerFieldDef def, ServerCapabilities? caps) {
  final String? type = switch (def.target) {
    SettingTarget.general => 'ConfigGeneralResult',
    SettingTarget.interface => 'ConfigInterfaceResult',
    SettingTarget.dlna => 'ConfigDLNAResult',
    SettingTarget.scraping => 'ConfigScrapingResult',
    SettingTarget.defaults => 'ConfigDefaultSettingsResult',
    SettingTarget.ui => null,
  };
  if (caps == null || type == null) return true;
  return caps.supportsConfigField(type, def.path.split('.').first);
}

/// What happened to the last save of a section.
sealed class SaveStatus {
  const SaveStatus();
}

final class SaveIdle extends SaveStatus {
  const SaveIdle();
}

final class SaveInProgress extends SaveStatus {
  const SaveInProgress();
}

/// The save (or part of it) failed; edits that were not written are kept.
final class SaveFailed extends SaveStatus {
  const SaveFailed(this.failure);
  final Failure failure;
}

/// Unsaved server-setting edits for the active server (H1).
///
/// Edits live here — not in widget state — so they survive rotation,
/// resize (bottom bar ⇄ rail, one pane ⇄ two panes) and leaving a section.
/// They are dropped only by Discard, a successful save, or a server switch.
class SettingsDraft {
  const SettingsDraft({
    this.serverId,
    this.edits = const <String, Object?>{},
    this.showErrorsFor = const <SettingsSectionId>{},
    this.status = const <SettingsSectionId, SaveStatus>{},
    this.notKept = const <String>{},
    this.undo,
  });

  final String? serverId;

  /// Editor values by field id (only fields that differ from the server).
  final Map<String, Object?> edits;

  /// Sections where a save was attempted, so validation errors show.
  final Set<SettingsSectionId> showErrorsFor;
  final Map<SettingsSectionId, SaveStatus> status;

  /// Fields the server answered with a different value after a save.
  final Set<String> notKept;

  /// Old values of the last successful save, for Undo.
  final UndoRecord? undo;

  SaveStatus statusOf(SettingsSectionId s) => status[s] ?? const SaveIdle();

  bool isDirty(String fieldId) => edits.containsKey(fieldId);

  Iterable<String> dirtyIn(SettingsSectionId section) =>
      edits.keys.where((String id) => serverFieldById(id).section == section);

  SettingsDraft copyWith({
    Map<String, Object?>? edits,
    Set<SettingsSectionId>? showErrorsFor,
    Map<SettingsSectionId, SaveStatus>? status,
    Set<String>? notKept,
    UndoRecord? undo,
    bool clearUndo = false,
  }) => SettingsDraft(
    serverId: serverId,
    edits: edits ?? this.edits,
    showErrorsFor: showErrorsFor ?? this.showErrorsFor,
    status: status ?? this.status,
    notKept: notKept ?? this.notKept,
    undo: clearUndo ? null : (undo ?? this.undo),
  );
}

class UndoRecord {
  const UndoRecord(this.section, this.oldValues);
  final SettingsSectionId section;

  /// Wire values before the save, by field id.
  final Map<String, Object?> oldValues;
}

/// Outcome reported to the screen after Save.
sealed class SaveOutcome {
  const SaveOutcome();
}

final class SaveNothing extends SaveOutcome {
  const SaveNothing();
}

final class SaveInvalid extends SaveOutcome {
  const SaveInvalid(this.count);
  final int count;
}

final class SaveDone extends SaveOutcome {
  const SaveDone(this.saved, {this.notKept = 0});
  final int saved;
  final int notKept;
}

final class SaveError extends SaveOutcome {
  const SaveError(this.failure, {this.saved = 0});
  final Failure failure;
  final int saved;
}

/// Owns [SettingsDraft] and performs saves through `ServerSession.mutate`
/// (blocked offline — O10). Every save is read back: the configuration is
/// reloaded and each written value compared with what was sent.
class SettingsDraftController extends Notifier<SettingsDraft> {
  int _generation = 0;

  /// Fields of this draft whose save or undo is in flight: the raw value
  /// being written and the wire value it replaces. While a field is here,
  /// the shown baseline (the server value) is stale, so the newest edit
  /// always wins and "back to the original" is kept as an edit.
  final Map<String, ({Object? raw, Object? old})> _sending =
      <String, ({Object? raw, Object? old})>{};

  /// Sections whose Undo is writing: a Save that sends nothing must not give
  /// back "idle" over the Undo's in-progress.
  final Set<SettingsSectionId> _undoing = <SettingsSectionId>{};

  /// Open only while an edit made during a settings load waits to be judged.
  ProviderSubscription<AsyncValue<LoadedServerSettings?>>? _judgeWhenLoaded;

  @override
  SettingsDraft build() {
    _generation++;
    _sending.clear();
    _undoing.clear();
    final String? serverId = ref.watch(
      activeServerProvider.select((StashServer? s) => s?.id),
    );
    _judgeWhenLoaded?.close();
    _judgeWhenLoaded = null;
    return SettingsDraft(serverId: serverId);
  }

  /// True while the active server's settings are being (re)loaded, or the
  /// provider holds another server's settings (after a switch whose load
  /// failed): no baseline for an edit, and nothing is saved against it.
  bool get _noBaseline =>
      ref.read(serverSettingsProvider).isLoading || _server == null;

  /// The active server's settings; null when they are not read, or are the
  /// previous server's (kept by Riverpod through a failed load).
  ServerSettings? get _server => settingsOfActive(
    ref.read(serverSettingsProvider).value,
    ref.read(activeServerProvider)?.id,
  )?.settings;

  /// The editor value for [def]: the edit when present, else the server
  /// value.
  Object? rawValue(ServerFieldDef def, ServerSettings server) =>
      state.edits.containsKey(def.id)
      ? state.edits[def.id]
      : FieldValues.rawFromWire(def, def.read(server));

  /// Records an edit; an edit equal to the server value removes itself.
  void edit(String fieldId, Object? raw) {
    if (serverFieldById(fieldId).viewOnly) return;
    // No settings at all (no server open): nothing to edit.
    if (ref.read(serverSettingsProvider).value == null) return;
    final ServerSettings? server = _server;
    final ServerFieldDef def = serverFieldById(fieldId);
    final Map<String, Object?> edits = <String, Object?>{...state.edits};
    // While the active server's settings load (or failed to), the held
    // settings are the previous server's: there is no baseline to judge
    // against. The edit is kept and judged when the right ones arrive.
    final bool noBaseline = _noBaseline;
    if (noBaseline) _judgeAfterLoad();
    if (_sending.containsKey(fieldId) ||
        noBaseline ||
        FieldValues.differs(def, raw, def.read(server!))) {
      edits[fieldId] = raw;
    } else {
      edits.remove(fieldId);
    }
    state = state.copyWith(
      edits: edits,
      notKept: <String>{...state.notKept}..remove(fieldId),
    );
  }

  /// An edit made while the new server's settings load was not judged;
  /// when they arrive, drop the ones that equal the server's values. The
  /// listener lives only until a load succeeds (it must not keep the
  /// provider busy); a failed or empty load keeps it waiting.
  void _judgeAfterLoad() {
    if (_judgeWhenLoaded != null) return;
    _judgeWhenLoaded = ref.listen(serverSettingsProvider, (
      AsyncValue<LoadedServerSettings?>? prev,
      AsyncValue<LoadedServerSettings?> next,
    ) {
      // A failed or empty load judges nothing: keep waiting for the next
      // successful one (the listener closes on the next rebuild).
      if (next.isLoading || next.hasError) return;
      final ServerSettings? fresh = settingsOfActive(
        next.value,
        ref.read(activeServerProvider)?.id,
      )?.settings;
      if (fresh == null) return;
      _judgeWhenLoaded?.close();
      _judgeWhenLoaded = null;
      final Set<String> unjudged = state.edits.keys
          .where((String id) => !_sending.containsKey(id))
          .toSet();
      final Map<String, Object?> kept = _withoutServerEqual(
        state.edits,
        unjudged,
        fresh,
      );
      if (kept.length != state.edits.length) {
        state = state.copyWith(edits: kept);
      }
    });
  }

  void revert(String fieldId) {
    final Map<String, Object?> edits = <String, Object?>{...state.edits}
      ..remove(fieldId);
    _keepInFlightAsEdit(<String>[fieldId], edits);
    state = state.copyWith(
      edits: edits,
      notKept: <String>{...state.notKept}..remove(fieldId),
    );
  }

  void discard(SettingsSectionId section) {
    final Set<String> ids = state.dirtyIn(section).toSet();
    final Map<String, Object?> edits = <String, Object?>{...state.edits}
      ..removeWhere((String k, _) => ids.contains(k));
    _keepInFlightAsEdit(ids, edits);
    state = state.copyWith(
      edits: edits,
      showErrorsFor: <SettingsSectionId>{...state.showErrorsFor}
        ..remove(section),
      status: <SettingsSectionId, SaveStatus>{...state.status}..remove(section),
      notKept: <String>{...state.notKept}..removeAll(ids),
    );
  }

  /// A field that is being written cannot simply lose its edit: the write
  /// lands the older value. "Back to what the server had" is therefore an
  /// edit towards the value the write replaces.
  void _keepInFlightAsEdit(Iterable<String> ids, Map<String, Object?> edits) {
    for (final String id in ids) {
      final ({Object? raw, Object? old})? s = _sending[id];
      if (s != null) {
        edits[id] = FieldValues.rawFromWire(serverFieldById(id), s.old);
      }
    }
  }

  /// Drops edits that equal the freshly read server value.
  Map<String, Object?> _withoutServerEqual(
    Map<String, Object?> edits,
    Iterable<String> ids,
    ServerSettings? fresh,
  ) {
    if (fresh == null) return edits;
    final Map<String, Object?> out = <String, Object?>{...edits};
    for (final String id in ids) {
      if (!out.containsKey(id)) continue;
      final ServerFieldDef def = serverFieldById(id);
      if (!FieldValues.differs(def, out[id], def.read(fresh))) out.remove(id);
    }
    return out;
  }

  /// Validation errors of [section] (single-field and cross-field).
  Map<String, FieldError> errorsOf(
    SettingsSectionId section,
    ServerSettings server,
  ) {
    final Map<String, FieldError> errors = <String, FieldError>{};
    for (final ServerFieldDef def in serverFieldsOf(section)) {
      if (!state.edits.containsKey(def.id)) continue;
      final FieldError? e = FieldValues.validate(def, state.edits[def.id]);
      if (e != null) errors[def.id] = e;
    }
    final Map<String, FieldError> cross = crossValidate((String id) {
      final ServerFieldDef d = serverFieldById(id);
      return state.edits.containsKey(id)
          ? FieldValues.wireFromRaw(d, state.edits[id])
          : d.read(server);
    });
    for (final MapEntry<String, FieldError> e in cross.entries) {
      final ServerFieldDef d = serverFieldById(e.key);
      if (d.section != section) continue;
      // Only raise a cross-field error when one of its fields was edited.
      if (state.dirtyIn(section).isEmpty) continue;
      errors.putIfAbsent(e.key, () => e.value);
    }
    return errors;
  }

  /// [SaveInvalid] (and the errors shown) when [section]'s edits do not
  /// validate, else null.
  SaveOutcome? _invalidOutcome(
    SettingsSectionId section,
    ServerSettings server,
  ) {
    final Map<String, FieldError> errors = errorsOf(section, server);
    if (errors.isEmpty) return null;
    state = state.copyWith(
      showErrorsFor: <SettingsSectionId>{...state.showErrorsFor, section},
    );
    return SaveInvalid(errors.length);
  }

  Future<SaveOutcome> save(SettingsSectionId section) async {
    // The server's settings are those of the previous server while the new
    // server's are loading: nothing is saved against that baseline.
    if (_noBaseline) return const SaveNothing();
    ServerSettings? server = _server;
    if (server == null) return const SaveNothing();
    if (state.statusOf(section) is SaveInProgress) return const SaveNothing();
    if (state.dirtyIn(section).isEmpty) return const SaveNothing();

    final SaveOutcome? invalid = _invalidOutcome(section, server);
    if (invalid != null) return invalid;

    final int generation = _generation;
    final String? serverId = state.serverId;
    bool isCurrent() => _isCurrent(generation, serverId);
    // Claim the section before the first await: a second Save during the
    // session wait sees "in progress" and sends nothing.
    _setStatus(section, const SaveInProgress());
    SaveOutcome? outcome;
    try {
      return outcome = await _saveClaimed(section, isCurrent);
    } finally {
      // Nothing was sent: give the claim back (a stale draft is not ours).
      if ((outcome == null ||
              outcome is SaveNothing ||
              outcome is SaveInvalid) &&
          isCurrent() &&
          !_undoing.contains(section) &&
          state.statusOf(section) is SaveInProgress) {
        _setStatus(section, const SaveIdle());
      }
    }
  }

  Future<SaveOutcome> _saveClaimed(
    SettingsSectionId section,
    bool Function() isCurrent,
  ) async {
    final int generation = _generation;
    ServerSettings? server;
    final ServerSession? session = await ref.read(serverSessionProvider.future);
    if (!isCurrent() || session == null) return const SaveNothing();

    // The user may have edited, reverted or discarded while the session was
    // awaited: what is sent is decided now, from the edits that exist now.
    if (_noBaseline) return const SaveNothing();
    server = _server;
    if (server == null) return const SaveNothing();
    final List<String> dirty = state.dirtyIn(section).toList();
    if (dirty.isEmpty) return const SaveNothing();
    final SaveOutcome? invalidNow = _invalidOutcome(section, server);
    if (invalidNow != null) return invalidNow;

    // Group the edits by mutation, in a stable order.
    final Map<SettingTarget, Map<String, Object?>> byTarget =
        <SettingTarget, Map<String, Object?>>{};
    final Map<SettingTarget, List<String>> idsByTarget =
        <SettingTarget, List<String>>{};
    final Map<String, Object?> sent = <String, Object?>{};
    final Map<String, Object?> old = <String, Object?>{};
    final Map<String, Object?> rawSent = <String, Object?>{};
    for (final String id in dirty) {
      final ServerFieldDef def = serverFieldById(id);
      if (def.viewOnly || !state.edits.containsKey(id)) continue;
      final Object? wire = FieldValues.wireFromRaw(def, state.edits[id]);
      sent[id] = wire;
      rawSent[id] = state.edits[id];
      old[id] = server.valueAt(def.target, def.path);
      (byTarget[def.target] ??= <String, Object?>{})[def.path] = wire;
      (idsByTarget[def.target] ??= <String>[]).add(id);
    }

    for (final String id in rawSent.keys) {
      _sending[id] = (raw: rawSent[id], old: old[id]);
    }
    try {
      return await _saveSent(
        section,
        session,
        isCurrent,
        byTarget,
        idsByTarget,
        sent,
        old,
        rawSent,
      );
    } finally {
      // An older generation never touches the new draft's map.
      if (_generation == generation) rawSent.keys.forEach(_sending.remove);
    }
  }

  Future<SaveOutcome> _saveSent(
    SettingsSectionId section,
    ServerSession session,
    bool Function() isCurrent,
    Map<SettingTarget, Map<String, Object?>> byTarget,
    Map<SettingTarget, List<String>> idsByTarget,
    Map<String, Object?> sent,
    Map<String, Object?> old,
    Map<String, Object?> rawSent,
  ) async {
    _setStatus(section, const SaveInProgress());
    final List<String> written = await _write(
      session,
      byTarget,
      idsByTarget,
      isCurrent: isCurrent,
      onFailure: (Failure f) => _setStatus(section, SaveFailed(f)),
    );
    if (!isCurrent()) return const SaveNothing();
    final SaveStatus afterWrite = state.statusOf(section);

    await ref.read(serverSettingsProvider.notifier).reload();
    if (!isCurrent()) return const SaveNothing();
    final ServerSettings? fresh = _server;

    final Set<String> notKept = <String>{};
    // Fields stay editable while saving: a field edited again meanwhile keeps
    // its newer edit, and is neither cleared, marked nor undoable.
    final Set<String> changedMeanwhile = <String>{
      for (final String id in written)
        if (!state.edits.containsKey(id) ||
            !settingValuesEqual(rawSent[id], state.edits[id]))
          id,
    };
    for (final String id in written) {
      if (changedMeanwhile.contains(id)) continue;
      final ServerFieldDef def = serverFieldById(id);
      if (fresh != null &&
          FieldValues.differs(
            def,
            FieldValues.rawFromWire(def, sent[id]),
            def.read(fresh),
          )) {
        notKept.add(id);
      }
    }
    final Set<String> cleared = written
        .toSet()
        .difference(notKept)
        .difference(changedMeanwhile);
    state = state.copyWith(
      edits: _withoutServerEqual(
        <String, Object?>{...state.edits}
          ..removeWhere((String k, _) => cleared.contains(k)),
        changedMeanwhile,
        fresh,
      ),
      notKept: <String>{...state.notKept, ...notKept},
      showErrorsFor: afterWrite is SaveFailed
          ? state.showErrorsFor
          : (<SettingsSectionId>{...state.showErrorsFor}..remove(section)),
      undo: cleared.isEmpty
          ? null
          : UndoRecord(section, <String, Object?>{
              for (final String id in cleared) id: old[id],
            }),
      clearUndo: cleared.isEmpty,
    );
    if (afterWrite is SaveFailed) {
      return SaveError(afterWrite.failure, saved: cleared.length);
    }
    _setStatus(section, const SaveIdle());
    return SaveDone(cleared.length, notKept: notKept.length);
  }

  /// Writes back the values from before the last save.
  Future<Result<void>> undoLastSave() async {
    final UndoRecord? record = state.undo;
    if (record == null) return const Ok<void>(null);
    final int generation = _generation;
    final String? serverId = state.serverId;
    bool isCurrent() => _isCurrent(generation, serverId);
    final ServerSession? session = await ref.read(serverSessionProvider.future);
    if (!isCurrent() || session == null) {
      return const Err(CancelledFailure());
    }
    final Map<SettingTarget, Map<String, Object?>> byTarget =
        <SettingTarget, Map<String, Object?>>{};
    final Map<SettingTarget, List<String>> idsByTarget =
        <SettingTarget, List<String>>{};
    for (final MapEntry<String, Object?> e in record.oldValues.entries) {
      final ServerFieldDef def = serverFieldById(e.key);
      (byTarget[def.target] ??= <String, Object?>{})[def.path] = e.value;
      (idsByTarget[def.target] ??= <String>[]).add(e.key);
    }
    Failure? failure;
    final ServerSettings? before = _server;
    for (final MapEntry<String, Object?> e in record.oldValues.entries) {
      final ServerFieldDef def = serverFieldById(e.key);
      _sending[e.key] = (
        raw: FieldValues.rawFromWire(def, e.value),
        old: before?.valueAt(def.target, def.path),
      );
    }
    _undoing.add(record.section);
    try {
      _setStatus(record.section, const SaveInProgress());
      await _write(
        session,
        byTarget,
        idsByTarget,
        isCurrent: isCurrent,
        onFailure: (Failure f) => failure = f,
      );
      if (!isCurrent()) return const Err(CancelledFailure());
      _setStatus(
        record.section,
        failure == null ? const SaveIdle() : SaveFailed(failure!),
      );
      state = state.copyWith(clearUndo: true);
      await ref.read(serverSettingsProvider.notifier).reload();
      if (!isCurrent()) return const Err(CancelledFailure());
      // A value typed meanwhile that equals what the undo restored needs no
      // save any more.
      state = state.copyWith(
        edits: _withoutServerEqual(state.edits, record.oldValues.keys, _server),
      );
      return failure == null ? const Ok<void>(null) : Err<void>(failure!);
    } finally {
      if (_generation == generation) {
        _undoing.remove(record.section);
        record.oldValues.keys.forEach(_sending.remove);
      }
    }
  }

  /// Runs one mutation per target; stops at the first failure. Returns the
  /// ids that were written.
  Future<List<String>> _write(
    ServerSession session,
    Map<SettingTarget, Map<String, Object?>> byTarget,
    Map<SettingTarget, List<String>> idsByTarget, {
    required bool Function() isCurrent,
    required void Function(Failure failure) onFailure,
  }) async {
    final SettingsRepository repo = ref.read(settingsRepositoryFactoryProvider)(
      session,
    );
    final List<String> written = <String>[];
    for (final SettingTarget target in SettingTarget.values) {
      final Map<String, Object?>? fields = byTarget[target];
      if (fields == null) continue;
      final Result<void> r = await session.mutate<void>(
        () => repo.apply(target, fields),
      );
      if (!isCurrent()) return written;
      if (r case Err<void>(:final failure)) {
        onFailure(failure);
        break;
      }
      written.addAll(idsByTarget[target]!);
    }
    return written;
  }

  // A rebuild starts a new draft, even when switching away and back.
  bool _isCurrent(int generation, String? serverId) =>
      ref.mounted &&
      ref.read(activeServerProvider)?.id == serverId &&
      _generation == generation;

  void _setStatus(SettingsSectionId section, SaveStatus status) {
    if (!ref.mounted) return;
    state = state.copyWith(
      status: <SettingsSectionId, SaveStatus>{...state.status, section: status},
    );
  }
}

final NotifierProvider<SettingsDraftController, SettingsDraft>
settingsDraftProvider =
    NotifierProvider<SettingsDraftController, SettingsDraft>(
      SettingsDraftController.new,
    );
