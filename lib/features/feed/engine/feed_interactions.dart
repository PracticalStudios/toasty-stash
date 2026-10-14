/// Interaction signals and learning (spec §10.1–10.2,
/// `AO:src/features/algorithm/engine.ts:284-405`,
/// `AO:src/features/feed/FeedPage.tsx:359-398`).
library;

import 'dart:math' as math;

import 'feed_constants.dart';
import 'feed_feedback.dart';
import 'feed_knobs.dart';
import 'feed_models.dart';
import 'feed_profile.dart';
import 'feed_state.dart';

/// One overlay nudge: its strength and whether it is deliberate (a like, a
/// meh, a watch of ≥ 25%, or a gallery browse on lightbox close).
final class InteractionSignal {
  const InteractionSignal(this.strength, {this.deliberate = false});

  final double strength;
  final bool deliberate;

  @override
  bool operator ==(Object other) =>
      other is InteractionSignal &&
      other.strength == strength &&
      other.deliberate == deliberate;

  @override
  int get hashCode => Object.hash(strength, deliberate);

  @override
  String toString() => 'InteractionSignal($strength, deliberate: $deliberate)';
}

/// The signal table of spec §10.1.
abstract final class InteractionSignals {
  /// A card left the screen (or the page closed).
  ///
  /// [maxWatchFraction] is the largest watched fraction reported for the card,
  /// or null when it was never played. Played with a fraction > 0 → the watch
  /// signal; played with 0 → no signal. Never played: dwell < 3000 ms →
  /// −0.05; dwell > 10000 ms → +0.02; otherwise no signal. All dwell signals
  /// are passive. This follows the add-on, not the Kotlin port's +0.02 for a
  /// zero-fraction play (DIVERGENCES D27).
  static InteractionSignal? cardExit({
    required int dwellMs,
    double? maxWatchFraction,
  }) {
    if (maxWatchFraction != null) return watch(maxWatchFraction);
    if (dwellMs < FeedConstants.scrollPastThresholdMs) {
      return const InteractionSignal(FeedConstants.scrollPastStrength);
    }
    if (dwellMs > FeedConstants.lingerThresholdMs) {
      return const InteractionSignal(FeedConstants.lingerStrength);
    }
    return null;
  }

  /// Watch progress p: `max(0.02, 0.15 × p)`, deliberate when p ≥ 0.25;
  /// p ≤ 0 → no signal. Also used for the flush of pending watch progress
  /// when the page closes.
  static InteractionSignal? watch(double fraction) {
    if (!(fraction > 0)) return null;
    return InteractionSignal(
      math.max(FeedConstants.watchMinStrength,
          FeedConstants.watchStrengthPerFraction * fraction),
      deliberate: fraction >= FeedConstants.meaningfulWatchPct,
    );
  }

  /// Like strength `0.5 + 0.1 × clamp(engagement, 0, 1)`, where engagement
  /// is that card's largest watched fraction (galleries: null → 0)
  /// (`AO:src/features/feed/LikeButton.tsx:44-49`; follows the add-on, not the
  /// Kotlin port's "most visible card", DIVERGENCES D29).
  static double likeStrength(double? engagement) {
    final eng = engagement == null ? 0.0 : math.min(1.0, math.max(0.0, engagement));
    return FeedConstants.likeBaseStrength +
        (FeedConstants.likeMaxStrength - FeedConstants.likeBaseStrength) * eng;
  }

  /// Meh strength.
  static const double mehStrength = FeedConstants.mehStrength;

  /// A gallery image was opened in the lightbox: +0.05, passive.
  static const InteractionSignal lightboxOpened =
      InteractionSignal(FeedConstants.lightboxOpenStrength);

  /// The lightbox closed after [browsed] images (starts at 1, +1 per image
  /// change): `0.15 × min(browsed, imageCount) / max(imageCount, 1)`,
  /// deliberate; a ratio of 0 → no signal.
  static InteractionSignal? lightboxClosed({
    required int browsed,
    required int imageCount,
  }) {
    final ratio = math.min(browsed, imageCount) / math.max(imageCount, 1);
    if (!(ratio > 0)) return null;
    return InteractionSignal(FeedConstants.lightboxBrowseStrength * ratio,
        deliberate: true);
  }
}

/// Non-finite → 0, else clamp to −1..1 (`engine.ts:371-374`).
double clampAffinity(double v) => v.isFinite ? math.max(-1, math.min(1, v)) : 0;

/// Add [strength] to the overlay entry of each tag, performer, and the studio
/// of [item], clamping each to −1..1. Maps are unbounded, as in the add-on
/// (the Kotlin port's 2000-entry cap is not followed, DIVERGENCES D25).
///
/// With [logged] (a deliberate action), a positive [strength] also records
/// the action in the overlay's [LikeEvidence] (one per item, D231), and a
/// negative one takes its own amount off the item's action; the action goes
/// when what is left is under `overlayPruneBelow`, so a Less removes a like.
AffinityProfile applyOverlayNudge(
  AffinityProfile overlay,
  FeedPost item,
  double strength, {
  bool logged = false,
}) {
  final tags = Map<String, double>.of(overlay.tagAffinities);
  final performers = Map<String, double>.of(overlay.performerAffinities);
  final studios = Map<String, double>.of(overlay.studioAffinities);
  for (final t in item.tags) {
    tags[t.id] = clampAffinity((tags[t.id] ?? 0) + strength);
  }
  for (final p in item.performers) {
    performers[p.id] = clampAffinity((performers[p.id] ?? 0) + strength);
  }
  final s = item.studio;
  if (s != null) studios[s.id] = clampAffinity((studios[s.id] ?? 0) + strength);
  var evidence = overlay.evidence;
  if (logged && strength.isFinite) {
    if (strength > 0) {
      evidence = evidence.withAction(LikeAction.of(item, strength));
    } else if (strength < 0) {
      // A meh lowers the item's action by its own amount; a Less removes it.
      final had = evidence.of(item.key);
      final left = had == null ? 0.0 : had.strength + strength;
      evidence = left >= FeedConstants.overlayPruneBelow
          ? evidence.restored(item.key, had!.withStrength(left))
          : evidence.without(item.key);
    }
  }
  return AffinityProfile(
    tagAffinities: tags,
    performerAffinities: performers,
    studioAffinities: studios,
    evidence: evidence,
  );
}

/// Multiply every overlay value by 0.99 and drop entries whose size is
/// below 0.001 (`engine.ts:356-363`). The overlay's [LikeEvidence] decays
/// with it, so an old like fades from both alike.
AffinityProfile decayOverlay(AffinityProfile overlay) {
  Map<String, double> decay(Map<String, double> m) {
    final out = <String, double>{};
    m.forEach((k, v) {
      final d = v * FeedConstants.overlayDecay;
      if (d.abs() >= FeedConstants.overlayPruneBelow) out[k] = d;
    });
    return out;
  }

  final actions = <LikeAction>[];
  for (final a in overlay.evidence.actions) {
    final d = a.strength * FeedConstants.overlayDecay;
    if (d >= FeedConstants.overlayPruneBelow) actions.add(a.withStrength(d));
  }
  return AffinityProfile(
    tagAffinities: decay(overlay.tagAffinities),
    performerAffinities: decay(overlay.performerAffinities),
    studioAffinities: decay(overlay.studioAffinities),
    evidence:
        actions.isEmpty ? LikeEvidence.none : LikeEvidence(actions: actions),
  );
}

/// How the host should save after a state change.
enum FeedSaveRequest {
  /// Arm (or keep) the single 30 s save timer.
  debounced,

  /// Save now and cancel the timer (like / meh).
  immediate,
}

/// Result of recording an interaction.
final class InteractionOutcome {
  const InteractionOutcome({
    required this.state,
    required this.reblended,
    required this.save,
    this.blendedProfile,
  });

  final FeedAlgorithmState state;

  /// True when the overlay was decayed and the profile re-blended.
  final bool reblended;

  /// The new blended profile when [reblended] and a base profile was given.
  final AffinityProfile? blendedProfile;
  final FeedSaveRequest save;
}

/// Which reaction list a deliberate reaction changes.
enum ReactionList { liked, meh }

/// Learns from interactions. Holds the passive-nudge counter for one app
/// session (the add-on keeps it in a module variable), so create one per
/// session.
final class FeedInteractionRecorder {
  int _passiveSinceReblend = 0;

  /// Passive nudges since the last re-blend.
  int get passiveSinceReblend => _passiveSinceReblend;

  /// Record one interaction (`engine.ts:284-348`):
  /// 1. nudge the overlay for the item's tags, performers and studio;
  /// 2. deliberate → interactions + 1;
  /// 3. re-blend when deliberate or on the 20th passive nudge (the counter
  ///    resets on every re-blend);
  /// 4. on re-blend, decay the overlay and blend it with [baseProfile] (when
  ///    given) using the new count;
  /// 5. ask for a debounced save.
  ///
  /// The strength is first scaled by the learning speed (D77); while
  /// learning is paused nothing of this happens and a deliberate action
  /// is saved for later ([queuePausedSignal]).
  InteractionOutcome record(
    FeedAlgorithmState state,
    FeedPost item,
    double strength, {
    bool deliberate = false,
    AffinityProfile? baseProfile,
  }) {
    // D77 learning speed: every strength is scaled (×0 … ×2, one action
    // capped at Fast / Very fast). Paused: the profile stays frozen and a
    // deliberate action is saved to count when learning resumes.
    final learn = state.settings.forYou.learning;
    if (learn == ForYouLearning.paused) {
      return InteractionOutcome(
        state: deliberate && strength != 0
            ? queuePausedSignal(state, item, strength)
            : state,
        reblended: false,
        save: FeedSaveRequest.debounced,
      );
    }
    strength = ForYouLearning.scale(strength, learn);
    var overlay =
        applyOverlayNudge(state.overlay, item, strength, logged: deliberate);
    final interactions = state.feedInteractions + (deliberate ? 1 : 0);
    var reblend = deliberate;
    if (!deliberate &&
        ++_passiveSinceReblend >= FeedConstants.passiveReblendEvery) {
      reblend = true;
    }
    if (reblend) {
      _passiveSinceReblend = 0;
      overlay = decayOverlay(overlay);
    }
    return InteractionOutcome(
      state: state.copyWith(overlay: overlay, feedInteractions: interactions),
      reblended: reblend,
      blendedProfile: reblend && baseProfile != null
          ? blendProfiles(baseProfile, overlay, interactions)
          : null,
      save: FeedSaveRequest.debounced,
    );
  }

  /// Like or meh (`engine.ts:383-405`): when [add], record a deliberate
  /// interaction; then add the key to (or remove it from) the list and ask for
  /// an immediate save. Removal carries no signal. Lists are unbounded, as in
  /// the add-on (the Kotlin port's 500 cap is not followed, DIVERGENCES D26).
  InteractionOutcome applyDeliberateReaction(
    FeedAlgorithmState state, {
    required String itemKey,
    required FeedPost item,
    required double strength,
    required ReactionList list,
    required bool add,
    AffinityProfile? baseProfile,
  }) {
    var next = state;
    var reblended = false;
    AffinityProfile? blended;
    if (add) {
      final o = record(state, item, strength,
          deliberate: true, baseProfile: baseProfile);
      next = o.state;
      reblended = o.reblended;
      blended = o.blendedProfile;
    }
    final current = list == ReactionList.liked ? next.likedItems : next.mehItems;
    final updated = add
        ? [...current, itemKey]
        : [for (final k in current) if (k != itemKey) k];
    next = list == ReactionList.liked
        ? next.copyWith(likedItems: updated)
        : next.copyWith(mehItems: updated);
    return InteractionOutcome(
      state: next,
      reblended: reblended,
      blendedProfile: blended,
      save: FeedSaveRequest.immediate,
    );
  }
}
