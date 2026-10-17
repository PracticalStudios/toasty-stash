// R1: the per-server queues of likes and state edits (For you edits, Meh,
// the Feed's likes and own changes) whose saved state could not be read
// retry on their own, not only when something else happens (a new like or
// edit, a Feed open, a server switch):
//  - a one-shot timer every [FeedQueueRetry.every] while the active server
//    has anything queued, at most [FeedQueueRetry.maxTries] times in a row
//    (counted again once the queue was emptied, or the app comes back);
//  - a try when the app is paused (it may be closed next; the queues are
//    kept on the device too, D242) and when it is resumed.
// Nothing runs while the queues are empty: no timer, no lifecycle listener.
import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart' show activeServerProvider;
import '../../foryou/state/foryou_feedback.dart';
import 'feed_likes.dart';
import 'feed_pending_queues.dart';
import 'feed_providers.dart';

class FeedQueueRetry {
  FeedQueueRetry(this._ref, this._queues);

  final Ref _ref;
  final FeedPendingQueues _queues;

  static const Duration every = Duration(seconds: 5);
  static const int maxTries = 20;

  Timer? _timer;
  int _tries = 0;
  bool _draining = false;
  bool _disposed = false;
  AppLifecycleListener? _life;
  bool _lifeTried = false;
  bool _serverListened = false;

  String get _server => _ref.read(activeServerProvider)?.id ?? '';

  /// Something was queued: arm the timer (unless this run of tries is used
  /// up) and listen to the app's lifecycle.
  void queued() {
    if (_disposed) return;
    _listenLifecycle();
    // Not inside a provider's life-cycle (a Feed's teardown queues too).
    if (!_serverListened) scheduleMicrotask(_listenServer);
    _arm();
  }

  /// Q5: back on a server whose queue is not empty (its read failed before
  /// the switch), the tries start again for it.
  void _listenServer() {
    if (_serverListened || _disposed) return;
    _serverListened = true;
    try {
      _listenServerNow();
    } catch (_) {
      _serverListened = false; // the holder is going away
    }
  }

  void _listenServerNow() {
    _ref.listen<String?>(activeServerProvider.select((s) => s?.id), (
      String? _,
      String? id,
    ) {
      if (id != null && _queues.hasAny(id)) {
        _tries = 0;
        queued();
      }
    });
  }

  void _arm() {
    if (_disposed || _timer?.isActive == true || _tries >= maxTries) return;
    _timer = Timer(every, () {
      _tries++;
      unawaited(drain());
    });
  }

  void _listenLifecycle() {
    if (_lifeTried) return;
    _lifeTried = true;
    try {
      _life = AppLifecycleListener(
        onPause: () => unawaited(drain()),
        onResume: () {
          _tries = 0;
          unawaited(drain());
        },
      );
    } catch (_) {
      _life = null; // no widgets binding (plain unit tests)
    }
  }

  /// One try for the active server: handed to the running Feed (it owns the
  /// saved state), else written by the For you writer.
  Future<void> drain() async {
    if (_disposed || _draining) return;
    final String sid = _server;
    if (sid.isEmpty || (_queues.isReady(sid) && !_queues.hasAny(sid))) {
      _tries = 0;
      return;
    }
    _draining = true;
    try {
      // D242: what was kept on the device goes first (older).
      if (!_queues.isReady(sid)) {
        await _queues.ready(sid);
        if (_disposed || sid != _server || !_queues.hasAny(sid)) {
          _tries = 0;
          return;
        }
      }
      final FeedLikeSink? likes = _ref.read(feedLikeSinkProvider).sink;
      final ForYouStateSink? edits = _ref.read(forYouStateSinkProvider).sink;
      if (likes != null && edits != null) {
        // Held for the Feed: off the device once one save has them all.
        edits.editsFromElsewhere(_queues.takeEdits(sid, holder: edits));
      } else {
        await _ref
            .read(forYouStateWriterProvider)
            .retryQueued(_ref.read(feedIndexStoreProvider.future));
      }
    } catch (_) {
      // Kept queued; the next try or the next action retries.
    } finally {
      _draining = false;
    }
    if (_disposed) return;
    if (_queues.hasAny(_server)) {
      _arm();
    } else {
      _tries = 0;
    }
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _life?.dispose();
  }
}
