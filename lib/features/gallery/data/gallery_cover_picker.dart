/// D97.1 cover picks that are known BEFORE a gallery card is drawn.
///
/// A card with a landscape Stash cover must never paint that cover and
/// then switch to a portrait image (owner bug). So the pick is resolved
/// ahead of the card:
///
/// * a source that reads a page of galleries hands the page to
///   [GalleryCoverPicker.settle], which batches the landscape-cover
///   galleries into one request per [galleryCoverBatchSize] and waits for
///   the answer (at most [galleryCoverCap] from the first request) before
///   the page is published; the next page is read ahead the same way,
///   because the list reads its next page before the user reaches it;
/// * a card whose pick is still unknown (a page that came another way)
///   shows the card's loading placeholder instead of the cover, and asks
///   for it urgently (queue front, same batching);
/// * answers are kept across launches ([galleryCoverStoreName] in the
///   snapshot store, keyed by gallery + cover identity + image count, one
///   file per server, so a changed cover or image count asks again), so a
///   revisit paints the right cover on the first frame;
/// * a card still undecided after [galleryCoverCap] keeps the Stash cover
///   and never swaps in this session; a late answer is only remembered
///   for the next launch. A failed read does the same (D150: no failure
///   UI).
///
/// Costs: at most [maxInFlight] requests at once, [galleryCoverBatchSize]
/// galleries each (about 32 KB answered); at most [maxEntries] answers in
/// memory (about 1 MB) and on disk (about 360 KB JSON at the cap, 120 bytes
/// an entry, oldest answers dropped first). The disk copy is rewritten at
/// most once per [writeDelay] of activity (and on [flush]), and a big map
/// is encoded off the UI isolate; the queue holds at most [maxQueue]
/// picks.
library;

import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../app/session/server_session.dart';
import '../../../data/graphql/foreground_traffic.dart'
    show isBackgroundTraffic, runAsBackgroundTraffic, runAsForegroundTraffic;
import '../../../data/local/json_snapshot_store.dart';
import 'gallery_cover_batch.dart';
import 'gallery_cover_choice.dart';

/// Snapshot-store entry of the remembered picks.
const String galleryCoverStoreName = galleryCoversSnapshotName;

/// How long a card waits for its pick, counted from the first request:
/// D172 Q2 B ("the visible row appears as a unit, capped at ~0.5 s"). A
/// LAN batch answers in well under 0.3 s; past 0.5 s the cover is shown
/// (a static placeholder until then: D172 Q1 breathes only after 1 s), a
/// slower link is the lesser evil against a visible swap.
const Duration galleryCoverCap = Duration(milliseconds: 500);

/// Quiet time before the remembered picks are written again: a scroll
/// learns many batches, they cost one write.
const Duration galleryCoverWriteDelay = Duration(seconds: 2);

/// From this many entries on the picks are encoded off the UI isolate (a
/// small map encodes in well under a millisecond; an isolate would cost
/// more than it saves, and widget tests keep their fake clock).
const int galleryCoverEncodeOffThread = 300;

String _encodePicks(Map<String, String> entries) =>
    jsonEncode(<String, Object>{'v': 1, 'e': entries});

/// What a card draws for its gallery.
@immutable
class GalleryCoverChoice {
  const GalleryCoverChoice._(this.pending, this.url);

  /// Not known yet: draw the loading placeholder.
  static const GalleryCoverChoice waiting = GalleryCoverChoice._(true, null);

  /// Keep the Stash cover.
  static const GalleryCoverChoice keep = GalleryCoverChoice._(false, null);

  /// Draw [url], the portrait image.
  const GalleryCoverChoice.picked(String url) : this._(false, url);

  final bool pending;

  /// The portrait image's thumbnail, null to keep the Stash cover.
  final String? url;

  @override
  bool operator ==(Object other) =>
      other is GalleryCoverChoice &&
      other.pending == pending &&
      other.url == url;

  @override
  int get hashCode => Object.hash(pending, url);
}

/// Batched fetch used by the picker: gallery id -> thumbnail (null: none
/// portrait); null overall: failed.
typedef GalleryCoverFetch = Future<Map<String, String?>?> Function(
  List<GalleryCoverPick> picks,
);

final Expando<GalleryCoverPicker> _pickers = Expando<GalleryCoverPicker>(
  'gallery cover pickers',
);

class GalleryCoverPicker {
  GalleryCoverPicker({
    required this.serverId,
    required this.fetch,
    this.cap = galleryCoverCap,
    JsonSnapshotStore? store,
    int Function()? nowMs,
    this.writeDelay = galleryCoverWriteDelay,
    this.holdTraffic,
  }) : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch) {
    if (store != null) bind(store);
  }

  /// The picker of [session], one per session (sources and cards share it).
  /// With a [store] it is bound to it (once, whoever asks first), so every
  /// path remembers and reuses picks across launches.
  static GalleryCoverPicker of(
    ServerSession session, {
    JsonSnapshotStore? store,
  }) {
    final GalleryCoverPicker picker = _pickers[session] ??= GalleryCoverPicker(
      serverId: session.server.id,
      fetch: (List<GalleryCoverPick> p) => loadGalleryCoverBatch(session, p),
      holdTraffic: session.foregroundTraffic.hold,
    );
    if (store != null) picker.bind(store);
    return picker;
  }

  static const int maxEntries = 3000;
  static const int maxInFlight = 2;
  static const int maxQueue = 256;

  final String serverId;
  final GalleryCoverFetch fetch;
  final Duration cap;

  /// Counts one wait of the user's as foreground traffic until the returned
  /// function is called (the session's [ForegroundTraffic.hold]). Used when
  /// a card joins a pick that a background batch is already reading.
  final void Function() Function()? holdTraffic;

  /// Quiet time before a changed answer map is written.
  final Duration writeDelay;
  final int Function() _nowMs;

  /// Answers, oldest first: key -> thumbnail URL, empty for "keep the
  /// cover".
  final LinkedHashMap<String, String> _resolved =
      LinkedHashMap<String, String>();

  /// Cards that gave up waiting (or whose read failed): they keep the
  /// cover for the session. Bounded like [_resolved].
  final LinkedHashSet<String> _kept = LinkedHashSet<String>();

  final Queue<GalleryCoverPick> _queue = Queue<GalleryCoverPick>();
  final Map<String, int> _since = <String, int>{};
  final Map<String, Completer<void>> _waiters = <String, Completer<void>>{};
  /// Keys asked only from background traffic (the Home chip prefetch). A
  /// batch is read as background traffic only when every pick in it is
  /// one of these; any card that asks for the same pick makes it the
  /// user's. The traffic class is chosen per batch, never inherited from
  /// the zone of whoever happened to start the pump.
  final Set<String> _background = <String>{};

  /// Keys in a batch that was started as background traffic and has not
  /// answered yet.
  final Set<String> _flightBackground = <String>{};
  int _inFlight = 0;
  bool _pumpScheduled = false;

  JsonSnapshotStore? _store;
  Future<void> _loaded = Future<void>.value();
  Future<void> _writing = Future<void>.value();
  bool _dirty = false;
  Timer? _timer;

  /// Starts remembering picks in [store] (once): reads what an earlier
  /// launch saved; answers learned meanwhile win.
  void bind(JsonSnapshotStore store) {
    if (_store != null) return;
    _store = store;
    _loaded = () async {
      Object? raw;
      try {
        raw = await store.read(galleryCoverStoreName, serverId);
      } on Object {
        return;
      }
      final Object? e = raw is Map ? raw['e'] : null;
      if (e is! Map) return;
      final LinkedHashMap<String, String> merged =
          LinkedHashMap<String, String>();
      e.forEach((Object? k, Object? v) {
        if (k is String && v is String) merged[k] = v;
      });
      merged.addAll(_resolved);
      _resolved
        ..clear()
        ..addAll(merged);
      _trim();
      for (final String key in _waiters.keys.toList()) {
        if (_resolved.containsKey(key)) _settleKey(key);
      }
    }();
  }

  /// Completes when the remembered picks are read.
  Future<void> get ready => _loaded;

  /// What [pick]'s card draws now.
  GalleryCoverChoice peek(GalleryCoverPick pick) {
    final String key = pick.key;
    if (_kept.contains(key)) return GalleryCoverChoice.keep;
    final String? r = _resolved[key];
    if (r == null) return GalleryCoverChoice.waiting;
    return r.isEmpty ? GalleryCoverChoice.keep : GalleryCoverChoice.picked(r);
  }

  /// Time a card may still wait for [pick] (zero: decide now).
  Duration remaining(GalleryCoverPick pick) {
    final int? since = _since[pick.key];
    if (since == null) return cap;
    final int left = cap.inMilliseconds - (_nowMs() - since);
    return Duration(milliseconds: left < 0 ? 0 : left);
  }

  /// The card gave up waiting for [pick] (or its read failed): it keeps
  /// the Stash cover for the session, whatever arrives later.
  void giveUp(GalleryCoverPick pick) {
    final String key = pick.key;
    if (_resolved.containsKey(key) || _kept.contains(key)) return;
    _kept.add(key);
    while (_kept.length > maxEntries) {
      _kept.remove(_kept.first);
    }
  }

  /// Asks for [picks] (only landscape-cover galleries have one). [urgent]
  /// puts them at the queue front (visible cards). Completes when each one
  /// is answered or its read failed.
  Future<void> request(
    Iterable<GalleryCoverPick> picks, {
    bool urgent = false,
  }) {
    final List<Future<void>> waits = <Future<void>>[];
    final List<GalleryCoverPick> fresh = <GalleryCoverPick>[];
    final bool background = isBackgroundTraffic;
    for (final GalleryCoverPick p in picks) {
      final String key = p.key;
      if (_resolved.containsKey(key) || _kept.contains(key)) continue;
      final Completer<void>? w = _waiters[key];
      if (w != null) {
        if (!background) {
          _background.remove(key);
          // The card waits on a read that is not counted as the user's:
          // count the wait until the key settles.
          if (_flightBackground.contains(key) && holdTraffic != null) {
            final void Function() release = holdTraffic!();
            unawaited(w.future.whenComplete(release));
          }
        }
        waits.add(w.future);
        continue;
      }
      if (background) _background.add(key);
      final Completer<void> c = Completer<void>();
      _waiters[key] = c;
      _since[key] = _nowMs();
      waits.add(c.future);
      fresh.add(p);
    }
    if (fresh.isNotEmpty) {
      if (urgent) {
        for (final GalleryCoverPick p in fresh.reversed) {
          _queue.addFirst(p);
        }
      } else {
        _queue.addAll(fresh);
      }
      while (_queue.length > maxQueue) {
        final GalleryCoverPick dropped = _queue.removeLast();
        _settleKey(dropped.key);
        _since.remove(dropped.key);
      }
      _schedulePump();
    }
    return waits.isEmpty ? Future<void>.value() : Future.wait(waits);
  }

  /// Source hook: asks for [picks] and waits for them, at most [cap], so
  /// the page is drawn with its covers decided. Never throws, never fails
  /// the page.
  Future<void> settle(Iterable<GalleryCoverPick> picks) async {
    final List<GalleryCoverPick> list = picks.toList();
    if (list.isEmpty) return;
    try {
      // request() may complete with a List (Future.wait); map it to void
      // first, or timeout()'s void onTimeout fails its type check at once
      // and the page is published without waiting.
      await request(list).then((_) {}).timeout(cap, onTimeout: () {});
    } on Object {
      // A page never fails over a cover.
    }
  }

  /// The answer for [pick] as a future (null: keep the cover). Asks first.
  Future<String?> resolve(GalleryCoverPick pick) async {
    await request(<GalleryCoverPick>[pick], urgent: true);
    final String? r = _resolved[pick.key];
    return r == null || r.isEmpty ? null : r;
  }

  /// Completes when [pick] is answered or its read failed.
  Future<void> whenSettled(GalleryCoverPick pick) =>
      _waiters[pick.key]?.future ?? Future<void>.value();

  void _schedulePump() {
    if (_pumpScheduled) return;
    _pumpScheduled = true;
    scheduleMicrotask(() async {
      _pumpScheduled = false;
      await _loaded;
      _pump();
    });
  }

  void _pump() {
    while (_inFlight < maxInFlight && _queue.isNotEmpty) {
      final List<GalleryCoverPick> batch = <GalleryCoverPick>[];
      final Set<String> ids = <String>{};
      final List<GalleryCoverPick> later = <GalleryCoverPick>[];
      while (_queue.isNotEmpty && batch.length < galleryCoverBatchSize) {
        final GalleryCoverPick p = _queue.removeFirst();
        if (_resolved.containsKey(p.key)) {
          _settleKey(p.key);
        } else if (ids.add(p.galleryId)) {
          batch.add(p);
        } else {
          // The same gallery with another cover identity: a later batch.
          later.add(p);
        }
      }
      _queue.addAll(later);
      if (batch.isEmpty) {
        if (later.isEmpty) continue;
        break;
      }
      _inFlight++;
      final bool background = batch.every(
        (GalleryCoverPick p) => _background.contains(p.key),
      );
      if (background) {
        for (final GalleryCoverPick p in batch) {
          _flightBackground.add(p.key);
        }
      }
      unawaited(
        background
            ? runAsBackgroundTraffic(() => _run(batch))
            : runAsForegroundTraffic(() => _run(batch)),
      );
    }
  }

  Future<void> _run(List<GalleryCoverPick> batch) async {
    Map<String, String?>? answer;
    try {
      answer = await fetch(batch);
    } on Object {
      answer = null;
    }
    _inFlight--;
    bool learned = false;
    for (final GalleryCoverPick p in batch) {
      // A key already answered (remembered, or by an earlier read) keeps its
      // answer: a card never changes its picture after scroll-away-and-back.
      if (answer != null &&
          answer.containsKey(p.galleryId) &&
          !_resolved.containsKey(p.key)) {
        _resolved[p.key] = answer[p.galleryId] ?? '';
        learned = true;
      }
      _since.remove(p.key);
      _settleKey(p.key);
    }
    if (learned) {
      _trim();
      _persist();
    }
    _pump();
  }

  void _settleKey(String key) {
    _background.remove(key);
    _flightBackground.remove(key);
    final Completer<void>? c = _waiters.remove(key);
    if (c != null && !c.isCompleted) c.complete();
  }

  void _trim() {
    while (_resolved.length > maxEntries) {
      _resolved.remove(_resolved.keys.first);
    }
  }

  void _persist() {
    if (_store == null) return;
    _dirty = true;
    _timer ??= Timer(writeDelay, () {
      _timer = null;
      _startWrite();
    });
  }

  /// Writes the answers now if any changed (the provider's dispose, a
  /// pause); completes when everything reached the store.
  Future<void> flush() {
    _timer?.cancel();
    _timer = null;
    if (_dirty) _startWrite();
    return _writing;
  }

  void _startWrite() {
    final JsonSnapshotStore? store = _store;
    if (store == null) return;
    _writing = _writing.then((_) async {
      if (!_dirty) return;
      _dirty = false;
      try {
        final Map<String, String> copy = Map<String, String>.of(_resolved);
        await queueSnapshotWrite(
          store,
          galleryCoverStoreName,
          serverId,
          () async {
            final Object json = copy.length >= galleryCoverEncodeOffThread
                ? EncodedJson(await compute(_encodePicks, copy))
                : <String, Object>{'v': 1, 'e': copy};
            await store.write(galleryCoverStoreName, serverId, json);
          },
        );
      } on Object {
        // Only a head start for the next launch.
      }
    });
  }

  /// Everything written so far reached the store (tests).
  @visibleForTesting
  Future<void> get debugWritten => flush();

  @visibleForTesting
  int get debugResolvedCount => _resolved.length;
}
