/// The scene's picture over the video stage until the video's first frame
/// is really on screen (D71.5, O-F25): never a black stage while a video
/// opens.
///
/// * The picture is the card's thumbnail. It is drawn with [MediaImage],
///   so the decode the tapped card already painted (still in the image
///   cache, [MediaDecodeMemory]) shows on the very first frame, with no
///   network read and no decode; a sharper decode for the stage's size
///   replaces it when ready.
/// * It fades out only when [FirstFrameGate] says the surface has a frame
///   (not at "ready", which came a few frames before the texture had one),
///   and it comes back for a new native player (another stream).
/// * Letterbox bars are the stage's own colour, like the video's.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart';
import '../service/player_service.dart';
import 'first_frame_gate.dart';

class PlayerPoster extends StatefulWidget {
  const PlayerPoster({
    super.key,
    required this.poster,
    required this.service,
    this.ground = StashTokens.playerBackground,
  });

  final ImageProvider<Object> poster;

  /// What the poster's letterbox bars are (the stage's black; the mini
  /// player's surface colour, D51.4).
  final Color ground;

  /// The stage's player (null while the scene is still being looked up).
  final PlayerService? service;

  /// Key of the fading layer (tests, traces).
  static const ValueKey<String> layerKey = ValueKey<String>('player-poster');

  @override
  State<PlayerPoster> createState() => _PlayerPosterState();
}

class _PlayerPosterState extends State<PlayerPoster> {
  final FirstFrameGate _gate = FirstFrameGate();
  ValueListenable<PlayerSnapshot>? _state;

  @override
  void initState() {
    super.initState();
    _listen();
    _gate.addListener(_changed);
  }

  @override
  void didUpdateWidget(PlayerPoster old) {
    super.didUpdateWidget(old);
    if (!identical(old.service, widget.service)) _listen();
  }

  void _listen() {
    _state?.removeListener(_snapshot);
    _state = widget.service?.state;
    _state?.addListener(_snapshot);
    _gate.attach(
      _state?.value ?? const PlayerSnapshot(),
      service: widget.service,
    );
  }

  void _snapshot() {
    _gate.update(_state?.value ?? const PlayerSnapshot());
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _state?.removeListener(_snapshot);
    _gate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedOpacity(
      key: PlayerPoster.layerKey,
      opacity: _gate.open ? 0 : 1,
      duration: StashMotion.of(context, StashTokens.durPosterFade),
      curve: StashTokens.easeSheet,
      child: StashSurface(
        color: widget.ground,
        child: MediaImage(image: widget.poster, bestFit: true),
      ),
    ),
  );
}
