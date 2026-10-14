/// Reels Details (D51.2; round 1 `mockups/reels/index.html` and round 2
/// `round2.html`). Long content, so no drawer (D58.10, D60.5): on phones
/// it is a full page over the reel, on tablets a side panel at the end
/// edge over a 45 % scrim (D26.1). It closes with the X, a tap on the
/// scrim, or back (D47: the first back closes it). Reduced motion: it
/// appears and goes at once, without sliding. It follows the app theme
/// (D40), unlike the always-dark chrome over the video.
///
/// The sheets are drawn in the root overlay so they cover the app's
/// bottom bar (the Reels page runs under it); the Reels screen shows them
/// only while it is on screen.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// Sizes (mockup `.side`, `.sh-h`, `.sbody`).
abstract final class ReelsSheetLook {
  /// Side panel: 86 % of the width, at most 420 dp.
  static const double sideFraction = 0.86;
  static const double sideMax = 420;

  static const double radius = StashTokens.radiusLg;
  static const double bodySide = 20;
  static const double titleSize = 18;
  static const double subtitleSize = 13;
  static const Duration slide = Duration(milliseconds: 280);

  /// Tablets (shortest side ≥ 600 dp) show Details as a side panel.
  static bool isTablet(Size window) => window.shortestSide >= 600;
}

/// What the host shows: a full page (phones) or a side panel (tablets).
enum ReelsSheetPlace { page, side }

/// Shows [child] as a page or panel while [open]; moves it away when
/// closed and keeps the last content until it is gone.
class ReelsSheetHost extends StatefulWidget {
  const ReelsSheetHost({
    super.key,
    required this.open,
    required this.place,
    required this.sheetKey,
    required this.child,
    required this.onDismiss,
    required this.shown,
  });

  final bool open;
  final ReelsSheetPlace place;

  /// Key of the sheet surface (`reels-details-sheet`).
  final String sheetKey;
  final Widget? child;
  final VoidCallback onDismiss;

  /// The Reels screen is on screen; the root-overlay sheet shows only then.
  final bool shown;

  @override
  State<ReelsSheetHost> createState() => _ReelsSheetHostState();
}

class _ReelsSheetHostState extends State<ReelsSheetHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: ReelsSheetLook.slide,
  );
  final OverlayPortalController _portal = OverlayPortalController();
  Widget? _child;
  late ReelsSheetPlace _place = widget.place;
  late String _key = widget.sheetKey;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((AnimationStatus s) {
      if (s == AnimationStatus.dismissed && mounted) {
        setState(() => _child = null);
        _sync();
      }
    });
    if (widget.open && widget.child != null) {
      _child = widget.child;
      _c.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _c.duration = StashMotion.of(context, ReelsSheetLook.slide);
    if (widget.open && _c.status == AnimationStatus.dismissed) {
      _c.forward();
    }
    _sync();
  }

  @override
  void didUpdateWidget(ReelsSheetHost old) {
    super.didUpdateWidget(old);
    _c.duration = StashMotion.of(context, ReelsSheetLook.slide);
    if (widget.open && widget.child != null) {
      _child = widget.child;
      _place = widget.place;
      _key = widget.sheetKey;
      if (!old.open || _c.status == AnimationStatus.reverse) _c.forward();
    } else if (old.open && !widget.open) {
      if (_c.duration == Duration.zero || !widget.shown) {
        _c.value = 0;
        _child = null;
      } else {
        _c.reverse();
      }
    }
    _sync();
  }

  /// The portal shows while there is something to draw and Reels is on
  /// screen.
  void _sync() {
    final bool want = _child != null && widget.shown;
    if (want == _portal.isShowing) return;
    // Show / hide may not run during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bool now = _child != null && widget.shown;
      if (now && !_portal.isShowing) _portal.show();
      if (!now && _portal.isShowing) _portal.hide();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _portal,
    overlayLocation: OverlayChildLocation.rootOverlay,
    overlayChildBuilder: _overlay,
    child: const SizedBox.shrink(),
  );

  Widget _overlay(BuildContext context) {
    final Widget? child = _child;
    if (child == null || _c.isDismissed && !widget.open) {
      return const SizedBox.shrink();
    }
    final StashPalette p = StashPalette.of(context);
    final Size window = MediaQuery.sizeOf(context);
    final bool side = _place == ReelsSheetPlace.side;
    final Animation<double> curve = CurvedAnimation(
      parent: _c,
      curve: StashTokens.easeSheet,
      reverseCurve: StashTokens.easeOut.flipped,
    );
    final Widget surface = Material(
      key: ValueKey<String>(_key),
      color: side ? p.surface : p.wall,
      clipBehavior: Clip.antiAlias,
      shape: side
          ? RoundedRectangleBorder(
              borderRadius: const BorderRadiusDirectional.horizontal(
                start: Radius.circular(ReelsSheetLook.radius),
              ).resolve(Directionality.of(context)),
            )
          : const RoundedRectangleBorder(),
      child: child,
    );
    if (!side) {
      // The full page: fades in with a short rise (none under reduced
      // motion); it covers the reel, so there is no scrim.
      return FadeTransition(
        opacity: curve,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(curve),
          child: IgnorePointer(
            ignoring: !widget.open,
            child: SizedBox.expand(child: surface),
          ),
        ),
      );
    }
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: FadeTransition(
            opacity: _c,
            child: IgnorePointer(
              // Closing: touches reach the video at once.
              ignoring: !widget.open,
              child: GestureDetector(
                key: const ValueKey<String>('reels-sheet-scrim'),
                behavior: HitTestBehavior.opaque,
                onTap: widget.onDismiss,
                child: const ColoredBox(color: StashTokens.overlayScrim),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          top: 0,
          bottom: 0,
          end: 0,
          width: math.min(
            window.width * ReelsSheetLook.sideFraction,
            ReelsSheetLook.sideMax,
          ),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(
                Directionality.of(context) == TextDirection.rtl ? -1.02 : 1.02,
                0,
              ),
              end: Offset.zero,
            ).animate(curve),
            child: surface,
          ),
        ),
      ],
    );
  }
}

/// Inside of the page or panel: a header with title, subtitle and the X
/// (a back arrow on the full page), and the scrolling body.
class ReelsSheetFrame extends StatelessWidget {
  const ReelsSheetFrame({
    super.key,
    required this.title,
    required this.children,
    required this.onClose,
    this.subtitle,
    this.side = false,
    this.body,
    this.titleMaxLines,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  /// Replaces the scrolling body of [children] (a page that scrolls its
  /// own list, D197); it gets the space under the header.
  final Widget? body;

  /// Caps the title's lines (ellipsis); null lets it wrap freely.
  final int? titleMaxLines;
  final VoidCallback onClose;
  final bool side;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: safe.top + (side ? StashTokens.space3 : StashTokens.space1),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            ReelsSheetLook.bodySide,
            10,
            StashTokens.space2,
            6,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: StashTokens.space2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          key: const ValueKey<String>('reels-sheet-title'),
                          maxLines: titleMaxLines,
                          overflow: titleMaxLines == null
                              ? null
                              : TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: ReelsSheetLook.titleSize,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty)
                        Text(
                          subtitle!,
                          key: const ValueKey<String>('reels-sheet-subtitle'),
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: ReelsSheetLook.subtitleSize,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              StashPressable(
                key: const ValueKey<String>('reels-sheet-close'),
                onTap: onClose,
                semanticLabel: l.reelsClose,
                tooltip: l.reelsClose,
                excludeSemantics: true,
                borderRadius: const BorderRadius.all(
                  Radius.circular(StashTokens.minTouchTarget / 2),
                ),
                child: Icon(Icons.close_rounded, size: 22, color: p.textMuted),
              ),
            ],
          ),
        ),
        if (body case final Widget b)
          Expanded(child: b)
        else
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                ReelsSheetLook.bodySide,
                0,
                ReelsSheetLook.bodySide,
                StashTokens.space5 + safe.bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
      ],
    );
  }
}

/// Upper-case section label (mockup `.sec`): 11 sp, wide tracking, the
/// tertiary text colour, 16 dp above its rows.
class ReelsSheetSection extends StatelessWidget {
  const ReelsSheetSection(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: StashTokens.space4, bottom: 4),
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

/// A full-width sheet row, at least 52 dp tall, with a divider under it
/// (mockup `.row`).
class ReelsSheetRow extends StatelessWidget {
  const ReelsSheetRow({
    super.key,
    required this.onTap,
    required this.child,
    this.semanticLabel,
    this.selected,
    this.toggled,
    this.enabled = true,
    this.isLink = false,
    this.divider = true,
  });

  final VoidCallback? onTap;
  final Widget child;
  final String? semanticLabel;
  final bool? selected;
  final bool? toggled;
  final bool enabled;
  final bool isLink;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return StashPressable(
      onTap: enabled ? onTap : null,
      semanticLabel: semanticLabel,
      selected: selected,
      toggled: toggled,
      isLink: isLink,
      isButton: !isLink,
      excludeSemantics: semanticLabel != null,
      pressScale: StashTokens.pressScaleRow,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.radiusSm),
      ),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          border: divider
              ? Border(bottom: BorderSide(color: p.outlineVariant))
              : null,
        ),
        alignment: AlignmentDirectional.centerStart,
        child: child,
      ),
    );
  }
}

/// A pill chip in a 48 dp touch row (mockup `.chip`): filled white when
/// selected.
class ReelsSheetChip extends StatelessWidget {
  const ReelsSheetChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.semanticLabel,
    this.square = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? semanticLabel;

  /// Tag chips have 6 dp corners.
  final bool square;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final double r = square ? StashTokens.radiusSm : 17;
    return StashPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: semanticLabel ?? label,
      excludeSemantics: true,
      borderRadius: BorderRadius.all(Radius.circular(r)),
      child: Container(
        constraints: BoxConstraints(minHeight: square ? 30 : 34),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? p.textPrimary : p.raised,
          borderRadius: BorderRadius.circular(r),
          border: Border.all(
            color: selected ? p.textPrimary : p.outlineVariant,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? p.wall : p.textPrimary,
            fontSize: square ? 12.5 : 13.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// The sheets' switch (mockup `.sw`): a 44 x 26 dp track, the accent when
/// on, a 20 dp thumb that slides (at once under reduced motion). Display
/// only; its row handles the tap.
class ReelsSwitch extends StatelessWidget {
  const ReelsSwitch({super.key, required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final Duration d = StashMotion.of(
      context,
      const Duration(milliseconds: 150),
    );
    return AnimatedContainer(
      key: const ValueKey<String>('reels-switch'),
      duration: d,
      width: 44,
      height: 26,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: value ? Theme.of(context).colorScheme.primary : p.fillStrong,
        borderRadius: BorderRadius.circular(13),
      ),
      child: AnimatedAlign(
        duration: d,
        curve: StashTokens.easeSheet,
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: p.textPrimary,
            shape: BoxShape.circle,
          ),
          child: const SizedBox.square(dimension: 20),
        ),
      ),
    );
  }
}

/// A rounded action pill (mockup `.abtn`): icon and label on the raised
/// fill, 36 dp tall in a 48 dp touch row.
class ReelsSheetAction extends StatelessWidget {
  const ReelsSheetAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
    this.toggled,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;
  final bool? toggled;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return StashPressable(
      onTap: onTap,
      toggled: toggled,
      semanticLabel: label,
      excludeSemantics: true,
      borderRadius: const BorderRadius.all(Radius.circular(18)),
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 14, 4),
        decoration: BoxDecoration(
          color: p.raised,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 20, color: iconColor ?? p.textPrimary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
