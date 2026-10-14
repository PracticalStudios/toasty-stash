import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_capabilities.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../common/detail/detail_loading.dart'
    show detailSessionOpeningProvider;
import '../data/edit_source.dart';
import '../data/recent_tags.dart';
import '../domain/edit_fields.dart';
import '../domain/edit_forms.dart';
import '../domain/edit_validation.dart';
import '../domain/scrape_mapping.dart';
import 'edit_events.dart';

/// Which editor: an existing item ([id] set) or a new one.
class EditTarget {
  const EditTarget.edit(this.kind, String this.id)
    : sceneId = null,
      startSeconds = null,
      name = null;

  /// A new [kind]; a marker needs its [sceneId] and starts at
  /// [startSeconds]; [name] prefills the name / title.
  const EditTarget.create(
    this.kind, {
    this.sceneId,
    this.startSeconds,
    this.name,
  }) : id = null;

  final EditEntity kind;
  final String? id;
  final String? sceneId;
  final double? startSeconds;
  final String? name;

  bool get creating => id == null;

  /// Key of this editor's stored draft.
  String get draftKey => creating
      ? 'new.${kind.name}${sceneId == null ? '' : '.$sceneId'}'
      : '${kind.name}.$id';

  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.name,
    'id': ?id,
    'sceneId': ?sceneId,
    'start': ?startSeconds,
    'name': ?name,
  };

  static EditTarget? fromJson(Object? j) {
    if (j is! Map) return null;
    final EditEntity? kind = EditEntity.values
        .where((EditEntity k) => k.name == j['kind'])
        .firstOrNull;
    if (kind == null) return null;
    final Object? id = j['id'];
    if (id is String) return EditTarget.edit(kind, id);
    final Object? start = j['start'];
    return EditTarget.create(
      kind,
      sceneId: j['sceneId'] as String?,
      startSeconds: start is num ? start.toDouble() : null,
      name: j['name'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is EditTarget &&
      other.kind == kind &&
      other.id == id &&
      other.sceneId == sceneId &&
      other.startSeconds == startSeconds &&
      other.name == name;

  @override
  int get hashCode => Object.hash(kind, id, sceneId, startSeconds, name);
}

/// Where an editor is.
enum EditorPhase { loading, ready, notFound, error, noServer }

/// Editor screen state.
class EditorState {
  const EditorState({
    this.phase = EditorPhase.loading,
    this.failure,
    this.fields = const <EditFieldSpec>[],
    this.base = const <String, Object?>{},
    this.draft = const <String, Object?>{},
    this.name,
    this.sceneTitle,
    this.sceneDurationSeconds,
    this.partialDates = true,
    this.issues = const <EditIssue>[],
    this.showIssues = false,
    this.saving = false,
    this.restored = false,
    this.serverChanged = false,
    this.filePaths = const <String>[],
  });

  final EditorPhase phase;
  final Failure? failure;
  final List<EditFieldSpec> fields;

  /// What the editor started from (stored form); empty when creating.
  final Map<String, Object?> base;

  /// The user's values (draft form).
  final Map<String, Object?> draft;

  /// The item's display name (editing).
  final String? name;

  /// A marker's scene title and length.
  final String? sceneTitle;
  final double? sceneDurationSeconds;

  /// The server accepts year / year-month dates.
  final bool partialDates;

  /// Broken rules of the current draft.
  final List<EditIssue> issues;

  /// Rules are shown once a save was tried (then kept up to date).
  final bool showIssues;
  final bool saving;

  /// The draft came back from storage (earlier session or restart).
  final bool restored;

  /// The server's values changed since the stored draft was started.
  final bool serverChanged;

  /// Files on disk (delete confirmation).
  final List<String> filePaths;

  EditorState copyWith({
    EditorPhase? phase,
    Map<String, Object?>? base,
    Map<String, Object?>? draft,
    String? name,
    List<EditIssue>? issues,
    bool? showIssues,
    bool? saving,
    bool? restored,
    bool? serverChanged,
    List<String>? filePaths,
  }) => EditorState(
    phase: phase ?? this.phase,
    failure: failure,
    fields: fields,
    base: base ?? this.base,
    draft: draft ?? this.draft,
    name: name ?? this.name,
    sceneTitle: sceneTitle,
    sceneDurationSeconds: sceneDurationSeconds,
    partialDates: partialDates,
    issues: issues ?? this.issues,
    showIssues: showIssues ?? this.showIssues,
    saving: saving ?? this.saving,
    restored: restored ?? this.restored,
    serverChanged: serverChanged ?? this.serverChanged,
    filePaths: filePaths ?? this.filePaths,
  );

  /// Scraped images waiting for the next save (`{slot: url}`, P3.4).
  Map<String, String> get pendingImages => pendingImagesOf(draft);

  /// Issues of field [key].
  List<EditIssue> issuesOf(String key) => showIssues
      ? <EditIssue>[
          for (final EditIssue i in issues)
            if (i.key == key) i,
        ]
      : const <EditIssue>[];
}

/// Outcome of a save, for the screen's toast.
sealed class EditSaveOutcome {
  const EditSaveOutcome();
}

/// Nothing to save: the draft equals what the server holds.
final class EditUnchanged extends EditSaveOutcome {
  const EditUnchanged();
}

/// Broken rules; nothing was sent.
final class EditInvalid extends EditSaveOutcome {
  const EditInvalid(this.issues);
  final List<EditIssue> issues;
}

/// The server refused or could not be reached; the draft is kept.
final class EditFailed extends EditSaveOutcome {
  const EditFailed(this.failure);
  final Failure failure;
}

/// Saved; [undo] puts the changed fields back (null when creating).
final class EditSaved extends EditSaveOutcome {
  const EditSaved(this.snapshot, {this.undo, required this.created});
  final EditSnapshot snapshot;
  final EditUndo? undo;
  final bool created;
}

/// An update that restores what a save changed; runnable after the editor
/// is gone.
class EditUndo {
  const EditUndo({
    required this.source,
    required this.events,
    required this.kind,
    required this.id,
    required this.input,
    this.created = const <PickerCreation>[],
  });

  final EditSource source;
  final EditEvents events;
  final EditEntity kind;
  final String id;
  final Map<String, Object?> input;

  /// The items this save created from a picker and linked (D101 5 B): the
  /// undo deletes them once the fields it changed are back — that restore
  /// removed the links they got here. An item anything else still uses is
  /// kept (one usage read per item); a source that cannot read usage
  /// keeps them all.
  final List<PickerCreation> created;

  /// Puts the fields back, then deletes the created items nothing else
  /// uses. [onKept] hears the name of each created item that was kept
  /// because it is still in use.
  Future<Result<EditSnapshot>> run({void Function(String name)? onKept}) async {
    final Result<EditSnapshot> r = await source.update(kind, id, input);
    if (!r.isOk) return r;
    events.report(EditEventType.updated, kind, id);
    for (final PickerCreation c in created) {
      if (!await _unused(c)) {
        onKept?.call(c.pick.name);
        continue;
      }
      final Result<bool> d = await source.delete(
        c.kind,
        c.pick.id,
        const DeleteOptions(),
      );
      if (d.isOk) events.report(EditEventType.deleted, c.kind, c.pick.id);
    }
    return r;
  }

  /// Whether [c]'s item is verifiably unused: a source without a usage
  /// read, a failed read, or any remaining link means keep (never delete
  /// what the check cannot clear).
  Future<bool> _unused(PickerCreation c) async {
    final Object s = source;
    if (s is! ItemUsageReader) return false;
    final Result<int> u = await s.itemUsage(c.kind, c.pick.id);
    return u.valueOrNull == 0;
  }
}

/// Longest wait for the server's capabilities when an editor opens (a
/// capabilities read that has not answered by then is not waited for; the
/// editor opens with every field).
const Duration editorCapabilitiesWait = Duration(seconds: 5);

/// Loads one item into a draft, keeps the draft stored while it changes,
/// checks it and saves it (P3.2 / P3.3 / P3.5).
///
/// Memory O(F·R) for F fields of at most R rows; each keystroke is O(F·R)
/// to re-check (only once a save was tried) and one stored write at most
/// every [storeDelay].
class EditorController extends Notifier<EditorState> {
  EditorController(this.target);

  final EditTarget target;

  /// Quiet time before a changed draft is written to storage.
  static const Duration storeDelay = Duration(milliseconds: 300);

  EditSource? _source;
  late EditDraftStore _store;
  Timer? _storeTimer;

  /// This editor's picker-creation form: records pickers make while it is
  /// open belong to it, and its close or discard drops them (D101 5 B).
  Object? _form;
  PickerCreations? _creations;

  /// The draft waiting for [_storeTimer] (null: nothing to write).
  StoredDraft? _pending;

  /// Saved or discarded: the stored draft must not come back.
  bool _closed = false;
  bool _started = false;
  int _epoch = 0;

  @override
  EditorState build() {
    _source = ref.watch(editSourceProvider);
    _store = ref.watch(editDraftStoreProvider);
    final bool opening = ref.watch(detailSessionOpeningProvider);
    _started = false;
    _closed = false;
    _epoch++;
    final EditSource? source = _source;
    final EditDraftStore store = _store;
    _creations ??= ref.read(pickerCreationsProvider.notifier);
    _form ??= _creations!.beginForm();
    ref.onDispose(() {
      // Rotation never gets here (the screen keeps the controller); a
      // closed screen or a server switch writes the last draft now.
      final Object? form = _form;
      _form = null;
      if (form != null) _creations?.endForm(form);
      _storeTimer?.cancel();
      final StoredDraft? d = _pending;
      _pending = null;
      if (d != null && source != null && !_closed) {
        unawaited(store.write(source.serverId, target.draftKey, d));
      }
    });
    if (_source == null) {
      return EditorState(
        phase: opening ? EditorPhase.loading : EditorPhase.noServer,
      );
    }
    return const EditorState();
  }

  ServerCapabilities? get _caps =>
      ref.read(capabilitiesProvider).value?.valueOrNull;

  /// The server's capabilities for the editor to open with. While they
  /// are still being read (a session that just opened), waits for them at
  /// most [editorCapabilitiesWait], so the field list is right from the
  /// first frame instead of changing (fields appearing or disappearing)
  /// when they arrive. Without them every field is offered.
  Future<ServerCapabilities?> _settledCaps() async {
    final AsyncValue<Result<ServerCapabilities>?> now = ref.read(
      capabilitiesProvider,
    );
    if (!now.isLoading || now.hasValue) return now.value?.valueOrNull;
    try {
      final Result<ServerCapabilities>? r = await ref
          .read(capabilitiesProvider.future)
          .timeout(editorCapabilitiesWait);
      return r?.valueOrNull;
    } on Object {
      return null;
    }
  }

  List<EditFieldSpec> _fields([ServerCapabilities? known]) {
    final ServerCapabilities? caps = known ?? _caps;
    final bool custom =
        caps == null ||
        caps.customFields.isNotEmpty; // tags share the v0.31 feature
    return editFieldsFor(
      target.kind,
      customFields: custom,
      // D31: fields the server's release lacks (career dates, studio
      // organized, custom fields on v0.30.x) are not offered.
      serverKeys: caps?.inputKeys(editUpdateInputType(target.kind)),
    );
  }

  /// Loads the item (or the new item's defaults) once.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    await _load();
  }

  /// Loads again after an error.
  Future<void> retry() async {
    state = const EditorState();
    await _load();
  }

  Future<void> _load() async {
    final EditSource? source = _source;
    if (source == null) return;
    final int epoch = ++_epoch;
    final ServerCapabilities? caps = await _settledCaps();
    if (!ref.mounted || epoch != _epoch) return;
    final List<EditFieldSpec> fields = _fields(caps);
    final bool partial = caps?.partialDates ?? true;
    final StoredDraft? stored = await ref
        .read(editDraftStoreProvider)
        .read(source.serverId, target.draftKey);
    if (!ref.mounted || epoch != _epoch) return;

    if (target.creating) {
      String? sceneTitle;
      double? sceneLength;
      final String? sceneId = target.sceneId;
      if (sceneId != null) {
        final Result<EditMarkerScene?> s = await source.markerScene(sceneId);
        if (!ref.mounted || epoch != _epoch) return;
        sceneTitle = s.valueOrNull?.title;
        sceneLength = s.valueOrNull?.durationSeconds;
      }
      state = EditorState(
        phase: EditorPhase.ready,
        fields: fields,
        base: const <String, Object?>{},
        draft: stored?.draft ?? draftOf(fields, _newItemValues()),
        sceneTitle: sceneTitle,
        sceneDurationSeconds: sceneLength,
        partialDates: partial,
        restored: stored != null,
      );
      _recheck();
      return;
    }

    final Result<EditSnapshot?> r = await source.load(target.kind, target.id!);
    if (!ref.mounted || epoch != _epoch) return;
    final EditSnapshot? snap = r.valueOrNull;
    final Failure? failure = r.failureOrNull;
    if (failure != null && stored == null) {
      state = EditorState(phase: EditorPhase.error, failure: failure);
      return;
    }
    if (failure == null && snap == null) {
      state = const EditorState(phase: EditorPhase.notFound);
      return;
    }
    final Map<String, Object?> base = stored?.base ?? snap!.values;
    final bool changed =
        stored != null &&
        snap != null &&
        fields.any(
          (EditFieldSpec f) => !editValuesEqual(
            normalizeStored(f, stored.base[f.key]),
            normalizeStored(f, snap.values[f.key]),
          ),
        );
    state = EditorState(
      phase: EditorPhase.ready,
      fields: fields,
      base: base,
      draft: stored?.draft ?? draftOf(fields, snap!.values),
      name: snap?.name,
      sceneTitle: snap?.sceneTitle,
      sceneDurationSeconds: snap?.sceneDurationSeconds,
      partialDates: partial,
      restored: stored != null,
      serverChanged: changed,
      filePaths: snap?.filePaths ?? const <String>[],
    );
    _recheck();
  }

  /// Stored-form values a new item starts with.
  Map<String, Object?> _newItemValues() {
    final String? name = target.name?.trim();
    return <String, Object?>{
      if (name != null && name.isNotEmpty)
        target.kind == EditEntity.gallery || target.kind == EditEntity.marker
                ? 'title'
                : 'name':
            name,
      if (target.kind == EditEntity.marker) 'seconds': target.startSeconds ?? 0,
    };
  }

  /// Sets field [key] to [value] (draft form) and stores the draft soon.
  void set(String key, Object? value) {
    if (state.phase != EditorPhase.ready || state.saving) return;
    state = state.copyWith(
      draft: <String, Object?>{...state.draft, key: editCopy(value)},
    );
    _recheck();
    _queueStore();
  }

  /// Puts scraped [values] (stored form, keyed by field) and [images]
  /// (slot → URL) into the draft (P3.4). Nothing is sent until the user
  /// saves. Returns how many fields and images changed.
  int applyScraped(
    Map<String, Object?> values, {
    Map<String, String> images = const <String, String>{},
  }) {
    final EditorState s = state;
    if (s.phase != EditorPhase.ready || s.saving) return 0;
    final Map<String, Object?> draft = <String, Object?>{...s.draft};
    int n = 0;
    for (final EditFieldSpec f in s.fields) {
      if (!values.containsKey(f.key)) continue;
      draft[f.key] = toDraft(f, values[f.key]);
      n++;
    }
    if (images.isNotEmpty) {
      draft[kPendingImagesKey] = <String, Object?>{
        ...pendingImagesOf(s.draft),
        ...images,
      };
      n += images.length;
    }
    if (n == 0) return 0;
    state = s.copyWith(draft: draft);
    _recheck();
    _queueStore();
    return n;
  }

  /// Drops the scraped image waiting for [slot].
  void removePendingImage(String slot) {
    final EditorState s = state;
    if (s.phase != EditorPhase.ready || s.saving) return;
    final Map<String, String> left = <String, String>{...s.pendingImages}
      ..remove(slot);
    final Map<String, Object?> draft = <String, Object?>{...s.draft}
      ..remove(kPendingImagesKey);
    if (left.isNotEmpty) draft[kPendingImagesKey] = left;
    state = s.copyWith(draft: draft);
    _queueStore();
  }

  /// Whether the draft differs from what the editor started from (text
  /// compared as typed, so "12a" in a number field counts too).
  bool get dirty {
    final EditorState s = state;
    if (s.phase != EditorPhase.ready) return false;
    final Map<String, Object?> start = draftOf(
      s.fields,
      target.creating ? _newItemValues() : s.base,
    );
    return !editValuesEqual(start, s.draft);
  }

  EditRuleContext _rules(EditorState s) => EditRuleContext(
    itemId: target.id,
    creating: target.creating,
    partialDates: s.partialDates,
    sceneDurationSeconds: s.sceneDurationSeconds,
  );

  void _recheck() {
    final EditorState s = state;
    state = s.copyWith(issues: validateDraft(s.fields, s.draft, _rules(s)));
  }

  /// Keeps the current draft for storage and writes it after
  /// [storeDelay] of quiet; a draft equal to the start is removed instead.
  void _queueStore() {
    final EditorState s = state;
    _closed = false;
    _pending = dirty ? StoredDraft(base: s.base, draft: s.draft) : null;
    _storeTimer?.cancel();
    _storeTimer = Timer(storeDelay, flush);
  }

  /// Writes the pending draft now (also when the app goes to the
  /// background, so a process kill keeps it).
  void flush() {
    _storeTimer?.cancel();
    final EditSource? source = _source;
    if (source == null || _closed) return;
    final StoredDraft? d = _pending;
    _pending = null;
    if (d != null) {
      unawaited(_store.write(source.serverId, target.draftKey, d));
    } else if (state.phase == EditorPhase.ready && !dirty) {
      unawaited(_store.clear(source.serverId, target.draftKey));
    }
  }

  /// Forgets the draft, stored copy included (Discard).
  Future<void> discard() async {
    _storeTimer?.cancel();
    _pending = null;
    _closed = true;
    final Object? form = _form;
    _form = null;
    if (form != null) _creations?.endForm(form);
    final EditSource? source = _source;
    if (source == null) return;
    await _store.clear(source.serverId, target.draftKey);
  }

  /// Checks and saves the draft. A new item is created; an existing one
  /// gets only its changed fields. On success the stored draft is removed
  /// and the change is reported to [editEventsProvider].
  Future<EditSaveOutcome> save() async {
    final EditSource? source = _source;
    final EditorState s = state;
    if (source == null || s.phase != EditorPhase.ready) {
      return const EditFailed(UnknownFailure('Editor not ready'));
    }
    if (s.saving) return const EditFailed(UnknownFailure('Already saving'));
    final List<EditIssue> issues = validateDraft(s.fields, s.draft, _rules(s));
    if (issues.isNotEmpty) {
      state = s.copyWith(issues: issues, showIssues: true);
      return EditInvalid(issues);
    }
    final List<EditFieldSpec> fields = s.fields;
    final Map<String, Object?> after = storedOfDraft(fields, s.draft);
    final EditEvents events = ref.read(editEventsProvider.notifier);
    final EditDraftStore store = _store;
    _storeTimer?.cancel();

    // Scraped images go as URLs; the server downloads them (P3.4).
    final Map<String, String> images = s.pendingImages;
    if (target.creating) {
      state = s.copyWith(saving: true);
      final Map<String, Object?> input = createInput(
        fields,
        after,
        extra: <String, Object?>{'scene_id': ?target.sceneId, ...images},
      );
      Result<EditSnapshot> r = await source.create(target.kind, input);
      r = await _storeCreatedOrganized(r, input, source);
      return _finish(r, source, store, events, fields, created: true);
    }

    final Map<String, Object?> input = <String, Object?>{
      ...updateInput(fields, s.base, after),
      ...images,
    };
    if (input.isEmpty) {
      await discard();
      return const EditUnchanged();
    }
    state = s.copyWith(saving: true);
    final Result<EditSnapshot> r = await source.update(
      target.kind,
      target.id!,
      input,
    );
    return _finish(
      r,
      source,
      store,
      events,
      fields,
      created: false,
      undoKeys: input.keys,
      original: s.base,
    );
  }

  /// Stash v0.30.0 ignores `organized` in `galleryCreate` (fixed in
  /// v0.30.1, #6418; D31): a new gallery meant to be organized is updated
  /// right after it is created.
  Future<Result<EditSnapshot>> _storeCreatedOrganized(
    Result<EditSnapshot> created,
    Map<String, Object?> input,
    EditSource source,
  ) async {
    if (target.kind != EditEntity.gallery ||
        input['organized'] != true ||
        (_caps?.galleryCreateOrganized ?? true)) {
      return created;
    }
    final EditSnapshot? snap = created.valueOrNull;
    if (snap == null || snap.values['organized'] == true) return created;
    final Result<EditSnapshot> fixed = await source.update(
      EditEntity.gallery,
      snap.id,
      const <String, Object?>{'organized': true},
    );
    return fixed.isOk ? fixed : created;
  }

  Future<EditSaveOutcome> _finish(
    Result<EditSnapshot> r,
    EditSource source,
    EditDraftStore store,
    EditEvents events,
    List<EditFieldSpec> fields, {
    required bool created,
    Iterable<String> undoKeys = const <String>[],
    Map<String, Object?> original = const <String, Object?>{},
  }) async {
    switch (r) {
      case Ok<EditSnapshot>(:final EditSnapshot value):
        _pending = null;
        _closed = true;
        await store.clear(source.serverId, target.draftKey);
        events.report(
          created ? EditEventType.created : EditEventType.updated,
          target.kind,
          value.id,
        );
        _recordRecentTags(source, value, original);
        // The picker creations this save linked (D101 5 B); a new item's
        // own save has no undo, so nothing to delete there.
        final List<PickerCreation> createdPicks = created || !ref.mounted
            ? const <PickerCreation>[]
            : pickerCreatedInSave(
                ref.read(pickerCreationsProvider),
                fields,
                value.values,
                original,
                undoKeys,
                serverId: source.serverId,
                form: _form,
              );
        if (ref.mounted) {
          final Object? form = _form;
          if (form != null) {
            ref
                .read(pickerCreationsProvider.notifier)
                .consume(source.serverId, form);
          }
          state = state.copyWith(
            saving: false,
            base: value.values,
            draft: draftOf(fields, value.values),
            name: value.name,
            restored: false,
            serverChanged: false,
            showIssues: false,
          );
        }
        return EditSaved(
          value,
          created: created,
          undo: created
              ? null
              : EditUndo(
                  source: source,
                  events: events,
                  kind: target.kind,
                  id: value.id,
                  input: restoreInput(fields, value.values, original, undoKeys),
                  created: createdPicks,
                ),
        );
      case Err<EditSnapshot>(:final Failure failure):
        if (ref.mounted) {
          state = state.copyWith(saving: false);
          _queueStore();
          flush();
        }
        return EditFailed(failure);
    }
  }

  /// Remembers the tags this save added (D93 2: the picker's "Recent").
  /// Local only, per server; a storage failure never fails the save.
  void _recordRecentTags(
    EditSource source,
    EditSnapshot value,
    Map<String, Object?> original,
  ) {
    final Object? now = value.values['tag_ids'];
    if (now is! List) return;
    final Set<String> before = <String>{
      for (final EditPick p in EditPick.fromStored(original['tag_ids'])) p.id,
    };
    final List<EditPick> added = <EditPick>[
      for (final EditPick p in EditPick.fromStored(now))
        if (!before.contains(p.id)) p,
    ];
    if (added.isEmpty) return;
    unawaited(
      ref.read(recentTagStoreProvider).record(source.serverId, added),
    );
  }
}

/// Editor state per target. Auto-disposed when its screen closes (the
/// stored draft stays until saved or discarded).
final editorControllerProvider = NotifierProvider.autoDispose
    .family<EditorController, EditorState, EditTarget>(EditorController.new);
