/// The "For you" settings page (D77, design B "Styles first";
/// `mockups/decisions/foryou-redesign.html`), shown in Settings > For you
/// (a page on phones, the detail pane on tablets), from the Feed
/// settings' shortcut and from Home's For you quick window (a page on
/// phones, a side panel on tablets):
///
/// 1. Style — the style list (D83.6): the four built-ins, "Your styles"
///    and "New style", a ⋮ per style ([ForYouStyleList]);
/// 2. Customize — opens the editor of the active style (Discover ↔
///    Familiar, the six sliders with five stops or Auto, each with its
///    reason; [ForYouStyleEditor]); moving a slider edits that style;
/// 3. Home For you — Videos / Galleries switches and their mix;
/// 4. Learning — how fast For you learns (Paused … Very fast);
/// 5. Never show (its own page), hidden cards, Reset all (centred
///    dialog).
///
/// One shared set for every screen (D77 S1). The values are the active
/// server's, read and written through [forYouSettingsProvider]; sliders
/// apply when let go.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_sheet.dart';
import '../../feed/engine/feed_engine.dart';
import '../state/foryou_feedback.dart';
import '../state/foryou_settings.dart';
import 'foryou_controls.dart';
import 'foryou_never_show_page.dart';
import 'foryou_strings.dart';
import 'foryou_style_editor.dart';
import 'foryou_style_list.dart';

/// Opens the page from the Feed settings' shortcut (a page on phones, a
/// side panel on tablets); it also shows the Feed's own mix.
Future<void> showForYouSettingsSheet(BuildContext context) =>
    showForYouSettingsPage(context, feedContent: true);

/// Opens the For you page as a window (page / side panel).
Future<void> showForYouSettingsPage(
  BuildContext context, {
  bool feedContent = false,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.forYouSettingsTitle,
    tall: true,
    body: (BuildContext sheet) => SingleChildScrollView(
      child: ForYouSettingsPanel(feedContent: feedContent),
    ),
  );
}

class ForYouSettingsPanel extends ConsumerWidget {
  const ForYouSettingsPanel({super.key, this.feedContent = false});

  /// Also shows the Feed's own scene / gallery mix (the Feed's
  /// shortcut). Settings > For you shows only the shared knobs (O-F31).
  final bool feedContent;

  static const Key panelKey = ValueKey<String>('foryou-settings');

  /// Key of built-in style [s]'s card.
  static Key styleKey(ForYouStyle s) => ForYouStyleList.cardKey(s.key);

  static const Key customizeKey = ValueKey<String>('foryou-customize');
  static const Key neverKey = ValueKey<String>('foryou-never');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ForYouSettingsView v = ref.watch(forYouSettingsProvider);
    if (v.loading) {
      return Padding(
        key: panelKey,
        padding: const EdgeInsets.all(StashTokens.space5),
        child: Center(child: StashSpinner(semanticLabel: l.homeLoading)),
      );
    }
    final ForYouSettingsController ctl = ref.read(
      forYouSettingsProvider.notifier,
    );
    final FeedSettings s = v.settings;
    final ForYouKnobs k = v.knobs;
    final int changed = ForYouStrings.changedCount(k, s.discoverVsFamiliar);
    final TextStyle? muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: StashPalette.of(context).textMuted);
    return Column(
      key: panelKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ForYouHeading(
          icon: Icons.palette_outlined,
          title: l.forYouStyleHeading,
          sub: l.forYouStyleSub,
        ),
        const ForYouStyleList(),
        ListTile(
          key: customizeKey,
          leading: const Icon(Icons.tune_rounded),
          title: Text(l.forYouCustomize),
          subtitle: Text(
            l.forYouCustomizeStyle(
              ForYouStrings.styleName(l, k, k.activeId),
              changed == 0
                  ? l.forYouCustomizeAllAuto
                  : l.forYouCustomizeChanged(changed),
            ),
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => showForYouStyleEditor(context, k.activeId),
        ),
        const ForYouDivider(),
        ForYouHeading(icon: Icons.home_outlined, title: l.forYouHomeHeading),
        ..._home(context, l, s.homeForYou, ctl),
        const ForYouDivider(),
        ForYouHeading(
          icon: Icons.school_outlined,
          title: l.forYouLearningHeading,
        ),
        ForYouStopSlider(
          id: 'learning',
          label: l.forYouLearningLabel,
          value: k.learning,
          words: (int x) => ForYouStrings.learning(l, x),
          start: l.forYouLearnPaused,
          end: l.forYouLearnVeryFast,
          warn: k.paused,
          onChanged: ctl.setLearning,
        ),
        if (k.paused)
          ForYouPausedNote(text: l.forYouPausedNote)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              0,
              StashTokens.space4,
              StashTokens.space2,
            ),
            child: Text(l.forYouLearningSub, style: muted),
          ),
        const ForYouDivider(),
        if (feedContent) ...<Widget>[
          ForYouHeading(
            icon: Icons.dynamic_feed_outlined,
            title: l.forYouFeedMixHeading,
          ),
          _PlainSlider(
            id: 'scenes',
            label: l.feedSceneMix,
            value: s.sceneMix,
            onChanged: (double x) =>
                ctl.apply(<String, Object?>{'sceneMix': x}),
          ),
          _PlainSlider(
            id: 'galleries',
            label: l.feedGalleryMix,
            value: s.galleryMix,
            onChanged: (double x) =>
                ctl.apply(<String, Object?>{'galleryMix': x}),
          ),
          const ForYouDivider(),
        ],
        const _NeverRow(key: neverKey),
        ListTile(
          key: const ValueKey<String>('feed-hidden-row'),
          title: Text(
            v.hidden == 0 ? l.forYouNoHidden : l.feedHiddenCount(v.hidden),
          ),
          trailing: v.hidden == 0
              ? null
              : StashButton(
                  key: const ValueKey<String>('feed-unhide-all'),
                  label: l.feedShowHidden,
                  variant: StashButtonVariant.text,
                  onPressed: ctl.showHidden,
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space2,
            StashTokens.space4,
            StashTokens.space4,
          ),
          child: StashButton(
            key: const ValueKey<String>('feed-reset'),
            label: l.feedResetAll,
            variant: StashButtonVariant.danger,
            expand: true,
            onPressed: () => _confirmReset(context, ctl),
          ),
        ),
      ],
    );
  }

  List<Widget> _home(
    BuildContext context,
    AppLocalizations l,
    HomeForYouContent c,
    ForYouSettingsController ctl,
  ) {
    final bool both = c.videos && c.galleries;
    void toggle({bool? videos, bool? galleries}) {
      final bool v = videos ?? c.videos;
      final bool g = galleries ?? c.galleries;
      if (!v && !g) {
        showStashToast(context, message: l.forYouKeepOne);
        return;
      }
      ctl.setHome(videos: v, galleries: g);
    }

    return <Widget>[
      ForYouSwitchRow(
        key: const ValueKey<String>('foryou-home-videos'),
        title: l.forYouHomeVideos,
        value: c.videos,
        locked: c.videos && !c.galleries,
        onChanged: (bool on) => toggle(videos: on),
      ),
      ForYouSwitchRow(
        key: const ValueKey<String>('foryou-home-galleries'),
        title: l.forYouHomeGalleries,
        sub: l.forYouHomeGalleriesSub,
        value: c.galleries,
        locked: c.galleries && !c.videos,
        onChanged: (bool on) => toggle(galleries: on),
      ),
      if (both)
        ForYouSmoothSlider(
          sliderKey: const ValueKey<String>('foryou-home-mix'),
          label: l.forYouHomeMix,
          value: c.mix,
          step: 10,
          valueText: (double x) => l.forYouHomeMixValue(x.round()),
          start: l.forYouHomeMoreGalleries,
          end: l.forYouHomeMoreVideos,
          onChanged: (double x) => ctl.setHome(mix: x),
        )
      else
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            0,
            StashTokens.space4,
            StashTokens.space2,
          ),
          child: Text(
            c.videos ? l.forYouHomeVideosOnly : l.forYouHomeGalleriesOnly,
            key: const ValueKey<String>('foryou-home-one'),
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: StashPalette.of(context).textMuted),
          ),
        ),
    ];
  }

  Future<void> _confirmReset(
    BuildContext context,
    ForYouSettingsController ctl,
  ) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool? ok = await showStashWindow<bool>(
      context,
      kind: StashWindowKind.dialog,
      label: l.forYouResetTitle,
      builder: (BuildContext c) => StashWindowFrame(
        title: l.forYouResetTitle,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
          child: Text(l.forYouResetConfirm),
        ),
        footer: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            StashButton(
              key: const ValueKey<String>('feed-reset-cancel'),
              label: l.feedCancel,
              variant: StashButtonVariant.text,
              onPressed: () => Navigator.of(c).pop(false),
            ),
            const SizedBox(width: StashTokens.space2),
            StashButton(
              key: const ValueKey<String>('feed-reset-confirm'),
              label: l.feedReset,
              variant: StashButtonVariant.danger,
              onPressed: () => Navigator.of(c).pop(true),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    ctl.resetAll();
    showStashToast(context, message: l.forYouResetDone);
  }
}

/// A plain 0–100 slider (the Feed's own mix), applied when let go.
class _PlainSlider extends StatefulWidget {
  const _PlainSlider({
    required this.id,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String id;
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  State<_PlainSlider> createState() => _PlainSliderState();
}

class _PlainSliderState extends State<_PlainSlider> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final double shown = _drag ?? widget.value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(widget.label)),
              Text('${shown.round()}'),
            ],
          ),
          Slider(
            key: ValueKey<String>('feed-slider-${widget.id}'),
            value: shown.clamp(0, 100),
            max: 100,
            divisions: 100,
            semanticFormatterCallback: (double v) =>
                '${widget.label} ${v.round()}',
            onChanged: (double v) => setState(() => _drag = v.roundToDouble()),
            onChangeEnd: (double v) {
              setState(() => _drag = null);
              widget.onChanged(v.roundToDouble());
            },
          ),
        ],
      ),
    );
  }
}

/// "Never show" with what is on the list; opens its page.
class _NeverRow extends ConsumerWidget {
  const _NeverRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final NeverShowList n = ref.watch(forYouFeedbackProvider).never;
    final List<String> parts = <String>[
      if (n.performers.isNotEmpty)
        l.forYouNeverPerformerCount(n.performers.length),
      if (n.studios.isNotEmpty) l.forYouNeverStudioCount(n.studios.length),
      if (n.tags.isNotEmpty) l.forYouNeverTagCount(n.tags.length),
    ];
    return ListTile(
      leading: const Icon(Icons.block_rounded),
      title: Text(l.forYouNeverShow),
      subtitle: Text(parts.isEmpty ? l.forYouNeverNothing : parts.join(' · ')),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => showNeverShowPage(context),
    );
  }
}
