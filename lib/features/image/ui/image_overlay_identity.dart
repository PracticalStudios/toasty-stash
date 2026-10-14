part of 'image_overlay.dart';

/// Diameter of a performer portrait and side of the studio logo (D160
/// Q2 A): inside the same 34 dp pill, no enlarged chip.
const double _identitySize = 24;

/// A picture of [_identitySize] that keeps the loading look while it
/// loads and after any failure (D150): never initials, never a glyph.
Widget _identityPicture(
  BuildContext context,
  ImageProvider<Object> image, {
  BoxFit fit = BoxFit.cover,
  Alignment alignment = Alignment.topCenter,
}) {
  final double dpr = MediaQuery.devicePixelRatioOf(context);
  const Widget loading = MediaPlaceholder();
  return StashPicture(
    image: ResizeImage(image, width: (_identitySize * dpr).round()),
    fit: fit,
    alignment: alignment,
    frameBuilder: (BuildContext c, Widget img, int? frame, bool sync) =>
        sync || frame != null ? img : loading,
    failure: (BuildContext c) => loading,
  );
}

/// A performer link with their portrait (D160 Q2 A): a 24 dp circle
/// inside the same 34 dp glass pill, the name beside it. Tap opens the
/// performer; long press (writes on) offers removal.
class _PersonChip extends StatelessWidget {
  const _PersonChip({
    super.key,
    required this.label,
    required this.picture,
    required this.onTap,
    this.onLongPress,
  });

  final String label;
  final ImageProvider<Object> picture;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final Color ink = viewerMediaInk(p);
    return StashPressable(
      onTap: onTap,
      onLongPress: onLongPress,
      isLink: true,
      semanticLabel: label,
      excludeSemantics: true,
      borderRadius: const BorderRadius.all(Radius.circular(999)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _GlassInk.personFill,
          border: Border.all(color: _GlassInk.edge),
          borderRadius: const BorderRadius.all(Radius.circular(999)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _GlassPill.height),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              StashTokens.space1,
              StashTokens.space1,
              10,
              StashTokens.space1,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ClipOval(
                  child: SizedBox.square(
                    key: const ValueKey<String>('image-person-portrait'),
                    dimension: _identitySize,
                    child: _identityPicture(context, picture),
                  ),
                ),
                const SizedBox(width: StashTokens.space1 + 2),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (Theme.of(context).textTheme.labelLarge ??
                                const TextStyle())
                            .copyWith(
                              color: ink,
                              fontWeight: FontWeight.w500,
                              shadows: _GlassInk.shadows(p),
                            ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The studio under the performers (D160 Q2 A): its small logo (24 dp,
/// on a light tile, as logos are drawn for light pages) or the studio
/// icon when it has none, and the name. Tap opens the studio.
class _StudioLine extends StatelessWidget {
  const _StudioLine({required this.name, required this.onTap, this.logo});

  final String name;
  final ImageProvider<Object>? logo;
  final VoidCallback onTap;

  /// Light tile behind a logo.
  static const Color tile = StashTokens.viewerLogoTile;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final Color ink = viewerMediaInk(p);
    final ImageProvider<Object>? image = logo;
    return StashPressable(
      onTap: onTap,
      isLink: true,
      semanticLabel: name,
      excludeSemantics: true,
      pressScale: StashTokens.pressScaleRow,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.radiusSm),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _GlassPill.height),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox.square(
              key: const ValueKey<String>('image-studio-logo'),
              dimension: _identitySize,
              child: image == null
                  ? Icon(
                      Icons.business_outlined,
                      size: StashTokens.iconXs,
                      color: ink.withValues(alpha: _GlassInk.mutedAlpha),
                    )
                  : ClipRRect(
                      borderRadius: const BorderRadius.all(Radius.circular(4)),
                      child: ColoredBox(
                        color: tile,
                        child: _identityPicture(
                          context,
                          image,
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: StashTokens.space2),
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    (Theme.of(context).textTheme.bodyMedium ??
                            const TextStyle())
                        .copyWith(
                          color: ink,
                          fontWeight: FontWeight.w500,
                          shadows: _GlassInk.shadows(p),
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The expandable File info (D160 Q2 A): one line, "File info · JPEG ·
/// 3.2 MB", that opens to every file fact. Closed on each new photo.
class _FileInfo extends StatefulWidget {
  const _FileInfo({super.key, required this.summary, required this.body});

  final String summary;
  final Widget body;

  @override
  State<_FileInfo> createState() => _FileInfoState();
}

class _FileInfoState extends State<_FileInfo> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme tt = Theme.of(context).textTheme;
    final Color ink = viewerMediaInk(p);
    final Color muted = ink.withValues(alpha: _GlassInk.mutedAlpha);
    final Duration d = StashMotion.of(
      context,
      _open ? StashTokens.durAccordionOpen : StashTokens.durAccordionClose,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        StashPressable(
          key: const ValueKey<String>('image-file-info-toggle'),
          onTap: () => setState(() => _open = !_open),
          semanticLabel: widget.summary,
          expanded: _open,
          excludeSemantics: true,
          pressScale: StashTokens.pressScaleRow,
          borderRadius: const BorderRadius.all(
            Radius.circular(StashTokens.radiusSm),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _GlassPill.height),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Flexible(
                  child: Text(
                    widget.summary,
                    style: (tt.bodyMedium ?? const TextStyle()).copyWith(
                      color: muted,
                      fontWeight: FontWeight.w600,
                      shadows: _GlassInk.shadows(p),
                    ),
                  ),
                ),
                const SizedBox(width: StashTokens.space1),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: d,
                  child: Icon(
                    Icons.expand_more_rounded,
                    size: StashTokens.iconSm,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Reduced motion: a zero-duration AnimatedSize re-dirties itself
        // during its own layout, so return the child directly (the same
        // pattern player_settings_menu.dart uses).
        if (d == Duration.zero)
          _open
              ? KeyedSubtree(
                  key: const ValueKey<String>('image-file-info-facts'),
                  child: widget.body,
                )
              : const SizedBox(width: double.infinity)
        else
          ClipRect(
            child: AnimatedSize(
              duration: d,
              curve: StashTokens.easeEmphasized,
              alignment: AlignmentDirectional.topStart,
              child: _open
                  ? KeyedSubtree(
                      key: const ValueKey<String>('image-file-info-facts'),
                      child: widget.body,
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ),
      ],
    );
  }
}
