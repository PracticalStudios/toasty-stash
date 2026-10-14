/// Abortable Browse reads for search (D88.8, review r1 #1).
///
/// The search field needs its in-flight reads torn down when the text
/// changes. [BrowseSource] has no cancellation, so search reads through
/// [AbortableBrowseSource] when the active source supports it, and through
/// [BrowseSource.list] (late answers dropped, requests left running)
/// otherwise: tests that inject a plain fake keep working.
///
/// [SessionSearchSource] is the session's own source with an abort token:
/// its reads use `ServerSession.runCached` with the same key as
/// `SessionBrowseSource.list`, so the offline cache and partial-data rules
/// stay identical.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/graphql/request_abort.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/model/browse_kind.dart';

/// A [BrowseSource] whose reads can be aborted with a [RequestAbortToken].
abstract interface class AbortableBrowseSource implements BrowseSource {
  /// One page, aborted when [cancel] completes; arguments as
  /// [BrowseSource.list].
  Future<Result<BrowsePage>> listAbortable(
    BrowseKind kind, {
    required int page,
    required int perPage,
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
    required RequestAbortToken cancel,
  });
}

/// [SessionBrowseSource]'s list read with an abort token. The mapping and
/// the read-cache key are the same as `SessionBrowseSource.list`
/// (`browse_source.dart`); keep them in step.
class SessionSearchSource extends SessionBrowseSource
    implements AbortableBrowseSource {
  SessionSearchSource(super.session);

  @override
  Future<Result<BrowsePage>> listAbortable(
    BrowseKind kind, {
    required int page,
    required int perPage,
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
    required RequestAbortToken cancel,
  }) => readPage(
    kind,
    page: page,
    perPage: perPage,
    sort: sort,
    direction: direction,
    q: q,
    filter: filter,
    cancel: cancel,
  );
}

/// The active session's source with abortable reads; any other source
/// (tests inject a fake through [browseSourceProvider]) passes through.
final Provider<BrowseSource?> searchBrowseSourceProvider =
    Provider<BrowseSource?>((Ref ref) {
      final BrowseSource? src = ref.watch(browseSourceProvider);
      if (src is SessionBrowseSource && src is! AbortableBrowseSource) {
        return SessionSearchSource(src.session);
      }
      return src;
    });
