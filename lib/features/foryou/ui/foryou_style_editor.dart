/// The style editor (D83.6, option A of `mockups/decisions/d82-batch.html`
/// §6): Discover ↔ Familiar and the six sliders of one style — any
/// style, active or not. On a built-in a note says changes are kept
/// until reset, each changed slider says "Changed · default …", the rest
/// "<Style> default.", and "Reset to default" shows how many changes;
/// an own style keeps the Auto hints and "Reset to auto".
///
/// A page on phones, a side panel on tablets. Values apply when a slider
/// is let go, through [forYouSettingsProvider].
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../feed/engine/feed_engine.dart';
import '../state/foryou_settings.dart';
import 'foryou_controls.dart';
import 'foryou_strings.dart';

/// Opens the editor of style [id].
Future<void> showForYouStyleEditor(BuildContext context, String id) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showStashWindow<void>(
    context,
    kind: StashWindowKind.page,
    label: l.forYouEditStyleTitle,
    builder: (BuildContext c) => StashWindowFrame(
      title: l.forYouEditStyleTitle,
      body: SingleChildScrollView(child: ForYouStyleEditor(styleId: id)),
    ),
  );
}

class ForYouStyleEditor extends ConsumerWidget {
  const ForYouStyleEditor({super.key, required this.styleId});

  final String styleId;

  static const Key editorKey = ValueKey<String>('foryou-style-editor');
  static const Key noteKey = ValueKey<String>('foryou-style-builtin-note');
  static const Key resetKey = ValueKey<String>('foryou-style-reset-default');
  static const Key changesKey = ValueKey<String>('foryou-style-changes');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ForYouSettingsView v = ref.watch(forYouSettingsProvider);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    if (v.loading) {
      return Padding(
        padding: const EdgeInsets.all(StashTokens.space5),
        child: Center(child: StashSpinner(semanticLabel: l.homeLoading)),
      );
    }
    final ForYouKnobs k = v.knobs;
    if (!k.hasStyle(styleId)) {
      // Deleted meanwhile: nothing to edit.
      return const SizedBox.shrink();
    }
    final ForYouSettingsController ctl = ref.read(
      forYouSettingsProvider.notifier,
    );
    final ForYouStyle? builtIn = ForYouStyle.builtInOf(styleId);
    final String name = ForYouStrings.styleName(l, k, styleId);
    final ForYouPreset values = k.valuesOf(styleId);
    final ForYouPreset? base = builtIn == null ? null : forYouPresets[builtIn];
    final int changes = base == null
        ? 0
        : ForYouStrings.parts(l, values, base).length;
    final ForYouAutoInputs auto = v.auto;
    String? hintOf(ForYouSlider s) {
      if (base == null) return null;
      final int? def = base.sliders[s], now = values.sliders[s];
      if (now != def) {
        return l.forYouStyleChangedHint(
          def == null ? l.forYouAuto : ForYouStrings.stop(l, def),
        );
      }
      // Still the style's own value; on Auto the Auto reason says more.
      return now == null ? null : l.forYouStyleDefaultHint(name);
    }

    return Column(
      key: editorKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            0,
            StashTokens.space4,
            StashTokens.space2,
          ),
          child: Text(
            builtIn == null ? name : l.forYouStyleBuiltInTitle(name),
            key: const ValueKey<String>('foryou-style-editor-name'),
            style: t.bodyMedium?.copyWith(color: p.textMuted),
          ),
        ),
        if (builtIn != null)
          Container(
            key: noteKey,
            margin: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              0,
              StashTokens.space4,
              StashTokens.space2,
            ),
            padding: const EdgeInsets.all(StashTokens.space3),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(StashTokens.radiusMd),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.info_outline_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: StashTokens.space3),
                Expanded(
                  child: Text(l.forYouStyleBuiltInNote, style: t.bodyMedium),
                ),
              ],
            ),
          ),
        ForYouSmoothSlider(
          sliderKey: const ValueKey<String>('feed-slider-discover'),
          label: l.forYouDiscoverFamiliar,
          value: values.discover,
          step: 5,
          start: l.feedMoreFamiliar,
          end: l.feedMoreSurprises,
          hint: base == null
              ? null
              : values.discover == base.discover
              ? l.forYouStyleDefaultHint(name)
              : l.forYouStyleChangedHint('${base.discover.round()}'),
          onChanged: (double x) => ctl.setDiscover(x, id: styleId),
        ),
        for (final ForYouSlider s in ForYouSlider.values)
          _weight(context, l, ctl, v, s, values, auto, hintOf(s)),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space2,
            0,
            StashTokens.space4,
            StashTokens.space4,
          ),
          child: builtIn == null
              ? Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: StashButton(
                    key: const ValueKey<String>('feed-weights-auto'),
                    label: l.forYouResetSliders,
                    variant: StashButtonVariant.text,
                    onPressed: values.sliders.isEmpty
                        ? null
                        : () => ctl.resetSliders(id: styleId),
                  ),
                )
              : Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: StashTokens.space2,
                  children: <Widget>[
                    StashButton(
                      key: resetKey,
                      label: l.forYouStyleMenuReset,
                      icon: Icons.restart_alt_rounded,
                      variant: StashButtonVariant.text,
                      onPressed: k.isEdited(builtIn)
                          ? () => ctl.resetStyle(builtIn)
                          : null,
                    ),
                    Text(
                      l.forYouStyleChanges(changes),
                      key: changesKey,
                      style: t.bodySmall?.copyWith(color: p.textMuted),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _weight(
    BuildContext context,
    AppLocalizations l,
    ForYouSettingsController ctl,
    ForYouSettingsView v,
    ForYouSlider s,
    ForYouPreset values,
    ForYouAutoInputs auto,
    String? styleHint,
  ) {
    final int? set = values.sliders[s];
    final int autoStop = auto.stopOf(s);
    final String reason = ForYouStrings.reason(
      l,
      s,
      auto,
      indexed: v.dbState != null,
    );
    return ForYouStopSlider(
      key: ValueKey<String>('foryou-row-${s.key}'),
      id: s.key,
      label: ForYouStrings.slider(l, s),
      value: set ?? autoStop,
      auto: set == null,
      words: (int x) => ForYouStrings.stop(l, x),
      hint:
          styleHint ??
          (set == null
              ? l.forYouAutoHint(ForYouStrings.stop(l, autoStop), reason)
              : l.forYouOwnHint(ForYouStrings.stop(l, autoStop))),
      onAuto: set == null
          ? () => showStashToast(context, message: l.forYouOnAuto(reason))
          : () => ctl.setSlider(s, null, id: styleId),
      onChanged: (int stop) => ctl.setSlider(s, stop, id: styleId),
    );
  }
}
