import '../../../l10n/app_localizations.dart';
import '../../browse/domain/front_page.dart';
import '../../browse/domain/saved_filter.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_strings.dart';
import '../domain/home_rows.dart';

abstract final class HomeStrings {
  /// A row's title: the built-in rows in sentence case ("Recently added
  /// scenes", D57.16; display only, nothing is written back), the saved
  /// filter's name otherwise.
  static String rowTitle(AppLocalizations l, HomeRowSpec row) =>
      _title(l, row.message, row.kind, row.name);

  static String _title(
    AppLocalizations l,
    HomeRowMessage message,
    BrowseKind kind,
    String? name,
  ) => switch (message) {
    HomeRowMessage.recentlyAdded => l.homeRowRecentlyAdded(
      BrowseStrings.kindPlural(l, kind).toLowerCase(),
    ),
    HomeRowMessage.recentlyReleased => l.homeRowRecentlyReleased(
      BrowseStrings.kindPlural(l, kind).toLowerCase(),
    ),
    HomeRowMessage.other => name ?? BrowseStrings.kindPlural(l, kind),
  };

  /// A built-in row offered by the editor.
  static String premadeTitle(AppLocalizations l, PremadeRow row) =>
      _title(l, row.message, row.kind, null);

  /// A saved filter as the editor lists it ("Scenes: Favorites", the web
  /// UI's `filterTitle`).
  static String savedFilterTitle(AppLocalizations l, SavedFilter f) {
    final BrowseKind? kind = BrowseKind.fromModeWire(f.modeWire);
    return kind == null
        ? f.name
        : l.homeEditorSavedFilterRow(BrowseStrings.kindPlural(l, kind), f.name);
  }

  /// A stored row as the editor lists it.
  static String contentTitle(
    AppLocalizations l,
    Map<String, dynamic> raw,
    List<SavedFilter> savedFilters,
  ) {
    final FrontPageRow row = FrontPageParser.parse(<Object?>[raw]).first;
    switch (row) {
      case CustomFilterRow(:final String messageId):
        final BrowseKind? kind = BrowseKind.fromEntity(row.entity);
        if (kind == null) return l.homeEditorUnsupported;
        return _title(
          l,
          homeRowMessageOf(messageId),
          kind,
          raw['title'] is String ? raw['title'] as String : row.objectsLabel,
        );
      case SavedFilterRow(:final String savedFilterId):
        for (final SavedFilter f in savedFilters) {
          if (f.id == savedFilterId) return savedFilterTitle(l, f);
        }
        return l.homeEditorUnsupported;
      case UnsupportedFrontPageRow() || InvalidFrontPageRow():
        return l.homeEditorUnsupported;
    }
  }
}
