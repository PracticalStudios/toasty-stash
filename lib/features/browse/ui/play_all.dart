/// "Play all" and "Play from here" (D260): a list of videos plays in its
/// own order, every video from the beginning, and stops after the last one.
/// Up next is that list (the player reads it a page at a time as it plays,
/// like a playlist), never For you.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/router/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../player/ui/player_launch.dart';
import '../../player/upnext/list_up_next.dart';
import '../../playlists/state/playlist_playback.dart';
import '../data/browse_play_list.dart';
import '../data/browse_source.dart';
import 'scene_card_actions.dart';

/// The Play all button whose list is still being read (its working sign),
/// once that takes [_PlayTaps.slow]. The value is the `button` given to
/// [playSceneList]; null while nothing is read, or nothing that long.
final NotifierProvider<PlayAllWaiting, Object?> playAllWaitingProvider =
    NotifierProvider<PlayAllWaiting, Object?>(PlayAllWaiting.new);

class PlayAllWaiting extends Notifier<Object?> {
  @override
  Object? build() => null;

  void show(Object? button) => state = button;
}

/// The one tap that may still be reading its list.
final Provider<_PlayTaps> _playTapsProvider = Provider<_PlayTaps>((Ref ref) {
  final _PlayTaps taps = _PlayTaps(ref);
  ref.onDispose(taps.drop);
  return taps;
});

class _PlayTaps {
  _PlayTaps(this._ref);

  static const Duration slow = Duration(milliseconds: 300);

  final Ref _ref;
  _PlayTap? _waiting;

  /// Whether this very tap is already waiting and would still start.
  bool isWaiting(Object button, int? index) {
    final _PlayTap? t = _waiting;
    return t != null &&
        t.button == button &&
        t.index == index &&
        t.stillThere();
  }

  /// Waits for [button]'s list; [stillThere] says whether the user still is
  /// where the tap was. Opening another page ends the wait.
  _PlayTap begin(
    Object button,
    int? index,
    Listenable? router,
    bool Function() stillThere,
  ) {
    drop();
    final _PlayTap tap = _PlayTap(button, index, router, stillThere);
    _waiting = tap;
    router?.addListener(drop);
    tap.sign = Timer(slow, () {
      if (stillThere()) {
        _ref.read(playAllWaitingProvider.notifier).show(button);
      }
    });
    return tap;
  }

  /// Ends [tap]'s wait: true when it may still start.
  bool end(_PlayTap tap) {
    if (!identical(_waiting, tap)) return false;
    final bool start = tap.stillThere();
    drop();
    return start;
  }

  /// Nothing waits any more: what was waiting does not start.
  void drop() {
    final _PlayTap? t = _waiting;
    if (t == null) return;
    _waiting = null;
    t.sign?.cancel();
    t.router?.removeListener(drop);
    // Later: a route change can be reported while widgets are building.
    scheduleMicrotask(() {
      if (_ref.mounted && _waiting == null) {
        _ref.read(playAllWaitingProvider.notifier).show(null);
      }
    });
  }
}

class _PlayTap {
  _PlayTap(this.button, this.index, this.router, this.stillThere);

  final Object button;
  final int? index;
  final Listenable? router;
  final bool Function() stillThere;
  Timer? sign;
}

/// Whether [route], and every page it sits in, is still the one on top:
/// nothing was opened over it.
bool _onTop(ModalRoute<Object?>? route) {
  while (route != null) {
    if (!route.isActive || !route.isCurrent) return false;
    final NavigatorState? nav = route.navigator;
    route = nav == null || !nav.mounted ? null : ModalRoute.of(nav.context);
  }
  return true;
}

/// Plays [list], named [name]: all of it, or from position [index] on
/// ("Play from here"). [sceneId] is the video there when the screen has it;
/// else it is read first, for at most [SceneCardActions.handoffTimeout].
///
/// A list that playing changes (watched filters and sorts) is read whole
/// first, ids only, one request: every video in it now plays once.
///
/// While something is read, [button] (the list's Play all) shows the working
/// sign, and the video starts only if the user has not moved on: the same
/// page on top, nothing opened, no other Play all or "Play from here", the
/// same server and [unchanged] still true. Else the tap is dropped.
Future<void> playSceneList(
  BuildContext context, {
  required BrowsePlayListSource list,
  required String name,
  required Object button,
  bool Function()? unchanged,
  int? index,
  String? sceneId,
}) async {
  final ProviderContainer ref = ProviderScope.containerOf(
    context,
    listen: false,
  );
  final _PlayTaps taps = ref.read(_playTapsProvider);
  if (taps.isWaiting(button, index)) return; // A second tap on it.
  taps.drop();
  final ModalRoute<Object?>? route = ModalRoute.of(context);
  final Map<String, dynamic> find = list.paged.findFilterFor(1);
  SceneListQuery query = SceneListQuery(
    sort: find['sort'] as String?,
    direction: find['direction'] as String?,
    q: find['q'] as String?,
    filter: list.filter,
  );
  final SceneListIds? readIds = query.changesWhilePlaying
      ? ref.read(sceneListIdsProvider)
      : null;
  String? first = sceneId;
  int position = index ?? 0;
  int total = list.total;
  _PlayTap? tap;
  if (readIds != null || first == null) {
    final BrowseSource? server = ref.read(browseSourceProvider);
    tap = taps.begin(
      button,
      index,
      GoRouter.maybeOf(context)?.routerDelegate,
      () =>
          identical(ref.read(browseSourceProvider), server) &&
          _onTop(route) &&
          (unchanged?.call() ?? true),
    );
  }
  if (readIds != null) {
    final List<String> ids =
        (await readIds(query, list.total)).valueOrNull?.toList() ?? <String>[];
    if (ids.isEmpty) {
      first = null;
    } else {
      if (index == null) {
        // The first card on screen starts while it is still in the list;
        // the others keep their order.
        if (first != null && ids.remove(first)) ids.insert(0, first);
        first = ids.first;
      } else {
        first ??= index < ids.length ? ids[index] : ids.last;
        if (!ids.contains(first)) {
          // No longer in the list on the server: it still plays first.
          ids.insert(index.clamp(0, ids.length), first);
        }
        position = ids.indexOf(first);
      }
      total = ids.length;
      query = SceneListQuery(
        sort: query.sort,
        direction: query.direction,
        q: query.q,
        filter: query.filter,
        ids: ids,
      );
    }
  } else if (first == null) {
    try {
      final List<String> ids = await list
          .idsAt(position, 1)
          .timeout(SceneCardActions.handoffTimeout);
      first = ids.isEmpty ? null : ids.first;
    } on Object {
      first = null; // Slow or failed read: say so (below).
    }
  }
  if (tap != null && !taps.end(tap)) return;
  // A card scrolled away while its list was read: its page still stands.
  final BuildContext? shown = context.mounted ? context : route?.subtreeContext;
  if (shown == null || !shown.mounted) return;
  if (first == null) {
    showStashToast(
      shown,
      message: AppLocalizations.of(shown).browsePlayAllFailed,
    );
    return;
  }
  if (!claimPlayerLaunch(shown, first)) return;
  final PlaylistPlayRequest request = PlaylistPlayRequest(
    listId: '',
    name: name,
    sceneId: first,
    position: position,
    total: total,
    list: query,
  );
  final PlaylistPlayRequests requests = ref.read(
    playlistPlayRequestProvider.notifier,
  );
  // A page of its own, from 0:00 (also over the mini player on this video);
  // recorded only when that page is pushed.
  ref
      .read(navIntentsProvider)
      .push(
        AppRoutes.playerScene(first, askResume: true),
        onNewPage: () => requests.request(request),
      );
}
