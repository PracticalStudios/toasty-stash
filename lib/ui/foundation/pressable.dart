import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import 'haptics.dart';
import 'motion.dart';
import 'tap_anchor.dart';

/// Shared interaction shell for every tappable component (DESIGN-SYSTEM §5
/// state contract; MOTION-SPEC §5 rule 1 "no dead taps").
///
/// Provides, in one place:
/// * pressed — scale to [pressScale] in 90 ms on the exit curve, spring
///   release in 180 ms, plus a pressed state layer;
/// * hovered — hover state layer (tablet pointer);
/// * focused — a visible accent ring drawn outside the control, so it never
///   reads as the inset selection outline;
/// * disabled — no gestures, optional dimming, `enabled: false` semantics;
/// * a touch target of at least [minTarget] (48×48 by default) even when
///   the visual is smaller;
/// * keyboard activation (Enter/Space) through [ActivateIntent].
///
/// Under reduced motion the scale step is skipped; the state layer still
/// shows the press.
class StashPressable extends StatefulWidget {
  const StashPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.semanticValue,
    this.semanticHint,
    this.selected,
    this.toggled,
    this.isButton = true,
    this.isLink = false,
    this.isHeader = false,
    this.expanded,
    this.excludeSemantics = false,
    this.pressScale = StashTokens.pressScale,
    this.releaseDuration = StashTokens.durPressRelease,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(StashTokens.radiusMd),
    ),
    this.minTarget = const Size.square(StashTokens.minTouchTarget),
    this.dimWhenDisabled = true,
    this.showStateLayer = true,
    this.stateLayerScale = 1,
    this.focusNode,
    this.autofocus = false,
    this.tooltip,
  });

  /// The visual.
  final Widget child;

  /// Tap / keyboard activate. Null (with [onLongPress] null) disables.
  final VoidCallback? onTap;

  /// Long-press (context menu, INTERACTION-MOTION-SPEC §5 row 11).
  final VoidCallback? onLongPress;

  /// Screen-reader label. Components pass caller-supplied text only.
  final String? semanticLabel;

  /// Screen-reader value (for example progress or state).
  final String? semanticValue;

  /// Screen-reader hint.
  final String? semanticHint;

  /// Selected state for screen readers (null = not selectable).
  final bool? selected;

  /// Toggled state for screen readers (null = not a toggle).
  final bool? toggled;

  /// Announce as a button.
  final bool isButton;

  /// Announce as a link.
  final bool isLink;

  /// Announce as a heading.
  final bool isHeader;

  /// Expanded state for disclosure controls (null = not expandable).
  final bool? expanded;

  /// Drop the child's own semantics (the label says everything).
  final bool excludeSemantics;

  /// Scale while pressed.
  final double pressScale;

  /// Length of the spring release after a press.
  final Duration releaseDuration;

  /// Shape of the state layer and focus ring.
  final BorderRadius borderRadius;

  /// Minimum hit area; the visual is centered inside it.
  final Size minTarget;

  /// Dim the visual when disabled.
  final bool dimWhenDisabled;

  /// Paint hover/focus/press ink over the visual.
  final bool showStateLayer;

  /// Scales the interaction tint, preserving the hover/focus/press states.
  final double stateLayerScale;

  final FocusNode? focusNode;
  final bool autofocus;

  /// Optional tooltip (pointer hover / long-press on icon-only controls).
  /// Excluded from semantics because [semanticLabel] already names it.
  final String? tooltip;

  bool get enabled => onTap != null || onLongPress != null;

  @override
  State<StashPressable> createState() => _StashPressableState();
}

class _StashPressableState extends State<StashPressable> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    // Windows opened by a tap hang from the tapped control (D60.5).
    StashTapAnchor.ensureTracking();
  }

  void _setPressed(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  void didUpdateWidget(StashPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _pressed = false;
      _hovered = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.enabled;
    final bool reduced = StashMotion.reduced(context);
    final StashPalette palette = StashPalette.of(context);

    final double layer = !enabled || !widget.showStateLayer
        ? 0
        : _pressed
        ? StashTokens.statePressOpacity
        : _focused
        ? StashTokens.stateFocusOpacity
        : _hovered
        ? StashTokens.stateHoverOpacity
        : 0;

    Widget visual = AnimatedContainer(
      duration: StashMotion.of(context, StashTokens.durMicro),
      curve: StashTokens.easeEmphasized,
      foregroundDecoration: BoxDecoration(
        color: palette.textPrimary.withValues(
          alpha: layer * widget.stateLayerScale,
        ),
        borderRadius: widget.borderRadius,
      ),
      child: widget.child,
    );

    visual = AnimatedScale(
      scale: _pressed && !reduced ? widget.pressScale : 1,
      duration: reduced
          ? Duration.zero
          : _pressed
          ? StashTokens.durPressMin
          : widget.releaseDuration,
      curve: _pressed ? StashTokens.easeOut : StashTokens.springPop,
      child: visual,
    );

    // Focus ring outside the control (offset = ring + gap).
    visual = Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        visual,
        if (_focused && enabled)
          PositionedDirectional(
            start: -StashTokens.focusRingOffset,
            top: -StashTokens.focusRingOffset,
            end: -StashTokens.focusRingOffset,
            bottom: -StashTokens.focusRingOffset,
            child: IgnorePointer(
              child: DecoratedBox(
                key: const ValueKey<String>('stash-focus-ring'),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: palette.action,
                    width: StashTokens.focusRingWidth,
                  ),
                  borderRadius: widget.borderRadius.add(
                    const BorderRadius.all(
                      Radius.circular(StashTokens.focusRingOffset),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    if (!enabled && widget.dimWhenDisabled) {
      visual = Opacity(opacity: StashTokens.disabledOpacity, child: visual);
    }

    Widget target = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: widget.minTarget.width,
        minHeight: widget.minTarget.height,
      ),
      child: Align(widthFactor: 1, heightFactor: 1, child: visual),
    );

    target = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: widget.onTap == null ? null : (_) => _setPressed(true),
      onTapUp: widget.onTap == null ? null : (_) => _setPressed(false),
      onTapCancel: widget.onTap == null ? null : () => _setPressed(false),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              _setPressed(false);
              StashHaptics.longPress();
              widget.onLongPress!();
            },
      child: target,
    );

    // Hover tracked straight from the pointer so a tablet trackpad or mouse
    // shows the hover layer before any click switches focus highlighting.
    target = MouseRegion(
      onEnter: enabled ? (_) => setState(() => _hovered = true) : null,
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: target,
    );

    target = FocusableActionDetector(
      enabled: enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onShowFocusHighlight: (bool v) {
        if (_focused != v) setState(() => _focused = v);
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (ActivateIntent intent) {
            widget.onTap?.call();
            return null;
          },
        ),
      },
      child: target,
    );

    if (widget.tooltip != null) {
      target = Tooltip(
        message: widget.tooltip,
        excludeFromSemantics: true,
        child: target,
      );
    }

    return Semantics(
      container: true,
      button: widget.isButton && !widget.isLink,
      link: widget.isLink,
      header: widget.isHeader,
      expanded: widget.expanded,
      enabled: enabled,
      selected: widget.selected,
      toggled: widget.toggled,
      label: widget.semanticLabel,
      value: widget.semanticValue,
      hint: widget.semanticHint,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      excludeSemantics: widget.excludeSemantics,
      child: target,
    );
  }
}
