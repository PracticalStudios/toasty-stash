import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart' show Failure;
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_strings.dart';
import '../../image/state/image_paged_list.dart';
import 'gallery_justified_grid.dart';
import 'gallery_parts.dart';

/// The gallery's images as slivers: a header ("Images", count, sort) and
/// the card-less justified gallery ([GalleryJustifiedGrid], owner finding
/// O-F29). Pages are read as the rows scroll in; a position whose page is
/// not in memory shows a breathing placeholder of the row's shape.
///
/// Memory O(window × page) cards; a gallery of any size builds only the
/// visible cells. [serverBack] is the session's server-back count: a list
/// that could not reach the server is read again when it answers (R6).
List<Widget> galleryImagesSlivers({
  required BuildContext context,
  required ImagePagedList images,
  required GalleryActions actions,
  required Widget sortControl,
  required double gutter,
  int serverBack = 0,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  final Widget header = Padding(
    padding: EdgeInsetsDirectional.fromSTEB(
      gutter,
      StashTokens.sectionHeadingTop,
      gutter - StashTokens.space2,
      StashTokens.sectionHeadingBottom,
    ),
    child: Row(
      children: <Widget>[
        Expanded(
          child: SectionHeader(
            key: const ValueKey<String>('gallery-images-header'),
            title: l.browseKindImages,
            countLabel: images.phase == ImageListPhase.ready
                ? BrowseStrings.number(l, images.count)
                : null,
            padding: EdgeInsets.zero,
          ),
        ),
        sortControl,
      ],
    ),
  );
  // D172: no spinner; rows of skeleton tiles in the justified grid's own
  // row height and gaps hold the grid's place (the page no longer grows
  // when the photos arrive), and the visible rows appear as a unit.
  final Widget loading = Padding(
    padding: EdgeInsets.symmetric(horizontal: gutter),
    child: SkeletonRegion(
      semanticLabel: l.imageLoadingSemantic,
      child: const GalleryImagesSkeleton(),
    ),
  );
  final Widget? grid = switch (images.phase) {
    ImageListPhase.loading => null,
    ImageListPhase.empty => SliverToBoxAdapter(
      child: StateBlock(
        key: const ValueKey<String>('gallery-images-empty'),
        kind: StateBlockKind.empty,
        compact: true,
        title: l.galleryImagesEmpty,
      ),
    ),
    // D144.3 / D150: no "Couldn't load the images" + Retry: the loading
    // look stays and the list is read again quietly (R6): on a backoff, or,
    // when the server could not be reached, once it answers again.
    ImageListPhase.error => null,
    ImageListPhase.ready => SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      sliver: GalleryJustifiedGrid(images: images, actions: actions),
    ),
  };
  return <Widget>[
    SliverToBoxAdapter(child: header),
    LoadReveal.sliver(
      placeholder: SliverToBoxAdapter(
        child: images.phase == ImageListPhase.error
            ? QuietListRetry(
                key: const ValueKey<String>('gallery-images-retry'),
                onRetry: images.retry,
                timed: !_offline(images.failure),
                serverBack: serverBack,
                retryKey: images,
                reads: images.reads,
                child: loading,
              )
            : loading,
      ),
      child: grid,
    ),
  ];
}

/// The photo grid's loading look (D172): [rows] rows of three tiles at the
/// justified grid's target row height ([justifiedTargetHeight]) with its
/// 3 dp gaps, so the page has its size before the photos arrive.
class GalleryImagesSkeleton extends StatelessWidget {
  const GalleryImagesSkeleton({super.key, this.rows = 4});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final double h = justifiedTargetHeight(MediaQuery.sizeOf(context));
    const double gap = StashTokens.justifiedGap;
    return Column(
      key: const ValueKey<String>('gallery-images-loading'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int r = 0; r < rows; r++)
          Padding(
            padding: const EdgeInsets.only(bottom: gap),
            child: SizedBox(
              height: h,
              child: Row(
                children: <Widget>[
                  // Uneven widths, like photos of mixed shapes.
                  for (int k = 0; k < 3; k++) ...<Widget>[
                    if (k > 0) const SizedBox(width: gap),
                    Expanded(
                      flex: const <int>[4, 3, 5, 3, 4, 4][(r + k) % 6],
                      child: const SkeletonBox(radius: 0),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

bool _offline(Failure? f) => f != null && isConnectivityFailure(f);
