import 'package:flutter/foundation.dart';

import '../data/image_filter_store.dart';
import '../domain/image_color_filter.dart';

/// The viewer's color filter (fork `ImageDetailsViewModel.imageFilter`):
///
/// * opening a gallery's images loads the filter saved for the gallery as
///   the default of every image;
/// * each image starts from that default, and a filter saved for the image
///   itself replaces it;
/// * slider changes apply live and stay unsaved until [saveImage] or
///   [saveGallery]; [reset] returns to neutral.
///
/// One store read per image shown (two for the first image of a gallery).
class ImageFilterController extends ChangeNotifier {
  ImageFilterController({this.store, this.galleryId});

  ImageFilterStore? store;

  /// Gallery the viewer's list belongs to; null for other lists.
  final String? galleryId;

  ImageColorFilter _current = ImageColorFilter.none;
  ImageColorFilter _galleryDefault = ImageColorFilter.none;
  bool _galleryLoaded = false;
  String? _imageId;
  int _token = 0;
  bool _disposed = false;

  /// Filters worked out for images already looked at ([known], [learn]):
  /// the saved filter of the image, else the gallery default.
  final Map<String, ImageColorFilter> _known = <String, ImageColorFilter>{};
  final Set<String> _learning = <String>{};

  ImageColorFilter get current => _current;
  String? get imageId => _imageId;

  /// Shows [imageId]: its saved filter, else the gallery's, else none.
  Future<void> show(String imageId) async {
    if (imageId == _imageId) return;
    _imageId = imageId;
    final int token = ++_token;
    final ImageFilterStore? s = store;
    if (s == null) {
      _set(ImageColorFilter.none);
      return;
    }
    final String? g = galleryId;
    if (g != null && !_galleryLoaded) {
      _galleryDefault = await s.gallery(g) ?? ImageColorFilter.none;
      _galleryLoaded = true;
      if (token != _token || _disposed) return;
    }
    // Starts from the gallery default at once, so the image never shows
    // the previous image's filter.
    _set(_galleryDefault);
    final ImageColorFilter? own = await s.image(imageId);
    if (token != _token || _disposed) return;
    if (own != null) _set(own);
    _known[imageId] = own ?? _galleryDefault;
  }

  /// The filter [imageId] shows when it is on screen, if it is known now:
  /// the live one for the image on screen (slider changes included), the
  /// remembered one for an image seen or [learn]ed before; else null. O(1).
  /// The gallery line's scrub photo uses it so a thumbnail carries the
  /// image's filter from its first frame instead of popping on release.
  ImageColorFilter? known(String imageId) =>
      imageId == _imageId && _known.containsKey(imageId)
      ? _current
      : _known[imageId];

  /// Works out and remembers the filter of [imageId] without showing it:
  /// one store read (two for the first lookup of a gallery). Never notifies
  /// listeners; the caller looks with [known] once this completes. A lookup
  /// already running for the image is not started twice.
  Future<void> learn(String imageId) async {
    if (_known.containsKey(imageId) || !_learning.add(imageId)) return;
    try {
      final ImageFilterStore? s = store;
      if (s == null) {
        _known[imageId] = ImageColorFilter.none;
        return;
      }
      final String? g = galleryId;
      if (g != null && !_galleryLoaded) {
        _galleryDefault = await s.gallery(g) ?? ImageColorFilter.none;
        _galleryLoaded = true;
      }
      final ImageColorFilter? own = await s.image(imageId);
      if (_disposed) return;
      _known.putIfAbsent(imageId, () => own ?? _galleryDefault);
    } finally {
      _learning.remove(imageId);
    }
  }

  /// A live (unsaved) change from the sliders.
  void update(ImageColorFilter f) => _set(f);

  void reset() => _set(ImageColorFilter.none);

  /// Saves the current filter for the current image.
  Future<bool> saveImage() async {
    final String? id = _imageId;
    final ImageFilterStore? s = store;
    if (id == null || s == null) return false;
    _known[id] = _current;
    return s.saveImage(id, _current);
  }

  /// Saves the current filter as the gallery default.
  Future<bool> saveGallery() async {
    final String? g = galleryId;
    final ImageFilterStore? s = store;
    if (g == null || s == null) return false;
    _galleryDefault = _current;
    _galleryLoaded = true;
    // Images without a filter of their own now start from the new default.
    _known.clear();
    final String? shown = _imageId;
    if (shown != null) _known[shown] = _current;
    return s.saveGallery(g, _current);
  }

  void _set(ImageColorFilter f) {
    if (f == _current || _disposed) return;
    _current = f;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
