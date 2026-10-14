/// The watch page's scrub-preview sprites, loaded lazily (D71.5 r3 B3,
/// D84.12: the video's first seconds get the bandwidth).
///
/// The sprite VTT and sheet (0.4-2 MB) used to download with plain relay
/// GETs next to the video start, on every open, although most sessions
/// never scrub. Now [SpriteLoad] starts them on the first scrub or
/// [SpriteLoad.afterReady] after the video is ready, whichever comes
/// first, and [spriteFetchVia] reads them through the session image
/// loader: background priority (behind the images on screen), one request
/// per URL, and the 200 MB image disk cache, so a reopen of the scene
/// (Back and reopen, Up next hopping, the mini player expanding) fetches
/// nothing. A scene change cancels a load still running.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/result.dart';
import '../../../data/media/session_images.dart';
import '../service/player_types.dart';
import '../service/sprite_scrubber.dart';

export '../../../data/media/session_images.dart'
    show ImageFetchCancel, SessionImageLoader;
export '../service/sprite_scrubber.dart';

/// Fetches sprite files through [loader] (disk cache, background priority
/// unless [priority] says otherwise); [cancel] gives the download up.
Future<Result<Uint8List>> Function(Uri url) spriteFetchVia(
  SessionImageLoader loader, {
  required ImageFetchCancel cancel,
  ImageFetchPriority priority = ImageFetchPriority.background,
}) => (Uri url) async {
  try {
    return Ok<Uint8List>(
      await loader.fetch(url, priority: priority, cancel: cancel),
    );
  } on ImageFetchCancelled {
    return const Err<Uint8List>(CancelledFailure());
  } catch (e) {
    return Err<Uint8List>(
      MediaSourceFailure('Scrubber file could not be fetched', e.runtimeType),
    );
  }
};

/// One page's scrubber: armed per scene, loaded once (see library).
class SpriteLoad {
  SpriteLoad({this.afterReady = const Duration(seconds: 2)});

  /// Wait after the video is ready before the sprites load.
  final Duration afterReady;

  /// The loaded scrubber, or null.
  SpriteScrubber? value;

  /// Loads started (tests, diagnostics).
  int loads = 0;

  Future<void> Function(ImageFetchCancel cancel)? _load;
  ValueListenable<PlayerSnapshot>? _state;
  Timer? _timer;
  ImageFetchCancel? _cancel;

  /// Whether a load waits for its moment.
  bool get armed => _load != null;

  /// Loads with [load] once the player behind [state] has been ready for
  /// [afterReady], or at [fire]. Replaces a load armed before.
  void arm(
    ValueListenable<PlayerSnapshot> state,
    Future<void> Function(ImageFetchCancel cancel) load,
  ) {
    _disarm();
    _cancel?.cancel();
    _cancel = null;
    _load = load;
    _state = state..addListener(_check);
    _check();
  }

  void _check() {
    final ValueListenable<PlayerSnapshot>? s = _state;
    if (s == null || _timer != null || !s.value.isReady) return;
    _timer = Timer(afterReady, fire);
  }

  /// Loads now (the first scrub), if armed.
  void fire() {
    final Future<void> Function(ImageFetchCancel cancel)? load = _load;
    if (load == null) return;
    _disarm();
    final ImageFetchCancel c = _cancel = ImageFetchCancel();
    loads++;
    unawaited(load(c));
  }

  void _disarm() {
    _timer?.cancel();
    _timer = null;
    _state?.removeListener(_check);
    _state = null;
    _load = null;
  }

  /// Another scene or the page closing: nothing pending, a running load
  /// cancelled, the loaded scrubber released.
  void clear() {
    _disarm();
    _cancel?.cancel();
    _cancel = null;
    value?.dispose();
    value = null;
  }
}
