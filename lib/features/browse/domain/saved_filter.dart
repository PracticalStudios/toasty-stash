import 'filter_entity.dart';
import 'find_filter.dart';
import 'json_utils.dart';
import 'object_filter.dart';
import 'sort.dart';

/// A Stash saved filter (`SavedFilter`), parsed from `findSavedFilter(s)` and
/// written back through `saveFilter` (`SaveFilterInput`).
class SavedFilter {
  const SavedFilter({
    required this.id,
    required this.modeWire,
    required this.name,
    required this.findFilter,
    required this.objectFilter,
    this.hasFindFilter = true,
    this.hasObjectFilter = true,
    this.rawObjectFilter,
    this.uiOptions,
    this.extras = const {},
  });

  /// Parses one `SavedFilter` object. An unknown mode is kept as its raw
  /// string ([entity] is then null, [objectFilter] is null) and its object
  /// filter is kept untouched in [rawObjectFilter] so nothing is lost.
  factory SavedFilter.parse(Map<dynamic, dynamic> json) {
    final modeWire = json['mode']?.toString() ?? '';
    final entity = FilterEntity.fromMode(FilterMode.fromWire(modeWire));
    final of = json['object_filter'];
    final ff = json['find_filter'];
    final ui = json['ui_options'];
    return SavedFilter(
      id: json['id']?.toString(),
      modeWire: modeWire,
      name: json['name']?.toString() ?? '',
      findFilter: FindFilter.parse(ff is Map ? ff : null),
      hasFindFilter: ff is Map,
      objectFilter: entity == null
          ? null
          : ObjectFilter.parse(entity, of is Map ? of : null),
      rawObjectFilter: entity == null ? deepCopyJson(of) : null,
      hasObjectFilter: of is Map,
      uiOptions: ui is Map ? deepCopyMap(ui) : null,
      extras: extraKeys(json, const {
        'id',
        'mode',
        'name',
        'find_filter',
        'object_filter',
        'ui_options',
        'filter',
        '__typename',
      }),
    );
  }

  final String? id;

  /// Raw `mode` string (`SCENES`, `MOVIES`, ...).
  final String modeWire;
  final String name;
  final FindFilter findFilter;

  /// Null only when the mode is unknown.
  final ObjectFilter? objectFilter;

  /// The untouched `object_filter` of a filter with an unknown mode.
  final Object? rawObjectFilter;
  final bool hasFindFilter;
  final bool hasObjectFilter;

  /// `ui_options`, kept exactly as stored (display mode, zoom, ...).
  final Map<String, dynamic>? uiOptions;

  /// Other keys (e.g. future fields) carried through unchanged.
  final Map<String, dynamic> extras;

  FilterMode? get mode => FilterMode.fromWire(modeWire);

  /// The entity this filter lists, or null for an unknown mode.
  FilterEntity? get entity => FilterEntity.fromMode(mode);

  bool get isSupported => entity != null;

  /// The sort to use: the saved one, or the entity default.
  SortSpec effectiveSort({bool useRandomSeed = true}) =>
      findFilter.sortSpec(useRandomSeed: useRandomSeed) ??
      SortCatalog.defaults[entity] ??
      const SortSpec('created_at', SortDirection.desc);

  /// Saved JSON in the `findSavedFilter` shape (without `__typename`).
  Map<String, dynamic> toSavedJson() => {
    ...deepCopyMap(extras),
    if (id != null) 'id': id,
    'mode': modeWire,
    'name': name,
    if (hasFindFilter) 'find_filter': findFilter.toSavedJson(),
    if (hasObjectFilter) 'object_filter': _objectFilterJson(),
    if (uiOptions != null) 'ui_options': deepCopyMap(uiOptions!),
  };

  Object? _objectFilterJson() =>
      objectFilter?.toSavedJson() ?? deepCopyJson(rawObjectFilter);

  /// The `SaveFilterInput` for `saveFilter`. Pass [asNew] to drop the id and
  /// create a copy.
  Map<String, dynamic> toSaveFilterInput({bool asNew = false}) => {
    if (!asNew && id != null) 'id': id,
    'mode': modeWire,
    'name': name,
    'find_filter': findFilter.toSavedJson(),
    'object_filter': _objectFilterJson(),
    if (uiOptions != null) 'ui_options': deepCopyMap(uiOptions!),
  };

  /// The same filter under another [name] (rename: everything else,
  /// unknown keys included, is written back unchanged).
  SavedFilter withName(String name) => SavedFilter(
    id: id,
    modeWire: modeWire,
    name: name,
    findFilter: findFilter,
    objectFilter: objectFilter,
    hasFindFilter: hasFindFilter,
    hasObjectFilter: hasObjectFilter,
    rawObjectFilter: rawObjectFilter,
    uiOptions: uiOptions,
    extras: extras,
  );

  /// The `SetDefaultFilterInput` for `setDefaultFilter`.
  Map<String, dynamic> toSetDefaultFilterInput() => {
    'mode': modeWire,
    'find_filter': findFilter.toSavedJson(),
    'object_filter': _objectFilterJson(),
    if (uiOptions != null) 'ui_options': deepCopyMap(uiOptions!),
  };
}
