import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_capabilities.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../edit/data/merge_source.dart' show mergeAvailableProvider;
import '../../edit/data/tagger_source.dart' show TaggerRepository;
import '../../edit/data/tools_source.dart';
import '../../edit/ui/edit_strings.dart';
import '../../edit/ui/export_dialog.dart';
import '../../edit/ui/tagger_screen.dart';
import '../state/browse_controller.dart';
import '../state/browse_selection.dart';
import 'browse_selection_bar.dart' show mergeBrowseSelection;

/// The selection bar's "⋮" (R24): Export… (the chosen items), Export
/// all… (every item of the kind; web UI list operations, C13) and, for
/// scenes and tags, Tag with stash-box… (the taggers, D8 / D17). Each
/// entry shows only where the server has it; empty menus are not shown.
class BrowseSelectionMore extends ConsumerWidget {
  const BrowseSelectionMore({
    super.key,
    required this.list,
    required this.enabled,
  });

  final BrowseListId list;

  /// Online and not selecting all (writes and reads allowed).
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ServerCapabilities? caps = ref.watch(toolsCapabilitiesProvider);
    final EditEntity kind = editKindOf(list.kind);
    final BrowseSelection s = ref.watch(browseSelectionProvider(list));
    final bool export = exportAvailable(caps, kind);
    final bool tagger = switch (kind) {
      EditEntity.scene => sceneTaggerAvailable(caps),
      EditEntity.tag => tagTaggerAvailable(caps),
      _ => false,
    };
    // D109 M10 B: Merge (rare, destructive) sits here, not in the bar.
    final bool merge = browseSelectionMergeable(
      s,
      available: ref.watch(mergeAvailableProvider(kind)),
    );
    if (!export && !tagger && !merge) return const SizedBox.shrink();
    final bool any = s.count > 0;
    return PopupMenuButton<String>(
      key: const ValueKey<String>('browse-selection-more'),
      tooltip: l.browseSelectionMoreActions,
      iconSize: StashTokens.iconSm,
      enabled: enabled,
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (String v) {
        final List<String> ids = s.ids.toList();
        switch (v) {
          case 'merge':
            unawaited(mergeBrowseSelection(context, ref, list));
          case 'export':
            unawaited(exportItems(context, kind: kind, ids: ids));
          case 'exportAll':
            unawaited(exportItems(context, kind: kind, all: true));
          case 'tagger':
            if (ids.length > TaggerRepository.maxItems) {
              showStashToast(
                context,
                message: l.taggerTooMany(TaggerRepository.maxItems),
              );
            }
            unawaited(openTagger(context, kind: kind, ids: ids));
        }
      },
      itemBuilder: (BuildContext _) => <PopupMenuEntry<String>>[
        if (merge)
          PopupMenuItem<String>(
            key: const ValueKey<String>('browse-selection-merge'),
            value: 'merge',
            enabled: any,
            child: ListTile(
              leading: const Icon(Icons.merge_type_rounded),
              title: Text(l.mergeAction),
            ),
          ),
        if (tagger)
          PopupMenuItem<String>(
            key: const ValueKey<String>('browse-selection-tagger'),
            value: 'tagger',
            enabled: any,
            child: ListTile(
              leading: const Icon(Icons.fingerprint_rounded),
              title: Text(l.taggerAction),
            ),
          ),
        if (export) ...<PopupMenuEntry<String>>[
          PopupMenuItem<String>(
            key: const ValueKey<String>('browse-selection-export'),
            value: 'export',
            enabled: any,
            child: ListTile(
              leading: const Icon(Icons.file_download_outlined),
              title: Text(l.exportAction),
            ),
          ),
          PopupMenuItem<String>(
            key: const ValueKey<String>('browse-selection-export-all'),
            value: 'exportAll',
            child: ListTile(
              leading: const Icon(Icons.download_for_offline_outlined),
              title: Text(l.exportAllAction),
            ),
          ),
        ],
      ],
    );
  }
}
