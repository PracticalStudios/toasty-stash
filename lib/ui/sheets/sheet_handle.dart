import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';

/// The drag handle at the top of every bottom sheet (owner finding
/// CAP-1). It looks like the Material handle (a 32 x 4 bar in a 48 dp
/// target, colors and size from the bottom sheet theme), is announced as
/// a "Dismiss" button, and a tap or a screen-reader tap closes the sheet.
/// Dragging still closes the sheet through the sheet's own drag.
///
/// Sheets that use it turn Material's own handle off
/// (`showDragHandle: false`), since that one only closes through screen
/// readers.
class StashSheetHandle extends StatelessWidget {
  const StashSheetHandle({super.key, this.onDismiss});

  /// What a tap does; closes the sheet's route when null.
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final BottomSheetThemeData theme = Theme.of(context).bottomSheetTheme;
    final Size size = theme.dragHandleSize ?? StashTokens.sheetDragHandle;
    final Color color = theme.dragHandleColor ?? StashPalette.of(context).textMuted;
    void dismiss() {
      final VoidCallback? custom = onDismiss;
      if (custom != null) {
        custom();
      } else {
        Navigator.maybePop(context);
      }
    }

    return Semantics(
      label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      container: true,
      button: true,
      onTap: dismiss,
      child: GestureDetector(
        key: const ValueKey<String>('sheet-handle'),
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: dismiss,
        child: SizedBox(
          width: math.max(size.width, kMinInteractiveDimension),
          height: math.max(size.height, kMinInteractiveDimension),
          child: Center(
            child: Container(
              width: size.width,
              height: size.height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(size.height / 2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A sheet body with a [StashSheetHandle] above it, laid out like
/// Material's own handle (the body starts one touch target down).
class StashHandledSheet extends StatelessWidget {
  const StashHandledSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: kMinInteractiveDimension),
          child: child,
        ),
        const StashSheetHandle(),
      ],
    );
  }
}
