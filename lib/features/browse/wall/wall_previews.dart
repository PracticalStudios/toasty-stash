/// Muted preview clips of the wall view (C3): a tile plays its clip while
/// hovered (mouse) or after a long-press (touch), looping and silent.
///
/// Players come from the app's [PlayerService] factory through a
/// [PlayerPool], like the Feed's previews, and never exceed the device's
/// native-player limit (ADR-08) or [WallPreviews.maxPlayers]. One tile
/// plays at a time; the last one stays prepared (paused) so going back to
/// it is instant, and the pool drops the least recently used beyond the
/// cap. Everything is released when the wall leaves the screen.
///
/// Memory: at most [WallPreviews.players] player services (each at most
/// one native player). Every start is O(1) player work.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../player/service/player_pool.dart';
import '../../player/service/player_providers.dart';
import '../../player/service/player_service.dart';
import '../model/browse_item.dart';

/// Player factory for wall previews (the session's; tests override it).
final FutureProvider<PlayerService Function()?> wallPlayerFactoryProvider =
    FutureProvider<PlayerService Function()?>(
      (Ref ref) =>
          ref.watch(previewPlayerServiceFactoryProviderNoFocus.future),
    );

/// Native players the wall may hold: the device-class limit shared with
/// every player (ADR-08); unknown device → low.
final Provider<int> wallPlayerLimitProvider = Provider<int>((Ref ref) {
  final DeviceClass device =
      ref.watch(deviceClassProvider).value ?? DeviceClass.low;
  return device.liveControllerCap;
});

/// The clip a wall tile previews, or null (images, galleries).
String? wallPreviewUrl(BrowseItem item) {
  final String? url = item.previewVideoUrl;
  return url == null || url.isEmpty ? null : url;
}

class WallPreviews {
  WallPreviews({required PlayerService Function() create, required int limit})
    : players = limit.clamp(1, maxPlayers) {
    pool = PlayerPool(liveCap: players, create: create, preloadDepth: 0);
  }

  /// Most preview players, whatever the device allows: one playing and
  /// the previous one kept paused.
  static const int maxPlayers = 2;

  /// Players this wall may hold (device limit, at most [maxPlayers]).
  final int players;
  late final PlayerPool pool;

  /// The tile playing, or null.
  final ValueNotifier<String?> active = ValueNotifier<String?>(null);
  bool _disposed = false;

  /// Live player services (tests, diagnostics).
  int get liveCount => pool.liveCount;

  /// The player of the tile playing now ([id]), or null.
  PlayerService? playerOf(String id) =>
      active.value == id ? pool.peek(id) : null;

  /// Plays [url] muted and looping on tile [id]; the tile playing before
  /// pauses.
  Future<void> start(String id, String url) async {
    if (_disposed || active.value == id) return;
    final String? before = active.value;
    if (before != null) unawaited(pool.peek(before)?.pause());
    pool.currentId = id;
    final bool prepared = pool.peek(id) != null;
    final PlayerService svc = pool.acquire(id);
    active.value = id;
    if (prepared) {
      await svc.play();
      return;
    }
    if (svc is PlayerVolumeControl) {
      await (svc as PlayerVolumeControl).setVolume(0);
    }
    await svc.setLooping(true);
    if (_disposed || active.value != id) return;
    await svc.open(PlayerOpenRequest.directUrl(id: id, url: url));
    // Another tile took over while this one was opening.
    if (!_disposed && active.value != id) await svc.pause();
  }

  /// Stops tile [id] if it is the one playing (pointer left it).
  void stop(String id) {
    if (_disposed || active.value != id) return;
    unawaited(pool.peek(id)?.pause());
    active.value = null;
  }

  /// The app is back: the tile playing goes on (one that opened while the
  /// app was away was held).
  void resume() {
    final String? id = active.value;
    if (!_disposed && id != null) unawaited(pool.peek(id)?.play());
  }

  /// Every preview player released (wall hidden, a tile opened, app in
  /// the background).
  void releaseAll() {
    if (_disposed) return;
    active.value = null;
    for (final String id in pool.liveIds) {
      unawaited(pool.release(id));
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    active.dispose();
    unawaited(pool.dispose());
  }
}

/// Gives the wall's tiles their [WallPreviews]. Owns it: created when a
/// player factory is available and the scope is [enabled], released
/// while the wall is not on screen (ticker mode off: another tab or a
/// covering route) or the app is in the background, disposed when
/// disabled or removed. Disabled, it provides nothing and touches no
/// player provider, so a grid or list pays nothing for it.
class WallPreviewScope extends ConsumerStatefulWidget {
  const WallPreviewScope({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  /// The previews of the enclosing wall, or null (no player available).
  static WallPreviews? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_WallPreviewsInherited>()
      ?.previews;

  @override
  ConsumerState<WallPreviewScope> createState() => _WallPreviewScopeState();
}

class _WallPreviewScopeState extends ConsumerState<WallPreviewScope> {
  WallPreviews? _previews;
  PlayerService Function()? _factory;
  ValueListenable<TickerModeData>? _ticker;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _previews?.releaseAll(),
      onResume: () => _previews?.resume(),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ValueListenable<TickerModeData> ticker = TickerMode.getValuesNotifier(
      context,
    );
    if (!identical(ticker, _ticker)) {
      _ticker?.removeListener(_onTicker);
      _ticker = ticker..addListener(_onTicker);
    }
  }

  void _onTicker() {
    if (!(_ticker?.value.enabled ?? true)) _previews?.releaseAll();
  }

  @override
  void dispose() {
    _ticker?.removeListener(_onTicker);
    _lifecycle.dispose();
    _previews?.dispose();
    super.dispose();
  }

  WallPreviews? _ensure() {
    final PlayerService Function()? create = widget.enabled
        ? ref.watch(wallPlayerFactoryProvider).value
        : null;
    if (!identical(create, _factory)) {
      _previews?.dispose();
      _previews = null;
      _factory = create;
    }
    if (_previews == null && create != null) {
      _previews = WallPreviews(
        create: create,
        limit: ref.read(wallPlayerLimitProvider),
      );
    }
    return _previews;
  }

  @override
  Widget build(BuildContext context) =>
      _WallPreviewsInherited(previews: _ensure(), child: widget.child);
}

class _WallPreviewsInherited extends InheritedWidget {
  const _WallPreviewsInherited({required this.previews, required super.child});

  final WallPreviews? previews;

  @override
  bool updateShouldNotify(_WallPreviewsInherited old) =>
      !identical(old.previews, previews);
}
