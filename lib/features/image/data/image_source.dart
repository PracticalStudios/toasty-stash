import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/domain/criterion.dart' show IdLabel;
import '../../browse/domain/filter_entity.dart';
import 'image_list_ref.dart';

export '../../../data/repos/entities/entity_repositories.dart'
    show OCountChange;

/// One page of an image list and the list's total.
class ImagePage {
  const ImagePage({required this.items, required this.count});

  final List<ImageCard> items;
  final int count;
}

/// Everything the image viewer and the gallery image grid read and write
/// for one server. The real implementation is [SessionImageSource]; tests
/// pass fakes.
abstract class ImageSource {
  /// Page [page] (1-based) of [list], with the list's total.
  Future<Result<ImagePage>> page(ImageListRef list, int page);

  /// Full detail of one image (overlay: details, photographer, file
  /// fields), or `Ok(null)` when it no longer exists.
  Future<Result<ImageDetail?>> detail(String id);

  /// Rating only; null clears it. Blocked while offline.
  Future<Result<int?>> setRating(String id, int? rating100);

  /// O-counter change; returns the new count. Blocked while offline.
  Future<Result<int>> changeO(String id, OCountChange change);

  /// Replaces the tags; returns them as stored. Blocked while offline.
  Future<Result<List<EntityRef>>> setTags(String id, List<String> tagIds);

  /// Replaces the performers; returns them as stored. Blocked offline.
  Future<Result<List<EntityRef>>> setPerformers(String id, List<String> ids);

  /// Name search for the add-tag / add-performer pickers.
  Future<Result<List<IdLabel>>> lookup(FilterEntity target, String q);
}

/// [ImageSource] over the active [ServerSession]: reads through
/// `session.runCached` (so pages the Browse grid already read are served
/// again while offline), writes through `session.mutate`.
class SessionImageSource implements ImageSource {
  SessionImageSource(this.session, {BrowseSource? browse})
    : _browse = browse ?? SessionBrowseSource(session);

  final ServerSession session;
  final BrowseSource _browse;

  ImageRepository get _images => session.entities.images;

  /// The Browse list's read-cache key for the same page
  /// (`SessionBrowseSource.list`), so both share one cached answer.
  static String pageKey(ImageListRef list, int page) {
    final Map<String, Object?> find = <String, Object?>{
      'page': page,
      'per_page': list.perPage,
      'sort': list.sort.sortKey,
      'direction': list.sort.direction.wire,
      'q': list.q,
      'filter': list.filter,
    };
    final String base = 'list:image:${jsonEncode(find)}';
    return list.ids == null ? base : '$base:ids:${list.ids!.join(',')}';
  }

  @override
  Future<Result<ImagePage>> page(ImageListRef list, int page) async {
    final Result<EntityPage<ImageCard>> r = await session.runCached(
      pageKey(list, page),
      () => _images.list(
        page: page,
        perPage: list.perPage,
        sort: list.sort.sortKey,
        direction: list.sort.direction.wire,
        q: list.q,
        filter: list.filter,
        ids: list.ids,
      ),
    );
    ImagePage toPage(EntityPage<ImageCard> p) =>
        ImagePage(items: p.items, count: p.count);
    return switch (r) {
      Ok<EntityPage<ImageCard>>(:final EntityPage<ImageCard> value) =>
        Ok<ImagePage>(toPage(value)),
      Err<EntityPage<ImageCard>>(
        failure: PartialDataFailure(partialData: final EntityPage<ImageCard> p),
      ) =>
        Ok<ImagePage>(toPage(p)),
      Err<EntityPage<ImageCard>>(:final Failure failure) => Err<ImagePage>(
        failure,
      ),
    };
  }

  @override
  Future<Result<ImageDetail?>> detail(String id) =>
      session.runCached('image-detail:$id', () => _images.detail(id));

  @override
  Future<Result<int?>> setRating(String id, int? rating100) =>
      session.mutate(() => _images.setRating(id, rating100));

  @override
  Future<Result<int>> changeO(String id, OCountChange change) =>
      session.mutate(() => _images.changeO(id, change));

  @override
  Future<Result<List<EntityRef>>> setTags(String id, List<String> tagIds) =>
      session.mutate(() => _images.setTags(id, tagIds));

  @override
  Future<Result<List<EntityRef>>> setPerformers(String id, List<String> ids) =>
      session.mutate(() => _images.setPerformers(id, ids));

  @override
  Future<Result<List<IdLabel>>> lookup(FilterEntity target, String q) =>
      _browse.lookup(target, q);
}

/// The active session's [ImageSource]; null while no server is open.
final Provider<ImageSource?> imageSourceProvider = Provider<ImageSource?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  return session == null ? null : SessionImageSource(session);
});
