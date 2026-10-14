import 'package:flutter/material.dart';

import '../../ui/foundation/motion.dart';
import '../theme/tokens.dart';

/// The warning strips at the top of the shell (sign-in rejected,
/// unsupported version, database update) and the page below them (D91 P3).
///
/// A strip that appears grows from nothing to its height over 240 ms on
/// the emphasized curve while fading in; one that goes shrinks and fades
/// over 200 ms on the exit curve. The page below slides with the strip
/// because it is laid out under it, so nothing jumps. Under reduced motion
/// strips appear and disappear in one frame.
///
/// [page] receives `removeTop`: true while any strip is shown or still
/// moving, when the strips' safe area already covers the status bar.
class ShellTopStrips extends StatefulWidget {
  const ShellTopStrips({
    super.key,
    required this.auth,
    required this.version,
    required this.migration,
    required this.page,
  });

  /// Strip contents, in top-to-bottom order; null when that strip is not
  /// wanted.
  final Widget? auth;
  final Widget? version;
  final Widget? migration;

  /// The page below the strips.
  final Widget Function(bool removeTop) page;

  @override
  State<ShellTopStrips> createState() => _ShellTopStripsState();
}

class _ShellTopStripsState extends State<ShellTopStrips>
    with TickerProviderStateMixin {
  static const int _count = 3;

  late final List<AnimationController> _controllers =
      List<AnimationController>.generate(
        _count,
        (int i) =>
            AnimationController(vsync: this, value: _wanted[i] == null ? 0 : 1),
      );
  late final List<Animation<double>> _factors = <Animation<double>>[
    for (final AnimationController c in _controllers)
      CurvedAnimation(
        parent: c,
        curve: StashTokens.easeEmphasized,
        // Flipped so the shrink reads as the page's `1 - out(t)`.
        reverseCurve: StashTokens.easeOut.flipped,
      ),
  ];

  /// The last content of each strip, kept while it shrinks away.
  late final List<Widget?> _last = List<Widget?>.of(_wanted);

  List<Widget?> get _wanted => <Widget?>[
    widget.auth,
    widget.version,
    widget.migration,
  ];

  @override
  void initState() {
    super.initState();
    for (final AnimationController c in _controllers) {
      c.addStatusListener((AnimationStatus s) {
        // The page's own top padding takes over once the last strip is
        // gone (and the strips' safe area starts once one appears).
        if (mounted && (s == AnimationStatus.dismissed)) setState(() {});
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final AnimationController c in _controllers) {
      c.duration = StashMotion.of(context, StashTokens.durStripIn);
      c.reverseDuration = StashMotion.of(context, StashTokens.durStripOut);
    }
  }

  @override
  void didUpdateWidget(ShellTopStrips old) {
    super.didUpdateWidget(old);
    final List<Widget?> wanted = _wanted;
    for (int i = 0; i < _count; i++) {
      final Widget? w = wanted[i];
      final AnimationController c = _controllers[i];
      if (w != null) {
        _last[i] = w;
        if (!c.isForwardOrCompleted) c.forward();
      } else if (c.isForwardOrCompleted) {
        c.reverse();
      }
    }
  }

  @override
  void dispose() {
    for (final AnimationController c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  bool _showing(int i) => _wanted[i] != null || !_controllers[i].isDismissed;

  @override
  Widget build(BuildContext context) {
    final bool any = List<bool>.generate(_count, _showing).contains(true);
    return Column(
      children: <Widget>[
        if (any)
          SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                for (int i = 0; i < _count; i++)
                  if (_showing(i))
                    FadeTransition(
                      opacity: _factors[i],
                      child: SizeTransition(
                        sizeFactor: _factors[i],
                        alignment: AlignmentDirectional.topStart,
                        child: _last[i]!,
                      ),
                    ),
              ],
            ),
          ),
        // The strips above already cover the status bar, so the page
        // below must not pad for it a second time.
        Expanded(child: widget.page(any)),
      ],
    );
  }
}
