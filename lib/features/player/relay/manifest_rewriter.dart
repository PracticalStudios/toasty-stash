/// Rewrites HLS and DASH manifests so every child location points back at
/// the loopback relay (ADR-08 Amendment 1). The player then never talks to
/// the network directly and every request goes through the relay's key rule.
library;

import 'relay_url.dart';

/// Kind of manifest detected from a response.
enum ManifestKind { hls, dash }

/// Detects a manifest from the response content type and the URL path.
/// Returns null for plain media (segments, progressive files, images).
ManifestKind? detectManifest(String? contentType, Uri url) {
  final String ct = (contentType ?? '').toLowerCase();
  final String path = url.path.toLowerCase();
  if (ct.contains('mpegurl') || path.endsWith('.m3u8')) return ManifestKind.hls;
  if (ct.contains('dash+xml') || path.endsWith('.mpd')) return ManifestKind.dash;
  return null;
}

/// Turns manifest references into relay URLs.
class ManifestRewriter {
  ManifestRewriter(this.codec);

  final RelayUrlCodec codec;

  static final RegExp _schemeRe = RegExp(r'^([A-Za-z][A-Za-z0-9+.\-]*):');
  static final RegExp _absRe =
      RegExp(r'^(https?)://([^/?#]*)(.*)$', caseSensitive: false);
  static final RegExp _hlsUriAttr = RegExp(r'(^|[:,])URI="([^"]*)"');
  static final RegExp _dashAttr = RegExp(
      r'''(\s)(media|initialization|sourceURL|index|xlink:href|href)(\s*=\s*)(["'])(.*?)\4''');
  static final RegExp _dashText = RegExp(
      r'(<(BaseURL|Location|PatchLocation)\b[^>]*>)([^<]*)(</\2>)');

  /// Routes one manifest reference through the relay.
  ///
  /// * absolute http(s) and protocol-relative references are always routed;
  /// * root-relative references (`/scene/1/x.ts`) are routed on [base]'s
  ///   origin, because resolved against a relay URL they would land on the
  ///   relay root;
  /// * other relative references are routed only when [relativeToo] is set
  ///   (HLS); DASH leaves them relative so they resolve against the nearest
  ///   `BaseURL`, which is itself a relay URL;
  /// * non-http schemes (`data:`, `skd:`) are left unchanged (null).
  String? route(String reference, Uri base, {required bool relativeToo}) {
    final String t = reference.trim();
    if (t.isEmpty) return null;
    if (t.startsWith('//')) {
      return _routeAbsolute('${base.scheme}:$t');
    }
    final Match? scheme = _schemeRe.firstMatch(t);
    if (scheme != null) {
      final String s = scheme[1]!.toLowerCase();
      if (s != 'http' && s != 'https') return null;
      return _routeAbsolute(t);
    }
    if (t.startsWith('/')) {
      return codec.wrapString(base.scheme.toLowerCase(), base.host, base.port, t);
    }
    if (!relativeToo) return null;
    final Uri resolved;
    try {
      resolved = base.resolve(t);
    } on FormatException {
      return null;
    }
    return codec.wrap(resolved).toString();
  }

  String? _routeAbsolute(String t) {
    final Match? m = _absRe.firstMatch(t);
    if (m == null) return null;
    final String scheme = m[1]!.toLowerCase();
    String authority = m[2]!;
    final int at = authority.lastIndexOf('@');
    if (at >= 0) authority = authority.substring(at + 1); // drop userinfo
    String host;
    int? port;
    if (authority.startsWith('[')) {
      final int close = authority.indexOf(']');
      if (close < 0) return null;
      host = authority.substring(1, close);
      final String after = authority.substring(close + 1);
      if (after.startsWith(':')) port = int.tryParse(after.substring(1));
    } else {
      final int colon = authority.lastIndexOf(':');
      if (colon >= 0) {
        host = authority.substring(0, colon);
        port = int.tryParse(authority.substring(colon + 1));
        if (port == null) return null;
      } else {
        host = authority;
      }
    }
    if (host.isEmpty) return null;
    port ??= scheme == 'https' ? 443 : 80;
    return codec.wrapString(scheme, host, port, m[3]!);
  }

  /// Rewrites an HLS master or media playlist: every URI line and every
  /// `URI="..."` attribute (EXT-X-KEY, EXT-X-MAP, EXT-X-MEDIA,
  /// EXT-X-I-FRAME-STREAM-INF, EXT-X-PART, ...). [base] is the upstream URL
  /// the playlist was finally served from (after redirects).
  String rewriteHls(String text, Uri base) {
    final List<String> lines = text.split('\n');
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < lines.length; i++) {
      String line = lines[i];
      if (line.endsWith('\r')) line = line.substring(0, line.length - 1);
      final String trimmed = line.trim();
      String result = line;
      if (trimmed.isEmpty) {
        result = line;
      } else if (trimmed.startsWith('#')) {
        if (trimmed.startsWith('#EXT')) {
          result = line.replaceAllMapped(_hlsUriAttr, (Match m) {
            final String? r = route(m[2]!, base, relativeToo: true);
            return r == null ? m[0]! : '${m[1]}URI="$r"';
          });
        }
      } else {
        result = route(trimmed, base, relativeToo: true) ?? line;
      }
      out.write(result);
      if (i < lines.length - 1) out.write('\n');
    }
    return out.toString();
  }

  /// Rewrites a DASH MPD: `BaseURL`/`Location`/`PatchLocation` text and the
  /// `media`, `initialization`, `sourceURL`, `index` and `href` attributes.
  String rewriteDash(String text, Uri base) {
    String routeXml(String escaped) {
      final String raw = escaped
          .replaceAll('&quot;', '"')
          .replaceAll('&apos;', "'")
          .replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>')
          .replaceAll('&amp;', '&');
      final String? r = route(raw, base, relativeToo: false);
      if (r == null) return escaped;
      return r
          .replaceAll('&', '&amp;')
          .replaceAll('"', '&quot;')
          .replaceAll("'", '&apos;')
          .replaceAll('<', '&lt;')
          .replaceAll('>', '&gt;');
    }

    final String withText = text.replaceAllMapped(_dashText,
        (Match m) => '${m[1]}${routeXml(m[3]!)}${m[4]}');
    return withText.replaceAllMapped(_dashAttr,
        (Match m) => '${m[1]}${m[2]}${m[3]}${m[4]}${routeXml(m[5]!)}${m[4]}');
  }
}
