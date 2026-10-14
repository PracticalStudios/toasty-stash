import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/object_filter.dart';
import '../model/browse_kind.dart';
import '../state/browse_controller.dart';
import 'filter_panel.dart';

/// Filter panel width on medium windows (D90 1a B: the inline editors need
/// 360 dp; the app allows up to 420).
const double browseFilterRailWidth = 360;

/// Filter panel width on expanded windows.
const double browseFilterSidebarWidth = 360;

/// Tablet filter panel (D90 1a B + 1b A): the chips strip and the criteria
/// rows with their editors in place, a footer with "Clear all" and the
/// "Show N scenes" button. It is never beside the grid: the one-row
/// header's Filter button opens it over the results ([BrowseFilterOverlay],
/// owner finding O-F8). Edits go to a draft: the list behind is not touched
/// until "Show N scenes" applies the draft and calls [onClose]; closing any
/// other way (x, scrim, back) drops the draft.
class BrowseFilterSidebar extends ConsumerStatefulWidget {
  const BrowseFilterSidebar({
    super.key,
    required this.list,
    required this.width,
    required this.onClose,
  });

  final BrowseListId list;
  BrowseKind get kind => list.kind;
  final double width;
  final VoidCallback onClose;

  @override
  ConsumerState<BrowseFilterSidebar> createState() =>
      _BrowseFilterSidebarState();
}

class _BrowseFilterSidebarState extends ConsumerState<BrowseFilterSidebar> {
  late final ValueNotifier<ObjectFilter> _draft = ValueNotifier<ObjectFilter>(
    ref.read(browseListProvider(widget.list)).query.filter,
  );

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final BrowseListId list = widget.list;
    final BrowseKind kind = widget.kind;
    final String? savedName = ref.watch(
      browseListProvider(list)
          .select((BrowseListState s) => s.query.savedFilterName),
    );
    final BorderDirectional edge = BorderDirectional(
      end: BorderSide(color: p.outlineVariant),
    );
    return Container(
      key: const ValueKey<String>('browse-filter-sidebar'),
      width: widget.width,
      decoration: BoxDecoration(color: p.raised, border: edge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              StashTokens.space4,
              StashTokens.space2,
              StashTokens.space1,
              0,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: StashTokens.minTouchTarget,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Semantics(
                        header: true,
                        child: Text(
                          l.browseFilterPaneTitle,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ),
                  ),
                ),
                StashIconButton(
                  key: const ValueKey<String>('browse-filter-close'),
                  icon: Icons.close_rounded,
                  semanticLabel: l.browseFilterClose,
                  small: true,
                  onPressed: widget.onClose,
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              key: const ValueKey<String>('sidebar-scroll'),
              child: ValueListenableBuilder<ObjectFilter>(
                valueListenable: _draft,
                builder: (BuildContext c, ObjectFilter f, _) =>
                    BrowseFilterPanel(
                      kind: kind,
                      filter: f,
                      savedName: savedName,
                      onChanged: (ObjectFilter next) => _draft.value = next,
                      onSaved: () =>
                          openSavedFromFilter(context, ref, list, _draft),
                    ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: p.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(StashTokens.space3),
                child: Row(
                  children: <Widget>[
                    StashButton(
                      key: const ValueKey<String>('sidebar-clear'),
                      label: l.browseClearAll,
                      variant: StashButtonVariant.text,
                      onPressed: () => _draft.value = ObjectFilter(kind.entity),
                    ),
                    const SizedBox(width: StashTokens.space2),
                    Expanded(
                      child: FilterShowButton(
                        buttonKey: const ValueKey<String>('sidebar-apply'),
                        list: list,
                        draft: _draft,
                        onPressed: () {
                          applyFilterDraft(ref, list, _draft.value);
                          widget.onClose();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
