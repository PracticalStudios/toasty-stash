import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/motion.dart';
import '../foundation/surface.dart';
import '../states/load_reveal.dart';
import '../states/skeleton.dart';
import 'card_avatar.dart';
import 'media_decode_memory.dart';
import 'stash_picture.dart';

/// Decode size for an image shown in a box (PERFORMANCE-BUDGETS §4: the
/// decoded size matches the displayed pixels).
///
/// [MediaDecodeSize.forBox] fixes one side so the source keeps its
/// aspect: the box's width for landscape or square boxes, its height for
/// portrait boxes (right for `BoxFit.cover`). [MediaDecodeSize.fitBox]
/// bounds both sides and keeps the aspect ([fitWithin]; right for
/// `BoxFit.contain`, D28.5 best fit).
@immutable
class MediaDecodeSize {
  const MediaDecodeSize({this.width, this.height, this.fitWithin = false});

  /// Size for a [box] in logical pixels at [devicePixelRatio]. Unbounded
  /// or empty boxes return no limit.
  factory MediaDecodeSize.forBox(Size box, double devicePixelRatio) {
    if (!box.isFinite || box.isEmpty) return const MediaDecodeSize();
    if (box.width >= box.height) {
      return MediaDecodeSize(width: (box.width * devicePixelRatio).round());
    }
    return MediaDecodeSize(height: (box.height * devicePixelRatio).round());
  }

  /// Size that fits a whole image inside [box] (both sides bounded, the
  /// source aspect kept).
  factory MediaDecodeSize.fitBox(Size box, double devicePixelRatio) {
    if (!box.isFinite || box.isEmpty) return const MediaDecodeSize();
    return MediaDecodeSize(
      width: (box.width * devicePixelRatio).round(),
      height: (box.height * devicePixelRatio).round(),
      fitWithin: true,
    );
  }

  final int? width;
  final int? height;

  /// Scale the image to fit inside [width] × [height] keeping its aspect
  /// (`ResizeImagePolicy.fit`) instead of forcing that exact size.
  final bool fitWithin;

  /// [image] decoded at this size (unchanged when there is no limit).
  ImageProvider<Object> apply(ImageProvider<Object> image) {
    if (width == null && height == null) return image;
    return ResizeImage(
      image,
      width: width,
      height: height,
      policy: fitWithin ? ResizeImagePolicy.fit : ResizeImagePolicy.exact,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MediaDecodeSize &&
      other.width == width &&
      other.height == height &&
      other.fitWithin == fitWithin;

  @override
  int get hashCode => Object.hash(width, height, fitWithin);

  @override
  String toString() =>
      'MediaDecodeSize($width×$height${fitWithin ? ', fit' : ''})';
}

/// Builds an image widget for a decode size (lets callers plug in a
/// caching image widget with `memCacheWidth`/`memCacheHeight`).
typedef MediaImageBuilder = Widget Function(
  BuildContext context,
  MediaDecodeSize decodeSize,
);

/// Media image with sizing, loading and error states. It never fetches:
/// the caller passes an [image] provider or a [builder] (DESIGN-SYSTEM
/// data boundary; P2.0 rule).
///
/// * Sizing — reads its laid-out box and decodes [image] at that size
///   ([MediaDecodeSize]).
/// * Best fit ([bestFit], D28.5) — the whole image is shown, scaled to
///   fit and centered.
/// * Letterbox (D51.4) — wherever the image does not fill its box (best
///   fit, or a [fit] such as [BoxFit.contain]), the empty area is the
///   colour of the surface the image sits on ([StashSurface.colorOf]:
///   the page, a sheet, a raised panel, per theme). No stretched or
///   blurred copy and no overlay. No image: the name on the neutral
///   placeholder fill (D102.3).
/// * Loading — one solid placeholder color that breathes
///   ([MediaPlaceholder], owner finding O-F9; still for its first ~1 s,
///   D172 Q1 C) until the first frame, then the image fades in over
///   260 ms (MOTION-SPEC §4 full-res swap; instant under reduced motion).
///   Inside a holding [LoadReveal] (D172 Q2 B) the picture tells the
///   reveal when it painted, and one that paints while the row is still
///   hidden skips its own fade: the row fades in as a unit. No blank frame, and no text: the name
///   belongs to the missing-image placeholder, not the loading shimmer
///   (review r1 B1).
/// * Error — no failure look (D144 / D150): the loading look stays, and
///   [StashPicture] asks for the picture again quietly (media rework R4).
/// * Empty — no [image] and no [builder]: the static placeholder with the
///   item's [MediaImage.placeholderLabel] as plain text (D102.3).
///
/// Must be placed in a box with a bounded size (cards use AspectRatio).
class MediaImage extends StatelessWidget {
  const MediaImage({
    super.key,
    this.placeholderSeed,
    this.image,
    this.builder,
    this.placeholderLabel,
    this.placeholderIsCircle = false,
    this.fit = BoxFit.cover,
    this.bestFit = false,
    this.semanticLabel,
    this.onAbandon,
    this.standIn,
    this.fadeIn = true,
    this.onShown,
    this.reusePainted = false,
  }) : assert(image == null || builder == null);

  /// A finished decode of [image]'s picture that painted elsewhere under
  /// another resize policy (the viewer's window-size `fit` full) is drawn
  /// as it is when its real pixels cover this box, instead of a new decode
  /// at this box's size (blip round 17: a no-thumbnail grid cell; no second
  /// fetch). While shown it is held live by this widget's [StashPicture]
  /// and released when the widget goes. Off by default.
  final bool reusePainted;

  final ImageProvider<Object>? image;

  /// A picture drawn under [image] until its first frame, then crossfaded
  /// away: what a card slot showed before a list reorder (so no slot goes
  /// blank between two orders). Same decode size as [image]; ignored when
  /// the picture's own earlier decode is known.
  final ImageProvider<Object>? standIn;
  final MediaImageBuilder? builder;

  /// Identity of the item (entity id). Not drawn: every placeholder is
  /// the same solid color since O-F9.
  final String? placeholderSeed;

  /// Item name, drawn as plain text on the neutral placeholder fill only
  /// when there is no picture at all (D102.3: every missing-image
  /// placeholder is the name on one gray); the loading and error states
  /// never draw it (review r1 B1). When [placeholderIsCircle] the empty
  /// state follows D131 Q1 A (initials under 64 dp, the name from 64 dp).
  final String? placeholderLabel;

  /// The empty placeholder is a performer circle (Search, watch-page
  /// chips, the "+N" window): under 64 dp it shows initials (D131 Q1 A).
  /// Rectangles (cards, banners, tag squares) keep the name.
  final bool placeholderIsCircle;

  /// How the image fills the box when [bestFit] is off.
  final BoxFit fit;

  /// D28.5 best fit: whole image, centered, surface-coloured letterbox.
  final bool bestFit;

  /// Null = decorative (the default inside cards, whose own label names
  /// the item).
  final String? semanticLabel;

  /// Called when the image goes away before its first frame painted (a
  /// grid cell scrolled out of the cache area while its thumbnail was
  /// still loading), with the decode it was waiting for: the owner can
  /// stop that download (R64). Not called once the image has shown.
  final ValueChanged<ImageProvider<Object>>? onAbandon;

  /// Whether a picture that arrives later fades in (D172 Q3 C). Off for
  /// pictures a parent reveals together in one fade (the Feed gallery
  /// card's collage): the parent fades, not each picture.
  final bool fadeIn;

  /// Called once when [image]'s first frame is there, with whether it was
  /// there synchronously (already decoded). Called during build: the
  /// callee must not set state synchronously.
  final ValueChanged<bool>? onShown;

  /// Whether [fit] can leave part of the box empty.
  static bool letterboxes(BoxFit fit) =>
      fit != BoxFit.cover && fit != BoxFit.fill;

  @override
  Widget build(BuildContext context) {
    final BoxFit shownFit = bestFit ? BoxFit.contain : fit;
    final Color? letterbox = image != null && letterboxes(shownFit)
        ? StashSurface.colorOf(context)
        : null;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double dpr = MediaQuery.devicePixelRatioOf(context);
        final MediaDecodeSize decode = bestFit
            ? MediaDecodeSize.fitBox(c.biggest, dpr)
            : MediaDecodeSize.forBox(c.biggest, dpr);
        final double? w = c.hasBoundedWidth ? c.maxWidth : null;
        final double? h = c.hasBoundedHeight ? c.maxHeight : null;
        Widget child;
        if (builder != null) {
          child = builder!(context, decode);
        } else if (image != null) {
          child = _LoadedImage(
            image: decode.apply(image!),
            letterbox: letterbox,
            fit: shownFit,
            width: w,
            height: h,
            onAbandon: onAbandon,
            standIn: standIn == null ? null : decode.apply(standIn!),
            fadeIn: fadeIn,
            onShown: onShown,
            reusePainted: reusePainted,
          );
        } else {
          child = MediaPlaceholder(
            key: const ValueKey<String>('media-image-empty'),
            label: placeholderLabel,
            breathing: false,
            circle: placeholderIsCircle,
          );
        }
        return Semantics(
          image: semanticLabel != null,
          label: semanticLabel,
          excludeSemantics: true,
          child: SizedBox(width: w, height: h, child: child),
        );
      },
    );
  }
}

/// The image of a [MediaImage] with its placeholder, fade and letterbox
/// fill.
class _LoadedImage extends StatefulWidget {
  const _LoadedImage({
    required this.image,
    required this.letterbox,
    required this.fit,
    required this.width,
    required this.height,
    this.onAbandon,
    this.standIn,
    this.fadeIn = true,
    this.onShown,
    this.reusePainted = false,
  });

  final ImageProvider<Object> image;
  final bool reusePainted;
  final ImageProvider<Object>? standIn;
  final ValueChanged<ImageProvider<Object>>? onAbandon;
  final bool fadeIn;
  final ValueChanged<bool>? onShown;

  /// Surface colour drawn behind the image where it leaves the box empty
  /// (D51.4); null when the image always fills the box.
  final Color? letterbox;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  State<_LoadedImage> createState() => _LoadedImageState();
}

class _LoadedImageState extends State<_LoadedImage> {
  /// The decode drawn: [_LoadedImage.image], or an earlier, at least as
  /// large decode of the same picture ([MediaDecodeMemory.covers]).
  late ImageProvider<Object> _target;

  /// An earlier decode of the same picture, or the picture shown before
  /// the image changed, drawn under [_target] until its first frame
  /// (instead of the grey loading fill, R32).
  ImageProvider<Object>? _stand;

  /// A frame of [_target] has painted.
  bool _shown = false;

  /// [_LoadedImage.onShown] was called for [_target].
  bool _reported = false;

  /// [_stand] is the picture shown before the image changed: the new one
  /// replaces it in one frame when ready (no fade over the loading fill).
  bool _swap = false;

  /// The reveal this picture's row waits in (D172 Q2 B), while it holds
  /// (the picture's [StashPicture] tells it when it painted).
  RevealHold? _hold;

  /// The first frame painted while the row was still hidden: no fade of
  /// its own (the row fades in as a unit).
  bool _instant = false;

  /// [_target] finished fading in over [_stand], so [_stand] is no longer
  /// drawn (add before remove: it stays painted, opaque, under the fading
  /// picture until then).
  bool _standGone = false;

  /// Blip round 10: [_stand] is much larger (in decoded pixels) than the
  /// cell's own decode (the viewer's window-size full under a cell-size
  /// thumbnail). It stays while the cell's own picture is on its way (a slow
  /// one never turns a painted cell grey) and goes only when that picture
  /// fails for good ([_standFailed]) or the cell unmounts, so the extra
  /// memory is bounded by the cell's life. A cheap stand is never dropped.
  /// A stand of the SAME source as the cell's picture is never marked big: it
  /// is the right picture, kept on gone, and can be up to one window-size
  /// decode per cell until the cell unmounts (blip round 13).
  bool _bigStand = false;
  bool _standFailed = false;

  /// The [MediaDecodeMemory.hold] on a reused painted decode drawn as
  /// [_target] ([_LoadedImage.reusePainted]); released when the target
  /// changes or the widget goes (blip round 17).
  Object? _heldKey;

  @override
  void initState() {
    super.initState();
    _choose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hold == null && !_shown) _hold = RevealHold.holdingOf(context);
  }

  @override
  void deactivate() {
    // Deactivate runs parent-first: the child Image has not been
    // deactivated yet, so its stream listener still keeps the decode live.
    // A held decode goes back to the keep-alive cache so a rebuilt page
    // finds it (blip round 18); it would be gone from `dispose` on, where
    // the last listener is already removed. Do not move this call.
    MediaDecodeMemory.keepFinished(_heldKey);
    super.deactivate();
  }

  @override
  void dispose() {
    MediaDecodeMemory.release(_heldKey);
    _heldKey = null;
    // The picture's claim (and the abandoned decode) is StashPicture's.
    if (!_shown) widget.onAbandon?.call(_target);
    super.dispose();
  }

  @override
  void didUpdateWidget(_LoadedImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) {
      // A new picture for a box that already shows one (the player's
      // poster when the scene's own screenshot arrives): the shown one
      // stays under the new one until its first frame — never the grey
      // loading fill in between (review r1 P2-2).
      final ImageProvider<Object>? before = _shown ? _target : null;
      _choose();
      if (_stand == null && before != null && before != _target) {
        _stand = before;
        _swap = true;
      }
    }
  }

  void _choose() {
    _shown = false;
    _reported = false;
    _swap = false;
    _instant = false;
    _standGone = false;
    _standFailed = false;
    _bigStand = false;
    MediaDecodeMemory.release(_heldKey);
    _heldKey = null;
    final ImageProvider<Object> want = widget.image;
    final ResizeImage? prev = MediaDecodeMemory.earlier(want);
    _stand = null;
    // Only the tile's own picture is taken as the target: a decode of another
    // picture of the photo (the viewer's full recorded as a thumbnail stand)
    // only stands in under the tile's own (blip round 7).
    // With [MediaImage.reusePainted] a finished decode of the same picture
    // under another resize policy is the target when its real pixels cover
    // the box (blip round 17): no second fetch or decode.
    if (prev != null &&
        prev.imageProvider == (want as ResizeImage).imageProvider &&
        (MediaDecodeMemory.covers(prev, want) ||
            (widget.reusePainted &&
                MediaDecodeMemory.coversInPixels(prev, want)))) {
      _target = prev;
      // The cell draws a decode it did not start: it holds it, so an owner
      // evicting it keeps it live while shown (the next flight finds it).
      if (widget.reusePainted) _heldKey = MediaDecodeMemory.hold(prev);
    } else {
      _target = want;
      _stand = prev ?? _heldStand(want);
      _markBigStand(want);
    }
  }

  /// Sets [_bigStand]: [_stand]'s real decoded pixels are at least four
  /// times the area of [want]'s box (a one-side decode takes its other side
  /// from the stand's own aspect, the same picture's).
  void _markBigStand(ImageProvider<Object> want) {
    final ImageProvider<Object>? s = _stand;
    if (s is! ResizeImage || want is! ResizeImage) return;
    // The same source (the flight's window thumbnail, or a same-URL decode
    // under another policy) is the right picture, so it is kept on gone too
    // whatever its pixels; it can be up to one window-size decode per cell
    // until the cell unmounts (blip rounds 12-13).
    if (s.imageProvider == want.imageProvider) return;
    final Size? px = MediaDecodeMemory.decodedSize(s);
    if (px == null || px.isEmpty) return;
    final int? ww = want.width, wh = want.height;
    final double? w =
        ww?.toDouble() ?? (wh == null ? null : wh * px.aspectRatio);
    final double? h =
        wh?.toDouble() ?? (ww == null ? null : ww / px.aspectRatio);
    if (w == null || h == null) return;
    _bigStand = px.width * px.height >= 4 * w * h;
  }

  /// The cell's own picture failed for good: a big stand goes (the cell shows
  /// its placeholder), a cheap one stays.
  void _onOwnStatus(PictureStatus s) {
    if (s != PictureStatus.gone || !_bigStand || _standFailed || !mounted) {
      return;
    }
    setState(() => _standFailed = true);
  }

  /// [_LoadedImage.standIn] when its picture has painted before and is still
  /// decoded (no fetch, no blank slot); null otherwise.
  ResizeImage? _heldStand(ImageProvider<Object> want) {
    final ImageProvider<Object>? s = widget.standIn;
    if (s == null || s == want) return null;
    return MediaDecodeMemory.paintedOf(s);
  }

  /// The new picture is fully in: the earlier one under it may go. A fade
  /// ends on the animation tick, before this frame builds; a zero-length
  /// one (reduced motion) ends inside a build, so that one waits for the
  /// end of the frame.
  void _dropStand() {
    final ImageProvider<Object>? stand = _stand;
    void drop() {
      if (!mounted || _standGone || !identical(_stand, stand)) return;
      setState(() => _standGone = true);
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => drop());
    } else {
      drop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ImageProvider<Object> target = _target;
    final ImageProvider<Object>? stand = _stand;
    final Color? letterbox = widget.letterbox;
    // Media rework step 2: StashPicture claims the picture (R1), keeps the
    // loading look after any failure (D150) and asks again quietly (R4).
    return StashPicture(
      image: target,
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      onStatus: _onOwnStatus,
      frameBuilder: (BuildContext context, Widget img, int? frame, bool sync) {
        final bool loaded = sync || frame != null;
        if (loaded) {
          _shown = true;
          MediaDecodeMemory.painted(target);
          if (_hold != null) {
            if (_hold!.holding) _instant = true;
            _hold = null;
          }
          if (!_reported) {
            _reported = true;
            widget.onShown?.call(sync);
          }
        }
        // A picture that arrives later fades in (D172 Q3 C); one already
        // decoded, replacing the picture shown before ([_swap]), or painted
        // while its row was still hidden ([_instant]: the row fades in as a
        // unit, D172 Q2 B) cuts; so does one its parent reveals
        // ([_LoadedImage.fadeIn] off). A cut drops [_stand] at once
        // (keepStand).
        final bool fades =
            widget.fadeIn &&
            !(sync || (_swap && loaded) || (_instant && loaded));
        // The earlier picture stays under the new one until the new one is
        // painted and fully faded in: never the loading fill between two
        // pictures (blips level 1, s02a / s03b). When it goes, a new
        // placeholder takes its place under the opaque picture (seen only
        // through a transparent picture without a letterbox). It goes only
        // from the fade's onEnd: should no fade run to its end, the earlier
        // decode simply stays painted under the picture (one extra decode
        // held, nothing visible).
        final bool keepStand =
            stand != null &&
            !_standFailed &&
            (!loaded || (fades && !_standGone));
        // D51.4: the surface colour fills what the image leaves empty; it
        // fades in with the image, over the loading fill.
        final Widget shown = letterbox == null
            ? img
            : ColoredBox(
                key: const ValueKey<String>('media-image-letterbox'),
                color: letterbox,
                child: img,
              );
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (keepStand)
              StashPicture(
                key: const ValueKey<String>('media-image-earlier'),
                image: stand,
                fit: widget.fit,
                width: widget.width,
                height: widget.height,
              )
            else
              // The loading skeleton stays text-free (review r1 B1): the
              // name would print under the card's own title on every
              // thumbnail until the picture decodes.
              MediaPlaceholder(breathing: !loaded),
            if (!fades)
              shown
            else
              AnimatedOpacity(
                opacity: loaded ? 1 : 0,
                duration: StashMotion.of(context, StashTokens.durImageFade),
                curve: StashTokens.easeSheet,
                onEnd: loaded && keepStand ? _dropStand : null,
                child: shown,
              ),
          ],
        );
      },
    );
  }
}

/// One placeholder for every missing image (D102.3): the item's [label]
/// as plain text on ONE neutral gray ([StashPalette.placeholderFill]),
/// with [StashPalette.placeholderInk] as its text colour — fixed pure
/// grays, the same under every theme including tinted and warm custom
/// ones (review r1 B2), no tint, no hash color, no kind icon. The name
/// wraps and ellipsizes; very small slots keep one line (clipped by the
/// slot's own shape). Performer circles ([circle]) follow D131 Q1 A:
/// under [initialsThreshold] they show initials, from it up the name.
/// While [breathing] the fill eases between the skeleton tone and its
/// lighter step in phase with every other placeholder; static under
/// reduced motion. [broken] is no longer drawn (D150: no failure glyph).
class MediaPlaceholder extends StatelessWidget {
  const MediaPlaceholder({
    super.key,
    this.seed,
    this.label,
    this.broken = false,
    this.breathing = true,
    this.circle = false,
    this.initialsAtAnySize = false,
  });

  /// Circles under this diameter show initials (D131 Q1 A); this size
  /// and up keep the name.
  static const double initialsThreshold = 64;

  /// Identity of the item. Not drawn since O-F9.
  final String? seed;

  /// Item name, drawn as plain text on the fill (D102.3), or as initials
  /// in small circles (D131 Q1 A). Semantics come from the outer row or
  /// card (the circle itself stays excluded); the full name is never
  /// removed from those labels.
  final String? label;

  /// A performer circle (Search, watch-page chips, the "+N" window):
  /// under [initialsThreshold] shows initials. Rectangles (cards,
  /// banners, tag squares) keep the name.
  final bool circle;

  /// Shows initials at every size and shape, e.g. the performer page's
  /// photo card without a picture (D135 Q1 C), where the name is already
  /// the title beside it.
  final bool initialsAtAnySize;

  /// No longer drawn (D150: no failure glyph); kept until the step-2 tests
  /// stop passing it.
  @Deprecated('D150: there is no failure glyph any more')
  final bool broken;
  final bool breathing;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final String name = (label ?? '').trim();
    // The size rule lives here alone: circles decide initials vs name
    // from their laid-out size, so every caller stays in sync.
    Widget contentFor(BoxConstraints box) {
      final bool small =
          box.hasBoundedWidth &&
          box.hasBoundedHeight &&
          math.min(box.maxWidth, box.maxHeight) < initialsThreshold;
      final bool useInitials =
          name.isNotEmpty && (initialsAtAnySize || (circle && small));
      if (name.isEmpty) return const SizedBox.expand();
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (name.isNotEmpty)
            if (useInitials)
              _PlaceholderInitials(name: name)
            else
              _PlaceholderName(name: name),
        ],
      );
    }

    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final Widget content = contentFor(box);
          return breathing
              ? BreathingFill(child: content)
              : ColoredBox(color: p.placeholderFill, child: content);
        },
      ),
    );
  }
}

/// The name inside a [MediaPlaceholder]: centered, muted, at most
/// [maxPlaceholderNameLines] lines (the mock's 5–6), cut with an ellipsis
/// when the slot is small. Clipped so 200 % text never paints outside the
/// slot.
class _PlaceholderName extends StatelessWidget {
  const _PlaceholderName({required this.name});

  static const int maxPlaceholderNameLines = 6;

  final String name;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextStyle style =
        (Theme.of(context).textTheme.titleSmall ?? const TextStyle()).copyWith(
          color: p.placeholderInk,
          fontWeight: FontWeight.w600,
        );
    return ClipRect(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double line = MediaQuery.textScalerOf(context)
              .scale(style.fontSize ?? StashTokens.space4);
          final double room =
              (box.hasBoundedHeight ? box.maxHeight : line * 3) -
              StashTokens.space2 * 2;
          final int maxLines = math.max(
            1,
            math.min(maxPlaceholderNameLines, room ~/ math.max(1, line * 1.25)),
          );
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(StashTokens.space2),
              child: Text(
                name,
                key: const ValueKey<String>('media-placeholder-name'),
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: style,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Initials inside a small [MediaPlaceholder] circle (D131 Q1 A):
/// centered on the same neutral fill, sized from the circle itself
/// (about 40 % of its diameter, like the mock), at a fixed text scale
/// with scale-down so 200 % text never overflows. The full name stays
/// in the outer row or card label; the circle itself stays excluded
/// from semantics.
class _PlaceholderInitials extends StatelessWidget {
  const _PlaceholderInitials({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final String initials = CardAvatar.initialsOf(name);
    final TextStyle base =
        (Theme.of(context).textTheme.titleSmall ?? const TextStyle()).copyWith(
          color: p.placeholderInk,
          fontWeight: FontWeight.w600,
        );
    return ClipRect(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double minSide = box.hasBoundedWidth && box.hasBoundedHeight
              ? math.min(box.maxWidth, box.maxHeight)
              : 40;
          final TextStyle style = base.copyWith(fontSize: minSide * 0.4);
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(StashTokens.space1),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: MediaQuery.withNoTextScaling(
                  child: Text(
                    initials,
                    key: const ValueKey<String>('media-placeholder-initials'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: style,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A studio logo over media (D18 studio overlay): contained in a box
/// [StashTokens.mediaStudioLogoHeight] tall and at most [maxWidth] wide,
/// at the top end, drawn at [StashTokens.mediaLabelOpacity].
///
/// O-F17: the logo decodes no larger than that box at the device pixel
/// ratio (a 2,000 px wide logo file decoded whole is ~2.4 MB per logo in
/// the image cache), and the opacity is applied to the image paint, not
/// through an `Opacity` layer per card.
class MediaStudioLogo extends StatelessWidget {
  const MediaStudioLogo({
    super.key,
    required this.image,
    required this.maxWidth,
  });

  final ImageProvider<Object> image;

  /// Widest the logo is drawn, in logical pixels.
  final double maxWidth;

  static const Animation<double> _opacity = AlwaysStoppedAnimation<double>(
    StashTokens.mediaLabelOpacity,
  );

  @override
  Widget build(BuildContext context) {
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final ImageProvider<Object> sized = ResizeImage(
      image,
      width: math.max(1, (maxWidth * dpr).round()),
      height: (StashTokens.mediaStudioLogoHeight * dpr).round(),
      policy: ResizeImagePolicy.fit,
      allowUpscaling: false,
    );
    return Align(
      alignment: AlignmentDirectional.topEnd,
      child: SizedBox(
        height: StashTokens.mediaStudioLogoHeight,
        // StashPicture claims the logo (its download stops when the card
        // goes away first) and shows nothing until it paints, also after a
        // failure (D150).
        child: StashPicture(
          image: sized,
          opacity: _opacity,
          fit: BoxFit.contain,
          alignment: AlignmentDirectional.topEnd,
        ),
      ),
    );
  }
}
