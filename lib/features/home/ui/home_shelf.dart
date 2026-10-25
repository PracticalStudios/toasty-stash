import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart' show CardPerformerTap;
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_card.dart';
import '../../browse/ui/card_menu_kinds.dart' show showEntityCardMenu;
import 'item_open.dart';

/// A card of a Home row list (and of search results): the Browse card (D18
/// overlays, D20 no rating, D28 anatomy) with the row's sort value at the
/// end of its line. Scene cards play on tap and carry the "⋮" menu (O-F7);
/// gallery cards open their images in the viewer and carry one too (O-F24);
/// performer, studio and tag cards carry Browse's kind menu (D72.2).
/// On Home the menus hold no Like ([likes] false, D45.1); search results
/// keep it.
class HomeRowCard extends ConsumerWidget {
  const HomeRowCard({
    super.key,
    required this.card,
    required this.stack,
    this.hooks = ItemOpenHooks.none,
    this.likes = true,
    this.value,
    this.portrait,
  });

  final ItemInList card;
  final ItemStack stack;
  final ItemOpenHooks hooks;

  /// Whether the "⋮" menu offers Like.
  final bool likes;

  /// Text at the end of the card's line in place of the sort value (a
  /// group's scene number, "Scene 3").
  final String? value;

  /// The tall 2:3 cover; null: galleries only (D97.1). A studio page's
  /// Performers chip asks for it (D251 Q1 A, the Browse performer card).
  final bool? portrait;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseItem item = card.item;
    final bool scene = item.kind == BrowseKind.scene;
    final bool gallery = item.kind == BrowseKind.gallery;
    final Widget cardWidget = BrowseItemCard(
      item: item,
      // D97.1: the portrait 2:3 gallery card is the gallery card everywhere,
      // not only the Browse grid.
      portrait: portrait ?? item.kind == BrowseKind.gallery,
      sortKey: card.query.sort.key,
      value: value,
      onTap: () => ItemOpen.tap(context, ref, card, stack, hooks: hooks),
      onLongPress: scene || gallery
          ? () => ItemOpen.details(ref, card, stack, hooks: hooks)
          : null,
      onMenu: scene
          ? () => ItemOpen.sceneMenu(
              context,
              ref,
              card,
              stack,
              hooks: hooks,
              like: likes,
            )
          : gallery
          ? () => ItemOpen.galleryMenu(
              context,
              ref,
              card,
              stack,
              hooks: hooks,
              like: likes,
            )
          : item.kind.hasFavorite
          ? () => showEntityCardMenu(
              context,
              item: item,
              onDetails: () => ItemOpen.details(ref, card, stack, hooks: hooks),
            )
          : null,
      semanticHint: scene
          ? l.sceneCardPlayHint
          : gallery
          ? l.galleryCardOpenHint
          : l.sceneOpenHint,
    );
    // D66.1: the small performer circle opens that performer's page, like
    // YouTube's channel avatar; the rest of the card keeps its own tap.
    if (item.performers.isEmpty) return cardWidget;
    return CardPerformerTap(
      onTap: () => openPerformer(
        ref,
        item.performers.first.id,
        item.performers.first.name,
        fromCard: item.kind,
      ),
      semanticLabel: l.openPerformerSemantic(item.performers.first.name),
      child: cardWidget,
    );
  }
}
