/// The "For you" ranking knobs (D76, D77): a style, six plain-language
/// sliders with five named stops (or Auto), how fast For you learns, and
/// what Home's For you shows. One shared set for every screen (D77 S1);
/// saved per server with the Feed settings (keys `forYou`, `homeForYou`).
///
/// Everything here is plain data and pure functions (sendable to the
/// ranking isolate): O(1) per call.
library;

import 'feed_math.dart';
import 'feed_styles.dart';

/// The six sliders (D76.5), in the order the page lists them. [key] is
/// the saved JSON key.
enum ForYouSlider {
  favorites('fav'),
  unwatched('unw'),
  recent('rec'),
  rating('rat'),
  popular('pop'),
  similar('sim');

  const ForYouSlider(this.key);

  final String key;

  static ForYouSlider? byKey(String k) {
    for (final ForYouSlider s in values) {
      if (s.key == k) return s;
    }
    return null;
  }
}

/// A slider's five stops: Off · Less · Normal · More · Most.
abstract final class ForYouStops {
  static const int off = 0;
  static const int less = 1;
  static const int normal = 2;
  static const int more = 3;
  static const int most = 4;

  /// Stop → multiplier of the slider's weight (×0 … ×2).
  static const List<double> factors = <double>[0, 0.5, 1, 1.5, 2];

  static double factor(int stop) => factors[stop.clamp(0, 4)];
}

/// How fast For you learns: Paused · Slow · Normal · Fast · Very fast.
abstract final class ForYouLearning {
  static const int paused = 0;
  static const int slow = 1;
  static const int normal = 2;
  static const int fast = 3;
  static const int veryFast = 4;

  /// Stop → multiplier of every interaction's strength (×0 … ×2).
  static const List<double> factors = <double>[0, 0.5, 1, 1.5, 2];

  static double factor(int stop) => factors[stop.clamp(0, 4)];

  /// The most a single action may move one affinity at Fast and Very
  /// fast (a full-strength like is 0.45 at Normal).
  static const double maxActionStrength = 0.6;

  /// [strength] scaled for learning stop [stop]; faster stops are capped
  /// at [maxActionStrength] per action.
  static double scale(double strength, int stop) {
    final double f = factor(stop);
    final double v = strength * f;
    if (f <= 1) return v;
    return clampNum(v, -maxActionStrength, maxActionStrength);
  }
}

/// The styles (D77): one tap sets Discover and the six sliders. The four
/// built-ins, and [custom]: one of the user's own styles (D83.6).
enum ForYouStyle {
  balanced('balanced'),
  fresh('fresh'),
  favorites('favorites'),
  deepCuts('deep'),
  custom('custom');

  const ForYouStyle(this.key);

  final String key;

  static ForYouStyle parse(Object? v) {
    for (final ForYouStyle s in values) {
      if (s.key == v) return s;
    }
    return ForYouStyle.balanced;
  }

  /// The four built-in styles, in list order.
  static const List<ForYouStyle> builtIns = <ForYouStyle>[
    balanced,
    fresh,
    favorites,
    deepCuts,
  ];

  /// The built-in style with id [id], or null (an own style's id).
  static ForYouStyle? builtInOf(String id) {
    for (final ForYouStyle s in builtIns) {
      if (s.key == id) return s;
    }
    return null;
  }
}

/// What a style sets: Discover (0–100) and the sliders it moves (the
/// rest stay on Auto). Values from `mockups/decisions/foryou-redesign.html`.
typedef ForYouPreset = ({double discover, Map<ForYouSlider, int> sliders});

const Map<ForYouStyle, ForYouPreset> forYouPresets =
    <ForYouStyle, ForYouPreset>{
      ForYouStyle.balanced: (discover: 50, sliders: <ForYouSlider, int>{}),
      ForYouStyle.fresh: (
        discover: 65,
        sliders: <ForYouSlider, int>{
          ForYouSlider.recent: ForYouStops.most,
          ForYouSlider.unwatched: ForYouStops.more,
        },
      ),
      ForYouStyle.favorites: (
        discover: 25,
        sliders: <ForYouSlider, int>{
          ForYouSlider.favorites: ForYouStops.most,
          ForYouSlider.rating: ForYouStops.more,
          ForYouSlider.similar: ForYouStops.more,
        },
      ),
      ForYouStyle.deepCuts: (
        discover: 80,
        sliders: <ForYouSlider, int>{
          ForYouSlider.unwatched: ForYouStops.most,
          ForYouSlider.recent: ForYouStops.less,
          ForYouSlider.popular: ForYouStops.less,
          ForYouSlider.similar: ForYouStops.less,
        },
      ),
    };

/// Slider values: stop 0–4, or absent for Auto.
typedef ForYouSliderValues = Map<ForYouSlider, int>;

/// [v] as saved JSON (every slider key; null = Auto).
Map<String, Object?> forYouSlidersJson(ForYouSliderValues v) =>
    <String, Object?>{
      for (final ForYouSlider s in ForYouSlider.values) s.key: v[s],
    };

/// Slider values read back from [forYouSlidersJson].
ForYouSliderValues forYouSlidersOf(Object? v) {
  if (v is! Map) return const <ForYouSlider, int>{};
  return <ForYouSlider, int>{
    for (final MapEntry<Object?, Object?> e in v.entries)
      if (ForYouSlider.byKey('${e.key}') case final ForYouSlider s)
        if (jsonInt(e.value) case final int stop) s: stop.clamp(0, 4),
  };
}

/// The shared ranking knobs (D77 S1) and the style library (D83.6): the
/// four built-in styles (each with an optional edit), the user's own
/// styles and which one is active. [sliders] (and the settings'
/// Discover) always hold the active style's values; ranking reads only
/// those.
final class ForYouKnobs {
  const ForYouKnobs({
    this.style = ForYouStyle.balanced,
    this.ownId,
    this.sliders = const <ForYouSlider, int>{},
    this.edited = const <ForYouStyle, ForYouPreset>{},
    this.own = const <ForYouOwnStyle>[],
    this.nextOwn = 1,
    this.learning = ForYouLearning.normal,
    this.resumeLearning = ForYouLearning.normal,
  });

  static const ForYouKnobs defaults = ForYouKnobs();

  /// The active built-in style, or [ForYouStyle.custom] while one of the
  /// user's own styles ([ownId]) is active.
  final ForYouStyle style;

  /// The active own style's id (while [style] is custom).
  final String? ownId;

  /// The active style's sliders; absent = Auto.
  final ForYouSliderValues sliders;

  /// Built-in styles the user edited ("Edited"): their values instead of
  /// the D77 defaults. "Reset to default" drops the entry.
  final Map<ForYouStyle, ForYouPreset> edited;

  /// The user's own styles, in list order.
  final List<ForYouOwnStyle> own;

  /// The number the next own style's id takes (ids are never reused, so
  /// an Undo never meets a newer style with the same id).
  final int nextOwn;

  /// How fast For you learns (0 = paused).
  final int learning;

  /// The stop "Resume" / turning pause off returns to.
  final int resumeLearning;

  bool get paused => learning == ForYouLearning.paused;

  /// The stop of [s], or null on Auto.
  int? stopOf(ForYouSlider s) => sliders[s];

  /// Sliders moved off Auto.
  int get changed => sliders.length;

  /// The id of the active style: a built-in's key or an own style's id.
  String get activeId => style == ForYouStyle.custom
      ? (ownId ?? ForYouStyle.balanced.key)
      : style.key;

  Map<String, Object?> toJson() => <String, Object?>{
    'style': style.key,
    'ownId': ownId,
    'sliders': forYouSlidersJson(sliders),
    'edited': <String, Object?>{
      for (final MapEntry<ForYouStyle, ForYouPreset> e in edited.entries)
        e.key.key: forYouPresetJson(e.value),
    },
    'own': <Object?>[for (final ForYouOwnStyle o in own) o.toJson()],
    'nextOwn': nextOwn,
    'learning': learning,
    'resumeLearning': resumeLearning,
  };

  /// Only what ranks (the active sliders; Discover is its own key): a
  /// rename or an edit of another style re-ranks nothing. The active
  /// style's identity ranks too (D85.8): switching to a style with the
  /// same values still refreshes Home and the Feed.
  Map<String, Object?> rankingJson() => <String, Object?>{
    'style': style.key,
    'ownId': ownId,
    'sliders': forYouSlidersJson(sliders),
  };

  /// [discover] is the saved Discover ↔ Familiar: settings saved before
  /// D83.6 keep their "Custom" as an own style ("My style", still
  /// active), and their last Custom values the same way (not active).
  static ForYouKnobs fromJson(Object? v, {double discover = 50}) {
    if (v is! Map) return defaults;
    final int learning = (jsonInt(v['learning']) ?? ForYouLearning.normal)
        .clamp(0, 4);
    final int resume = (jsonInt(v['resumeLearning']) ?? ForYouLearning.normal)
        .clamp(1, 4);
    final Object? ownJson = v['own'];
    final List<ForYouOwnStyle> own = <ForYouOwnStyle>[
      if (ownJson is List)
        for (final Object? o in ownJson)
          if (ForYouOwnStyle.fromJson(o) case final ForYouOwnStyle s) s,
    ];
    final Object? editedJson = v['edited'];
    final Map<ForYouStyle, ForYouPreset> edited = <ForYouStyle, ForYouPreset>{
      if (editedJson is Map)
        for (final MapEntry<Object?, Object?> e in editedJson.entries)
          if (ForYouStyle.parse(e.key) case final ForYouStyle st
              when st != ForYouStyle.custom && st.key == e.key)
            st: forYouPresetOf(e.value),
    };
    int next = jsonInt(v['nextOwn']) ?? 1;
    for (final ForYouOwnStyle o in own) {
      final int? n = int.tryParse(o.id.replaceFirst('own-', ''));
      if (n != null && n >= next) next = n + 1;
    }
    final ForYouStyle style = ForYouStyle.parse(v['style']);
    final ForYouSliderValues sliders = forYouSlidersOf(v['sliders']);
    String? ownId = style == ForYouStyle.custom && v['ownId'] is String
        ? v['ownId'] as String
        : null;
    final Object? last = v['lastCustom'];
    if (style == ForYouStyle.custom &&
        !own.any((ForYouOwnStyle o) => o.id == ownId)) {
      // The old "Custom" (or a lost own style): the values in use
      // become "My style", still active.
      ownId = 'own-${next++}';
      own.add(ForYouOwnStyle(id: ownId, discover: discover, sliders: sliders));
    } else if (ownJson == null && last is Map) {
      // Saved before D83.6 with Custom values not in use.
      own.add(
        ForYouOwnStyle(
          id: 'own-${next++}',
          discover: jsonDouble(last['discover']) ?? 50,
          sliders: forYouSlidersOf(last['sliders']),
        ),
      );
    }
    return ForYouKnobs(
      style: style,
      ownId: style == ForYouStyle.custom ? ownId : null,
      sliders: sliders,
      edited: edited,
      own: own,
      nextOwn: next,
      learning: learning,
      resumeLearning: resume,
    );
  }

  ForYouKnobs copyWith({
    ForYouStyle? style,
    Object? ownId = _unset,
    ForYouSliderValues? sliders,
    Map<ForYouStyle, ForYouPreset>? edited,
    List<ForYouOwnStyle>? own,
    int? nextOwn,
    int? learning,
    int? resumeLearning,
  }) => ForYouKnobs(
    style: style ?? this.style,
    ownId: identical(ownId, _unset) ? this.ownId : ownId as String?,
    sliders: sliders ?? this.sliders,
    edited: edited ?? this.edited,
    own: own ?? this.own,
    nextOwn: nextOwn ?? this.nextOwn,
    learning: learning ?? this.learning,
    resumeLearning: resumeLearning ?? this.resumeLearning,
  );

  /// Knobs migrated from the old advanced weights (0–100, 50 = ×1;
  /// null = auto): Recency → Recently added, Performer / Tag / Studio →
  /// Similar to what I like (their mean), each to the closest stop
  /// (0, 25, 50, 75, 100 are exactly ×0 … ×2). Nothing set → all Auto;
  /// values of no built-in become "My style" (active).
  static ForYouKnobs fromAdvanced({
    double? performer,
    double? tag,
    double? studio,
    double? recency,
    required double discover,
  }) {
    int stop(double v) => jsRoundInt(clampNum(v, 0, 100) / 25);
    final List<double> similar = <double>[?performer, ?tag, ?studio];
    final ForYouSliderValues s = <ForYouSlider, int>{
      if (recency != null) ForYouSlider.recent: stop(recency),
      if (similar.isNotEmpty)
        ForYouSlider.similar: stop(
          similar.reduce((double a, double b) => a + b) / similar.length,
        ),
    };
    final ForYouStyle style = matchForYouStyle(discover, s);
    if (style != ForYouStyle.custom) {
      return ForYouKnobs(style: style, sliders: s);
    }
    return ForYouKnobs(
      style: style,
      ownId: 'own-1',
      sliders: s,
      own: <ForYouOwnStyle>[
        ForYouOwnStyle(id: 'own-1', discover: discover, sliders: s),
      ],
      nextOwn: 2,
    );
  }
}

const Object _unset = Object();

bool forYouSameSliders(ForYouSliderValues a, ForYouSliderValues b) {
  if (a.length != b.length) return false;
  for (final MapEntry<ForYouSlider, int> e in a.entries) {
    if (b[e.key] != e.value) return false;
  }
  return true;
}

/// The style whose values are exactly [discover] and [sliders], else
/// Custom (moving any slider off a style's values makes it Custom).
ForYouStyle matchForYouStyle(double discover, ForYouSliderValues sliders) {
  for (final MapEntry<ForYouStyle, ForYouPreset> e in forYouPresets.entries) {
    if (e.value.discover == discover &&
        forYouSameSliders(e.value.sliders, sliders)) {
      return e.key;
    }
  }
  return ForYouStyle.custom;
}

/// What Home's For you shows (D76.1): videos and / or galleries and the
/// mix between them (percent videos). At least one kind stays on.
final class HomeForYouContent {
  const HomeForYouContent({
    this.videos = true,
    this.galleries = true,
    this.mix = 50,
  });

  static const HomeForYouContent defaults = HomeForYouContent();

  final bool videos;
  final bool galleries;

  /// Share of videos, 0–100, when both kinds are on.
  final double mix;

  Map<String, Object?> toJson() => <String, Object?>{
    'videos': videos,
    'galleries': galleries,
    'mix': mix,
  };

  static HomeForYouContent fromJson(Object? v) {
    if (v is! Map) return defaults;
    final bool videos = v['videos'] is bool ? v['videos'] as bool : true;
    final bool galleries = v['galleries'] is bool
        ? v['galleries'] as bool
        : true;
    return HomeForYouContent(
      // Never both off.
      videos: videos || !galleries,
      galleries: galleries,
      mix: clampNum(jsonDouble(v['mix']) ?? 50, 0, 100),
    );
  }
}

/// The library facts "Auto" reads (each slider's automatic stop and the
/// one-line reason the page shows under it).
final class ForYouAutoInputs {
  const ForYouAutoInputs({
    this.favorites = 0,
    this.ratedShare = 0,
    this.playedShare = 0,
    this.oCountShare = 0,
    this.known = 0,
  });

  /// Favorite performers + studios + tags.
  final int favorites;

  /// Share of the library with a rating (index coverage).
  final double ratedShare;

  /// Share of the library played at least once.
  final double playedShare;

  /// Share of played scenes with an O-count.
  final double oCountShare;

  /// Likes and plays the profile knows.
  final int known;

  /// The stop Auto stands for on slider [s] (D77 table):
  /// * Favorites: Normal, Off without favorites;
  /// * Unwatched: Normal, Less when most of the library is unplayed;
  /// * Recently added: Normal;
  /// * Rating: Off under 10 % rated, Less under 40 %, else Normal;
  /// * Popular: Less unless at least 20 % of played scenes have an
  ///   O-count;
  /// * Similar to what I like: Normal (its weight already follows how
  ///   much of the library has performers, tags and studios).
  int stopOf(ForYouSlider s) => switch (s) {
    ForYouSlider.favorites =>
      favorites > 0 ? ForYouStops.normal : ForYouStops.off,
    ForYouSlider.unwatched =>
      playedShare < 0.5 ? ForYouStops.less : ForYouStops.normal,
    ForYouSlider.recent => ForYouStops.normal,
    ForYouSlider.rating =>
      ratedShare < 0.10
          ? ForYouStops.off
          : ratedShare < 0.40
          ? ForYouStops.less
          : ForYouStops.normal,
    ForYouSlider.popular =>
      oCountShare >= 0.20 ? ForYouStops.normal : ForYouStops.less,
    ForYouSlider.similar => ForYouStops.normal,
  };
}

/// The multiplier slider [s] ranks with: the set stop, else Auto's.
double forYouSliderFactor(
  ForYouKnobs knobs,
  ForYouSlider s,
  ForYouAutoInputs auto,
) => ForYouStops.factor(knobs.stopOf(s) ?? auto.stopOf(s));
