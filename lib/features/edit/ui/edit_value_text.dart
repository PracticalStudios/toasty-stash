import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/edit_fields.dart';
import '../domain/edit_forms.dart';
import 'edit_strings.dart';

/// A stored-form value of [f] as one line of text for comparisons (scrape
/// compare, merge preview); [empty] when there is no value.
String describeEditValue(
  AppLocalizations l,
  EditFieldSpec f,
  Object? v, {
  required String empty,
}) {
  String names(Object? list) => <String>[
    if (list is List)
      for (final Object? x in list)
        if (x is Map) '${x['name'] ?? x['id'] ?? ''}' else '$x',
  ].where((String s) => s.trim().isNotEmpty).join(', ');

  if (v == null || v == '' || (v is List && v.isEmpty)) return empty;
  final String text = switch (f.type) {
    EditFieldType.text || EditFieldType.multiline || EditFieldType.date => '$v',
    EditFieldType.wholeNumber =>
      v is num ? EditStrings.number(l, v.round()) : '$v',
    EditFieldType.decimal => v is num ? formatEditDecimal(v.toDouble()) : '$v',
    EditFieldType.duration => v is num ? formatEditDuration(v.round()) : '$v',
    EditFieldType.time => v is num ? formatEditTime(v.toDouble()) : '$v',
    EditFieldType.choice => EditStrings.choice(l, f.key, '$v'),
    EditFieldType.rating =>
      v is num ? '${formatEditDecimal(v / 20)} / 5' : '$v',
    EditFieldType.toggle => v == true ? l.browseEditorYes : empty,
    EditFieldType.textList => names(v),
    EditFieldType.linkOne => v is Map ? '${v['name'] ?? v['id']}' : '$v',
    EditFieldType.linkMany ||
    EditFieldType.sceneGroups ||
    EditFieldType.groupLinks => names(v),
    EditFieldType.stashIds => <String>[
      if (v is List)
        for (final Object? x in v)
          if (x is Map)
            '${Uri.tryParse('${x['endpoint']}')?.host ?? x['endpoint']}: '
                '${x['stash_id']}',
    ].join(', '),
    EditFieldType.customFields =>
      v is Map
          ? <String>[
              for (final MapEntry<Object?, Object?> e in v.entries)
                '${e.key}: ${e.value}',
            ].join(', ')
          : '$v',
  };
  return text.trim().isEmpty ? empty : text;
}

/// Longest data URL a preview decodes (characters).
const int kMaxPreviewDataUrl = 12 * 1024 * 1024;

/// An image for a scraped URL without the app reaching a remote site:
/// a data URL is decoded on the device, a URL on the session origin loads
/// through the session's image loader (API key only there), and any other
/// URL is not fetched at all — the server downloads it when the draft is
/// saved — so a placeholder with its host shows instead.
ImageProvider<Object>? scrapedImageProvider(
  String url,
  SessionImageLoader? loader, {
  int cacheWidth = 480,
}) {
  final String u = url.trim();
  if (u.startsWith('data:')) {
    // A data URL over ~12 MB (about 9 MB of image) is not decoded here.
    if (u.length > kMaxPreviewDataUrl) return null;
    final Uint8List? bytes = Uri.tryParse(u)?.data?.contentAsBytes();
    if (bytes == null || bytes.isEmpty) return null;
    return ResizeImage(MemoryImage(bytes), width: cacheWidth);
  }
  final Uri? uri = Uri.tryParse(u);
  if (uri == null || loader == null) return null;
  if (!(uri.isScheme('http') || uri.isScheme('https'))) return null;
  if (!loader.media.isSessionOrigin(uri)) return null;
  final ImageProvider<Object>? p = loader.provider(u);
  return p == null ? null : ResizeImage(p, width: cacheWidth);
}

/// The host a remote scraped image comes from; null for data URLs and
/// session images.
String? remoteImageHost(String url, SessionImageLoader? loader) {
  final String u = url.trim();
  if (u.startsWith('data:')) return null;
  final Uri? uri = Uri.tryParse(u);
  if (uri == null || !uri.hasAuthority) return null;
  if (loader != null && loader.media.isSessionOrigin(uri)) return null;
  return uri.host;
}

/// A scraped image (see [scrapedImageProvider]), [width] wide at
/// [aspect]; the decoded image is kept while the widget lives.
class ScrapedImage extends ConsumerStatefulWidget {
  const ScrapedImage({
    super.key,
    required this.url,
    this.width = 96,
    this.aspect = 16 / 9,
    this.semanticLabel,
  });

  final String url;
  final double width;
  final double aspect;
  final String? semanticLabel;

  @override
  ConsumerState<ScrapedImage> createState() => _ScrapedImageState();
}

class _ScrapedImageState extends ConsumerState<ScrapedImage> {
  ImageProvider<Object>? _image;
  String? _host;
  String? _for;
  SessionImageLoader? _forLoader;

  /// Resolved once per URL and loader (B2-13): a preview built before the
  /// session loader existed resolves again when it arrives.
  void _resolve(SessionImageLoader? loader) {
    if (_for == widget.url && identical(_forLoader, loader)) return;
    _for = widget.url;
    _forLoader = loader;
    final double dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2;
    _image = scrapedImageProvider(
      widget.url,
      loader,
      cacheWidth: (widget.width * dpr).round().clamp(64, 1024),
    );
    _host = remoteImageHost(widget.url, loader);
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    _resolve(ref.watch(sessionImageLoaderProvider));
    final ImageProvider<Object>? image = _image;
    return SizedBox(
      width: widget.width,
      child: AspectRatio(
        aspectRatio: widget.aspect,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(StashTokens.radiusSm),
          child: image != null
              ? MediaImage(image: image, semanticLabel: widget.semanticLabel)
              : ColoredBox(
                  color: p.fill,
                  child: Semantics(
                    label: widget.semanticLabel ?? _host,
                    child: Center(
                      child: Icon(
                        _host == null
                            ? Icons.image_outlined
                            : Icons.cloud_download_outlined,
                        size: StashTokens.iconSm,
                        color: p.textMuted,
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
