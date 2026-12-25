/// The one card "⋮" menu (D72.2, shell A "Full list, YouTube style";
/// `mockups/decisions/card-menu.html`): the same anchored window on Home,
/// Browse and Feed cards, every applicable action grouped by dividers,
/// rows that do not apply left out (never greyed). No queue exists (D45),
/// so Play next / Add to queue never show.
///
/// Rows, in order (scene): Play from here (in a list of videos, D260) | Go to performer · Go to studio · Go to tag ·
/// Rate · Add tag (D93 1 A) · Save to… (D104 4 C) · Like · O-counter +1 | More like this ·
/// Less like this · Never show… (D77) | Details. A gallery starts with
/// Open images and has no Rate, so its Add tag opens the write group.
/// A Feed post adds Info before Details and keeps Hide from feed
/// and Delete as the last two rows. "Open in web UI" is left out: the app
/// has no way to open a browser.
///
/// Rate and O-counter do what the scene page does (one write each, a
/// toast with Undo where it can be put back). Add tag opens the shared tag
/// picker for the item (one write, a toast with Undo); offline it is shown
/// greyed and does nothing (D93 5 A).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart' show appRouterProvider;
import '../../../app/router/nav_intents.dart';
import '../../../app/session/session_providers.dart' show connectivityProvider;
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart'
    show OCountChange;
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../edit/domain/edit_kinds.dart' show editKindOf;
import '../../edit/ui/tag_picker.dart' show editItemTags;
import '../../feed/engine/feed_engine.dart' show FeedPost, NamedRef;
import '../../feed/state/feed_likes.dart';
import '../../foryou/ui/foryou_card_feedback.dart';
import '../../home/ui/item_open.dart' show ItemStack, itemDetailLocation;
import '../../playlists/ui/save_flow.dart' show showSaveToSheet;
import '../../scene/data/scene_detail_source.dart';
import '../../scene/ui/scene_rating.dart' show SceneRatingInput;
import '../model/browse_kind.dart';
import 'browse_sheet.dart';

/// A surface's own row (the Feed's Info, Hide, Delete).
@immutable
class CardMenuRow {
  const CardMenuRow({
    required this.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final Key key;
  final String label;
  final IconData icon;

  /// Runs after the window closed.
  final VoidCallback onTap;
}

/// Keys of the shared rows.
abstract final class CardMenuKeys {
  static const Key playFrom = ValueKey<String>('card-menu-play-from');
  static const Key openImages = ValueKey<String>('card-menu-open-images');
  static const Key goPerformer = ValueKey<String>('card-menu-go-performer');
  static const Key goStudio = ValueKey<String>('card-menu-go-studio');
  static const Key goTag = ValueKey<String>('card-menu-go-tag');
  static const Key rate = ValueKey<String>('card-menu-rate');
  static const Key addTag = ValueKey<String>('card-menu-add-tag');
  static const Key saveTo = ValueKey<String>('card-menu-save-to');
  static const Key oPlus = ValueKey<String>('card-menu-o');
  static const Key more = ValueKey<String>('card-menu-more');
  static const Key less = ValueKey<String>('card-menu-less');
  static const Key never = ValueKey<String>('card-menu-never');
}

/// Opens the menu of a scene or gallery card ([kind]). [post] carries the
/// item's performers, studio and tags; [likePost] adds the Like row (the
/// Feed's like, D36.6; none on Home, D45.1); [forYou] false leaves out
/// More / Less / Never show; [home] (the Home / For you card, D109 Q1)
/// leaves out Go to performer, Go to tag, Rate and O-counter +1.
Future<void> showCardMenu(
  BuildContext context, {
  required BrowseKind kind,
  required String id,
  required String title,
  required FeedPost post,
  required VoidCallback onDetails,
  required Key detailsKey,
  String? detailsLabel,
  FeedPost? likePost,
  Key likeKey = const ValueKey<String>('card-menu-like'),
  VoidCallback? onOpenImages,
  VoidCallback? onPlayFrom,
  int? rating100,
  bool forYou = true,
  bool home = false,
  List<CardMenuRow> beforeDetails = const <CardMenuRow>[],
  List<CardMenuRow> afterDetails = const <CardMenuRow>[],
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer ref = ProviderScope.containerOf(
    context,
    listen: false,
  );
  final bool scene = kind == BrowseKind.scene;
  final NamedRef? performer = post.performers.isEmpty
      ? null
      : post.performers.first;
  final NamedRef? studio = post.studio;
  final NamedRef? tag = post.tags.isEmpty ? null : post.tags.first;
  final bool canNever = ForYouCardFeedback.choicesOf(post).isNotEmpty;
  // Add tag (D93 1 A): scenes and galleries; offline greyed, like the
  // image viewer's write rows.
  final bool taggable =
      (kind == BrowseKind.scene || kind == BrowseKind.gallery) && id.isNotEmpty;
  final bool online =
      ref.read(connectivityProvider) == ConnectivityState.online;
  void go(BrowseKind k, NamedRef r) => ref
      .read(navIntentsProvider)
      .push(
        itemDetailLocation(
          ItemStack.active(ref.read(appRouterProvider)),
          k,
          r.id,
          title: r.name,
        ),
      );

  return showBrowseSheet<void>(
    context,
    title: title,
    body: (BuildContext sheet) {
      Widget row(Key key, String label, IconData icon, VoidCallback? run) =>
          BrowseOptionRow(
            key: key,
            label: label,
            icon: icon,
            selected: false,
            onTap: run == null
                ? null
                : () {
                    Navigator.of(sheet).pop();
                    run();
                  },
          );
      final List<List<Widget>> groups = <List<Widget>>[
        <Widget>[
          if (onPlayFrom != null)
            row(
              CardMenuKeys.playFrom,
              l.cardMenuPlayFromHere,
              Icons.play_arrow_rounded,
              onPlayFrom,
            ),
        ],
        <Widget>[
          if (onOpenImages != null)
            row(
              CardMenuKeys.openImages,
              l.cardMenuOpenImages,
              Icons.photo_library_outlined,
              onOpenImages,
            ),
          if (performer != null && !home)
            row(
              CardMenuKeys.goPerformer,
              l.cardMenuGoPerformer,
              Icons.person_outline_rounded,
              () => go(BrowseKind.performer, performer),
            ),
          if (studio != null)
            row(
              CardMenuKeys.goStudio,
              l.cardMenuGoStudio,
              Icons.business_rounded,
              () => go(BrowseKind.studio, studio),
            ),
          if (tag != null && !home)
            row(
              CardMenuKeys.goTag,
              l.cardMenuGoTag,
              Icons.sell_outlined,
              () => go(BrowseKind.tag, tag),
            ),
        ],
        <Widget>[
          if (scene && !home)
            row(
              CardMenuKeys.rate,
              l.cardMenuRate,
              Icons.star_outline_rounded,
              () => unawaited(_rate(context, ref, id, rating100)),
            ),
          if (taggable)
            row(
              CardMenuKeys.addTag,
              l.cardMenuAddTag,
              Icons.sell_outlined,
              online
                  ? () => unawaited(
                      editItemTags(context, kind: editKindOf(kind), id: id),
                    )
                  : null,
            ),
          // D104 4 C: every video card can be saved to a playlist.
          if (scene && id.isNotEmpty)
            row(
              CardMenuKeys.saveTo,
              l.playlistSaveTo,
              Icons.playlist_add_rounded,
              online ? () => unawaited(showSaveToSheet(context, id)) : null,
            ),
          if (likePost != null)
            Consumer(
              builder: (BuildContext _, WidgetRef r, Widget? _) {
                final bool liked = r.watch(feedLikedProvider(likePost.key));
                return row(
                  likeKey,
                  liked ? l.feedUnlike : l.feedLike,
                  liked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  () => ref
                      .read(feedLikesProvider.notifier)
                      .set(likePost, liked: !liked),
                );
              },
            ),
          if (scene && !home)
            row(
              CardMenuKeys.oPlus,
              l.cardMenuOPlus,
              Icons.water_drop_outlined,
              () => unawaited(_oPlus(context, ref, id)),
            ),
        ],
        if (forYou)
          <Widget>[
            row(
              CardMenuKeys.more,
              l.forYouMoreLikeThis,
              Icons.thumb_up_alt_outlined,
              () => ForYouCardFeedback.more(context, ref, post),
            ),
            row(
              CardMenuKeys.less,
              l.forYouLessLikeThis,
              Icons.thumb_down_alt_outlined,
              () => ForYouCardFeedback.less(context, ref, post),
            ),
            if (canNever)
              row(
                CardMenuKeys.never,
                l.forYouNeverShowMenu,
                Icons.block_rounded,
                () =>
                    unawaited(ForYouCardFeedback.neverShow(context, ref, post)),
              ),
          ],
        <Widget>[
          for (final CardMenuRow r in beforeDetails)
            row(r.key, r.label, r.icon, r.onTap),
          row(
            detailsKey,
            detailsLabel ?? l.sceneCardDetails,
            Icons.info_outline_rounded,
            onDetails,
          ),
          for (final CardMenuRow r in afterDetails)
            row(r.key, r.label, r.icon, r.onTap),
        ],
      ];
      final List<Widget> shown = <Widget>[];
      for (final List<Widget> g in groups) {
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
        shown.addAll(g);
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
}

/// Rate: a small centred window with the stars and Clear rating. Returns
/// the pick (0 = Clear rating), or null when closed.
Future<int?> showCardRateWindow(BuildContext context, int? current) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showStashWindow<int>(
    context,
    kind: StashWindowKind.dialog,
    label: l.cardMenuRate,
    builder: (BuildContext c) => StashWindowFrame(
      title: l.cardMenuRate,
      body: Padding(
        padding: const EdgeInsets.all(StashTokens.space4),
        child: Center(
          // The server's scale and step (D153 Q1 C); lifting the finger
          // after a slide (or a tap) picks the value.
          child: SceneRatingInput(
            controlKey: const ValueKey<String>('card-menu-rate-stars'),
            rating100: current,
            size: 36,
            semanticLabel: l.cardMenuRate,
            onChanged: (int v) => Navigator.of(c).pop(v),
          ),
        ),
      ),
      footer: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Flexible(
            child: StashButton(
              key: const ValueKey<String>('card-menu-rate-clear'),
              label: l.cardMenuClearRating,
              variant: StashButtonVariant.text,
              onPressed: current == null ? null : () => Navigator.of(c).pop(0),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A scene's Rate row: the window, then one write with Undo.
Future<void> _rate(
  BuildContext context,
  ProviderContainer ref,
  String id,
  int? current,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final SceneDetailSource? source = ref.read(sceneDetailSourceProvider);
  if (source == null) return;
  final int? picked = await showCardRateWindow(context, current);
  if (picked == null || !context.mounted) return;
  final int? value = picked == 0 ? null : picked;
  final Result<int?> r = await source.setRating(id, value);
  if (!context.mounted) return;
  showStashToast(
    context,
    message: r.isOk
        ? (value == null ? l.sceneRatingCleared : l.sceneRatingSaved)
        : l.sceneWriteOffline,
    actionLabel: r.isOk ? l.sceneUndo : null,
    onAction: r.isOk ? () => unawaited(source.setRating(id, current)) : null,
  );
}

/// O-counter +1 with Undo.
Future<void> _oPlus(
  BuildContext context,
  ProviderContainer ref,
  String id,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final SceneDetailSource? source = ref.read(sceneDetailSourceProvider);
  if (source == null) return;
  Future<int?> count() async =>
      (await source.load(id)).valueOrNull?.card.oCounter;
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
