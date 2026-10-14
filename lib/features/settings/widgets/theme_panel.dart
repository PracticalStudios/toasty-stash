import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/push_transition.dart';
import '../../../app/theme/accent_controller.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/theme_ladder.dart';
import '../../../app/theme/theme_setup.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart' show showStashToast;
import '../prefs/theme_setup_actions.dart';
import 'section_views.dart' show SettingsGroupCard;
import 'theme_editor.dart';
import 'theme_step_slider.dart';
import 'toasty_buttons_panel.dart';

/// Display name of a built-in look (D96: Navy and Stash classic sit under
/// Dark look with no "was ..." subtitle).
String themeLookLabel(AppLocalizations l, StashThemeId id) => switch (id) {
  StashThemeId.naturalDark => l.settingsThemeNaturalDark,
  StashThemeId.naturalDim => l.settingsLookNavy,
  StashThemeId.naturalLight => l.settingsThemeNaturalLight,
  StashThemeId.classic => l.settingsLookStashClassic,
  StashThemeId.graphite => l.settingsLookGraphite,
  StashThemeId.black => l.settingsLookBlack,
  StashThemeId.soft => l.settingsLookSoft,
  StashThemeId.paper => l.settingsLookPaper,
  StashThemeId.toasty => l.settingsLookToasty,
  StashThemeId.toastyLight => l.settingsLookToastyLight,
};

/// The Appearance groups of the theme choice (D96, D101): Theme (mode),
/// Dark look and Light look. Under "Follow phone setting" both looks show,
/// each labeled with the phone mode that uses it.
List<Widget> themeAppearanceGroups(AppLocalizations l, ThemeMode mode) {
  final bool system = mode == ThemeMode.system;
  return <Widget>[
    SettingsGroupCard(
      title: l.settingsThemeTitle,
      children: const <Widget>[ThemeModePanel()],
    ),
    if (mode != ThemeMode.light)
      SettingsGroupCard(
        title: system ? l.settingsLookDarkPhone : l.settingsLookDark,
        children: const <Widget>[ThemeLooksPanel(dark: true)],
      ),
    if (mode != ThemeMode.dark)
      SettingsGroupCard(
        title: system ? l.settingsLookLightPhone : l.settingsLookLight,
        children: const <Widget>[ThemeLooksPanel(dark: false)],
      ),
  ];
}

/// Dark, Light, or Follow phone setting (D96.3A).
class ThemeModePanel extends ConsumerWidget {
  const ThemeModePanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ThemeMode mode = ref.watch(
      themeSetupProvider.select((ThemeSetup s) => s.mode),
    );
    final StashPalette p = StashPalette.of(context);
    Widget row(ThemeMode m, String key, IconData icon, String label) =>
        ListTile(
          key: ValueKey<String>('theme-mode-$key'),
          leading: Icon(icon, color: p.textMuted),
          title: Text(label),
          selected: m == mode,
          selectedColor: p.textPrimary,
          trailing: m == mode
              ? Icon(Icons.check_rounded, color: p.action)
              : null,
          onTap: () => ref.read(themeActionsProvider).setMode(m),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        row(
          ThemeMode.dark,
          'dark',
          Icons.dark_mode_outlined,
          l.settingsThemeModeDark,
        ),
        row(
          ThemeMode.light,
          'light',
          Icons.light_mode_outlined,
          l.settingsThemeModeLight,
        ),
        row(
          ThemeMode.system,
          'system',
          Icons.smartphone_outlined,
          l.settingsThemeModeSystem,
        ),
      ],
    );
  }
}

/// The Dark look or Light look list: built-in looks, the custom themes made
/// on that family (⋮ menu each), "New theme" at the end, and the depth
/// (and, on light looks, warmth) sliders of the selected built-in look.
class ThemeLooksPanel extends ConsumerStatefulWidget {
  const ThemeLooksPanel({super.key, required this.dark});

  /// True for the Dark look list, false for the Light look list.
  final bool dark;

  @override
  ConsumerState<ThemeLooksPanel> createState() => _ThemeLooksPanelState();
}

class _ThemeLooksPanelState extends ConsumerState<ThemeLooksPanel> {
  /// The custom theme whose name is being edited in its row.
  String? _renaming;

  bool get _dark => widget.dark;

  Future<void> _create() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final ThemeSetup s = ref.read(themeSetupProvider);
    final CustomTheme? made = await ref
        .read(themeActionsProvider)
        .createCustom(
          name: l.settingsThemeNewName(s.customs.length + 1),
          dark: _dark,
        );
    if (made == null || !mounted) return;
    await Navigator.of(context).push<void>(
      StashPushRoute<void>(
        context: context,
        builder: (BuildContext c) => ThemeEditorPage(themeId: made.id),
      ),
    );
  }

  Future<void> _menu(String action, CustomTheme t) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final ThemeActions actions = ref.read(themeActionsProvider);
    switch (action) {
      case 'edit':
        await Navigator.of(context).push<void>(
          StashPushRoute<void>(
            context: context,
            builder: (BuildContext c) => ThemeEditorPage(themeId: t.id),
          ),
        );
      case 'duplicate':
        await actions.duplicate(t.id, name: l.settingsThemeCopyName(t.name));
      case 'rename':
        setState(() => _renaming = t.id);
      case 'delete':
        final DeletedTheme? gone = await actions.delete(t.id);
        if (gone == null || !mounted) return;
        showStashToast(
          context,
          message: l.settingsThemeDeleted(t.name),
          actionLabel: l.settingsUndo,
          onAction: () => actions.restore(gone),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ThemeSetup setup = ref.watch(themeSetupProvider);
    final StashPalette p = StashPalette.of(context);
    final ThemeActions actions = ref.read(themeActionsProvider);
    final String selected = setup.lookOf(dark: _dark);
    final List<StashThemeId> builtIns = _dark
        ? ThemeSetup.darkLooks
        : ThemeSetup.lightLooks;
    final int depth = _dark ? setup.darkDepth : setup.lightDepth;
    final StashThemeId? selectedBuiltIn = StashThemeId.tryParse(selected);
    final StashThemeId activeLook = ref.watch(themeIdProvider);

    bool isSelected(StashThemeId id) {
      if (selected != id.name) return false;
      if (!id.onLadder) return true;
      return depth == id.depthStep &&
          (_dark || setup.lightWarmth == id.warmthStep);
    }

    Widget swatch(StashThemeColors c) => Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.wall,
        shape: BoxShape.circle,
        border: Border.all(color: p.outline),
      ),
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
      ),
    );

    final int steps = _dark ? StashLadder.darkSteps : StashLadder.lightSteps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final StashThemeId id in builtIns)
          ListTile(
            key: ValueKey<String>('theme-option-${id.name}'),
            leading: swatch(id.colors),
            title: Text(themeLookLabel(l, id)),
            selected: isSelected(id),
            selectedColor: p.textPrimary,
            trailing: isSelected(id)
                ? Icon(Icons.check_rounded, color: p.action)
                : null,
            onTap: () => actions.chooseLook(id.name),
          ),
        for (final CustomTheme t in setup.customsFor(dark: _dark))
          ListTile(
            key: ValueKey<String>('theme-option-${t.id}'),
            leading: swatch(t.derive().colors),
            title: _renaming == t.id
                ? _RenameField(
                    initial: t.name,
                    onDone: (String? name) {
                      setState(() => _renaming = null);
                      if (name != null) actions.rename(t.id, name);
                    },
                  )
                : Text(t.name),
            selected: selected == t.id,
            selectedColor: p.textPrimary,
            onTap: () => actions.chooseLook(t.id),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (selected == t.id)
                  Icon(Icons.check_rounded, color: p.action),
                PopupMenuButton<String>(
                  key: ValueKey<String>('theme-menu-${t.id}'),
                  tooltip: l.settingsThemeMenuSemantic,
                  icon: Icon(Icons.more_vert_rounded, color: p.textMuted),
                  onSelected: (String a) => _menu(a, t),
                  itemBuilder: (BuildContext c) => <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      key: const ValueKey<String>('theme-menu-edit'),
                      value: 'edit',
                      child: Text(l.settingsThemeEdit),
                    ),
                    PopupMenuItem<String>(
                      key: const ValueKey<String>('theme-menu-duplicate'),
                      value: 'duplicate',
                      enabled: setup.canAddCustom,
                      child: Text(l.settingsThemeDuplicate),
                    ),
                    PopupMenuItem<String>(
                      key: const ValueKey<String>('theme-menu-rename'),
                      value: 'rename',
                      child: Text(l.settingsThemeRename),
                    ),
                    PopupMenuItem<String>(
                      key: const ValueKey<String>('theme-menu-delete'),
                      value: 'delete',
                      child: Text(l.settingsThemeDelete),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ListTile(
          key: ValueKey<String>('theme-new-${_dark ? 'dark' : 'light'}'),
          leading: SizedBox(
            width: 32,
            child: Icon(Icons.add_rounded, color: p.action),
          ),
          title: Text(
            l.settingsThemeNew,
            // Text takes the link role (OC194 F2): the accent only clears
            // 3:1 as a graphic.
            style: TextStyle(color: setup.canAddCustom ? p.link : p.textMuted),
          ),
          subtitle: setup.canAddCustom
              ? null
              : Text(l.settingsThemeLimit(ThemeSetup.maxCustom)),
          enabled: setup.canAddCustom,
          onTap: setup.canAddCustom ? _create : null,
        ),
        if (selectedBuiltIn == activeLook &&
            (activeLook == StashThemeId.toasty ||
                activeLook == StashThemeId.toastyLight))
          const ToastyButtonsPanel(),
        if (selectedBuiltIn != null) const Divider(height: 1),
        if (selectedBuiltIn != null) ...<Widget>[
          ThemeStepSlider(
            sliderKey: ValueKey<String>(
              'theme-depth-${_dark ? 'dark' : 'light'}',
            ),
            title: l.settingsThemeDepth,
            valueText: l.settingsThemeDepthStep(depth + 1, steps),
            value: depth,
            max: steps - 1,
            onChanged: selectedBuiltIn.onLadder
                ? (int v) =>
                      actions.setDepth(dark: _dark, step: v, persist: false)
                : null,
            onChangeEnd: selectedBuiltIn.onLadder
                ? (int v) => actions.setDepth(dark: _dark, step: v)
                : null,
          ),
          if (!_dark)
            ThemeStepSlider(
              sliderKey: const ValueKey<String>('theme-warmth'),
              title: l.settingsThemeWarmth,
              valueText: themeWarmthLabel(l, setup.lightWarmth),
              value: setup.lightWarmth - StashLadder.warmthMin,
              max: StashLadder.warmthMax - StashLadder.warmthMin,
              startLabel: l.settingsThemeCool,
              endLabel: l.settingsThemeWarm,
              onChanged: selectedBuiltIn.onLadder
                  ? (int v) => actions.setWarmth(
                      v + StashLadder.warmthMin,
                      persist: false,
                    )
                  : null,
              onChangeEnd: selectedBuiltIn.onLadder
                  ? (int v) => actions.setWarmth(v + StashLadder.warmthMin)
                  : null,
            ),
          const SizedBox(height: StashTokens.space2),
        ],
      ],
    );
  }
}

/// The warmth step in words: Neutral, Warm +1 .. Warm (Paper), Cool -1 .. Cool.
String themeWarmthLabel(AppLocalizations l, int warmth) {
  if (warmth == 0) return l.settingsThemeWarmthNeutral;
  if (warmth == StashLadder.warmthMax) return l.settingsThemeWarmthPaper;
  if (warmth == StashLadder.warmthMin) return l.settingsThemeCool;
  return warmth > 0
      ? l.settingsThemeWarmthWarm('+$warmth')
      : l.settingsThemeWarmthCool('$warmth');
}

/// Inline rename of a custom theme (D101.2): Enter or leaving the field
/// keeps the name, Escape or an empty name keeps the old one.
class _RenameField extends StatefulWidget {
  const _RenameField({required this.initial, required this.onDone});
  final String initial;
  final ValueChanged<String?> onDone;

  @override
  State<_RenameField> createState() => _RenameFieldState();
}

class _RenameFieldState extends State<_RenameField> {
  late final TextEditingController _c = TextEditingController(
    text: widget.initial,
  );
  final FocusNode _focus = FocusNode();
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _c.selection = TextSelection(baseOffset: 0, extentOffset: _c.text.length);
    _focus.addListener(() {
      if (!_focus.hasFocus) _finish();
    });
  }

  void _finish({bool keep = true}) {
    if (_done) return;
    _done = true;
    final String name = CustomTheme.cleanName(_c.text);
    widget.onDone(keep && name.isNotEmpty ? name : null);
  }

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    key: const ValueKey<String>('theme-rename-field'),
    controller: _c,
    focusNode: _focus,
    autofocus: true,
    maxLength: CustomTheme.maxNameLength,
    maxLines: 1,
    buildCounter: (
      BuildContext c, {
      required int currentLength,
      required bool isFocused,
      required int? maxLength,
    }) => null,
    decoration: const InputDecoration(isDense: true),
    textInputAction: TextInputAction.done,
    onSubmitted: (_) => _finish(),
  );
}
