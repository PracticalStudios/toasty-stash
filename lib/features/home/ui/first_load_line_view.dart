/// D195: the slim first-load line under the Home header, above the chips,
/// on every Home chip: "12,400 of 500,000 videos" (then galleries) over a
/// thin determinate bar while the first library copy runs, then "Your
/// library is ready · For you is now personalized" for about 5 s. The
/// owner's explicit exception to D189 (no loading text). The bar never
/// animates on its own (no indeterminate sweep): a running animation
/// would hold the build back (`feedYieldToUi` waits for an idle UI).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart' show StashPalette;
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../browse/ui/browse_strings.dart' show BrowseStrings;
import '../../feed/index/feed_index_sync.dart' show FeedBuildProgress;
import '../../feed/work/feed_background_build.dart';
import '../../foryou/state/foryou_plain_pick.dart' show forYouHomePlainProvider;
import '../state/first_load_line.dart';

class FirstLoadLineView extends ConsumerWidget {
  const FirstLoadLineView({super.key});

  static const Key lineKey = ValueKey<String>('home-first-load');
  static const Key barKey = ValueKey<String>('home-first-load-bar');
  static const Key readyKey = ValueKey<String>('home-first-load-ready');

  static const double _fontSize = 12;
  static const double _lineHeight = 1.4;
  static const double _bar = 3;

  /// Height of the line when [visible] (0 otherwise): the label, the bar
  /// and the space around them. The list below starts that much lower.
  static double heightOf(BuildContext context, bool visible) {
    if (!visible) return 0;
    return StashTokens.space1 +
        _textHeight(context) +
        StashTokens.space1 +
        _bar;
  }

  /// The label's box, whole pixels (a fraction short made the column
  /// overflow by 0.2 px).
  static double _textHeight(BuildContext context) =>
      (MediaQuery.textScalerOf(context).scale(_fontSize) * _lineHeight)
          .ceilToDouble();

  /// The label of [p], or null while the server's size is not known yet
  /// (the bar shows alone then).
  static String? label(AppLocalizations l, FeedIndexProgress p) {
    final FeedLibrarySize? size = p.library;
    if (size == null) return null;
    final FeedBuildProgress? pass = p.pass;
    final bool galleries = pass?.galleries ?? false;
    final int total = galleries ? size.galleries : size.scenes;
    final int done = math.min(pass?.done ?? 0, total);
    final String d = BrowseStrings.number(l, done);
    final String t = BrowseStrings.number(l, total);
    return galleries
        ? l.homeFirstLoadGalleries(total, d, t)
        : l.homeFirstLoadVideos(total, d, t);
  }

  /// Share of the current pass done (0 while the size is unknown).
  static double fraction(FeedIndexProgress p) {
    final FeedLibrarySize? size = p.library;
    if (size == null) return 0;
    final FeedBuildProgress? pass = p.pass;
    final bool galleries = pass?.galleries ?? false;
    final int total = galleries ? size.galleries : size.scenes;
    if (total <= 0) return galleries ? 1 : 0;
    return ((pass?.done ?? 0) / total).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FirstLoadLine line = ref.watch(firstLoadLineProvider);
    if (!line.visible) return const SizedBox.shrink();
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final double width = MediaQuery.sizeOf(context).width;
    final double gutter = StashTokens.contentGutter(width);
    final FeedIndexProgress? progress = line.progress;
    final String? text = progress == null
        ? l.homeFirstLoadReady
        : label(l, progress);
    final TextStyle style = TextStyle(
      fontSize: _fontSize,
      height: _lineHeight,
      color: p.textMuted,
    );
    return SizedBox(
      key: lineKey,
      height: heightOf(context, true),
      child: Padding(
        padding: EdgeInsets.fromLTRB(gutter, StashTokens.space1, gutter, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              height: _textHeight(context),
              // While the bar shows, its own label (and value) is what a
              // screen reader hears, once (review r1 N2).
              child: Semantics(
                liveRegion: progress == null,
                excludeSemantics: progress != null,
                child: Text(
                  text ?? '',
                  key: progress == null ? readyKey : null,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(height: StashTokens.space1),
            if (progress != null)
              ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(99)),
                child: LinearProgressIndicator(
                  key: barKey,
                  value: fraction(progress),
                  minHeight: _bar,
                  color: p.action,
                  backgroundColor: p.outlineVariant,
                  semanticsLabel: text,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// D195 Q3 A: "Not personalized yet" at the top of Home's For you exactly
/// when Home's latest page is a plain pick ([forYouHomePlainProvider], the
/// same decision the page used). Scrolls away with the list, like the
/// paused line (D77). When the first copy finishes, its text goes at once
/// (the header then says For you is personalized) but its space stays
/// through the "ready" moment and collapses together with the line: the
/// cards shift once (review r1 B3).
class ForYouNotPersonalizedLine extends ConsumerWidget {
  const ForYouNotPersonalizedLine({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  static const Key lineKey = ValueKey<String>('foryou-not-personalized');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool plain = ref.watch(forYouHomePlainProvider);
    final (bool ready, bool done) = ref.watch(
      firstLoadLineProvider.select((FirstLoadLine s) => (s.ready, s.copyDone)),
    );
    if (!plain || (done && !ready)) return const SizedBox.shrink();
    final StashPalette p = StashPalette.of(context);
    return Padding(
      key: lineKey,
      padding: padding,
      child: Visibility(
        visible: !ready,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: Text(
          AppLocalizations.of(context).homeForYouNotPersonalized,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: p.textMuted),
        ),
      ),
    );
  }
}
