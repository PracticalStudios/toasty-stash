/// The list views of the Reels Filter window (D229, D253; mockup
/// `mockups/decisions/reels-filter-prototype.html`): Performers, Studios,
/// Tags and Groups (Browse's Condition field over the browse picker, read
/// from the server page by page and searched there, for any library
/// size) and Title (Condition, a field that adds what is typed, the
/// added titles); the saved filters are in `reels_filter_saved.dart`.
/// Each returns the
/// slivers of the window's scroll view, so a long list scrolls as one
/// with its field.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show Consumer, WidgetRef;

import '../../../app/session/image_providers.dart'
    show sessionImageLoaderProvider;
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/data/browse_source.dart' show PickerIdLabel;
import '../../browse/domain/criterion.dart' show IdLabel;
import '../../browse/ui/criterion_id_picker.dart';
import '../domain/reels_picks.dart';
import 'reels_filter_editors.dart';
import 'reels_filter_menu.dart';
import 'reels_filter_labels.dart';
import 'reels_pick_row.dart';

/// A pick kind's view: its Condition, then the server's list with the
/// round initials and ticks of the Reels pick rows (D230 Q1 B).
List<Widget> reelsKindSlivers({
  required BuildContext context,
  required ReelsPickKind kind,
  required ReelsPicks picks,
  required void Function(ReelsPicks next, String? added) onPicks,
  required bool Function() tapAllowed,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  // A fresh list each build: the picker ticks it in place, then the
  // controller's copy comes back as [picks].
  final List<IdLabel> selected = List<IdLabel>.of(picks.of(kind));
  return <Widget>[
    SliverToBoxAdapter(
      child: ReelsConditionField<ReelsMatch>(
        key: ValueKey<String>('reels-kind-condition-${kind.name}'),
        value: picks.matchOf(kind),
        values: kind.matches,
        label: (ReelsMatch m) => reelsMatchLabel(l, m),
        onChanged: (ReelsMatch m) =>
            onPicks(picks.withMatch(kind.field, m), null),
      ),
    ),
    IdPicker(
      key: ValueKey<String>('reels-picks-list-${kind.name}'),
      target: kind.entity,
      selected: selected,
      sliver: true,
      showPicked: false,
      // "N scenes" under each name (D253 prototype), counted in the same
      // answer; Browse's pickers do not ask for it.
      sceneCounts: true,
      countLabel: (int total, String query) => query.trim().isEmpty
          ? switch (kind) {
              ReelsPickKind.performer => l.reelsPickerPerformers(total),
              ReelsPickKind.studio => l.reelsPickerStudios(total),
              ReelsPickKind.group => l.reelsPickerGroups(total),
              ReelsPickKind.tag => l.reelsPickerTags(total),
            }
          : l.reelsPickerMatches(total),
      tapAllowed: tapAllowed,
      onChanged: () {
        final Set<String> before = <String>{
          for (final IdLabel i in picks.of(kind)) i.id,
        };
        String? added;
        for (final IdLabel i in selected) {
          if (!before.contains(i.id)) added = reelsPickChipKey(kind, i.id);
        }
        onPicks(picks.withKind(kind, selected), added);
      },
      pickRowBuilder:
          (
            BuildContext context,
            IdLabel item,
            bool picked,
            VoidCallback onToggle,
          ) => Consumer(
            // The row reads the picture the server named for it: null for
            // no URL and for Stash's generated default (the initial stays).
            builder: (BuildContext context, WidgetRef ref, Widget? _) =>
                ReelsPickRow(
                  name: item.label ?? item.id,
                  image: ref
                      .watch(sessionImageLoaderProvider)
                      ?.provider(item is PickerIdLabel ? item.imageUrl : null),
                  picked: picked,
                  line: switch (item) {
                    PickerIdLabel(sceneCount: final int count) =>
                      l.browseScenesCount(count),
                    _ => null,
                  },
                  onTap: onToggle,
                ),
          ),
    ),
  ];
}

/// Title (D253 Q5 A): Condition, a field that adds what is typed (Enter
/// or the Add row), then the titles added, each with its cross.
class ReelsTitleEditor extends StatefulWidget {
  const ReelsTitleEditor({
    super.key,
    required this.picks,
    required this.onPicks,
  });

  final ReelsPicks picks;
  final void Function(ReelsPicks next, String? added) onPicks;

  @override
  State<ReelsTitleEditor> createState() => _ReelsTitleEditorState();
}

class _ReelsTitleEditorState extends State<ReelsTitleEditor> {
  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Adds [title], or takes it off when it is there; the field clears and
  /// the keyboard stays.
  void _toggle(String title) {
    final String t = title.trim();
    if (t.isEmpty) return;
    final ReelsPicks p = widget.picks;
    if (p.hasTitle(t)) {
      widget.onPicks(p.withoutTitle(t), null);
    } else {
      widget.onPicks(p.addingTitle(t), reelsTitleChipKey(t));
    }
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final ReelsPicks picks = widget.picks;
    final ReelsMatch match = picks.titleMatch;
    final String typed = _text.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ReelsConditionField<ReelsMatch>(
          key: const ValueKey<String>('reels-title-condition'),
          value: match,
          values: ReelsMatch.values,
          label: (ReelsMatch m) => reelsMatchLabel(l, m),
          onChanged: (ReelsMatch m) =>
              widget.onPicks(picks.withMatch(ReelsPicks.titlesField, m), null),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
          child: TextField(
            key: const ValueKey<String>('reels-title-field'),
            controller: _text,
            focusNode: _focus,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: l.reelsFilterTitleHint,
              prefixIcon: Icon(Icons.search_rounded, color: p.textPrimary),
            ),
            onSubmitted: (String v) {
              if (v.trim().isEmpty) {
                _focus.unfocus();
                return;
              }
              if (!picks.hasTitle(v)) _toggle(v);
              _text.clear();
              _focus.requestFocus();
            },
            // Enter adds and keeps the keyboard up.
            onEditingComplete: () {},
          ),
        ),
        if (typed.isNotEmpty)
          _TitleRow(
            key: const ValueKey<String>('reels-title-add'),
            label: picks.hasTitle(typed)
                ? l.reelsFilterTitleAdded(typed)
                : l.reelsFilterTitleAdd(typed),
            icon: Icons.add_rounded,
            picked: picks.hasTitle(typed),
            onTap: () => _toggle(typed),
          ),
        ReelsFilterNote(
          picks.titles.isEmpty
              ? l.reelsFilterTitleHelp
              : switch (match) {
                  ReelsMatch.includes => l.reelsFilterTitleAny,
                  ReelsMatch.includesAll => l.reelsFilterTitleAll,
                  ReelsMatch.excludes => l.reelsFilterTitleNone,
                },
        ),
        for (final String t in picks.titles)
          _TitleRow(
            key: ValueKey<String>('reels-title-${t.toLowerCase()}'),
            label: l.reelsFilterChipTitle(t),
            icon: ReelsFilterIcons.title,
            removeLabel: l.browseChipRemove(l.reelsFilterChipTitle(t)),
            onRemove: () => widget.onPicks(picks.withoutTitle(t), null),
          ),
      ],
    );
  }
}

/// A title row: an icon in a circle, the title in quotes, then a tick
/// (the Add row, once added) or a cross (an added title).
class _TitleRow extends StatelessWidget {
  const _TitleRow({
    super.key,
    required this.label,
    required this.icon,
    this.picked = false,
    this.onTap,
    this.onRemove,
    this.removeLabel,
  });

  final String label;
  final IconData icon;
  final bool picked;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;
  final String? removeLabel;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final Color accent = Theme.of(context).colorScheme.primary;
    final Widget row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ReelsPickRow.minHeight),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 14, end: 6),
        child: Row(
          children: <Widget>[
            Container(
              width: ReelsPickRow.initialSize,
              height: ReelsPickRow.initialSize,
              decoration: BoxDecoration(
                color: p.fillStrong,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: p.textMuted),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            if (picked)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Container(
                  width: ReelsPickRow.tickSize,
                  height: ReelsPickRow.tickSize,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ),
            if (onRemove != null)
              StashIconButton(
                icon: Icons.close_rounded,
                semanticLabel: removeLabel ?? label,
                variant: StashIconButtonVariant.muted,
                onPressed: onRemove,
              ),
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return StashPressable(
      onTap: onTap,
      semanticLabel: label,
      selected: picked,
      pressScale: StashTokens.pressScaleRow,
      borderRadius: BorderRadius.zero,
      excludeSemantics: true,
      child: row,
    );
  }
}
