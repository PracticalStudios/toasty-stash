/// Home's For you shortcuts (D77):
///
/// * the quick window — long-pressing the "For you" chip opens (D141)
///   a small anchored window (D58.10) with every style (the built-ins,
///   then the user's own, D83.6), a "Pause
///   learning" switch and "All For you settings" (the full page);
/// * the paused signal (option A) — one quiet "Learning paused · Resume"
///   line at the top of Home's For you and the Feed while learning is
///   paused; it scrolls away with the list. No toast, banner or dialog
///   (D57.7–8).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../feed/engine/feed_engine.dart';
import '../state/foryou_settings.dart';
import 'foryou_settings_panel.dart';
import 'foryou_strings.dart';
import 'foryou_style_list.dart' show forYouStyleIds;

/// Opens the quick window under [anchor] (the For you chip). On a short
/// screen (a landscape phone) it is wider, with the styles on one line and
/// the pause switch beside "All For you settings", so it fits under its
/// chip and every row shows without scrolling (dd-r2 F16). It never
/// covers the chip: with too little room under it, it is capped there and
/// scrolls inside.
Future<void> showForYouQuickWindow(
  BuildContext context, {
  BuildContext? anchor,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  final double height = MediaQuery.sizeOf(context).height;
  final bool compact = height < WindowBreakpoints.shortHeight;
  return showStashWindow<void>(
    context,
    kind: StashWindowKind.menu,
    anchor: anchor,
    label: l.forYouQuickTitle,
    maxWidth: compact ? ForYouQuickWindow.compactWidth : 280,
    // The window never covers its own chip: with too little room under
    // the chip it is capped there and scrolls inside (D60.4).
    keepAnchorClear: true,
    builder: (BuildContext c) => MediaQuery.withClampedTextScaling(
      // D85.7 (N12): the window never grows past 1.3× text, the cap the
      // chip bar uses, so it stays under the chip it hangs from.
      maxScaleFactor: ForYouQuickWindow.maxTextScale,
      child: StashWindowFrame(
        title: l.forYouQuickTitle,
        // Very short screens (568x320): no visible title row — the chip
        // the window hangs from already says "For you" — so the pause
        // switch and "All For you settings" fit under the chip without
        // scrolling. The title stays the window's screen-reader name.
        showTitle: height >= ForYouQuickWindow.titleMinHeight,
        body: ForYouQuickWindow(
          compact: compact,
          onAll: () {
            Navigator.of(c).pop();
            showForYouSettingsPage(context);
          },
        ),
      ),
    ),
  );
}

/// The quick window's rows.
class ForYouQuickWindow extends ConsumerWidget {
  const ForYouQuickWindow({
    super.key,
    required this.onAll,
    this.compact = false,
  });

  /// "All For you settings" (the window closes first).
  final VoidCallback onAll;

  /// Short screens: the styles in rows of [styleColumns] (the four
  /// built-ins on one line), then the pause switch beside "All For you
  /// settings", so the window fits under its chip.
  final bool compact;

  /// Style cells per row of the [compact] window.
  static const int styleColumns = 4;

  /// Screens shorter than this drop the window's visible title row.
  static const double titleMinHeight = 360;

  /// Width of the [compact] window. Wide enough that the pause switch and
  /// "All For you settings" do not wrap at the 1.3× text cap: wrapped rows
  /// make the window too tall to hang under the For you chip, which sits
  /// 48 dp lower since the Home header row (D142).
  static const double compactWidth = 600;

  /// Largest text scale of the window's content (D85.7, N12): the same
  /// cap the chip bar uses, so the window stays under its chip.
  static const double maxTextScale = 1.3;

  static const Key pauseKey = ValueKey<String>('foryou-quick-pause');
  static const Key allKey = ValueKey<String>('foryou-quick-all');

  /// Key of built-in style [s]'s row.
  static Key styleKey(ForYouStyle s) => styleIdKey(s.key);

  /// Key of style [id]'s row (a built-in's key or an own style's id).
  static Key styleIdKey(String id) => ValueKey<String>('foryou-quick-$id');

  /// Key of the accent fill behind the chosen style [id]'s cell.
  static Key styleFillKey(String id) =>
      ValueKey<String>('foryou-quick-fill-$id');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final ForYouSettingsView v = ref.watch(forYouSettingsProvider);
    // Until the saved values are read the styles and the switch wait
    // (greyed, still): acting on defaults would overwrite them.
    final bool ready = !v.loading;
    final ForYouSettingsController ctl = ref.read(
      forYouSettingsProvider.notifier,
    );
    final ForYouKnobs k = v.knobs;
    Widget divider() => Divider(
      height: StashTokens.space2,
      thickness: 1,
      color: p.outlineVariant,
    );
    Widget styleRow(String id) {
      final String name = ForYouStrings.styleName(l, k, id);
      final bool active = ready && k.activeId == id;
      final Widget row = AnchoredWindowRow(
        key: styleIdKey(id),
        enabled: ready,
        // D85.7 (N12): the chosen style's cell is filled (accent tint and
        // an accent bold label) instead of a ✓ at the cell's edge.
        selected: false,
        showCheck: false,
        semanticLabel: name,
        onTap: () {
          ctl.selectStyle(id);
          Navigator.of(context).pop();
          showStashToast(context, message: l.forYouStyleToast(name));
        },
        child: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: active
              ? TextStyle(color: p.accentText, fontWeight: FontWeight.w700)
              : null,
        ),
      );
      if (!active) return row;
      return Semantics(
        selected: true,
        child: Container(
          key: styleFillKey(id),
          decoration: BoxDecoration(
            color: p.actionSoft,
            borderRadius: BorderRadius.circular(AnchoredWindowLook.radius - 2),
          ),
          child: row,
        ),
      );
    }

    final List<String> styles = forYouStyleIds(k);
    // Compact: the pause and "All For you settings" labels stay on one
    // line, shrinking a little rather than wrapping when the half-width
    // cell is too narrow (large text on a short phone), so the window
    // stays short enough to hang under its chip.
    Widget label(String text) => compact
        ? FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(text, maxLines: 1),
          )
        : Text(text);
    final Widget pause = AnchoredWindowRow(
      key: pauseKey,
      enabled: ready,
      toggled: k.paused,
      semanticLabel: l.forYouPauseLearning,
      onTap: () => ctl.setPaused(!k.paused),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.pause_rounded,
            size: StashTokens.iconSm,
            color: p.textMuted,
          ),
          const SizedBox(width: StashTokens.space3),
          Expanded(child: label(l.forYouPauseLearning)),
          IgnorePointer(
            child: Switch(value: k.paused, onChanged: (_) {}),
          ),
        ],
      ),
    );
    final Widget all = AnchoredWindowRow(
      key: allKey,
      semanticLabel: l.forYouAllSettings,
      onTap: onAll,
      child: Row(
        children: <Widget>[
          Icon(
            Icons.tune_rounded,
            size: StashTokens.iconSm,
            color: p.textMuted,
          ),
          const SizedBox(width: StashTokens.space3),
          Expanded(child: label(l.forYouAllSettings)),
          Icon(Icons.chevron_right_rounded, color: p.textMuted),
        ],
      ),
    );
    if (compact) {
      Widget cells(List<Widget> cs, int n) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < n; i++)
            Expanded(child: i < cs.length ? cs[i] : const SizedBox.shrink()),
        ],
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < styles.length; i += styleColumns)
            cells(<Widget>[
              for (final String id in styles.skip(i).take(styleColumns))
                styleRow(id),
            ], styleColumns),
          divider(),
          cells(<Widget>[pause, all], 2),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final String id in styles) styleRow(id),
        divider(),
        pause,
        divider(),
        all,
      ],
    );
  }
}

/// The quiet "Learning paused · Resume" line; nothing while learning.
class ForYouPausedLine extends ConsumerWidget {
  const ForYouPausedLine({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  static const Key lineKey = ValueKey<String>('foryou-paused-line');
  static const Key resumeKey = ValueKey<String>('foryou-paused-resume');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(forYouPausedProvider)) return const SizedBox.shrink();
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return Padding(
      key: lineKey,
      padding: padding,
      child: Semantics(
        container: true,
        child: Row(
          children: <Widget>[
            Icon(
              Icons.pause_circle_outline_rounded,
              size: 14,
              color: p.textMuted,
            ),
            const SizedBox(width: StashTokens.space2),
            Expanded(
              child: Text(
                l.forYouLearningPaused,
                style: t.bodySmall?.copyWith(color: p.textMuted),
              ),
            ),
            TextButton(
              key: resumeKey,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 40),
                padding: const EdgeInsets.symmetric(
                  horizontal: StashTokens.space2,
                ),
              ),
              onPressed: () {
                final ForYouPaused paused = ref.read(
                  forYouPausedProvider.notifier,
                );
                paused.resume();
                showStashToast(
                  context,
                  message: l.forYouLearningResumed(
                    ForYouStrings.learning(l, paused.resumeStop),
                  ),
                );
              },
              child: Text(l.forYouResume),
            ),
          ],
        ),
      ),
    );
  }
}
