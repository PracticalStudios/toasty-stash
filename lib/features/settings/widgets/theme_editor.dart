import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/accent_controller.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/theme_ladder.dart';
import '../../../app/theme/theme_math.dart';
import '../../../app/theme/theme_recipe.dart';
import '../../../app/theme/theme_setup.dart';
import '../../../app/theme/theme_swatches.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../prefs/theme_setup_actions.dart';
import 'color_picker.dart';
import 'theme_panel.dart' show themeLookLabel, themeWarmthLabel;
import 'theme_step_slider.dart';

part 'theme_editor_parts.dart';

/// The custom theme editor (D101.1): simple by default (a built-in look to
/// start from, depth, warmth, accent, text contrast) and an "Advanced"
/// section with the full palette. The guard-rails keep every text and
/// graphic pair at the app's minimum contrast automatically and the page
/// says what they moved. Save writes the recipe; leaving without saving
/// drops the edits.
class ThemeEditorPage extends ConsumerStatefulWidget {
  const ThemeEditorPage({super.key, required this.themeId});

  /// The custom theme being edited ([CustomTheme.id]).
  final String themeId;

  @override
  ConsumerState<ThemeEditorPage> createState() => _ThemeEditorPageState();
}

/// Looks the "Start from" chips offer, in the order of the decision page.
const List<StashThemeId> _startLooks = <StashThemeId>[
  StashThemeId.black,
  StashThemeId.naturalDark,
  StashThemeId.graphite,
  StashThemeId.naturalLight,
  StashThemeId.soft,
  StashThemeId.paper,
];

class _ThemeEditorPageState extends ConsumerState<ThemeEditorPage> {
  late final CustomTheme? _theme = ref
      .read(themeSetupProvider)
      .customById(widget.themeId);
  late ThemeRecipe _recipe = _theme?.recipe ?? const ThemeRecipe();

  /// The recipe as opened: leaving with edits asks first (OC194 F6).
  late final ThemeRecipe _opened = _theme?.recipe ?? const ThemeRecipe();
  late final TextEditingController _name = TextEditingController(
    text: _theme?.name ?? '',
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _dirty =>
      _theme != null &&
      (_recipe != _opened || CustomTheme.cleanName(_name.text) != _theme.name);

  /// The back button or gesture with unsaved edits: "Discard changes?".
  Future<void> _confirmDiscard() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool? discard = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: Text(l.settingsThemeDiscardTitle),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(l.settingsThemeKeepEditing),
          ),
          TextButton(
            key: const ValueKey<String>('theme-edit-discard'),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(l.settingsThemeDiscard),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  /// The Advanced reset drops every Advanced color: ask first (OC194 F6).
  Future<void> _confirmReset() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool? reset = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: Text(l.settingsThemeAdvancedResetTitle),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(l.settingsCancel),
          ),
          TextButton(
            key: const ValueKey<String>('theme-edit-adv-reset-ok'),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(l.settingsThemeAdvancedReset),
          ),
        ],
      ),
    );
    if (reset == true && mounted) {
      _edit(
        _recipe.copyWith(
          advanced: const <AdvancedRole, Color>{},
          clearAccent: true,
        ),
      );
    }
  }

  void _edit(ThemeRecipe r) => setState(() => _recipe = r.normalized());

  Future<void> _save() async {
    final CustomTheme? t = _theme;
    if (t != null) {
      await ref
          .read(themeActionsProvider)
          .saveCustom(t.copyWith(name: _name.text, recipe: _recipe));
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickAdvanced(
    AdvancedRole? role,
    String label,
    Color current,
  ) async {
    final Color? c = await showColorPickerDialog(
      context,
      title: label,
      initial: current,
    );
    if (c == null) return;
    if (role == null) {
      _edit(_recipe.copyWith(accent: c));
    } else {
      _edit(
        _recipe.copyWith(
          advanced: <AdvancedRole, Color>{..._recipe.advanced, role: c},
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    if (_theme == null) {
      return Scaffold(appBar: AppBar(title: Text(l.settingsThemeEditTitle)));
    }
    final DerivedTheme derived = _recipe.derive();
    final StashThemeColors c = derived.colors;
    final bool dark = _recipe.dark;
    final int steps = dark ? StashLadder.darkSteps : StashLadder.lightSteps;
    // A background color set in Advanced builds the ground ladder itself:
    // the depth slider can no longer move it (OC194 F6).
    final bool groundSet =
        _recipe.advanced.containsKey(AdvancedRole.wall) ||
        _recipe.advanced.containsKey(AdvancedRole.surface) ||
        _recipe.advanced.containsKey(AdvancedRole.raised);

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space4,
        StashTokens.space4,
        StashTokens.space2,
      ),
      child: Text(title, style: t.titleSmall?.copyWith(color: p.textMuted)),
    );

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.settingsThemeEditTitle),
          actions: <Widget>[
            TextButton(
              key: const ValueKey<String>('theme-edit-save'),
              onPressed: _save,
              child: Text(l.settingsThemeSave),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: StashTokens.space6),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(StashTokens.space4),
              child: TextField(
                key: const ValueKey<String>('theme-edit-name'),
                controller: _name,
                maxLength: CustomTheme.maxNameLength,
                decoration: InputDecoration(labelText: l.settingsThemeName),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
              ),
              child: _ThemePreview(colors: c),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                StashTokens.space4,
                StashTokens.space2,
                StashTokens.space4,
                0,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l.settingsThemeReadableMin(
                        derived.minText.toStringAsFixed(1),
                      ),
                      key: const ValueKey<String>('theme-edit-min'),
                      style: t.bodySmall?.copyWith(color: p.textMuted),
                    ),
                  ),
                  Text(
                    l.settingsThemeFixedCount(derived.fixes.length),
                    key: const ValueKey<String>('theme-edit-fixed-count'),
                    style: t.bodySmall?.copyWith(color: p.textMuted),
                  ),
                ],
              ),
            ),
            section(l.settingsThemeStartFrom),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
              ),
              child: Wrap(
                spacing: StashTokens.space2,
                runSpacing: StashTokens.space2,
                children: <Widget>[
                  for (final StashThemeId id in _startLooks)
                    ChoiceChip(
                      key: ValueKey<String>('theme-edit-start-${id.name}'),
                      label: Text(
                        id == StashThemeId.naturalDark
                            ? l.settingsThemeChipNaturalDark
                            : themeLookLabel(l, id),
                      ),
                      selected:
                          _recipe.advanced.isEmpty &&
                          _recipe.dark == !id.isLight &&
                          _recipe.depth == id.depthStep &&
                          _recipe.warmth == (id.isLight ? id.warmthStep : 0),
                      onSelected: (_) {
                        // Advanced colours are the person's own; a new base
                        // look keeps them (OC194 F6). The Advanced reset is
                        // the way to drop them.
                        final ThemeRecipe base = ThemeRecipe.forLook(id);
                        _edit(
                          base.copyWith(
                            accent: _recipe.accent,
                            textContrast: _recipe.textContrast,
                            advanced: _recipe.advanced,
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: StashTokens.space3),
            Card(
              margin: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ThemeStepSlider(
                    sliderKey: const ValueKey<String>('theme-edit-depth'),
                    title: l.settingsThemeDepth,
                    valueText: l.settingsThemeDepthStep(
                      _recipe.depth + 1,
                      steps,
                    ),
                    subtitle: groundSet ? l.settingsThemeDepthLocked : null,
                    value: _recipe.depth,
                    max: steps - 1,
                    onChanged: groundSet
                        ? null
                        : (int v) => _edit(_recipe.copyWith(depth: v)),
                  ),
                  if (!dark)
                    ThemeStepSlider(
                      sliderKey: const ValueKey<String>('theme-edit-warmth'),
                      title: l.settingsThemeWarmth,
                      valueText: themeWarmthLabel(l, _recipe.warmth),
                      value: _recipe.warmth - StashLadder.warmthMin,
                      max: StashLadder.warmthMax - StashLadder.warmthMin,
                      startLabel: l.settingsThemeCool,
                      endLabel: l.settingsThemeWarm,
                      onChanged: (int v) => _edit(
                        _recipe.copyWith(warmth: v + StashLadder.warmthMin),
                      ),
                    ),
                  const Divider(height: StashTokens.space5),
                  _AccentRow(
                    accent: _recipe.accent,
                    effective: c.accent,
                    onPick: (Color? a) => _edit(
                      a == null
                          ? _recipe.copyWith(clearAccent: true)
                          : _recipe.copyWith(accent: a),
                    ),
                    onCustom: () =>
                        _pickAdvanced(null, l.settingsThemeAccent, c.accent),
                  ),
                  const Divider(height: StashTokens.space5),
                  ThemeStepSlider(
                    sliderKey: const ValueKey<String>('theme-edit-contrast'),
                    title: l.settingsThemeContrast,
                    valueText: <String>[
                      l.settingsThemeContrastStandard,
                      l.settingsThemeContrastHigher,
                      l.settingsThemeContrastHighest,
                    ][_recipe.textContrast],
                    subtitle: <String>[
                      l.settingsThemeContrastStandardDesc,
                      l.settingsThemeContrastHigherDesc,
                      l.settingsThemeContrastHighestDesc,
                    ][_recipe.textContrast],
                    value: _recipe.textContrast,
                    max: 2,
                    startLabel: l.settingsThemeContrastStandard,
                    endLabel: l.settingsThemeContrastHighest,
                    onChanged: (int v) =>
                        _edit(_recipe.copyWith(textContrast: v)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: StashTokens.space3),
            Card(
              margin: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
              ),
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                key: const ValueKey<String>('theme-edit-advanced'),
                leading: Icon(Icons.palette_outlined, color: p.textMuted),
                title: Text(l.settingsThemeAdvanced),
                shape: const Border(),
                collapsedShape: const Border(),
                children: <Widget>[
                  _AdvancedRows(
                    recipe: _recipe,
                    derived: derived,
                    onPick: _pickAdvanced,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsets.all(StashTokens.space2),
                      child: TextButton(
                        key: const ValueKey<String>('theme-edit-adv-reset'),
                        onPressed:
                            _recipe.advanced.isEmpty && _recipe.accent == null
                            ? null
                            : _confirmReset,
                        child: Text(l.settingsThemeAdvancedReset),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(StashTokens.space4),
              child: _GuardRailNote(fixes: derived.fixes),
            ),
          ],
        ),
      ),
    );
  }
}

/// Accent choice: the look's own, ten swatches, or any color.
class _AccentRow extends StatelessWidget {
  const _AccentRow({
    required this.accent,
    required this.effective,
    required this.onPick,
    required this.onCustom,
  });

  final Color? accent;
  final Color effective;
  final ValueChanged<Color?> onPick;
  final VoidCallback onCustom;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    // 48 dp touch target around the 36 dp dot (OC194 F7).
    Widget dot(
      Key key,
      Color fill,
      bool on,
      VoidCallback tap, {
      Widget? child,
      String? label,
    }) => Semantics(
      button: true,
      selected: on,
      label: label ?? colorHex(fill),
      child: InkResponse(
        key: key,
        onTap: tap,
        radius: 24,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                border: Border.all(
                  color: on ? p.textPrimary : p.outline,
                  width: on ? 3 : 1,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
    final bool isSwatch =
        accent != null && stashAccentSwatches.contains(accent);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(l.settingsThemeAccent, style: t.bodyLarge)),
              Text(
                colorHex(effective),
                key: const ValueKey<String>('theme-edit-accent-hex'),
                style: t.bodyMedium?.copyWith(color: p.textMuted),
              ),
            ],
          ),
          const SizedBox(height: StashTokens.space2),
          Wrap(
            spacing: StashTokens.space2,
            runSpacing: StashTokens.space2,
            children: <Widget>[
              dot(
                const ValueKey<String>('theme-edit-accent-default'),
                effective,
                accent == null,
                () => onPick(null),
                label: l.settingsThemeAccentDefault,
                child: Icon(
                  Icons.restart_alt_rounded,
                  size: 18,
                  color: p.onAction,
                ),
              ),
              for (final Color s in stashAccentSwatches)
                dot(
                  ValueKey<String>(
                    'theme-edit-swatch-${colorHex(s).substring(1)}',
                  ),
                  s,
                  accent == s,
                  () => onPick(s),
                  label: '${swatchName(l, s)}, ${colorHex(s)}',
                ),
              dot(
                const ValueKey<String>('theme-edit-accent-custom'),
                accent != null && !isSwatch ? accent! : p.fill,
                accent != null && !isSwatch,
                onCustom,
                label: l.settingsThemeAccentCustom,
                child: Icon(
                  Icons.palette_outlined,
                  size: 18,
                  color: p.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: StashTokens.space2),
        ],
      ),
    );
  }
}

/// The seven colors of the Advanced palette with their live contrast.
class _AdvancedRows extends StatelessWidget {
  const _AdvancedRows({
    required this.recipe,
    required this.derived,
    required this.onPick,
  });

  final ThemeRecipe recipe;
  final DerivedTheme derived;
  final Future<void> Function(AdvancedRole? role, String label, Color current)
  onPick;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final StashThemeColors c = derived.colors;
    List<Color> on(List<Color> g) => g;
    final List<Color> grounds = on(<Color>[c.wall, c.surface, c.raised]);
    final List<Color> gw = on(<Color>[c.wall, c.raised]);
    // (role, key, label, effective color, chosen color, fix role, badge)
    final List<(AdvancedRole?, String, String, Color, Color?, String, String)>
    rows = <(AdvancedRole?, String, String, Color, Color?, String, String)>[
      (
        AdvancedRole.wall,
        'wall',
        l.settingsThemeRoleWall,
        c.wall,
        recipe.advanced[AdvancedRole.wall],
        'wall',
        luminance(c.wall) < .25
            ? l.settingsThemeBadgeDark
            : l.settingsThemeBadgeLight,
      ),
      (
        AdvancedRole.surface,
        'surface',
        l.settingsThemeRoleSurface,
        c.surface,
        recipe.advanced[AdvancedRole.surface],
        'surface',
        l.settingsThemeBadgeGround(
          contrast(c.surface, c.wall).toStringAsFixed(2),
        ),
      ),
      (
        AdvancedRole.raised,
        'raised',
        l.settingsThemeRoleRaised,
        c.raised,
        recipe.advanced[AdvancedRole.raised],
        'raised',
        l.settingsThemeBadgeGround(
          contrast(c.raised, c.wall).toStringAsFixed(2),
        ),
      ),
      (
        AdvancedRole.textPrimary,
        'textPrimary',
        l.settingsThemeRoleText,
        c.textPrimary,
        recipe.advanced[AdvancedRole.textPrimary],
        'textPrimary',
        l.settingsThemeBadgeRatio(
          minContrast(c.textPrimary, grounds).toStringAsFixed(1),
        ),
      ),
      (
        AdvancedRole.textMuted,
        'textMuted',
        l.settingsThemeRoleMuted,
        c.textMuted,
        recipe.advanced[AdvancedRole.textMuted],
        'textMuted',
        l.settingsThemeBadgeRatio(
          minContrast(c.textMuted, grounds).toStringAsFixed(1),
        ),
      ),
      (
        null,
        'accent',
        l.settingsThemeAccent,
        c.accent,
        recipe.accent,
        'accent',
        l.settingsThemeBadgeRatio(minContrast(c.accent, gw).toStringAsFixed(1)),
      ),
      (
        AdvancedRole.like,
        'like',
        l.settingsThemeRoleLike,
        c.like,
        recipe.advanced[AdvancedRole.like],
        'like',
        l.settingsThemeBadgeRatio(minContrast(c.like, gw).toStringAsFixed(1)),
      ),
    ];
    return Column(
      children: <Widget>[
        for (final (
              AdvancedRole? role,
              String key,
              String label,
              Color color,
              Color? chosen,
              String fixRole,
              String badge,
            )
            in rows)
          ListTile(
            key: ValueKey<String>('theme-edit-adv-$key'),
            leading: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: p.outline),
              ),
            ),
            title: Text(label),
            subtitle: Text(
              chosen != null && chosen != color
                  ? '${colorHex(color)} · ${l.settingsThemeAdvChosen(colorHex(chosen))}'
                  : colorHex(color),
            ),
            trailing: Text(
              derived.fixes.any((ThemeFix f) => f.role == fixRole)
                  ? l.settingsThemeBadgeFixed
                  : badge,
              style: TextStyle(
                color: derived.fixes.any((ThemeFix f) => f.role == fixRole)
                    ? p.queued
                    : p.textMuted,
              ),
            ),
            onTap: () => onPick(role, label, color),
          ),
      ],
    );
  }
}
