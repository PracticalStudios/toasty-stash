/// Anchored windows (D58.10, D60.3–5): a short menu opens as a small
/// window hanging directly under the control that opened it, instead of a
/// bottom sheet. The window is a 12 dp rounded surface in the theme's
/// raised colour with a subtle shadow, capped at ~60 % of the screen
/// height (its content scrolls inside and never grows past the cap) and
/// ~320 dp wide. A tap outside or back closes it (D47; back is the owning
/// screen's PopScope). Rows are at least 48 dp tall.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart' show StashPalette;
import '../../app/theme/tokens.dart';
import '../foundation/motion.dart';
import '../foundation/pressable.dart';

/// Sizes of an anchored window (D60.3–5).
abstract final class AnchoredWindowLook {
  /// Rounded corners of the window surface.
  static const double radius = 12;

  /// The window is at most this wide (or the screen minus its margins).
  static const double maxWidth = 320;

  /// The window is at most this share of the screen tall; content scrolls.
  static const double maxHeightFraction = 0.6;

  /// Side margin the window always keeps from the screen edges.
  static const double margin = 8;

  /// Narrowest comfortable window: when there is less room than this
  /// before the anchor's end edge, the window slides toward the screen's
  /// end instead of squeezing.
  static const double comfortWidth = 200;

  /// Shadow the window floats on.
  static const double elevation = 8;

  /// Fade / scale-in of the window (none under reduced motion).
  static const Duration open = Duration(milliseconds: 160);

  /// Gap between the anchor and the window's top edge.
  static const Offset anchorGap = Offset(0, 6);

  /// Minimum height of a window row (the 48 dp touch rule).
  static const double rowMinHeight = 48;
}

/// Where an anchored window grows from (D91 P6): the middle of the
/// control that opened it, on the window's near edge, so the window seems
/// to come out of the button instead of out of a corner. [button] is the
/// control's rect and [windowLeft] / [windowWidth] the window's span, both
/// in the same (screen) coordinates; [below] is true when the window hangs
/// under the control (its top edge is the near edge), false when it sits
/// above it. With no [button] the window grows from its middle.
Alignment anchoredGrowOrigin({
  required Rect? button,
  required double windowLeft,
  required double windowWidth,
  required bool below,
}) {
  if (button == null || windowWidth <= 0) return Alignment.center;
  final double f = ((button.center.dx - windowLeft) / windowWidth).clamp(
    0.0,
    1.0,
  );
  return Alignment(f * 2 - 1, below ? -1 : 1);
}

/// Calls [onResized] when the screen size (or orientation) changes: an
/// anchored menu hangs at the spot its anchor had, so after a rotation it
/// would float over unrelated content while the anchor is off screen. It
/// closes instead, as YouTube and X do (OC115). Bottom sheets and full
/// dialogs are re-laid out and do not use this. [onResized] runs after the
/// frame, once per change, never on the first build.
class AnchoredWindowResizeGuard extends StatefulWidget {
  const AnchoredWindowResizeGuard({
    super.key,
    required this.onResized,
    required this.child,
  });

  final VoidCallback onResized;
  final Widget child;

  @override
  State<AnchoredWindowResizeGuard> createState() =>
      _AnchoredWindowResizeGuardState();
}

class _AnchoredWindowResizeGuardState extends State<AnchoredWindowResizeGuard> {
  Size? _size;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Size now = MediaQuery.sizeOf(context);
    final Size? before = _size;
    _size = now;
    if (before == null || before == now) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onResized();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// What a window hangs from: [wrap] the control that opens it.
class AnchoredWindowAnchor {
  AnchoredWindowAnchor({String? debugLabel})
    : key = GlobalKey(debugLabel: debugLabel);

  final LayerLink link = LayerLink();
  final GlobalKey key;

  /// Wraps the anchor control [child].
  Widget wrap(Widget child) => CompositedTransformTarget(
    link: link,
    child: KeyedSubtree(key: key, child: child),
  );
}

/// Shows [child] as a window anchored under the widget linked by [link]
/// while [open]; fades and scales it in (at once under reduced motion),
/// keeps the last content until it has faded out, and lays a clear
/// full-screen barrier under it that closes on a tap outside (back is the
/// screen's own PopScope). Drawn in the root overlay so it floats over the
/// app's bottom bar. Used by the Reels Sort by / Filter windows (D60.4)
/// and the player settings window (D60.3).
class AnchoredWindowHost extends StatefulWidget {
  const AnchoredWindowHost({
    super.key,
    required this.open,
    required this.shown,
    required this.link,
    required this.anchorKey,
    required this.windowKey,
    required this.child,
    required this.onDismiss,
    required this.barrierKey,
    this.maxWidth = AnchoredWindowLook.maxWidth,
    this.semanticLabel,
  });

  final bool open;

  /// The screen that owns the window is on screen; the root-overlay
  /// window shows only then.
  final bool shown;

  /// The control the window hangs under (a [CompositedTransformTarget]).
  final LayerLink link;

  /// The same control, read at layout time to keep the window on screen.
  final GlobalKey anchorKey;

  /// Key of the window surface (`reels-sort-window`, `player-settings-window`).
  final String windowKey;
  final Widget? child;
  final VoidCallback onDismiss;

  /// Key of the full-screen tap-outside barrier.
  final String barrierKey;

  /// Widest the window gets.
  final double maxWidth;

  /// Screen-reader name of the window.
  final String? semanticLabel;

  @override
  State<AnchoredWindowHost> createState() => _AnchoredWindowHostState();
}

class _AnchoredWindowHostState extends State<AnchoredWindowHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AnchoredWindowLook.open,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _c,
    curve: StashTokens.easeSheet,
    reverseCurve: StashTokens.easeOut.flipped,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 0.96,
    end: 1,
  ).animate(_curve);

  /// The portal stays attached while its screen is on screen; what it draws
  /// follows [_child] and the animation, so opening never waits a frame.
  final OverlayPortalController _portal = OverlayPortalController();

  /// The content being shown or faded out.
  Widget? _child;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((AnimationStatus s) {
      if (s == AnimationStatus.dismissed && mounted) {
        setState(() => _child = null);
      }
    });
    if (widget.open) _child = widget.child;
    if (widget.shown) _portal.show();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _c.duration = StashMotion.of(context, AnchoredWindowLook.open);
    if (widget.open && _child != null && !_c.isForwardOrCompleted) {
      _c.forward();
    }
  }

  @override
  void didUpdateWidget(AnchoredWindowHost old) {
    super.didUpdateWidget(old);
    _c.duration = StashMotion.of(context, AnchoredWindowLook.open);
    if (widget.open && widget.child != null) {
      _child = widget.child;
      if (!_c.isForwardOrCompleted) _c.forward();
    } else if (old.open && !widget.open) {
      if (_c.duration == Duration.zero || !widget.shown) {
        _c.value = 0;
        _child = null;
      } else {
        _c.reverse();
      }
    }
    if (old.shown != widget.shown) {
      // show()/hide() may not run during build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.shown && !_portal.isShowing) _portal.show();
        if (!widget.shown && _portal.isShowing) _portal.hide();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnchoredWindowResizeGuard(
    // Rotation (or a window resize) moves the anchor; a window that stayed
    // would hang over unrelated content, so it closes (OC115).
    onResized: () {
      if (widget.open) widget.onDismiss();
    },
    child: OverlayPortal(
      controller: _portal,
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: _overlay,
      child: const SizedBox.shrink(),
    ),
  );

  /// Window width and sideways shift for a screen [screenWidth] wide:
  /// the window's end edge sits under the pill's end edge whenever at
  /// least [AnchoredWindowLook.comfortWidth] fits before it.
  (double, double) _fit(double screenWidth, TextDirection dir) {
    const double m = AnchoredWindowLook.margin;
    final double full = math.max(
      0,
      math.min(widget.maxWidth, screenWidth - m * 2),
    );
    final Rect? pill = _pill();
    if (pill == null) return (full, 0);
    final bool ltr = dir == TextDirection.ltr;
    final double room = ltr ? pill.right - m : screenWidth - pill.left - m;
    if (room >= full) return (full, 0);
    final double comfort = math.min(AnchoredWindowLook.comfortWidth, full);
    if (room >= comfort) return (room, 0);
    final double shift = comfort - math.max(0, room);
    return (comfort, ltr ? shift : -shift);
  }

  /// The anchor control's rect on screen, or null before it is laid out.
  Rect? _pill() {
    final RenderObject? box = widget.anchorKey.currentContext
        ?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  /// Scale origin of the window: the anchor control's middle on the
  /// window's top edge (the window always hangs under its control). The
  /// window's start edge is the anchor's end edge less its width, plus
  /// the sideways [shift] (mirrored in right-to-left).
  Alignment _origin(double width, double shift, TextDirection dir) {
    final Rect? pill = _pill();
    if (pill == null) return AlignmentDirectional.topEnd.resolve(dir);
    final double left = dir == TextDirection.ltr
        ? pill.right - width + shift
        : pill.left + shift;
    return anchoredGrowOrigin(
      button: pill,
      windowLeft: left,
      windowWidth: width,
      below: true,
    );
  }

  Widget _overlay(BuildContext context) {
    final Widget? child = _child;
    if (child == null || !widget.shown) return const SizedBox.shrink();
    final Size screen = MediaQuery.sizeOf(context);
    final TextDirection dir = Directionality.of(context);
    final Alignment target = AlignmentDirectional.bottomEnd.resolve(dir);
    final Alignment follower = AlignmentDirectional.topEnd.resolve(dir);
    // While the keyboard is up (a window with a search field), the window
    // also stops above it, so its rows never sit under the keys.
    final double keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final Rect? anchor = keyboard > 0 ? _pill() : null;
    final double maxHeight = math.min(
      screen.height * AnchoredWindowLook.maxHeightFraction,
      anchor == null
          ? double.infinity
          : math.max(
              AnchoredWindowLook.rowMinHeight,
              screen.height -
                  keyboard -
                  anchor.bottom -
                  AnchoredWindowLook.anchorGap.dy -
                  AnchoredWindowLook.margin,
            ),
    );
    // Expanded so the barrier covers the whole screen; the window itself
    // is a loose child placed by the follower.
    return SizedBox.expand(
      child: Stack(
        children: <Widget>[
          // A clear barrier: a tap anywhere outside the window closes it and
          // does not reach the video (no pause, no like).
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !widget.open,
              child: GestureDetector(
                key: ValueKey<String>(widget.barrierKey),
                behavior: HitTestBehavior.opaque,
                onTap: widget.onDismiss,
                excludeFromSemantics: true,
              ),
            ),
          ),
          CompositedTransformFollower(
            link: widget.link,
            showWhenUnlinked: false,
            offset: AnchoredWindowLook.anchorGap,
            targetAnchor: target,
            followerAnchor: follower,
            // Placed at layout time, after the pills: the width is capped
            // to the room before the pill's end edge (on screen, 8 dp
            // margins), sliding toward the end only when that room is
            // smaller than a comfortable width.
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints _) {
                final (double width, double shift) = _fit(screen.width, dir);
                return Transform.translate(
                  offset: Offset(shift, 0),
                  child: IgnorePointer(
                    ignoring: !widget.open,
                    child: FadeTransition(
                      opacity: _curve,
                      child: ScaleTransition(
                        scale: _scale,
                        alignment: _origin(width, shift, dir),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: width,
                            minWidth: width,
                            maxHeight: maxHeight,
                          ),
                          child: AnchoredWindowSurface(
                            child: Semantics(
                              explicitChildNodes: true,
                              label: widget.semanticLabel,
                              child: KeyedSubtree(
                                key: ValueKey<String>(widget.windowKey),
                                child: child,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The window surface: the theme's raised colour, 12 dp corners and a
/// soft shadow. Shared by [AnchoredWindowHost] and the anchored window
/// route of `showStashWindow` (D60.5).
class AnchoredWindowSurface extends StatelessWidget {
  const AnchoredWindowSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: StashPalette.of(context).raised,
    shadowColor: Theme.of(context).colorScheme.shadow,
    elevation: AnchoredWindowLook.elevation,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AnchoredWindowLook.radius),
    ),
    child: child,
  );
}

/// The scrolling body of a window: it sizes to its content but never past
/// the host's cap, and builds its rows lazily (40 saved filters stay
/// cheap); the [scrollKey] lets tests drive the list inside.
class AnchoredWindowFrame extends StatelessWidget {
  const AnchoredWindowFrame({
    super.key,
    required this.children,
    this.scrollKey,
    this.label,
    this.header,
  });

  final List<Widget> children;
  final Key? scrollKey;
  final String? label;

  /// Pinned above the scrolling rows (the sort window's direction toggle),
  /// so it stays in reach however long the list is.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final Widget list = ListView(
      key: scrollKey,
      shrinkWrap: true,
      padding: EdgeInsets.only(top: header == null ? 6 : 2, bottom: 6),
      children: children,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: header == null
          ? list
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(padding: const EdgeInsets.only(top: 6), child: header),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: StashPalette.of(context).outlineVariant,
                ),
                Flexible(child: list),
              ],
            ),
    );
  }
}

/// A full-width window row, at least 48 dp tall, with an optional accent
/// check on the right when selected.
class AnchoredWindowRow extends StatelessWidget {
  const AnchoredWindowRow({
    super.key,
    required this.onTap,
    required this.child,
    this.semanticLabel,
    this.selected = false,
    this.toggled,
    this.enabled = true,
    this.showCheck = false,
    this.divider = false,
  });

  final VoidCallback onTap;
  final Widget child;
  final String? semanticLabel;
  final bool selected;
  final bool? toggled;
  final bool enabled;
  final bool showCheck;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return StashPressable(
      onTap: enabled ? onTap : null,
      semanticLabel: semanticLabel,
      selected: selected,
      toggled: toggled,
      isButton: true,
      excludeSemantics: true,
      pressScale: StashTokens.pressScaleRow,
      borderRadius: BorderRadius.circular(AnchoredWindowLook.radius - 2),
      child: Container(
        constraints: const BoxConstraints(
          minHeight: AnchoredWindowLook.rowMinHeight,
        ),
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? p.fill : Colors.transparent,
          borderRadius: BorderRadius.circular(AnchoredWindowLook.radius - 2),
          border: divider
              ? Border(bottom: BorderSide(color: p.outlineVariant))
              : null,
        ),
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          children: <Widget>[
            Expanded(child: child),
            if (showCheck) ...<Widget>[
              const SizedBox(width: StashTokens.space2),
              Icon(
                Icons.check_rounded,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A small upper-case section label inside a window.
class AnchoredWindowSection extends StatelessWidget {
  const AnchoredWindowSection(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, StashTokens.space3, 14, 2),
    child: Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: StashPalette.of(context).textTertiary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.1,
        ),
      ),
    ),
  );
}
