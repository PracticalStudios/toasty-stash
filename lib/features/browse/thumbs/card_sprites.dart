/// Sprite frames for cards (D54.1 scrub), from the same Stash sprite
/// sheet + VTT the player's seek preview uses, loaded with the same
/// loader ([loadSpriteScrubber]) through the session relay's key-scoped
/// fetch.
///
/// Memory: the encoded sheets of the last [CardSprites.maxSheets] videos
/// (a Stash sheet is 1440 × 810 JPEG, ≈ 0.1–0.4 MB), decoded sheets only
/// while a finger scrubs (4.5 MB each, owned by the scrub).
library;

import 'dart:async';
import 'dart:collection';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../ui/media/media_card_scrub.dart';
import '../../player/relay/media_relay.dart';
import '../../player/service/player_providers.dart';
import '../../player/service/sprite_scrubber.dart';

/// Decoded frames of one video for a scrub. Owns its sheets.
class SpriteCardFrames implements CardFrames {
  SpriteCardFrames(this.cues, this.sheets) : assert(cues.isNotEmpty);

  final List<SpriteCue> cues;
  final Map<Uri, ui.Image> sheets;
  bool _disposed = false;

  @override
  int get count => cues.length;

  @override
  Duration get duration => cues.last.end;

  @override
  double get aspect {
    final Rect r = cues.first.rect;
    return r.height <= 0 ? 16 / 9 : r.width / r.height;
  }

  /// The cue covering [at]: the last one starting at or before it
  /// (binary search, O(log n)); before the first, the first.
  @override
  int indexAt(Duration at) {
    int lo = 0, hi = cues.length - 1, found = 0;
    while (lo <= hi) {
      final int mid = (lo + hi) >> 1;
      if (cues[mid].start <= at) {
        found = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return found;
  }

  @override
  void paint(Canvas canvas, Rect dst, int index) {
    if (_disposed || index < 0 || index >= cues.length) return;
    final SpriteCue cue = cues[index];
    final ui.Image? sheet = sheets[cue.sheet];
    if (sheet == null) return;
    canvas.drawImageRect(
      sheet,
      _inner(cue.rect),
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final ui.Image i in sheets.values) {
      i.dispose();
    }
    sheets.clear();
  }
}

/// Half a pixel in from the tile edge so filtering never samples the
/// neighbouring tile (as the player's preview does).
Rect _inner(Rect r) => r.width > 1 && r.height > 1 ? r.deflate(0.5) : r;

Future<ui.Image> _decode(Uint8List bytes) async {
  final ui.Codec codec = await ui.instantiateImageCodec(bytes);
  try {
    final ui.FrameInfo f = await codec.getNextFrame();
    return f.image;
  } finally {
    codec.dispose();
  }
}

/// Session-scoped cache of card sprite data.
class CardSprites {
  CardSprites({required this.fetch, this.maxSheets = 8});

  /// Key-scoped fetch of the session relay.
  final Future<Result<Uint8List>> Function(Uri url) fetch;

  /// Videos whose encoded sheets are kept.
  final int maxSheets;

  final LinkedHashMap<Uri, SpriteScrubber> _loaded =
      LinkedHashMap<Uri, SpriteScrubber>();
  final Map<Uri, Future<SpriteScrubber?>> _loading =
      <Uri, Future<SpriteScrubber?>>{};
  bool _disposed = false;

  /// Sheets fetched so far (tests, diagnostics).
  int fetches = 0;

  /// Whether [vtt]'s sheets are in memory (no network needed).
  bool isLoaded(Uri vtt) => _loaded.containsKey(vtt);

  Future<SpriteScrubber?> _scrubber(Uri vtt) {
    final SpriteScrubber? hit = _loaded.remove(vtt);
    if (hit != null) {
      _loaded[vtt] = hit;
      return Future<SpriteScrubber?>.value(hit);
    }
    return _loading[vtt] ??= () async {
      fetches++;
      final Result<SpriteScrubber> r = await loadSpriteScrubber(fetch, vtt);
      _loading.remove(vtt);
      final SpriteScrubber? s = r.valueOrNull;
      if (s == null || _disposed) return null;
      _loaded[vtt] = s;
      while (_loaded.length > maxSheets) {
        _loaded.remove(_loaded.keys.first);
      }
      return s;
    }();
  }

  /// Every frame of [vtt], decoded, for a scrub; the caller owns the
  /// result. Null when the video has no sprites or they did not load.
  Future<CardFrames?> frames(Uri vtt) async {
    final SpriteScrubber? s = await _scrubber(vtt);
    if (s == null || _disposed) return null;
    final Map<Uri, ui.Image> sheets = <Uri, ui.Image>{};
    try {
      for (final MapEntry<Uri, Uint8List> e in s.sheets.entries) {
        sheets[e.key] = await _decode(e.value);
      }
    } on Object {
      for (final ui.Image i in sheets.values) {
        i.dispose();
      }
      return null;
    }
    return SpriteCardFrames(s.cues, sheets);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _loaded.clear();
  }
}

/// The session's card sprites, or null without a session relay.
final Provider<CardSprites?> cardSpritesProvider = Provider<CardSprites?>((
  Ref ref,
) {
  final MediaRelay? relay = ref.watch(mediaRelayProvider).value;
  if (relay == null) return null;
  final CardSprites sprites = CardSprites(fetch: (Uri u) => relay.fetch(u));
  ref.onDispose(sprites.dispose);
  return sprites;
});
