/// The theme editor's notes and live sample (D101.1), split from
/// `theme_editor.dart` to keep both files inside the feature size rule.
part of 'theme_editor.dart';

/// What the guard-rails moved (D101.1: "the editor says so"), or that they
/// had nothing to do.
class _GuardRailNote extends StatelessWidget {
  const _GuardRailNote({required this.fixes});
  final List<ThemeFix> fixes;

  String _role(AppLocalizations l, String role) => switch (role) {
    'textPrimary' => l.settingsThemeRoleText,
    'textMuted' => l.settingsThemeRoleMuted,
    'textTertiary' => l.settingsThemeRoleTertiary,
    'link' => l.settingsThemeRoleLink,
    'accent' || 'accentPressed' => l.settingsThemeAccent,
    'like' => l.settingsThemeRoleLike,
    'starEmpty' => l.settingsThemeRoleStarEmpty,
    'surface' => l.settingsThemeRoleSurface,
    'danger' => l.settingsThemeRoleDanger,
    'success' || 'queued' => l.settingsThemeRoleState,
    _ => l.settingsThemeRoleOther,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextStyle? style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: p.textMuted);
    if (fixes.isEmpty) {
      return Text(
        l.settingsThemeGuardNone,
        key: const ValueKey<String>('theme-edit-guard'),
        style: style,
      );
    }
    return Column(
      key: const ValueKey<String>('theme-edit-guard'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l.settingsThemeGuardFixed,
          style: style?.copyWith(color: p.textPrimary),
        ),
        for (final ThemeFix f in fixes)
          Padding(
            padding: const EdgeInsets.only(top: StashTokens.space1),
            child: Text(
              f.ratioOnly
                  ? l.settingsThemeFixGround(
                      _role(l, f.role),
                      colorHex(f.from),
                      colorHex(f.to),
                    )
                  : l.settingsThemeFixLine(
                      _role(l, f.role),
                      colorHex(f.from),
                      colorHex(f.to),
                      f.need.toString(),
                    ),
              style: style,
            ),
          ),
      ],
    );
  }
}

/// A small Home sample drawn in the palette being edited.
class _ThemePreview extends StatelessWidget {
  const _ThemePreview({required this.colors});
  final StashThemeColors colors;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ThemeData theme = buildStashTheme(colors);
    return Theme(
      data: theme,
      child: Builder(
        builder: (BuildContext context) {
          final StashPalette p = StashPalette.of(context);
          final TextTheme t = Theme.of(context).textTheme;
          Widget chip(String label, bool on) => Container(
            padding: const EdgeInsets.symmetric(
              horizontal: StashTokens.space3,
              vertical: StashTokens.space1,
            ),
            decoration: BoxDecoration(
              color: on ? p.selectedFill : p.fill,
              borderRadius: BorderRadius.circular(StashTokens.radiusLg),
            ),
            child: Text(
              label,
              style: t.labelLarge?.copyWith(
                color: on ? p.onSelected : p.textPrimary,
              ),
            ),
          );
          return Container(
            key: const ValueKey<String>('theme-edit-preview'),
            padding: const EdgeInsets.all(StashTokens.space3),
            decoration: BoxDecoration(
              color: p.wall,
              borderRadius: BorderRadius.circular(StashTokens.radiusLg),
              border: Border.all(color: p.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l.settingsThemePreviewHome,
                        style: t.titleMedium?.copyWith(color: p.textPrimary),
                      ),
                    ),
                    Icon(Icons.search_rounded, color: p.textPrimary),
                  ],
                ),
                const SizedBox(height: StashTokens.space2),
                Wrap(
                  spacing: StashTokens.space2,
                  children: <Widget>[
                    chip(l.settingsThemePreviewChip, true),
                    chip(l.settingsThemePreviewChipOther, false),
                  ],
                ),
                const SizedBox(height: StashTokens.space3),
                Container(
                  padding: const EdgeInsets.all(StashTokens.space2),
                  decoration: BoxDecoration(
                    color: p.card,
                    borderRadius: BorderRadius.circular(StashTokens.radiusMd),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 96,
                        height: 54,
                        alignment: Alignment.bottomRight,
                        padding: const EdgeInsets.all(StashTokens.space1),
                        decoration: BoxDecoration(
                          color: p.fillStrong,
                          borderRadius: BorderRadius.circular(
                            StashTokens.radiusSm,
                          ),
                        ),
                        child: Text(
                          '8:17',
                          style: t.labelSmall?.copyWith(color: p.mediaInk),
                        ),
                      ),
                      const SizedBox(width: StashTokens.space3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l.settingsThemePreviewTitle,
                              style: t.titleSmall?.copyWith(
                                color: p.textPrimary,
                              ),
                            ),
                            Text(
                              l.settingsThemePreviewMeta,
                              style: t.bodySmall?.copyWith(color: p.textMuted),
                            ),
                            Row(
                              children: <Widget>[
                                Icon(Icons.favorite, size: 16, color: p.like),
                                Icon(Icons.star, size: 16, color: p.star),
                                Icon(
                                  Icons.star_border,
                                  size: 16,
                                  color: p.starEmpty,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: StashTokens.space2),
                Row(
                  children: <Widget>[
                    IgnorePointer(
                      child: Switch(value: true, onChanged: (bool v) {}),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: .6,
                        color: p.action,
                        backgroundColor: p.fill,
                      ),
                    ),
                    const SizedBox(width: StashTokens.space3),
                    Text(
                      l.settingsThemePreviewLink,
                      style: t.labelLarge?.copyWith(color: p.link),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
