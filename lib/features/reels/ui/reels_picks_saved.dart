/// The saved-filter list of the Reels Filter window (D229, D253; mockup
/// `mockups/decisions/reels-filter-prototype.html`): the server's saved
/// scene filters, one choice at a time (round marks, not ticks). The pins
/// went with the quick filters (D253 Q2 A).
///
/// The list is the browse picker ([IdPicker]) fed from the saved filters
/// the Reels screen holds, a page at a time, with the search matched by
/// name; [ReelsSavedPages] is that reader.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/graphql/request_abort.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/data/browse_source.dart' show LookupPage;
import '../../browse/domain/criterion.dart' show IdLabel;
import '../../browse/domain/saved_filter.dart';

/// What the picker's Saved kind shows: the saved filters as the Reels
/// screen holds them now.
class ReelsSavedList {
  const ReelsSavedList({
    this.filters = const <SavedFilter>[],
    this.loading = false,
    this.failure,
    this.reads = 0,
  });

  final List<SavedFilter> filters;

  /// The first read is on the way (nothing to show yet).
  final bool loading;

  /// The last read failed; [filters] may still hold an earlier answer.
  final Failure? failure;

  /// Reads that have ended so far; a change tells the waiting page a read
  /// ended even when loading and failure look the same as before.
  final int reads;

  /// Nothing to show and the read failed: the list shows the error.
  bool get failed => failure != null && filters.isEmpty;
}

/// Reads [ReelsSavedList] page by page for the picker. While the first
/// read is on the way the page waits (the picker shows its placeholder
/// rows); a failed read answers with its failure, and the picker's Retry
/// asks for the saved filters again.
class ReelsSavedPages {
  ReelsSavedPages(this._list, {required this.onReload});

  /// Rows per page, as the server's name search.
  static const int pageSize = 40;

  /// Asks for the saved filters again (Retry).
  final VoidCallback? onReload;

  ReelsSavedList _list;
  Completer<void>? _changed;
  bool _retry = false;
  bool _closed = false;

  /// The saved filters changed: waiting pages go on.
  void update(ReelsSavedList list) {
    _list = list;
    _changed?.complete();
    _changed = null;
  }

  void close() {
    _closed = true;
    _changed?.complete();
    _changed = null;
  }

  Future<void> _nextChange() => (_changed ??= Completer<void>()).future;

  /// The filter behind a row of [page]'s answer.
  SavedFilter? filter(String id) {
    for (final SavedFilter f in _list.filters) {
      if (f.id == id) return f;
    }
    return null;
  }

  Future<Result<LookupPage>> page(
    String q, {
    required int page,
    RequestAbortToken? cancel,
  }) async {
    if (_retry && _list.failed && onReload != null) {
      _retry = false;
      // The picker may be mounting (IdPicker.initState loads at once), so
      // the reload leaves the build: it runs right after the frame.
      final VoidCallback reload = onReload!;
      final Future<void> changed = _nextChange();
      scheduleMicrotask(() {
        if (!_closed) reload();
      });
      await changed;
    }
    while (!_closed && _list.loading) {
      await _nextChange();
    }
    if (_closed) return const Err<LookupPage>(CancelledFailure());
    if (_list.failed) {
      _retry = true;
      return Err<LookupPage>(_list.failure!);
    }
    final String needle = q.trim().toLowerCase();
    final List<IdLabel> all = <IdLabel>[
      for (final SavedFilter f in _list.filters)
        if (f.id case final String id)
          if (needle.isEmpty || f.name.toLowerCase().contains(needle))
            IdLabel(id, f.name),
    ];
    final int from = (page - 1) * pageSize;
    final int to = from + pageSize;
    return Ok<LookupPage>(
      LookupPage(
        from >= all.length
            ? const <IdLabel>[]
            : all.sublist(from, to > all.length ? all.length : to),
        hasMore: to < all.length,
        total: all.length,
      ),
    );
  }
}

/// One saved filter: the round mark and its name (with "Active" under it
/// while it is on), then rename and delete (D253 prototype).
class ReelsSavedRow extends StatelessWidget {
  const ReelsSavedRow({
    super.key,
    required this.id,
    required this.name,
    required this.active,
    required this.onSelect,
    this.onRename,
    this.onDelete,
  });

  final String id;
  final String name;
  final bool active;
  final VoidCallback onSelect;
  final VoidCallback? onRename;
  final VoidCallback? onDelete;

  /// One row is at least this tall (the tick rows next door are too).
  static const double minHeight = 56;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final ThemeData theme = Theme.of(context);
    final Color accent = theme.colorScheme.primary;
    return Row(
      children: <Widget>[
        Expanded(
          // One choice of a group: TalkBack reads a radio button.
          child: Semantics(
            container: true,
            inMutuallyExclusiveGroup: true,
            checked: active,
            label: name,
            onTap: onSelect,
            excludeSemantics: true,
            child: InkWell(
              key: ValueKey<String>('reels-saved-$id'),
              onTap: onSelect,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: minHeight),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: StashTokens.space4,
                    end: StashTokens.space2,
                    top: StashTokens.space2,
                    bottom: StashTokens.space2,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        active
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 24,
                        color: active ? accent : p.textMuted,
                      ),
                      const SizedBox(width: StashTokens.space4),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyLarge,
                            ),
                            if (active)
                              Text(
                                l.reelsSavedActive,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: StashPalette.of(context).accentText,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (onRename != null)
          StashIconButton(
            key: ValueKey<String>('reels-saved-rename-$id'),
            icon: Icons.drive_file_rename_outline_rounded,
            semanticLabel: l.browseSavedRename(name),
            variant: StashIconButtonVariant.muted,
            onPressed: onRename,
          ),
        if (onDelete != null)
          StashIconButton(
            key: ValueKey<String>('reels-saved-delete-$id'),
            icon: Icons.delete_outline_rounded,
            semanticLabel: l.browseSavedDelete(name),
            variant: StashIconButtonVariant.muted,
            onPressed: onDelete,
          ),
        const SizedBox(width: StashTokens.space1),
      ],
    );
  }
}

/// Rows shaped like [ReelsSavedRow] while the saved filters are on the
/// way (D172: nothing jumps when they come).
class ReelsSavedPlaceholder extends StatelessWidget {
  const ReelsSavedPlaceholder({super.key});

  static const int rows = 6;

  @override
  Widget build(BuildContext context) => SkeletonRegion(
    key: const ValueKey<String>('reels-saved-loading'),
    // D189, D212: no loading words on screen; the screen reader hears
    // one label, as for the Reels details placeholder rows.
    semanticLabel: AppLocalizations.of(context).reelsLoading,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < rows; i++)
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: ReelsSavedRow.minHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
                vertical: StashTokens.space2,
              ),
              child: Row(
                children: <Widget>[
                  const SkeletonBox(
                    width: 24,
                    height: 24,
                    shape: BoxShape.circle,
                  ),
                  const SizedBox(width: StashTokens.space4),
                  Expanded(
                    child: SkeletonTextLine(
                      style: Theme.of(context).textTheme.bodyLarge,
                      widthFactor: i.isEven ? 0.55 : 0.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
