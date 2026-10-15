/// Words of the For you settings (D77, D83.6): style names and lines, slider and
/// stop names, learning speeds and the one-line reason under each Auto
/// slider.
library;

import '../../../l10n/app_localizations.dart';
import '../../feed/engine/feed_engine.dart';

abstract final class ForYouStrings {
  static String style(AppLocalizations l, ForYouStyle s) => switch (s) {
    ForYouStyle.balanced => l.forYouStyleBalanced,
    ForYouStyle.fresh => l.forYouStyleFresh,
    ForYouStyle.favorites => l.forYouStyleFavorites,
    ForYouStyle.deepCuts => l.forYouStyleDeepCuts,
    ForYouStyle.custom => l.forYouMyStyle,
  };

  /// Style [id]'s name: a built-in's, an own style's ("My style" for the
  /// one kept from the old Custom).
  static String styleName(AppLocalizations l, ForYouKnobs k, String id) {
    final ForYouStyle? b = ForYouStyle.builtInOf(id);
    if (b != null) return style(l, b);
    final String name = k.ownOf(id)?.name ?? '';
    return name.isEmpty ? l.forYouMyStyle : name;
  }

  /// The line under style [id]'s card: a built-in's description, or
  /// "Edited: Rating Most, Unwatched Off"; an own style's changes from
  /// all-Auto ("Favorites More · Similar Most").
  static String styleLine(AppLocalizations l, ForYouKnobs k, String id) {
    final ForYouStyle? b = ForYouStyle.builtInOf(id);
    final ForYouPreset v = k.valuesOf(id);
    if (b == null) {
      final List<String> p = parts(l, v, forYouPresets[ForYouStyle.balanced]!);
      return p.isEmpty ? l.forYouStyleOwnAllAuto : p.join(', ');
    }
    if (k.isEdited(b)) {
      return l.forYouStyleEditedLine(parts(l, v, forYouPresets[b]!).join(', '));
    }
    return switch (b) {
      ForYouStyle.fresh => l.forYouStyleFreshDesc,
      ForYouStyle.favorites => l.forYouStyleFavoritesDesc,
      ForYouStyle.deepCuts => l.forYouStyleDeepCutsDesc,
      _ => l.forYouStyleBalancedDesc,
    };
  }

  /// What [v] changes from [base], as "Rating Most" / "Discover 65".
  static List<String> parts(
    AppLocalizations l,
    ForYouPreset v,
    ForYouPreset base,
  ) => <String>[
    if (v.discover != base.discover)
      l.forYouStyleDiscoverValue(v.discover.round()),
    for (final ForYouSlider s in ForYouSlider.values)
      if (v.sliders[s] != base.sliders[s])
        l.forYouStylePart(
          slider(l, s),
          v.sliders[s] == null ? l.forYouAuto : stop(l, v.sliders[s]!),
        ),
  ];

  /// The Customize row's line for the active style: a built-in counts its
  /// changes from its own preset (the editor's count; none is just the
  /// name), an own style counts from all Auto.
  static String customizeLine(
    AppLocalizations l,
    ForYouKnobs k,
    double discover,
  ) {
    final String name = styleName(l, k, k.activeId);
    final ForYouStyle? b = ForYouStyle.builtInOf(k.activeId);
    if (b != null) {
      final int n = parts(l, k.valuesOf(k.activeId), forYouPresets[b]!).length;
      return n == 0
          ? name
          : l.forYouCustomizeStyle(name, l.forYouCustomizeChanged(n));
    }
    final int changed = changedCount(k, discover);
    return l.forYouCustomizeStyle(
      name,
      changed == 0
          ? l.forYouCustomizeAllAuto
          : l.forYouCustomizeChanged(changed),
    );
  }

  /// Sliders off Auto, plus Discover when it is not the middle.
  static int changedCount(ForYouKnobs k, double discover) =>
      k.changed + (discover != 50 ? 1 : 0);

  static String slider(AppLocalizations l, ForYouSlider s) => switch (s) {
    ForYouSlider.favorites => l.forYouSliderFavorites,
    ForYouSlider.unwatched => l.forYouSliderUnwatched,
    ForYouSlider.recent => l.forYouSliderRecent,
    ForYouSlider.rating => l.forYouSliderRating,
    ForYouSlider.popular => l.forYouSliderPopular,
    ForYouSlider.similar => l.forYouSliderSimilar,
  };

  static String stop(AppLocalizations l, int stop) => switch (stop) {
    0 => l.forYouStopOff,
    1 => l.forYouStopLess,
    2 => l.forYouStopNormal,
    3 => l.forYouStopMore,
    _ => l.forYouStopMost,
  };

  static String learning(AppLocalizations l, int stop) => switch (stop) {
    0 => l.forYouLearnPaused,
    1 => l.forYouLearnSlow,
    2 => l.forYouLearnNormal,
    3 => l.forYouLearnFast,
    _ => l.forYouLearnVeryFast,
  };

  static int _pct(double share) => (share.clamp(0, 1) * 100).round();

  /// Why Auto picks what it picks for [s]. Before the library index is
  /// read ([indexed] false) the shares are unknown and say so.
  static String reason(
    AppLocalizations l,
    ForYouSlider s,
    ForYouAutoInputs a, {
    bool indexed = true,
  }) => switch (s) {
    ForYouSlider.unwatched ||
    ForYouSlider.rating when !indexed => l.forYouWhyIndexing,
    ForYouSlider.favorites =>
      a.favorites > 0
          ? l.forYouWhyFavorites(a.favorites)
          : l.forYouWhyNoFavorites,
    ForYouSlider.unwatched => l.forYouWhyUnwatched(_pct(1 - a.playedShare)),
    ForYouSlider.recent => l.forYouWhyRecent,
    ForYouSlider.rating =>
      a.ratedShare < 0.40
          ? l.forYouWhyRatingFew(_pct(a.ratedShare))
          : l.forYouWhyRating(_pct(a.ratedShare)),
    ForYouSlider.popular =>
      a.oCountShare < 0.20
          ? l.forYouWhyPopularFew
          : l.forYouWhyPopular(_pct(a.oCountShare)),
    ForYouSlider.similar => l.forYouWhySimilar(a.known),
  };
}
