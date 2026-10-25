/// The hub editor (D72.3 layout A, `mockups/decisions/browse-modules.html`):
/// "Edit" opens a full page on phones and a side panel on tablets
/// (D60.5) listing the hub's modules with drag handles to reorder and X to
/// remove, then "Add a module" with the rest of the library. A performer's
/// latest and Tag or studio shelf ask for their performer, tag or studio
/// first (name search over the server, like the Browse filter pickers).
/// Every change is kept at once; Done closes the page.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../data/browse_source.dart';
import '../domain/criterion.dart' show IdLabel;
import '../domain/saved_filter.dart';
import '../model/browse_kind.dart';
import '../state/browse_controller.dart' show browseSavedFiltersProvider;
import '../ui/browse_sheet.dart';
import '../ui/browse_strings.dart';
import 'hub_modules.dart';
import 'hub_settings_page.dart';
import 'hub_strings.dart';

/// Opens the editor.
Future<void> showHubEditor(BuildContext context) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.browseHubEditTitle,
    tall: true,
    trailing: Builder(
      builder: (BuildContext c) => StashButton(
        key: const ValueKey<String>('hub-edit-done'),
        label: l.browseHubEditDone,
        variant: StashButtonVariant.text,
        onPressed: () => Navigator.of(c).pop(),
      ),
    ),
    body: (BuildContext c) => const HubEditBody(),
  );
}

/// The editor's list.
class HubEditBody extends ConsumerWidget {
  const HubEditBody({super.key});

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    HubModuleKind kind,
  ) async {
    final HubModulesController ctl = ref.read(hubModulesProvider.notifier);
    if (!kind.needsChoice) {
      ctl.add(HubModule(kind));
      return;
    }
    final HubModule? picked = await showHubPicker(context, kind);
    if (picked != null) ctl.add(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final HubModulesState s = ref.watch(hubModulesProvider);
    final HubModulesController ctl = ref.read(hubModulesProvider.notifier);
    final List<HubModule> shown = s.modules;
    final Set<HubModuleKind> present = <HubModuleKind>{
      for (final HubModule m in shown) m.kind,
    };
    final List<HubModuleKind> addable = <HubModuleKind>[
      for (final HubModuleKind k in HubModuleKind.values)
        if (k.needsChoice || !present.contains(k)) k,
    ];
    final TextStyle muted =
        (Theme.of(context).textTheme.bodyMedium ?? const TextStyle()).copyWith(
          color: p.textMuted,
        );
    return CustomScrollView(
      key: const ValueKey<String>('hub-edit-list'),
      slivers: <Widget>[
        SliverToBoxAdapter(child: BrowseSectionLabel(l.browseHubShown)),
        if (shown.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
                vertical: StashTokens.space2,
              ),
              child: Text(
                l.browseHubEditEmpty,
                key: const ValueKey<String>('hub-edit-empty'),
                style: muted,
              ),
            ),
          ),
        SliverReorderableList(
          itemCount: shown.length,
          onReorderItem: ctl.move,
          itemBuilder: (BuildContext c, int i) => _ShownRow(
            key: ValueKey<String>('hub-edit-row-${shown[i].key}'),
            index: i,
            module: shown[i],
            onRemove: () => ctl.remove(shown[i]),
          ),
        ),
        SliverToBoxAdapter(child: BrowseSectionLabel(l.browseHubAddHeading)),
        SliverList.builder(
          itemCount: addable.length,
          itemBuilder: (BuildContext c, int i) => _AddRow(
            kind: addable[i],
            onAdd: () => unawaited(_add(context, ref, addable[i])),
          ),
        ),
        if (s.customized)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(StashTokens.space4),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: StashButton(
                  key: const ValueKey<String>('hub-edit-reset'),
                  label: l.browseHubReset,
                  icon: Icons.restart_alt_rounded,
                  variant: StashButtonVariant.outline,
                  onPressed: () {
                    ctl.reset();
                    showStashToast(context, message: l.browseHubRestored);
                  },
                ),
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: StashTokens.space4)),
      ],
    );
  }
}

/// A module on the hub: drag handle, name (and its pick), remove. When the
/// module has per-module settings ([HubModuleKind.hasSettings]) a tap on the
/// row (or its gear, D83.14) opens them.
class _ShownRow extends StatelessWidget {
  const _ShownRow({
    super.key,
    required this.index,
    required this.module,
    required this.onRemove,
  });

  final int index;
  final HubModule module;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String title = HubStrings.title(l, module);
    final String? sub = HubStrings.pickLine(l, module);
    final bool settings = module.kind.hasSettings;
    return Material(
      color: p.raised,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: StashTokens.minTouchTarget,
        ),
        child: Row(
          children: <Widget>[
            ReorderableDragStartListener(
              key: ValueKey<String>('hub-edit-drag-$index'),
              index: index,
              child: Semantics(
                label: l.browseHubDragSemantic(title),
                child: SizedBox.square(
                  dimension: StashTokens.minTouchTarget,
                  child: Icon(
                    Icons.drag_indicator_rounded,
                    color: p.textMuted,
                    size: StashTokens.iconSm,
                  ),
                ),
              ),
            ),
            Expanded(
              child: StashPressable(
                key: ValueKey<String>('hub-edit-open-$index'),
                onTap: settings
                    ? () => showHubModuleSettings(context, module)
                    : null,
                semanticLabel: settings
                    ? l.browseHubModuleSettingsSemantic(title)
                    : null,
                excludeSemantics: true,
                pressScale: StashTokens.pressScaleRow,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: StashTokens.space2,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        key: ValueKey<String>('hub-edit-title-$index'),
                        style: t.bodyLarge,
                      ),
                      if (sub != null)
                        Text(
                          sub,
                          style: t.bodySmall?.copyWith(color: p.textMuted),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (settings)
              StashIconButton(
                key: ValueKey<String>('hub-edit-settings-$index'),
                icon: Icons.tune_rounded,
                semanticLabel: l.browseHubModuleSettingsSemantic(title),
                variant: StashIconButtonVariant.muted,
                onPressed: () => showHubModuleSettings(context, module),
              ),
            StashIconButton(
              key: ValueKey<String>('hub-edit-remove-$index'),
              icon: Icons.close_rounded,
              semanticLabel: l.browseHubRemoveSemantic(title),
              variant: StashIconButtonVariant.muted,
              onPressed: onRemove,
            ),
            const SizedBox(width: StashTokens.space2),
          ],
        ),
      ),
    );
  }
}

/// A module that can be added: name, its one line, "+".
class _AddRow extends StatelessWidget {
  const _AddRow({required this.kind, required this.onAdd});

  final HubModuleKind kind;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String name = HubStrings.name(l, kind);
    return StashPressable(
      key: ValueKey<String>('hub-add-${kind.wire}'),
      onTap: onAdd,
      semanticLabel: l.browseHubAddSemantic(name),
      excludeSemantics: true,
      pressScale: StashTokens.pressScaleRow,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: StashTokens.minTouchTarget,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            StashTokens.space4,
            StashTokens.space2,
            StashTokens.space3,
            StashTokens.space2,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(name, style: t.bodyLarge),
                    Text(
                      HubStrings.line(l, kind),
                      style: t.bodySmall?.copyWith(color: p.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: StashTokens.space3),
              Icon(Icons.add_rounded, color: p.action),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for the performer ([HubModuleKind.performer]), the tag or studio
/// ([HubModuleKind.shelf]) or the saved filter ([HubModuleKind.savedFilter])
/// of a new module: a page (phone) or side panel (tablet). The performer,
/// tag and studio pickers search by name; the saved filter picker lists the
/// server's saved filters. Returns the module, or null when closed.
Future<HubModule?> showHubPicker(BuildContext context, HubModuleKind kind) {
  final AppLocalizations l = AppLocalizations.of(context);
  final bool performer = kind == HubModuleKind.performer;
  final bool savedFilter = kind == HubModuleKind.savedFilter;
  return showBrowseSheet<HubModule>(
    context,
    title: performer
        ? l.browseHubPickPerformerTitle
        : savedFilter
        ? l.browseHubPickSavedFilterTitle
        : l.browseHubPickShelfTitle,
    tall: true,
    body: (BuildContext c) => savedFilter
        ? const HubSavedFilterPickerBody()
        : HubPickerBody(module: kind),
  );
}

/// The saved filter picker ([HubModuleKind.savedFilter]): the server's
/// saved filters, one row each; a tap picks that filter.
class HubSavedFilterPickerBody extends ConsumerWidget {
  const HubSavedFilterPickerBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Result<List<SavedFilter>>? r = ref
        .watch(browseSavedFiltersProvider(null))
        .value;
    // D182 Q2 A: loading, error and the filters crossfade.
    return StashStateSwap(
      phase: switch (r) {
        null => 'loading',
        Err<List<SavedFilter>>() => 'error',
        Ok<List<SavedFilter>>() => 'content',
      },
      child: _body(context, ref, l, p, r),
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    StashPalette p,
    Result<List<SavedFilter>>? r,
  ) {
    switch (r) {
      case null:
        return const Padding(
          padding: EdgeInsets.all(StashTokens.space4),
          child: Align(alignment: Alignment.topCenter, child: StashSpinner()),
        );
      case Err<List<SavedFilter>>():
        return StateBlock(
          kind: StateBlockKind.error,
          title: l.browseSavedLoadError,
          compact: true,
          actionLabel: l.browseRetry,
          onAction: () => ref.invalidate(browseSavedFiltersProvider(null)),
        );
      case Ok<List<SavedFilter>>(:final List<SavedFilter> value):
        final List<SavedFilter> filters = <SavedFilter>[
          for (final SavedFilter f in value)
            if (f.id != null && BrowseKind.fromModeWire(f.modeWire) != null) f,
        ];
        if (filters.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(StashTokens.space4),
            child: Text(
              l.browseSavedEmpty,
              style: TextStyle(color: p.textMuted),
            ),
          );
        }
        return ListView.builder(
          itemCount: filters.length,
          itemBuilder: (BuildContext c, int i) {
            final SavedFilter f = filters[i];
            return BrowseOptionRow(
              key: ValueKey<String>('hub-pick-filter-${f.id}'),
              label: f.name,
              icon: Icons.filter_list_rounded,
              selected: false,
              onTap: () => Navigator.of(context).pop(
                HubModule(
                  HubModuleKind.savedFilter,
                  targetId: f.id,
                  targetName: f.name,
                ),
              ),
            );
          },
        );
    }
  }
}

/// The picker's search and results; a tap picks.
class HubPickerBody extends ConsumerStatefulWidget {
  const HubPickerBody({super.key, required this.module});

  final HubModuleKind module;

  @override
  ConsumerState<HubPickerBody> createState() => _HubPickerBodyState();
}

class _HubPickerBodyState extends ConsumerState<HubPickerBody> {
  final TextEditingController _q = TextEditingController();
  Timer? _debounce;
  Result<List<IdLabel>>? _results;
  int _request = 0;
  late BrowseKind _target = widget.module == HubModuleKind.performer
      ? BrowseKind.performer
      : BrowseKind.tag;

  @override
  void initState() {
    super.initState();
    unawaited(_search(''));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _q.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    final BrowseSource? src = ref.read(browseSourceProvider);
    if (src == null) return;
    final int id = ++_request;
    setState(() => _results = null);
    final Result<List<IdLabel>> r = await src.lookup(_target.entity, q);
    if (!mounted || id != _request) return;
    setState(() => _results = r);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Result<List<IdLabel>>? r = _results;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.module == HubModuleKind.shelf)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              StashTokens.space2,
              StashTokens.space4,
              0,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: StashSegmented<BrowseKind>(
                key: const ValueKey<String>('hub-pick-target'),
                segments: <StashSegment<BrowseKind>>[
                  StashSegment<BrowseKind>(
                    value: BrowseKind.tag,
                    label: BrowseStrings.kindPlural(l, BrowseKind.tag),
                  ),
                  StashSegment<BrowseKind>(
                    value: BrowseKind.studio,
                    label: BrowseStrings.kindPlural(l, BrowseKind.studio),
                  ),
                ],
                selected: _target,
                onChanged: (BrowseKind k) {
                  if (k == _target) return;
                  _target = k;
                  unawaited(_search(_q.text));
                },
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space4,
            vertical: StashTokens.space2,
          ),
          child: TextField(
            key: const ValueKey<String>('hub-pick-search'),
            controller: _q,
            decoration: InputDecoration(
              hintText: l.browseSearchHint,
              prefixIcon: const Icon(Icons.search_rounded),
            ),
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(200),
            ],
            onChanged: (String v) {
              _debounce?.cancel();
              _debounce = Timer(
                const Duration(milliseconds: 250),
                () => _search(v),
              );
            },
          ),
        ),
        Expanded(
          // D182 Q2 A: loading, error, no results and the results crossfade.
          child: StashStateSwap(
            phase: switch (r) {
              null => 'loading',
              Err<List<IdLabel>>() => 'error',
              Ok<List<IdLabel>>(:final List<IdLabel> value)
                  when value.isEmpty =>
                'empty',
              Ok<List<IdLabel>>() => 'content',
            },
            child: switch (r) {
              null => const Padding(
                padding: EdgeInsets.all(StashTokens.space4),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: StashSpinner(),
                ),
              ),
              Err<List<IdLabel>>() => StateBlock(
                kind: StateBlockKind.error,
                title: l.browseEditorLookupFailed,
                compact: true,
                actionLabel: l.browseRetry,
                onAction: () => _search(_q.text),
              ),
              Ok<List<IdLabel>>(:final List<IdLabel> value)
                  when value.isEmpty =>
                Padding(
                  padding: const EdgeInsets.all(StashTokens.space4),
                  child: Text(
                    l.browseEditorNoResults,
                    style: TextStyle(color: p.textMuted),
                  ),
                ),
              Ok<List<IdLabel>>(:final List<IdLabel> value) => ListView.builder(
                itemCount: value.length,
                itemBuilder: (BuildContext c, int i) {
                  final IdLabel item = value[i];
                  final String name = item.label ?? item.id;
                  return BrowseOptionRow(
                    key: ValueKey<String>('hub-pick-${item.id}'),
                    label: name,
                    icon: switch (_target) {
                      BrowseKind.performer => Icons.person_outline_rounded,
                      BrowseKind.studio => Icons.business_outlined,
                      _ => Icons.sell_outlined,
                    },
                    selected: false,
                    onTap: () => Navigator.of(context).pop(
                      HubModule(
                        widget.module,
                        target: _target,
                        targetId: item.id,
                        targetName: name,
                      ),
                    ),
                  );
                },
              ),
            },
          ),
        ),
      ],
    );
  }
}
