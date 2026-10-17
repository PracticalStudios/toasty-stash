import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart';

/// A chip that joined the row after the row first showed (D245 Q2): over
/// [StashTokens.durFade] it fades in while its width, and the [gap] before
/// it, grow from nothing on [StashTokens.easeSheet], so the chips after it
/// slide over and nothing jumps. Under reduced motion it is there at once.
/// The wrapper mounts only for a chip that joins; it holds still after.
class HomeChipEnter extends StatefulWidget {
  const HomeChipEnter({
    super.key,
    required this.gap,
    required this.child,
    this.onJoined,
  });

  /// Called once the chip is at full width (not under reduced motion,
  /// where it is full width from its first frame).
  final VoidCallback? onJoined;

  /// Space before the chip (the row's gap), animated with the width.
  final double gap;
  final Widget child;

  @override
  State<HomeChipEnter> createState() => _HomeChipEnterState();
}

class _HomeChipEnterState extends State<HomeChipEnter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: StashTokens.durFade,
  );
  late final Animation<double> _grow = CurvedAnimation(
    parent: _c,
    curve: StashTokens.easeSheet,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (StashMotion.reduced(context)) {
      _c.value = 1;
    } else {
      _c.forward().whenComplete(() {
        if (mounted) widget.onJoined?.call();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: _grow,
      axis: Axis.horizontal,
      alignment: AlignmentDirectional.centerStart,
      child: FadeTransition(
        opacity: _grow,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (widget.gap > 0) SizedBox(width: widget.gap),
            widget.child,
          ],
        ),
      ),
    );
  }
}
