/// The Feed pager's slide (D194): in the Feed's full screen the video
/// follows a vertical drag, and the next video (dragging up) or the
/// previous one (dragging down) comes in from the edge right behind it,
/// like Reels. Released far enough, the slide finishes and the player
/// moves to that video; otherwise it slides back.
///
/// Never black (owner report 2026-10-06, blips s13): the neighbour pages
/// are always mounted (off screen when not dragged), so their pictures are
/// decoded before they are needed; and the page that slid in stays, as the
/// same element, over the stage at rest (a [PagerPage] at place 0, the
/// cover) until the new player's first frame is on its surface. The swap
/// itself never shows an empty frame.
///
/// Only the offset changes while dragging ([offset]): the stage itself is
/// never rebuilt by the drag. Cost: one translate per frame of the drag
/// and the neighbours' pictures (a warm player's output or a screenshot).
library;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart' show MediaImage, StashSurface;
import '../service/player_service.dart';

/// One page next to (or over) the stage.
@immutable
class PagerPage {
  const PagerPage({
    required this.id,
    required this.place,
    this.service,
    this.poster,
  });

  /// The scene: its page keeps one element wherever it moves (next → the
  /// cover over the stage), so its picture never has to paint again.
  final String id;

  /// -1 above the stage (previous), 1 below (next), 0 over it (cover).
  final int place;
  final PlayerService? service;
  final ImageProvider<Object>? poster;
}

class PagerSlide extends StatelessWidget {
  const PagerSlide({
    super.key,
    required this.offset,
    required this.height,
    required this.child,
    this.pages = const <PagerPage>[],
  });

  /// How far the stage is moved (up is negative).
  final ValueListenable<double> offset;

  /// The full screen's height (one page).
  final double height;

  /// The stage.
  final Widget child;

  /// The neighbours and the cover.
  final List<PagerPage> pages;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: ValueListenableBuilder<double>(
      valueListenable: offset,
      child: child,
      builder: (BuildContext context, double dy, Widget? stage) => Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          Transform.translate(offset: Offset(0, dy), child: stage),
          for (final PagerPage p in pages)
            Positioned.fill(
              key: ValueKey<String>('pager-page-${p.id}'),
              child: Transform.translate(
                offset: Offset(0, p.place * height + dy),
                child: IgnorePointer(
                  child: PagerNeighbour(service: p.service, poster: p.poster),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// A neighbour page of the slide: the warm player's picture once it has a
/// real frame, else the video's screenshot, centred on black (the full
/// screen's letterbox). No text (D189).
class PagerNeighbour extends StatelessWidget {
  const PagerNeighbour({super.key, this.service, this.poster});

  final PlayerService? service;
  final ImageProvider<Object>? poster;

  @override
  Widget build(BuildContext context) {
    final PlayerService? svc = service;
    final ImageProvider<Object>? image = poster;
    // Laid out like the stage (its poster, its surface), so the page and
    // the stage it hands over to show the picture in the same place.
    final Widget still = image == null
        ? const SizedBox.expand()
        : MediaImage(image: image, bestFit: true);
    return ColoredBox(
      color: StashTokens.playerBackground,
      child: StashSurface(
        color: StashTokens.playerBackground,
        child: svc == null
            ? still
            : ValueListenableBuilder<PlayerSnapshot>(
                valueListenable: svc.state,
                builder: (BuildContext context, PlayerSnapshot s, _) =>
                    // Only a surface with a real frame, never its backdrop.
                    s.firstFrame == true && !s.size.isEmpty
                    ? svc.buildSurface()
                    : still,
              ),
      ),
    );
  }
}
