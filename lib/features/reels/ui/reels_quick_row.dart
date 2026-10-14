/// The "Quick filters" part of the Reels Filter window (D84.9 A, D85.2,
/// D229; mockup `mockups/decisions/reels-filter-demo-2.html`, slides 2, 7
/// to 10 and 12).
///
/// * The row: one chip per shown built-in toggle, then one bookmark chip
///   with a dashed edge per pinned saved filter. A pinned chip lights up
///   while its saved filter is the active one; a tap on a lit chip turns
///   the saved filter off. Edit and Clear sit next to the heading; Clear
///   turns the built-in toggles off and nothing else.
/// * Edit mode ([ReelsQuickEdit]): a show/hide switch per built-in toggle
///   (the same stored setting as Settings > Feed & Reels) and the pin of
///   each pinned saved filter, then Done.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/reels_pins.dart';
import '../domain/reels_quick_filters.dart';
import 'reels_filter_by.dart';
import 'reels_filter_chips.dart';
import 'reels_sheets.dart';

/// Icon of each quick toggle (mockup D84.9 A).
IconData reelsQuickIcon(ReelsQuickFilter f) => switch (f) {
  ReelsQuickFilter.portrait => Icons.stay_current_portrait,
  ReelsQuickFilter.short => Icons.timer_outlined,
  ReelsQuickFilter.unwatched => Icons.visibility_off_outlined,
  ReelsQuickFilter.favorites => Icons.favorite_border,
  ReelsQuickFilter.recent => Icons.auto_awesome_outlined,
};

/// Chip label of a quick toggle at the current settings.
String reelsQuickLabel(
  AppLocalizations l,
  ReelsQuickFilter f,
  ReelsQuickFilterSettings settings,
) => switch (f) {
  ReelsQuickFilter.portrait => l.reelsQuickPortrait,
  ReelsQuickFilter.short => l.reelsQuickShort('${settings.shortSeconds}'),
  ReelsQuickFilter.unwatched => l.reelsQuickUnwatched,
  ReelsQuickFilter.favorites => l.reelsQuickFavorites,
  ReelsQuickFilter.recent => l.reelsQuickRecent('${settings.recentDays}'),
};

/// The heading with Edit and Clear, then the chips.
class ReelsFilterQuickSection extends StatelessWidget {
  const ReelsFilterQuickSection({
    super.key,
    required this.active,
    required this.settings,
    required this.onToggle,
    required this.onClear,
    this.pins = ReelsPins.none,
    this.activePinId,
    this.onPinned,
    this.onEdit,
    this.focusEdit = false,
  });

  final Set<ReelsQuickFilter> active;
  final ReelsQuickFilterSettings settings;
  final ValueChanged<ReelsQuickFilter> onToggle;
  final VoidCallback onClear;

  /// The pinned saved filters, shown after the built-in chips.
  final ReelsPins pins;

  /// Id of the pin whose saved filter is the active one (its chip is
  /// lit); null when none is.
  final String? activePinId;
  final ValueChanged<ReelsPinnedFilter>? onPinned;

  /// Opens the edit mode; without it there is no Edit.
  final VoidCallback? onEdit;

  /// Edit takes the keyboard focus (the window came back from edit mode,
  /// where Done had it).
  final bool focusEdit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final List<ReelsQuickFilter> shown = settings.visible;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ReelsWindowHeader(
          label: l.reelsQuickFilters,
          actions: <Widget>[
            if (onEdit != null)
              TextButton(
                key: const ValueKey<String>('reels-quick-edit'),
                autofocus: focusEdit,
                onPressed: onEdit,
                child: Text(
                  l.reelsQuickEdit,
                  semanticsLabel: l.reelsQuickEditA11y,
                ),
              ),
            TextButton(
              key: const ValueKey<String>('reels-quick-clear'),
              onPressed: active.isEmpty ? null : onClear,
              child: Text(l.reelsQuickClear),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, StashTokens.space2),
          child: shown.isEmpty && pins.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: StashTokens.space2,
                  ),
                  child: Text(
                    l.reelsQuickNoneShown,
                    key: const ValueKey<String>('reels-quick-none'),
                    style: TextStyle(color: p.textTertiary, fontSize: 12),
                  ),
                )
              : Wrap(
                  spacing: StashTokens.space2,
                  runSpacing: StashTokens.space1,
                  children: <Widget>[
                    for (final ReelsQuickFilter f in shown)
                      StashChip(
                        key: ValueKey<String>('reels-quick-${f.wire}'),
                        label: reelsQuickLabel(l, f, settings),
                        icon: reelsQuickIcon(f),
                        small: true,
                        selected: active.contains(f),
                        onSelected: (_) => onToggle(f),
                      ),
                    for (final ReelsPinnedFilter pin in pins.items)
                      ReelsMarkChip(
                        key: ValueKey<String>('reels-pinned-${pin.id}'),
                        label: pin.name,
                        semanticLabel: l.reelsSavedChipA11y(pin.name),
                        mark: ReelsChipMark.bookmark,
                        dashed: true,
                        selected: pin.id == activePinId,
                        onTap: () => onPinned?.call(pin),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Edit mode of the quick-filter row (slide 12): it takes the place of
/// the whole Filter window's content until Done.
class ReelsQuickEdit extends StatelessWidget {
  const ReelsQuickEdit({
    super.key,
    required this.settings,
    required this.listed,
    required this.pins,
    required this.onShow,
    required this.onTogglePin,
    required this.onDone,
  });

  final ReelsQuickFilterSettings settings;

  /// The saved filters that were pinned when edit mode opened: a row that
  /// is unpinned stays (its pin reads off) so it can be pinned again.
  final List<ReelsPinnedFilter> listed;

  /// The pins as they are now.
  final ReelsPins pins;

  /// Shows or hides a built-in toggle's chip.
  final void Function(ReelsQuickFilter filter, bool show) onShow;
  final ValueChanged<ReelsPinnedFilter> onTogglePin;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Color accent = Theme.of(context).colorScheme.primary;
    final TextStyle name = TextStyle(color: p.textPrimary, fontSize: 14.5);
    final TextStyle hint = TextStyle(color: p.textTertiary, fontSize: 12);
    return Column(
      key: const ValueKey<String>('reels-quick-edit-mode'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ReelsWindowHeader(
          label: l.reelsQuickFilters,
          actions: <Widget>[
            TextButton(
              key: const ValueKey<String>('reels-quick-edit-done'),
              autofocus: true,
              onPressed: onDone,
              child: Text(l.reelsQuickEditDone),
            ),
          ],
        ),
        for (final ReelsQuickFilter f in ReelsQuickFilter.values)
          AnchoredWindowRow(
            key: ValueKey<String>('reels-quick-show-${f.wire}'),
            onTap: () => onShow(f, !settings.shows(f)),
            toggled: settings.shows(f),
            semanticLabel: reelsQuickLabel(l, f, settings),
            child: Row(
              children: <Widget>[
                Icon(reelsQuickIcon(f), size: 20, color: p.textMuted),
                const SizedBox(width: StashTokens.space3),
                Expanded(
                  child: Text(
                    reelsQuickLabel(l, f, settings),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: name,
                  ),
                ),
                const SizedBox(width: StashTokens.space3),
                ReelsSwitch(value: settings.shows(f)),
              ],
            ),
          ),
        if (listed.isNotEmpty) ...<Widget>[
          AnchoredWindowSection(l.reelsQuickEditPinned),
          for (final ReelsPinnedFilter pin in listed)
            AnchoredWindowRow(
              key: ValueKey<String>('reels-quick-pin-${pin.id}'),
              onTap: () => onTogglePin(pin),
              toggled: pins.contains(pin.id),
              semanticLabel: pins.contains(pin.id)
                  ? l.reelsSavedPinnedA11y(pin.name)
                  : l.reelsSavedNotPinnedA11y(pin.name),
              child: Row(
                children: <Widget>[
                  SavedNavigationIcon(
                    selected: true,
                    size: 20,
                    color: p.textMuted,
                    classicIcon: Icons.bookmark_rounded,
                  ),
                  const SizedBox(width: StashTokens.space3),
                  Expanded(
                    child: Text(
                      pin.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: name,
                    ),
                  ),
                  const SizedBox(width: StashTokens.space3),
                  Icon(
                    pins.contains(pin.id)
                        ? Icons.push_pin_rounded
                        : Icons.push_pin_outlined,
                    size: 20,
                    color: pins.contains(pin.id) ? accent : p.textTertiary,
                  ),
                ],
              ),
            ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(
            14,
            StashTokens.space2,
            14,
            StashTokens.space2,
          ),
          child: Column(
            key: const ValueKey<String>('reels-quick-edit-hint'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l.reelsQuickEditHint, style: hint),
              if (listed.isNotEmpty) Text(l.reelsQuickEditPinHint, style: hint),
            ],
          ),
        ),
      ],
    );
  }
}
