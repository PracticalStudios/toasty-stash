import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../common/detail/detail_loading.dart';
import '../data/gallery_source.dart';

export '../../common/detail/detail_loading.dart'
    show
        DetailPhase,
        DetailState,
        DetailChange,
        DetailChangeSaved,
        DetailChangeNotSaved;

/// Loads one gallery and owns its rating write (fork `GalleryPage`:
/// `updateGallery(rating100)`). Loading, refresh and the optimistic write
/// come from [DetailLoadController]; each load is one `findGallery`.
class GalleryDetailController extends DetailLoadController<GalleryDetail> {
  GalleryDetailController(this.id);

  final String id;

  GallerySource? get _source => ref.read(gallerySourceProvider);

  @override
  DetailState<GalleryDetail> build() =>
      initialState(hasSource: ref.watch(gallerySourceProvider) != null);

  @override
  Future<Result<GalleryDetail?>>? fetch() => _source?.load(id);

  @override
  void onRefresh() => _source?.invalidateCounts();

  /// Sets the rating (0 or null clears it). Shows at once; goes back when
  /// the write fails or is blocked offline.
  Future<DetailChange<int?>> setRating(int? rating100) async {
    final GalleryDetail? d = state.detail;
    final int? previous = d?.card.rating100;
    final int? next = (rating100 == null || rating100 <= 0) ? null : rating100;
    final GallerySource? source = _source;
    if (d == null || source == null) {
      return DetailChangeNotSaved<int?>(
        const UnknownFailure('Not loaded'),
        previous,
      );
    }
    return optimisticWrite<int?>(
      before: d,
      previous: previous,
      next: next,
      apply: (GalleryDetail cur, int? v) =>
          cur.copyWith(card: cur.card.copyWith(rating100: v)),
      write: () => source.setRating(id, next),
    );
  }
}

/// Detail state per gallery. Auto-disposed when no page shows it.
final galleryDetailControllerProvider = NotifierProvider.autoDispose
    .family<GalleryDetailController, DetailState<GalleryDetail>, String>(
      GalleryDetailController.new,
    );
