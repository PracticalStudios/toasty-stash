/// D195: the first-load line under the Home header. While a server's first
/// library copy (the For you index build, D58.3) runs it shows the build's
/// own progress ([FeedIndexProgress], no second model); when that copy
/// finishes it says "ready" for [firstLoadReadyFor], then goes. It never
/// shows again for that server, including the daily update and any later
/// rebuild: a per-server flag ([firstLoadDoneKey]) survives restarts and
/// goes with the server's other preferences when the server is deleted.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../feed/engine/feed_instant_cache.dart' show FeedKeyValueStore;
import '../../feed/state/feed_providers.dart' show feedLocalStoreProvider;
import '../../feed/work/feed_background_build.dart';
import '../../feed/work/feed_background_provider.dart';

/// Per-server preference: the first copy finished (or was already done
/// when this was first looked at); the line never shows again.
const String firstLoadDoneKey = 'feed.firstLoadDone';

/// How long the "ready" line stays (D195 Q4 B: about 5 s).
const Duration firstLoadReadyFor = Duration(seconds: 5);

/// What the line shows: the build's progress, the "ready" moment, or
/// nothing.
class FirstLoadLine {
  const FirstLoadLine({
    this.progress,
    this.ready = false,
    this.copyDone = false,
  });

  static const FirstLoadLine hidden = FirstLoadLine();

  /// The first copy's progress while it runs; null otherwise.
  final FeedIndexProgress? progress;

  /// The first copy just finished.
  final bool ready;

  /// The first copy is done for this server (it finished now, or the
  /// stored flag says so). False while the flag is still being read.
  final bool copyDone;

  bool get building => progress != null;
  bool get visible => building || ready;
}

/// The active server's first-load line; hidden without a server.
final NotifierProvider<FirstLoadLineNotifier, FirstLoadLine>
firstLoadLineProvider = NotifierProvider<FirstLoadLineNotifier, FirstLoadLine>(
  FirstLoadLineNotifier.new,
);

class FirstLoadLineNotifier extends Notifier<FirstLoadLine> {
  Timer? _hide;

  /// Bumped by every build (a server switch): work started for an older
  /// one (a flag read still waiting, a progress event, the 5 s timer)
  /// never touches the newer server's state or flag (review r1 B2:
  /// `ref.mounted` stays true across a rebuild).
  int _gen = 0;

  /// The flag was read (events before that are judged from the latest
  /// progress once it is).
  bool _loaded = false;

  /// Nothing more to show for this server.
  bool _done = false;

  /// The building line was shown in this app session (the "ready" line
  /// only follows a line the user could have seen).
  bool _shown = false;
  FeedKeyValueStore? _store;

  @override
  FirstLoadLine build() {
    final FeedIndexBackground? bg = ref.watch(feedIndexBackgroundProvider);
    _loaded = false;
    _done = false;
    _shown = false;
    _store = null;
    final int gen = ++_gen;
    ref.onDispose(() => _hide?.cancel());
    if (bg == null) return FirstLoadLine.hidden;
    final StreamSubscription<FeedIndexProgress> sub = bg.changes.listen(
      (FeedIndexProgress p) => _on(p, gen),
    );
    ref.onDispose(sub.cancel);
    unawaited(_load(bg, gen));
    return FirstLoadLine.hidden;
  }

  bool _current(int gen) => gen == _gen && ref.mounted;

  Future<void> _load(FeedIndexBackground bg, int gen) async {
    FeedKeyValueStore? store;
    try {
      store = await ref.read(feedLocalStoreProvider.future);
    } catch (_) {
      store = null; // No preferences here: remembered for this run only.
    }
    if (!_current(gen)) return;
    _store = store;
    _loaded = true;
    if (_readDone(store)) {
      _done = true;
      state = const FirstLoadLine(copyDone: true);
      return;
    }
    _on(bg.progress, gen);
  }

  /// The stored flag; a read that fails counts as "not done".
  static bool _readDone(FeedKeyValueStore? store) {
    try {
      return store?.getString(firstLoadDoneKey) != null;
    } catch (_) {
      return false;
    }
  }

  void _on(FeedIndexProgress p, int gen) {
    if (!_loaded || _done || !_current(gen)) return;
    if (p.complete) {
      _done = true;
      try {
        _store?.setString(firstLoadDoneKey, '1');
      } catch (_) {
        // Best effort: remembered for this run only.
      }
      if (!_shown) {
        state = const FirstLoadLine(copyDone: true);
        return;
      }
      state = const FirstLoadLine(ready: true, copyDone: true);
      _hide?.cancel();
      _hide = Timer(firstLoadReadyFor, () {
        if (_current(gen)) state = const FirstLoadLine(copyDone: true);
      });
      return;
    }
    // Idle and unfinished: the status is still being read or the first
    // run has not started; nothing to show yet.
    if (p.phase == FeedBuildPhase.idle) return;
    _shown = true;
    state = FirstLoadLine(progress: p);
  }
}
