import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../../data/repos/folder_repository.dart' show folderBaseName;
import '../domain/criterion.dart';
import '../domain/criterion_modifier.dart';
import '../domain/criterion_registry.dart';
import '../domain/sort.dart';
import '../folders/folder_filter.dart';
import '../model/browse_item.dart';
import '../model/browse_kind.dart';
import '../state/criteria_catalog.dart';

/// Every Browse label comes from the ARB file (ACCESSIBILITY-LOCALIZATION
/// §2); these helpers pick the right key for a kind, sort key, criterion,
/// modifier or value.
abstract final class BrowseStrings {
  /// Number formats by pattern and locale, made once (O-F17: these run
  /// while cards build during a scroll; a `NumberFormat` costs far more
  /// to make than to use). Bounded: a few patterns × the app's locales.
  static final Map<String, NumberFormat> _numbers = <String, NumberFormat>{};
  static final Map<String, DateFormat> _days = <String, DateFormat>{};

  static NumberFormat _number(String pattern, String locale) =>
      _numbers.putIfAbsent(
        '$pattern|$locale',
        () => pattern.isEmpty
            ? NumberFormat.decimalPattern(locale)
            : NumberFormat(pattern, locale),
      );

  static String kindPlural(AppLocalizations l, BrowseKind k) => switch (k) {
    BrowseKind.scene => l.browseKindScenes,
    BrowseKind.gallery => l.browseKindGalleries,
    BrowseKind.image => l.browseKindImages,
    BrowseKind.performer => l.browseKindPerformers,
    BrowseKind.studio => l.browseKindStudios,
    BrowseKind.tag => l.browseKindTags,
    BrowseKind.group => l.browseKindGroups,
    BrowseKind.marker => l.browseKindMarkers,
  };

  static String kindOne(AppLocalizations l, BrowseKind k) => switch (k) {
    BrowseKind.scene => l.browseKindScene,
    BrowseKind.gallery => l.browseKindGallery,
    BrowseKind.image => l.browseKindImage,
    BrowseKind.performer => l.browseKindPerformer,
    BrowseKind.studio => l.browseKindStudio,
    BrowseKind.tag => l.browseKindTag,
    BrowseKind.group => l.browseKindGroup,
    BrowseKind.marker => l.browseKindMarker,
  };

  /// Sort key label. Keys outside the catalog (a saved filter from a newer
  /// server) show the raw key.
  static String sortLabel(AppLocalizations l, BrowseKind kind, String key) {
    final String k = key.startsWith('random') ? 'random' : key;
    if (k == 'file_count' && kind == BrowseKind.gallery) {
      return l.browseSortZipFileCount;
    }
    return switch (k) {
      'organized' => l.browseSortOrganized,
      'date' => l.browseSortDate,
      'file_count' => l.browseSortFileCount,
      'filesize' => l.browseSortFileSize,
      'duration' => l.browseSortDuration,
      'framerate' => l.browseSortFrameRate,
      'bitrate' => l.browseSortBitRate,
      'last_played_at' => l.browseSortLastPlayedAt,
      'resume_time' => l.browseSortResumeTime,
      'play_duration' => l.browseSortPlayDuration,
      'play_count' => l.browseSortPlayCount,
      'interactive' => l.browseSortInteractive,
      'interactive_speed' => l.browseSortInteractiveSpeed,
      'perceptual_similarity' => l.browseSortPerceptualSimilarity,
      'performer_age' => l.browseSortPerformerAge,
      'studio' => l.browseSortStudio,
      'title' => l.browseSortTitle,
      'path' => l.browseSortPath,
      'rating' => l.browseSortRating,
      'file_mod_time' => l.browseSortFileModTime,
      'tag_count' => l.browseSortTagCount,
      'performer_count' => l.browseSortPerformerCount,
      'random' => l.browseSortRandom,
      'o_counter' => l.browseSortOCounter,
      'last_o_at' => l.browseSortLastOAt,
      'group_scene_number' => l.browseSortSceneNumber,
      'code' => l.browseSortStudioCode,
      'resolution' => l.browseSortResolution,
      'created_at' => l.browseSortCreatedAt,
      'updated_at' => l.browseSortUpdatedAt,
      'name' => l.browseSortName,
      'height' => l.browseSortHeight,
      'birthdate' => l.browseSortBirthdate,
      'penis_length' => l.browseSortPenisLength,
      'career_start' => l.browseSortCareerStart,
      'career_end' => l.browseSortCareerEnd,
      'weight' => l.browseSortWeight,
      'measurements' => l.browseSortMeasurements,
      'scenes_duration' => l.browseSortScenesDuration,
      'scenes_count' => l.browseSortScenesCount,
      'images_count' => l.browseSortImagesCount,
      'galleries_count' => l.browseSortGalleriesCount,
      'latest_scene' => l.browseSortLatestScene,
      'child_count' => l.browseSortChildCount,
      'performers_count' => l.browseSortPerformersCount,
      'groups_count' => l.browseSortGroupsCount,
      'scene_markers_count' => l.browseSortMarkersCount,
      'studios_count' => l.browseSortStudiosCount,
      'sub_group_order' => l.browseSortSubGroupOrder,
      'seconds' => l.browseSortSeconds,
      'scene_id' => l.browseSortSceneId,
      'scenes_updated_at' => l.browseSortScenesUpdatedAt,
      _ => key,
    };
  }

  static String direction(AppLocalizations l, SortDirection d) =>
      d == SortDirection.asc ? l.browseDirectionAsc : l.browseDirectionDesc;

  /// Criterion field label; a field outside the curated set shows its
  /// schema name with underscores as spaces.
  static String criterionLabel(
    AppLocalizations l,
    BrowseKind kind,
    String id,
  ) => switch (id) {
    'title' => l.browseCritTitle,
    'name' => l.browseCritName,
    'rating100' => l.browseCritRating,
    'organized' => l.browseCritOrganized,
    'has_markers' => l.browseCritHasMarkers,
    'resolution' => l.browseCritResolution,
    'average_resolution' => l.browseCritAverageResolution,
    'duration' => l.browseCritDuration,
    'tags' => l.browseCritTags,
    'scene_tags' => l.browseCritSceneTags,
    'performers' => l.browseCritPerformers,
    'studios' => l.browseCritStudios,
    'groups' => l.browseCritGroups,
    'galleries' => l.browseCritGalleries,
    'scenes' => l.browseCritScenes,
    'date' => l.browseCritDate,
    'created_at' => l.browseCritCreated,
    'play_count' => l.browseCritPlayCount,
    'o_counter' => l.browseCritOCounter,
    'interactive' => l.browseCritInteractive,
    'performer_favorite' => l.browseCritPerformerFavorite,
    'orientation' => l.browseCritOrientation,
    'has_chapters' => l.browseCritHasChapters,
    'image_count' => l.browseCritImageCount,
    'favorite' || 'filter_favorites' => l.browseCritFavorite,
    'gender' => l.browseCritGender,
    'scene_count' => l.browseCritSceneCount,
    'age' => l.browseCritAge,
    'country' => l.browseCritCountry,
    'parents' => l.browseCritParents,
    'children' => l.browseCritChildren,
    'child_count' => l.browseCritChildCount,
    'resume_time' => l.browseCritResumeTime,
    _ => id.replaceAll('_', ' '),
  };

  static String group(AppLocalizations l, CriterionGroup g) => switch (g) {
    CriterionGroup.common => l.browseGroupCommon,
    CriterionGroup.peopleAndTags => l.browseGroupPeople,
    CriterionGroup.mediaAndQuality => l.browseGroupMedia,
    CriterionGroup.fileAndPath => l.browseGroupFile,
    CriterionGroup.datesAndCounts => l.browseGroupDates,
    CriterionGroup.duplicatesAndTools => l.browseGroupTools,
  };

  static String modifier(AppLocalizations l, CriterionModifier m) =>
      switch (m) {
        CriterionModifier.equals => l.browseModEquals,
        CriterionModifier.notEquals => l.browseModNotEquals,
        CriterionModifier.greaterThan => l.browseModGreater,
        CriterionModifier.lessThan => l.browseModLess,
        CriterionModifier.isNull => l.browseModIsNull,
        CriterionModifier.notNull => l.browseModNotNull,
        CriterionModifier.includesAll => l.browseModIncludesAll,
        CriterionModifier.includes => l.browseModIncludes,
        CriterionModifier.excludes => l.browseModExcludes,
        CriterionModifier.matchesRegex => l.browseModRegex,
        CriterionModifier.notMatchesRegex => l.browseModNotRegex,
        CriterionModifier.between => l.browseModBetween,
        CriterionModifier.notBetween => l.browseModNotBetween,
      };

  static String quickChip(AppLocalizations l, QuickChipId id) => switch (id) {
    QuickChipId.unorganized => l.browseQuickUnorganized,
    QuickChipId.hasMarkers => l.browseQuickHasMarkers,
    QuickChipId.uhd => l.browseQuickUhd,
    QuickChipId.resumable => l.browseQuickResumable,
    QuickChipId.unplayed => l.browseQuickUnplayed,
    QuickChipId.oCount => l.browseQuickOCount,
    QuickChipId.favorites => l.browseQuickFavorites,
    QuickChipId.hasScenes => l.browseQuickHasScenes,
    QuickChipId.hasChapters => l.browseQuickHasChapters,
  };

  static String gender(AppLocalizations l, String wire) => switch (wire) {
    'MALE' => l.browseGenderMale,
    'FEMALE' => l.browseGenderFemale,
    'TRANSGENDER_MALE' => l.browseGenderTransMale,
    'TRANSGENDER_FEMALE' => l.browseGenderTransFemale,
    'INTERSEX' => l.browseGenderIntersex,
    'NON_BINARY' => l.browseGenderNonBinary,
    _ => wire,
  };

  static String orientation(AppLocalizations l, String wire) => switch (wire) {
    'LANDSCAPE' => l.browseOrientLandscape,
    'PORTRAIT' => l.browseOrientPortrait,
    'SQUARE' => l.browseOrientSquare,
    _ => wire,
  };

  /// Rating value as shown on the banner: stars out of five, one decimal
  /// when needed ("4", "4.5").
  static String stars(AppLocalizations l, int rating100) {
    final double v = rating100 / 20;
    // Two places for quarter-star ratings (3.75); halves stay "4.5".
    return _number('0.##', l.localeName).format(v);
  }

  static String ratingBanner(AppLocalizations l, int rating100) =>
      l.browseRatingBanner(stars(l, rating100));

  /// `h:mm:ss` or `m:ss`.
  static String duration(double seconds) {
    final int total = seconds.round();
    final int h = total ~/ 3600;
    final int m = (total % 3600) ~/ 60;
    final int s = total % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
  }

  /// Size with a binary unit ("1.2 GB").
  static String bytes(AppLocalizations l, double bytes) {
    const List<String> units = <String>['B', 'KB', 'MB', 'GB', 'TB'];
    double v = bytes;
    int u = 0;
    while (v >= 1024 && u < units.length - 1) {
      v /= 1024;
      u++;
    }
    return '${_number('0.#', l.localeName).format(v)} ${units[u]}';
  }

  static String number(AppLocalizations l, num n) =>
      _number('', l.localeName).format(n);

  /// Resolution label from the file's shorter side (prototype `resLabel`).
  static String? resolution(int? shortSide) {
    final int? n = shortSide;
    if (n == null || n <= 0) return null;
    if (n >= 6144) return 'HUGE';
    if (n >= 3840) return '8K';
    if (n >= 3584) return '7K';
    if (n >= 3000) return '6K';
    if (n >= 2560) return '5K';
    if (n >= 1920) return '4K';
    if (n >= 1440) return '1440p';
    if (n >= 1080) return '1080p';
    if (n >= 720) return '720p';
    if (n >= 540) return '540p';
    if (n >= 480) return '480p';
    if (n >= 360) return '360p';
    if (n >= 240) return '240p';
    return '144p';
  }

  /// Card subtitle per kind (prototype `subOf`).
  static String? subtitle(AppLocalizations l, BrowseItem i) => switch (i.kind) {
    BrowseKind.scene => i.studioName ?? i.date,
    BrowseKind.image => i.date,
    BrowseKind.gallery => l.browseImagesCount(i.imageCount),
    BrowseKind.performer => <String>[
      if (i.subtitle != null && i.subtitle!.isNotEmpty) i.subtitle!,
      l.browseScenesCount(i.sceneCount),
    ].join(' · '),
    BrowseKind.studio ||
    BrowseKind.tag ||
    BrowseKind.group => l.browseScenesCount(i.sceneCount),
    BrowseKind.marker =>
      i.startSeconds == null
          ? i.subtitle
          : l.browseMarkerSub(i.subtitle ?? '', duration(i.startSeconds!)),
  };

  /// Day of a timestamp as a card line shows it (`2026-09-12`, the same
  /// shape as Stash's partial dates).
  static String day(DateTime t) => _days
      .putIfAbsent(Intl.getCurrentLocale(), () => DateFormat('yyyy-MM-dd'))
      .format(t.toLocal());

  /// The value a card shows at the end of its line for the list's sort
  /// key (D28.1): the date for "date", "12 plays" for play count, the
  /// duration for duration, "Added 2026-09-12" for date added, and so on.
  /// Null when the key has nothing worth showing (title, name, path,
  /// random) or the item has no value for it. Never a rating (D20).
  static String? sortValue(AppLocalizations l, BrowseItem i, String? sortKey) {
    if (sortKey == null) return null;
    String? when(DateTime? t, String Function(String) label) =>
        t == null ? null : label(day(t));
    final double? dur = i.durationSeconds;
    final double? resume = i.resumeSeconds;
    return switch (sortKey) {
      'date' => i.date,
      'birthdate' => i.date == null ? null : l.cardBorn(i.date!),
      'play_count' => l.cardPlays(i.playCount),
      'duration' => dur != null && dur > 0 ? duration(dur) : null,
      'created_at' => when(i.createdAt, l.cardAdded),
      'updated_at' => when(i.updatedAt, l.cardUpdated),
      'last_played_at' => when(i.lastPlayedAt, l.cardPlayed),
      'resume_time' =>
        resume != null && resume > 0 ? l.cardResumeAt(duration(resume)) : null,
      'filesize' =>
        i.fileSizeBytes == null ? null : bytes(l, i.fileSizeBytes!.toDouble()),
      'resolution' => resolution(i.shortSide),
      'o_counter' => l.browseOCount(i.oCounter),
      'tag_count' => l.browseTagsCount(i.tagCount),
      'performer_count' ||
      'performers_count' => l.browsePerformersCount(i.performerCount),
      'scenes_count' => l.browseScenesCount(i.sceneCount),
      'images_count' => l.browseImagesCount(i.imageCount),
      'galleries_count' => l.browseGalleriesCount(i.galleryCount),
      'groups_count' => l.browseGroupsCount(i.groupCount),
      'scene_markers_count' => l.browseMarkersCount(i.markerCount),
      'seconds' => i.startSeconds == null ? null : duration(i.startSeconds!),
      'studio' => i.studioName,
      _ => null,
    };
  }

  /// What leads a card's line when the item has no performers (D28.1):
  /// a gallery's image count, the scene count of a performer, studio, tag
  /// or group, a marker's scene and start time. Null for scenes and
  /// images (their line is the sorted-by value alone).
  static String? cardLead(AppLocalizations l, BrowseItem i) => switch (i.kind) {
    BrowseKind.scene || BrowseKind.image => null,
    BrowseKind.gallery => l.browseImagesCount(i.imageCount),
    BrowseKind.performer ||
    BrowseKind.studio ||
    BrowseKind.tag ||
    BrowseKind.group => l.browseScenesCount(i.sceneCount),
    BrowseKind.marker => subtitle(l, i),
  };

  /// Chip text for an applied criterion ("Rating: greater than 3").
  static String criterionChip(
    AppLocalizations l,
    BrowseKind kind,
    Criterion c,
  ) {
    // The folders sidebar's folder (C8) reads "Folder: scenes".
    final FolderRef? folder = folderOfCriterion(c);
    if (folder != null) return l.browseFolderChip(folderBaseName(folder.path));
    final String label = criterionLabel(l, kind, c.id);
    if (c is UnsupportedCriterion) return l.browseChipUnsupported(label);
    final String? v = criterionSummary(l, kind, c);
    return v == null || v.isEmpty ? label : l.browseChipLabel(label, v);
  }

  /// Short value summary of a criterion (null when there is nothing to add
  /// to the field label).
  static String? criterionSummary(
    AppLocalizations l,
    BrowseKind kind,
    Criterion c,
  ) {
    String mod(CriterionModifier m) => modifier(l, m);
    String withMod(CriterionModifier m, String v) =>
        m.isNullCheck ? mod(m) : l.browseModValue(mod(m), v);
    switch (c) {
      case StringCriterion(:final CriterionModifier modifier, :final value):
        return withMod(modifier, '“${value ?? ''}”');
      case NumberCriterion(
        :final CriterionModifier modifier,
        :final value,
        :final value2,
      ):
        String fmt(num? n) {
          if (n == null) return '';
          if (c.id == 'rating100') return stars(l, n.toInt());
          if (c.id == 'duration') return duration(n.toDouble());
          return number(l, n);
        }
        if (modifier.usesSecondValue) {
          return l.browseModValue(
            mod(modifier),
            l.browseRange(fmt(value), fmt(value2)),
          );
        }
        return withMod(modifier, fmt(value));
      case DateCriterion(
        :final CriterionModifier modifier,
        :final value,
        :final value2,
      ):
        if (modifier.usesSecondValue) {
          return l.browseModValue(
            mod(modifier),
            l.browseRange(value ?? '', value2 ?? ''),
          );
        }
        return withMod(modifier, value ?? '');
      case BooleanCriterion():
        final bool? v = c.toGraphQL();
        return v == null ? null : (v ? l.browseEditorYes : l.browseEditorNo);
      case StringValueCriterion(:final value):
        if (c.id == 'is_missing') return value;
        return value?.toLowerCase() == 'true'
            ? l.browseEditorYes
            : l.browseEditorNo;
      case IdsCriterion(:final CriterionModifier modifier, :final items):
        final List<String> names = <String>[
          for (final IdLabel i in items ?? const <IdLabel>[]) i.label ?? i.id,
        ];
        final String shown = names.length <= 2
            ? names.join(', ')
            : l.browseMoreNames(names.take(2).join(', '), names.length - 2);
        return withMod(modifier, shown);
      case ResolutionCriterion(:final CriterionModifier modifier, :final label):
        return withMod(modifier, label);
      case EnumListCriterion(
        kind: final CriterionKind ek,
        :final modifier,
        :final labels,
      ):
        final String v = <String>[
          for (final String w in c.values)
            ek == CriterionKind.orientation
                ? orientation(l, w)
                : ek == CriterionKind.gender
                ? gender(l, w)
                : w,
        ].join(', ');
        if (labels.isEmpty && modifier != null) return mod(modifier);
        return modifier == null ? v : withMod(modifier, v);
      default:
        return null;
    }
  }
}
