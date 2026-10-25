/// Reels behavior domain (packet P4.4a; parity G1, G3-G6): eligibility,
/// filter, sort, paging, position restore, player pool policy, gestures,
/// progress bar states, overlays, persisted prefs and watch-time hooks.
/// Pure Dart; ported from the Kotlin Reels page (REELS-PORT-SPEC).
library;

export 'reels_controller.dart';
export 'reels_effects.dart';
export 'reels_intents.dart';
export 'reels_pool_policy.dart';
export 'reels_picks.dart';
export 'reels_picks_query.dart';
export 'reels_prefs.dart';
export 'reels_progress.dart';
export 'reels_quick_filters.dart';
export 'reels_sort.dart';
export 'reels_state.dart';
export 'reels_watch.dart';
