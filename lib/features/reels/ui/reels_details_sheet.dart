/// The Details sheet, opened by tapping the info row (D51.2; mockup
/// `detailsHTML`): the fork's info overlay contents (`ReelsInfoOverlay.kt`)
/// as a sheet (a side panel on tablets): title and "duration · height ·
/// plays · date", then Like and Open in player, the rating (only when
/// above 0), performers, studio and tags that open their pages, and the
/// markers behind one compact "Markers (n)" row (D27.3) that seek. The
/// Quality section (D84.14) remembers the Reels surface's pick per server.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_kind.dart';
import '../../feed/engine/feed_models.dart' show FeedPost;
import '../../feed/state/feed_likes.dart';
import '../../scene/ui/scene_format.dart';
import '../../scene/ui/scene_rating.dart' show SceneRatingInput;
import '../domain/reels_domain.dart';
import 'reels_runtime.dart';
import 'reels_sheets.dart';

class ReelsDetailsSheet extends ConsumerStatefulWidget {
  const ReelsDetailsSheet({
    super.key,
    required this.detail,
    required this.missing,
    required this.side,
    required this.onNavigate,
    required this.onMarker,
    required this.onOpenPlayer,
    required this.onClose,
  });

  /// Null while loading.
  final SceneDetail? detail;

  /// The scene could not be loaded.
  final bool missing;

  /// Drawn as the tablet side panel.
  final bool side;
  final ValueChanged<ReelsDestination> onNavigate;
  final ValueChanged<double> onMarker;
  final ValueChanged<String> onOpenPlayer;
  final VoidCallback onClose;

  @override
  ConsumerState<ReelsDetailsSheet> createState() => _ReelsDetailsSheetState();
}

class _ReelsDetailsSheetState extends ConsumerState<ReelsDetailsSheet> {
  bool _markersOpen = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final SceneDetail? d = widget.detail;
    if (d == null) {
      // A failed load shows its message in the same place (the fork has no
      // failure state). While loading, placeholders in the final shape (D212).
      return ReelsSheetFrame(
        title: l.reelsDetails,
        side: widget.side,
        onClose: widget.onClose,
        children: <Widget>[
          if (widget.missing)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: StashTokens.space6),
              child: Text(
                l.reelsInfoMissing,
                key: const ValueKey<String>('reels-info-loading'),
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textMuted),
              ),
            )
          else
            _loadingRows(l),
        ],
      );
    }
    final SceneCard c = d.card;
    return ReelsSheetFrame(
      title: c.displayTitle,
      subtitle: _subtitle(l, c),
      side: widget.side,
      onClose: widget.onClose,
      children: <Widget>[_actions(l, c), ..._content(l, p, d)],
    );
  }

  /// D212: the sheet while the scene loads, in its final shape: the action
  /// row, then section labels and link rows. The words stay as the
  /// screen-reader label only.
  Widget _loadingRows(AppLocalizations l) => SkeletonRegion(
    key: const ValueKey<String>('reels-info-loading'),
    semanticLabel: l.reelsLoading,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: StashTokens.space1),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < 3; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: StashTokens.space2),
                const SkeletonBox(
                  width: 96,
                  height: 36,
                  radius: StashTokens.radiusMd,
                ),
              ],
            ],
          ),
        ),
        for (int section = 0; section < 2; section++) ...<Widget>[
          const Padding(
            padding: EdgeInsets.only(top: StashTokens.space4, bottom: 4),
            child: SkeletonBox(width: 72, height: StashTokens.space3),
          ),
          for (int row = 0; row < 2; row++) ...<Widget>[
            if (row > 0) const SizedBox(height: StashTokens.space2),
            const Row(
              children: <Widget>[
                SkeletonBox(width: 32, height: 32, shape: BoxShape.circle),
                SizedBox(width: StashTokens.space3),
                Expanded(child: SkeletonLines(lines: 1)),
              ],
            ),
          ],
        ],
      ],
    ),
  );

  /// "0:48 · 1080p · 5 plays · Jun 12, 2024" (parts that exist).
  String _subtitle(AppLocalizations l, SceneCard c) {
    final double? dur = c.durationSeconds;
    final int? height = c.primaryFile?.height;
    final PartialDate? date = c.date;
    return <String>[
      if (dur != null) formatReelsTime((dur * 1000).round()),
      if (height != null && height > 0) l.reelsHeight(height),
      l.reelsPlays(c.playCount),
      if (date != null) SceneFormat.partialDate(l, date),
    ].join(' · ');
  }

  Widget _actions(AppLocalizations l, SceneCard c) {
    final FeedPost post = feedLikePostOfScene(
      c.id,
      card: c,
      title: c.displayTitle,
    );
    final bool liked = ref.watch(feedLikedProvider(post.key));
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: StashTokens.space1),
      child: Wrap(
        spacing: StashTokens.space2,
        children: <Widget>[
          ReelsSheetAction(
            key: const ValueKey<String>('reels-details-like'),
            icon: liked
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            iconColor: liked ? p.like : null,
            label: liked ? l.reelsLiked : l.feedLike,
            toggled: liked,
            onTap: () {
              StashHaptics.light();
              ref.read(feedLikesProvider.notifier).set(post, liked: !liked);
            },
          ),
          ReelsSheetAction(
            key: const ValueKey<String>('reels-details-player'),
            icon: Icons.fullscreen_rounded,
            label: l.feedOpenPlayer,
            onTap: () => widget.onOpenPlayer(c.id),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(AppLocalizations l, StashPalette p, SceneDetail d) {
    final SceneCard c = d.card;
    final int? rating = c.rating100;
    return <Widget>[
      // Fork: only a positive rating (`ReelsInfoOverlay.kt:127`).
      if (rating != null && rating > 0) ...<Widget>[
        ReelsSheetSection(l.reelsRatingSection),
        _stars(l, p, rating),
      ],
      if (c.performers.isNotEmpty) ...<Widget>[
        ReelsSheetSection(l.reelsPerformers),
        for (final PerformerRef x in c.performers)
          _linkRow(
            l,
            p,
            ReelsDestination(BrowseKind.performer.segment, x.id, x.name),
            leading: const _Avatar(),
          ),
      ],
      if (c.studio != null) ...<Widget>[
        ReelsSheetSection(l.reelsStudio),
        _linkRow(
          l,
          p,
          ReelsDestination(
            BrowseKind.studio.segment,
            c.studio!.id,
            c.studio!.name,
          ),
        ),
      ],
      if (c.tags.isNotEmpty) ...<Widget>[
        ReelsSheetSection(l.reelsTags),
        Wrap(
          spacing: 6,
          children: <Widget>[
            for (final EntityRef t in c.tags)
              ReelsSheetChip(
                key: ValueKey<String>('reels-info-tag-${t.id}'),
                label: t.name,
                selected: false,
                square: true,
                onTap: () => widget.onNavigate(
                  ReelsDestination(BrowseKind.tag.segment, t.id, t.name),
                ),
              ),
          ],
        ),
      ],
      // D27.3: markers only when the scene has some, behind one compact
      // row; opened, each marker seeks and closes the sheet.
      if (d.markers.isNotEmpty) ...<Widget>[
        const SizedBox(height: StashTokens.space2),
        ReelsSheetRow(
          key: const ValueKey<String>('reels-info-markers'),
          onTap: () => setState(() => _markersOpen = !_markersOpen),
          semanticLabel: l.reelsMarkers(d.markers.length),
          divider: _markersOpen,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l.reelsMarkers(d.markers.length),
                  style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                ),
              ),
              AnimatedRotation(
                turns: _markersOpen ? 0.5 : 0,
                duration: StashMotion.of(context, StashTokens.durChevron),
                curve: StashTokens.easeSheet,
                child: Icon(
                  Icons.expand_more,
                  size: StashTokens.iconSm,
                  color: p.textTertiary,
                ),
              ),
            ],
          ),
        ),
        if (_markersOpen)
          for (final SceneMarkerCard m in d.markers) _markerRow(l, p, m),
      ],
    ];
  }

  /// Performer / studio row: optional avatar, the name, a quiet "View ›".
  Widget _linkRow(
    AppLocalizations l,
    StashPalette p,
    ReelsDestination e, {
    Widget? leading,
  }) {
    return ReelsSheetRow(
      key: ValueKey<String>('reels-info-${e.kind}-${e.id}'),
      onTap: () => widget.onNavigate(e),
      semanticLabel: e.name,
      isLink: true,
      child: Row(
        children: <Widget>[
          if (leading != null) ...<Widget>[
            leading,
            const SizedBox(width: StashTokens.space3),
          ],
          Expanded(
            child: Text(
              e.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textPrimary, fontSize: 14.5),
            ),
          ),
          Text(
            l.reelsView,
            style: TextStyle(color: p.textTertiary, fontSize: 12),
          ),
          Icon(Icons.chevron_right_rounded, size: 18, color: p.textTertiary),
        ],
      ),
    );
  }

  Widget _markerRow(AppLocalizations l, StashPalette p, SceneMarkerCard m) {
    final String time = formatReelsTime((m.seconds * 1000).round());
    final String name = m.title.isEmpty ? m.primaryTag.name : m.title;
    return ReelsSheetRow(
      key: ValueKey<String>('reels-info-marker-${m.id}'),
      onTap: () => widget.onMarker(m.seconds),
      semanticLabel: l.reelsMarkerRow(time, name),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 52,
            child: Text(
              time,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textPrimary, fontSize: 14.5),
            ),
          ),
        ],
      ),
    );
  }

  /// The rating, read only, in the server's scale with its number (D153;
  /// was five whole stars).
  Widget _stars(AppLocalizations l, StashPalette p, int rating100) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: SceneRatingInput(
      controlKey: const ValueKey<String>('reels-info-rating'),
      rating100: rating100,
      size: StashTokens.iconSm,
    ),
  );
}

/// Performer avatar: a 32 dp circle with a person icon.
class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return DecoratedBox(
      key: const ValueKey<String>('reels-info-avatar'),
      decoration: BoxDecoration(color: p.raised, shape: BoxShape.circle),
      child: SizedBox.square(
        dimension: 32,
        child: Icon(Icons.person, size: 18, color: p.textTertiary),
      ),
    );
  }
}
