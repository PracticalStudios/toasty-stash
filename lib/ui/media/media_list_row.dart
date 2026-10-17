import 'package:flutter/material.dart';

import '../../app/shell/window_class.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/pressable.dart';
import '../ribbon/metadata_ribbon.dart';
import 'media_image.dart';

/// Dense list row for Browse list view, search results and queue rows
/// (prototype `.listrow`; tablet list rows carry a 3 dp ribbon under the
/// thumbnail).
///
/// Thumbnail 64×36 when the row is narrower than 600, 96×54 otherwise
/// (decided from the row's own width). Title, optional subtitle and meta
/// line, then caller [trailing] widgets (badges, favorite toggle).
///
/// States: default · pressed (0.985) · hovered · focused · selected (soft
/// accent fill + outline + check mark) · disabled · image loading/error
/// (via [MediaImage]).
class MediaListRow extends StatelessWidget {
  const MediaListRow({
    super.key,
    required this.title,
    required this.placeholderSeed,
    this.subtitle,
    this.meta,
    this.metaSpoken,
    this.image,
    this.standIn,
    this.imageBuilder,
    this.ribbon,
    this.trailing = const <Widget>[],
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.selectionMode = false,
    this.enabled = true,
    this.semanticLabel,
  });

  final String title;
  final String placeholderSeed;
  final String? subtitle;

  /// Third line, for example "1080p · 4 tags" (caller-joined).
  final String? meta;

  /// What a screen reader says for [meta] when it differs (D240).
  final String? metaSpoken;
  final ImageProvider<Object>? image;

  /// See [MediaImage.standIn].
  final ImageProvider<Object>? standIn;
  final MediaImageBuilder? imageBuilder;
  final MetadataRibbon? ribbon;
  final List<Widget> trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final bool selectionMode;
  final bool enabled;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme texts = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final bool wide = c.maxWidth >= WindowBreakpoints.medium;
        final double thumbW = wide
            ? StashTokens.listThumbWide
            : StashTokens.listThumbCompact;
        final Widget thumb = ClipRRect(
          borderRadius: const BorderRadius.all(
            Radius.circular(StashTokens.radiusSm),
          ),
          child: SizedBox(
            width: thumbW,
            height: thumbW / StashTokens.aspectLandscape,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                MediaImage(
                  image: image,
                  standIn: standIn,
                  builder: imageBuilder,
                  placeholderSeed: placeholderSeed,
                  placeholderLabel: title,
                ),
                if (ribbon != null && !ribbon!.isEmpty)
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    bottom: 0,
                    child: MetadataRibbon(
                      progress: ribbon!.progress,
                      markers: ribbon!.markers,
                      semanticLabel: ribbon!.semanticLabel,
                      placement: RibbonPlacement.feed,
                    ),
                  ),
              ],
            ),
          ),
        );
        final Widget text = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: texts.titleSmall,
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (texts.bodySmall ?? const TextStyle()).copyWith(
                  color: p.textMuted,
                ),
              ),
            if (meta != null)
              Text(
                meta!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (texts.labelSmall ?? const TextStyle()).copyWith(
                  color: p.textMuted,
                  fontWeight: FontWeight.w400,
                ),
              ),
          ],
        );
        final Widget row = Container(
          constraints: const BoxConstraints(
            minHeight: StashTokens.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space4,
            vertical: StashTokens.space2,
          ),
          decoration: BoxDecoration(
            color: selected ? p.actionSoft : Colors.transparent,
            border: Border(bottom: BorderSide(color: p.outlineVariant)),
          ),
          foregroundDecoration: selected
              ? BoxDecoration(border: Border.all(color: p.action))
              : null,
          child: Row(
            children: <Widget>[
              ExcludeSemantics(child: thumb),
              const SizedBox(width: StashTokens.space3),
              Expanded(child: ExcludeSemantics(child: text)),
              ...trailing,
              if (selectionMode)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: StashTokens.space2,
                  ),
                  child: Container(
                    width: StashTokens.selectionMark,
                    height: StashTokens.selectionMark,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? p.action : p.fillStrong,
                      border: Border.all(
                        color: selected ? p.action : p.outline,
                        width: StashTokens.focusRingWidth,
                      ),
                    ),
                    child: selected
                        ? Icon(
                            Icons.check_rounded,
                            size: StashTokens.iconXs,
                            color: p.onAction,
                          )
                        : null,
                  ),
                ),
            ],
          ),
        );
        final List<String> value = <String>[
          ?subtitle,
          ?(metaSpoken ?? meta),
          if (ribbon != null && !ribbon!.isEmpty) ribbon!.semanticLabel,
        ];
        return StashPressable(
          onTap: enabled ? onTap : null,
          onLongPress: enabled ? onLongPress : null,
          semanticLabel: semanticLabel ?? title,
          semanticValue: value.isEmpty ? null : value.join('\n'),
          selected: selectionMode || selected ? selected : null,
          pressScale: StashTokens.pressScaleRow,
          borderRadius: BorderRadius.zero,
          child: row,
        );
      },
    );
  }
}
