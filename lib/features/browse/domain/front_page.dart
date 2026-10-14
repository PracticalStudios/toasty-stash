import 'filter_entity.dart';
import 'json_utils.dart';
import 'sort.dart';

/// One row of the home page from `configuration.ui.frontPageContent`.
/// Port of the parsing half of Kotlin `FrontPageParser` (the fetching half
/// belongs to the data layer).
sealed class FrontPageRow {
  const FrontPageRow(this.raw);

  /// The row's JSON as stored in the UI configuration.
  final Map<String, dynamic> raw;
}

/// A built-in row such as "Recently Added Scenes".
final class CustomFilterRow extends FrontPageRow {
  const CustomFilterRow({
    required Map<String, dynamic> raw,
    required this.messageId,
    required this.objectsLabel,
    required this.entity,
    required this.sort,
  }) : super(raw);

  /// `recently_added_objects`, `recently_released_objects`, or another id.
  final String messageId;

  /// `message.values.objects`, e.g. "Scenes".
  final String objectsLabel;
  final FilterEntity entity;

  /// Sort from `sortBy` / `direction`; see [FrontPageParser].
  final SortSpec sort;

  bool get isRecentlyAdded => messageId == 'recently_added_objects';
  bool get isRecentlyReleased => messageId == 'recently_released_objects';
}

/// A row showing a saved filter by id.
final class SavedFilterRow extends FrontPageRow {
  const SavedFilterRow({
    required Map<String, dynamic> raw,
    required this.savedFilterId,
  }) : super(raw);

  final String savedFilterId;
}

/// A row type or mode this client does not know. Kept, not dropped.
final class UnsupportedFrontPageRow extends FrontPageRow {
  const UnsupportedFrontPageRow(super.raw, this.reason);

  final String reason;
}

/// A known row type whose content could not be read.
final class InvalidFrontPageRow extends FrontPageRow {
  const InvalidFrontPageRow(super.raw, this.reason);

  final String reason;
}

abstract final class FrontPageParser {
  /// Reads `frontPageContent` (any letter case) from the `configuration.ui`
  /// map and parses it. Returns an empty list when it is absent.
  static List<FrontPageRow> parseUiConfiguration(Map<dynamic, dynamic>? ui) {
    final content = getCaseInsensitive(ui, 'frontPageContent');
    if (content is! List) return const [];
    return parse(content);
  }

  /// Parses each entry by its `__typename` (compared ignoring case):
  /// `CustomFilter`, `SavedFilter`, anything else is unsupported.
  static List<FrontPageRow> parse(List<dynamic> content) => [
    for (final entry in content) _parseOne(entry),
  ];

  static FrontPageRow _parseOne(Object? entry) {
    if (entry is! Map) {
      return UnsupportedFrontPageRow(const {}, 'Row is not an object');
    }
    final raw = deepCopyMap(entry);
    final type = raw['__typename']?.toString().toLowerCase();
    switch (type) {
      case 'customfilter':
        return _custom(raw);
      case 'savedfilter':
        final id = getCaseInsensitive(raw, 'savedFilterId');
        if (id == null) return InvalidFrontPageRow(raw, 'No savedFilterId');
        return SavedFilterRow(raw: raw, savedFilterId: id.toString());
      default:
        return UnsupportedFrontPageRow(raw, 'Unknown row type $type');
    }
  }

  static FrontPageRow _custom(Map<String, dynamic> raw) {
    final msg = raw['message'];
    if (msg is! Map) return InvalidFrontPageRow(raw, 'No message');
    final values = msg['values'];
    final objects = values is Map ? values['objects'] : null;
    if (objects is! String) {
      return InvalidFrontPageRow(raw, 'No message.values.objects');
    }
    final messageId = msg['id']?.toString() ?? '';
    final entity = FilterEntity.fromMode(
      FilterMode.fromWire(raw['mode']?.toString()),
    );
    if (entity == null) {
      return UnsupportedFrontPageRow(raw, 'Unknown mode ${raw['mode']}');
    }
    // sortBy, falling back to a reasonable default per message id; with no
    // sort at all the entity default applies.
    final sortBy =
        (getCaseInsensitive(raw, 'sortBy') as String?) ??
        switch (messageId) {
          'recently_added_objects' => 'created_at',
          'recently_released_objects' => 'date',
          _ => null,
        };
    final direction = SortDirection.fromWire(raw['direction']);
    final sort = sortBy == null
        ? SortCatalog.defaults[entity]!
        : SortSpec.parse(sortBy, direction);
    return CustomFilterRow(
      raw: raw,
      messageId: messageId,
      objectsLabel: objects,
      entity: entity,
      sort: sort,
    );
  }
}
