/// D97.1 batch read: the first 8 images of many galleries in ONE request.
///
/// The server has no "first N images per gallery" filter, so the request
/// carries one aliased `findImages` per gallery (same shape as the single
/// `GalleryCoverImages` read: id, thumbnail, dimensions only), which the
/// server answers together. One gallery sends the existing single read.
/// The rule itself (the earliest portrait image wins) lives in
/// [firstPortraitThumbnail], used by both reads.
///
/// Cost: one HTTP request per [galleryCoverBatchSize] galleries; the
/// answer is at most 8 small image records per gallery (about 250 bytes
/// each, so about 32 KB for a full batch).
library;

import 'package:gql/ast.dart' show DocumentNode;
import 'package:gql/language.dart' show parseString;

import '../../../app/session/server_session.dart';
import '../../../core/result.dart';
import '../../../data/graphql/__generated/operations/entities/galleries.graphql.dart';
import '../../../data/media/media_url.dart';
import '../../../data/repos/entities/entity_repository.dart';
import 'gallery_cover_choice.dart';

/// Galleries per request.
const int galleryCoverBatchSize = 16;

/// The earliest portrait image's thumbnail among [images] (D97.1, Stash's
/// order), or null. [images] are the raw `images` maps of a `findImages`
/// answer; an image counts as portrait when any of its files is taller
/// than wide.
String? firstPortraitThumbnail(Object? images, MediaUrlResolver media) {
  if (images is! List) return null;
  for (final Object? image in images) {
    if (image is! Map) continue;
    final Object? files = image['visual_files'];
    if (files is! List) continue;
    bool portrait = false;
    for (final Object? f in files) {
      if (f is! Map) continue;
      final Object? w = f['width'];
      final Object? h = f['height'];
      if (w is int && h is int && h > w) portrait = true;
    }
    if (!portrait) continue;
    final Object? paths = image['paths'];
    final Object? thumb = paths is Map ? paths['thumbnail'] : null;
    return thumb is String ? media.resolve(thumb) : null;
  }
  return null;
}

/// Source of the batch document for [n] galleries (aliases `g0`..).
String galleryCoverBatchSource(int n) {
  final StringBuffer b = StringBuffer('query GalleryCoverImagesBatch(');
  b.writeAll(<String>[for (int i = 0; i < n; i++) '\$g$i: ID!'], ', ');
  b.write(') {');
  for (int i = 0; i < n; i++) {
    b.write(
      ' g$i: findImages('
      'filter: {per_page: 8, sort: "path", direction: ASC}, '
      'image_filter: {galleries: {value: [\$g$i], modifier: INCLUDES}}) '
      '{ images { id paths { thumbnail } visual_files { __typename '
      '... on ImageFile { width height } '
      '... on VideoFile { width height } } } }',
    );
  }
  b.write(' }');
  return b.toString();
}

/// Reads the picks of [picks] (distinct galleries, at most
/// [galleryCoverBatchSize]) and answers gallery id -> the portrait
/// thumbnail URL, or null for "none portrait". Null overall: the read
/// failed. A gallery the answer lacks is left out of the map.
Future<Map<String, String?>?> loadGalleryCoverBatch(
  ServerSession session,
  List<GalleryCoverPick> picks,
) async {
  if (picks.isEmpty) return <String, String?>{};
  final MediaUrlResolver media = MediaUrlResolver(session.server.address);
  if (picks.length == 1) {
    final GalleryCoverPick p = picks.single;
    final Result<Map<String, dynamic>> r = await session.run(
      () => runRawOperation<Map<String, dynamic>>(
        client: session.client,
        log: session.log,
        document: documentNodeQueryGalleryCoverImages,
        operationName: 'GalleryCoverImages',
        variables: <String, dynamic>{'gallery_id': p.galleryId},
        map: (Map<String, dynamic> d) => d,
      ),
    );
    final Object? one = r.valueOrNull?['findImages'];
    if (one is! Map) return null;
    return <String, String?>{
      p.galleryId: firstPortraitThumbnail(one['images'], media),
    };
  }
  final DocumentNode document = parseString(
    galleryCoverBatchSource(picks.length),
  );
  final Result<Map<String, dynamic>> r = await session.run(
    () => runRawOperation<Map<String, dynamic>>(
      client: session.client,
      log: session.log,
      document: document,
      operationName: 'GalleryCoverImagesBatch',
      variables: <String, dynamic>{
        for (int i = 0; i < picks.length; i++) 'g$i': picks[i].galleryId,
      },
      map: (Map<String, dynamic> d) => d,
    ),
  );
  final Map<String, dynamic>? data = r.valueOrNull;
  if (data == null) return null;
  final Map<String, String?> out = <String, String?>{};
  for (int i = 0; i < picks.length; i++) {
    final Object? one = data['g$i'];
    if (one is Map) {
      out[picks[i].galleryId] = firstPortraitThumbnail(one['images'], media);
    }
  }
  return out;
}
