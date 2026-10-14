/// Rebuild scoping for a Feed card's player state (O-F17).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../player/service/player_types.dart';

/// Whether [a] and [b] differ only in the playback position (and the
/// caption at it). The position moves every 250 ms while a video plays.
bool samePlayerStateBesidesPosition(PlayerSnapshot a, PlayerSnapshot b) =>
    identical(a, b) ||
    (a.status == b.status &&
        a.playing == b.playing &&
        a.buffering == b.buffering &&
        a.completed == b.completed &&
        a.duration == b.duration &&
        a.size == b.size &&
        a.activeSource == b.activeSource &&
        a.activeCaption == b.activeCaption &&
        a.failure == b.failure &&
        identical(a.attempts, b.attempts) &&
        a.instanceId == b.instanceId &&
        a.initCount == b.initCount &&
        a.speed == b.speed);

/// Builds from a player's state, again only when something besides the
/// position changed. Parts that show the position (time, progress, seek
/// bar) listen to the player themselves, so a position tick rebuilds only
/// them, not the whole card media (~120 widget builds per tick before).
/// The snapshot handed to [builder] carries the position of its last
/// build: read a live position from [state] itself.
class PlayerStateBuilder extends StatefulWidget {
  const PlayerStateBuilder({
    super.key,
    required this.state,
    required this.builder,
  });

  final ValueListenable<PlayerSnapshot> state;
  final Widget Function(BuildContext context, PlayerSnapshot snap) builder;

  @override
  State<PlayerStateBuilder> createState() => _PlayerStateBuilderState();
}

class _PlayerStateBuilderState extends State<PlayerStateBuilder> {
  late PlayerSnapshot _snap = widget.state.value;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_changed);
  }

  @override
  void didUpdateWidget(PlayerStateBuilder old) {
    super.didUpdateWidget(old);
    if (!identical(old.state, widget.state)) {
      old.state.removeListener(_changed);
      widget.state.addListener(_changed);
      _snap = widget.state.value;
    }
  }

  @override
  void dispose() {
    widget.state.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    final PlayerSnapshot next = widget.state.value;
    if (samePlayerStateBesidesPosition(next, _snap)) {
      _snap = next;
      return;
    }
    setState(() => _snap = next);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _snap);
}
