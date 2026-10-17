import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart'
    show OCountChange;
import '../../browse/model/browse_kind.dart';

/// Layout sizes of the scene detail screen (tablet mockup
/// `mockups/tablet` §5 Scene detail). Colors always come from the palette.
abstract final class SceneDetailLayout {
  /// Expanded: sticky identity pane width.
  static const double identityPaneWidth = 440;

  /// Medium: hero and identity sit side by side from this content width
  /// ("under 720: media stacks above metadata").
  static const double sideBySideMinWidth = StashTokens.roomyContentWidth;

  /// Compact landscape (short window): side by side from this width.
  static const double compactSideBySideMinWidth = 600;

  /// Medium side-by-side ratio 1.15fr : 1fr.
  static const int heroFlex = 115;
  static const int identityFlex = 100;

  /// Key/value label share of a row (prototype `.kv` 120 px column).
  static const int kvLabelFlex = 2;
  static const int kvValueFlex = 3;

  /// Description longer than this is clamped with "Show more".
  static const int aboutClampChars = 150;
  static const int aboutClampLines = 3;

  /// Context strip chip counts (mockup: compact 3 / 3, wide 4 / 5).
  static const int stripPerformers = 3;
  static const int stripTags = 3;

  /// Marker colour dot in marker rows.
  static const double markerDot = 10;

  /// Marker range bar height (markers tab timeline).
  static const double markerSpanHeight = 6;
}

/// What the parts can ask the screen to do.
class SceneDetailActions {
  const SceneDetailActions({
    required this.play,
    this.resume,
    required this.open,
    required this.rate,
    required this.ratingEnabled,
    this.playLoading = false,
    this.changeO,
  });

  /// Opens the player; [startSeconds] null = from the start.
  final void Function(double? startSeconds) play;

  /// Play, hero play and "Resume from": like [play], but the scene docked
  /// in the mini player grows back instead (D241). Null: same as [play].
  /// Marker rows and "Start from beginning" use [play].
  final void Function(double? resumeSeconds)? resume;

  /// Runs [resume] (or [play] when none is set).
  void playOrResume(double? resumeSeconds) => (resume ?? play)(resumeSeconds);

  /// Opens an entity's detail page in the current destination stack.
  final void Function(BrowseKind kind, String id, String name) open;
  final ValueChanged<int> rate;

  /// False while writes are blocked (offline) or a rating write runs.
  final bool ratingEnabled;

  /// True while Play waits for the ids of the list the scene was opened
  /// from (R4-1): the Play buttons show a spinner and ignore taps.
  final bool playLoading;

  /// Changes the O-count (D21: tap adds one, long-press offers
  /// decrement and reset); null: read-only.
  final ValueChanged<OCountChange>? changeO;
}
