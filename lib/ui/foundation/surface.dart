import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// The colour of the surface a widget sits on (D51.4): the page, a sheet,
/// a raised panel. Media that does not fill its card or thumbnail box
/// shows this colour in the empty area, so letterbox bars read as part of
/// the surface instead of a band of their own.
///
/// [StashSurface.colorOf] takes the nearest of:
/// * a [StashSurface] (for panels that paint their own colour with a
///   `DecoratedBox` or `Container`, not a [Material]);
/// * an opaque [Material] (the page's `Scaffold`, bottom sheets, side
///   sheets, dialogs, menus);
/// and falls back to the theme's page colour ([StashPalette.wall]).
class StashSurface extends InheritedWidget {
  const StashSurface({super.key, required this.color, required super.child});

  /// The colour this widget's subtree sits on.
  final Color color;

  /// The surface colour at [context]. Rebuilds [context] when the theme or
  /// an enclosing [StashSurface] changes. Walks the ancestors once per
  /// build (not per frame).
  static Color colorOf(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    Color? found;
    InheritedElement? surface;
    context.visitAncestorElements((Element e) {
      final Widget w = e.widget;
      if (w is StashSurface) {
        found = w.color;
        surface = e as InheritedElement;
        return false;
      }
      if (w is Material) {
        final Color? c = _materialColor(w, theme);
        if (c != null) {
          found = c;
          return false;
        }
      }
      return true;
    });
    if (surface != null) context.dependOnInheritedElement(surface!);
    return found ?? StashPalette.of(context).wall;
  }

  /// The opaque colour [m] paints, or null (transparent or see-through).
  static Color? _materialColor(Material m, ThemeData theme) {
    final Color? c = switch (m.type) {
      MaterialType.transparency => null,
      MaterialType.card => m.color ?? theme.cardColor,
      _ => m.color ?? theme.canvasColor,
    };
    if (c == null || c.a < 1) return null;
    return c;
  }

  @override
  bool updateShouldNotify(StashSurface oldWidget) => oldWidget.color != color;
}
