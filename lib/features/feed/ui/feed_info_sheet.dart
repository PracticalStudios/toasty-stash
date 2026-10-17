/// "Info" from a Feed card's menu (FEED-PORT-SPEC §15 info panel): the
/// scene's first file (path, size, duration, resolution, frame rate, bit
/// rate, codecs, modified) or the gallery's folder, image count, date and
/// photographer, formatted as the add-on does.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_sheet.dart';
import '../data/feed_source.dart';
import '../domain/feed_info_format.dart';
import '../domain/feed_items.dart';
import 'feed_card_parts.dart';

Future<void> showFeedInfoSheet(
  BuildContext context,
  WidgetRef ref,
  FeedItem item,
) {
  final AppLocalizations l = AppLocalizations.of(context);
  final FeedSource? source = ref.read(feedSourceProvider);
  return showBrowseSheet<void>(
    context,
    title: item.post.title,
    // Long content (D60.5): a full page on phones, a side panel on tablets.
    tall: true,
    body: (BuildContext sheet) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        0,
        StashTokens.space4,
        StashTokens.space4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // The studio / performer / tag links left the card (D109 M1).
          FeedLinkChips(
            item: item,
            padding: const EdgeInsetsDirectional.only(
              bottom: StashTokens.space2,
            ),
            onBeforeOpen: () => Navigator.of(sheet).pop(),
          ),
          item.isScene
              ? _SceneInfo(item: item, source: source)
              : _GalleryInfo(gallery: item.gallery, l: l),
        ],
      ),
    ),
  );
}

String _modTime(BuildContext context, DateTime? t) => t == null
    ? feedInfoMissing
    : DateFormat.yMd(Localizations.localeOf(context).toString())
          .add_jms()
          .format(t.toLocal());

class _SceneInfo extends StatefulWidget {
  const _SceneInfo({required this.item, required this.source});

  final FeedItem item;
  final FeedSource? source;

  @override
  State<_SceneInfo> createState() => _SceneInfoState();
}

class _SceneInfoState extends State<_SceneInfo> {
  late final Future<Result<SceneDetail?>>? _detail = widget.source?.sceneDetail(
    widget.item.id,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return FutureBuilder<Result<SceneDetail?>>(
      future: _detail,
      builder:
          (BuildContext context, AsyncSnapshot<Result<SceneDetail?>> snap) {
            // D182 Q2 A: loading, failure and the details crossfade.
            final SceneDetail? d = snap.data?.valueOrNull;
            final MediaFileInfo? f = d?.card.primaryFile;
            return StashStateSwap(
              phase: !snap.hasData
                  ? 'loading'
                  : f == null
                  ? 'error'
                  : 'content',
              child: _state(context, l, snap),
            );
          },
    );
  }

  Widget _state(
    BuildContext context,
    AppLocalizations l,
    AsyncSnapshot<Result<SceneDetail?>> snap,
  ) {
    if (!snap.hasData) {
      return Padding(
        padding: const EdgeInsets.all(StashTokens.space5),
        child: Center(child: StashSpinner(semanticLabel: l.feedInfoLoading)),
      );
    }
    final SceneDetail? d = snap.data!.valueOrNull;
    final MediaFileInfo? f = d?.card.primaryFile;
    if (d == null || f == null) {
      return StateBlock(
        kind: StateBlockKind.error,
        title: l.feedInfoFailed,
        compact: true,
      );
    }
    return FeedInfoTable(
      rows: <(String, String)>[
        (l.feedInfoPath, f.path ?? f.basename),
        (l.feedInfoSize, formatBytes(f.sizeBytes)),
        (l.feedInfoDuration, formatDurationLong(f.durationSeconds)),
        (l.feedInfoResolution, formatDimensions(f.width, f.height)),
        (l.feedInfoFrameRate, formatFps(f.frameRate)),
        (l.feedInfoBitRate, formatBitrate(f.bitRate)),
        (l.feedInfoVideoCodec, f.videoCodec ?? feedInfoMissing),
        (l.feedInfoAudioCodec, f.audioCodec ?? feedInfoMissing),
        (l.feedInfoModified, _modTime(context, f.modTime)),
      ],
      spoken: <String, String>{
        if (formatDimensions(f.width, f.height) != feedInfoMissing)
          l.feedInfoResolution: SpokenForms.dimensions(
            l,
            f.width,
            f.height,
          ),
      },
    );
  }
}

class _GalleryInfo extends StatelessWidget {
  const _GalleryInfo({required this.gallery, required this.l});

  final GalleryCard? gallery;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final GalleryCard? g = gallery;
    if (g == null) {
      return StateBlock(
        kind: StateBlockKind.error,
        title: l.feedInfoFailed,
        compact: true,
      );
    }
    final GalleryFileInfo? file = g.files.isEmpty ? null : g.files.first;
    return FeedInfoTable(
      rows: <(String, String)>[
        (
          l.feedInfoPath,
          g.folderPath ?? file?.path ?? file?.basename ?? feedInfoMissing,
        ),
        (l.feedInfoImages, '${g.imageCount}'),
        (l.feedInfoSize, formatBytes(file?.sizeBytes)),
        (l.feedInfoDate, g.date?.raw ?? feedInfoMissing),
        (l.feedInfoPhotographer, g.photographer ?? feedInfoMissing),
        (l.feedInfoModified, _modTime(context, file?.modTime)),
      ],
    );
  }
}

/// Label / value rows; long values wrap.
class FeedInfoTable extends StatelessWidget {
  const FeedInfoTable({
    super.key,
    required this.rows,
    this.spoken = const <String, String>{},
  });

  final List<(String, String)> rows;

  /// Screen-reader text per row label, where it differs from the value
  /// (the "1920 × 1080" size is spoken "1920 by 1080", D240).
  final Map<String, String> spoken;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final (String label, String value) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: StashTokens.space2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: t.labelMedium?.copyWith(color: p.textMuted)),
                const SizedBox(height: StashTokens.space1),
                if (spoken[label] != null)
                  Spoken(
                    label: spoken[label]!,
                    child: SelectableText(value, style: t.bodyMedium),
                  )
                else
                  SelectableText(value, style: t.bodyMedium),
              ],
            ),
          ),
      ],
    );
  }
}
