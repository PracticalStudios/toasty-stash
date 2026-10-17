import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../data/edit_source.dart';

/// Reads one page of picker names for a search text.
typedef PickPageReader = Future<Result<PickPage>> Function(
  String query,
  int page,
);

/// Reads a picker's search from the [EditSource]: page by page when the
/// source can ([PagedPickSearch]), a single page otherwise.
PickPageReader pickPageReader(EditSource src, EditEntity kind) {
  final EditSource plain = src;
  if (plain is PagedPickSearch) {
    final PagedPickSearch paged = plain as PagedPickSearch;
    return (String q, int page) => paged.searchPage(kind, q, page: page);
  }
  return (String q, int page) async {
    if (page > 1) {
      return const Ok<PickPage>(PickPage(<EditPick>[], hasMore: false));
    }
    final Result<List<EditPick>> r = await src.search(kind, q);
    return r.map((List<EditPick> items) => PickPage(items, hasMore: false));
  };
}

/// The growing result list of a picker: page 1 of a search replaces the
/// list, later pages are appended as the list is scrolled to its end.
/// A newer search drops any page still on the way.
class PickerPaging {
  PickerPaging({
    required this.reader,
    required this.changed,
    required this.alive,
  });

  PickPageReader reader;
  final VoidCallback changed;
  final bool Function() alive;

  /// Null before the first answer; afterwards the names loaded so far
  /// (or the failure of the first page).
  Result<List<EditPick>>? results;
  bool hasMore = false;
  bool loadingMore = false;
  Failure? moreFailure;

  int _request = 0;
  int _pages = 0;
  String _query = '';
  bool _scheduled = false;

  /// True from the start of [search] until its page 1 is handled. While it
  /// is set the list still holds the old query, so no later page is read.
  bool _searching = false;
  final List<EditPick> _items = <EditPick>[];
  final Set<String> _ids = <String>{};

  /// A later page that failed for lack of a connection (or was cancelled):
  /// no note, the next scroll asks again.
  bool get quietFailure {
    final Failure? f = moreFailure;
    return f != null && (isConnectivityFailure(f) || f is CancelledFailure);
  }

  /// A row after the last name: the next page loading or its failure.
  bool get hasFooter => hasMore || loadingMore || moreFailure != null;

  /// Starts a search for [q]. A newer call supersedes an older one: the
  /// older answer is dropped and the newer one clears [_searching].
  Future<void> search(String q) async {
    final int id = ++_request;
    _query = q;
    _searching = true;
    loadingMore = false;
    moreFailure = null;
    final Result<PickPage> r = await reader(q, 1);
    if (id != _request) return; // a newer search owns _searching now
    _searching = false;
    if (!alive()) return;
    switch (r) {
      case Ok<PickPage>(:final PickPage value):
        _items
          ..clear()
          ..addAll(value.items);
        _ids
          ..clear()
          ..addAll(value.items.map((EditPick e) => e.id));
        _pages = 1;
        hasMore = value.hasMore;
        results = Ok<List<EditPick>>(List<EditPick>.of(_items));
      case Err<PickPage>(:final Failure failure):
        hasMore = false;
        results = Err<List<EditPick>>(failure);
    }
    changed();
  }

  Future<void> loadMore() async {
    if (!alive() ||
        _searching ||
        !hasMore ||
        loadingMore ||
        results is! Ok<List<EditPick>>) {
      return;
    }
    final int id = _request;
    loadingMore = true;
    moreFailure = null;
    changed();
    final Result<PickPage> r = await reader(_query, _pages + 1);
    if (!alive() || id != _request) return;
    loadingMore = false;
    switch (r) {
      case Ok<PickPage>(:final PickPage value):
        final List<EditPick> fresh = <EditPick>[
          for (final EditPick e in value.items)
            if (_ids.add(e.id)) e,
        ];
        _items.addAll(fresh);
        _pages++;
        hasMore = value.hasMore;
        results = Ok<List<EditPick>>(List<EditPick>.of(_items));
      case Err<PickPage>(:final Failure failure):
        moreFailure = failure;
    }
    changed();
  }

  /// The end-of-list row was built: read the next page after this frame
  /// (a build may not change state).
  void nearEnd() {
    if (_scheduled ||
        _searching ||
        !hasMore ||
        loadingMore ||
        moreFailure != null) {
      return;
    }
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (alive() && moreFailure == null) unawaited(loadMore());
    });
  }

  void retryMore() => unawaited(loadMore());

  /// A scroll began: one more try for a quietly failed page.
  void scrollStarted() {
    if (!quietFailure) return;
    scheduleMicrotask(() {
      if (alive() && quietFailure && !loadingMore) unawaited(loadMore());
    });
  }
}

/// The row after the last name of a picker list. In a scrolling list
/// ([inline] false) building it asks for the next page; in the short
/// layout, where the whole list is built at once, a More row asks.
class PickerMoreRow extends StatelessWidget {
  const PickerMoreRow({super.key, required this.paging, required this.inline});

  final PickerPaging paging;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final Failure? failure = paging.moreFailure;
    if (paging.quietFailure) {
      return const SizedBox(
        key: ValueKey<String>('edit-picker-more-quiet'),
        height: StashTokens.minTouchTarget,
      );
    }
    if (failure != null) {
      return KeyedSubtree(
        key: const ValueKey<String>('edit-picker-more-failed'),
        child: StateBlock(
          kind: StateBlockKind.error,
          title: l.browseLoadMoreFailed,
          compact: true,
          actionLabel: l.browseRetry,
          onAction: paging.retryMore,
        ),
      );
    }
    if (inline && !paging.loadingMore) {
      return TextButton(
        key: const ValueKey<String>('edit-picker-more-button'),
        onPressed: paging.retryMore,
        child: Text(l.browseMoreButton),
      );
    }
    if (!inline) paging.nearEnd();
    return ConstrainedBox(
      key: const ValueKey<String>('edit-picker-more'),
      constraints: const BoxConstraints(minHeight: StashTokens.minTouchTarget),
      child: SpinnerGate(
        loading: true,
        holdMinimum: false,
        waiting: const SizedBox(height: StashTokens.minTouchTarget),
        spinner: Center(
          child: StashSpinner(semanticLabel: l.browseLoadingMore),
        ),
        builder: (BuildContext context) => const SizedBox.shrink(),
      ),
    );
  }
}
