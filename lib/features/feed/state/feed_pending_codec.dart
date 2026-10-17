/// D242: a queued edit of the saved state ([PendingStateEdit]) as JSON and
/// back. An entry is the edit's data ([describeEdit], made by the app's own
/// edit factories), its id ([editId]: a replay skips what a saved state
/// already applied) plus its queue marks: the tag ([tagEdit]), the like /
/// Meh item ([itemEdit]) and whether it is one of the Feed's own edits
/// ([feedOwnEdit]), so the caps and their two groups count it as before.
///
/// Kinds: `like`, `meh`, `set` (settings / playback), `hide`, `reset`,
/// `unhideAll` (the Feed's), and the For you ones
/// (`foryou_state_edits.dart`): `fyFeedback`, `fyUndo`, `fyNever`,
/// `fyShowAgain`, `fyResume`, `fyApply`, `fyHome`, `fyKnobs`. An edit
/// without data (made outside those factories) is not kept on the device;
/// an entry that does not read back is left out; nothing here throws.
library;

import 'dart:convert';

import '../../foryou/state/foryou_state_edits.dart';
import '../engine/feed_engine.dart';
import 'feed_pending_queues.dart';
import 'feed_state_edits.dart';

/// Version of the file ([encodePendingFile]); another one reads as empty.
const int feedPendingFileVersion = 1;

/// [e] as a JSON entry, or null when it has no data ([editData]).
Map<String, Object?>? encodePendingEdit(PendingStateEdit e) {
  final PendingEditData? data = editData(e);
  if (data == null) return null;
  try {
    return <String, Object?>{
      'd': data(),
      'id': ?editId(e),
      't': ?editTag(e),
      'i': ?editItem(e),
      if (isFeedOwnEdit(e)) 'o': true,
    };
  } catch (_) {
    return null;
  }
}

/// The edit an entry of [encodePendingEdit] holds, made again, or null.
/// [slots]: shared by the entries of one file (a More / Less like this and
/// its Undo).
PendingStateEdit? decodePendingEdit(
  Object? v,
  Map<String, ForYouUndoSlot> slots,
) {
  try {
    if (v is! Map || v['d'] is! Map) return null;
    final Map<String, Object?> d = Map<String, Object?>.from(v['d'] as Map);
    PendingStateEdit? e = switch (d['k']) {
      'like' => feedLikeStep(
        FeedPost.fromJson(d['post']),
        add: _bool(d['add']),
        s: d['s'] == null ? null : (d['s']! as num).toDouble(),
      ),
      'meh' => feedMehStep(FeedPost.fromJson(d['post']), add: _bool(d['add'])),
      'set' => feedSettingsStep(Map<String, Object?>.from(d['p']! as Map)),
      'hide' => feedHideStep(d['key']! as String, hidden: _bool(d['hidden'])),
      'reset' => feedResetEdit(tagged: false),
      'unhideAll' => feedUnhideAllStateEdit(tagged: false),
      _ => forYouEditFromData(d, slots),
    };
    if (e == null) return null;
    if (v['t'] case final String tag) tagEdit(e, tag);
    if (v['o'] == true) e = feedOwnEdit(e);
    if (v['i'] case final String item) itemEdit(e, item);
    // The same id as when it was made: a state that has it skips it.
    if (v['id'] case final String id) setEditId(e, id);
    return e;
  } catch (_) {
    return null;
  }
}

bool _bool(Object? v) =>
    v is bool ? v : throw const FormatException('not a bool');

/// The file text of [edits], in order: each entry encoded on its own, so
/// one that cannot be written leaves out only itself.
String encodePendingFile(List<PendingStateEdit> edits) {
  final List<String> parts = <String>[];
  for (final PendingStateEdit e in edits) {
    final Map<String, Object?>? entry = encodePendingEdit(e);
    if (entry == null) continue;
    try {
      parts.add(jsonEncode(entry));
    } catch (_) {
      // Not JSON (a value no settings key holds): left out.
    }
  }
  return '{"v":$feedPendingFileVersion,"edits":[${parts.join(',')}]}';
}

/// The edits a file of [encodePendingFile] holds ([json] decoded), in
/// order; a missing, damaged or other-version file holds none.
List<PendingStateEdit> decodePendingFile(Object? json) {
  if (json is! Map || json['v'] != feedPendingFileVersion) {
    return const <PendingStateEdit>[];
  }
  final Object? list = json['edits'];
  if (list is! List) return const <PendingStateEdit>[];
  final Map<String, ForYouUndoSlot> slots = <String, ForYouUndoSlot>{};
  return <PendingStateEdit>[
    for (final Object? entry in list) ?decodePendingEdit(entry, slots),
  ];
}
