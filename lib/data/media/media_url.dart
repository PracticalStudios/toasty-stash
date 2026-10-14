import '../connection/server_address.dart';

/// The one place every image / stream / caption URL returned by the server
/// passes through before it reaches a model (SECURITY-PRIVACY §2).
///
/// Rules, in order:
/// * null, blank, or a non-http(s) scheme -> null;
/// * a relative URL (`/scene/1/screenshot`) is placed under the session
///   base (`scheme://host:port/path`);
/// * an absolute URL on the session origin is kept;
/// * an absolute URL on another origin whose path is a Stash media route
///   (`/scene/…`, `/image/…`, `/performer/…`, …) is moved onto the session
///   origin — Stash builds these from the host it was reached by, which can
///   differ from the address the app uses (reverse proxy, loopback bind);
/// * any other absolute URL (an external site) is kept unchanged and is not
///   on the session origin, so the HTTP layer never sends the API key to it;
/// * an `apikey` query parameter is always removed: the key travels only in
///   the origin-scoped `ApiKey` header added by the HTTP layer.
class MediaUrlResolver {
  MediaUrlResolver(ServerAddress server) : _base = server.base;

  /// Resolver for a raw base URL (tests, tools).
  MediaUrlResolver.forBase(Uri base)
      : _base = Uri(
            scheme: base.scheme.toLowerCase(),
            host: base.host.toLowerCase(),
            port: base.port,
            path: base.path.endsWith('/')
                ? base.path.substring(0, base.path.length - 1)
                : base.path);

  final Uri _base;

  /// First path segments the Stash server serves media under.
  static const Set<String> stashMediaRoutes = <String>{
    'scene',
    'image',
    'gallery',
    'performer',
    'studio',
    'tag',
    'group',
    'movie',
    'downloads',
  };

  /// `scheme://host:port` of the session.
  String get origin => _originOf(_base);

  /// Resolved absolute URL string, or null when [raw] is unusable.
  String? resolve(String? raw) => resolveUri(raw)?.toString();

  /// Resolved absolute [Uri], or null when [raw] is unusable.
  Uri? resolveUri(String? raw) {
    if (raw == null) return null;
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final Uri? parsed = Uri.tryParse(trimmed);
    if (parsed == null) return null;

    Uri out;
    if (!parsed.hasScheme) {
      if (parsed.hasAuthority) return null; // protocol-relative: refuse
      out = _onSession(parsed.path, parsed);
    } else {
      final String scheme = parsed.scheme.toLowerCase();
      if (scheme != 'http' && scheme != 'https') return null;
      if (_originOf(parsed) == origin) {
        out = parsed;
      } else if (_isStashMediaPath(parsed.path)) {
        out = _onSession(parsed.path, parsed);
      } else {
        out = parsed;
      }
    }
    return _withoutApiKey(out);
  }

  /// Whether [url] (already resolved) is on the session origin — the only
  /// origin the HTTP layer may send the API key to.
  bool isSessionOrigin(Uri url) => _originOf(url) == origin;

  Uri _onSession(String path, Uri source) {
    final String basePath = _base.path;
    String p = path.startsWith('/') ? path : '/$path';
    if (basePath.isNotEmpty && !(p == basePath || p.startsWith('$basePath/'))) {
      p = '$basePath$p';
    }
    return Uri(
      scheme: _base.scheme,
      host: _base.host,
      port: _base.port,
      path: p,
      query: source.hasQuery ? source.query : null,
      fragment: source.hasFragment ? source.fragment : null,
    );
  }

  bool _isStashMediaPath(String path) {
    final List<String> segments =
        path.split('/').where((String s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return false;
    final List<String> baseSegments =
        _base.path.split('/').where((String s) => s.isNotEmpty).toList();
    int i = 0;
    if (baseSegments.isNotEmpty &&
        segments.length > baseSegments.length &&
        _startsWith(segments, baseSegments)) {
      i = baseSegments.length;
    }
    return stashMediaRoutes.contains(segments[i].toLowerCase());
  }

  static bool _startsWith(List<String> a, List<String> prefix) {
    for (int i = 0; i < prefix.length; i++) {
      if (a[i] != prefix[i]) return false;
    }
    return true;
  }

  static Uri _withoutApiKey(Uri url) {
    if (!url.hasQuery) return url;
    final List<String> kept = <String>[
      for (final String part in url.query.split('&'))
        if (part.isNotEmpty &&
            Uri.decodeQueryComponent(part.split('=').first).toLowerCase() !=
                'apikey')
          part,
    ];
    if (kept.length == url.query.split('&').where((s) => s.isNotEmpty).length) {
      return url;
    }
    return Uri(
      scheme: url.scheme,
      host: url.host,
      port: url.port,
      path: url.path,
      query: kept.isEmpty ? null : kept.join('&'),
      fragment: url.hasFragment ? url.fragment : null,
    );
  }

  static String _originOf(Uri url) =>
      '${url.scheme.toLowerCase()}://${url.host.toLowerCase()}:${url.port}';
}
