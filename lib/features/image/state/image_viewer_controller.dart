import 'package:flutter/foundation.dart';

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/domain/sort.dart';
import '../../common/detail/detail_loading.dart'
    show DetailChange, DetailChangeNotSaved, DetailChangeSaved;
import '../data/image_list_ref.dart';
import '../../scene/data/scene_detail_source.dart' show settleAddedO;
import '../data/image_source.dart';
import 'image_paged_list.dart';

export '../../common/detail/detail_loading.dart'
    show DetailChange, DetailChangeNotSaved, DetailChangeSaved;

/// State of one open viewer (fork `ImageDetailsViewModel`): the list it
/// walks ([images]), the current position, the current image's full
/// detail for the overlay, and the image writes (rating, O-counter, tags,
/// performers), each shown at once and rolled back when the server
/// refuses it or the app is offline.
///
/// Owned by the viewer screen's state, so rotation and resize keep it.
/// Memory: the paged list's window plus one [ImageDetail]; each settle
/// costs at most one detail read (cached per session).
class ImageViewerController extends ChangeNotifier {
  ImageViewerController({
    required ImageSource source,
    required ImageListRef list,
  }) : _source = source,
       _index = list.index,
       images = ImagePagedList(source: source, list: list) {
    images.addListener(_onImages);
  }

  final ImagePagedList images;
  ImageSource _source;
  int _index;

  ImageDetail? _detail;
  String? _detailId;
  bool _detailLoading = false;
  Failure? _detailFailure;
  int _detailEpoch = 0;
  int _writes = 0;
  bool _disposed = false;

  /// Current position (0-based), within the list once it is known.
  int get index {
    final int n = images.length;
    if (n == 0) return _index < 0 ? 0 : _index;
    return _index.clamp(0, n - 1);
  }

  /// Current image card, or null while its page loads.
  ImageCard? get current => images.itemAt(index);

  /// Full detail of the current image, once read.
  ImageDetail? get detail {
    final ImageDetail? d = _detail;
    final ImageCard? c = current;
    return d != null && c != null && d.card.id == c.id ? d : null;
  }

  bool get detailLoading => _detailLoading;
  Failure? get detailFailure => _detailFailure;

  /// Detail reads that succeeded so far (a quiet retry's backoff starts
  /// over when this changed since its failure).
  int get detailReads => _detailReads;
  int _detailReads = 0;

  /// A write is in flight.
  bool get writing => _writes > 0;

  /// The list at the current position (what the route keeps).
  ImageListRef get currentRef => images.list.at(index, imageId: current?.id);

  SortSpec get sort => images.list.sort;

  Future<void> start() => images.start();

  /// New session (server switch): same list, new source.
  void rebind(ImageSource source) {
    if (identical(source, _source)) return;
    _source = source;
    _detailId = null;
    images.replace(currentRef, source: source);
  }

  /// The pager settled on [i].
  void settle(int i) {
    if (i == _index) return;
    _index = i;
    images.focus(i);
    _notify();
    _loadDetail();
  }

  /// The same images in [next] order, from the first one.
  Future<void> resort(SortSpec next) {
    _index = 0;
    _detailId = null;
    _detail = null;
    return images.replace(images.list.withSort(next));
  }

  /// The image with [id] was deleted: it leaves the list and the viewer
  /// stays where it was, now on the image after it (the one before it
  /// when it was the last). False when it was not in the list's memory.
  bool removeImage(String id) {
    final int before = index;
    final int? at = images.remove(id);
    if (at == null) return false;
    if (at < before) _index = before - 1;
    final int n = images.length;
    if (_index >= n) _index = n > 0 ? n - 1 : 0;
    // The detail of the image now on screen (the list's notice may have
    // asked already; a second ask for the same image does nothing).
    _loadDetail();
    _notify();
    return true;
  }

  void _onImages() {
    _loadDetail();
    _notify();
  }

  /// Reads the current image's detail again (overlay retry).
  void reloadDetail() {
    _detailId = null;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final ImageCard? c = images.itemAt(index);
    if (c == null || _detailId == c.id) return;
    _detailId = c.id;
    _detail = null;
    _detailFailure = null;
    _detailLoading = true;
    final int epoch = ++_detailEpoch;
    final Result<ImageDetail?> r = await _source.detail(c.id);
    if (_disposed || epoch != _detailEpoch) return;
    _detailLoading = false;
    switch (r) {
      case Ok<ImageDetail?>(:final ImageDetail? value):
        _detailReads++;
        _detail = value;
      case Err<ImageDetail?>(:final Failure failure):
        _detailFailure = failure;
    }
    _notify();
  }

  // ------------------------------------------------------------- writes

  /// Card of [id] as currently known (detail first, then the list).
  ImageCard? _card(String id) {
    final ImageDetail? d = _detail;
    if (d != null && d.card.id == id) return d.card;
    final ImageCard? c = current;
    return c != null && c.id == id ? c : null;
  }

  void _apply(ImageCard updated) {
    images.patch(updated);
    final ImageDetail? d = _detail;
    if (d != null && d.card.id == updated.id) {
      _detail = d.copyWith(card: updated);
    }
    _notify();
  }

  /// Shows `apply(card, next)` at once, runs [write], then keeps the
  /// stored value or goes back to [previous].
  Future<DetailChange<V>> _optimistic<V>({
    required String id,
    required V previous,
    required V next,
    required ImageCard Function(ImageCard card, V value) apply,
    required Future<Result<V>> Function() write,
  }) async {
    final ImageCard? before = _card(id);
    if (before == null) {
      return DetailChangeNotSaved<V>(
        const UnknownFailure('Not loaded'),
        previous,
      );
    }
    _writes++;
    _apply(apply(before, next));
    final Result<V> r = await write();
    _writes--;
    if (_disposed) {
      return switch (r) {
        Ok<V>(:final V value) => DetailChangeSaved<V>(
          saved: value,
          previous: previous,
        ),
        Err<V>(:final Failure failure) => DetailChangeNotSaved<V>(
          failure,
          previous,
        ),
      };
    }
    final ImageCard now = _card(id) ?? before;
    switch (r) {
      case Ok<V>(:final V value):
        _apply(apply(now, value));
        return DetailChangeSaved<V>(saved: value, previous: previous);
      case Err<V>(:final Failure failure):
        _apply(apply(now, previous));
        return DetailChangeNotSaved<V>(failure, previous);
    }
  }

  /// Sets the current image's rating (0 or null clears it).
  Future<DetailChange<int?>> setRating(int? rating100, {String? imageId}) {
    final String? id = imageId ?? current?.id;
    final int? next = (rating100 == null || rating100 <= 0) ? null : rating100;
    final int? previous = id == null ? null : _card(id)?.rating100;
    if (id == null) return _notLoaded(previous);
    return _optimistic<int?>(
      id: id,
      previous: previous,
      next: next,
      apply: (ImageCard c, int? v) => c.copyWith(rating100: v),
      write: () => _source.setRating(id, next),
    );
  }

  /// Increments, decrements or resets the current image's O-counter.
  Future<DetailChange<int>> changeO(OCountChange change, {String? imageId}) {
    final String? id = imageId ?? current?.id;
    final int previous = id == null ? 0 : (_card(id)?.oCounter ?? 0);
    if (id == null) return _notLoaded(previous);
    final int next = switch (change) {
      OCountChange.increment => previous + 1,
      OCountChange.decrement => previous > 0 ? previous - 1 : 0,
      OCountChange.reset => 0,
    };
    final Future<DetailChange<int>> written = _optimistic<int>(
      id: id,
      previous: previous,
      next: next,
      apply: (ImageCard c, int v) => c.copyWith(oCounter: v),
      write: () => _source.changeO(id, change),
    );
    return change == OCountChange.increment
        ? _settleO(written, id)
        : written;
  }

  /// A +1 that timed out is read back ([settleAddedO]).
  Future<DetailChange<int>> _settleO(
    Future<DetailChange<int>> written,
    String id,
  ) async {
    final DetailChange<int> r = await written;
    if (r case DetailChangeNotSaved<int>(
      :final Failure failure,
      :final int previous,
    ) when !_disposed) {
      void show(int value) {
        final ImageCard? now = _card(id);
        if (!_disposed && now != null) _apply(now.copyWith(oCounter: value));
      }

      final Result<int> settled = await settleAddedO(
        Err<int>(failure),
        before: previous,
        read: () async =>
            (await _source.detail(id)).valueOrNull?.card.oCounter,
        late: show,
      );
      if (settled case Ok<int>(:final int value)) {
        show(value);
        return DetailChangeSaved<int>(saved: value, previous: previous);
      }
    }
    return r;
  }

  /// Brings image [imageId]'s O-counter back to [target] (undo): one
  /// increment or decrement per step, O(|difference|) requests. Stash has
  /// no "set O-counter" for images.
  Future<DetailChange<int>> restoreO(String imageId, int target) async {
    final int start = _card(imageId)?.oCounter ?? 0;
    int count = start;
    while (count != target) {
      final DetailChange<int> step = await changeO(
        count < target ? OCountChange.increment : OCountChange.decrement,
        imageId: imageId,
      );
      switch (step) {
        case DetailChangeSaved<int>(:final int saved):
          if (saved == count) {
            return DetailChangeSaved<int>(saved: saved, previous: start);
          }
          count = saved;
        case DetailChangeNotSaved<int>():
          return step;
      }
    }
    return DetailChangeSaved<int>(saved: count, previous: start);
  }

  /// Replaces the current image's tags with [next].
  Future<DetailChange<List<EntityRef>>> setTags(
    List<EntityRef> next, {
    String? imageId,
  }) {
    final String? id = imageId ?? current?.id;
    final List<EntityRef> previous = id == null
        ? const <EntityRef>[]
        : (_card(id)?.tags ?? const <EntityRef>[]);
    if (id == null) return _notLoaded(previous);
    return _optimistic<List<EntityRef>>(
      id: id,
      previous: previous,
      next: next,
      apply: (ImageCard c, List<EntityRef> v) => c.copyWith(tags: v),
      write: () =>
          _source.setTags(id, <String>[for (final EntityRef t in next) t.id]),
    );
  }

  /// Replaces the current image's performers with [next].
  Future<DetailChange<List<EntityRef>>> setPerformers(
    List<EntityRef> next, {
    String? imageId,
  }) {
    final String? id = imageId ?? current?.id;
    final List<PerformerRef> before = id == null
        ? const <PerformerRef>[]
        : (_card(id)?.performers ?? const <PerformerRef>[]);
    final List<EntityRef> previous = <EntityRef>[
      for (final PerformerRef p in before) EntityRef(id: p.id, name: p.name),
    ];
    if (id == null) return _notLoaded(previous);
    final Map<String, PerformerRef> known = <String, PerformerRef>{
      for (final PerformerRef p in before) p.id: p,
    };
    return _optimistic<List<EntityRef>>(
      id: id,
      previous: previous,
      next: next,
      apply: (ImageCard c, List<EntityRef> v) => c.copyWith(
        performers: <PerformerRef>[
          for (final EntityRef r in v)
            known[r.id] ?? PerformerRef(id: r.id, name: r.name),
        ],
      ),
      write: () => _source.setPerformers(id, <String>[
        for (final EntityRef p in next) p.id,
      ]),
    );
  }

  static Future<DetailChange<V>> _notLoaded<V>(V previous) =>
      Future<DetailChange<V>>.value(
        DetailChangeNotSaved<V>(const UnknownFailure('Not loaded'), previous),
      );

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _detailEpoch++;
    images
      ..removeListener(_onImages)
      ..dispose();
    super.dispose();
  }
}
