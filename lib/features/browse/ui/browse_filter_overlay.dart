import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// Tablet Browse filters as an overlay (owner finding O-F8): nothing sits
/// beside the grid at rest, so [child] (the results) always has the full
/// width. While [open], [panel] slides in from the start edge over a
/// scrim; a scrim tap or system back calls [onClose].
///
/// Motion (MOTION-SPEC §3 sheet row): enter 400 ms on the sheet curve with
/// the scrim fading in; exit 260 ms on the exit curve. Instant under
/// reduced motion. The panel is built only while it shows.
class BrowseFilterOverlay extends StatefulWidget {
  const BrowseFilterOverlay({
    super.key,
    required this.open,
    required this.onClose,
    required this.panel,
    required this.child,
    this.closeLabel,
  });

  final bool open;

  /// Spoken name of the scrim (closes the panel); the filter panel's by
  /// default. The folders panel (C8) uses the same overlay.
  final String? closeLabel;
  final VoidCallback onClose;
  final Widget panel;
  final Widget child;

  static const Duration enterDuration = Duration(milliseconds: 400);
  static const Duration exitDuration = Duration(milliseconds: 260);

  @override
  State<BrowseFilterOverlay> createState() => _BrowseFilterOverlayState();
}

class _BrowseFilterOverlayState extends State<BrowseFilterOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: BrowseFilterOverlay.enterDuration,
    reverseDuration: BrowseFilterOverlay.exitDuration,
    value: widget.open ? 1 : 0,
  );

  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _c,
    curve: StashTokens.easeSheet,
    reverseCurve: StashTokens.easeOut.flipped,
  );

  @override
  void didUpdateWidget(BrowseFilterOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.open == widget.open) return;
    if (StashMotion.reduced(context)) {
      _c.value = widget.open ? 1 : 0;
    } else if (widget.open) {
      _c.forward();
    } else {
      _c.reverse();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.open,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop && widget.open) widget.onClose();
      },
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          widget.child,
          AnimatedBuilder(
            animation: _c,
            builder: (BuildContext context, Widget? panel) {
              if (_c.isDismissed) return const SizedBox.shrink();
              final double t = _curve.value;
              final bool rtl = Directionality.of(context) == TextDirection.rtl;
              return Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  Semantics(
                    button: true,
                    label:
                        widget.closeLabel ??
                        AppLocalizations.of(context).browseFilterClose,
                    onTap: widget.open ? widget.onClose : null,
                    child: GestureDetector(
                      key: const ValueKey<String>('browse-filter-scrim'),
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      onTap: widget.open ? widget.onClose : null,
                      child: ColoredBox(
                        color: StashTokens.overlayScrim.withValues(
                          alpha: StashTokens.overlayScrim.a * t,
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionalTranslation(
                      translation: Offset((rtl ? 1 : -1) * (1 - t), 0),
                      child: panel,
                    ),
                  ),
                ],
              );
            },
            child: widget.panel,
          ),
        ],
      ),
    );
  }
}
