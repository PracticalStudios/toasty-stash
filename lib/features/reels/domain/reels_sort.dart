import '../../browse/domain/browse_filter_domain.dart';

/// One row of the Reels sort overlay.
///
/// Kotlin: `ui/pages/reels/ReelsSortOverlay.kt:47-66` (REELS-PORT-SPEC §2).
class ReelsSortOption {
  const ReelsSortOption(this.key, this.defaultDirection, this.idleLabel);

  /// Server sort key (Random is sent as `random_<seed>`).
  final String key;

  /// Direction used when this row is picked while another row is selected.
  final SortDirection defaultDirection;

  /// Direction text shown while this row is not selected.
  final String idleLabel;

  bool get isRandom => key == 'random';

  /// The shared "For you" engine's order (D36.3), not a server sort.
  bool get isForYou => key == ReelsSort.forYouKey;

  /// Title and Path show "A-Z" / "Z-A" instead of "ASC" / "DESC".
  bool get isAlphabetic => key == 'title' || key == 'path';

  /// Display name (the scene sort label; unknown keys show the key).
  String get label => ReelsSort.displayNameForKey(key);
}

/// Reels sort rules (REELS-PORT-SPEC §2).
abstract final class ReelsSort {
  static const _asc = SortDirection.asc;
  static const _desc = SortDirection.desc;

  /// The 12 rows in overlay order (`ReelsSortOverlay.kt:53-66`).
  static const List<ReelsSortOption> options = [
    ReelsSortOption('random', _asc, '--'),
    ReelsSortOption('created_at', _desc, 'DESC'),
    ReelsSortOption('updated_at', _desc, 'DESC'),
    ReelsSortOption('title', _asc, 'A-Z'),
    ReelsSortOption('rating', _desc, 'DESC'),
    ReelsSortOption('duration', _desc, 'DESC'),
    ReelsSortOption('filesize', _desc, 'DESC'),
    ReelsSortOption('bitrate', _desc, 'DESC'),
    ReelsSortOption('path', _asc, 'A-Z'),
    ReelsSortOption('play_count', _desc, 'DESC'),
    ReelsSortOption('date', _desc, 'DESC'),
    ReelsSortOption('last_played_at', _desc, 'DESC'),
  ];

  /// Key of the "For you" row (D36.3): the list comes from the shared
  /// For you engine instead of a server sort; stored in the prefs like
  /// any other key.
  static const String forYouKey = 'for_you';

  /// The "For you" row: no direction.
  static const ReelsSortOption forYou = ReelsSortOption(forYouKey, _desc, '--');

  /// Rows of the sort overlay: "For you" first, then the 12 server sorts.
  static const List<ReelsSortOption> overlayOptions = [forYou, ...options];

  /// Whether [sort] lists the shared "For you" order.
  static bool isForYou(SortSpec sort) => sort.key == forYouKey;

  /// Sort at first start: Random ascending, no seed yet
  /// (`ReelsViewModel.kt:43`; `SortAndDirection.kt:43`).
  static const SortSpec initial = SortSpec('random', SortDirection.asc);

  /// Row selected when its key equals the current sort's key
  /// (`ReelsSortOverlay.kt:107`). A `random_<seed>` sort matches Random.
  static bool isSelected(SortSpec current, ReelsSortOption option) =>
      current.key == option.key;

  /// Direction text of a row (`ReelsSortOverlay.kt:110-120`).
  static String directionLabel(SortSpec current, ReelsSortOption option) {
    if (!isSelected(current, option)) return option.idleLabel;
    if (option.isRandom || option.isForYou) return '--';
    if (current.direction == SortDirection.asc) {
      return option.isAlphabetic ? 'A-Z' : 'ASC';
    }
    return option.isAlphabetic ? 'Z-A' : 'DESC';
  }

  /// The sort chosen by tapping [option] (`ReelsSortOverlay.kt:133-140`):
  /// the selected row (not Random) flips direction and keeps everything
  /// else; any other row, and Random always, gives the row's key with its
  /// default direction and no seed.
  static SortSpec onTap(SortSpec current, ReelsSortOption option) {
    if (isSelected(current, option) && !option.isRandom && !option.isForYou) {
      return current.withDirection(current.direction.flipped);
    }
    return SortSpec(option.key, option.defaultDirection);
  }

  /// Name shown on the top-bar sort button (`ReelsPage.kt:592`).
  static String displayName(SortSpec sort) => displayNameForKey(sort.key);

  /// Scene sort label for [key]; an unknown key is shown as itself
  /// (`SortOption.kt:41,203`).
  static String displayNameForKey(String key) =>
      SortCatalog.lookup(FilterEntity.scene, key)?.label ?? key;

  /// Sort used for one full load: a random sort always gets a NEW seed
  /// (Kotlin `withResolvedRandom()` always re-seeds,
  /// `SortAndDirection.kt:32`); other sorts are unchanged.
  static SortSpec resolveForLoad(
    SortSpec sort,
    int Function(int limit) nextSeed,
  ) => sort.reshuffled(nextSeed);
}
