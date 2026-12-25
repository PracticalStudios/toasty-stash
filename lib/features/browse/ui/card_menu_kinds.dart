/// The card "⋮" menu's other kinds (D72.2, `mockups/decisions/card-menu.html`
/// "Kind variants"): the same anchored window as [showCardMenu], rows that
/// do not apply left out.
///
/// * Performer / studio / tag: Favorite · Rate (performers and studios;
///   tags have no rating) · Never show in For you (D76.3) · Details.
/// * Image: Open · Go to gallery · O-counter +1 · Details
///   (images have no favorite; Details only where the image has a page
///   other than the viewer Open already shows).
///
/// "Open in web UI" is left out, as on scene cards (no browser launcher).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart' show appRouterProvider;
import '../../../app/router/nav_intents.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart'
    show EntityRef, OCountChange;
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../entities/data/entity_detail_source.dart';
import '../../feed/engine/feed_engine.dart' show NamedRef, NeverShowKind;
import '../../foryou/state/foryou_feedback.dart';
import '../../foryou/ui/foryou_card_feedback.dart'
    show ForYouFold, ForYouFolds, forYouFoldsProvider, forYouNeverFoldKey;
import '../../home/ui/item_open.dart' show ItemStack, itemDetailLocation;
import '../../image/data/image_source.dart';
import '../../scene/data/scene_detail_source.dart' show settleAddedO;
import '../model/browse_item.dart';
import '../model/browse_kind.dart';
import '../state/card_favorites.dart';
import 'browse_sheet.dart';
import 'card_menu.dart';

/// Keys of the kind-variant rows.
abstract final class CardMenuKindKeys {
  static const Key favorite = ValueKey<String>('card-menu-favorite');
  static const Key rate = ValueKey<String>('card-menu-entity-rate');
  static const Key never = ValueKey<String>('card-menu-entity-never');
  static const Key open = ValueKey<String>('card-menu-image-open');
  static const Key goGallery = ValueKey<String>('card-menu-go-gallery');
  static const Key oPlus = ValueKey<String>('card-menu-image-o');
  static const Key details = ValueKey<String>('card-menu-kind-details');
}

/// The Never show kind of an entity kind; null for other kinds.
NeverShowKind? neverShowKindOf(BrowseKind kind) => switch (kind) {
  BrowseKind.performer => NeverShowKind.performer,
  BrowseKind.studio => NeverShowKind.studio,
  BrowseKind.tag => NeverShowKind.tag,
  _ => null,
};

/// Whether cards of [kind] carry the one "⋮" menu (D72.2: the same on
/// Home, Browse, entity pages and search): scenes and galleries (their own
/// menus) and performers, studios and tags ([showEntityCardMenu]). Rows
/// and grids use it for the menu's 48 dp target in the slot height.
bool cardHasMenu(BrowseKind kind) =>
    kind == BrowseKind.scene ||
    kind == BrowseKind.gallery ||
    neverShowKindOf(kind) != null;

Future<void> _menu(
  BuildContext context, {
  required String title,
  required List<List<(Key, String, IconData, VoidCallback)>> groups,
}) => showBrowseSheet<void>(
  context,
  title: title,
  body: (BuildContext sheet) {
    final List<Widget> shown = <Widget>[];
    for (final List<(Key, String, IconData, VoidCallback)> g in groups) {
      if (g.isEmpty) continue;
      if (shown.isNotEmpty) {
        shown.add(
          Divider(
            height: StashTokens.space2,
            thickness: 1,
            color: StashPalette.of(sheet).outlineVariant,
          ),
        );
      }
      for (final (Key key, String label, IconData icon, VoidCallback run)
          in g) {
        shown.add(
          BrowseOptionRow(
            key: key,
            label: label,
            icon: icon,
            selected: false,
            onTap: () {
              Navigator.of(sheet).pop();
              run();
            },
          ),
        );
      }
    }
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ...shown,
          const SizedBox(height: StashTokens.space2),
        ],
      ),
    );
  },
);

/// The menu of a performer, studio or tag card.
Future<void> showEntityCardMenu(
  BuildContext context, {
  required BrowseItem item,
  required VoidCallback onDetails,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer ref = ProviderScope.containerOf(
    context,
    listen: false,
  );
  final bool favorite = cardFavoriteOf(ref.read(cardFavoritesProvider), item);
  final bool rates =
      item.kind == BrowseKind.performer || item.kind == BrowseKind.studio;
  final NeverShowKind? never = neverShowKindOf(item.kind);
  final bool hidden =
      never != null &&
      ref.read(forYouFeedbackProvider).never.contains(never, item.id);
  return _menu(
    context,
    title: item.title,
    groups: <List<(Key, String, IconData, VoidCallback)>>[
      <(Key, String, IconData, VoidCallback)>[
        if (item.kind.hasFavorite)
          (
            CardMenuKindKeys.favorite,
            favorite ? l.cardMenuUnfavorite : l.entityFavorite,
            favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            () => unawaited(_setFavorite(context, ref, item, !favorite)),
          ),
        if (rates)
          (
            CardMenuKindKeys.rate,
            l.cardMenuRate,
            Icons.star_outline_rounded,
            () => unawaited(_rateEntity(context, ref, item)),
          ),
      ],
      <(Key, String, IconData, VoidCallback)>[
        if (never != null)
          (
            CardMenuKindKeys.never,
            hidden ? l.forYouShowAgainMenu : l.forYouNeverWindowTitle,
            hidden ? Icons.visibility_outlined : Icons.block_rounded,
            () => toggleNeverShow(
              context,
              ref,
              never,
              NamedRef(item.id, item.title),
              show: hidden,
            ),
          ),
      ],
      <(Key, String, IconData, VoidCallback)>[
        (
          CardMenuKindKeys.details,
          l.sceneCardDetails,
          Icons.info_outline_rounded,
          onDetails,
        ),
      ],
    ],
  );
}

/// The menu of an image card.
Future<void> showImageCardMenu(
  BuildContext context, {
  required BrowseItem item,
  required VoidCallback onOpen,
  VoidCallback? onDetails,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer ref = ProviderScope.containerOf(
    context,
    listen: false,
  );
  final EntityRef? gallery = item.gallery;
  return _menu(
    context,
    title: item.title,
    groups: <List<(Key, String, IconData, VoidCallback)>>[
      <(Key, String, IconData, VoidCallback)>[
        (
          CardMenuKindKeys.open,
          l.imageOpenItem,
          Icons.open_in_full_rounded,
          onOpen,
        ),
        if (gallery != null)
          (
            CardMenuKindKeys.goGallery,
            l.cardMenuGoGallery,
            Icons.photo_library_outlined,
            () => ref
                .read(navIntentsProvider)
                .push(
                  itemDetailLocation(
                    ItemStack.active(ref.read(appRouterProvider)),
                    BrowseKind.gallery,
                    gallery.id,
                    title: gallery.name,
                  ),
                ),
          ),
      ],
      <(Key, String, IconData, VoidCallback)>[
        (
          CardMenuKindKeys.oPlus,
          l.cardMenuOPlus,
          Icons.water_drop_outlined,
          () => unawaited(_imageO(context, ref, item.id)),
        ),
      ],
      <(Key, String, IconData, VoidCallback)>[
        if (onDetails != null)
          (
            CardMenuKindKeys.details,
            l.sceneCardDetails,
            Icons.info_outline_rounded,
            onDetails,
          ),
      ],
    ],
  );
}

/// Adds [target] to Never show (or, [show], takes it off) with a toast
/// and Undo (D76.3: the entity page and card "⋮" way in).
void toggleNeverShow(
  BuildContext context,
  ProviderContainer ref,
  NeverShowKind kind,
  NamedRef target, {
  required bool show,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  final ForYouFeedbackController ctl = ref.read(
    forYouFeedbackProvider.notifier,
  );
  // dd-r2 F15: its cards on screen fold with an Undo, like a card's own
  // Never show….
  final ForYouFolds folds = ref.read(forYouFoldsProvider.notifier);
  final String foldKey = forYouNeverFoldKey(kind, target.id);
  void remove() {
    ctl.showAgain(<(NeverShowKind, String)>[(kind, target.id)]);
    folds.unfold(foldKey);
  }

  void add() {
    ctl.neverShow(<(NeverShowKind, NamedRef)>[(kind, target)]);
    folds.fold(
      foldKey,
      ForYouFold(text: l.forYouNeverShowing(target.name), undo: remove),
    );
  }

  if (show) {
    remove();
  } else {
    add();
  }
  showStashToast(
    context,
    message: show
        ? l.forYouNeverCanShow(target.name)
        : l.forYouNeverAddedToast(target.name),
    actionLabel: l.sceneUndo,
    onAction: show ? add : remove,
  );
}

Future<void> _setFavorite(
  BuildContext context,
  ProviderContainer ref,
  BrowseItem item,
  bool value,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final EntityDetailSource? source = ref.read(entityDetailSourceProvider);
  if (source == null) return;
  final Result<bool> r = await source.setFavorite(item.kind, item.id, value);
  if (!context.mounted) return;
  switch (r) {
    case Ok<bool>(value: final bool saved):
      final bool previous = !saved;
      ref.read(cardFavoritesProvider.notifier).set(item, saved);
      showStashToast(
        context,
        message: saved ? l.entityFavoriteAdded : l.entityFavoriteRemoved,
        actionLabel: l.sceneUndo,
        onAction: () async {
          final Result<bool> u = await source.setFavorite(
            item.kind,
            item.id,
            previous,
          );
          if (u case Ok<bool>(value: final bool back)) {
            ref.read(cardFavoritesProvider.notifier).set(item, back);
          }
        },
      );
    case Err<bool>():
      showStashToast(context, message: l.entityFavoriteFailed);
  }
}

Future<void> _rateEntity(
  BuildContext context,
  ProviderContainer ref,
  BrowseItem item,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final EntityDetailSource? source = ref.read(entityDetailSourceProvider);
  if (source == null) return;
  // dd-r2 N3: the window starts from the rating known now (an earlier
  // Rate, the entity page), not the list's value; Undo writes that back.
  final CardRatings known = ref.read(cardRatingsProvider.notifier);
  final int? current = cardRatingOf(ref.read(cardRatingsProvider), item);
  final int? picked = await showCardRateWindow(context, current);
  if (picked == null || !context.mounted) return;
  final int? value = picked == 0 ? null : picked;
  final Result<int?> r = await source.setRating(item.kind, item.id, value);
  if (r case Ok<int?>(value: final int? saved)) {
    known.setFor(item.kind, item.id, saved);
  }
  if (!context.mounted) return;
  showStashToast(
    context,
    message: r.isOk
        ? (value == null ? l.sceneRatingCleared : l.sceneRatingSaved)
        : l.sceneRatingFailed,
    actionLabel: r.isOk ? l.sceneUndo : null,
    onAction: r.isOk
        ? () => unawaited(() async {
            final Result<int?> u = await source.setRating(
              item.kind,
              item.id,
              current,
            );
            if (u case Ok<int?>(value: final int? back)) {
              known.setFor(item.kind, item.id, back);
            }
          }())
        : null,
  );
}

Future<void> _imageO(
  BuildContext context,
  ProviderContainer ref,
  String id,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final ImageSource? source = ref.read(imageSourceProvider);
  if (source == null) return;
  Future<int?> count() async =>
      (await source.detail(id)).valueOrNull?.card.oCounter;
  // The count before the +1, asked for alongside it (nothing waits).
  final Future<int?> before = count();
  final Result<int> r = await settleAddedO(
    await source.changeO(id, OCountChange.increment),
    before: before,
    read: count,
  );
  if (!context.mounted) return;
  switch (r) {
    case Ok<int>(:final int value):
      showStashToast(
        context,
        message: l.sceneOCount(value),
        actionLabel: l.sceneUndo,
        onAction: () => unawaited(source.changeO(id, OCountChange.decrement)),
      );
    case Err<int>():
      showStashToast(context, message: l.imageOFailed);
  }
}
