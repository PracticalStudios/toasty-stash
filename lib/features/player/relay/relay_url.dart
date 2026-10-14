/// Mapping between upstream media URLs and loopback relay URLs
/// (ADR-08 Amendment 1).
///
/// A relay URL keeps the upstream location readable in its path:
///
/// ```text
/// http://127.0.0.1:<port>/<token>/o/<scheme>/<host>/<port>/<upstream path>?<upstream query>
/// ```
///
/// Keeping the path readable (instead of encoding the whole URL into one
/// segment) means a relative reference inside a manifest — including DASH
/// `$Number$` templates the player fills in itself — still resolves to the
/// correct upstream location when the player resolves it against the relay
/// URL.
///
/// A direct file whose start may be served from the video start cache
/// (D44) carries its cache key in the path instead of the `o` marker:
///
/// ```text
/// http://127.0.0.1:<port>/<token>/c/<start key>/<open id>/<scheme>/<host>/<port>/<path>
/// ```
///
/// The open id names one player open of that file (D44 review r2 N-1):
/// the relay keeps its stale-byte guard per open, so one player's reopen
/// never lifts the guard of another player that still holds an old start.
/// The key and the id never go upstream; only direct files (no manifests,
/// so no relative children) use this form.
library;

import '../../../data/media/video_start_cache.dart' show VideoStartKey;

/// An unwrapped relay request: the upstream URL and, for a direct file
/// with a start-cache key, that key and the player open ([open]).
typedef RelayTarget = ({Uri url, String? startKey, String? open});

/// Encodes and decodes relay URLs for one relay instance.
class RelayUrlCodec {
  RelayUrlCodec({required this.port, required this.token});

  /// Loopback port the relay listens on.
  final int port;

  /// Per-session random path token. Requests without it are rejected.
  final String token;

  static const String _marker = 'o';
  static const String _startMarker = 'c';
  static final RegExp _openId = RegExp(r'^[A-Za-z0-9_-]{1,32}$');

  /// `http://127.0.0.1:<port>/<token>` — every relay URL starts with it.
  String get prefix => 'http://127.0.0.1:$port/$token';

  /// Relay URL for an absolute http(s) [upstream] URL.
  Uri wrap(Uri upstream) => Uri.parse(wrapString(
      upstream.scheme.toLowerCase(),
      upstream.host,
      upstream.port,
      _pathAndQuery(upstream)));

  /// Relay URL for a direct file [upstream] whose start is cached under
  /// [startKey] (a [VideoStartKey]), for the player open [open]; a plain
  /// [wrap] when the key or the id is not valid.
  Uri wrapStart(Uri upstream, String startKey, {required String open}) {
    if (!VideoStartKey.isValid(startKey) || !_openId.hasMatch(open)) {
      return wrap(upstream);
    }
    final String plain = wrap(upstream).toString();
    return Uri.parse(
      '$prefix/$_startMarker/$startKey/$open'
      '${plain.substring(prefix.length + 1 + _marker.length)}',
    );
  }

  /// Relay URL string built from parts. [rest] is the upstream path plus
  /// optional query, kept verbatim (it may contain DASH `$...$` templates).
  String wrapString(String scheme, String host, int port, String rest) {
    final String r = rest.isEmpty ? '/' : (rest.startsWith('/') ? rest : '/$rest');
    return '$prefix/$_marker/$scheme/${Uri.encodeComponent(host.toLowerCase())}/$port$r';
  }

  /// Upstream URL for a request whose path (still percent-encoded) is
  /// [rawPath] and whose query (still encoded) is [rawQuery]; null when the
  /// path does not carry this relay's token or is malformed.
  Uri? unwrap(String rawPath, String rawQuery) =>
      unwrapTarget(rawPath, rawQuery)?.url;

  /// [unwrap] plus the start-cache key and open id of a `c` URL (null for
  /// `o`).
  RelayTarget? unwrapTarget(String rawPath, String rawQuery) {
    List<String> parts = rawPath.split('/');
    // ['', token, 'o', scheme, host, port, ...rest]
    // ['', token, 'c', key, open, scheme, host, port, ...rest]
    if (parts.length < 6) return null;
    if (!constantTimeEquals(parts[1], token)) return null;
    String? startKey;
    String? open;
    if (parts[2] == _startMarker) {
      if (parts.length < 8 ||
          !VideoStartKey.isValid(parts[3]) ||
          !_openId.hasMatch(parts[4])) {
        return null;
      }
      startKey = parts[3];
      open = parts[4];
      parts = <String>[parts[0], parts[1], _marker, ...parts.skip(5)];
    }
    if (parts[2] != _marker) return null;
    final String scheme = parts[3].toLowerCase();
    if (scheme != 'http' && scheme != 'https') return null;
    final String host;
    try {
      host = Uri.decodeComponent(parts[4]);
    } on ArgumentError {
      return null;
    }
    if (host.isEmpty) return null;
    final int? p = int.tryParse(parts[5]);
    if (p == null || p <= 0 || p > 65535) return null;
    final String path = '/${parts.skip(6).join('/')}';
    final String hostPart = host.contains(':') ? '[$host]' : host;
    final String q = rawQuery.isEmpty ? '' : '?$rawQuery';
    final Uri? url = Uri.tryParse('$scheme://$hostPart:$p$path$q');
    return url == null ? null : (url: url, startKey: startKey, open: open);
  }

  /// Whether [rawPath] starts with this relay's token.
  bool hasToken(String rawPath) {
    final List<String> parts = rawPath.split('/');
    return parts.length > 1 && constantTimeEquals(parts[1], token);
  }

  static String _pathAndQuery(Uri u) {
    final String path = u.path.isEmpty ? '/' : u.path;
    return u.hasQuery ? '$path?${u.query}' : path;
  }
}

/// Compares two strings in time that depends only on their lengths, so a
/// local app probing the relay cannot learn the token byte by byte.
bool constantTimeEquals(String a, String b) {
  if (a.length != b.length) return false;
  int diff = 0;
  for (int i = 0; i < a.length; i++) {
    diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return diff == 0;
}
