/// What the image viewer opens (D99): a list at a position, in single mode
/// (one photo) or grid mode (the gallery's photos in pages, the Feed's old
/// theater), plus the grid bar's title. The route carries it encoded, so a
/// viewer restored after process death comes back in the same mode on the
/// same list.
///
/// Older saved routes carried a bare [ImageListRef]; [decode] still reads
/// them (single mode). Memory O(the list reference).
library;

import 'dart:convert';

import 'image_list_ref.dart';

class ViewerOpen {
  const ViewerOpen(this.list, {this.grid = false, this.title});

  final ImageListRef list;

  /// Opens in grid mode (D99; a Feed gallery post with "Grid").
  final bool grid;

  /// Title of the grid's bar (the gallery's); null: read from the photos.
  final String? title;

  String encode() => jsonEncode(<String, Object?>{
    'list': list.toJson(),
    if (grid) 'grid': true,
    'title': ?title,
  });

  /// Reads [raw] back: the D99 form, or a bare [ImageListRef] (single
  /// mode). Null when neither parses.
  static ViewerOpen? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (json is Map && json['list'] is Map) {
      final ImageListRef? list = ImageListRef.decode(jsonEncode(json['list']));
      if (list == null) return null;
      return ViewerOpen(
        list,
        grid: json['grid'] == true,
        title: json['title'] is String ? json['title'] as String : null,
      );
    }
    final ImageListRef? list = ImageListRef.decode(raw);
    return list == null ? null : ViewerOpen(list);
  }
}
