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
  });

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
  ImageProvider<Object>? _full;

  /// N3: the flight that picked the full photo, and whether its full layer
  /// was dropped. A pinch out let go short settles the photo back into its
  /// cell: the full layer goes, so its claim (media rework R1) is released
  /// and the download stops unless something else (the single page) still
  /// wants the picture.
  ViewerFlight? _fullOwner;
  bool _fullDropped = false;

  /// Picks the photo's two decodes once per photo (never per frame).
  void _pick(BuildContext context) {
    final ViewerFlight f = widget.flight;
    if (_for == f.card.id) return;
    _for = f.card.id;
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final Size window = MediaQuery.sizeOf(context);
    final ImageProvider<Object>? base = widget.loader?.provider(
      f.card.thumbnailUrl,
    );
    if (base == null) {
      _thumb = null;
    } else {
      final Size largest = Size(
        math.max(f.from.width, math.max(f.to.width, window.width)),
        math.max(f.from.height, math.max(f.to.height, window.height)),
      );
      _thumb =
          MediaDecodeMemory.paintedOf(base) ??
          MediaDecodeSize.fitBox(largest, dpr).apply(base);
    }
    // A new photo: the full layer's StashPicture moves its claim to it (the
    // previous photo's claim is released, not leaked).
    _full = f.card.isVideo
        ? null
        : viewerDecodeProvider(widget.loader, f.card.imageUrl, window, dpr);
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
    _pick(context);
    _dropAbandonedFull();
    final ImageProvider<Object>? thumb = _thumb;
    final ImageProvider<Object>? full = _fullDropped ? null : _full;
    final ImageProvider<Object>? stand = widget.flight.standIn;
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
                  (BuildContext c, Widget child, int? frame, bool sync) =>
                      stand == null || sync || frame != null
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
                        ),
            ),
          if (full != null)
            StashPicture(
              key: const ValueKey<String>('viewer-flight-full'),
              image: full,
              fit: BoxFit.cover,
              frameBuilder:
                  (BuildContext c, Widget child, int? frame, bool sync) =>
                      Opacity(
                        opacity: sync || frame != null ? 1 : 0,
                        child: child,
                      ),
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
          return Stack(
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
        },
      ),
    );
  }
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
