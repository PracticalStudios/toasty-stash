/// Pieces shared by the Feed's scene and gallery cards (FEED-PORT-SPEC
/// §15 header and footer, D28 card anatomy, D36.4 title on top): the
/// block above the media (performer picture, title, one line, "⋮"), the
/// link chips, the reactions, and the card menu.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_strings.dart';
import '../../browse/ui/card_menu.dart';
import '../../entities/state/entity_channel.dart' show performerChipForCard;
import '../../playlists/ui/save_button.dart' show SaveIconButton;
import '../domain/feed_items.dart';
import '../engine/feed_engine.dart';
import '../feed_routes.dart';
import '../state/feed_controller.dart';
import 'feed_info_sheet.dart';

/// Opens [kind] [id]'s page in the Feed stack. [fromCard] is the kind of
/// card the link sits on, so a performer opens on the matching chip
/// (OC100): a scene post → Videos, a gallery post → Galleries.
void openFeedPage(
  WidgetRef ref,
  BrowseKind kind,
  String id,
  String title, {
  BrowseKind? fromCard,
}) => ref
    .read(navIntentsProvider)
    .push(
      FeedRoutes.detail(
        kind,
        id,
        title: title,
        tab: kind == BrowseKind.performer
            ? performerChipForCard(fromCard)?.id
            : null,
      ),
    );

/// The sorted-by value that ends a card's line (D28.1), or null.
String? feedSortValue(AppLocalizations l, FeedItem item, FeedSort sort) {
  switch (sort) {
    case FeedSort.recentlyAdded:
      final DateTime? t = item.scene?.createdAt ?? item.gallery?.createdAt;
      return t == null ? null : l.cardAdded(BrowseStrings.day(t));
    case FeedSort.recentlyUpdated:
      final DateTime? t = item.scene?.updatedAt ?? item.gallery?.updatedAt;
      return t == null ? null : l.cardUpdated(BrowseStrings.day(t));
    case FeedSort.mostViewed:
      return item.isScene ? l.cardPlays(item.post.playCount ?? 0) : null;
    case FeedSort.smart || FeedSort.title || FeedSort.random:
      return null;
  }
}

/// Title block at the top of a card (D28.1, D36.4): the first
/// performer's picture, the title (2 lines), one line of up to two
/// performer names, "+N" and the sorted-by value, and the "⋮" menu.
/// The title opens the media like the header around it ([onOpen],
/// O-F21) and a long press opens the item's page; without [onOpen] a tap
/// opens the page.
class FeedCardMeta extends ConsumerWidget {
  const FeedCardMeta({
    super.key,
    required this.item,
    required this.sort,
    this.onOpen,
    this.openHint,
  });

  final FeedItem item;
  final FeedSort sort;

  /// Opens the media (the player, or the gallery theater).
  final VoidCallback? onOpen;

  /// Screen-reader hint of [onOpen].
  final String? openHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final List<PerformerRef> performers =
        item.scene?.performers ??
        item.gallery?.performers ??
        const <PerformerRef>[];
    final List<String> names = <String>[
      if (performers.isNotEmpty)
        for (final PerformerRef who in performers) who.name
      else
        for (final NamedRef r in item.post.performers) r.name,
    ];
    final String? value = feedSortValue(l, item, sort);
    final String? lead = names.isEmpty
        ? (item.isScene
              ? item.post.studio?.name
              : l.browseImagesCount(item.post.imageCount ?? 0))
        : names.take(2).join(', ');
    final BrowseKind kind = item.isScene
        ? BrowseKind.scene
        : BrowseKind.gallery;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: StashTokens.cardMetaGap),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (names.isNotEmpty) ...<Widget>[
            StashPressable(
              key: ValueKey<String>('feed-avatar-${item.key}'),
              semanticLabel: names.first,
              isLink: true,
              borderRadius: const BorderRadius.all(
                Radius.circular(StashTokens.cardAvatar),
              ),
              minTarget: Size.zero,
              onTap: performers.isEmpty
                  ? null
                  : () => openFeedPage(
                      ref,
                      BrowseKind.performer,
                      performers.first.id,
                      performers.first.name,
                      fromCard: item.isScene
                          ? BrowseKind.scene
                          : BrowseKind.gallery,
                    ),
              child: CardAvatar(
                person: CardPerson(
                  name: names.first,
                  image: performers.isEmpty
                      ? null
                      : images?.provider(performers.first.imageUrl),
                ),
              ),
            ),
            const SizedBox(width: StashTokens.cardMetaGap),
          ],
          Expanded(
            child: StashPressable(
              key: ValueKey<String>('feed-title-${item.key}'),
              semanticLabel: item.post.title,
              semanticHint: onOpen == null
                  ? l.feedOpenDetailsHint
                  : openHint ?? l.feedOpenDetailsHint,
              isLink: onOpen == null,
              pressScale: StashTokens.pressScale,
              borderRadius: const BorderRadius.all(
                Radius.circular(StashTokens.radiusSm),
              ),
              minTarget: Size.zero,
              onTap:
                  onOpen ??
                  () => openFeedPage(ref, kind, item.id, item.post.title),
              onLongPress: onOpen == null
                  ? null
                  : () => openFeedPage(ref, kind, item.id, item.post.title),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    item.post.title,
                    maxLines: MediaCardMetrics.titleLines,
                    overflow: TextOverflow.ellipsis,
                    style: MediaCardMetrics.titleStyle(context),
                  ),
                  const SizedBox(height: StashTokens.cardLineGap),
                  CardLine(
                    lead: lead,
                    more: names.length > 2 ? names.length - 2 : 0,
                    value: value,
                    style: MediaCardMetrics.lineStyle(context)
                        .copyWith(color: p.textMuted),
                  ),
                ],
              ),
            ),
          ),
          StashIconButton(
            key: ValueKey<String>('feed-menu-${item.key}'),
            icon: Icons.more_vert_rounded,
            semanticLabel: l.feedCardMenu(item.post.title),
            variant: StashIconButtonVariant.muted,
            small: true,
            onPressed: () => showFeedCardMenu(context, ref, item),
          ),
        ],
      ),
    );
  }
}

/// Studio, performers and tags as chips (spec §15 header links); each
/// opens its page in the Feed stack. Nothing when the item links to
/// nothing. Since D109 M1 it lives in the card's ⋯ › Info window, not on
/// the card.
class FeedLinkChips extends ConsumerWidget {
  const FeedLinkChips({
    super.key,
    required this.item,
    this.padding = EdgeInsetsDirectional.zero,
    this.onBeforeOpen,
  });

  final FeedItem item;

  /// Runs before a chip opens its page (the Info window closes itself).
  final VoidCallback? onBeforeOpen;

  /// Around the row when there are links (nothing otherwise).
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final NamedRef? studio = item.post.studio;
    final List<({BrowseKind kind, NamedRef ref, IconData icon})> links =
        <({BrowseKind kind, NamedRef ref, IconData icon})>[
          if (studio != null)
            (
              kind: BrowseKind.studio,
              ref: studio,
              icon: Icons.business_rounded,
            ),
          for (final NamedRef p in item.post.performers)
            (kind: BrowseKind.performer, ref: p, icon: Icons.person_rounded),
          for (final NamedRef t in item.post.tags)
            (kind: BrowseKind.tag, ref: t, icon: Icons.sell_outlined),
        ];
    if (links.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      padding: padding,
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final link in links)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: StashTokens.space2,
              ),
              child: StashChip(
                key: ValueKey<String>(
                  'feed-link-${item.key}-${link.kind.segment}-${link.ref.id}',
                ),
                label: link.ref.name.isEmpty ? link.ref.id : link.ref.name,
                icon: link.icon,
                small: true,
                onSelected: (_) {
                  onBeforeOpen?.call();
                  openFeedPage(
                    ref,
                    link.kind,
                    link.ref.id,
                    link.ref.name,
                    fromCard: item.isScene
                        ? BrowseKind.scene
                        : BrowseKind.gallery,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Meh + like (`AO:src/features/feed/ReactionBar.tsx`): each a toggle,
/// kept per server, popping 1 → 1.25 → 1 when turned on.
class FeedReactions extends ConsumerWidget {
  const FeedReactions({super.key, required this.item});

  final FeedItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool liked = ref.watch(
      feedControllerProvider.select((s) => s.liked.contains(item.key)),
    );
    final bool meh = ref.watch(
      feedControllerProvider.select((s) => s.meh.contains(item.key)),
    );
    final FeedController ctl = ref.read(feedControllerProvider.notifier);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _MehButton(
          key: ValueKey<String>('feed-meh-${item.key}'),
          on: meh,
          semanticLabel: meh ? l.feedUndoMeh : l.feedMeh,
          onPressed: () => ctl.toggleMeh(item),
        ),
        // D104 4 D: video posts can be saved (tap: last list, hold: Save
        // to…); galleries cannot be in a playlist.
        if (item.isScene) ...<Widget>[
          const SizedBox(width: StashTokens.space2),
          SaveIconButton(
            sceneId: item.id,
            cardGroups: <String>[
              for (final SceneGroupLink g
                  in item.scene?.groups ?? const <SceneGroupLink>[])
                g.group.id,
            ],
          ),
        ],
        const SizedBox(width: StashTokens.space2),
        LikeButton(
          key: ValueKey<String>('feed-like-${item.key}'),
          liked: liked,
          semanticLabel: l.feedLike,
          onChanged: (_) => ctl.toggleLike(item),
        ),
      ],
    );
  }
}

/// "Not for me": a neutral face, warning-colored when on, with the same
/// pop as the heart.
class _MehButton extends StatefulWidget {
  const _MehButton({
    super.key,
    required this.on,
    required this.semanticLabel,
    required this.onPressed,
  });

  final bool on;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  State<_MehButton> createState() => _MehButtonState();
}

class _MehButtonState extends State<_MehButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: StashTokens.durLikePop,
  );

  late final Animation<double> _scale = TweenSequence<double>(
    <TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 1,
          end: StashTokens.likePopScale,
        ).chain(CurveTween(curve: StashTokens.easeSheet)),
        weight: 1,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: StashTokens.likePopScale,
          end: 1,
        ).chain(CurveTween(curve: StashTokens.springPop)),
        weight: 1,
      ),
    ],
  ).animate(_pop);

  @override
  void didUpdateWidget(_MehButton old) {
    super.didUpdateWidget(old);
    if (widget.on && !old.on && !StashMotion.reduced(context)) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return StashPressable(
      onTap: widget.onPressed,
      semanticLabel: widget.semanticLabel,
      toggled: widget.on,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.minTouchTarget),
      ),
      child: SizedBox.square(
        dimension: StashTokens.minTouchTarget,
        child: Center(
          child: ScaleTransition(
            scale: _scale,
            child: Icon(
              widget.on
                  ? Icons.sentiment_dissatisfied_rounded
                  : Icons.sentiment_neutral_rounded,
              size: StashTokens.iconSm,
              color: widget.on ? p.queued : p.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// The card's "⋮" menu: the one card menu (D72.2, [showCardMenu]) with
/// the Feed's own rows — Info before Details ("Open page" is now Details,
/// the same word everywhere) and Hide from feed last. Delete lives on the
/// scene / gallery page's ⋯ (D109 Q3). The Meh /
/// Like bar stays inline under the card.
Future<void> showFeedCardMenu(
  BuildContext context,
  WidgetRef ref,
  FeedItem item,
) {
  final AppLocalizations l = AppLocalizations.of(context);
  final BrowseKind kind = item.isScene ? BrowseKind.scene : BrowseKind.gallery;
  return showCardMenu(
    context,
    kind: kind,
    id: item.id,
    title: item.post.title,
    post: item.post,
    rating100: item.post.rating100,
    onDetails: () => openFeedPage(ref, kind, item.id, item.post.title),
    detailsKey: const ValueKey<String>('feed-menu-details'),
    beforeDetails: <CardMenuRow>[
      CardMenuRow(
        key: const ValueKey<String>('feed-menu-info'),
        label: l.feedMenuInfo,
        icon: Icons.notes_rounded,
        onTap: () => showFeedInfoSheet(context, ref, item),
      ),
    ],
    afterDetails: <CardMenuRow>[
      CardMenuRow(
        key: const ValueKey<String>('feed-menu-hide'),
        label: l.feedMenuHide,
        icon: Icons.visibility_off_outlined,
        onTap: () {
          final FeedController ctl = ref.read(feedControllerProvider.notifier);
          final int at = ctl.hide(item);
          showStashToast(
            context,
            message: l.feedHidden,
            actionLabel: l.feedUndo,
            onAction: () => ctl.unhide(item, at),
          );
        },
      ),
    ],
  );
}
