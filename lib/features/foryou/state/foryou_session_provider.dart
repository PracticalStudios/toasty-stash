/// The app session's shared "For you" de-duplication registry (D36.3):
/// one per active server, alive for the app run.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart';
import '../engine/foryou_engine.dart';

/// Top picks each screen showed this session; a server switch starts a
/// new one.
final Provider<ForYouSession> forYouSessionProvider = Provider<ForYouSession>((
  Ref ref,
) {
  ref.watch(activeServerProvider);
  return ForYouSession();
});

/// The Feed's hooks into the shared engine: the other screens' top picks
/// are skipped by its draws (ranked lowered only when the pool cannot fill
/// the page without them). Both
/// empty (the Feed's own ranking, unchanged) until another screen showed
/// a "For you" page. O(picks).
({Map<String, double> adjustments, Set<String> avoid}) forYouFeedHooks(
  ForYouSession session,
) {
  final Set<String> others = session.othersOf(ForYouConsumer.feed);
  return (
    adjustments: <String, double>{
      for (final String k in others) k: -ForYouTuning.dedupPenalty,
    },
    avoid: others,
  );
}
