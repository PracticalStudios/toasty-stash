import 'package:flutter/foundation.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/sort.dart';
import '../model/browse_kind.dart';
import '../ui/browse_strings.dart';
import 'hub_modules.dart';

/// One sort a module can be ordered by (D83.14): a server sort key and a
/// direction.
@immutable
class HubSortChoice {
  const HubSortChoice(this.key, this.direction);
  final String key;
  final SortDirection direction;
}

/// User text of the hub modules (D72.3).
abstract final class HubStrings {
  /// The module's name in the library and the editor.
  static String name(AppLocalizations l, HubModuleKind k) => switch (k) {
    HubModuleKind.saved => l.browseHubModuleSaved,
    HubModuleKind.recent => l.browseHubModuleRecent,
    HubModuleKind.continueWatching => l.browseHubModuleContinue,
    HubModuleKind.random => l.browseHubModuleRandom,
    HubModuleKind.top => l.browseHubModuleTop,
    HubModuleKind.performer => l.browseHubModulePerformer,
    HubModuleKind.shelf => l.browseHubModuleShelf,
    HubModuleKind.onThisDay => l.browseHubModuleOnThisDay,
    HubModuleKind.unrated => l.browseHubModuleUnrated,
    HubModuleKind.stats => l.browseHubModuleStats,
    HubModuleKind.galleries => l.browseHubModuleGalleries,
    HubModuleKind.markers => l.browseHubModuleMarkers,
    HubModuleKind.savedFilter => l.browseHubModuleSavedFilter,
  };

  /// One line on what the module shows (the decision page's lines).
  static String line(AppLocalizations l, HubModuleKind k) => switch (k) {
    HubModuleKind.saved => l.browseHubLineSavedFilters,
    HubModuleKind.recent => l.browseHubLineRecent,
    HubModuleKind.continueWatching => l.browseHubLineContinue,
    HubModuleKind.random => l.browseHubLineRandom,
    HubModuleKind.top => l.browseHubLineTop,
    HubModuleKind.performer => l.browseHubLinePerformer,
    HubModuleKind.shelf => l.browseHubLineShelf,
    HubModuleKind.onThisDay => l.browseHubLineOnThisDay,
    HubModuleKind.unrated => l.browseHubLineUnrated,
    HubModuleKind.stats => l.browseHubLineStats,
    HubModuleKind.galleries => l.browseHubLineGalleries,
    HubModuleKind.markers => l.browseHubLineMarkers,
    HubModuleKind.savedFilter => l.browseHubLineSavedFilter,
  };

  /// The module's heading on the hub: a pick module names its pick.
  static String title(AppLocalizations l, HubModule m) {
    final String? who = m.targetName;
    if (who != null && who.isNotEmpty) {
      if (m.kind == HubModuleKind.performer) {
        return l.browseHubPerformerTitle(who);
      }
      if (m.kind == HubModuleKind.shelf) return l.browseHubShelfTitle(who);
      if (m.kind == HubModuleKind.savedFilter) return who;
    }
    return name(l, m.kind);
  }

  /// The editor row's second line: a pick module's kind of pick.
  static String? pickLine(AppLocalizations l, HubModule m) =>
      switch (m.target) {
        BrowseKind.tag => l.browseKindTags,
        BrowseKind.studio => l.browseKindStudios,
        BrowseKind.performer => l.browseKindPerformers,
        _ => null,
      };

  /// The quiet one-line empty state.
  static String empty(AppLocalizations l, HubModuleKind k) => switch (k) {
    HubModuleKind.saved => l.browseHubEmptySaved,
    HubModuleKind.recent || HubModuleKind.random => l.browseHubEmptyScenes,
    HubModuleKind.continueWatching => l.browseHubEmptyContinue,
    HubModuleKind.top => l.browseHubEmptyTop,
    HubModuleKind.onThisDay => l.browseHubEmptyOnThisDay,
    HubModuleKind.unrated => l.browseHubEmptyUnrated,
    HubModuleKind.galleries => l.browseHubEmptyGalleries,
    HubModuleKind.markers => l.browseHubEmptyMarkers,
    HubModuleKind.savedFilter => l.browseHubEmptySavedFilter,
    HubModuleKind.performer ||
    HubModuleKind.shelf ||
    HubModuleKind.stats => l.browseHubEmptyPick,
  };

  /// The sorts a module offers (D83.14, "where it makes sense"); the first
  /// is its default. Empty for a module with no sort control.
  static List<HubSortChoice> sortChoices(HubModuleKind k) => switch (k) {
    HubModuleKind.recent || HubModuleKind.unrated => const <HubSortChoice>[
      HubSortChoice('created_at', SortDirection.desc),
      HubSortChoice('created_at', SortDirection.asc),
      HubSortChoice('rating', SortDirection.desc),
      HubSortChoice('title', SortDirection.asc),
    ],
    HubModuleKind.top => const <HubSortChoice>[
      HubSortChoice('rating', SortDirection.desc),
      HubSortChoice('created_at', SortDirection.desc),
      HubSortChoice('title', SortDirection.asc),
    ],
    HubModuleKind.performer => const <HubSortChoice>[
      HubSortChoice('date', SortDirection.desc),
      HubSortChoice('rating', SortDirection.desc),
      HubSortChoice('title', SortDirection.asc),
    ],
    HubModuleKind.shelf => const <HubSortChoice>[
      HubSortChoice('created_at', SortDirection.desc),
      HubSortChoice('rating', SortDirection.desc),
      HubSortChoice('title', SortDirection.asc),
    ],
    HubModuleKind.markers => const <HubSortChoice>[
      HubSortChoice('created_at', SortDirection.desc),
      HubSortChoice('created_at', SortDirection.asc),
      HubSortChoice('title', SortDirection.asc),
    ],
    _ => const <HubSortChoice>[],
  };

  /// The module's default sort: its first choice, or the base query's own
  /// sort for a module without a sort control.
  static SortSpec defaultSort(HubModuleKind k) {
    final List<HubSortChoice> choices = sortChoices(k);
    if (choices.isEmpty) {
      return const SortSpec('created_at', SortDirection.desc);
    }
    return SortSpec(choices.first.key, choices.first.direction);
  }

  /// The module's current sort (its override, or the default).
  static SortSpec sortOf(HubModule m) => SortSpec(
    m.sort ?? defaultSort(m.kind).key,
    m.sortDir ?? defaultSort(m.kind).direction,
  );

  /// The sort option's label, from the sort catalog ([BrowseStrings]).
  static String sortOptionLabel(
    AppLocalizations l,
    HubModuleKind kind,
    String key,
  ) => BrowseStrings.sortLabel(l, browseKindOf(kind), key);

  /// The Browse kind a shelf lists, for sort labels (scenes for every
  /// module but Recently played galleries; markers for Markers).
  static BrowseKind browseKindOf(HubModuleKind kind) => switch (kind) {
    HubModuleKind.galleries => BrowseKind.gallery,
    HubModuleKind.markers => BrowseKind.marker,
    _ => BrowseKind.scene,
  };

  /// The sort option's value line ("Highest first", "A to Z", ...).
  static String sortDirectionLabel(
    AppLocalizations l,
    String key,
    SortDirection d,
  ) {
    final bool time =
        key == 'created_at' ||
        key == 'updated_at' ||
        key == 'date' ||
        key == 'last_played_at';
    final bool text = key == 'title' || key == 'name';
    if (time) {
      return d == SortDirection.desc
          ? l.browseHubSortNewestFirst
          : l.browseHubSortOldestFirst;
    }
    if (text) {
      return d == SortDirection.desc
          ? l.browseHubSortZToA
          : l.browseHubSortAToZ;
    }
    return d == SortDirection.desc
        ? l.browseHubSortHighestFirst
        : l.browseHubSortLowestFirst;
  }

  /// A stat's full name (the settings list, D83.14).
  static String statLabel(AppLocalizations l, HubStatKind k) => switch (k) {
    HubStatKind.runtime => l.browseHubStatRuntime,
    HubStatKind.storage => l.browseHubStatStorage,
    HubStatKind.week => l.browseHubStatWeekLong,
    HubStatKind.organized => l.browseHubStatOrganizedLong,
    HubStatKind.scenes => l.browseHubStatScenes,
    HubStatKind.favorites => l.browseHubStatFavorites,
    HubStatKind.galleries => l.browseHubStatGalleries,
    HubStatKind.images => l.browseHubStatImages,
    HubStatKind.performers => l.browseHubStatPerformers,
    HubStatKind.unrated => l.browseHubStatUnrated,
  };

  /// A stat's short cell label (today's wording for the four originals).
  static String statCellLabel(AppLocalizations l, HubStatKind k) => switch (k) {
    HubStatKind.week => l.browseHubStatWeek,
    HubStatKind.organized => l.browseHubStatOrganized,
    _ => statLabel(l, k),
  };

  /// The time-range segment's label.
  static String rangeLabel(AppLocalizations l, HubTimeRange r) => switch (r) {
    HubTimeRange.days30 => l.browseHubRangeDays30,
    HubTimeRange.year => l.browseHubRangeYear,
    HubTimeRange.all => l.browseHubRangeAll,
  };
}
