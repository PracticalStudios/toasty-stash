import 'package:freezed_annotation/freezed_annotation.dart';

part 'saved_filter_record.freezed.dart';

/// Saved `find_filter` part of a saved filter.
@freezed
abstract class SavedFindFilterRecord with _$SavedFindFilterRecord {
  const factory SavedFindFilterRecord({
    String? q,
    int? page,
    int? perPage,
    String? sort,

    /// `ASC` / `DESC`.
    String? direction,
  }) = _SavedFindFilterRecord;
}

/// A server saved filter (`SavedFilter`) as stored. The Browse domain parses
/// [toSavedJson] into its own filter model; writes go back through
/// `saveFilter` with a `SaveFilterInput` map.
@freezed
abstract class SavedFilterRecord with _$SavedFilterRecord {
  const SavedFilterRecord._();
  const factory SavedFilterRecord({
    required String id,

    /// Raw `FilterMode` (`SCENES`, `GROUPS`, `MOVIES`, ...).
    required String mode,
    required String name,
    SavedFindFilterRecord? findFilter,

    /// `*FilterType` JSON exactly as stored.
    Map<String, dynamic>? objectFilter,
    Map<String, dynamic>? uiOptions,
  }) = _SavedFilterRecord;

  /// The `findSavedFilter` JSON shape (snake_case, no `__typename`).
  Map<String, dynamic> toSavedJson() => <String, dynamic>{
        'id': id,
        'mode': mode,
        'name': name,
        if (findFilter != null)
          'find_filter': <String, dynamic>{
            if (findFilter!.q != null) 'q': findFilter!.q,
            if (findFilter!.page != null) 'page': findFilter!.page,
            if (findFilter!.perPage != null) 'per_page': findFilter!.perPage,
            if (findFilter!.sort != null) 'sort': findFilter!.sort,
            if (findFilter!.direction != null)
              'direction': findFilter!.direction,
          },
        if (objectFilter != null) 'object_filter': objectFilter,
        if (uiOptions != null) 'ui_options': uiOptions,
      };
}
