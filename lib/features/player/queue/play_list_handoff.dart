/// Continuous playback from a list (D27.1; fork `ApplicationContent.kt`
/// 97-119, on by default since bc98c208): playing a scene opened from a
/// list — a Browse or "See all" scene list, or a scene shelf on a detail
/// page — plays that list from that scene's position, with the queue's
/// sliding window of [playlistWindow] ids. D50.1 removed the setting that
/// turned this off (the player has no queue, D45.5; Up next is For you);
/// the queue itself is kept as it was.
///
/// The list opens the scene's detail page; the page's Play then starts the
/// queue. What connects the two is a handoff: the list registers its
/// [PlayListSource] and the scene's position under a short token, the
/// detail location carries the token, and Play looks it up. Only the
/// [maxKept] most recent handoffs are kept; a server switch drops them.
/// Tokens are unique across runs (a random prefix per process), so a
/// detail location restored after process death never matches a handoff
/// registered in the new process (R4-2).
///
/// Memory O(maxKept) handoffs (each list source keeps its own bounded id
/// pages); every call O(1).
library;

import 'dart:collection';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'play_queue_holder.dart';
import 'player_server_scope.dart';

/// A scene opened from a list: the list and the scene's position in it.
class PlayListHandoff {
  const PlayListHandoff({
    required this.source,
    required this.index,
    required this.sceneId,
  });

  final PlayListSource source;
  final int index;
  final String sceneId;
}

/// The handoffs of the active server, by token.
class PlayListHandoffs {
  /// Handoffs kept (least recently registered dropped first).
  static const int maxKept = 16;

  /// Tokens stay unique for the whole run, across server switches.
  static int _seq = 0;

  /// Random per process, so tokens never repeat across runs: 48 random
  /// bits (collision chance about 1 in 2.8e14 per restart).
  static final String _run = _randomPrefix();

  static String _randomPrefix() {
    final Random r = Random.secure();
    final int hi = r.nextInt(1 << 24);
    final int lo = r.nextInt(1 << 24);
    return (hi * (1 << 24) + lo).toRadixString(36);
  }

  /// This process's token prefix (tests compare runs).
  static String get runPrefix => _run;

  final LinkedHashMap<String, PlayListHandoff> _byToken =
      LinkedHashMap<String, PlayListHandoff>();

  /// Registers [sceneId] at [index] of [source]; returns the token the
  /// detail location carries.
  String register(PlayListSource source, int index, String sceneId) {
    final String token = '$_run-${++_seq}';
    _byToken[token] = PlayListHandoff(
      source: source,
      index: index,
      sceneId: sceneId,
    );
    while (_byToken.length > maxKept) {
      _byToken.remove(_byToken.keys.first);
    }
    return token;
  }

  /// The handoff of [token] when it is for [sceneId], else null.
  PlayListHandoff? lookup(String? token, String sceneId) {
    if (token == null) return null;
    final PlayListHandoff? h = _byToken[token];
    return h != null && h.sceneId == sceneId ? h : null;
  }
}

/// Handoffs of the active server (a switch starts empty).
final Provider<PlayListHandoffs> playListHandoffsProvider =
    Provider<PlayListHandoffs>((Ref ref) {
      ref.watch(playbackServerIdProvider);
      return PlayListHandoffs();
    });

/// The list Play would queue for [sceneId] opened with [listToken]: its
/// handoff when the token is known for that scene, else null (the player
/// then plays that scene alone). O(1).
PlayListHandoff? listHandoffToPlay(
  WidgetRef ref,
  String sceneId,
  String? listToken,
) {
  return ref.read(playListHandoffsProvider).lookup(listToken, sceneId);
}

/// Makes [handoff]'s list the queue from the scene's position. Completes
/// once the queue holds the list's window (1–3 page reads of ids) or when
/// it could not be read.
Future<void> queueHandoff(WidgetRef ref, PlayListHandoff handoff) => ref
    .read(playQueueProvider.notifier)
    .playList(handoff.source, handoff.index);
