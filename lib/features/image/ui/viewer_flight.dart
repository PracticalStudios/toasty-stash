/// The photo moving between the viewer's modes (D99.1 / D99.2 A, shared
/// element): out of its grid cell up to the fitted single view, or from
/// wherever the single view left it (fitted, pinched in, pulled down,
/// turned) back into its cell. The dark ground behind it fades with it, so
/// the grid shows through on the way.
///
/// D99 r1 P1-1: the moving photo never decodes per frame. It draws the
/// thumbnail decode the cell already painted ([MediaDecodeMemory.paintedOf],
/// scaled as it moves), or when there is none ONE decode fitted to the
/// largest rect of the move, chosen once per photo; the full photo (the
/// same display-size decode the single page uses, so it is shared and a
/// way back starts sharp) is drawn over it once it paints. O(1) decodes
/// per move.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../ui/media/media_decode_memory.dart';
import '../../../ui/ui.dart';
import 'viewer_image.dart' show viewerDecodeProvider;
import 'viewer_open_stand_in.dart' show standInPhoto;

/// One move between the modes.
class ViewerFlight {
  const ViewerFlight({
    required this.index,
    required this.card,
    required this.from,
    required this.to,
    required this.groundFrom,
    required this.groundTo,
    required this.toSingle,
    this.turnsFrom = 0,
    this.standIn,
  });

  /// The photo's list position and card.
  final int index;
  final ImageCard card;

  /// Start and end rects of the UNTURNED photo (viewer coordinates).
  final Rect from;
  final Rect to;

  /// Opacity of the single view's ground at the start and at the end.
  final double groundFrom;
  final double groundTo;

  /// Toward the single view (else toward the grid).
  final bool toSingle;

  /// Quarter turns the photo starts at (it was turned in single mode); it
  /// unturns on the way (D99 r1 P3-6).
  final int turnsFrom;

  /// The tapped card's painted picture while the single view still showed
  /// it as its stand-in (a quick way back to the grid): drawn under the
  /// thumbnail so the photo never leaves its place bare (blip fix).
  final ImageProvider<Object>? standIn;
}

/// Draws [flight] at [t] (0..1, already eased). With [live] (a pinch out
/// on the grid) the notifier's flight is drawn instead, as it changes.
class ViewerFlightLayer extends StatefulWidget {
  const ViewerFlightLayer({
    super.key,
    required this.flight,
    required this.t,
    required this.loader,
    required this.ground,
    this.live,
    this.holdBack = false,
    this.onPainted,
    this.onResized,
  });

  /// Heard once, after the frame, when the window size changes while the
  /// layer is held back (a rotation): its rects are stale then.
  final VoidCallback? onResized;

  /// Blip fix (owner 2026-12-01): while true the layer draws nothing (it
  /// still builds, so its pictures load) and the single view stays on
  /// screen under it; [onPainted] hears the first moment one of the
  /// flight's pictures has painted, so the move starts from a drawn photo
  /// and never from a bare ground.
  final bool holdBack;
  final VoidCallback? onPainted;

  final ViewerFlight flight;
  final Animation<double> t;
  final SessionImageLoader? loader;
  final ValueListenable<ViewerFlight?>? live;

  /// The single view's ground color.
  final Color ground;

  @override
  State<ViewerFlightLayer> createState() => _ViewerFlightLayerState();
}

class _ViewerFlightLayerState extends State<ViewerFlightLayer> {
  String? _for;
  ImageProvider<Object>? _thumb;
  ImageProvider<Object>? _thumbBase;
  ImageProvider<Object>? _full;

  /// N3: the flight that picked the full photo, and whether its full layer
  /// was dropped. A pinch out let go short settles the photo back into its
  /// cell: the full layer goes, so its claim (media rework R1) is released
  /// and the download stops unless something else (the single page) still
  /// wants the picture.
  ViewerFlight? _fullOwner;
  bool _fullDropped = false;

  bool _paintedTold = false;

  /// The window size at the last build (a change during a move to the grid:
  /// [onResized]).
  Size? _window;

  /// A picture of this flight has its first frame (decoded; it may sit under
  /// the hold's Opacity 0, so it counts as drawn once the hold lifts). Called
  /// from a frame builder, so the owner hears it after the frame.
  void _painted() {
    if (_paintedTold) return;
    _paintedTold = true;
    final VoidCallback? cb = widget.onPainted;
    if (cb == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) cb();
    });
  }

  /// Picks the photo's two decodes once per photo (never per frame).
  void _pick(BuildContext context) {
    final ViewerFlight f = widget.flight;
    if (_for == f.card.id) return;
    _for = f.card.id;
    _paintedTold = false;
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final Size window = MediaQuery.sizeOf(context);
    // A quarter-turned photo's page decodes at the flipped window (its box
    // is the viewport turned); the flight asks for the same keys, so the
    // page's decodes are on hand and the move's first frame has its picture
    // (blip round 8).
    final Size box = f.turnsFrom.isOdd ? window.flipped : window;
    final ImageProvider<Object>? base = widget.loader?.provider(
      f.card.thumbnailUrl,
    );
    _thumbBase = base;
    if (base == null) {
      // No thumbnail: the full the page or the grid cell painted is the
      // picture (a cell draws it for such a card), so the flight has one on
      // its first frame (blip round 14).
      final ImageProvider<Object>? fullBase = f.card.isVideo
          ? null
          : widget.loader?.provider(f.card.imageUrl);
      _thumb = fullBase == null ? null : MediaDecodeMemory.paintedOf(fullBase);
    } else {
      final Size largest = f.turnsFrom.isOdd
          ? box
          : Size(
              math.max(f.from.width, math.max(f.to.width, window.width)),
              math.max(f.from.height, math.max(f.to.height, window.height)),
            );
      _thumb =
          MediaDecodeMemory.paintedOf(base) ??
          MediaDecodeSize.fitBox(largest, dpr).apply(base);
    }
    // A new photo: the full layer's StashPicture moves its claim to it (the
    // previous photo's claim is released, not leaked).
    ImageProvider<Object>? full = f.card.isVideo
        ? null
        : viewerDecodeProvider(widget.loader, f.card.imageUrl, box, dpr);
    // A turned photo whose flipped full is not decoded yet but whose
    // unflipped full is (the page painted it): draw that, so the photo does
    // not drop to thumbnail sharpness (blip round 12).
    if (full != null &&
        f.turnsFrom.isOdd &&
        !MediaDecodeMemory.isDecoded(full)) {
      final ImageProvider<Object>? flat = viewerDecodeProvider(
        widget.loader,
        f.card.imageUrl,
        window,
        dpr,
      );
      if (flat != null && MediaDecodeMemory.isDecoded(flat)) full = flat;
    }
    _full = full;
    _fullOwner = f;
    _fullDropped = false;
  }

  /// N3: the photo is settling back into its cell (`_onGridPinchEnd` let go
  /// short), so its full photo is no longer wanted: the full layer goes.
  /// Safe: the single page, if it shows the same picture, holds its own
  /// claim (the open never borrows the flight's, the gallery false error).
  void _dropAbandonedFull() {
    if (_fullDropped || _full == null) return;
    if (_fullOwner == widget.flight) return;
    if (widget.live != null || widget.flight.toSingle) return;
    _fullDropped = true;
  }

  @override
  Widget build(BuildContext context) {
    final Size windowNow = MediaQuery.sizeOf(context);
    final Size? windowThen = _window;
    _window = windowNow;
    // A held flight, and a moving one toward the grid (blip round 19): its
    // rects are the old window's, so the owner ends it at the grid.
    final bool aimed =
        widget.holdBack || (!widget.flight.toSingle && widget.live == null);
    if (aimed && windowThen != null && windowThen != windowNow) {
      final VoidCallback? cb = widget.onResized;
      if (cb != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) cb();
        });
      }
    }
    _pick(context);
    _dropAbandonedFull();
    final ImageProvider<Object>? thumb = _thumb;
    final ImageProvider<Object>? full = _fullDropped ? null : _full;
    final ImageProvider<Object>? stand = widget.flight.standIn;
    if (thumb == null && stand != null) _painted();
    final Widget photo = ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (thumb == null)
            // No thumbnail decode: the stand-in alone fills the place.
            stand == null
                ? const SizedBox.expand(
                    key: ValueKey<String>('viewer-flight-thumb'),
                  )
                : KeyedSubtree(
                    key: const ValueKey<String>('viewer-flight-thumb'),
                    child: standInPhoto(stand, widget.flight.card),
                  )
          else
            // Media rework step 3: each layer claims its own picture (the
            // flight's full photo is the flight's want; the single page under
            // it holds its own, so the end of the 160 ms move never cancels
            // the page's download: the gallery false error).
            StashPicture(
              key: const ValueKey<String>('viewer-flight-thumb'),
              image: thumb,
              fit: BoxFit.cover,
              // The stand-in shows only until the thumbnail has painted (a
              // translucent picture is never drawn twice).
              frameBuilder:
                  (BuildContext c, Widget child, int? frame, bool sync) {
                    if (sync || frame != null) {
                      // Blip fix: the grid cell this photo lands in draws
                      // this decode until its own paints (no loading fill).
                      MediaDecodeMemory.painted(thumb);
                      _painted();
                    }
                    return stand == null || sync || frame != null
                        ? child
                        : Stack(
                            fit: StackFit.expand,
                            children: <Widget>[
                              KeyedSubtree(
                                key: const ValueKey<String>(
                                  'viewer-flight-stand-in',
                                ),
                                child: standInPhoto(stand, widget.flight.card),
                              ),
                              child,
                            ],
                          );
                  },
            ),
          if (full != null)
            StashPicture(
              key: const ValueKey<String>('viewer-flight-full'),
              image: full,
              fit: BoxFit.cover,
              frameBuilder:
                  (BuildContext c, Widget child, int? frame, bool sync) {
                    if (sync || frame != null) {
                      // Blip round 6: a full that paints while the thumbnail
                      // has not stands for the landing cell until its own
                      // paints.
                      final ImageProvider<Object>? tb = _thumbBase;
                      if (tb != null) {
                        MediaDecodeMemory.paintedAsStandFor(tb, full);
                      }
                      _painted();
                    }
                    return Opacity(
                      opacity: sync || frame != null ? 1 : 0,
                      child: child,
                    );
                  },
            ),
        ],
      ),
    );
    final ValueListenable<ViewerFlight?>? live = widget.live;
    return IgnorePointer(
      key: const ValueKey<String>('viewer-flight'),
      child: AnimatedBuilder(
        animation: live == null
            ? widget.t
            : Listenable.merge(<Listenable>[widget.t, live]),
        child: photo,
        builder: (BuildContext context, Widget? child) {
          final ViewerFlight f = live?.value ?? widget.flight;
          final double v = widget.t.value;
          final Rect r = Rect.lerp(f.from, f.to, v)!;
          final double turn = f.turnsFrom * math.pi / 2 * (1 - v);
          final Widget moving = Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Opacity(
                opacity: lerpDouble(
                  f.groundFrom,
                  f.groundTo,
                  v,
                )!.clamp(0.0, 1.0),
                child: ColoredBox(color: widget.ground),
              ),
              Positioned.fromRect(
                rect: r,
                child: turn == 0
                    ? child!
                    : Transform.rotate(angle: turn, child: child),
              ),
            ],
          );
          return widget.holdBack ? Opacity(opacity: 0, child: moving) : moving;
        },
      ),
    );
  }
}

/// Whether the flight's full photo for [card] at [window] (the flight's own
/// box: the flipped window for a quarter-turned photo, as the page decodes
/// it; the decode the flight layer draws, shared with the single page) is
/// already decoded, so a move to the grid paints it on its first frame and
/// needs no wait (blip round 3).
bool flightPhotoDecoded(
  SessionImageLoader? loader,
  ImageCard card,
  Size window,
  double dpr,
) {
  if (card.isVideo) return false;
  final ImageProvider<Object>? full = viewerDecodeProvider(
    loader,
    card.imageUrl,
    window,
    dpr,
  );
  return full != null && MediaDecodeMemory.isDecoded(full);
}

/// Whether some decode of [card]'s photo has painted (the single page, a
/// cell or an earlier flight record it), so the flight has a picture to draw
/// at its first frame whatever the turn (blip round 10). A card with no
/// thumbnail provider uses the full it painted (the single page or its grid
/// cell): false while that has not painted and the card has a full to wait
/// for (the full paints and ends the hold, the cap bounds it); true when it
/// has neither (a video, no image URL), where nothing could ever paint and a
/// hold would only wait out its cap (blip round 14).
bool flightPhotoPainted(SessionImageLoader? loader, ImageCard card) {
  final ImageProvider<Object>? base = loader?.provider(card.thumbnailUrl);
  if (base == null) {
    if (card.isVideo) return true;
    final ImageProvider<Object>? full = loader?.provider(card.imageUrl);
    return full == null || MediaDecodeMemory.paintedOf(full) != null;
  }
  return MediaDecodeMemory.paintedOf(base) != null;
}

/// Where the single view shows photo [card] fitted in [window] (centered,
/// the page's own fit), as the rect of the UNTURNED photo: with an odd
/// [quarterTurns] the turned photo is fitted and the rect is its turn back.
Rect viewerFitRect(ImageCard card, Size window, {int quarterTurns = 0}) {
  final MediaFileInfo? f = card.primaryFile;
  Size content = f == null || f.width <= 0 || f.height <= 0
      ? window
      : Size(f.width.toDouble(), f.height.toDouble());
  if (quarterTurns.isOdd) content = content.flipped;
  Size fitted = applyBoxFit(BoxFit.contain, content, window).destination;
  if (quarterTurns.isOdd) fitted = fitted.flipped;
  return Rect.fromCenter(
    center: window.center(Offset.zero),
    width: fitted.width,
    height: fitted.height,
  );
}

/// Timing of the moves between the modes (D99.1: 160 ms, the owner's pick;
/// a gesture let go carries on over 240 ms, as the decision page shows;
/// the gallery line fades out in 80 ms and back in over 160 ms once the
/// photo lands). All on the sheet curve; none under reduced motion.
abstract final class ViewerModeMotion {
  static const Duration tap = StashTokens.durMicro;
  static const Duration release = StashTokens.durState;
  static const Duration lineOut = Duration(milliseconds: 80);
  static const Duration lineIn = StashTokens.durMicro;
  static const Curve curve = StashTokens.easeSheet;

  /// A pinch out on a grid photo opens it when let go at this spread or
  /// more, or spreading this fast (scale per second); short, it settles
  /// back into its cell.
  static const double gridPinchCommit = 1.2;
  static const double gridPinchFling = 1;
}
