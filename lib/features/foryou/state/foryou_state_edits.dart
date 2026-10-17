/// The "For you" edits of the saved state (More / Less like this and their
/// Undo, Never show, Show again, Resume, the settings page's changes) as
/// described edits ([describeEdit], D242): a queued one is kept on the
/// device as data and made again from it at the next start
/// ([forYouEditFromData], used by `feed_pending_codec.dart`). The page's
/// controllers build their edits here, so the edit made again is the same
/// code as the one made first.
library;

import '../../feed/engine/feed_engine.dart';
import '../../feed/state/feed_pending_queues.dart';

int _slotCount = 0;

/// Where a More / Less like this leaves what its Undo needs (it is known
/// once the edit ran). [id] ties the two together on the device.
final class ForYouUndoSlot {
  ForYouUndoSlot([String? id])
    : id = id ?? '${DateTime.now().microsecondsSinceEpoch}-${_slotCount++}';

  final String id;
  ForYouFeedbackUndo? undo;
}

/// More or Less like this ([kind]) on [post]; leaves its Undo in [slot].
PendingStateEdit forYouFeedbackEdit(
  FeedPost post,
  ForYouFeedbackKind kind,
  ForYouUndoSlot slot,
) => describeEdit(
  (FeedAlgorithmState s) {
    final ({FeedAlgorithmState state, ForYouFeedbackUndo undo}) r =
        applyForYouFeedback(s, post, kind);
    slot.undo = r.undo;
    return r.state;
  },
  () => <String, Object?>{
    'k': 'fyFeedback',
    'post': post.light().toJson(),
    'kind': kind.name,
    'slot': slot.id,
  },
);

/// The Undo of the More / Less like this of [slot] (runs after it, so the
/// record is known by then); [kept]: the record kept on the device when the
/// action itself was saved before.
PendingStateEdit forYouUndoEdit(
  ForYouUndoSlot slot, {
  ForYouFeedbackUndo? kept,
}) {
  ForYouFeedbackUndo? undo() => slot.undo ?? kept;
  return describeEdit(
    (FeedAlgorithmState s) {
      final ForYouFeedbackUndo? u = undo();
      return u == null ? s : undoForYouFeedback(s, u);
    },
    () => <String, Object?>{
      'k': 'fyUndo',
      'slot': slot.id,
      if (undo() case final ForYouFeedbackUndo u) 'undo': u.toJson(),
    },
  );
}

/// [l] with [refs] added.
NeverShowList forYouNeverShowAdded(
  NeverShowList l,
  List<(NeverShowKind, NamedRef)> refs,
) {
  for (final (NeverShowKind k, NamedRef r) in refs) {
    l = l.add(k, r);
  }
  return l;
}

/// [l] with [refs] removed.
NeverShowList forYouNeverShowRemoved(
  NeverShowList l,
  List<(NeverShowKind, String)> refs,
) {
  for (final (NeverShowKind k, String id) in refs) {
    l = l.remove(k, id);
  }
  return l;
}

/// Adds [refs] to the saved Never show list.
PendingStateEdit forYouNeverShowEdit(List<(NeverShowKind, NamedRef)> refs) =>
    describeEdit(
      (FeedAlgorithmState s) => withNeverShow(
        s,
        forYouNeverShowAdded(NeverShowList.savedIn(s), refs),
      ),
      () => <String, Object?>{
        'k': 'fyNever',
        'refs': <Object?>[
          for (final (NeverShowKind k, NamedRef r) in refs)
            <String, Object?>{'kind': k.name, 'ref': r.toJson()},
        ],
      },
    );

/// Removes [refs] from the saved Never show list.
PendingStateEdit forYouShowAgainEdit(List<(NeverShowKind, String)> refs) =>
    describeEdit(
      (FeedAlgorithmState s) => withNeverShow(
        s,
        forYouNeverShowRemoved(NeverShowList.savedIn(s), refs),
      ),
      () => <String, Object?>{
        'k': 'fyShowAgain',
        'refs': <Object?>[
          for (final (NeverShowKind k, String id) in refs)
            <String, Object?>{'kind': k.name, 'id': id},
        ],
      },
    );

/// "Resume": back to the last learning speed (a no-op when not paused).
PendingStateEdit forYouResumeEdit() => describeEdit((FeedAlgorithmState s) {
  final ForYouKnobs k = s.settings.forYou;
  if (!k.paused) return s;
  return persistSettings(s, <String, Object?>{
        'forYou': k.copyWith(learning: k.resumeLearning).toJson(),
      })?.state ??
      s;
}, () => const <String, Object?>{'k': 'fyResume'});

/// The saved settings keys of knobs [k]; Discover follows the active style
/// unless [discover] is false.
Map<String, Object?> forYouKnobsPartial(ForYouKnobs k, bool discover) =>
    <String, Object?>{
      'forYou': k.toJson(),
      if (discover) 'discoverVsFamiliar': k.activeValues.discover,
    };

/// Home's For you content with the given fields changed (at least one kind
/// stays on: else nothing changes).
Map<String, Object?> forYouHomePartial(
  FeedSettings st, {
  bool? videos,
  bool? galleries,
  double? mix,
}) {
  final HomeForYouContent c = st.homeForYou;
  final bool v = videos ?? c.videos;
  final bool g = galleries ?? c.galleries;
  if (!v && !g) return const <String, Object?>{};
  return <String, Object?>{
    'homeForYou': HomeForYouContent(
      videos: v,
      galleries: g,
      mix: mix ?? c.mix,
    ).toJson(),
  };
}

/// The settings change [data] describes (`fyApply`: fixed keys, `fyHome`,
/// `fyKnobs`: a knobs op) as the keys to merge into the settings it runs
/// on. Throws [FormatException] on data it does not know.
Map<String, Object?> Function(FeedSettings) forYouPartialOf(
  Map<String, Object?> data,
) {
  switch (data['k']) {
    case 'fyApply':
      final Object? p = data['p'];
      if (p is! Map) throw const FormatException('fyApply needs keys');
      final Map<String, Object?> partial = Map<String, Object?>.from(p);
      return (FeedSettings _) => partial;
    case 'fyHome':
      final Object? v = data['videos'], g = data['galleries'], m = data['mix'];
      if ((v != null && v is! bool) ||
          (g != null && g is! bool) ||
          (m != null && m is! num)) {
        throw const FormatException('fyHome values');
      }
      return (FeedSettings st) => forYouHomePartial(
        st,
        videos: v as bool?,
        galleries: g as bool?,
        mix: (m as num?)?.toDouble(),
      );
    case 'fyKnobs':
      final ForYouKnobs Function(ForYouKnobs) f = forYouKnobsOp(data['op']);
      final bool discover = data['disc'] != false;
      return (FeedSettings st) => forYouKnobsPartial(f(st.forYou), discover);
  }
  throw const FormatException('not a For you settings change');
}

/// The settings change [data] ([forYouPartialOf]) as an edit of a saved
/// state: the SAME transform wherever it runs (the shown values, the
/// Feed's, the stored ones). A change that changes nothing leaves it.
PendingStateEdit forYouSettingsEdit(Map<String, Object?> data) {
  final Map<String, Object?> Function(FeedSettings) partialOf = forYouPartialOf(
    data,
  );
  return describeEdit((FeedAlgorithmState s) {
    final Map<String, Object?> p = partialOf(s.settings);
    return p.isEmpty ? s : (persistSettings(s, p)?.state ?? s);
  }, () => data);
}

/// The knobs change [op] (a map: `op` and its values) as a function of the
/// knobs it applies to. Throws [FormatException] on an op it does not know.
ForYouKnobs Function(ForYouKnobs) forYouKnobsOp(Object? op) {
  if (op is! Map) throw const FormatException('knobs op');
  String need(String key) => op[key] is String
      ? op[key] as String
      : throw FormatException('knobs op needs $key');
  int needInt(String key) => op[key] is num
      ? (op[key] as num).toInt()
      : throw FormatException('knobs op needs $key');
  ForYouPreset Function(ForYouPreset) values;
  switch (op['op']) {
    case 'select':
      final String id = need('id');
      return (ForYouKnobs k) => k.hasStyle(id) ? k.select(id) : k;
    case 'slider':
      final ForYouSlider s = ForYouSlider.values.byName(need('s'));
      final int? stop = op['stop'] == null ? null : needInt('stop');
      values = (ForYouPreset v) {
        final ForYouSliderValues next = <ForYouSlider, int>{...v.sliders};
        if (stop == null) {
          next.remove(s);
        } else {
          next[s] = stop.clamp(0, 4);
        }
        return (discover: v.discover, sliders: next);
      };
    case 'discover':
      final Object? d = op['v'];
      if (d is! num) throw const FormatException('knobs op needs v');
      values = (ForYouPreset v) => (discover: d.toDouble(), sliders: v.sliders);
    case 'resetSliders':
      values = (ForYouPreset v) =>
          (discover: v.discover, sliders: const <ForYouSlider, int>{});
    case 'resetStyle':
      final ForYouStyle st = ForYouStyle.values.byName(need('style'));
      if (!ForYouStyle.builtIns.contains(st)) {
        throw const FormatException('not a built-in style');
      }
      return (ForYouKnobs k) => k.resetBuiltIn(st);
    case 'new':
      final String name = need('name');
      return (ForYouKnobs k) => k.addOwn(name, k.activeValues, select: true);
    case 'duplicate':
      final String id = need('id'), name = need('name');
      return (ForYouKnobs k) {
        final int at = k.own.indexWhere((ForYouOwnStyle o) => o.id == id);
        return k.addOwn(
          name,
          k.valuesOf(id),
          at: at < 0 ? k.own.length : at + 1,
        );
      };
    case 'rename':
      final String id = need('id'), name = need('name');
      return (ForYouKnobs k) => k.renameOwn(id, name);
    case 'delete':
      final String id = need('id');
      return (ForYouKnobs k) => k.removeOwn(id);
    case 'restore':
      final ForYouOwnStyle? o = ForYouOwnStyle.fromJson(op['style']);
      if (o == null) throw const FormatException('knobs op needs style');
      final int at = needInt('at');
      final bool active = op['active'] == true;
      return (ForYouKnobs k) => k.restoreOwn(o, at, select: active);
    case 'learning':
      final int v = needInt('v');
      return (ForYouKnobs k) => k.copyWith(
        learning: v,
        resumeLearning: v == ForYouLearning.paused ? null : v,
      );
    default:
      throw const FormatException('unknown knobs op');
  }
  final Object? id = op['id'];
  if (id != null && id is! String) throw const FormatException('knobs id');
  return (ForYouKnobs k) {
    final String sid = (id as String?) ?? k.activeId;
    return k.withValues(sid, values(k.valuesOf(sid)));
  };
}

/// A For you edit made again from the data it was kept as (D242), or null
/// when [d] is not one. [slots]: the Undo slots of one read of a file, so a
/// kept More / Less like this and its kept Undo share theirs again.
PendingStateEdit? forYouEditFromData(
  Map<String, Object?> d,
  Map<String, ForYouUndoSlot> slots,
) {
  ForYouUndoSlot slot() {
    final Object? id = d['slot'];
    if (id is! String) throw const FormatException('needs a slot');
    return slots[id] ??= ForYouUndoSlot(id);
  }

  NeverShowKind kindOf(Object? v) => NeverShowKind.values.byName('$v');
  List<Map<Object?, Object?>> refs() => <Map<Object?, Object?>>[
    for (final Object? e in d['refs'] is List ? d['refs']! as List : const [])
      if (e is Map) e else throw const FormatException('bad ref'),
  ];
  switch (d['k']) {
    case 'fyFeedback':
      return forYouFeedbackEdit(
        FeedPost.fromJson(d['post']),
        ForYouFeedbackKind.values.byName('${d['kind']}'),
        slot(),
      );
    case 'fyUndo':
      return forYouUndoEdit(
        slot(),
        kept: ForYouFeedbackUndo.fromJson(d['undo']),
      );
    case 'fyNever':
      return forYouNeverShowEdit(<(NeverShowKind, NamedRef)>[
        for (final Map<Object?, Object?> r in refs())
          (
            kindOf(r['kind']),
            NamedRef.fromJson(r['ref']) ??
                (throw const FormatException('bad ref')),
          ),
      ]);
    case 'fyShowAgain':
      return forYouShowAgainEdit(<(NeverShowKind, String)>[
        for (final Map<Object?, Object?> r in refs())
          (
            kindOf(r['kind']),
            r['id'] is String
                ? r['id']! as String
                : (throw const FormatException('bad id')),
          ),
      ]);
    case 'fyResume':
      return forYouResumeEdit();
    case 'fyApply' || 'fyHome' || 'fyKnobs':
      return forYouSettingsEdit(d);
  }
  return null;
}
