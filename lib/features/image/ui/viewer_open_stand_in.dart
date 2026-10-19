/// The tapped card's picture under the viewer's first page while that page
/// has no picture of its own yet (black-blip fix: gallery card → single
/// image).
///
/// A card tap opens the viewer over the page it came from; the viewer's
/// ground is opaque, so until the first image's thumbnail or full decode
/// paints, the page showed only the bare ground (a black flash in the
/// Black look). The card's picture is already decoded (it was on screen at
/// the tap, [TappedThumbnailRecord.image]), so it paints on the viewer's
/// very first frame: in the photo's own fitted rect, cropped to it, once
/// the photo's size is known; fitted in the window before that (the list
/// still loading). The page's own layers paint over it, and the screen
/// drops it once the full image has faded in, the page changes, the photo
/// is zoomed, or the page reports any other state. A failure keeps showing
/// what it showed before (D150); this layer never adds failure UI.
///
/// Cost: one decode that already exists (no download, no new decode),
/// drawn scaled; O(1) state.
library;

import 'package:flutter/material.dart';

import '../../../data/repos/entities/entity_repositories.dart';
import '../../../ui/media/media_decode_memory.dart';
import '../../../ui/ui.dart' show StashPicture;
import 'viewer_flight.dart' show viewerFitRect;

/// The stand-in's picture and fit, shared with the move to the grid
/// ([ViewerFlightLayer]) so the crop never jumps: the decoded copy in
/// memory if any; cover in the photo's own rect once its size is known,
/// else contain in the window.
Widget standInPhoto(ImageProvider<Object> image, ImageCard? card) {
  final MediaFileInfo? f = card?.primaryFile;
  final bool sized = f != null && f.width > 0 && f.height > 0;
  return StashPicture(
    image: MediaDecodeMemory.paintedOf(image) ?? image,
    fit: sized ? BoxFit.cover : BoxFit.contain,
    gaplessPlayback: true,
    filterQuality: FilterQuality.medium,
  );
}

class ViewerOpenStandIn extends StatelessWidget {
  const ViewerOpenStandIn({
    super.key,
    required this.image,
    required this.card,
    required this.window,
  });

  /// The tapped card's painted picture.
  final ImageProvider<Object> image;

  /// The first page's photo, null while its page of the list loads.
  final ImageCard? card;

  /// The viewer's size (the pager's page).
  final Size window;

  /// Key of the layer (tests, traces).
  static const ValueKey<String> layerKey = ValueKey<String>(
    'viewer-open-stand-in',
  );

  @override
  Widget build(BuildContext context) {
    final ImageCard? c = card;
    final MediaFileInfo? f = c?.primaryFile;
    final bool sized = f != null && f.width > 0 && f.height > 0;
    // The decoded copy still in the image cache paints on this first frame
    // (no disk read); the given provider is the fallback.
    final Widget picture = standInPhoto(image, c);
    return IgnorePointer(
      key: layerKey,
      child: sized
          ? Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Positioned.fromRect(
                  rect: viewerFitRect(c!, window),
                  child: ClipRect(child: picture),
                ),
              ],
            )
          : SizedBox.expand(child: picture),
    );
  }
}
