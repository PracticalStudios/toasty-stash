import 'dart:convert';

import 'package:flutter/material.dart';

import 'theme_colors.dart';
import 'theme_ladder.dart';
import 'theme_math.dart';
import 'theme_roles.dart';
import 'tokens.dart';

/// The colors the Advanced editor lets a person set (D101.1: the six colors
/// people care about, plus the accent which is a recipe field of its own).
/// Everything else in the palette is derived and checked.
enum AdvancedRole {
  wall,
  surface,
  raised,
  textPrimary,
  textMuted,
  like;

  static AdvancedRole? byName(String name) {
    for (final AdvancedRole r in values) {
      if (r.name == name) return r;
    }
    return null;
  }
}

/// One color the guard-rails moved (D101.1: "the editor says so").
@immutable
class ThemeFix {
  const ThemeFix({
    required this.role,
    required this.from,
    required this.to,
    required this.need,
    this.ratioOnly = false,
  });

  /// [StashThemeColors] role name that was moved (`textMuted`, `accent`,
  /// `link`, `like`, `starEmpty`, `surface`, `danger`, ...).
  final String role;
  final Color from;
  final Color to;

  /// The contrast it had to reach.
  final double need;

  /// True for the cards-vs-ground rule (surface differs from the ground by
  /// at least [ThemeRecipe.groundSeparation]), which is not a text floor.
  final bool ratioOnly;
}

/// One pair the app's WCAG test pins, evaluated for a palette.
@immutable
class ContrastCheck {
  const ContrastCheck._(
    this.what,
    this.fgRole,
    this.bgRole,
    this.fg,
    this.bg,
    this.floor,
    this.ratio,
  );

  /// Short key of the pair (`primaryText`, `mutedText`, `link`, ...).
  final String what;
  final String fgRole;
  final String bgRole;
  final Color fg;
  final Color bg;

  /// 4.5 for text, 3 for graphics.
  final double floor;
  final double ratio;

  bool get passes => ratio >= floor - 1e-9;
}

/// Every pair `test/app/theme/theme_colors_test.dart` pins, for [c].
List<ContrastCheck> contrastChecks(StashThemeColors c) {
  final List<ContrastCheck> out = <ContrastCheck>[];
  void add(
    String what,
    String fgRole,
    String bgRole,
    Color fg,
    Color bg,
    double floor,
  ) => out.add(
    ContrastCheck._(what, fgRole, bgRole, fg, bg, floor, contrast(fg, bg)),
  );
  final Map<String, Color> grounds = <String, Color>{
    'wall': c.wall,
    'surface': c.surface,
    'card': c.card,
    'raised': c.raised,
  };
  grounds.forEach((String n, Color g) {
    add('primaryText', 'textPrimary', n, c.textPrimary, g, 4.5);
    add('mutedText', 'textMuted', n, c.textMuted, g, 4.5);
  });
  // OC194 F2: links, tertiary text and danger text also sit on sheets
  // (raised) and chips (fill), and danger text on grouped lists (surface).
  add('tertiaryText', 'textTertiary', 'wall', c.textTertiary, c.wall, 4.5);
  add(
    'tertiaryText',
    'textTertiary',
    'surface',
    c.textTertiary,
    c.surface,
    4.5,
  );
  add('tertiaryText', 'textTertiary', 'raised', c.textTertiary, c.raised, 4.5);
  add('tertiaryText', 'textTertiary', 'fill', c.textTertiary, c.fill, 4.5);
  add('textOnChip', 'textPrimary', 'fill', c.textPrimary, c.fill, 4.5);
  add('mutedOnChip', 'textMuted', 'fill', c.textMuted, c.fill, 4.5);
  add('link', 'link', 'wall', c.link, c.wall, 4.5);
  add('link', 'link', 'surface', c.link, c.surface, 4.5);
  add('link', 'link', 'raised', c.link, c.raised, 4.5);
  add('link', 'link', 'fill', c.link, c.fill, 4.5);
  add('dangerText', 'dangerInk', 'wall', c.dangerInk, c.wall, 4.5);
  add('dangerText', 'dangerInk', 'surface', c.dangerInk, c.surface, 4.5);
  add('dangerText', 'dangerInk', 'card', c.dangerInk, c.card, 4.5);
  add('dangerText', 'dangerInk', 'raised', c.dangerInk, c.raised, 4.5);
  add('dangerText', 'dangerInk', 'fill', c.dangerInk, c.fill, 4.5);
  add(
    'toastText',
    'onInverseSurface',
    'inverseSurface',
    c.onInverseSurface,
    c.inverseSurface,
    4.5,
  );
  add(
    'toastAction',
    'inverseAction',
    'inverseSurface',
    c.inverseAction,
    c.inverseSurface,
    4.5,
  );
  add('inkOnAccent', 'onAccent', 'accent', c.onAccent, c.accent, 4.5);
  add(
    'inkOnButton',
    'onNeutralFill',
    'neutralFill',
    c.onNeutralFill,
    c.neutralFill,
    4.5,
  );
  add('inkOnDanger', 'onDanger', 'danger', c.onDanger, c.danger, 4.5);
  add(
    'textOnAccentTint',
    'textPrimary',
    'accentTint',
    c.textPrimary,
    overColor(c.accent, StashTokens.accentSoftOpacity, c.card),
    4.5,
  );
  for (final String n in <String>['wall', 'card', 'raised']) {
    final Color g = grounds[n]!;
    add('accent', 'accent', n, c.accent, g, 3);
    add('litStar', 'star', n, c.star, g, 3);
    add('unlitStar', 'starEmpty', n, c.starEmpty, g, 3);
    add('like', 'like', n, c.like, g, 3);
    add('success', 'success', n, c.success, g, 3);
    add('queued', 'queued', n, c.queued, g, 3);
  }
  add('accentPressed', 'accentPressed', 'wall', c.accentPressed, c.wall, 3);
  return out;
}

/// A palette rebuilt from a [ThemeRecipe], the colors the guard-rails moved
/// and the lowest text contrast it reaches.
@immutable
class DerivedTheme {
  const DerivedTheme(this.colors, this.fixes, this.minText, this.checks);
  final StashThemeColors colors;
  final List<ThemeFix> fixes;

  /// Lowest ratio among the 4.5:1 text pairs.
  final double minText;
  final List<ContrastCheck> checks;

  /// True when every pinned pair meets its floor.
  bool get allPass => checks.every((ContrastCheck c) => c.passes);
}

/// The stored form of a custom theme (D101.7): a small recipe, never a
/// list of colors. The app rebuilds the palette from it, and re-runs the
/// contrast checks, every time it starts.
///
/// JSON: `{"v":1,"b":"d"|"l","d":depth,"w":warmth,"a":"#RRGGBB",
/// "c":textContrast,"x":{"role":"#RRGGBB"}}`; `w`, `a`, `c`, `x` are left
/// out at their defaults.
@immutable
class ThemeRecipe {
  const ThemeRecipe({
    this.dark = true,
    this.depth = 2,
    this.warmth = 0,
    this.accent,
    this.textContrast = 0,
    this.advanced = const <AdvancedRole, Color>{},
  });

  /// The recipe of a built-in ladder look (its depth and warmth).
  factory ThemeRecipe.forLook(StashThemeId id) => ThemeRecipe(
    dark: !id.isLight,
    depth: id.depthStep,
    warmth: id.isLight ? id.warmthStep : 0,
  );

  /// Format version written to storage.
  static const int version = 1;

  /// Cards must differ from the ground by at least this ratio.
  static const double groundSeparation = 1.08;

  /// A ground must let the extreme text color (white on dark, black on
  /// light) reach at least this ratio, so text can meet its floor on it.
  static const double groundReadable = 6.0;

  /// Minimum contrast of text on its grounds (the app's WCAG floor).
  static const double textFloor = 4.5;

  /// Muted-text targets of the three "Text contrast" steps.
  static const List<double> textTargets = <double>[4.5, 6.5, 8.5];

  /// Base look family: a dark or a light ladder.
  final bool dark;

  /// Depth step on the base ladder (dark 0..8, light 0..6).
  final int depth;

  /// Warmth step -3 (cool) .. +3 (Paper); light looks only.
  final int warmth;

  /// Accent color; null: the base look's own.
  final Color? accent;

  /// 0 standard, 1 higher, 2 highest muted-text contrast.
  final int textContrast;

  /// Advanced colors (only the ones the person set).
  final Map<AdvancedRole, Color> advanced;

  int get depthMax =>
      dark ? StashLadder.darkSteps - 1 : StashLadder.lightSteps - 1;

  /// Clamps every field to its range and drops what does not apply.
  ThemeRecipe normalized() => ThemeRecipe(
    dark: dark,
    depth: depth.clamp(0, depthMax).toInt(),
    warmth: dark
        ? 0
        : warmth.clamp(StashLadder.warmthMin, StashLadder.warmthMax).toInt(),
    accent: accent,
    textContrast: textContrast.clamp(0, 2).toInt(),
    advanced: advanced,
  );

  ThemeRecipe copyWith({
    bool? dark,
    int? depth,
    int? warmth,
    Color? accent,
    bool clearAccent = false,
    int? textContrast,
    Map<AdvancedRole, Color>? advanced,
  }) => ThemeRecipe(
    dark: dark ?? this.dark,
    depth: depth ?? this.depth,
    warmth: warmth ?? this.warmth,
    accent: clearAccent ? null : (accent ?? this.accent),
    textContrast: textContrast ?? this.textContrast,
    advanced: advanced ?? this.advanced,
  );

  Map<String, Object?> toJson() {
    final ThemeRecipe n = normalized();
    return <String, Object?>{
      'v': version,
      'b': n.dark ? 'd' : 'l',
      'd': n.depth,
      if (n.warmth != 0) 'w': n.warmth,
      if (n.accent != null) 'a': colorHex(n.accent!),
      if (n.textContrast != 0) 'c': n.textContrast,
      if (n.advanced.isNotEmpty)
        'x': <String, String>{
          for (final AdvancedRole r in AdvancedRole.values)
            if (n.advanced[r] != null) r.name: colorHex(n.advanced[r]!),
        },
    };
  }

  /// Reads a stored recipe; a missing or unusable one gives null, a field
  /// out of range is clamped and an unreadable color is dropped.
  static ThemeRecipe? fromJson(Object? json) {
    if (json is! Map) return null;
    final Object? b = json['b'];
    if (b != 'd' && b != 'l') return null;
    int intOf(Object? v, int fallback) => v is num ? v.round() : fallback;
    final Map<AdvancedRole, Color> adv = <AdvancedRole, Color>{};
    final Object? x = json['x'];
    if (x is Map) {
      x.forEach((Object? k, Object? v) {
        final AdvancedRole? role = k is String ? AdvancedRole.byName(k) : null;
        final Color? color = v is String ? colorFromHex(v) : null;
        if (role != null && color != null) adv[role] = color;
      });
    }
    final Object? a = json['a'];
    return ThemeRecipe(
      dark: b == 'd',
      depth: intOf(json['d'], b == 'd' ? 2 : 3),
      warmth: intOf(json['w'], 0),
      accent: a is String ? colorFromHex(a) : null,
      textContrast: intOf(json['c'], 0),
      advanced: adv,
    ).normalized();
  }

  String get _key => jsonEncode(toJson());

  @override
  bool operator ==(Object other) => other is ThemeRecipe && other._key == _key;

  @override
  int get hashCode => _key.hashCode;

  static final Map<String, DerivedTheme> _cache = <String, DerivedTheme>{};

  /// Rebuilds the palette and re-runs the contrast checks.
  DerivedTheme derive() {
    final String key = _key;
    final DerivedTheme? hit = _cache[key];
    if (hit != null) return hit;
    if (_cache.length > 96) _cache.clear();
    return _cache[key] = _derive(normalized());
  }
}

Color _bar(Color wall) => Color(0xF5000000 | (wall.toARGB32() & 0xFFFFFF));

DerivedTheme _derive(ThemeRecipe r) {
  final Map<AdvancedRole, Color> adv = r.advanced;
  final StashThemeColors base = r.dark
      ? StashLadder.dark(r.depth)
      : StashLadder.light(r.depth, r.warmth);
  final Map<String, Color> c = base.toRoles();
  final List<ThemeFix> fixes = <ThemeFix>[];
  const Color white = Color(0xFFFFFFFF);
  const Color ink = Color(0xFF0F0F0F);

  // Advanced grounds: derive the rest of the ground ladder from what was set.
  if (adv.containsKey(AdvancedRole.wall) ||
      adv.containsKey(AdvancedRole.surface) ||
      adv.containsKey(AdvancedRole.raised)) {
    final Color wall = adv[AdvancedRole.wall] ?? c['wall']!;
    final bool dk = luminance(wall) < 0.25;
    final Color toward = dk ? white : const Color(0xFF000000);
    c['wall'] = wall;
    if (adv[AdvancedRole.surface] == null && adv[AdvancedRole.wall] != null) {
      c['surface'] = mixColors(wall, toward, dk ? .054 : .05);
    }
    if (adv[AdvancedRole.raised] == null && adv[AdvancedRole.wall] != null) {
      c['raised'] = mixColors(wall, white, dk ? .103 : .75);
    }
    if (adv[AdvancedRole.surface] != null) {
      c['surface'] = adv[AdvancedRole.surface]!;
    }
    if (adv[AdvancedRole.raised] != null) {
      c['raised'] = adv[AdvancedRole.raised]!;
    }
    final Color surface = c['surface']!;
    c['fill'] = surface;
    c['fillStrong'] = mixColors(surface, toward, .07);
    c['outline'] = mixColors(wall, toward, .2);
    c['outlineVariant'] = mixColors(wall, toward, .12);
    c['cardHover'] = mixColors(surface, toward, .03);
    c['steel'] = surface;
    c['card'] = dk ? surface : wall;
    c['skeleton'] = dk ? c['fill']! : c['fillStrong']!;
    if (dk != r.dark) {
      // The ground crossed to the other family: take the non-ground roles
      // (text, state colors, toast) of that family's reference look.
      final Map<String, Color> ref =
          (dk ? StashLadder.dark(2) : StashLadder.light(3)).toRoles();
      for (final String k in <String>[
        'textPrimary',
        'textMuted',
        'textTertiary',
        'accent',
        'accentPressed',
        'link',
        'onAccent',
        'like',
        'star',
        'starEmpty',
        'danger',
        'dangerInk',
        'onDanger',
        'success',
        'queued',
        'skeletonHighlight',
        'inverseSurface',
        'onInverseSurface',
        'inverseAction',
        'neutralFill',
        'onNeutralFill',
      ]) {
        c[k] = ref[k]!;
      }
    }
  }
  c['tabBarBackground'] = _bar(c['wall']!);
  if (adv[AdvancedRole.textPrimary] != null) {
    final Color t = adv[AdvancedRole.textPrimary]!;
    c['textPrimary'] = t;
    c['star'] = t;
    c['neutralFill'] = t;
    c['onNeutralFill'] = c['wall']!;
    c['inverseSurface'] = t;
  }
  if (adv[AdvancedRole.textMuted] != null) {
    c['textMuted'] = adv[AdvancedRole.textMuted]!;
    c['textTertiary'] = adv[AdvancedRole.textMuted]!;
  }
  if (adv[AdvancedRole.like] != null) c['like'] = adv[AdvancedRole.like]!;
  if (r.accent != null) {
    c['accent'] = r.accent!;
    c['accentPressed'] = mixColors(r.accent!, const Color(0xFF000000), .1);
  }

  final bool dk = luminance(c['wall']!) < 0.25;
  const Color black = Color(0xFF000000);
  final Color toward = dk ? white : black;
  final Color away = dk ? black : white;
  List<Color> of(List<String> roles) => <Color>[
    for (final String k in roles) c[k]!,
  ];
  List<Color> g4 = <Color>[];
  List<Color> g5 = <Color>[];
  List<Color> g3 = <Color>[];
  Color tint = white;
  void refresh() {
    g4 = of(<String>['wall', 'surface', 'raised', 'fill']);
    g5 = of(<String>['wall', 'surface', 'card', 'raised', 'fill']);
    g3 = of(<String>['wall', 'card', 'raised']);
    tint = overColor(c['accent']!, StashTokens.accentSoftOpacity, c['card']!);
  }

  refresh();

  void fixed(String role, Color before, double need, {bool ratioOnly = false}) {
    if (c[role] != before) {
      fixes.add(
        ThemeFix(
          role: role,
          from: before,
          to: c[role]!,
          need: need,
          ratioOnly: ratioOnly,
        ),
      );
    }
  }

  // Guard-rails on the grounds: (1) a ground that neither white nor black
  // text could read on (a mid grey) moves toward the far side, so text can
  // reach its floor; (2) cards differ from the ground. Two passes settle
  // the two rules against each other.
  final Map<String, Color> groundsBefore = <String, Color>{
    for (final String k in <String>['wall', 'surface', 'raised']) k: c[k]!,
  };
  bool separated = false;
  final Color textExtreme = dk ? white : black;

  /// Moves the surface (and the tones that sit on it) off the wall until
  /// they differ by [ThemeRecipe.groundSeparation]. Runs inside the pass
  /// loop and again after the accent-tint loop, which can move card,
  /// surface and fill after this pass (OC194 F5). [log] adds the move to
  /// the fix list; [keepTint] prefers the side that keeps the accent tint,
  /// the accent graphic and primary text readable, so the move cannot undo
  /// the tint rail that ran just before it.
  void separate({required bool log, bool keepTint = false}) {
    if (contrast(c['surface']!, c['wall']!) >= ThemeRecipe.groundSeparation) {
      return;
    }
    final Color before = c['surface']!;
    Color pick(Color target) {
      Color s = before;
      for (
        int i = 0;
        i < 60 && contrast(s, c['wall']!) < ThemeRecipe.groundSeparation;
        i++
      ) {
        s = mixColors(s, target, .02);
      }
      return s;
    }

    bool tintOk(Color s) {
      final Color card = c['card'] == before ? s : c['card']!;
      final Color tint = overColor(
        c['accent']!,
        StashTokens.accentSoftOpacity,
        card,
      );
      return contrast(c['textPrimary']!, tint) >= ThemeRecipe.textFloor &&
          minContrast(c['accent']!, <Color>[c['wall']!, s, c['raised']!]) >= 3;
    }

    Color s = pick(toward);
    if (contrast(textExtreme, s) < ThemeRecipe.groundReadable) s = pick(away);
    if (keepTint && !tintOk(s)) {
      final Color alt = pick(away);
      if (tintOk(alt)) s = alt;
    }
    for (final String k in <String>['surface', 'fill', 'steel', 'card']) {
      if (c[k] == before) c[k] = s;
    }
    separated = true;
    if (log) {
      fixes.add(
        ThemeFix(
          role: 'surface',
          from: before,
          to: c['surface']!,
          need: ThemeRecipe.groundSeparation,
          ratioOnly: true,
        ),
      );
    }
  }

  for (int pass = 0; pass < 2; pass++) {
    final Map<String, Color> moved = <String, Color>{};
    for (final String k in <String>[
      'wall',
      'surface',
      'raised',
      'fill',
      'card',
      'steel',
    ]) {
      final Color before = c[k]!;
      c[k] = moved[colorHex(before)] ??= pushToward(before, away, <Color>[
        textExtreme,
      ], ThemeRecipe.groundReadable);
    }
    separate(log: false);
  }
  for (final MapEntry<String, Color> e in groundsBefore.entries) {
    if (c[e.key] == e.value) continue;
    final bool ratio = e.key == 'surface' && separated;
    fixes.add(
      ThemeFix(
        role: e.key,
        from: e.value,
        to: c[e.key]!,
        need: ratio ? ThemeRecipe.groundSeparation : ThemeRecipe.groundReadable,
        ratioOnly: ratio,
      ),
    );
  }
  c['tabBarBackground'] = _bar(c['wall']!);
  c['cardHover'] = c['cardHover']!;
  refresh();

  // "Text contrast" is the person's choice, so it is not logged as a fix.
  final double target = ThemeRecipe.textTargets[r.textContrast];
  if (target > ThemeRecipe.textFloor) {
    c['textMuted'] = pushToward(c['textMuted']!, toward, g4, target);
    c['textTertiary'] = pushToward(c['textTertiary']!, toward, g4, target);
  }

  // Guard-rails: the app's WCAG floors, whatever the person picked.
  void hsl(String k, List<Color> grounds, double floor) {
    final Color before = c[k]!;
    c[k] = nudgeLightness(before, grounds, floor, lighter: dk);
    fixed(k, before, floor);
  }

  hsl('accent', g3, 3);
  refresh();
  for (final String k in <String>['textPrimary', 'textMuted']) {
    final Color before = c[k]!;
    // Primary text also has to read on the soft accent tint (selected rows).
    c[k] = pushToward(
      before,
      toward,
      k == 'textPrimary' ? <Color>[...g4, tint] : g4,
      ThemeRecipe.textFloor,
    );
    fixed(k, before, ThemeRecipe.textFloor);
  }
  {
    final Color before = c['textTertiary']!;
    c['textTertiary'] = pushToward(before, toward, g5, ThemeRecipe.textFloor);
    fixed('textTertiary', before, ThemeRecipe.textFloor);
  }
  // Guard-rail: the soft accent tint (selected rows) must stay readable
  // under the primary text; a too-loud accent is toned down first, else the
  // card moves away from the text color.
  {
    final Color accentBefore = c['accent']!;
    for (int i = 0; i < 150; i++) {
      tint = overColor(c['accent']!, StashTokens.accentSoftOpacity, c['card']!);
      if (contrast(c['textPrimary']!, tint) >= ThemeRecipe.textFloor) break;
      final HSLColor h = HSLColor.fromColor(c['accent']!);
      final Color a = h
          .withLightness(
            (h.lightness + (dk ? -.01 : .01)).clamp(0.0, 1.0).toDouble(),
          )
          .toColor();
      if (a != c['accent'] && minContrast(a, g3) >= 3) {
        c['accent'] = a;
        continue;
      }
      final Color card0 = c['card']!;
      final Color moved = mixColors(card0, away, .05);
      for (final String k in <String>['card', 'surface', 'steel', 'fill']) {
        if (c[k] == card0) c[k] = moved;
      }
      refresh();
    }
    fixed('accent', accentBefore, 3);
    refresh();
  }
  // The tint loop can move card, surface and fill after the separation
  // pass above: cards must still differ from the ground (OC194 F5), without
  // undoing the tint rail that just ran.
  separate(log: true, keepTint: true);
  refresh();
  if (adv[AdvancedRole.textPrimary] != null) {
    // Colors that follow the text color follow its corrected value.
    c['star'] = c['textPrimary']!;
    c['neutralFill'] = c['textPrimary']!;
    c['inverseSurface'] = c['textPrimary']!;
  }
  if (r.accent != null) {
    // A picked accent colors links too when it is readable on every ground
    // a link sits on (text floor; a 3:1 accent stays for graphics only).
    if (minContrast(c['accent']!, g5) >= 4.5) c['link'] = c['accent']!;
    c['accentPressed'] = nudgeLightness(
      c['accentPressed']!,
      <Color>[c['wall']!],
      3,
      lighter: dk,
    );
  } else {
    c['accentPressed'] = nudgeLightness(
      c['accentPressed']!,
      <Color>[c['wall']!],
      3,
      lighter: dk,
    );
  }
  hsl('link', g5, ThemeRecipe.textFloor);
  hsl('like', g3, 3);
  hsl('starEmpty', g3, 3);
  hsl('success', g3, 3);
  hsl('queued', g3, 3);
  {
    // Danger text sits in cards, chips and sheets, not only on the wall.
    final Color before = c['danger']!;
    c['danger'] = nudgeLightness(
      before,
      g5,
      ThemeRecipe.textFloor,
      lighter: dk,
    );
    c['dangerInk'] = c['danger']!;
    fixed('danger', before, ThemeRecipe.textFloor);
  }
  if (contrast(c['star']!, c['wall']!) < 3 ||
      contrast(c['star']!, c['raised']!) < 3) {
    c['star'] = c['textPrimary']!;
  }

  // Inks on fills: near-black or white, whichever reads better (pure black
  // when a mid-tone fill needs it), kept when the look's own ink passes.
  Color bestInk(Color fill) {
    final Color best = contrast(ink, fill) >= contrast(white, fill)
        ? ink
        : white;
    if (contrast(best, fill) >= 4.5) return best;
    return contrast(black, fill) > contrast(best, fill) ? black : best;
  }

  Color inkOn(Color current, Color fill) =>
      contrast(current, fill) >= 4.5 ? current : bestInk(fill);

  if (r.accent != null) {
    c['onAccent'] = bestInk(c['accent']!);
  } else {
    c['onAccent'] = inkOn(c['onAccent']!, c['accent']!);
  }
  c['onDanger'] = inkOn(c['onDanger']!, c['danger']!);
  c['onNeutralFill'] = inkOn(c['onNeutralFill']!, c['neutralFill']!);
  c['onInverseSurface'] = inkOn(c['onInverseSurface']!, c['inverseSurface']!);
  c['inverseAction'] = nudgeLightness(
    c['inverseAction']!,
    <Color>[c['inverseSurface']!],
    4.5,
    lighter:
        contrast(white, c['inverseSurface']!) >=
        contrast(black, c['inverseSurface']!),
  );

  final StashThemeColors out = stashColorsFromRoles(
    c,
    brightness: dk ? Brightness.dark : Brightness.light,
  );
  final List<ContrastCheck> checks = contrastChecks(out);
  final double minText = checks
      .where((ContrastCheck k) => k.floor >= 4.5)
      .map((ContrastCheck k) => k.ratio)
      .reduce((double a, double b) => a < b ? a : b);
  return DerivedTheme(out, List<ThemeFix>.unmodifiable(fixes), minText, checks);
}
