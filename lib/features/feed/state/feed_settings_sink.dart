/// "For you" settings edited outside the Feed (Settings > For you, O-F22)
/// while the Feed controller runs.
///
/// The ranking knobs (discover / familiar, the scene and gallery mix, the
/// advanced weights), "show hidden" and "reset all" live in the Feed's
/// saved engine state, per server — the one place the Feed and the shared
/// "For you" engine (Home, Reels) read them from. While the Feed
/// controller runs it owns that state, so an edit goes to it (it applies,
/// reloads and saves); otherwise the edit is written straight into the
/// saved state. Same pattern as the shared likes (`feed_likes.dart`).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../engine/feed_engine.dart';

/// What the running Feed controller knows now.
typedef ForYouSettingsSnapshot = ({
  FeedSettings settings,
  int hidden,
  DbState? dbState,
});

/// Receives "For you" settings edits while the Feed controller runs.
abstract interface class FeedSettingsSink {
  /// The live values; null until the saved state is loaded.
  ForYouSettingsSnapshot? get forYouSnapshot;

  /// The running Feed could not read the saved state: its values are
  /// defaults, not the user's (nothing may be edited on them, W2).
  bool get stateUnverified;

  /// Merges [partial] (keys of the saved settings JSON) into the settings.
  void settingsFromElsewhere(Map<String, Object?> partial);

  /// "Reset all": learned profile, history and settings; likes, mehs and
  /// hidden cards kept.
  void resetFromElsewhere();

  /// Every hidden card shown again.
  void unhideAllFromElsewhere();
}

/// Where the running Feed controller registers as the [FeedSettingsSink].
class FeedSettingsSinkSlot {
  FeedSettingsSink? _sink;

  FeedSettingsSink? get sink => _sink;

  void claim(FeedSettingsSink sink) => _sink = sink;

  void release(FeedSettingsSink sink) {
    if (identical(_sink, sink)) _sink = null;
  }
}

/// The slot (lives as long as the app).
final Provider<FeedSettingsSinkSlot> feedSettingsSinkProvider =
    Provider<FeedSettingsSinkSlot>((Ref ref) => FeedSettingsSinkSlot());
