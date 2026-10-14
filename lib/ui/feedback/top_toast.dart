import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/toast_tokens.dart';
import '../../app/theme/tokens.dart';
import '../foundation/motion.dart';
import '../foundation/pressable.dart';
import '../states/spinner.dart';
import 'toast_slice.dart';

/// The themed toast, with a single animated face slice and optional action.
class StashToast extends StatelessWidget {
  const StashToast({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.animateSlice = true,
    this.onDismiss,
    this.busy = false,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Whether the badge's single pop may play.
  final bool animateSlice;

  /// Exposed to screen readers as the "dismiss" action, so TalkBack users
  /// can clear it early without a swipe (D166.1 "always dismissible").
  /// Null keeps it timeout-only.
  final VoidCallback? onDismiss;

  /// D212: a busy toast draws a spinner where the words go; [message] is
  /// still the screen-reader label.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return _CompanionToast(
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      animateSlice: animateSlice,
      onDismiss: onDismiss,
      busy: busy,
    );
  }
}

/// The raised companion (mockup `.banner` in Q1 A): raised surface from the
/// theme, theme text, a hairline and a soft shadow, the face-slice badge at
/// the start, then the message with the optional action in the theme
/// accent below it.
///
/// Layout as drawn (`.banner`, `align-items:center`): the badge and the
/// words are centred against each other, so a one-line message sits on the
/// badge's middle. The action word starts in line with the message, at
/// the drawn spot below it; its
/// 48 dp touch target extends to the end of and below the word (into the
/// toast's bottom padding) instead of centring the word in it.
class _CompanionToast extends StatelessWidget {
  const _CompanionToast({
    required this.message,
    required this.actionLabel,
    required this.onAction,
    required this.animateSlice,
    required this.onDismiss,
    required this.busy,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool animateSlice;
  final VoidCallback? onDismiss;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme texts = Theme.of(context).textTheme;
    final bool hasAction = actionLabel != null;
    return Semantics(
      container: true,
      liveRegion: true,
      onDismiss: onDismiss,
      child: Material(
        type: MaterialType.transparency,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: p.raised,
            borderRadius: const BorderRadius.all(
              Radius.circular(StashTokens.radiusLg),
            ),
            border: Border.all(
              color: p.outline,
              width: StashToastTokens.raisedBorder,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: StashToastTokens.raisedShadow,
                blurRadius: StashToastTokens.raisedShadowBlur,
                offset: const Offset(0, StashToastTokens.raisedShadowDy),
              ),
            ],
          ),
          child: Padding(
            // With an action, the lower part of its touch target stands in
            // for the bottom padding, so the toast stays close to the drawn
            // height while the target keeps 48 dp.
            padding: hasAction
                ? StashToastTokens.raisedPaddingWithAction
                : StashToastTokens.raisedPadding,
            child: Row(
              children: <Widget>[
                // With an action the bottom padding lives inside the
                // action's target, so give it back to the badge: it then
                // centres on the visible block, as drawn.
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    bottom: hasAction
                        ? StashToastTokens.raisedPaddingBottom
                        : 0,
                  ),
                  child: StashToastSlice(animate: animateSlice),
                ),
                const SizedBox(width: StashToastTokens.badgeGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // D212: a busy toast shows a spinner, and its message
                      // is the spinner's screen-reader label.
                      if (busy)
                        StashSpinner(semanticLabel: message)
                      else
                        Text(
                          message,
                          style: (texts.bodyMedium ?? const TextStyle())
                              .copyWith(
                                color: p.textPrimary,
                                fontWeight: FontWeight.w700,
                                height: StashToastTokens.wordsLineHeight,
                              ),
                        ),
                      if (hasAction)
                        StashPressable(
                          onTap: onAction,
                          semanticLabel: actionLabel,
                          excludeSemantics: true,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: StashToastTokens.actionTarget,
                              minHeight: StashToastTokens.actionTarget,
                            ),
                            child: Align(
                              alignment: AlignmentDirectional.topStart,
                              widthFactor: 1,
                              heightFactor: 1,
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  top: StashToastTokens.actionGap,
                                  end: StashToastTokens.actionEndPad,
                                ),
                                child: Text(
                                  actionLabel!,
                                  style: (texts.labelLarge ?? const TextStyle())
                                      .copyWith(
                                        color: p.link,
                                        fontWeight: FontWeight.w700,
                                        height:
                                            StashToastTokens.wordsLineHeight,
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Handle for a shown toast.
class StashToastHandle {
  StashToastHandle._(this._state);
  final _ToastHostState? Function() _state;

  /// Starts the exit animation (no-op when already gone).
  void dismiss() => _state()?._dismiss();
}

OverlayEntry? _currentEntry;
_ToastHostState? _currentState;

final Expando<bool> _removedEntries = Expando<bool>('removedToastEntry');

/// Removes [entry] at most once: a toast replaced while it is leaving is
/// removed by the replace, and its leave animation must not remove it again.
void _removeOnce(OverlayEntry entry) {
  if (_removedEntries[entry] ?? false) return;
  _removedEntries[entry] = true;
  // No `mounted` check: an entry replaced before its first build is not
  // mounted yet, and skipping it here left it in the overlay forever (an
  // invisible but tappable toast). The flag alone prevents a double remove.
  entry.remove();
}

/// Shows a top toast banner, replacing any toast already showing
/// (MOTION-SPEC §3): slides down from −20 px over 400 ms on the sheet
/// curve, stays 2.8 s (5 s with an action), leaves up with a fade over
/// 240 ms on the exit curve. Reduced motion: instant in/out.
///
/// D177: all messages use the raised companion and support swipe dismissal.
StashToastHandle showStashToast(
  BuildContext context, {
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
  bool busy = false,
}) {
  final OverlayState overlay = Overlay.of(context, rootOverlay: true);
  final OverlayEntry? previous = _currentEntry;
  _currentEntry = null;
  _currentState = null;
  if (previous != null) _removeOnce(previous);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (BuildContext context) => _ToastHost(
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      busy: busy,
      onAttached: (_ToastHostState s) => _currentState = s,
      onGone: () {
        if (identical(_currentEntry, entry)) {
          _currentEntry = null;
          _currentState = null;
        }
        _removeOnce(entry);
      },
    ),
  );
  _currentEntry = entry;
  overlay.insert(entry);
  return StashToastHandle._(
    () => identical(_currentEntry, entry) ? _currentState : null,
  );
}

class _ToastHost extends StatefulWidget {
  const _ToastHost({
    required this.message,
    required this.actionLabel,
    required this.onAction,
    required this.busy,
    required this.onAttached,
    required this.onGone,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool busy;
  final ValueChanged<_ToastHostState> onAttached;
  final VoidCallback onGone;

  @override
  State<_ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<_ToastHost> with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  late final AnimationController _snap = AnimationController(
    vsync: this,
    duration: StashTokens.durPressRelease,
  );
  Timer? _dwell;

  /// Total drag of the dismiss gesture, in logical pixels.
  Offset _drag = Offset.zero;

  /// The drag the released gesture hands back to [_snap], so a drag that
  /// missed the threshold returns instead of jumping.
  Animation<Offset?>? _settle;

  bool _leaving = false;

  /// Fingers currently on the toast. While any is down the dwell timer
  /// does not clear it; a dwell that ran out meanwhile clears it on lift.
  int _held = 0;

  /// The dwell ran out while a finger held the toast.
  bool _dwellDue = false;

  @override
  void initState() {
    super.initState();
    widget.onAttached(this);
    _snap.addStatusListener(_onSnapStatus);
  }

  void _onDwell() {
    if (_held > 0) {
      _dwellDue = true;
      return;
    }
    unawaited(_dismiss());
  }

  void _onPointerDown(PointerDownEvent _) => _held++;

  void _onPointerUp(PointerEvent _) {
    if (_held > 0) _held--;
    if (_held == 0 && _dwellDue) {
      _dwellDue = false;
      unawaited(_dismiss());
    }
  }

  /// A snap-back that reached home leaves no drag behind, so the next
  /// drag starts from zero instead of adding to the last one.
  void _onSnapStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _settle == null) return;
    if (!mounted) return;
    setState(() {
      _settle = null;
      _drag = Offset.zero;
    });
  }

  /// Takes the surface over from a running snap-back where it is, so a
  /// finger that grabs it mid-return moves it from there.
  void _grab() {
    if (_settle == null) return;
    final Offset here = _dragOffset;
    _snap.stop();
    _settle = null;
    _drag = here;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.status == AnimationStatus.dismissed && !_leaving) {
      _c.duration = StashMotion.of(context, StashTokens.durToastIn);
      _c.forward();
      // TalkBack on and an action to use: no timer (Material's own rule),
      // so the toast stays until used, swiped or dismissed by the reader.
      final bool lasting =
          widget.actionLabel != null &&
          MediaQuery.accessibleNavigationOf(context);
      if (!lasting) {
        _dwell = Timer(
          widget.actionLabel == null
              ? StashTokens.toastDwell
              : StashTokens.toastDwellAction,
          _onDwell,
        );
      }
    }
  }

  Future<void> _dismiss() async {
    if (_leaving || !mounted) return;
    _dwell?.cancel();
    setState(() => _leaving = true);
    _c.duration = StashMotion.of(context, StashTokens.durToastOut);
    await _c.reverse(from: 1);
    widget.onGone();
  }

  void _onPanDown(DragDownDetails _) {
    if (_leaving) return;
    setState(_grab);
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (_leaving) return;
    setState(() {
      _grab();
      _drag += d.delta;
    });
  }

  void _onPanEnd(DragEndDetails d) {
    if (_leaving) return;
    final Offset release = _drag;
    final double speed = d.velocity.pixelsPerSecond.distance;
    // A swipe always clears it: far enough, or fast enough (D166.1
    // "always dismissible", any direction).
    if (release.distance >= StashToastTokens.swipeDismiss ||
        speed >= StashToastTokens.swipeFling) {
      unawaited(_dismiss());
      return;
    }
    if (StashMotion.reduced(context)) {
      setState(() => _drag = Offset.zero);
      return;
    }
    setState(() {
      _settle = Tween<Offset?>(
        begin: release,
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: _snap, curve: StashTokens.easeOut));
    });
    _snap.forward(from: 0);
  }

  void _onPanCancel() {
    if (_leaving || _drag == Offset.zero) return;
    if (StashMotion.reduced(context)) {
      setState(() => _drag = Offset.zero);
      return;
    }
    setState(() {
      _settle = Tween<Offset?>(
        begin: _drag,
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: _snap, curve: StashTokens.easeOut));
    });
    _snap.forward(from: 0);
  }

  /// How far the surface has been dragged, following [_snap] home.
  Offset get _dragOffset {
    if (_settle == null) return _drag;
    return _settle!.value ?? Offset.zero;
  }

  @override
  void dispose() {
    _dwell?.cancel();
    _c.dispose();
    _snap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double top = MediaQuery.paddingOf(context).top + StashTokens.space2;
    final bool track = !StashMotion.reduced(context);
    // Reduced motion keeps the swipe (the only dismiss, D166.1) but skips
    // the drag-follow and the fade: a qualifying swipe just clears it.
    return Positioned(
      top: top,
      left: StashTokens.space4,
      right: StashTokens.space4,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: StashTokens.readableMaxWidth,
          ),
          child: ListenableBuilder(
            listenable: Listenable.merge(<Listenable>[_c, _snap]),
            builder: (BuildContext context, Widget? child) {
              final double t = _leaving
                  ? StashTokens.easeOut.transform(1 - _c.value)
                  : StashTokens.easeSheet.transform(_c.value);
              final double dy = _leaving
                  ? -StashTokens.toastTravelOut * t
                  : -StashTokens.toastTravelIn * (1 - t);
              // Read inside the builder so a snap-back repaints each frame.
              final Offset drag = track ? _dragOffset : Offset.zero;
              // Past a third of the way the surface fades as it goes, so the
              // gesture reads as "it is leaving" before the threshold lands.
              final double fade = track
                  ? (1 - _fadeProgress(drag)).clamp(0.0, 1.0)
                  : 1;
              final double opacity = (_leaving ? 1 - t : t) * fade;
              return Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(drag.dx, dy + drag.dy),
                  child: child,
                ),
              );
            },
            child: Listener(
              // Counts fingers without joining the gesture arena, so
              // the dwell never clears a toast that is being held.
              onPointerDown: _onPointerDown,
              onPointerUp: _onPointerUp,
              onPointerCancel: _onPointerUp,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onPanDown: _onPanDown,
                onPanUpdate: _onPanUpdate,
                onPanEnd: _onPanEnd,
                onPanCancel: _onPanCancel,
                child: _toast(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _toast() => StashToast(
    message: widget.message,
    busy: widget.busy,
    actionLabel: widget.actionLabel,
    onDismiss: () => unawaited(_dismiss()),
    onAction: widget.onAction == null
        ? null
        : () {
            widget.onAction!();
            _dismiss();
          },
  );

  /// 0 at rest, 1 at the dismiss threshold.
  static double _fadeProgress(Offset drag) {
    if (drag.distance == 0) return 0;
    final double k = drag.distance / StashToastTokens.swipeDismiss;
    if (k <= StashToastTokens.swipeFadeFrom) return 0;
    return ((k - StashToastTokens.swipeFadeFrom) /
            (1 - StashToastTokens.swipeFadeFrom))
        .clamp(0.0, 1.0);
  }
}
