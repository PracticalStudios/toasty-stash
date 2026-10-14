import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Color maths for the D96 depth ladders and the D101 custom themes.
///
/// A direct port of `mockups/decisions/themes/src/gen_palettes.py` and the
/// `derive()` helpers of `themes-custom.html`, so the built-in ladders come
/// out with the exact colors the owner approved. WCAG 2 contrast, CIELAB
/// (D65) and small blend helpers only; no theme roles live here.

/// Opaque color from 8-bit channels.
Color rgb8(int r, int g, int b) => Color.fromARGB(
  0xFF,
  r.clamp(0, 255).toInt(),
  g.clamp(0, 255).toInt(),
  b.clamp(0, 255).toInt(),
);

int _r(Color c) => (c.toARGB32() >> 16) & 0xFF;
int _g(Color c) => (c.toARGB32() >> 8) & 0xFF;
int _b(Color c) => c.toARGB32() & 0xFF;

/// `#RRGGBB` (alpha dropped).
String colorHex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// Parses `#RRGGBB` or `RRGGBB`; null when invalid.
Color? colorFromHex(String? text) {
  if (text == null) return null;
  final String t = text.trim().replaceFirst('#', '');
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(t)) return null;
  return Color(0xFF000000 | int.parse(t, radix: 16));
}

double _s2l(int c8) {
  final double c = c8 / 255;
  return c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

int _l2s(double c) {
  final double x = c.clamp(0.0, 1.0).toDouble();
  final double v = x <= 0.0031308
      ? 12.92 * x
      : 1.055 * math.pow(x, 1 / 2.4) - 0.055;
  return (v * 255).round();
}

/// WCAG relative luminance (0..1).
double luminance(Color c) =>
    0.2126 * _s2l(_r(c)) + 0.7152 * _s2l(_g(c)) + 0.0722 * _s2l(_b(c));

/// WCAG 2 contrast ratio of two colors (1..21).
double contrast(Color a, Color b) {
  final double la = luminance(a);
  final double lb = luminance(b);
  final double hi = math.max(la, lb);
  final double lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// Lowest contrast of [fg] over every color in [grounds].
double minContrast(Color fg, Iterable<Color> grounds) =>
    grounds.map((Color g) => contrast(fg, g)).reduce(math.min);

/// [a] to [b] by [t] (0..1), per channel, rounded.
Color mixColors(Color a, Color b, double t) => rgb8(
  (_r(a) + (_r(b) - _r(a)) * t).round(),
  (_g(a) + (_g(b) - _g(a)) * t).round(),
  (_b(a) + (_b(b) - _b(a)) * t).round(),
);

/// [a] mirrored across [b] (the far side of [a] from [b]), clamped.
Color reflectColor(Color a, Color b) =>
    rgb8(2 * _r(a) - _r(b), 2 * _g(a) - _g(b), 2 * _b(a) - _b(b));

/// [fg] at [alpha] over [bg].
Color overColor(Color fg, double alpha, Color bg) => rgb8(
  (_r(fg) * alpha + _r(bg) * (1 - alpha)).round(),
  (_g(fg) * alpha + _g(bg) * (1 - alpha)).round(),
  (_b(fg) * alpha + _b(bg) * (1 - alpha)).round(),
);

const double _xn = 0.95047;
const double _zn = 1.08883;

double _f(double t) => t > 216 / 24389
    ? math.pow(t, 1 / 3).toDouble()
    : (24389 / 27 * t + 16) / 116;

double _fi(double t) {
  final double t3 = t * t * t;
  return t3 > 216 / 24389 ? t3 : (116 * t - 16) / (24389 / 27);
}

/// CIELAB coordinates.
typedef Lab = ({double l, double a, double b});

/// CIELAB (D65) of [c].
Lab labOf(Color c) {
  final double r = _s2l(_r(c));
  final double g = _s2l(_g(c));
  final double b = _s2l(_b(c));
  final double x = 0.4124 * r + 0.3576 * g + 0.1805 * b;
  final double y = 0.2126 * r + 0.7152 * g + 0.0722 * b;
  final double z = 0.0193 * r + 0.1192 * g + 0.9505 * b;
  final double fx = _f(x / _xn);
  final double fy = _f(y);
  final double fz = _f(z / _zn);
  return (l: 116 * fy - 16, a: 500 * (fx - fy), b: 200 * (fy - fz));
}

/// Opaque sRGB color for CIELAB [l], [a], [b] (l clamped to 0..100).
Color colorFromLab(double l, [double a = 0, double b = 0]) {
  final double ll = l.clamp(0.0, 100.0).toDouble();
  final double fy = (ll + 16) / 116;
  final double fx = fy + a / 500;
  final double fz = fy - b / 200;
  final double x = _xn * _fi(fx);
  final double y = _fi(fy);
  final double z = _zn * _fi(fz);
  final double r = 3.2406 * x - 1.5372 * y - 0.4986 * z;
  final double g = -0.9689 * x + 1.8758 * y + 0.0415 * z;
  final double bb = 0.0557 * x - 0.2040 * y + 1.0570 * z;
  return rgb8(_l2s(r), _l2s(g), _l2s(bb));
}

/// Moves [c] in CIELAB lightness, keeping its hue, until it clears [floor]
/// on every ground (the generator's `ensure`).
Color ensureContrast(
  Color c,
  List<Color> grounds,
  double floor, {
  required bool lighter,
}) {
  final Lab lab = labOf(c);
  double l = lab.l;
  Color cur = c;
  for (int i = 0; i < 400; i++) {
    if (grounds.every((Color g) => contrast(cur, g) >= floor)) return cur;
    l += lighter ? 0.25 : -0.25;
    cur = colorFromLab(l, lab.a, lab.b);
  }
  return cur;
}

/// Moves [c] along HSL lightness (hue and saturation kept) one point at a
/// time toward lighter ([lighter]) or darker until it clears [floor] on
/// every ground; returns [c] itself when it already does.
Color nudgeLightness(
  Color c,
  List<Color> grounds,
  double floor, {
  required bool lighter,
}) {
  HSLColor hsl = HSLColor.fromColor(c);
  Color cur = c;
  for (int i = 0; i < 100; i++) {
    if (minContrast(cur, grounds) >= floor - 1e-9) return cur;
    hsl = hsl.withLightness(
      (hsl.lightness + (lighter ? 0.01 : -0.01)).clamp(0.0, 1.0).toDouble(),
    );
    cur = hsl.toColor();
  }
  return cur;
}

/// Moves [c] toward [target] in 3% mixes (up to 300 steps) until it clears
/// [floor] on every ground; returns [c] itself when it already does.
Color pushToward(
  Color c,
  Color target,
  List<Color> grounds,
  double floor,
) {
  Color cur = c;
  for (int i = 0; i < 300; i++) {
    if (minContrast(cur, grounds) >= floor - 1e-9) return cur;
    cur = mixColors(cur, target, 0.03);
  }
  return cur;
}
