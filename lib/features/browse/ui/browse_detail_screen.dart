import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart' show appRouterProvider;
import '../../../app/router/nav_intents.dart';
import '../../../data/models/entities/gallery.dart';
import '../../gallery/state/gallery_detail_controller.dart';

import '../../../ui/ui.dart';
import '../../../l10n/app_localizations.dart';
import '../../edit/ui/edit_entry.dart';
import '../../entities/domain/entity_detail.dart' show entityDetailKinds;
import '../../entities/state/entity_channel.dart' show EntityChannelChip;
import '../../entities/ui/entity_detail_view.dart';
import '../../gallery/ui/gallery_detail_view.dart';
import '../../image/data/image_list_ref.dart';
import '../../image/ui/image_viewer_screen.dart';
import '../../scene/ui/scene_detail_view.dart';
import '../../home/ui/item_open.dart' show ItemStack;
import '../../search/search_routes.dart';
import '../hub/recent_galleries.dart';
import '../model/browse_kind.dart';
import 'browse_strings.dart';
import '../../../app/shell/auto_hide_bars.dart';

/// Entity detail route (`/browse/<kind>/<id>`). The app bar shows the
/// title carried from the card; the body is a placeholder that the detail
/// packets (P2.3 scene detail, P3.x the other kinds) replace through
/// [browseDetailBody] without touching the route or this frame.
class BrowseDetailScreen extends StatelessWidget {
  const BrowseDetailScreen({
    super.key,
    required this.kind,
    required this.id,
    this.title,
    this.listToken,
    this.tab,
  });

  final BrowseKind kind;
  final String id;
  final String? title;

  /// A scene opened from a list: the list handoff token (D27.1). An
  /// image: its encoded list reference (image viewer).
  final String? listToken;

  /// The chip a channel page opens on (`?tab=<chip.id>`, OC100); null
  /// keeps the page's default.
  final String? tab;

  // D39: the bottom bar auto-hides on this screen too.
  @override
  Widget build(BuildContext context) =>
      AutoHideBarsRegion(reserveBar: true, child: Builder(builder: _page));

  Widget _page(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    if (kind == BrowseKind.image && id.isNotEmpty) {
      // The image viewer is full-bleed and brings its own close button.
      return browseDetailBody(
        context,
        kind,
        id,
        listToken: listToken,
        tab: tab,
      );
    }
    final String shown = (title == null || title!.trim().isEmpty)
        ? BrowseStrings.kindOne(l, kind)
        : title!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          shown,
          key: const ValueKey<String>('browse-detail-title'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: <Widget>[
          // S14 (search review): search from a performer, studio, tag or
          // group page, as YouTube has it on every top bar.
          if (id.isNotEmpty && entityDetailKinds.contains(kind))
            const _SearchAction(),
          // D260: the gallery's photos as a slideshow.
          if (id.isNotEmpty && kind == BrowseKind.gallery)
            _SlideshowAction(id: id),
          // Edit and delete this item (P3.2 / P3.3 / D6).
          if (id.isNotEmpty) EditItemMenu(kind: kind, id: id),
        ],
      ),
      body: browseDetailBody(
        context,
        kind,
        id,
        listToken: listToken,
        tab: tab,
      ),
    );
  }
}

/// Detail body for [kind] and [id]. Scenes use the scene detail screen
/// (P2.3); performers, studios, tags, groups and markers the entity detail
/// screen (P3.2a); galleries the gallery page and images the image viewer
/// (P3.1). A scene opened from a list carries [listToken] (D27.1); an
/// image carries its list reference, or opens alone.
Widget browseDetailBody(
  BuildContext context,
  BrowseKind kind,
  String id, {
  String? listToken,
  String? tab,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  if (id.isEmpty) {
    return StateBlock(
      kind: StateBlockKind.empty,
      title: l.browseDetailNotFound,
    );
  }
  if (kind == BrowseKind.scene) {
    return SceneDetailView(sceneId: id, listToken: listToken);
  }
  if (entityDetailKinds.contains(kind)) {
    return EntityDetailView(
      kind: kind,
      id: id,
      initialChip: EntityChannelChip.fromId(tab),
    );
  }
  return switch (kind) {
    BrowseKind.gallery => _GalleryVisit(
      id: id,
      child: GalleryDetailView(id: id),
    ),
    BrowseKind.image => ImageViewerScreen(
      list:
          ImageListRef.decode(listToken, imageId: id) ??
          ImageListRef.single(id),
    ),
    _ => StateBlock(
      kind: StateBlockKind.empty,
      icon: Icons.hourglass_empty_rounded,
      title: l.browseDetailBody(BrowseStrings.kindOne(l, kind).toLowerCase()),
    ),
  };
}

/// Records a gallery page open for the hub's "Recently played galleries"
/// (D72.3), once per page.
class _GalleryVisit extends ConsumerStatefulWidget {
  const _GalleryVisit({required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  ConsumerState<_GalleryVisit> createState() => _GalleryVisitState();
}

class _GalleryVisitState extends ConsumerState<_GalleryVisit> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(recentGalleriesProvider.notifier).record(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A gallery page's slideshow button (D260); takes no taps until the
/// gallery is read and has a photo.
class _SlideshowAction extends ConsumerWidget {
  const _SlideshowAction({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int count = ref.watch(
      galleryDetailControllerProvider(
        id,
      ).select((DetailState<GalleryDetail> s) => s.detail?.card.imageCount ?? 0),
    );
    return StashIconButton(
      key: const ValueKey<String>('gallery-slideshow'),
      icon: Icons.slideshow_rounded,
      semanticLabel: AppLocalizations.of(context).imageSlideshowStart,
      onPressed: count > 0
          ? () => ref.read(galleryViewHandleProvider(id)).slideshow?.call()
          : null,
    );
  }
}

/// The magnifier of an entity page (S14): opens search in the stack shown
/// now (Home or Browse); pages in the Feed and Reels stacks keep their
/// immersion (owner call) and show none.
class _SearchAction extends ConsumerWidget {
  const _SearchAction();

  static const Key buttonKey = ValueKey<String>('detail-search');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SearchOrigin? origin = switch (ItemStack.active(
      ref.watch(appRouterProvider),
    )) {
      ItemStack.home => SearchOrigin.home,
      ItemStack.browse => SearchOrigin.browse,
      _ => null,
    };
    if (origin == null) return const SizedBox.shrink();
    return StashIconButton(
      key: buttonKey,
      icon: Icons.search_rounded,
      semanticLabel: AppLocalizations.of(context).searchTitle,
      onPressed: () =>
          ref.read(navIntentsProvider).push(SearchRoutes.location(origin)),
    );
  }
}
