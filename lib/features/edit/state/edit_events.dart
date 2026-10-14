import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/edit_source.dart';
import '../domain/edit_fields.dart';

/// What happened to an item.
enum EditEventType { updated, created, deleted }

/// One saved change; screens showing that item refresh (or close, for a
/// delete) when they see it.
class EditEvent {
  const EditEvent(
    this.type,
    this.kind,
    this.id, {
    required this.serial,
    this.ids = const <String>{},
  });

  final EditEventType type;
  final EditEntity kind;
  final String id;

  /// Every item of a bulk change (empty for a single item, [id] then).
  final Set<String> ids;

  /// Increases with every event, so two equal changes in a row are both
  /// seen.
  final int serial;

  bool isAbout(EditEntity k, String itemId) =>
      kind == k && (id == itemId || ids.contains(itemId));
}

/// The last saved change (null before the first). Detail screens listen
/// and reload the item; the editors report every update, create and
/// delete here, including undo.
class EditEvents extends Notifier<EditEvent?> {
  int _serial = 0;

  @override
  EditEvent? build() => null;

  void report(EditEventType type, EditEntity kind, String id) =>
      state = EditEvent(type, kind, id, serial: ++_serial);

  /// One event for a bulk change of [ids] (lists reload once, not once
  /// per item).
  void reportMany(EditEventType type, EditEntity kind, Iterable<String> ids) {
    final Set<String> all = Set<String>.unmodifiable(ids);
    if (all.isEmpty) return;
    state = EditEvent(type, kind, all.first, serial: ++_serial, ids: all);
  }
}

final NotifierProvider<EditEvents, EditEvent?> editEventsProvider =
    NotifierProvider<EditEvents, EditEvent?>(EditEvents.new);

/// An item a picker created on the server (performer, studio, tag, group
/// or gallery); a save's undo may delete it when the same save added its
/// link (D101 5 B). The record names the server and the form (editor,
/// bulk editor or quick picker flow) it was made in, so no other save can
/// take it.
class PickerCreation {
  const PickerCreation(this.kind, this.pick, {this.serverId = '', this.form});

  final EditEntity kind;
  final EditPick pick;

  /// The server the picker ran against.
  final String serverId;

  /// The form whose picker made it (an identity token, see [beginForm]).
  final Object? form;
}

/// Whether [c] is a record of [serverId]'s form [form].
bool pickerCreationOf(PickerCreation c, String serverId, Object? form) =>
    c.serverId == serverId && identical(c.form, form);

/// Items created from pickers, each stamped with the server and the form
/// that opened its picker. A save takes only the records of its own form
/// on its own server; the undo deletes only those, after it put the saved
/// fields back.
class PickerCreations extends Notifier<List<PickerCreation>> {
  final List<Object> _forms = <Object>[];

  @override
  List<PickerCreation> build() => const <PickerCreation>[];

  /// A form starts opening pickers; every record made while it is the one
  /// on top belongs to it. Returns its identity token for [endForm]. The
  /// forms nest (a quick picker over an editor's), so the token, not a
  /// flag, says who a record is.
  Object beginForm() {
    final Object form = Object();
    _forms.add(form);
    return form;
  }

  /// The form is gone (closed or discarded): its token is retired, so no
  /// later save can take its records. The records themselves are dropped
  /// by the next [record] or [consume] (a provider write is not allowed
  /// inside the dispose that calls this; they are inert meanwhile).
  void endForm(Object form) {
    _forms.removeWhere((Object t) => identical(t, form));
  }

  /// The picker made [pick] of [kind] on the open server, for the form on
  /// top (a picker with no form — a bare sheet — stamps no form: no save
  /// can claim such a record). Nothing is recorded without a server: a
  /// record no save could claim is only a way to delete the wrong item
  /// later.
  void record(EditEntity kind, EditPick pick) {
    final String? serverId = ref.read(editSourceProvider)?.serverId;
    if (serverId == null) return;
    _prune();
    state = <PickerCreation>[
      ...state,
      PickerCreation(
        kind,
        pick,
        serverId: serverId,
        form: _forms.isEmpty ? null : _forms.last,
      ),
    ];
  }

  /// The save on [serverId] in [form] took what it needed: its records
  /// are gone (items created and left unused stay, as the web UI leaves
  /// them).
  void consume(String serverId, Object form) {
    _prune();
    final List<PickerCreation> left = <PickerCreation>[
      for (final PickerCreation c in state)
        if (!pickerCreationOf(c, serverId, form)) c,
    ];
    if (left.length != state.length) state = left;
  }

  /// Drops records whose form has ended (or that never had one: no save
  /// can claim those either).
  void _prune() {
    if (state.isEmpty) return;
    final List<PickerCreation> left = <PickerCreation>[
      for (final PickerCreation c in state)
        if (c.form != null && _forms.any((Object t) => identical(t, c.form)))
          c,
    ];
    if (left.length != state.length) state = left;
  }
}

final NotifierProvider<PickerCreations, List<PickerCreation>>
pickerCreationsProvider =
    NotifierProvider<PickerCreations, List<PickerCreation>>(
      PickerCreations.new,
    );

/// The items [keys] added to [now] over [was] (stored link values), among
/// the picker [records] of [serverId]'s form [form]: what this save
/// created that its undo may delete. [fields] maps each input key to the
/// linked kind.
List<PickerCreation> pickerCreatedInSave(
  List<PickerCreation> records,
  List<EditFieldSpec> fields,
  Map<String, Object?> now,
  Map<String, Object?> was,
  Iterable<String> keys, {
  String serverId = '',
  Object? form,
}) {
  final List<PickerCreation> out = <PickerCreation>[];
  for (final String key in keys) {
    EditEntity? target;
    for (final EditFieldSpec f in fields) {
      if (f.key == key) {
        target = f.target;
        break;
      }
    }
    if (target == null) continue;
    final Set<String> nowIds = <String>{
      for (final EditPick p in EditPick.fromStored(now[key])) p.id,
    };
    final Set<String> wasIds = <String>{
      for (final EditPick p in EditPick.fromStored(was[key])) p.id,
    };
    for (final PickerCreation c in records) {
      if (pickerCreationOf(c, serverId, form) &&
          c.kind == target &&
          nowIds.contains(c.pick.id) &&
          !wasIds.contains(c.pick.id)) {
        out.add(c);
      }
    }
  }
  return out;
}
