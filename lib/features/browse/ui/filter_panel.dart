import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/criterion.dart';
import '../domain/criterion_registry.dart';
import '../domain/object_filter.dart';
import '../model/browse_kind.dart';
import '../state/criteria_catalog.dart';
import '../state/server_support.dart';
import 'browse_strings.dart';
import 'criterion_editor.dart';

export 'filter_panel_actions.dart';

/// Whether two filters hold the same criteria (saved-JSON equality).
bool sameFilter(ObjectFilter a, ObjectFilter b) =>
    jsonEncode(a.toSavedJson()) == jsonEncode(b.toSavedJson());

/// Criteria panel shared by the phone filter page, the tablet filter panel
/// and the Feed's filter sheet (D90 1a B, chips on top, editors in place).
///
/// One row of chips: Saved (when [onSaved] is given), what is on (tap to
/// edit, x to remove), then the quick filters that are off. Under it the
/// kind's criteria grouped like the web UI, each a row whose editor opens
/// right under it. Editing never leaves the panel: every valid edit calls
/// [onChanged] with the new filter, and the caller decides when it applies
/// (D90 1b A: it waits for "Show N scenes").
class BrowseFilterPanel extends ConsumerStatefulWidget {
  const BrowseFilterPanel({
    super.key,
    required this.kind,
    required this.filter,
    required this.onChanged,
    this.savedName,
    this.onSaved,
  });

  final BrowseKind kind;
  final ObjectFilter filter;
  final ValueChanged<ObjectFilter> onChanged;

  /// Name of the saved filter the criteria came from, shown on the Saved
  /// chip.
  final String? savedName;

  /// Opens the saved filters. Null hides the Saved chip (Feed).
  final VoidCallback? onSaved;

  /// Editor grow / shrink under its row (the mock's 240 ms).
  static const Duration editorDuration = StashTokens.durState;

  @override
  ConsumerState<BrowseFilterPanel> createState() => _BrowseFilterPanelState();
}

class _BrowseFilterPanelState extends ConsumerState<BrowseFilterPanel> {
  /// Criterion whose editor is open (one at a time).
  String? _open;

  /// Bumped when the filter changes from outside the open editor (a chip's
  /// x, Clear all, a saved filter), so the editor is built again from it.
  int _generation = 0;
  bool _fromEditor = false;
  final Map<String, GlobalKey> _rowKeys = <String, GlobalKey>{};

  @override
  void didUpdateWidget(BrowseFilterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.filter, widget.filter)) {
      if (!_fromEditor) _generation++;
      _fromEditor = false;
    }
  }

  GlobalKey _keyFor(String id) => _rowKeys.putIfAbsent(id, GlobalKey.new);

  void _toggleRow(String id) => setState(() => _open = _open == id ? null : id);

  void _openFromChip(String id) {
    setState(() => _open = id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? c = _rowKeys[id]?.currentContext;
      if (!mounted || c == null) return;
      Scrollable.ensureVisible(
        c,
        alignment: 0.1,
        duration: StashMotion.of(context, BrowseFilterPanel.editorDuration),
        curve: StashTokens.easeSheet,
      );
    });
  }

  void _fromEditorChange(ObjectFilter next) {
    _fromEditor = true;
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final BrowseKind kind = widget.kind;
    final ObjectFilter filter = widget.filter;
    // D31: criteria the server's release does not have are not offered.
    final ServerBrowseSupport support = ref.watch(serverBrowseSupportProvider);
    final List<QuickChip> quick = <QuickChip>[
      for (final QuickChip q in quickChips(kind))
        if (support.acceptsCriterion(kind.entity, q.criterion.id)) q,
    ];
    final List<CuratedCriterion> curated = <CuratedCriterion>[
      for (final CuratedCriterion c in curatedCriteria(kind))
        if (support.acceptsCriterion(kind.entity, c.id)) c,
    ];
    final Set<String> curatedIds = <String>{
      for (final CuratedCriterion c in curated) c.id,
    };
    final Map<CriterionGroup, List<CuratedCriterion>> groups =
        <CriterionGroup, List<CuratedCriterion>>{};
    for (final CuratedCriterion c in curated) {
      (groups[c.spec.group] ??= <CuratedCriterion>[]).add(c);
    }
    // Applied criteria outside the curated list (from a saved filter) that
    // still have an editor keep a row of their own.
    final List<CuratedCriterion> extra = <CuratedCriterion>[
      for (final Criterion c in filter.criteria)
        if (!curatedIds.contains(c.id))
          if (editableFor(kind, c) case final CuratedCriterion e) e,
    ];
    final bool anyUnsupported = filter.criteria.any(
      (Criterion c) => !c.isSupported,
    );

    Widget row(CuratedCriterion c) => _FilterRow(
      key: _keyFor(c.id),
      rowKey: ValueKey<String>('add-${c.id}'),
      label: BrowseStrings.criterionLabel(l, kind, c.id),
      value: switch (filter[c.id]) {
        final Criterion existing => BrowseStrings.criterionSummary(
          l,
          kind,
          existing,
        ),
        null => null,
      },
      open: _open == c.id,
      onTap: () => _toggleRow(c.id),
      editor: _open == c.id
          ? Padding(
              key: ValueKey<String>('filter-editor-${c.id}'),
              padding: const EdgeInsetsDirectional.fromSTEB(
                StashTokens.space3,
                0,
                StashTokens.space3,
                StashTokens.space2,
              ),
              // A Material (not a DecoratedBox) so the list tiles inside
              // paint their ink on the card.
              child: Material(
                color: p.surface,
                borderRadius: BorderRadius.circular(StashTokens.radiusLg),
                clipBehavior: Clip.antiAlias,
                child: CriterionEditor(
                  key: ValueKey<String>('editor-${c.id}-$_generation'),
                  kind: kind,
                  criterion: c,
                  existing: filter[c.id],
                  onChanged: (Criterion edited) =>
                      _fromEditorChange(filter.withCriterion(edited)),
                  onCleared: () => _fromEditorChange(filter.without(c.id)),
                ),
              ),
            )
          : null,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _ChipStrip(
          key: const ValueKey<String>('filter-strip'),
          children: <Widget>[
            if (widget.onSaved != null)
              _FilterChip(
                key: const ValueKey<String>('filter-chip-saved'),
                label: widget.savedName ?? l.browseFilterSavedChip,
                saved: true,
                onTap: widget.onSaved,
                semanticLabel: widget.savedName == null
                    ? l.browseFilterSavedChip
                    : l.browseChipSaved(widget.savedName!),
              ),
            for (final Criterion c in filter.criteria)
              _appliedChip(context, l, c, quick),
            for (final QuickChip q in quick)
              if (!q.isOn(filter))
                _FilterChip(
                  key: ValueKey<String>('quick-${q.id.name}'),
                  label: BrowseStrings.quickChip(l, q.id),
                  onTap: () => widget.onChanged(q.toggle(filter)),
                ),
          ],
        ),
        if (anyUnsupported)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              StashTokens.space4,
              0,
              StashTokens.space4,
              StashTokens.space2,
            ),
            child: Text(
              l.browseFilterUnsupportedNote,
              style: TextStyle(color: p.textMuted),
            ),
          ),
        for (final CriterionGroup g in CriterionGroup.values)
          if (groups[g] case final List<CuratedCriterion> list) ...<Widget>[
            _GroupLabel(BrowseStrings.group(l, g)),
            for (final CuratedCriterion c in list) row(c),
          ],
        if (extra.isNotEmpty) ...<Widget>[
          _GroupLabel(l.browseFilterApplied),
          for (final CuratedCriterion c in extra) row(c),
        ],
        const SizedBox(height: StashTokens.space4),
      ],
    );
  }

  Widget _appliedChip(
    BuildContext context,
    AppLocalizations l,
    Criterion c,
    List<QuickChip> quick,
  ) {
    final BrowseKind kind = widget.kind;
    final ObjectFilter filter = widget.filter;
    final String label = BrowseStrings.criterionLabel(l, kind, c.id);
    // A quick chip that is on reads by its own short name and a tap turns
    // it off again.
    for (final QuickChip q in quick) {
      if (q.criterion.id == c.id && q.isOn(filter)) {
        return _FilterChip(
          key: ValueKey<String>('quick-${q.id.name}'),
          label: BrowseStrings.quickChip(l, q.id),
          on: true,
          onTap: () => widget.onChanged(q.toggle(filter)),
          removeKey: ValueKey<String>('applied-remove-${c.id}'),
          removeLabel: l.browseChipRemove(label),
          onRemove: () => widget.onChanged(filter.without(c.id)),
        );
      }
    }
    final CuratedCriterion? editable = editableFor(kind, c);
    final bool unsupported = !c.isSupported;
    return _FilterChip(
      key: ValueKey<String>('applied-${c.id}'),
      label: BrowseStrings.criterionChip(l, kind, c),
      on: true,
      warning: unsupported,
      onTap: editable == null ? null : () => _openFromChip(c.id),
      semanticLabel: unsupported
          ? l.browseChipUnsupported(label)
          : l.browseFilterEdit(label),
      removeKey: ValueKey<String>('applied-remove-${c.id}'),
      removeLabel: l.browseChipRemove(label),
      onRemove: () => widget.onChanged(filter.without(c.id)),
    );
  }
}

/// The one row of chips (mock `.chips.one`): scrolls sideways when it does
/// not fit. Chips are 32 dp tall inside their 48 dp touch target.
class _ChipStrip extends StatelessWidget {
  const _ChipStrip({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space4,
        vertical: StashTokens.space2,
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: StashTokens.space2),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A chip of the strip: neutral (a quick filter that is off), filled with
/// an x (something that is on) or the Saved chip (bookmark, name, arrow).
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    this.on = false,
    this.saved = false,
    this.warning = false,
    this.onTap,
    this.semanticLabel,
    this.onRemove,
    this.removeKey,
    this.removeLabel,
  });

  final String label;
  final bool on;
  final bool saved;
  final bool warning;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final VoidCallback? onRemove;
  final Key? removeKey;
  final String? removeLabel;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme texts = Theme.of(context).textTheme;
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusMd),
    );
    final Color ink = on ? p.onSelected : p.textPrimary;
    final Color iconInk = on ? p.selectedIcon : p.textMuted;
    final TextStyle style = (texts.labelLarge ?? const TextStyle()).copyWith(
      color: ink,
    );
    final Widget visual = Container(
      constraints: const BoxConstraints(minHeight: StashTokens.chipHeight),
      padding: EdgeInsetsDirectional.only(
        start: StashTokens.space3,
        end: onRemove == null ? StashTokens.space3 : 0,
      ),
      decoration: BoxDecoration(
        color: on
            ? p.selectedFill
            : saved
            ? p.fill
            : Colors.transparent,
        borderRadius: radius,
        border: Border.all(color: on ? p.selectedBorder : p.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (saved) ...<Widget>[
            SavedNavigationIcon(
              classicIcon: Icons.bookmark_border_rounded,
              selected: on,
              size: StashTokens.iconSm - 2,
              color: iconInk,
            ),
            const SizedBox(width: StashTokens.space1),
          ],
          if (warning) ...<Widget>[
            Icon(
              Icons.report_gmailerrorred_rounded,
              size: StashTokens.iconXs,
              color: p.queued,
            ),
            const SizedBox(width: StashTokens.space1),
          ],
          Flexible(
            child: ExcludeSemantics(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
          ),
          if (saved) ...<Widget>[
            const SizedBox(width: StashTokens.space1),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: StashTokens.iconSm - 2,
              color: iconInk,
            ),
          ],
          if (onRemove != null)
            Semantics(
              button: true,
              label: removeLabel,
              excludeSemantics: true,
              onTap: onRemove,
              child: GestureDetector(
                key: removeKey,
                behavior: HitTestBehavior.opaque,
                onTap: onRemove,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: StashTokens.space2,
                    vertical: StashTokens.space2,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: StashTokens.iconSm - 2,
                    color: iconInk,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: StashPressable(
        stateLayerScale: on ? p.filledStateLayerScale : 1,
        onTap: onTap,
        semanticLabel: semanticLabel ?? label,
        selected: saved ? null : on,
        borderRadius: radius,
        excludeSemantics: onRemove == null,
        minTarget: const Size(StashTokens.minTouchTarget, 40),
        dimWhenDisabled: false,
        child: visual,
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        StashTokens.space4,
        StashTokens.space3,
        StashTokens.space4,
        StashTokens.space2,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: (Theme.of(context).textTheme.labelMedium ?? const TextStyle())
              .copyWith(color: p.textMuted, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// One criterion row (mock `.rw`): name, its value at the end and a
/// chevron; the editor grows under it when open.
class _FilterRow extends StatelessWidget {
  const _FilterRow({
    super.key,
    required this.rowKey,
    required this.label,
    required this.value,
    required this.open,
    required this.onTap,
    required this.editor,
  });

  final Key rowKey;
  final String label;
  final String? value;
  final bool open;
  final VoidCallback onTap;
  final Widget? editor;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final bool has = value != null && value!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        StashPressable(
          key: rowKey,
          onTap: onTap,
          semanticLabel: open ? l.browseFilterEditorOpen(label) : label,
          semanticValue: value,
          expanded: open,
          borderRadius: BorderRadius.zero,
          pressScale: StashTokens.pressScaleRow,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: StashTokens.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
                vertical: StashTokens.space2,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontWeight: open ? FontWeight.w500 : null,
                      ),
                    ),
                  ),
                  if (has) ...<Widget>[
                    const SizedBox(width: StashTokens.space2),
                    Flexible(
                      flex: 2,
                      child: Text(
                        value!,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: StashTokens.space2),
                  Icon(
                    open
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: StashTokens.iconSm,
                    color: p.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: StashMotion.of(context, BrowseFilterPanel.editorDuration),
          curve: StashTokens.easeSheet,
          alignment: Alignment.topCenter,
          child: editor ?? const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
