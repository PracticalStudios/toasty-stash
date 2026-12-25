import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../connection/auth_recovery.dart';
import '../model/browse_kind.dart';
import '../state/browse_controller.dart';
import '../ui/browse_sheet.dart';
import '../ui/browse_strings.dart';
import 'folder_filter.dart';
import 'folder_source.dart';

/// Opens the folders sidebar as a bottom sheet (phones; C8).
Future<void> showFolderSheet(
  BuildContext context,
  WidgetRef ref,
  BrowseListId list,
) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.browseFoldersTitle,
    tall: true,
    body: (BuildContext c) => FolderBrowser(list: list),
  );
}

/// The folders sidebar as a tablet panel over the results, opened from
/// "More" like the hidden filter panel (O-F8) and shown by the same
/// overlay.
class BrowseFolderPanel extends StatelessWidget {
  const BrowseFolderPanel({
    super.key,
    required this.list,
    required this.width,
    required this.onClose,
  });

  final BrowseListId list;
  final double width;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return Container(
      key: const ValueKey<String>('browse-folder-panel'),
      width: width,
      decoration: BoxDecoration(
        color: p.raised,
        border: BorderDirectional(end: BorderSide(color: p.outlineVariant)),
      ),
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
                  child: Semantics(
                    header: true,
                    child: Text(
                      l.browseFoldersTitle,
                      style: Theme.of(context).textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                StashIconButton(
                  key: const ValueKey<String>('browse-folders-close'),
                  icon: Icons.close_rounded,
                  semanticLabel: l.browseFoldersClose,
                  small: true,
                  onPressed: onClose,
                ),
              ],
            ),
          ),
          Expanded(child: FolderBrowser(list: list, fill: true)),
        ],
      ),
    );
  }
}

/// Folder tree of a Browse list, one level at a time (C8): a path of
/// crumbs (tap one to go back up), then the folders inside the current
/// one with the number of this kind's items in each (the folder and
/// everything below it).
///
/// Going into a folder is choosing it: the list shows that folder's items
/// at once, and the chip row shows it. "All folders" removes the folder
/// from the list's filter. Opened with a folder already chosen, the
/// browser starts inside it.
///
/// Cost: one request per level page (200 folders) plus one memoized count
/// per folder row built (rows are built lazily, so a level of N folders
/// costs O(visible rows) count requests). Reopening at a chosen folder
/// walks up its parents: O(depth) small requests.
class FolderBrowser extends ConsumerStatefulWidget {
  const FolderBrowser({super.key, required this.list, this.fill = false});

  final BrowseListId list;

  /// Fills its parent (panel) instead of sizing to its content (sheet).
  final bool fill;

  @override
  ConsumerState<FolderBrowser> createState() => _FolderBrowserState();
}

class _FolderBrowserState extends ConsumerState<FolderBrowser> {
  /// Folders from a library root down to the current one; empty = the
  /// library roots.
  List<FolderEntry> _trail = const <FolderEntry>[];

  /// Level pages shown ("Load more" adds one).
  int _pages = 1;

  /// Reading the chosen folder's parents on open.
  bool _resolving = false;

  /// Most parents walked when reopening (a guard against cycles).
  static const int _maxDepth = 64;

  BrowseKind get _kind => widget.list.kind;

  @override
  void initState() {
    super.initState();
    final FolderRef? chosen = selectedFolder(
      ref.read(browseListProvider(widget.list)).query.filter,
      _kind,
    );
    if (chosen != null) unawaited(_resolve(chosen));
  }

  /// Rebuilds the trail of [chosen] from its parents.
  Future<void> _resolve(FolderRef chosen) async {
    final FolderSource? src = ref.read(folderSourceProvider);
    if (src == null) return;
    setState(() => _resolving = true);
    final List<FolderEntry> up = <FolderEntry>[];
    String? id = chosen.id;
    while (id != null && up.length < _maxDepth) {
      final Result<FolderEntry?> r = await src.folder(id);
      final FolderEntry? f = r.valueOrNull;
      if (f == null) break;
      up.add(f);
      id = f.parentId;
    }
    if (!mounted) return;
    setState(() {
      _resolving = false;
      // Unreadable parents: start at the roots.
      _trail = id == null && up.isNotEmpty
          ? up.reversed.toList()
          : const <FolderEntry>[];
    });
  }

  String? get _parentId => _trail.isEmpty ? null : _trail.last.id;

  void _choose(List<FolderEntry> trail) {
    final BrowseController ctl = ref.read(
      browseListProvider(widget.list).notifier,
    );
    final FolderEntry? f = trail.isEmpty ? null : trail.last;
    unawaited(
      ctl.setFilter(
        withFolder(
          ref.read(browseListProvider(widget.list)).query.filter,
          _kind,
          f == null ? null : FolderRef(f.id, f.path),
        ),
      ),
    );
    setState(() {
      _trail = trail;
      _pages = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final FolderRef? chosen = ref.watch(
      browseListProvider(widget.list)
          .select((BrowseListState s) => selectedFolder(s.query.filter, _kind)),
    );
    final List<Widget> rows = <Widget>[
      _Crumbs(
        trail: _trail,
        onCrumb: (int depth) => _choose(_trail.sublist(0, depth)),
      ),
    ];
    if (_resolving) {
      rows.add(
        const Padding(
          padding: EdgeInsets.all(StashTokens.space4),
          child: Center(child: StashSpinner()),
        ),
      );
    } else {
      if (_trail.isNotEmpty) {
        final FolderEntry here = _trail.last;
        rows.add(
          _FolderRow(
            key: ValueKey<String>('folder-current-${here.id}'),
            kind: _kind,
            folder: here,
            current: true,
            selected: chosen?.id == here.id,
            onTap: () => _choose(_trail),
          ),
        );
      }
      rows.addAll(_level(context, l, chosen));
    }
    rows.add(const SizedBox(height: StashTokens.space4));
    return ListView(
      key: const ValueKey<String>('browse-folders'),
      shrinkWrap: !widget.fill,
      children: rows,
    );
  }

  List<Widget> _level(
    BuildContext context,
    AppLocalizations l,
    FolderRef? chosen,
  ) {
    final List<Widget> out = <Widget>[];
    FolderPage? last;
    for (int page = 1; page <= _pages; page++) {
      final AsyncValue<Result<FolderPage>> v = ref.watch(
        folderLevelProvider((parentId: _parentId, page: page)),
      );
      switch (v) {
        case AsyncData<Result<FolderPage>>(
          value: Ok<FolderPage>(:final FolderPage value),
        ):
          last = value;
          for (final FolderEntry f in value.folders) {
            out.add(
              _FolderRow(
                key: ValueKey<String>('folder-${f.id}'),
                kind: _kind,
                folder: f,
                selected: chosen?.id == f.id,
                onTap: () => _choose(<FolderEntry>[..._trail, f]),
              ),
            );
          }
        case AsyncData<Result<FolderPage>>(
              value: Err<FolderPage>(:final Failure failure),
            )
            when isAuthRecoveryFailure(failure):
          return <Widget>[
            ...out,
            AuthRecoveryBlock(failure: failure, compact: true),
          ];
        case AsyncData<Result<FolderPage>>(value: Err<FolderPage>()):
        case AsyncError<Result<FolderPage>>():
          return <Widget>[
            ...out,
            StateBlock(
              key: const ValueKey<String>('browse-folders-error'),
              kind: StateBlockKind.error,
              title: l.browseFoldersError,
              compact: true,
              actionLabel: l.browseRetry,
              onAction: () => ref.invalidate(
                folderLevelProvider((parentId: _parentId, page: page)),
              ),
            ),
          ];
        default:
          return <Widget>[
            ...out,
            const Padding(
              key: ValueKey<String>('browse-folders-loading'),
              padding: EdgeInsets.all(StashTokens.space4),
              child: Center(child: StashSpinner()),
            ),
          ];
      }
    }
    if (last != null && out.isEmpty) {
      out.add(
        Padding(
          key: const ValueKey<String>('browse-folders-empty'),
          padding: const EdgeInsets.all(StashTokens.space4),
          child: Text(
            l.browseFoldersEmpty,
            style: TextStyle(color: StashPalette.of(context).textMuted),
          ),
        ),
      );
    }
    final int shown = out.length;
    if (last != null && shown < last.count) {
      out.add(
        BrowseOptionRow(
          key: const ValueKey<String>('browse-folders-more'),
          label: l.browseFoldersLoadMore,
          icon: Icons.expand_more_rounded,
          selected: false,
          onTap: () => setState(() => _pages++),
        ),
      );
    }
    return out;
  }
}

/// "All folders › library › scenes": where the browser is; each crumb goes
/// back to that level (and chooses it). Wraps onto more lines rather than
/// clipping at large text.
class _Crumbs extends StatelessWidget {
  const _Crumbs({required this.trail, required this.onCrumb});

  final List<FolderEntry> trail;

  /// Called with how many folders of [trail] to keep (0 = all folders).
  final ValueChanged<int> onCrumb;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return Semantics(
      container: true,
      label: l.browseFoldersPath,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: StashTokens.space2,
          vertical: StashTokens.space1,
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            // A crumb never grows past the row: long names ellipsize.
            final double maxWidth = c.maxWidth;
            final List<Widget> parts = <Widget>[
              _Crumb(
                depth: 0,
                label: l.browseFoldersAll,
                maxWidth: maxWidth,
                onTap: trail.isEmpty ? null : () => onCrumb(0),
                current: trail.isEmpty,
              ),
            ];
            for (int i = 0; i < trail.length; i++) {
              final bool last = i == trail.length - 1;
              parts.add(
                ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: StashTokens.iconXs,
                    color: p.textMuted,
                  ),
                ),
              );
              parts.add(
                _Crumb(
                  depth: i + 1,
                  label: trail[i].name,
                  maxWidth: maxWidth,
                  onTap: last ? null : () => onCrumb(i + 1),
                  current: last,
                ),
              );
            }
            return Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: parts,
            );
          },
        ),
      ),
    );
  }
}

/// One crumb: the level's name, a 48 dp target; the level shown now is
/// plain text.
class _Crumb extends StatelessWidget {
  const _Crumb({
    required this.depth,
    required this.label,
    required this.maxWidth,
    required this.onTap,
    required this.current,
  });

  final int depth;
  final String label;
  final double maxWidth;
  final VoidCallback? onTap;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextStyle? style = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: current ? p.textPrimary : p.accentText,
      fontWeight: current ? FontWeight.w700 : FontWeight.w600,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: StashPressable(
        key: ValueKey<String>('folder-crumb-$depth'),
        onTap: onTap,
        semanticLabel: label,
        selected: current,
        dimWhenDisabled: false,
        borderRadius: const BorderRadius.all(
          Radius.circular(StashTokens.radiusSm),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space2,
            vertical: StashTokens.space1,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (depth == 0) ...<Widget>[
                Icon(
                  Icons.folder_copy_outlined,
                  size: StashTokens.iconXs,
                  color: style?.color,
                ),
                const SizedBox(width: StashTokens.space1),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One folder: icon, name, and how many of the kind's items it holds.
class _FolderRow extends ConsumerWidget {
  const _FolderRow({
    super.key,
    required this.kind,
    required this.folder,
    required this.selected,
    required this.onTap,
    this.current = false,
  });

  final BrowseKind kind;
  final FolderEntry folder;
  final bool selected;

  /// The folder the browser is in (shown above its subfolders).
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final int? count = ref
        .watch(
          folderCountProvider((kind: kind, id: folder.id, path: folder.path)),
        )
        .value
        ?.valueOrNull;
    final String countText = count == null
        ? ''
        : BrowseStrings.number(l, count);
    return StashPressable(
      onTap: onTap,
      semanticLabel: count == null
          ? folder.name
          : l.browseFolderRowSemantic(folder.name, countText),
      selected: selected,
      pressScale: StashTokens.pressScaleRow,
      borderRadius: BorderRadius.zero,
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
              Icon(
                current ? Icons.folder_open_rounded : Icons.folder_outlined,
                size: StashTokens.iconSm,
                color: selected ? p.action : p.textMuted,
              ),
              const SizedBox(width: StashTokens.space3),
              Expanded(
                child: Text(
                  folder.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(fontWeight: selected ? FontWeight.w700 : null),
                ),
              ),
              const SizedBox(width: StashTokens.space2),
              Text(
                countText,
                key: ValueKey<String>('folder-count-${folder.id}'),
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: p.textMuted),
              ),
              if (selected) ...<Widget>[
                const SizedBox(width: StashTokens.space2),
                Icon(
                  Icons.check_rounded,
                  size: StashTokens.iconSm,
                  color: p.action,
                ),
              ] else if (!current) ...<Widget>[
                const SizedBox(width: StashTokens.space1),
                Icon(
                  Icons.chevron_right_rounded,
                  size: StashTokens.iconSm,
                  color: p.textMuted,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
