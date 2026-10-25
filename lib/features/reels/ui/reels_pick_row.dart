/// A row of the Performers, Studios, Groups and Tags kinds of the Reels
/// picker page (D229; `mockups/decisions/reels-filter-fit.html` Q1 B): a
/// round initial (ringed while the row is picked), the name, and a round
/// tick at the end while it is picked. Browse, Feed and Search keep the
/// shared checkbox row of the browse picker.
///
/// When the entity has a real picture (an [image], which is null for a
/// missing one and for Stash's generated default) it fills the circle, fading in over the initial; the
/// initial stays while it loads, when it fails, and when there is none.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart';

class ReelsPickRow extends StatelessWidget {
  const ReelsPickRow({
    super.key,
    required this.name,
    required this.picked,
    required this.onTap,
    this.image,
    this.line,
  });

  /// The small line under the name ("12 scenes", D253 prototype); none
  /// when null.
  final String? line;

  final String name;

  /// The entity's picture ([SessionImageLoader.provider] of its URL, which
  /// is null for no URL and for Stash's generated default): null shows the
  /// initial alone.
  final ImageProvider<Object>? image;

  /// The fade of a picture that arrives after the row is shown.
  static const Duration fadeDuration = Duration(milliseconds: 180);
  final bool picked;
  final VoidCallback onTap;

  /// One row is at least this tall (the Saved rows next door are too).
  static const double minHeight = 56;

  /// Diameter of the round initial, and of the tick.
  static const double initialSize = 32;
  static const double tickSize = 24;

  /// The letter in the circle: the first character of [name] as the
  /// reader sees it (an emoji or an accented letter is one character),
  /// uppercase where the script has one; empty for an empty name.
  static String initial(String name) {
    final String trimmed = name.trim();
    return trimmed.isEmpty ? '' : trimmed.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final ThemeData theme = Theme.of(context);
    final Color accent = theme.colorScheme.primary;
    final String letter = initial(name);
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    // A ticked choice among several: TalkBack reads a checkbox.
    return Semantics(
      container: true,
      checked: picked,
      label: name,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StashTokens.space4,
              vertical: StashTokens.space2,
            ),
            child: Row(
              children: <Widget>[
                Container(
                  key: const ValueKey<String>('reels-pick-initial'),
                  width: initialSize,
                  height: initialSize,
                  alignment: Alignment.center,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.fillStrong,
                  ),
                  // The ring is drawn over the fill: the circle keeps its
                  // size when the row is picked.
                  foregroundDecoration: picked
                      ? BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: accent, width: 2),
                        )
                      : null,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.all(6),
                        child: Center(
                          child: letter.isEmpty
                              // A name with nothing to show: a neutral mark.
                              ? Icon(
                                  Icons.remove_rounded,
                                  size: 16,
                                  color: p.textMuted,
                                )
                              // Scaled down to fit: a wide character, a
                              // letter whose capital is two letters, or
                              // large text stay inside the circle.
                              : FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    letter,
                                    maxLines: 1,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: p.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      if (image case final ImageProvider<Object> shown)
                        // Decoded at the circle's size, not the file's.
                        // On an error nothing is drawn: the initial shows.
                        StashPicture(
                          key: const ValueKey<String>('reels-pick-image'),
                          // A row given another entity never keeps the old picture.
                          gaplessPlayback: false,
                          image: ResizeImage(
                            shown,
                            width: (initialSize * dpr).ceil(),
                          ),
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          frameBuilder:
                              (
                                BuildContext c,
                                Widget img,
                                int? frame,
                                bool sync,
                              ) => AnimatedOpacity(
                                opacity: sync || frame != null ? 1 : 0,
                                duration:
                                    MediaQuery.disableAnimationsOf(c) || sync
                                    ? Duration.zero
                                    : fadeDuration,
                                child: img,
                              ),
                          failure: (BuildContext c) => const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: StashTokens.space3),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge,
                      ),
                      if (line case final String l)
                        Text(
                          l,
                          key: const ValueKey<String>('reels-pick-line'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: p.textTertiary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: StashTokens.space3),
                // The tick's place is kept while the row is not picked:
                // the name does not move when it is ticked.
                SizedBox.square(
                  dimension: tickSize,
                  child: picked
                      ? DecoratedBox(
                          key: const ValueKey<String>('reels-pick-tick'),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: theme.colorScheme.onPrimary,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
