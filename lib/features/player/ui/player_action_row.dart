/// The player's action row (player mockup "Proposed blend" `.arow` and
/// `.pills`, D43): Like, Save (D104 4 D), O-count, Chapters (only with
/// markers, D27.3), Details and More. There is no Up next action: under the video
/// (portrait, tablet) the list already shows (D75.5); in fullscreen a
/// swipe up opens it (D80.1).
///
/// * Portrait and the embedded tablet layout: rounded pills on the page
///   under the video ([PlayerActionStyle.pill]).
/// * Fullscreen: plain white buttons with shadowed text on the video
///   ([PlayerActionStyle.onVideo]).
///
/// The order of each layout is one list ([playerPillOrder],
/// [playerFullscreenOrder]), so moving Like is a one-line change. Like
/// sits at the far right of the fullscreen row (owner leaning, D43: not
/// final; matches Feed and the fork).
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'player_tokens.dart';

/// One action of the row.
enum PlayerAction { like, save, oCount, chapters, details, more }

/// Order of the pills under the video (portrait, tablet).
const List<PlayerAction> playerPillOrder = <PlayerAction>[
  PlayerAction.like,
  PlayerAction.save,
  PlayerAction.oCount,
  PlayerAction.chapters,
  PlayerAction.details,
  PlayerAction.more,
];

/// Order of the fullscreen action row. Like last = far right.
const List<PlayerAction> playerFullscreenOrder = <PlayerAction>[
  PlayerAction.oCount,
  PlayerAction.chapters,
  PlayerAction.details,
  PlayerAction.save,
  PlayerAction.more,
  PlayerAction.like,
];

/// How the row is drawn.
enum PlayerActionStyle { pill, onVideo }

/// What the row shows and does. A null callback hides that action.
class PlayerActionData {
  const PlayerActionData({
    required this.liked,
    required this.oCount,
    this.oSaving = false,
    this.hasChapters = false,
    this.saved = false,
    this.onSave,
    this.onSaveMenu,
    this.onLike,
    this.onAddO,
    this.onChapters,
    this.onDetails,
    this.onMore,
  });

  final bool liked;
  final int oCount;
  final bool oSaving;

  /// The scene has markers (D27.3: no Chapters action otherwise).
  final bool hasChapters;

  /// The video is in a playlist (D104 4 D): the check icon and "Saved".
  final bool saved;

  /// Save: a tap saves to the last list, a long press ([onSaveMenu])
  /// opens "Save to…". A null [onSave] hides the action.
  final VoidCallback? onSave;
  final VoidCallback? onSaveMenu;
  final VoidCallback? onLike;
  final VoidCallback? onAddO;
  final VoidCallback? onChapters;
  final VoidCallback? onDetails;
  final VoidCallback? onMore;
}

/// The row of [order] in [style]. Pills scroll sideways when they do not
/// fit; the fullscreen row lays out at its natural width.
class PlayerActionRow extends StatelessWidget {
  const PlayerActionRow({
    super.key,
    required this.data,
    required this.order,
    required this.style,
    this.padding = EdgeInsets.zero,
  });

  final PlayerActionData data;
  final List<PlayerAction> order;
  final PlayerActionStyle style;
  final EdgeInsets padding;

  static const ValueKey<String> pillsKey = ValueKey<String>(
    'player-action-pills',
  );
  static const ValueKey<String> videoRowKey = ValueKey<String>(
    'player-action-row',
  );

  @override
  Widget build(BuildContext context) {
    final List<Widget> items = <Widget>[
      for (final PlayerAction a in order)
        if (_item(context, a) case final Widget w) w,
    ];
    final bool pill = style == PlayerActionStyle.pill;
    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < items.length; i++) ...<Widget>[
          if (i > 0 && pill) const SizedBox(width: StashTokens.space2),
          items[i],
        ],
      ],
    );
    if (!pill) {
      return Padding(key: videoRowKey, padding: padding, child: row);
    }
    return SingleChildScrollView(
      key: pillsKey,
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: row,
    );
  }

  /// Width the pills of [order] take (no padding), from the same geometry
  /// as [_PlayerActionButton]: a labelled face is 12 + 18 + 6 + label + 12
  /// dp, More's is 34 dp in a 48 dp target, 8 dp between. The tablet row
  /// folds Details, then Chapters, into More by it (D89 1b).
  static double pillsWidth(
    BuildContext context,
    PlayerActionData data,
    List<PlayerAction> order,
  ) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextStyle? style = Theme.of(context).textTheme.labelLarge;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    double w = 0;
    int n = 0;
    for (final PlayerAction a in order) {
      final (bool shown, String? label) = _pillOf(l, data, a);
      if (!shown) continue;
      double face = 2 * StashTokens.space2 + PlayerTokens.pillGlyph;
      if (label != null) {
        final TextPainter tp = TextPainter(
          text: TextSpan(text: label, style: style),
          maxLines: 1,
          textDirection: TextDirection.ltr,
          textScaler: scaler,
        )..layout();
        face =
            2 * PlayerTokens.pillPadding +
            PlayerTokens.pillGlyph +
            StashTokens.space1 * 1.5 +
            tp.width;
        tp.dispose();
      }
      w += face < StashTokens.minTouchTarget
          ? StashTokens.minTouchTarget
          : face;
      n++;
    }
    return n == 0 ? 0 : w + StashTokens.space2 * (n - 1);
  }

  /// [order] for a row [width] wide (padding included): Details, then
  /// Chapters, go into More while the pills don't fit (D89 1b tablet; D108
  /// phone). Their rows are in the More window.
  static List<PlayerAction> fitOrder(
    BuildContext context,
    PlayerActionData data,
    List<PlayerAction> order, {
    required double width,
  }) {
    List<PlayerAction> out = order;
    for (final PlayerAction fold in <PlayerAction>[
      PlayerAction.details,
      PlayerAction.chapters,
    ]) {
      if (pillsWidth(context, data, out) <= width) break;
      out = <PlayerAction>[
        for (final PlayerAction a in out)
          if (a != fold) a,
      ];
    }
    return out;
  }

  /// Whether [a] shows with [d], and its visible label (null: icon only).
  static (bool, String?) _pillOf(
    AppLocalizations l,
    PlayerActionData d,
    PlayerAction a,
  ) => switch (a) {
    PlayerAction.like => (d.onLike != null, l.feedLike),
    PlayerAction.save => (
      d.onSave != null,
      d.saved ? l.playlistSaved : l.playlistSave,
    ),
    PlayerAction.oCount => (d.onAddO != null, '${d.oCount}'),
    PlayerAction.chapters => (
      d.hasChapters && d.onChapters != null,
      l.playerChapters,
    ),
    PlayerAction.details => (d.onDetails != null, l.playerSceneDetails),
    PlayerAction.more => (d.onMore != null, null),
  };

  Widget? _item(BuildContext context, PlayerAction a) {
    final AppLocalizations l = AppLocalizations.of(context);
    final PlayerActionData d = data;
    switch (a) {
      case PlayerAction.like:
        if (d.onLike == null) return null;
        return _PlayerActionButton(
          key: const ValueKey<String>('player-like'),
          style: style,
          icon: d.liked
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          label: l.feedLike,
          semanticLabel: d.liked ? l.feedUnlike : l.feedLike,
          toggled: d.liked,
          liked: d.liked,
          onTap: () {
            StashHaptics.light();
            d.onLike!();
          },
        );
      case PlayerAction.save:
        if (d.onSave == null) return null;
        return _PlayerActionButton(
          key: const ValueKey<String>('player-save'),
          style: style,
          icon: d.saved
              ? Icons.playlist_add_check_rounded
              : Icons.playlist_add_rounded,
          label: d.saved ? l.playlistSaved : l.playlistSave,
          semanticHint: l.playlistSaveHint,
          toggled: d.saved,
          onLongPress: d.onSaveMenu,
          onTap: () {
            StashHaptics.light();
            d.onSave!();
          },
        );
      case PlayerAction.oCount:
        if (d.onAddO == null) return null;
        return _PlayerActionButton(
          key: const ValueKey<String>('player-add-o'),
          style: style,
          icon: Icons.water_drop_outlined,
          label: '${d.oCount}',
          labelKey: const ValueKey<String>('player-o-count'),
          semanticLabel: '${l.playerAddO}, ${l.playerOCount(d.oCount)}',
          onTap: d.oSaving ? null : d.onAddO,
        );
      case PlayerAction.chapters:
        if (!d.hasChapters || d.onChapters == null) return null;
        return _PlayerActionButton(
          key: const ValueKey<String>('player-chapters-action'),
          style: style,
          icon: Icons.format_list_bulleted_rounded,
          label: l.playerChapters,
          onTap: d.onChapters,
        );
      case PlayerAction.details:
        if (d.onDetails == null) return null;
        return _PlayerActionButton(
          key: const ValueKey<String>('player-details-action'),
          style: style,
          icon: Icons.info_outline_rounded,
          label: l.playerSceneDetails,
          onTap: d.onDetails,
        );
      case PlayerAction.more:
        if (d.onMore == null) return null;
        return _PlayerActionButton(
          key: const ValueKey<String>('player-more'),
          style: style,
          icon: Icons.more_horiz_rounded,
          semanticLabel: l.playerMore,
          onTap: d.onMore,
        );
    }
  }
}

class _PlayerActionButton extends StatelessWidget {
  const _PlayerActionButton({
    super.key,
    required this.style,
    required this.icon,
    required this.onTap,
    this.onLongPress,
    this.semanticHint,
    this.label,
    this.labelKey,
    this.semanticLabel,
    this.toggled,
    this.liked = false,
  });

  final PlayerActionStyle style;
  final IconData icon;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticHint;

  /// Visible text (null: icon only).
  final String? label;
  final Key? labelKey;

  /// Announced label (defaults to [label]).
  final String? semanticLabel;
  final bool? toggled;

  /// Liked: the like color, never the accent (D40).
  final bool liked;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final bool pill = style == PlayerActionStyle.pill;
    final List<Shadow>? shadows = pill
        ? null
        : <Shadow>[
            Shadow(
              color: p.mediaShadow,
              blurRadius: StashTokens.mediaShadowBlur * 2,
            ),
          ];
    // On the video the ink is the fixed on-media white; the pills sit on
    // the page, so they keep the theme's text colour.
    final Color ink = liked ? p.like : (pill ? p.textPrimary : p.mediaInk);
    final Widget glyph = AnimatedSwitcher(
      duration: StashMotion.of(context, StashTokens.durMicro),
      switchInCurve: StashTokens.easeSheet,
      switchOutCurve: StashTokens.easeOut,
      transitionBuilder: (Widget child, Animation<double> a) => FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.75, end: 1).animate(a),
          child: child,
        ),
      ),
      child: Icon(
        icon,
        key: ValueKey<IconData>(icon),
        size: pill ? PlayerTokens.pillGlyph : StashTokens.iconSm,
        color: ink,
        shadows: shadows,
      ),
    );
    final String? text = label;
    final Widget content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: pill
            ? (text == null ? StashTokens.space2 : PlayerTokens.pillPadding)
            : (text == null ? StashTokens.space3 : StashTokens.space4),
        // Large text: the face grows around its label (min 32 dp).
        vertical: pill ? StashTokens.space1 : 0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          glyph,
          if (text != null) ...<Widget>[
            SizedBox(
              width: pill ? StashTokens.space1 * 1.5 : StashTokens.space2,
            ),
            Text(
              text,
              key: labelKey,
              maxLines: 1,
              style: t.labelLarge?.copyWith(color: ink, shadows: shadows),
            ),
          ],
        ],
      ),
    );
    return StashPressable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticHint: semanticHint,
      semanticLabel: semanticLabel ?? text,
      toggled: toggled,
      excludeSemantics: true,
      tooltip: text == null ? semanticLabel : null,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.minTouchTarget / 2),
      ),
      minTarget: const Size.square(StashTokens.minTouchTarget),
      // Pills: a 32 dp face (YouTube, D52.7) inside the 48 dp target; it
      // grows with large text rather than clip the label (dd-r1 F4).
      child: ConstrainedBox(
        constraints: pill
            ? const BoxConstraints(minHeight: PlayerTokens.pillHeight)
            : const BoxConstraints(minHeight: StashTokens.minTouchTarget),
        child: DecoratedBox(
          key: pill ? const ValueKey<String>('player-pill-face') : null,
          decoration: BoxDecoration(
            color: pill ? p.fill : null,
            borderRadius: const BorderRadius.all(
              Radius.circular(StashTokens.minTouchTarget / 2),
            ),
          ),
          child: Center(widthFactor: 1, heightFactor: 1, child: content),
        ),
      ),
    );
  }
}
