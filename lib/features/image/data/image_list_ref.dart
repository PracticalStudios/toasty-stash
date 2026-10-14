/// "Open image N of this list" for the image viewer (D27, fork
/// `ImageDetailsViewModel.init(filter, startPosition)`).
///
/// The player's list handoff (`play_list_handoff.dart`) registers a list
/// and a position under a short token that the detail location carries,
/// and checks the token against the scene id on lookup. The viewer uses the
/// same shape, a reference the route carries plus an id check on decode,
/// but the reference is the list's own description (image filter, sort
/// with its random seed, text search, page size) instead of an in-memory
/// token. So the list survives process death: a restored viewer reads the
/// same pages in the same order and lands on the same image.
///
/// Memory O(size of the filter JSON); encode/decode O(same).
library;

import 'dart:convert';
import 'dart:math' as math;

import '../../browse/domain/filter_entity.dart';
import '../../browse/domain/sort.dart';

/// Images per page the viewer and the gallery grid read (the page size of
/// the fixture's saved image filters and of the Stash web UI).
const int imageListPerPage = 40;

/// A list of images and the position of the opened image in it.
class ImageListRef {
  const ImageListRef({
    this.filter,
    this.ids,
    required this.sort,
    this.q,
    this.perPage = imageListPerPage,
    this.index = 0,
    this.imageId,
    this.galleryId,
  });

  /// The images of gallery [galleryId] in [sort] order (default: the
  /// gallery order, path ascending, which gallery chapters count in).
  factory ImageListRef.gallery(
    String galleryId, {
    SortSpec? sort,
    int index = 0,
    String? imageId,
    int perPage = imageListPerPage,
  }) => ImageListRef(
    filter: galleryImagesFilter(galleryId),
    sort: _resolved(sort ?? galleryImageSort),
    perPage: perPage,
    index: index,
    imageId: imageId,
    galleryId: galleryId,
  );

  /// Just one image (opened from a place that has no list).
  factory ImageListRef.single(String imageId) => ImageListRef(
    ids: <String>[imageId],
    sort: galleryImageSort,
    imageId: imageId,
  );

  /// Gallery order: Stash's default image sort, the order chapter image
  /// indexes count in.
  static const SortSpec galleryImageSort = SortSpec('path', SortDirection.asc);

  /// `ImageFilterType` input for the images of [galleryId].
  static Map<String, dynamic> galleryImagesFilter(String galleryId) =>
      <String, dynamic>{
        'galleries': <String, dynamic>{
          'value': <String>[galleryId],
          'modifier': 'INCLUDES',
        },
      };

  /// `ImageFilterType` input, or null for every image.
  final Map<String, dynamic>? filter;

  /// Limits the list to these ids (a single image).
  final List<String>? ids;

  /// Sort; a random sort always carries its seed so the order is stable.
  final SortSpec sort;
  final String? q;
  final int perPage;

  /// Position of the opened image (0-based).
  final int index;

  /// Id of the opened image when known; [decode] checks it.
  final String? imageId;

  /// The gallery these images belong to, when the list is a gallery's.
  final String? galleryId;

  bool get isSingle => ids != null;

  static SortSpec _resolved(SortSpec s) =>
      s.withResolvedRandom(math.Random().nextInt);

  /// The same list at another position.
  ImageListRef at(int index, {String? imageId}) => ImageListRef(
    filter: filter,
    ids: ids,
    sort: sort,
    q: q,
    perPage: perPage,
    index: index,
    imageId: imageId,
    galleryId: galleryId,
  );

  /// The same images in [next] order, from the first one (fork: a sort
  /// change restarts the viewer at position 0).
  ImageListRef withSort(SortSpec next) => ImageListRef(
    filter: filter,
    ids: ids,
    sort: _resolved(next),
    q: q,
    perPage: perPage,
    galleryId: galleryId,
  );

  /// The sortable fields of an image list.
  static const FilterEntity entity = FilterEntity.image;

  Map<String, Object?> toJson() => <String, Object?>{
    'filter': ?filter,
    'ids': ?ids,
    'sort': sort.sortKey,
    'direction': sort.direction.wire,
    'q': ?q,
    'perPage': perPage,
    'index': index,
    'imageId': ?imageId,
    'galleryId': ?galleryId,
  };

  String encode() => jsonEncode(toJson());

  /// Reads [raw] back. Null when it does not parse, or when [imageId] is
  /// given and the reference was made for another image (the handoff id
  /// check).
  static ImageListRef? decode(String? raw, {String? imageId}) {
    if (raw == null || raw.isEmpty) return null;
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (json is! Map) return null;
    final Object? sort = json['sort'];
    final Object? perPage = json['perPage'];
    final Object? index = json['index'];
    final Object? filter = json['filter'];
    final Object? ids = json['ids'];
    if (sort is! String || perPage is! int || perPage <= 0) return null;
    if (index is! int || index < 0) return null;
    if (filter != null && filter is! Map) return null;
    if (ids != null && ids is! List) return null;
    final String? id = json['imageId'] is String
        ? json['imageId'] as String
        : null;
    if (imageId != null && id != null && id != imageId) return null;
    return ImageListRef(
      filter: filter == null ? null : Map<String, dynamic>.from(filter as Map),
      ids: ids == null
          ? null
          : <String>[for (final Object? i in ids as List) '$i'],
      sort: SortSpec.parse(
        sort,
        SortDirection.fromWire(json['direction']) ?? SortDirection.asc,
      ),
      q: json['q'] is String ? json['q'] as String : null,
      perPage: perPage,
      index: index,
      imageId: id ?? imageId,
      galleryId: json['galleryId'] is String
          ? json['galleryId'] as String
          : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ImageListRef && other.encode() == encode();

  @override
  int get hashCode => encode().hashCode;
}
