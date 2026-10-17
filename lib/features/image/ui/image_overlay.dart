import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_kind.dart';
import '../../feed/state/feed_likes.dart';
import '../../scene/ui/scene_format.dart';
import '../../scene/ui/scene_rating.dart';
import '../../feed/engine/feed_models.dart' show FeedPost;
import '../domain/slideshow_delay.dart';
import '../state/gallery_like_post.dart';
import '../state/slideshow_delay_row.dart';
import 'viewer_counter.dart' show viewerMediaInk;

part 'image_overlay_delay.dart';
part 'image_overlay_glass.dart';
part 'image_overlay_identity.dart';
part 'image_overlay_parts.dart';

/// Image details (fork `ImageOverlay` + `ImageDetailsHeader` +
/// `ImageControlsOverlay` + `ImageDetailsFooter`) as the "liquid glass"
/// overlay (D58.1 / D60.1, replacing the R34 raised sheet): the text sits
/// straight on the photo over a soft dim, legible through media text
/// shadows (D18) rather than panels. D160 Q2 A ("quiet glass +
/// identities"): a pinned back-arrow close, then title → quick facts
/// (date · resolution) → rating and O-count → the action row (filters,
/// rotate, slideshow, sort, More) between two hairlines, with the
/// slideshow delay row (Q3 A) sliding open under it → performers (24 dp
/// portraits) and the studio (small logo) → tags / galleries chips →
/// details (description, studio, code, photographer, position) → the
/// expandable File info (every file fact, duration and size included).
/// 48 dp targets throughout; lays out at 200% text. On expanded windows
/// it is a side pane on a sideways dim, so the image stays in view. Frame
/// and ways out: [_GlassFrame].
class ImageOverlay extends StatelessWidget {
  const ImageOverlay({
    super.key,
    required this.card,
    required this.detail,
    required this.detailFailed,
    required this.position,
    required this.total,
    required this.slideshowOn,
    required this.writesEnabled,
    this.pausedMessage,
    required this.actions,
    this.sidePane = false,
    this.bottomReserve = 0,
    this.topReserve = 0,
    this.detailOffline = false,
    this.serverBack = 0,
    this.detailReads,
    this.delaySeconds = 5,
    this.delayRow,
    this.pictureOf,
    this.galleryId,
  });

  final ImageCard card;
  final ImageDetail? detail;
  final bool detailFailed;

  /// The failed detail read could not reach the server: it is read again
  /// when [serverBack] changes, not on a timer (R6).
  final bool detailOffline;

  /// Bumped each time the server answers again.
  final int serverBack;

  /// Detail reads that succeeded so far; a change starts the quiet
  /// retry's backoff over.
  final int? detailReads;

  /// 0-based.
  final int position;
  final int total;
  final bool slideshowOn;
  final bool writesEnabled;
  final String? pausedMessage;
  final ImageOverlayActions actions;
  final bool sidePane;

  /// Zone at the window's bottom kept clear of text (dp from the bottom
  /// edge): the gallery counter's, which stays on top (D64).
  final double bottomReserve;

  /// D106.2: zone at the window's top kept clear of text and of the pinned
  /// close row (dp from the top edge) when the gallery counter is mirrored
  /// to the top. 0 otherwise.
  final double topReserve;

  /// The slideshow delay (seconds) the delay row shows (D160 Q3 A).
  final int delaySeconds;

  /// The delay row's open state; null: no row and no hold on Slideshow.
  final SlideshowDelayRowController? delayRow;

  /// Performer portraits and the studio logo (D160 Q2 A): the picture
  /// for a server image address, or null for none.
  final ImageProvider<Object>? Function(String? url)? pictureOf;

  /// The gallery the image is shown in (D184): its Feed like is the heart
  /// at the end of the glass bar. Null: no gallery, no heart.
  final String? galleryId;

  /// Side-pane width on expanded windows (content plus the soft lead-in
  /// of its sideways dim).
  static const double paneWidth = 440;

  /// Readable width of the full-screen overlay's content.
  static const double contentMaxWidth = 640;

  /// Space between a star's 48 dp target and its 24 dp glyph.
  static const double _ratingInset =
      (StashTokens.minTouchTarget - StashTokens.iconMd) / 2;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme tt = Theme.of(context).textTheme;
    final Color ink = viewerMediaInk(p);
    final Color muted = ink.withValues(alpha: _GlassInk.mutedAlpha);

    final ImageCard c = card;
    final MediaFileInfo? f = c.primaryFile;
    final MediaFileInfo? df = detail?.card.primaryFile;
    final int? size = df?.sizeBytes ?? f?.sizeBytes;
    final List<String> quick = <String>[
      if (c.date != null) SceneFormat.partialDate(l, c.date!),
    ];
    final String? details = detail?.details?.trim();
    final String? photographer = detail?.photographer?.trim();

    // Half the letterbox bars the fitted photo leaves top and bottom (dp):
    // the overlay's bands ramp the surface into that edge; 0 on the side
    // pane or when the file's shape is unknown (the photo fills).
    double band = 0;
    if (!sidePane && f != null && f.width > 0 && f.height > 0) {
      final Size window = MediaQuery.sizeOf(context);
      final Size fitted = applyBoxFit(
        BoxFit.contain,
        Size(f.width.toDouble(), f.height.toDouble()),
        window,
      ).destination;
      band = ((window.height - fitted.height) / 2).clamp(
        0.0,
        window.height / 2,
      );
    }

    Widget label(String text) => Semantics(
      header: true,
      child: Text(
        text,
        style: tt.labelMedium?.copyWith(
          shadows: _GlassInk.shadows(p),
          color: muted,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
      ),
    );

    Widget section(String key, String title, Widget child) => Padding(
      key: ValueKey<String>(key),
      padding: const EdgeInsets.only(top: StashTokens.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[label(title), child],
      ),
    );

    Widget? chips(
      String key,
      String title,
      BrowseKind kind,
      List<EntityRef> items,
    ) {
      if (items.isEmpty) return null;
      final bool removable =
          kind == BrowseKind.tag || kind == BrowseKind.performer;
      return section(
        key,
        title,
        Wrap(
          key: ValueKey<String>('$key-chips'),
          spacing: StashTokens.space2,
          children: <Widget>[
            for (final EntityRef e in items)
              if (kind == BrowseKind.performer &&
                  pictureOf?.call(e.imageUrl) != null)
                // D160 Q2 A: a 24 dp portrait inside the same 34 dp pill.
                _PersonChip(
                  key: ValueKey<String>('image-chip-${kind.segment}-${e.id}'),
                  label: e.name,
                  picture: pictureOf!(e.imageUrl)!,
                  onTap: () => actions.open(kind, e.id, e.name),
                  onLongPress: writesEnabled
                      ? () => actions.remove(kind, e)
                      : null,
                )
              else
                _GlassChip(
                  key: ValueKey<String>('image-chip-${kind.segment}-${e.id}'),
                  label: e.name,
                  icon: _icon(kind),
                  onTap: () => actions.open(kind, e.id, e.name),
                  onLongPress: removable && writesEnabled
                      ? () => actions.remove(kind, e)
                      : null,
                ),
          ],
        ),
      );
    }

    // D160 Q2 A: the studio under the performers, with its small logo.
    final EntityRef? studio = c.studio;
    final Widget? studioLine = studio == null
        ? null
        : Padding(
            key: const ValueKey<String>('image-studio-line'),
            padding: const EdgeInsets.only(top: StashTokens.space2),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _StudioLine(
                name: studio.name,
                logo: pictureOf?.call(studio.imageUrl),
                onTap: () =>
                    actions.open(BrowseKind.studio, studio.id, studio.name),
              ),
            ),
          );

    final List<Widget> facts = <Widget>[
      if (c.studio != null)
        _Fact(
          label: l.sceneFieldStudio,
          value: c.studio!.name,
          onTap: () =>
              actions.open(BrowseKind.studio, c.studio!.id, c.studio!.name),
        ),
      if ((c.code ?? '').isNotEmpty)
        _Fact(label: l.sceneFieldCode, value: c.code!),
      if (photographer != null && photographer.isNotEmpty)
        _Fact(
          label: l.imageFieldPhotographer,
          value: photographer,
          onTap: () => actions.openPhotographer(photographer),
        ),
      _Fact(
        label: l.imageFieldPosition,
        value: total > 0
            ? l.imagePosition(position + 1, total)
            : '${position + 1}',
      ),
    ];

    // D160 Q2 A: File info holds every file fact, the resolution,
    // duration and size the quick facts no longer show included.
    final double? seconds = f?.durationSeconds;
    final List<Widget> file = <Widget>[
      if (f != null && f.width > 0 && f.height > 0)
        _Fact(
          label: l.sceneFileResolution,
          value: '${f.width} × ${f.height}',
          spoken: SpokenForms.dimensions(l, f.width, f.height),
        ),
      if (seconds != null && seconds > 0)
        _Fact(label: l.sceneFileDuration, value: SceneFormat.duration(seconds)),
      if (df != null) ...<Widget>[
        if ((df.format ?? '').isNotEmpty)
          _Fact(label: l.sceneFileFormat, value: df.format!),
        if ((df.videoCodec ?? '').isNotEmpty)
          _Fact(label: l.sceneFileVideoCodec, value: df.videoCodec!),
        if ((df.audioCodec ?? '').isNotEmpty)
          _Fact(label: l.sceneFileAudioCodec, value: df.audioCodec!),
        if (df.sizeBytes != null)
          _Fact(
            label: l.sceneFileSize,
            value: SceneFormat.bytes(l, df.sizeBytes!),
          ),
      ] else if (size != null && size > 0)
        _Fact(label: l.sceneFileSize, value: SceneFormat.bytes(l, size)),
      _Fact(
        label: l.sceneFieldAdded,
        value: SceneFormat.dateTime(l, c.createdAt),
      ),
      _Fact(
        label: l.sceneFieldUpdated,
        value: SceneFormat.dateTime(l, c.updatedAt),
      ),
      _Fact(label: l.entityId, value: c.id),
      if ((df?.path ?? '').isNotEmpty)
        _Fact(label: l.sceneFilePath, value: df!.path!),
    ];

    Widget factWrap(List<Widget> items) => Padding(
      padding: const EdgeInsets.only(top: StashTokens.space2),
      child: Wrap(
        spacing: StashTokens.space5,
        runSpacing: StashTokens.space3,
        children: items,
      ),
    );

    final Widget body = Column(
      key: const ValueKey<String>('image-details-body'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            c.displayTitle,
            key: const ValueKey<String>('image-title'),
            style: (sidePane ? tt.titleLarge : tt.headlineSmall)?.copyWith(
              shadows: _GlassInk.shadows(p),
              color: ink,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ),
        if (quick.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: StashTokens.space2),
            child: Text(
              quick.join(' · '),
              key: const ValueKey<String>('image-quick-info'),
              style: tt.bodyMedium?.copyWith(
                shadows: _GlassInk.shadows(p),
                color: ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: StashTokens.space1),
          // The stars' 48 dp targets pad their glyphs; the first glyph
          // lines up with the text above.
          child: Transform.translate(
            offset: Offset(
              Directionality.of(context) == TextDirection.rtl
                  ? _ratingInset
                  : -_ratingInset,
              0,
            ),
            child: Wrap(
              key: const ValueKey<String>('image-rating-row'),
              spacing: StashTokens.space3,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                SceneRatingInput(
                  controlKey: const ValueKey<String>('image-rating'),
                  rating100: c.rating100,
                  onChanged: actions.rate,
                  enabled: writesEnabled,
                  numberColor: viewerMediaInk(StashPalette.of(context)),
                ),
                StashPressable(
                  key: const ValueKey<String>('image-o-count'),
                  onTap: writesEnabled ? actions.addO : null,
                  onLongPress: writesEnabled ? actions.oMenu : null,
                  semanticLabel: '${l.imageOAdd}, ${l.sceneOCount(c.oCounter)}',
                  excludeSemantics: true,
                  borderRadius: const BorderRadius.all(Radius.circular(999)),
                  child: _GlassPill(
                    icon: Icons.water_drop_outlined,
                    label: SceneFormat.number(l, c.oCounter),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (pausedMessage != null)
          Text(
            pausedMessage!,
            key: const ValueKey<String>('image-writes-paused'),
            style: tt.bodySmall?.copyWith(
              color: muted,
              shadows: _GlassInk.shadows(p),
            ),
          ),
        const SizedBox(height: StashTokens.space2),
        _OverlayControls(
          card: c,
          slideshowOn: slideshowOn,
          actions: actions,
          delayRow: delayRow,
          delaySeconds: delaySeconds,
          delayEnabled: writesEnabled,
          galleryId: galleryId,
        ),
        // D144.8 / D150: no failure block: the details that did not load
        // are read again quietly (R6); the panel simply shows what it has.
        if (detailFailed)
          QuietListRetry(
            key: const ValueKey<String>('image-detail-retry'),
            onRetry: actions.retryDetail,
            timed: !detailOffline,
            serverBack: serverBack,
            retryKey: c,
            reads: detailReads,
            child: const SizedBox.shrink(),
          ),
        ?chips(
          'image-section-performers',
          l.sceneSectionPerformers,
          BrowseKind.performer,
          <EntityRef>[
            for (final PerformerRef r in c.performers)
              EntityRef(id: r.id, name: r.name, imageUrl: r.imageUrl),
          ],
        ),
        ?studioLine,
        ?chips(
          'image-section-tags',
          l.sceneSectionTags,
          BrowseKind.tag,
          c.tags,
        ),
        ?chips(
          'image-section-galleries',
          l.sceneSectionGalleries,
          BrowseKind.gallery,
          c.galleries,
        ),
        if (details != null && details.isNotEmpty)
          section(
            'image-section-about',
            l.sceneSectionAbout,
            Padding(
              padding: const EdgeInsets.only(top: StashTokens.space1),
              child: StashPressable(
                key: const ValueKey<String>('image-details-text'),
                onTap: () => actions.showDetails(details),
                isButton: false,
                semanticHint: l.sceneShowMore,
                pressScale: StashTokens.pressScaleRow,
                child: Text(
                  details,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: tt.bodyLarge?.copyWith(
                    color: ink,
                    shadows: _GlassInk.shadows(p),
                  ),
                ),
              ),
            ),
          ),
        section(
          'image-section-details',
          l.sceneSectionDetails,
          factWrap(facts),
        ),
        Padding(
          key: const ValueKey<String>('image-footer'),
          padding: const EdgeInsets.only(top: StashTokens.space3),
          child: _FileInfo(
            key: ValueKey<String>('image-file-info-${c.id}'),
            summary: <String>[
              l.sceneSectionFiles,
              if ((df?.format ?? '').isNotEmpty) df!.format!,
              if (size != null && size > 0) SceneFormat.bytes(l, size),
            ].join(' · '),
            body: factWrap(file),
          ),
        ),
      ],
    );

    return Material(
      key: const ValueKey<String>('image-overlay'),
      type: MaterialType.transparency,
      child: _GlassFrame(
        sidePane: sidePane,
        closeLabel: l.imageDetailsClose,
        onClose: actions.close,
        gridLabel: l.imageShowGrid,
        onGrid: actions.grid,
        onDismiss: actions.hide,
        bottomReserve: bottomReserve,
        topReserve: topReserve,
        band: band,
        body: body,
      ),
    );
  }

  static IconData _icon(BrowseKind kind) => switch (kind) {
    BrowseKind.performer => Icons.person_outline_rounded,
    BrowseKind.tag => Icons.sell_outlined,
    BrowseKind.gallery => Icons.photo_library_outlined,
    BrowseKind.studio => Icons.business_outlined,
    _ => Icons.link_rounded,
  };
}
