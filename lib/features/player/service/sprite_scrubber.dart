/// Sprite scrubber data: the scene's thumbnail VTT (`cue -> sheet#xywh`)
/// plus the sprite sheet bytes, loaded through the key-scoped relay fetch.
library;

import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../core/result.dart';
import 'captions.dart' show parseCueTime;

/// One scrubber tile: time range, sheet URL and the tile rectangle.
@immutable
class SpriteCue {
  const SpriteCue(this.start, this.end, this.sheet, this.rect);
  final Duration start;
  final Duration end;

  /// Upstream sheet URL (resolved against the VTT URL).
  final Uri sheet;
  final Rect rect;

  @override
  bool operator ==(Object other) =>
      other is SpriteCue &&
      other.start == start &&
      other.end == end &&
      other.sheet == sheet &&
      other.rect == rect;

  @override
  int get hashCode => Object.hash(start, end, sheet, rect);

  @override
  String toString() =>
      'SpriteCue(${start.inMilliseconds}-${end.inMilliseconds}ms '
      'xywh=${rect.left.toInt()},${rect.top.toInt()},'
      '${rect.width.toInt()},${rect.height.toInt()})';
}

/// Parses a Stash thumbnail VTT. Cue targets look like
/// `scene_sprite.jpg#xywh=160,0,160,90`; the sheet is resolved against
/// [vttUrl]. Cues without `#xywh=` are skipped.
List<SpriteCue> parseSpriteVtt(String text, Uri vttUrl) {
  final List<SpriteCue> cues = <SpriteCue>[];
  final List<String> lines = text.replaceAll('\r', '').split('\n');
  for (int i = 0; i < lines.length - 1; i++) {
    final String l = lines[i];
    if (!l.contains('-->')) continue;
    final List<String> parts = l.split('-->');
    final Duration? start = parseCueTime(parts[0]);
    final Duration? end = parseCueTime(parts[1].trim().split(' ').first);
    if (start == null || end == null) continue;
    final String target = lines[i + 1].trim();
    final int hash = target.indexOf('#xywh=');
    if (hash < 0) continue;
    final List<double?> xywh = target
        .substring(hash + 6)
        .split(',')
        .map(double.tryParse)
        .toList();
    if (xywh.length != 4 || xywh.contains(null)) continue;
    final Uri sheet;
    try {
      sheet = vttUrl.resolve(target.substring(0, hash));
    } on FormatException {
      continue;
    }
    cues.add(
      SpriteCue(
        start,
        end,
        sheet,
        Rect.fromLTWH(xywh[0]!, xywh[1]!, xywh[2]!, xywh[3]!),
      ),
    );
  }
  cues.sort((SpriteCue a, SpriteCue b) => a.start.compareTo(b.start));
  return cues;
}

/// Cue at [t] by binary search (O(log C)); past the last cue returns the
/// last cue, before the first returns null.
SpriteCue? spriteCueAt(List<SpriteCue> cues, Duration t) {
  int lo = 0, hi = cues.length - 1;
  while (lo <= hi) {
    final int mid = (lo + hi) >> 1;
    final SpriteCue c = cues[mid];
    if (t < c.start) {
      hi = mid - 1;
    } else if (t >= c.end) {
      lo = mid + 1;
    } else {
      return c;
    }
  }
  if (cues.isNotEmpty && t >= cues.last.end) return cues.last;
  return null;
}

/// Fetches the VTT at [vttUrl] and every sprite sheet it names through
/// [fetch] (the session relay's key-scoped fetch), for the player's seek
/// preview and the cards' scrub and resume frames (D54). Sheets are kept
/// encoded; [SpriteScrubber.sheetFor] decodes them on first use.
Future<Result<SpriteScrubber>> loadSpriteScrubber(
  Future<Result<Uint8List>> Function(Uri url) fetch,
  Uri vttUrl,
) async {
  final Result<Uint8List> vtt = await fetch(vttUrl);
  if (vtt case Err<Uint8List>(:final Failure failure)) {
    return Err<SpriteScrubber>(failure);
  }
  final List<SpriteCue> cues = parseSpriteVtt(
    utf8.decode(vtt.valueOrNull!, allowMalformed: true),
    vttUrl,
  );
  if (cues.isEmpty) {
    return const Err<SpriteScrubber>(
      MediaSourceFailure('Scrubber file has no thumbnails'),
    );
  }
  final Map<Uri, Uint8List> sheets = <Uri, Uint8List>{};
  for (final Uri sheet in cues.map((SpriteCue c) => c.sheet).toSet()) {
    final Result<Uint8List> img = await fetch(sheet);
    switch (img) {
      case Ok<Uint8List>(:final Uint8List value):
        sheets[sheet] = value;
      case Err<Uint8List>(:final Failure failure):
        return Err<SpriteScrubber>(failure);
    }
  }
  return Ok<SpriteScrubber>(SpriteScrubber(cues, sheets));
}

/// Loaded scrubber data: cues plus the encoded bytes of each sheet.
class SpriteScrubber {
  SpriteScrubber(this.cues, this.sheets);

  final List<SpriteCue> cues;

  /// Encoded image bytes per sheet URL.
  final Map<Uri, Uint8List> sheets;

  final Map<Uri, ui.Image> _decoded = <Uri, ui.Image>{};

  SpriteCue? cueAt(Duration t) => spriteCueAt(cues, t);

  /// Width / height of the tiles (the first cue's), or null when there
  /// are none. The preview frame takes this shape so portrait scenes are
  /// not letterboxed inside a landscape frame.
  double? get tileAspect {
    if (cues.isEmpty) return null;
    final Rect r = cues.first.rect;
    return r.height <= 0 ? null : r.width / r.height;
  }

  /// Decoded sheet for [cue] (decoded once, then cached).
  Future<ui.Image?> sheetFor(SpriteCue cue) async {
    final ui.Image? cached = _decoded[cue.sheet];
    if (cached != null) return cached;
    final Uint8List? bytes = sheets[cue.sheet];
    if (bytes == null) return null;
    final ui.Codec codec = await ui.instantiateImageCodec(bytes);
    final ui.FrameInfo frame = await codec.getNextFrame();
    codec.dispose();
    return _decoded[cue.sheet] = frame.image;
  }

  /// Releases decoded sheets.
  void dispose() {
    for (final ui.Image i in _decoded.values) {
      i.dispose();
    }
    _decoded.clear();
  }
}

/// Paints the scrubber tile for [at]. Draws nothing until the sheet is
/// decoded or when no cue covers [at].
class SpriteTile extends StatefulWidget {
  const SpriteTile({super.key, required this.scrubber, required this.at});

  final SpriteScrubber scrubber;
  final Duration at;

  @override
  State<SpriteTile> createState() => _SpriteTileState();
}

class _SpriteTileState extends State<SpriteTile> {
  ui.Image? _sheet;
  SpriteCue? _cue;

  /// Bumped per load; a slower decode of an older point never replaces
  /// the tile of a newer one.
  int _serial = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(SpriteTile old) {
    super.didUpdateWidget(old);
    if (old.at != widget.at || old.scrubber != widget.scrubber) _load();
  }

  Future<void> _load() async {
    final int serial = ++_serial;
    final SpriteCue? cue = widget.scrubber.cueAt(widget.at);
    if (cue == null) {
      if (mounted) setState(() => _cue = null);
      return;
    }
    if (cue == _cue && _sheet != null) return;
    final ui.Image? sheet = await widget.scrubber.sheetFor(cue);
    if (!mounted || serial != _serial) return;
    setState(() {
      _cue = cue;
      _sheet = sheet;
    });
  }

  @override
  Widget build(BuildContext context) {
    final SpriteCue? cue = _cue;
    final ui.Image? sheet = _sheet;
    if (cue == null || sheet == null) return const SizedBox.shrink();
    return AspectRatio(
      aspectRatio: cue.rect.width / cue.rect.height,
      child: CustomPaint(painter: _TilePainter(sheet, cue.rect)),
    );
  }
}

class _TilePainter extends CustomPainter {
  _TilePainter(this.sheet, this.src);
  final ui.Image sheet;
  final Rect src;

  @override
  void paint(Canvas canvas, Size size) {
    // Half a pixel in from the tile edge so filtering never samples the
    // neighbouring tile (a thin line of the next frame at the borders);
    // bicubic because the 160 px tiles are shown enlarged.
    final Rect inner = src.width > 1 && src.height > 1 ? src.deflate(0.5) : src;
    canvas.drawImageRect(
      sheet,
      inner,
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.high,
    );
  }

  @override
  bool shouldRepaint(_TilePainter old) => old.src != src || old.sheet != sheet;
}
