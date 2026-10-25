/// Words and chips of the Reels Filter window (D229, D253; mockup
/// `mockups/decisions/reels-filter-prototype.html`): the views the window
/// can show, the label of each filter, and the active filters as chips in
/// the window's order. Browse's strings are used wherever Browse already
/// names the same thing (D252: Browse's panel is the blueprint).
library;

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../browse/domain/browse_filter_domain.dart'
    show CriterionModifier, IdLabel;
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_strings.dart';
import '../domain/reels_picks.dart';

/// What the window shows: the main list or one filter's editor (one step
/// in; More filters' rows are a second step).
enum ReelsFilterView {
  main,
  saved,
  title,
  performer,
  studio,
  tag,
  group,
  length,
  orientation,
  recent,
  more,
  favoritePerformer,
  hasMarkers,
  interactive,
  organized,
  rating,
  resolution;

  /// The pick kind the view lists, or null.
  ReelsPickKind? get kind => switch (this) {
    performer => ReelsPickKind.performer,
    studio => ReelsPickKind.studio,
    tag => ReelsPickKind.tag,
    group => ReelsPickKind.group,
    _ => null,
  };

  /// The yes / no flag the view edits, or null.
  ReelsFlag? get flag => switch (this) {
    favoritePerformer => ReelsFlag.favoritePerformer,
    hasMarkers => ReelsFlag.hasMarkers,
    interactive => ReelsFlag.interactive,
    organized => ReelsFlag.organized,
    _ => null,
  };

  static ReelsFilterView ofKind(ReelsPickKind kind) => switch (kind) {
    ReelsPickKind.performer => performer,
    ReelsPickKind.studio => studio,
    ReelsPickKind.tag => tag,
    ReelsPickKind.group => group,
  };

  static ReelsFilterView ofFlag(ReelsFlag flag) => switch (flag) {
    ReelsFlag.favoritePerformer => favoritePerformer,
    ReelsFlag.hasMarkers => hasMarkers,
    ReelsFlag.interactive => interactive,
    ReelsFlag.organized => organized,
  };

  /// The rows under More filters, in the window's (alphabetical) order.
  /// Date, O-counter and Play count are not offered (D253 owner: no
  /// greyed-out rows; the calls and their reasons are in
  /// `TEST-PLAN-reels-filter-d253.md`).
  static const List<ReelsFilterView> moreRows = <ReelsFilterView>[
    favoritePerformer,
    hasMarkers,
    interactive,
    organized,
    rating,
    resolution,
  ];
}

/// Name of a pick kind (a row, a heading, a chip's TalkBack kind).
String reelsPickKindLabel(AppLocalizations l, ReelsPickKind kind) =>
    switch (kind) {
      ReelsPickKind.performer => l.browseKindPerformers,
      ReelsPickKind.studio => l.browseKindStudios,
      ReelsPickKind.group => l.browseKindGroups,
      ReelsPickKind.tag => l.browseKindTags,
    };

/// One of the same kind (a suggestion's line).
BrowseKind reelsPickBrowseKind(ReelsPickKind kind) => switch (kind) {
  ReelsPickKind.performer => BrowseKind.performer,
  ReelsPickKind.studio => BrowseKind.studio,
  ReelsPickKind.group => BrowseKind.group,
  ReelsPickKind.tag => BrowseKind.tag,
};

/// The heading of [view] (its row's name).
String reelsFilterViewTitle(AppLocalizations l, ReelsFilterView view) =>
    switch (view) {
      ReelsFilterView.main => l.reelsFilterTitle,
      ReelsFilterView.saved => l.reelsFilterSavedTitle,
      ReelsFilterView.title => l.browseCritTitle,
      ReelsFilterView.length => l.reelsFilterLength,
      ReelsFilterView.orientation => l.browseCritOrientation,
      ReelsFilterView.recent => l.reelsQuickRecentName,
      ReelsFilterView.more => l.reelsFilterMore,
      ReelsFilterView.rating => l.browseCritRating,
      ReelsFilterView.resolution => l.browseCritResolution,
      _ when view.kind != null => reelsPickKindLabel(l, view.kind!),
      _ => reelsFlagLabel(l, view.flag!),
    };

/// Name of a yes / no row.
String reelsFlagLabel(AppLocalizations l, ReelsFlag flag) => switch (flag) {
  ReelsFlag.favoritePerformer => l.browseCritPerformerFavorite,
  ReelsFlag.hasMarkers => l.browseCritHasMarkers,
  ReelsFlag.interactive => l.browseCritInteractive,
  ReelsFlag.organized => l.browseCritOrganized,
};

/// A list kind's condition in Browse's words.
String reelsMatchLabel(AppLocalizations l, ReelsMatch m) =>
    BrowseStrings.modifier(l, m.modifier);

/// A Resolution condition: "at least", then Browse's words.
String reelsResolutionMatchLabel(AppLocalizations l, ReelsResolutionMatch m) =>
    switch (m) {
      ReelsResolutionMatch.atLeast => l.reelsFilterAtLeast,
      ReelsResolutionMatch.equals => BrowseStrings.modifier(
        l,
        CriterionModifier.equals,
      ),
      ReelsResolutionMatch.notEquals => BrowseStrings.modifier(
        l,
        CriterionModifier.notEquals,
      ),
      ReelsResolutionMatch.lessThan => BrowseStrings.modifier(
        l,
        CriterionModifier.lessThan,
      ),
    };

/// What Stash matches for [r], in one line; the plain note without one.
String reelsResolutionLine(AppLocalizations l, ReelsResolution? r) {
  if (r == null) return l.reelsFilterResolutionNote;
  final ReelsResolutionSize s = r.size;
  return switch (r.match) {
    ReelsResolutionMatch.atLeast => l.reelsFilterResAtLeast(
      s.label,
      '${s.min}',
    ),
    ReelsResolutionMatch.equals => l.reelsFilterResIs(
      s.label,
      '${s.min}',
      '${s.max}',
    ),
    ReelsResolutionMatch.notEquals => l.reelsFilterResIsNot(
      s.label,
      '${s.min}',
      '${s.max}',
    ),
    ReelsResolutionMatch.lessThan => l.reelsFilterResLess(s.label, '${s.min}'),
  };
}

/// A Length preset ("Under 60 s", "Under 3 min").
String reelsUnderLabel(AppLocalizations l, int seconds) =>
    seconds >= 120 && seconds % 60 == 0
    ? l.reelsFilterUnderMinutes('${seconds ~/ 60}')
    : l.reelsQuickShort('$seconds');

/// The Length chip.
String reelsLengthLabel(AppLocalizations l, ReelsLength length) {
  if (length.under case final int s) return reelsUnderLabel(l, s);
  final int? min = length.min;
  final int? max = length.max;
  if (min != null && max != null) {
    return l.reelsFilterLengthRange('$min', '$max');
  }
  if (min != null) return l.reelsFilterLengthFrom('$min');
  return l.reelsFilterLengthTo('${max ?? 0}');
}

/// An orientation in Browse's words.
String reelsOrientationLabel(AppLocalizations l, String wire) =>
    BrowseStrings.orientation(l, wire);

/// The rating chip's value: "greater than 3 stars".
String reelsRatingLabel(AppLocalizations l, ReelsRating r) => l.browseModValue(
  BrowseStrings.modifier(l, r.modifier),
  l.browseEditorStars(r.stars),
);

/// One active filter as a chip of the "Filter by" strip.
@immutable
class ReelsActiveChip {
  const ReelsActiveChip({
    required this.key,
    required this.view,
    required this.label,
    required this.kindLabel,
    required this.remove,
    this.letter,
    this.icon,
  });

  /// Stable id (`kind:id`, `titles:text`, the row's name): the widget key
  /// and the chip added last.
  final String key;

  /// The editor a tap on the chip opens.
  final ReelsFilterView view;
  final String label;

  /// The row's name, for TalkBack.
  final String kindLabel;

  /// The picks without this chip's filter (its cross).
  final ReelsPicks Function(ReelsPicks picks) remove;

  /// The kind letter of a performer, studio, tag or group.
  final String? letter;

  /// The row's icon for the other chips.
  final IconData? icon;
}

/// Icons of the window's rows, shared by their chips (D253 prototype).
abstract final class ReelsFilterIcons {
  static const IconData title = Icons.text_fields_rounded;
  static const IconData performer = Icons.person_outline_rounded;
  static const IconData studio = Icons.apartment_rounded;
  static const IconData tag = Icons.sell_outlined;
  static const IconData group = Icons.video_library_outlined;
  static const IconData length = Icons.timer_outlined;
  static const IconData orientation = Icons.smartphone_rounded;
  static const IconData favorites = Icons.favorite_border_rounded;
  static const IconData unwatched = Icons.visibility_off_outlined;
  static const IconData recent = Icons.auto_awesome_outlined;
  static const IconData more = Icons.tune_rounded;
  static const IconData rating = Icons.star_border_rounded;
  static const IconData resolution = Icons.high_quality_outlined;

  static IconData kind(ReelsPickKind kind) => switch (kind) {
    ReelsPickKind.performer => performer,
    ReelsPickKind.studio => studio,
    ReelsPickKind.tag => tag,
    ReelsPickKind.group => group,
  };

  static IconData flag(ReelsFlag flag) => switch (flag) {
    ReelsFlag.favoritePerformer => Icons.person_outline_rounded,
    ReelsFlag.hasMarkers => Icons.bookmark_border_rounded,
    ReelsFlag.interactive => Icons.vibration_rounded,
    ReelsFlag.organized => Icons.task_alt_rounded,
  };
}

/// Key of a pick's chip (also how the chip added last is named).
String reelsPickChipKey(ReelsPickKind kind, String id) => '${kind.field}:$id';

/// Key of a title's chip.
String reelsTitleChipKey(String title) =>
    '${ReelsPicks.titlesField}:${title.trim().toLowerCase()}';

/// The active filters of [p] as chips, in the window's order: Title,
/// Performers, Studios, Tags, Groups (D253 Q5 A), the rows, then More
/// filters.
List<ReelsActiveChip> reelsActiveChips(AppLocalizations l, ReelsPicks p) {
  final bool notTitle = p.titleMatch == ReelsMatch.excludes;
  final String yes = l.browseEditorYes;
  final String no = l.browseEditorNo;
  return <ReelsActiveChip>[
    for (final String t in p.titles)
      ReelsActiveChip(
        key: reelsTitleChipKey(t),
        view: ReelsFilterView.title,
        label: notTitle
            ? l.reelsFilterChipNot(l.reelsFilterChipTitle(t))
            : l.reelsFilterChipTitle(t),
        kindLabel: l.browseCritTitle,
        icon: ReelsFilterIcons.title,
        remove: (ReelsPicks x) => x.withoutTitle(t),
      ),
    for (final (ReelsPickKind k, IdLabel i) in p.entries)
      ReelsActiveChip(
        key: reelsPickChipKey(k, i.id),
        view: ReelsFilterView.ofKind(k),
        label: p.matchOf(k) == ReelsMatch.excludes
            ? l.reelsFilterChipNot(i.label ?? i.id)
            : i.label ?? i.id,
        kindLabel: reelsPickKindLabel(l, k),
        letter: reelsPickKindLabel(l, k).characters.first.toUpperCase(),
        remove: (ReelsPicks x) => x.without(k, i.id),
      ),
    if (p.length case final ReelsLength len when !len.isEmpty)
      ReelsActiveChip(
        key: 'length',
        view: ReelsFilterView.length,
        label: reelsLengthLabel(l, len),
        kindLabel: l.reelsFilterLength,
        icon: ReelsFilterIcons.length,
        remove: (ReelsPicks x) => x.copyWith(length: null),
      ),
    if (p.orientation case final String o)
      ReelsActiveChip(
        key: 'orientation',
        view: ReelsFilterView.orientation,
        label: reelsOrientationLabel(l, o),
        kindLabel: l.browseCritOrientation,
        icon: ReelsFilterIcons.orientation,
        remove: (ReelsPicks x) => x.copyWith(orientation: null),
      ),
    if (p.favorites)
      ReelsActiveChip(
        key: 'favorites',
        view: ReelsFilterView.main,
        label: l.reelsQuickFavorites,
        kindLabel: l.reelsQuickFavorites,
        icon: ReelsFilterIcons.favorites,
        remove: (ReelsPicks x) => x.copyWith(favorites: false),
      ),
    if (p.unwatched)
      ReelsActiveChip(
        key: 'unwatched',
        view: ReelsFilterView.main,
        label: l.reelsQuickUnwatched,
        kindLabel: l.reelsQuickUnwatched,
        icon: ReelsFilterIcons.unwatched,
        remove: (ReelsPicks x) => x.copyWith(unwatched: false),
      ),
    if (p.recentDays case final int days)
      ReelsActiveChip(
        key: 'recent',
        view: ReelsFilterView.recent,
        label: l.reelsFilterLastDays('$days'),
        kindLabel: l.reelsQuickRecentName,
        icon: ReelsFilterIcons.recent,
        remove: (ReelsPicks x) => x.copyWith(recentDays: null),
      ),
    for (final ReelsFlag f in ReelsFlag.values)
      if (p.flags[f] case final bool on)
        ReelsActiveChip(
          key: f.field,
          view: ReelsFilterView.ofFlag(f),
          label: l.reelsFilterChipValue(reelsFlagLabel(l, f), on ? yes : no),
          kindLabel: reelsFlagLabel(l, f),
          icon: ReelsFilterIcons.flag(f),
          remove: (ReelsPicks x) => x.withFlag(f, null),
        ),
    if (p.rating case final ReelsRating r)
      ReelsActiveChip(
        key: 'rating',
        view: ReelsFilterView.rating,
        label: l.reelsFilterChipValue(
          l.browseCritRating,
          reelsRatingLabel(l, r),
        ),
        kindLabel: l.browseCritRating,
        icon: ReelsFilterIcons.rating,
        remove: (ReelsPicks x) => x.copyWith(rating: null),
      ),
    if (p.resolution case final ReelsResolution r)
      ReelsActiveChip(
        key: 'resolution',
        view: ReelsFilterView.resolution,
        label: l.reelsFilterChipValue(
          l.browseCritResolution,
          l.browseModValue(reelsResolutionMatchLabel(l, r.match), r.size.label),
        ),
        kindLabel: l.browseCritResolution,
        icon: ReelsFilterIcons.resolution,
        remove: (ReelsPicks x) => x.copyWith(resolution: null),
      ),
  ];
}
