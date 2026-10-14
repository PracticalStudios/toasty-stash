/// The For you style library (D83.6, option A of
/// `mockups/decisions/d82-batch.html` §6): one list of the four built-in
/// styles and the user's own styles. A built-in can be edited (its
/// values are kept as an edit, shown "Edited") and reset to its D77
/// default; an own style can be edited, duplicated, renamed and deleted.
/// Moving a slider edits the active style.
///
/// Plain data and pure functions (sendable to the ranking isolate); each
/// edit is O(own styles).
library;

import 'feed_knobs.dart';
import 'feed_math.dart';

/// [p] as saved JSON.
Map<String, Object?> forYouPresetJson(ForYouPreset p) => <String, Object?>{
  'discover': p.discover,
  'sliders': forYouSlidersJson(p.sliders),
};

/// A preset read back from [forYouPresetJson].
ForYouPreset forYouPresetOf(Object? v) => (
  discover: clampNum(v is Map ? jsonDouble(v['discover']) ?? 50 : 50, 0, 100),
  sliders: forYouSlidersOf(v is Map ? v['sliders'] : null),
);

/// Whether [a] and [b] are the same values.
bool forYouSamePreset(ForYouPreset a, ForYouPreset b) =>
    a.discover == b.discover && forYouSameSliders(a.sliders, b.sliders);

/// One of the user's own styles: a name, Discover and the six sliders.
final class ForYouOwnStyle {
  const ForYouOwnStyle({
    required this.id,
    this.name = '',
    this.discover = 50,
    this.sliders = const <ForYouSlider, int>{},
  });

  /// `own-<n>`; never reused.
  final String id;

  /// Empty for the style kept from the old "Custom" (the page calls it
  /// "My style" until renamed).
  final String name;

  final double discover;
  final ForYouSliderValues sliders;

  ForYouPreset get values => (discover: discover, sliders: sliders);

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    ...forYouPresetJson(values),
  };

  static ForYouOwnStyle? fromJson(Object? v) {
    if (v is! Map || v['id'] is! String) return null;
    final ForYouPreset p = forYouPresetOf(v);
    return ForYouOwnStyle(
      id: v['id'] as String,
      name: v['name'] is String ? v['name'] as String : '',
      discover: p.discover,
      sliders: p.sliders,
    );
  }

  ForYouOwnStyle copyWith({String? name, ForYouPreset? values}) =>
      ForYouOwnStyle(
        id: id,
        name: name ?? this.name,
        discover: values?.discover ?? discover,
        sliders: values?.sliders ?? sliders,
      );
}

/// The style library's reads and edits. Every edit keeps [ForYouKnobs.
/// sliders] the active style's; the caller saves Discover from
/// [ForYouStyleLibrary.activeValues].
extension ForYouStyleLibrary on ForYouKnobs {
  /// The own style [id], or null.
  ForYouOwnStyle? ownOf(String id) {
    for (final ForYouOwnStyle o in own) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// Whether a style with [id] exists.
  bool hasStyle(String id) =>
      ForYouStyle.builtInOf(id) != null || ownOf(id) != null;

  /// Whether built-in [s] has an edit ("Edited").
  bool isEdited(ForYouStyle s) => edited.containsKey(s);

  /// The values style [id] ranks with: a built-in's edit or its default,
  /// an own style's; Balanced's for an unknown id.
  ForYouPreset valuesOf(String id) {
    final ForYouStyle? b = ForYouStyle.builtInOf(id);
    if (b != null) return edited[b] ?? forYouPresets[b]!;
    return ownOf(id)?.values ?? valuesOf(ForYouStyle.balanced.key);
  }

  /// The active style's values.
  ForYouPreset get activeValues => valuesOf(activeId);

  /// Makes [id] the active style (its values rank from now on).
  ForYouKnobs select(String id) {
    final ForYouStyle? b = ForYouStyle.builtInOf(id);
    if (b == null && ownOf(id) == null) return this;
    return copyWith(
      style: b ?? ForYouStyle.custom,
      ownId: b == null ? id : null,
      sliders: valuesOf(id).sliders,
    );
  }

  /// Style [id] gets [values]. A built-in keeps them as an edit (none
  /// when they are its default again); an own style is saved.
  ForYouKnobs withValues(String id, ForYouPreset values) {
    final ForYouStyle? b = ForYouStyle.builtInOf(id);
    ForYouKnobs k;
    if (b != null) {
      final Map<ForYouStyle, ForYouPreset> e = <ForYouStyle, ForYouPreset>{
        ...edited,
      };
      if (forYouSamePreset(values, forYouPresets[b]!)) {
        e.remove(b);
      } else {
        e[b] = values;
      }
      k = copyWith(edited: e);
    } else {
      if (ownOf(id) == null) return this;
      k = copyWith(
        own: <ForYouOwnStyle>[
          for (final ForYouOwnStyle o in own)
            o.id == id ? o.copyWith(values: values) : o,
        ],
      );
    }
    return id == activeId ? k.copyWith(sliders: values.sliders) : k;
  }

  /// "Reset to default": built-in [s] goes back to its D77 values.
  ForYouKnobs resetBuiltIn(ForYouStyle s) =>
      withValues(s.key, forYouPresets[s]!);

  /// The id [addOwn] gives the next own style.
  String get nextOwnId => 'own-$nextOwn';

  /// Adds an own style named [name] with [values] ([at] in the list, else
  /// last); [select] makes it active. Its id is [nextOwnId].
  ForYouKnobs addOwn(
    String name,
    ForYouPreset values, {
    bool select = false,
    int? at,
  }) {
    final ForYouOwnStyle o = ForYouOwnStyle(
      id: nextOwnId,
      name: name,
      discover: values.discover,
      sliders: values.sliders,
    );
    final ForYouKnobs k = copyWith(
      own: <ForYouOwnStyle>[...own]
        ..insert((at ?? own.length).clamp(0, own.length), o),
      nextOwn: nextOwn + 1,
    );
    return select ? k.select(o.id) : k;
  }

  /// Own style [id] is called [name].
  ForYouKnobs renameOwn(String id, String name) => copyWith(
    own: <ForYouOwnStyle>[
      for (final ForYouOwnStyle o in own)
        o.id == id ? o.copyWith(name: name) : o,
    ],
  );

  /// Deletes own style [id]; if it was active, Balanced is.
  ForYouKnobs removeOwn(String id) {
    if (ownOf(id) == null) return this;
    final ForYouKnobs k = copyWith(
      own: <ForYouOwnStyle>[
        for (final ForYouOwnStyle o in own)
          if (o.id != id) o,
      ],
    );
    return id == activeId ? k.select(ForYouStyle.balanced.key) : k;
  }

  /// Undo of [removeOwn]: [o] back at [at]; [select] makes it active.
  ForYouKnobs restoreOwn(ForYouOwnStyle o, int at, {bool select = false}) {
    if (ownOf(o.id) != null) return this;
    final ForYouKnobs k = copyWith(
      own: <ForYouOwnStyle>[...own]..insert(at.clamp(0, own.length), o),
    );
    return select ? k.select(o.id) : k;
  }
}
