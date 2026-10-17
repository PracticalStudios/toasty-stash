/// What the user tells For you directly (D76, D77), kept with the saved
/// Feed state (per server, top-level keys the add-on keeps untouched):
///
/// * **Never show** — performers, studios and tags whose items never
///   appear where For you ranks (Home, Reels, the Feed, Up next). It
///   survives "Reset all", like the likes.
/// * **More / Less like this** — a strong like / meh on the item's
///   performers, studio and tags; Less also hides the card. Each returns
///   an undo record that puts the touched affinities back.
/// * **Paused learning** — while learning is paused a deliberate action
///   (like, meh, More, Less, a real watch) is queued instead of moving
///   the profile, and counts when learning resumes.
///
/// Pure functions over [FeedAlgorithmState]; O(item refs) per action,
/// O(list) per Never show edit, O(queued) on resume (≤ [pausedCap]).
library;

import 'feed_constants.dart';
import 'feed_interactions.dart';
import 'feed_knobs.dart';
import 'feed_models.dart';
import 'feed_state.dart';

/// State key of the hidden cards (also the Feed's "Hide").
const String feedHiddenItemsKey = 'hiddenItems';

/// State key of the Never show list.
const String neverShowKey = 'neverShow';

/// State keys of the More / Less like this items (kept as a record; they
/// are not likes and never show in Liked).
const String moreLikeThisKey = 'moreLikeThis';
const String lessLikeThisKey = 'lessLikeThis';

/// State key of the actions saved while learning was paused.
const String pausedSignalsKey = 'forYouPaused';

/// Most actions kept while paused (oldest dropped first).
const int pausedCap = 200;

/// Most More / Less items remembered each.
const int feedbackListCap = 500;

/// What a Never show entry is.
enum NeverShowKind { performer, studio, tag }

/// The Never show list: three lists of id + name, in the order added.
final class NeverShowList {
  NeverShowList({
    this.performers = const <NamedRef>[],
    this.studios = const <NamedRef>[],
    this.tags = const <NamedRef>[],
  });

  static final NeverShowList empty = NeverShowList();

  final List<NamedRef> performers;
  final List<NamedRef> studios;
  final List<NamedRef> tags;

  late final Set<String> _p = <String>{
    for (final NamedRef r in performers) r.id,
  };
  late final Set<String> _s = <String>{for (final NamedRef r in studios) r.id};
  late final Set<String> _t = <String>{for (final NamedRef r in tags) r.id};

  int get count => performers.length + studios.length + tags.length;
  bool get isEmpty => count == 0;

  List<NamedRef> of(NeverShowKind kind) => switch (kind) {
    NeverShowKind.performer => performers,
    NeverShowKind.studio => studios,
    NeverShowKind.tag => tags,
  };

  bool contains(NeverShowKind kind, String id) => switch (kind) {
    NeverShowKind.performer => _p.contains(id),
    NeverShowKind.studio => _s.contains(id),
    NeverShowKind.tag => _t.contains(id),
  };

  /// Whether [post] has a listed performer, studio or tag. O(refs).
  bool blocks(FeedPost post) {
    if (isEmpty) return false;
    for (final NamedRef r in post.performers) {
      if (_p.contains(r.id)) return true;
    }
    final NamedRef? s = post.studio;
    if (s != null && _s.contains(s.id)) return true;
    for (final NamedRef r in post.tags) {
      if (_t.contains(r.id)) return true;
    }
    return false;
  }

  /// [posts] without the blocked ones (the same list when none is).
  List<FeedPost> filter(List<FeedPost> posts) {
    if (isEmpty) return posts;
    return <FeedPost>[
      for (final FeedPost p in posts)
        if (!blocks(p)) p,
    ];
  }

  NeverShowList _with(NeverShowKind kind, List<NamedRef> list) => NeverShowList(
    performers: kind == NeverShowKind.performer ? list : performers,
    studios: kind == NeverShowKind.studio ? list : studios,
    tags: kind == NeverShowKind.tag ? list : tags,
  );

  /// [ref] added (no change when it is listed).
  NeverShowList add(NeverShowKind kind, NamedRef ref) =>
      contains(kind, ref.id) ? this : _with(kind, <NamedRef>[...of(kind), ref]);

  /// The entry with [id] removed.
  NeverShowList remove(NeverShowKind kind, String id) => _with(kind, <NamedRef>[
    for (final NamedRef r in of(kind))
      if (r.id != id) r,
  ]);

  Map<String, Object?> toJson() => <String, Object?>{
    'performers': <Object?>[for (final NamedRef r in performers) r.toJson()],
    'studios': <Object?>[for (final NamedRef r in studios) r.toJson()],
    'tags': <Object?>[for (final NamedRef r in tags) r.toJson()],
  };

  static NeverShowList fromJson(Object? v) {
    if (v is! Map) return empty;
    List<NamedRef> refs(Object? l) => l is List
        ? <NamedRef>[for (final Object? e in l) ?NamedRef.fromJson(e)]
        : const <NamedRef>[];
    return NeverShowList(
      performers: refs(v['performers']),
      studios: refs(v['studios']),
      tags: refs(v['tags']),
    );
  }

  /// The list saved in [state].
  static NeverShowList savedIn(FeedAlgorithmState state) =>
      fromJson(state.extras[neverShowKey]);
}

/// [state] with [list] as its Never show list.
FeedAlgorithmState withNeverShow(
  FeedAlgorithmState state,
  NeverShowList list,
) => state.copyWith(
  extras: <String, Object?>{...state.extras, neverShowKey: list.toJson()},
);

List<String> _keys(Object? v) => v is List
    ? <String>[for (final Object? e in v) ?e?.toString()]
    : <String>[];

/// The hidden card keys saved in [state].
List<String> hiddenItemsOf(FeedAlgorithmState state) =>
    _keys(state.extras[feedHiddenItemsKey]);

// ---------------------------------------------------------------- paused

/// Actions saved while paused, oldest first.
int pausedSignalCount(FeedAlgorithmState state) {
  final Object? raw = state.extras[pausedSignalsKey];
  return raw is List ? raw.length : 0;
}

/// [state] with a deliberate action on [item] of [strength] saved for
/// later (learning paused). O(queued).
FeedAlgorithmState queuePausedSignal(
  FeedAlgorithmState state,
  FeedPost item,
  double strength,
) {
  final Object? raw = state.extras[pausedSignalsKey];
  final List<Object?> list = <Object?>[
    if (raw is List) ...raw,
    <String, Object?>{'post': item.light().toJson(), 's': strength},
  ];
  while (list.length > pausedCap) {
    list.removeAt(0);
  }
  return state.copyWith(
    extras: <String, Object?>{...state.extras, pausedSignalsKey: list},
  );
}

/// Learning resumed: every saved action nudges the learned profile now
/// (at the current learning speed) and counts as a deliberate
/// interaction; one decay follows, as after any deliberate action. The
/// queue is emptied. O(queued × refs).
FeedAlgorithmState drainPausedSignals(FeedAlgorithmState state) {
  final Object? raw = state.extras[pausedSignalsKey];
  if (raw is! List || raw.isEmpty) return state;
  final int learn = state.settings.forYou.learning;
  AffinityProfile overlay = state.overlay;
  int n = 0;
  for (final Object? e in raw) {
    if (e is! Map) continue;
    final double? s = (e['s'] is num) ? (e['s'] as num).toDouble() : null;
    if (s == null) continue;
    try {
      final FeedPost post = FeedPost.fromJson(e['post']);
      overlay = applyOverlayNudge(
        overlay,
        post,
        ForYouLearning.scale(s, learn),
        logged: true,
      );
      n++;
    } on FormatException {
      continue;
    }
  }
  final Map<String, Object?> extras = <String, Object?>{...state.extras}
    ..remove(pausedSignalsKey);
  return state.copyWith(
    overlay: n > 0 ? decayOverlay(overlay) : overlay,
    feedInteractions: state.feedInteractions + n,
    extras: extras,
  );
}

// ------------------------------------------------------- More / Less

/// More like this or Less like this.
enum ForYouFeedbackKind { more, less }

/// Strength of More like this (a full like) and Less like this (a strong
/// meh: a meh is −0.25).
const double moreLikeThisStrength = FeedConstants.likeMaxStrength;
const double lessLikeThisStrength = -FeedConstants.likeMaxStrength;

/// What [undoForYouFeedback] needs to put an action back.
final class ForYouFeedbackUndo {
  const ForYouFeedbackUndo({
    required this.kind,
    required this.key,
    required this.tags,
    required this.performers,
    required this.studios,
    required this.interactions,
    required this.queued,
    required this.hid,
    this.action,
  });

  final ForYouFeedbackKind kind;

  /// The item key.
  final String key;

  /// The touched affinities before the action (null: absent).
  final Map<String, double?> tags;
  final Map<String, double?> performers;
  final Map<String, double?> studios;

  /// Deliberate interactions the action added.
  final int interactions;

  /// The action was saved for later (learning paused).
  final bool queued;

  /// Less like this hid the card (it was not hidden before).
  final bool hid;

  /// The overlay's action on this item before (null: none), so Undo puts
  /// back that action alone (D231).
  final LikeAction? action;

  /// D242: kept with a queued Undo on the device.
  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.name,
    'key': key,
    'tags': tags,
    'performers': performers,
    'studios': studios,
    'interactions': interactions,
    'queued': queued,
    'hid': hid,
    if (action != null) 'action': action!.toJson(),
  };

  /// Null when [v] is not a record [toJson] wrote.
  static ForYouFeedbackUndo? fromJson(Object? v) {
    if (v is! Map || v['key'] is! String) return null;
    final ForYouFeedbackKind? kind = ForYouFeedbackKind.values
        .where((ForYouFeedbackKind k) => k.name == v['kind'])
        .firstOrNull;
    if (kind == null) return null;
    Map<String, double?> values(Object? m) => <String, double?>{
      if (m is Map)
        for (final MapEntry<Object?, Object?> e in m.entries)
          '${e.key}': e.value is num ? (e.value! as num).toDouble() : null,
    };
    final Object? n = v['interactions'];
    return ForYouFeedbackUndo(
      kind: kind,
      key: v['key'] as String,
      tags: values(v['tags']),
      performers: values(v['performers']),
      studios: values(v['studios']),
      interactions: n is num ? n.toInt() : 0,
      queued: v['queued'] == true,
      hid: v['hid'] == true,
      action: LikeAction.fromJson(v['action']),
    );
  }
}

List<String> _capped(List<String> list, String key) {
  final List<String> out = <String>[
    for (final String k in list)
      if (k != key) k,
    key,
  ];
  return out.length > feedbackListCap
      ? out.sublist(out.length - feedbackListCap)
      : out;
}

/// More / Less like this on [item] (D76.4): the learned profile moves as
/// for a full like / strong meh (at the learning speed; queued while
/// paused), the key is recorded, and Less hides the card. O(refs).
({FeedAlgorithmState state, ForYouFeedbackUndo undo}) applyForYouFeedback(
  FeedAlgorithmState state,
  FeedPost item,
  ForYouFeedbackKind kind,
) {
  final bool more = kind == ForYouFeedbackKind.more;
  Map<String, double?> before(Map<String, double> m, Iterable<String> ids) =>
      <String, double?>{for (final String id in ids) id: m[id]};
  final AffinityProfile o = state.overlay;
  final int queuedBefore = pausedSignalCount(state);
  final InteractionOutcome out = FeedInteractionRecorder().record(
    state,
    item,
    more ? moreLikeThisStrength : lessLikeThisStrength,
    deliberate: true,
  );
  FeedAlgorithmState next = out.state;
  final String listKey = more ? moreLikeThisKey : lessLikeThisKey;
  final List<String> hidden = hiddenItemsOf(next);
  final bool hid = !more && !hidden.contains(item.key);
  next = next.copyWith(
    extras: <String, Object?>{
      ...next.extras,
      listKey: _capped(_keys(next.extras[listKey]), item.key),
      if (hid) feedHiddenItemsKey: <String>[...hidden, item.key],
    },
  );
  return (
    state: next,
    undo: ForYouFeedbackUndo(
      kind: kind,
      key: item.key,
      tags: before(o.tagAffinities, item.tags.map((NamedRef r) => r.id)),
      performers: before(
        o.performerAffinities,
        item.performers.map((NamedRef r) => r.id),
      ),
      studios: before(o.studioAffinities, <String>[?item.studio?.id]),
      interactions: next.feedInteractions - state.feedInteractions,
      queued: pausedSignalCount(next) > queuedBefore,
      hid: hid,
      action: o.evidence.of(item.key),
    ),
  );
}

/// Puts [undo]'s action back: the touched affinities return to their
/// values before it, its interaction and record go, a hidden card shows
/// again. O(refs + lists).
FeedAlgorithmState undoForYouFeedback(
  FeedAlgorithmState state,
  ForYouFeedbackUndo undo,
) {
  Map<String, double> restore(Map<String, double> m, Map<String, double?> b) {
    final Map<String, double> out = Map<String, double>.of(m);
    b.forEach((String id, double? v) {
      if (v == null) {
        out.remove(id);
      } else {
        out[id] = v;
      }
    });
    return out;
  }

  final AffinityProfile o = state.overlay;
  final Map<String, Object?> extras = <String, Object?>{...state.extras};
  final String listKey = undo.kind == ForYouFeedbackKind.more
      ? moreLikeThisKey
      : lessLikeThisKey;
  extras[listKey] = <String>[
    for (final String k in _keys(extras[listKey]))
      if (k != undo.key) k,
  ];
  if (undo.hid) {
    extras[feedHiddenItemsKey] = <String>[
      for (final String k in hiddenItemsOf(state))
        if (k != undo.key) k,
    ];
  }
  if (undo.queued && extras[pausedSignalsKey] is List) {
    final List<Object?> q = <Object?>[...extras[pausedSignalsKey]! as List];
    for (int i = q.length - 1; i >= 0; i--) {
      final Object? e = q[i];
      final Object? post = e is Map ? e['post'] : null;
      if (post is Map && '${post['type']}-${post['id']}' == undo.key) {
        q.removeAt(i);
        break;
      }
    }
    extras[pausedSignalsKey] = q;
  }
  return state.copyWith(
    overlay: undo.queued
        ? o
        : AffinityProfile(
            tagAffinities: restore(o.tagAffinities, undo.tags),
            performerAffinities: restore(
              o.performerAffinities,
              undo.performers,
            ),
            studioAffinities: restore(o.studioAffinities, undo.studios),
            // Only this item's action goes back; the others, and the
            // decay the action applied to them, stay as the values do.
            evidence: o.evidence.restored(undo.key, undo.action),
          ),
    feedInteractions: (state.feedInteractions - undo.interactions)
        .clamp(0, 1 << 31)
        .toInt(),
    extras: extras,
  );
}
