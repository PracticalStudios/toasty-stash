/// A scene card of the Feed (FEED-PORT-SPEC §15, D18, D26, D28, D36.4):
/// the header on top (the YouTube style block with the title, then the
/// link chips — the add-on's and the fork's `FeedHeader` place), the
/// 16:9 frame with the poster best-fitted (D28.5) and X-style inline
/// playback (O-F27, O-F25), and under it the reactions. A Feed video has
/// two modes only: inline here, or full screen in the app's player with
/// the Feed queue (no theater).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_strings.dart';
import '../../player/service/player_service.dart';
import '../../player/ui/first_frame_gate.dart';
import '../domain/feed_info_format.dart';
import '../domain/feed_items.dart';
import '../engine/feed_models.dart' show NamedRef;
import '../state/feed_controller.dart';
import '../state/feed_previews.dart';
import 'feed_card_parts.dart';
import 'feed_media_controls.dart'
    show feedMediaShadow, feedMarkers, FeedMediaButton;
import 'feed_player_state.dart';
import 'feed_play.dart';

part 'feed_scene_overlays.dart';

/// Gives cards the screen's preview players.
///
/// Dependents are told only when the previews object itself changes, not
/// on every change inside it: each card listens to the previews and
/// rebuilds only when its own part changed (O-F17; with an
/// `InheritedNotifier` every change of the playing card rebuilt every
/// built card's media, ~125 widget builds per card).
class FeedPreviewsScope extends InheritedWidget {
  const FeedPreviewsScope({
    super.key,
    required this.previews,
    required super.child,
  });

  final FeedPreviews previews;

  static FeedPreviews? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FeedPreviewsScope>()?.previews;

  @override
  bool updateShouldNotify(FeedPreviewsScope oldWidget) =>
      !identical(previews, oldWidget.previews);
}

class FeedSceneCard extends ConsumerStatefulWidget {
  const FeedSceneCard({super.key, required this.item, required this.sort});

  final FeedItem item;
  final FeedSort sort;

  @override
  ConsumerState<FeedSceneCard> createState() => _FeedSceneCardState();
}

class _FeedSceneCardState extends ConsumerState<FeedSceneCard> {
  /// The card's media, whose full-screen open the header shares (D171).
  final GlobalKey<_FeedSceneMediaState> _media =
      GlobalKey<_FeedSceneMediaState>();

  /// O-F21 / D171 / D205: a tap on the header does exactly what a tap on
  /// the video does: the full screen, growing out of the frame with the
  /// live player handed over.
  void _open() {
    final _FeedSceneMediaState? media = _media.currentState;
    if (media != null) {
      media.tapLikeVideo();
      return;
    }
    // No media state (not laid out): the plain open at the preview's spot.
    final Duration? at = context
        .getInheritedWidgetOfExactType<FeedPreviewsScope>()
        ?.previews
        .slotOf(widget.item.key)
        ?.service
        .state
        .value
        .position;
    playFeedScene(context, ref, widget.item, at: at);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      FeedCardHeader(
        item: widget.item,
        sort: widget.sort,
        onOpen: _open,
        // Like the video: a tap opens the full screen (D205).
        openHint: AppLocalizations.of(context).sceneCardPlayHint,
      ),
      AspectRatio(
        aspectRatio: MediaCardMetrics.aspect,
        child: FeedSceneMedia(key: _media, item: widget.item),
      ),
      FeedCardFooter(item: widget.item),
    ],
  );
}

/// Top of a card (D36.4; add-on `CardHeader.tsx`, fork `FeedHeader`):
/// the title block, then the studio / performer / tag links.
///
/// O-F21: a tap anywhere on the header opens the media ([onOpen]: the
/// player with the Feed queue, or the gallery theater), as a tap on the
/// media does; the performer picture, the link chips and the "⋮" keep
/// their own actions (they sit above this tap area and win the tap). A
/// long press opens the item's page.
class FeedCardHeader extends ConsumerWidget {
  const FeedCardHeader({
    super.key,
    required this.item,
    required this.sort,
    this.onOpen,
    this.openHint,
  });

  final FeedItem item;
  final FeedSort sort;

  /// Opens the media; null = the header only links the title to the page.
  final VoidCallback? onOpen;

  /// Screen-reader hint of [onOpen] (announced on the title).
  final String? openHint;

  /// Key of the header's tap area of [item].
  static Key tapAreaKey(FeedItem item) =>
      ValueKey<String>('feed-header-tap-${item.key}');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Widget header = Padding(
      key: ValueKey<String>('feed-header-${item.key}'),
      padding: const EdgeInsetsDirectional.only(
        bottom: StashTokens.cardMetaGap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FeedCardMeta(
            item: item,
            sort: sort,
            onOpen: onOpen,
            openHint: openHint,
          ),
        ],
      ),
    );
    final VoidCallback? open = onOpen;
    if (open == null) return header;
    // The title carries the screen-reader action; this area is for touch.
    return GestureDetector(
      key: tapAreaKey(item),
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: open,
      onLongPress: () => openFeedPage(
        ref,
        item.isScene ? BrowseKind.scene : BrowseKind.gallery,
        item.id,
        item.post.title,
      ),
      child: header,
    );
  }
}

/// Under the media: the reactions at the end of the row.
class FeedCardFooter extends StatelessWidget {
  const FeedCardFooter({super.key, required this.item, this.center});

  final FeedItem item;

  /// Extra control before the reactions (a gallery's image count).
  final Widget? center;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(top: StashTokens.space1),
    child: Row(
      children: <Widget>[
        const Spacer(),
        ?center,
        FeedReactions(item: item),
      ],
    ),
  );
}

/// The media frame of a scene card: X/Twitter-style inline playback
/// (owner finding O-F27). The card most in view plays muted inline and
/// pauses when scrolled away ([FeedPreviews]).
///
/// * Idle (not the playing card): the poster with the Stash web text
///   (D18). No play glyph.
/// * Loading: the poster stays; a small buffering ring appears only after
///   300 ms and fades out as the first frame crossfades in (O-F25).
/// * Playing muted: the video, the time left at the bottom start, a small
///   mute toggle at the bottom end, the progress along the bottom edge.
/// * A tap on the video opens it in the app's full-screen player at once,
///   muted or with sound (D66.10, D205, like X; Back returns here). The
///   mute toggle turns the sound on inline. No double tap on the card
///   (D205 note: no 300 ms wait before the open); seeking is done in the
///   full-screen player.
class FeedSceneMedia extends ConsumerStatefulWidget {
  const FeedSceneMedia({super.key, required this.item});

  final FeedItem item;

  @override
  ConsumerState<FeedSceneMedia> createState() => _FeedSceneMediaState();
}

class _FeedSceneMediaState extends ConsumerState<FeedSceneMedia> {
  /// The previews listened to, and this card's part of them as last
  /// built: a change elsewhere (another card's slot) does not rebuild it.
  FeedPreviews? _pv;
  Object? _seen;

  /// Everything [build] reads from the previews for this card.
  Object? _part(FeedPreviews? pv) {
    if (pv == null) return null;
    final String key = widget.item.key;
    final FeedPreviewSlot? slot = pv.slotOf(key);
    return (
      pv.current == key,
      slot,
      slot?.muted,
      slot?.failed,
      slot?.userPaused,
      slot?.detail,
      pv.handedSlotOf(key),
    );
  }

  void _onPreviews() {
    if (!mounted) return;
    final Object? part = _part(_pv);
    if (part != _seen) setState(() => _seen = part);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final FeedPreviews? pv = FeedPreviewsScope.of(context);
    if (!identical(pv, _pv)) {
      _pv?.removeListener(_onPreviews);
      _pv = pv;
      pv?.addListener(_onPreviews);
    }
  }

  @override
  void dispose() {
    _pv?.removeListener(_onPreviews);
    super.dispose();
  }

  /// D66.10 / D205: every tap opens the full screen.
  void _tap(FeedPreviews pv) => _openFullScreen(pv, pv.slotOf(widget.item.key));

  /// The header's tap (D171, D205): exactly the video's tap handler (the
  /// full screen in every state). Like the video, it does nothing while
  /// the previews scope is missing.
  void tapLikeVideo() {
    final FeedPreviews? pv = _pv;
    if (pv != null) _tap(pv);
  }

  /// D66.10: straight into the full-screen player, where the preview is,
  /// growing out of this frame with the preview's scene and its live
  /// player (D71.5), from the preview's position.
  void _openFullScreen(FeedPreviews? pv, FeedPreviewSlot? slot) {
    playFeedScene(
      context,
      ref,
      widget.item,
      at: slot?.service.state.value.position,
      thumbnail: context,
      detail: slot?.detail,
      previews: pv,
    );
  }

  /// D206: the mute button toggles the sound and resumes a paused card.
  Future<void> _toggleMute(FeedPreviews pv, FeedPreviewSlot slot) async {
    final bool unmuted = await pv.toggleSound(slot.key);
    if (unmuted && mounted) {
      ref.read(feedControllerProvider.notifier).cardPlayed(slot.key);
    }
  }

  @override
  Widget build(BuildContext context) {
    final FeedPreviews? pv = _pv;
    _seen = _part(pv);
    final FeedPreviewSlot? slot = pv?.slotOf(widget.item.key);
    // Its player is out with the full player (D71.5 handoff): the card
    // keeps drawing that player's picture, never a still (review r1 P1-2).
    final FeedPreviewSlot? handed = slot == null
        ? pv?.handedSlotOf(widget.item.key)
        : null;
    if (handed != null) {
      return PlayerStateBuilder(
        state: handed.service.state,
        builder: (BuildContext context, PlayerSnapshot s) =>
            _frame(context, pv, null, s, handed: handed),
      );
    }
    if (pv == null || slot == null) {
      return _frame(context, pv, null, const PlayerSnapshot());
    }
    // A position tick rebuilds only the time and progress parts.
    return PlayerStateBuilder(
      state: slot.service.state,
      builder: (BuildContext context, PlayerSnapshot s) =>
          _frame(context, pv, slot, s),
    );
  }

  Widget _frame(
    BuildContext context,
    FeedPreviews? pv,
    FeedPreviewSlot? slot,
    PlayerSnapshot s, {
    FeedPreviewSlot? handed,
  }) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final FeedItem item = widget.item;
    final List<Shadow> shadow = feedMediaShadow(p);
    final TextStyle overlay = TextStyle(
      color: p.mediaInk,
      fontSize: StashTokens.mediaOverlayFontSize,
      letterSpacing: StashTokens.mediaOverlayLetterSpacing,
      shadows: shadow,
    );
    final FeedInlineState st = FeedInlineState.of(
      current: pv != null && pv.current == item.key,
      slot: slot,
      snap: s,
    );
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusThumb),
    );
    final Duration fade = StashMotion.of(context, StashTokens.durFade);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) => ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // The picture takes the tap (the full screen, at once: no
            // double tap, D205); every control sits above it.
            Semantics(
              button: true,
              label: item.post.title,
              hint: l.feedTapFullScreen,
              child: GestureDetector(
                key: ValueKey<String>('feed-media-${item.key}'),
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: pv == null ? null : tapLikeVideo,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    MediaImage(
                      placeholderSeed: item.key,
                      image: images?.provider(item.post.screenshotUrl),
                      bestFit: true,
                    ),
                    if ((slot ?? handed) != null)
                      _Surface(slot: (slot ?? handed)!, snap: s),
                  ],
                ),
              ),
            ),
            // Stash web text on the poster (D18): the studio stays; the
            // specs give way to the playing state.
            IgnorePointer(
              child: _StudioText(item: item, style: overlay, width: c.maxWidth),
            ),
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: st.inline || handed != null ? 0 : 1,
                duration: fade,
                child: _SpecsText(item: item, style: overlay),
              ),
            ),
            if (slot != null && pv != null && st.inline)
              _PlayingStrip(
                slot: slot,
                shown: true,
                fade: fade,
                onMute: () => unawaited(_toggleMute(pv, slot)),
              ),
            Center(
              child: BufferingIndicator(
                key: ValueKey<String>('feed-buffering-${item.key}'),
                active: st.loading,
                size: StashTokens.bufferingSizeInline,
                strokeWidth: StashTokens.bufferingStrokeInline,
                semanticLabel: l.feedPreviewLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What a scene card's media shows, from the preview's player state.
@immutable
class FeedInlineState {
  const FeedInlineState({
    required this.inline,
    required this.loading,
    required this.userPaused,
  });

  /// [current] = this card is the playing card; [slot] its preview.
  factory FeedInlineState.of({
    required bool current,
    required FeedPreviewSlot? slot,
    required PlayerSnapshot snap,
  }) {
    if (!current || slot == null) {
      return const FeedInlineState(
        inline: false,
        loading: false,
        userPaused: false,
      );
    }
    // D150: a failed preview shows the loading look (no failure text)
    // while it is tried again quietly (`FeedPreviews`).
    if (slot.failed) {
      return const FeedInlineState(
        inline: false,
        loading: true,
        userPaused: false,
      );
    }
    final bool picture = feedHasPicture(snap);
    final bool paused = slot.userPaused;
    return FeedInlineState(
      inline: picture,
      loading:
          !paused &&
          (!picture ||
              snap.buffering ||
              snap.status == PlayerStatus.opening ||
              snap.status == PlayerStatus.idle),
      userPaused: paused,
    );
  }

  /// The playing card shows its video (playing or paused).
  final bool inline;

  /// Opening or buffering, not paused by the user: the buffering ring may
  /// show (after its delay); no play glyph.
  final bool loading;

  /// Paused by the user: the round play button shows.
  final bool userPaused;
}

/// The player has a frame to show.
bool feedHasPicture(PlayerSnapshot s) =>
    s.instanceId != 0 &&
    s.size.width > 0 &&
    s.size.height > 0 &&
    (s.status == PlayerStatus.ready || s.playing);
