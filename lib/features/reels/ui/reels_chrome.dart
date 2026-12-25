/// Reels chrome drawn over the video, in the owner's pick B3 (D51.2,
/// `mockups/reels/round2.html`): a top row with the speaker at the start
/// and a labelled Filter control at the end, the compact 48 dp info row
/// straight on the video over a short scrim (title, then "performer ·
/// studio · date"; Like on the right), the paused glyph and the "2×"
/// label. Text on video is plain white with the web UI's shadow, never a
/// box behind it (D18).
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// Reels colors and sizes over the always-dark video (the mockup's
/// values). On-media colors stay the same in every theme; the sheets use
/// the app theme.
abstract final class ReelsLook {
  static const Color onMedia = Color(0xFFFFFFFF);
  static const Color background = Color(0xFF000000);

  /// On-media pills: black at 60 % (the app's media pill).
  static const Color pill = Color(0x99000000);

  /// Pill outlines: white at 16 % (volume) and 22 % (Filter).
  static const Color pillBorder = Color(0x29FFFFFF);
  static const Color filterBorder = Color(0x38FFFFFF);

  /// "performer · studio · date": white at 72 %.
  static const Color metaText = Color(0xB8FFFFFF);

  /// The expand chevron beside the title: white at 80 %.
  static const Color chevron = Color(0xCCFFFFFF);

  /// Bottom scrim: transparent to black at 62 %.
  static const Color scrimEnd = Color(0x9E000000);

  /// Top scrim (D85.3, mockup D84.10 A): black at 45 % to transparent,
  /// over the status bar and the top row.
  static const Color topScrimStart = Color(0x73000000);
  static const double topScrim = 110;

  /// Scrub track: white at 28 %.
  static const Color track = Color(0x47FFFFFF);

  /// Time bubble: black at 70 %.
  static const Color bubble = Color(0xB3000000);

  /// Thumb and preview shadow.
  static const Color shadow = Color(0x99000000);

  /// Heart burst shadow: black at 35 %.
  static const Color heartShadow = Color(0x59000000);

  /// Side gutter of the info row's text (`14 dp`); the row's end keeps
  /// 2 dp so the 48 dp Like target sits at the edge.
  static const double gutter = 14;
  static const double infoEndPad = 2;

  /// Top row: 6 dp from the sides, 4 dp below the safe top; 48 dp tall.
  static const double topSide = 6;
  static const double topTop = 4;

  /// On-media pills are 40 dp tall inside 48 dp touch areas.
  static const double pillHeight = 40;

  /// The mute speaker: the pill's width and height, and its icon.
  static const double speaker = 40;
  static const double speakerIcon = 22;

  /// Filter control: 20 dp icon, 14 sp semibold label, 7 dp dot, 18 dp
  /// chevron.
  static const double filterIcon = 20;
  static const double filterText = 14;
  static const double filterDot = 7;
  static const double filterChevron = 18;
  static const double filterMaxLabel = 160;

  /// Info row: 48 dp; title 15 sp / 20 dp line, meta 12.5 sp / 16 dp.
  static const double infoRow = 48;
  static const double titleSize = 15;
  static const double titleLine = 20;
  static const double metaSize = 12.5;
  static const double metaLine = 16;
  static const double chevronSize = 18;

  /// Wide windows: the row's text keeps a readable width (mockup tablet
  /// frame); the Like still sits at the screen's end edge (D52.9).
  static const double infoMaxWidth = 640;
  static const double infoTextMaxWidth =
      infoMaxWidth - gutter - infoEndPad - StashTokens.minTouchTarget;

  /// Bottom scrim height (mockup B3 `.grad`).
  static const double scrim = 150;

  /// D263: with the info row gone, a low scrim stays under the progress
  /// line ([scrimEnd], the bottom scrim's own shade); with the top row
  /// gone and the picture filling the screen, one stays behind the clock
  /// ([topScrimStart]), down to this far under the status bar.
  static const double lowScrim = 64;
  static const double clockScrimTail = 24;

  /// "2×" label: 16 dp under the top row (68 dp below the safe top).
  static const double speedTop = 68;
  static const Duration speedFade = Duration(milliseconds: 150);

  /// Double tap (D71.9): the video splits into this many equal zones; the
  /// outer ones seek, the middle one likes.
  static const int doubleTapZones = 3;

  /// Chrome fade while scrubbing or at 2x.
  static const Duration chromeFade = Duration(milliseconds: 180);

  /// Mockup easing `cubic-bezier(0, 0, .2, 1)`.
  static const Cubic ease = Cubic(0, 0, 0.2, 1);

  /// Web UI text shadow `0 0 3px #000` (D18).
  static const List<Shadow> textShadow = <Shadow>[
    Shadow(
      color: StashTokens.mediaShadow,
      blurRadius: StashTokens.mediaShadowBlur,
    ),
  ];
}

/// Fades chrome out (and makes it untouchable and silent) while [visible]
/// is false.
class ReelsChromeFade extends StatelessWidget {
  const ReelsChromeFade({
    super.key,
    required this.name,
    required this.visible,
    required this.child,
    this.fadeOut,
  });

  /// D263: how long the controls take to leave on their own, at an even
  /// pace; null: the quick fade of a hold or a drag.
  final Duration? fadeOut;

  /// Key of the fade (tests read its opacity).
  final String name;
  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !visible,
    child: ExcludeSemantics(
      excluding: !visible,
      child: AnimatedOpacity(
        key: ValueKey<String>(name),
        opacity: visible ? 1 : 0,
        duration: StashMotion.of(
          context,
          visible ? ReelsLook.chromeFade : fadeOut ?? ReelsLook.chromeFade,
        ),
        curve: visible || fadeOut == null ? ReelsLook.ease : Curves.linear,
        child: child,
      ),
    ),
  );
}

/// One of the two top-end pills (D60.4): the "Sort by ▾" and "Filter ▾"
/// controls, a 40 dp black-60 % pill with a thin outline, a leading icon,
/// the label and a small chevron; the Filter pill shows the active saved
/// filter's name (or "Filter" for all scenes) and a blue dot while a
/// filter is on. Linked to its anchored window through [link].
class ReelsMenuPill extends StatelessWidget {
  const ReelsMenuPill({
    super.key,
    required this.link,
    required this.icon,
    required this.label,
    required this.active,
    required this.semanticLabel,
    required this.onTap,
    this.open = false,
    this.anchorKey,
  });

  /// Lets the window read where the pill is (kept on screen).
  final GlobalKey? anchorKey;

  /// Its window is open (TalkBack reads "expanded").
  final bool open;

  /// The pill is the anchor of its window (a [CompositedTransformTarget]).
  final LayerLink link;
  final IconData icon;
  final String label;
  final bool active;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color dot = Theme.of(context).colorScheme.primary;
    return CompositedTransformTarget(
      key: anchorKey,
      link: link,
      child: StashPressable(
        onTap: onTap,
        semanticLabel: semanticLabel,
        excludeSemantics: true,
        expanded: open,
        tooltip: semanticLabel,
        borderRadius: const BorderRadius.all(
          Radius.circular(ReelsLook.pillHeight / 2),
        ),
        child: Container(
          height: ReelsLook.pillHeight,
          padding: const EdgeInsetsDirectional.fromSTEB(10, 0, 8, 0),
          decoration: BoxDecoration(
            color: ReelsLook.pill,
            borderRadius: BorderRadius.circular(ReelsLook.pillHeight / 2),
            border: Border.all(color: ReelsLook.filterBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: ReelsLook.filterIcon, color: ReelsLook.onMedia),
              const SizedBox(width: 6),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: ReelsLook.filterMaxLabel,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ReelsLook.onMedia,
                      fontSize: ReelsLook.filterText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (active) ...<Widget>[
                const SizedBox(width: 6),
                DecoratedBox(
                  key: const ValueKey<String>('reels-filter-dot'),
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                  child: const SizedBox.square(dimension: ReelsLook.filterDot),
                ),
              ],
              const SizedBox(width: 2),
              const Icon(
                Icons.keyboard_arrow_down,
                size: ReelsLook.filterChevron,
                color: ReelsLook.chevron,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The compact info row (B3): 48 dp, straight on the video. The text part
/// is one control that expands the Details sheet (its text capped at
/// [ReelsLook.infoTextMaxWidth]); [like] sits at the row's end, which is
/// the screen's end edge (D52.9).
class ReelsInfoRow extends StatelessWidget {
  const ReelsInfoRow({
    super.key,
    required this.sceneId,
    required this.title,
    required this.meta,
    required this.semanticLabel,
    required this.onTap,
    required this.like,
    this.save,
  });

  final String? sceneId;

  /// The title; null while the card is not resolved yet, and a title bar
  /// stands in for it (D212: no fallback words on the media).
  final String? title;

  /// "performer · studio · date" (parts that exist).
  final String meta;
  final String semanticLabel;
  final VoidCallback? onTap;
  final Widget like;

  /// The Save button (D104 4 D), left of [like]; null shows none.
  final Widget? save;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return ConstrainedBox(
      key: const ValueKey<String>('reels-info-row'),
      constraints: const BoxConstraints(minHeight: ReelsLook.infoRow),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: ReelsLook.gutter,
          end: ReelsLook.infoEndPad,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: StashPressable(
                key: const ValueKey<String>('reels-info-tap'),
                onTap: onTap,
                semanticLabel: semanticLabel,
                semanticHint: l.reelsDetailsHint,
                excludeSemantics: true,
                showStateLayer: false,
                pressScale: 1,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: ReelsLook.infoTextMaxWidth,
                    ),
                    child: Column(
                      key: ValueKey<String?>('reels-meta-$sceneId'),
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Flexible(
                              child: title == null
                                  ? const SkeletonBox(
                                      key: ValueKey<String>(
                                        'reels-meta-title-skeleton',
                                      ),
                                      width: ReelsLook.infoTextMaxWidth * 0.6,
                                      height: ReelsLook.titleLine,
                                    )
                                  : Text(
                                      title!,
                                      key: const ValueKey<String>(
                                        'reels-meta-title',
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: ReelsLook.onMedia,
                                        fontSize: ReelsLook.titleSize,
                                        height:
                                            ReelsLook.titleLine /
                                            ReelsLook.titleSize,
                                        fontWeight: FontWeight.w600,
                                        shadows: ReelsLook.textShadow,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: StashTokens.space1),
                            const Icon(
                              Icons.keyboard_arrow_up,
                              size: ReelsLook.chevronSize,
                              color: ReelsLook.chevron,
                              shadows: ReelsLook.textShadow,
                            ),
                          ],
                        ),
                        if (meta.isNotEmpty)
                          Text(
                            meta,
                            key: const ValueKey<String>('reels-meta-line'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ReelsLook.metaText,
                              fontSize: ReelsLook.metaSize,
                              height: ReelsLook.metaLine / ReelsLook.metaSize,
                              shadows: ReelsLook.textShadow,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ?save,
            like,
          ],
        ),
      ),
    );
  }
}

/// The top scrim the status bar and the top row sit on (D85.3, mockup
/// D84.10 A): black at 45 % to transparent, 110 dp tall, behind the
/// system-inset area too.
class ReelsTopScrim extends StatelessWidget {
  const ReelsTopScrim({super.key});

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: SizedBox(
      height: ReelsLook.topScrim,
      child: DecoratedBox(
        key: ValueKey<String>('reels-top-scrim-grad'),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[ReelsLook.topScrimStart, Colors.transparent],
          ),
        ),
      ),
    ),
  );
}

/// The short bottom scrim the info row sits on (B3 `.grad`): transparent
/// to black at 62 %, 150 dp tall. Not a box behind the text (D18).
class ReelsScrim extends StatelessWidget {
  const ReelsScrim({super.key});

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: SizedBox(
      height: ReelsLook.scrim,
      child: DecoratedBox(
        key: ValueKey<String>('reels-scrim'),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Colors.transparent, ReelsLook.scrimEnd],
          ),
        ),
      ),
    ),
  );
}

/// D263: a shade that stays where the controls left: black fading from
/// [top] to [bottom] over [height].
class ReelsKeptScrim extends StatelessWidget {
  const ReelsKeptScrim({
    super.key,
    required this.height,
    required this.top,
    required this.bottom,
  });

  final double height;
  final Color top;
  final Color bottom;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[top, bottom],
          ),
        ),
      ),
    ),
  );
}

/// The small "2×" label shown while a finger holds the video (mockup
/// `.speed`): a black-60 % pill near the top, centered.
class ReelsSpeedLabel extends StatelessWidget {
  const ReelsSpeedLabel({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final Duration d = StashMotion.of(context, ReelsLook.speedFade);
    return IgnorePointer(
      child: Semantics(
        liveRegion: visible,
        label: visible ? l.reelsSpeedTwoX : null,
        excludeSemantics: true,
        child: AnimatedSlide(
          offset: visible ? Offset.zero : const Offset(0, -0.2),
          duration: d,
          curve: ReelsLook.ease,
          child: AnimatedOpacity(
            key: const ValueKey<String>('reels-speed-label'),
            opacity: visible ? 1 : 0,
            duration: d,
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 12, 6),
              decoration: BoxDecoration(
                color: ReelsLook.pill,
                borderRadius: BorderRadius.circular(StashTokens.radiusLg),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.fast_forward_rounded,
                    size: 18,
                    color: ReelsLook.onMedia,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l.reelsSpeedLabel,
                    style: const TextStyle(
                      color: ReelsLook.onMedia,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
