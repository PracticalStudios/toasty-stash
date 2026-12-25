import 'dart:convert';

import '../../core/result.dart';
import '../graphql/stash_link.dart' show ApiKeyOriginLink;
import 'server_address.dart';

/// Reverse-proxy settings of one server (D115): a proxy sign-in (basic
/// auth) and custom request headers, for a Stash behind nginx, Caddy,
/// Traefik, Cloudflare Access (service token) and the like.
///
/// Every value is a secret, handled like the API key (SECURITY-PRIVACY §1):
/// kept only in the secure credential store under `servers/<id>/proxy`
/// ([proxyStorageKey]), never in the plain server list, never logged
/// ([toString] names headers only), never exported. Sent only to the saved
/// server's origin ([ProxyHeaders]).
class ProxySettings {
  const ProxySettings({
    this.username = '',
    this.password = '',
    this.headers = const <ProxyHeader>[],
  });

  /// No proxy sign-in and no custom headers.
  static const ProxySettings none = ProxySettings();

  /// Proxy sign-in user; empty = no proxy sign-in.
  final String username;
  final String password;

  /// Custom headers, in the order the user entered them.
  final List<ProxyHeader> headers;

  bool get hasSignIn => username.isNotEmpty;

  bool get isEmpty => !hasSignIn && headers.isEmpty;
  bool get isNotEmpty => !isEmpty;

  /// The headers these settings add to a request to the server: the
  /// custom ones plus `Authorization: Basic …` for the proxy sign-in
  /// (RFC 7617, UTF-8). Call [validate] first; invalid settings are
  /// never saved.
  Map<String, String> get requestHeaders => <String, String>{
    for (final ProxyHeader h in headers) h.name.trim(): h.value.trim(),
    if (hasSignIn)
      'Authorization':
          'Basic ${base64Encode(utf8.encode('$username:$password'))}',
  };

  /// The first problem, or null when the settings may be saved and sent.
  ProxySettingsProblem? validate() {
    if (username.contains(':')) {
      return const ProxySettingsProblem(ProxyProblemKind.colonInUsername);
    }
    if (!hasSignIn && password.isNotEmpty) {
      return const ProxySettingsProblem(ProxyProblemKind.passwordWithoutUser);
    }
    // The sign-in travels base64-encoded (UTF-8), so any printable
    // character works, accents included; only control characters (line
    // breaks) are refused.
    if (_hasControl(username) || _hasControl(password)) {
      return const ProxySettingsProblem(ProxyProblemKind.badValue);
    }
    final Set<String> seen = <String>{};
    for (int i = 0; i < headers.length; i++) {
      final ProxyHeader h = headers[i];
      final String name = h.name.trim();
      final ProxyProblemKind? kind = switch (name) {
        '' => ProxyProblemKind.emptyName,
        _ when !_isToken(name) => ProxyProblemKind.badName,
        _ when isReservedHeaderName(name) => ProxyProblemKind.reservedName,
        _ when hasSignIn && name.toLowerCase() == 'authorization' =>
          ProxyProblemKind.authorizationWithSignIn,
        _ when !seen.add(name.toLowerCase()) => ProxyProblemKind.duplicateName,
        _ when h.value.trim().isEmpty => ProxyProblemKind.emptyValue,
        _ when !_isHeaderValue(h.value.trim()) => ProxyProblemKind.badValue,
        _ => null,
      };
      if (kind != null) return ProxySettingsProblem(kind, row: i);
    }
    return null;
  }

  /// Secure-store form (only ever written to the credential store).
  String encode() => jsonEncode(<String, Object>{
    'v': 1,
    if (hasSignIn) 'user': username,
    if (hasSignIn) 'pass': password,
    'headers': <List<String>>[
      for (final ProxyHeader h in headers) <String>[h.name, h.value],
    ],
  });

  /// Reads [encode]'s form; anything unreadable reads as [none] (a broken
  /// entry never blocks the server, the proxy then answers 401).
  static ProxySettings decode(String? raw) {
    if (raw == null || raw.isEmpty) return none;
    try {
      final Object? j = jsonDecode(raw);
      if (j is! Map<String, dynamic>) return none;
      final Object? list = j['headers'];
      return ProxySettings(
        username: j['user'] is String ? j['user'] as String : '',
        password: j['pass'] is String ? j['pass'] as String : '',
        headers: <ProxyHeader>[
          if (list is List)
            for (final Object? e in list)
              if (e is List && e.length == 2 && e[0] is String && e[1] is String)
                ProxyHeader(e[0] as String, e[1] as String),
        ],
      );
    } on FormatException {
      return none;
    }
  }

  /// Names only: values are secrets and never appear in a log line.
  @override
  String toString() => 'ProxySettings(signIn: $hasSignIn, headers: '
      '${headers.map((ProxyHeader h) => h.name).join(', ')})';

  @override
  bool operator ==(Object other) =>
      other is ProxySettings &&
      other.username == username &&
      other.password == password &&
      _sameHeaders(other.headers, headers);

  @override
  int get hashCode => Object.hash(username, password, Object.hashAll(headers));

  static bool _sameHeaders(List<ProxyHeader> a, List<ProxyHeader> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// One custom header: a name and a (secret) value.
class ProxyHeader {
  const ProxyHeader(this.name, this.value);
  final String name;
  final String value;

  @override
  String toString() => 'ProxyHeader($name)';

  @override
  bool operator ==(Object other) =>
      other is ProxyHeader && other.name == name && other.value == value;

  @override
  int get hashCode => Object.hash(name, value);
}

/// Why proxy settings can't be saved.
enum ProxyProblemKind {
  emptyName,
  badName,
  reservedName,
  duplicateName,
  authorizationWithSignIn,
  emptyValue,
  badValue,
  colonInUsername,
  passwordWithoutUser,

  /// The address moved to another host: saved values were cleared and
  /// must be typed again for [ProxySettingsProblem.host] (review M1).
  reenterValues,
}

class ProxySettingsProblem {
  const ProxySettingsProblem(this.kind, {this.row, this.host});
  final ProxyProblemKind kind;

  /// Index of the header row at fault; null for the sign-in fields.
  final int? row;

  /// The new host, for [ProxyProblemKind.reenterValues].
  final String? host;
}

/// Header names the app sets itself, or that would break a request or the
/// WebSocket upgrade: never taken from the user (compared ignoring case).
const Set<String> kReservedHeaderNames = <String>{
  'apikey',
  'host',
  'range',
  'if-range',
  'content-type',
  'content-length',
  'content-encoding',
  'transfer-encoding',
  'accept',
  'accept-encoding',
  'connection',
  'keep-alive',
  'upgrade',
  'te',
  'trailer',
  'expect',
  'origin',
  'proxy-connection',
  // The app's own local response marker (kProxyHeadersSentMarker in
  // stash_client.dart); reserved so a user header never shares its name.
  'x-champ-proxy-headers-sent',
};

/// Whether [name] may not be used as a custom header ([kReservedHeaderNames]
/// and every `Sec-WebSocket-*` name).
bool isReservedHeaderName(String name) {
  final String n = name.trim().toLowerCase();
  return kReservedHeaderNames.contains(n) || n.startsWith('sec-websocket-');
}

/// RFC 9110 token characters.
bool _isToken(String s) => RegExp(r"^[!#$%&'*+\-.^_`|~0-9A-Za-z]+$").hasMatch(s);

/// Control characters other than tab (CR, LF, NUL, DEL, C1).
bool _hasControl(String s) =>
    RegExp(r'[\x00-\x08\x0A-\x1F\x7F-\x9F]').hasMatch(s);

/// Visible ASCII, space and tab only: no CR/LF (header injection), no
/// control or non-ASCII characters (dart:io would refuse them).
bool _isHeaderValue(String s) => RegExp(r'^[\t\x20-\x7E]*$').hasMatch(s);

/// A server's proxy headers bound to its origin (`scheme://host:port`).
/// [forUrl] hands them out only for a URL on exactly that origin, so a
/// redirect or a media URL on another host never receives them; every
/// request path asks it per request and per redirect hop.
///
/// Plain data, so it can be sent to the media relay's worker isolate.
class ProxyHeaders {
  ProxyHeaders._(this.origin, Map<String, String> headers)
    : headers = Map<String, String>.unmodifiable(headers);

  const ProxyHeaders._none() : origin = null, headers = const <String, String>{};

  /// Headers for [address] from [settings] (empty settings = [none]).
  factory ProxyHeaders.forServer(ServerAddress address, ProxySettings settings) {
    if (settings.isEmpty) return none;
    final String? origin = ApiKeyOriginLink.originOf(address.base);
    if (origin == null) return none;
    return ProxyHeaders._(origin, settings.requestHeaders);
  }

  /// No proxy headers anywhere.
  static const ProxyHeaders none = ProxyHeaders._none();

  /// Normalized origin the headers belong to; null for [none].
  final String? origin;
  final Map<String, String> headers;

  bool get isEmpty => headers.isEmpty;
  bool get isNotEmpty => headers.isNotEmpty;

  /// Lowercased names, for stripping them from a request that must not
  /// carry them.
  Set<String> get lowerNames => <String>{
    for (final String n in headers.keys) n.toLowerCase(),
  };

  /// The headers when [url] is on [origin], else none.
  Map<String, String> forUrl(Uri url) {
    if (headers.isEmpty) return const <String, String>{};
    return ApiKeyOriginLink.originOf(url) == origin
        ? headers
        : const <String, String>{};
  }

  /// Whether a request to [url] gets the headers.
  bool appliesTo(Uri url) => forUrl(url).isNotEmpty;

  @override
  String toString() => 'ProxyHeaders($origin: ${headers.keys.join(', ')})';
}

/// Stash 0.32's own two refusals, matched on the exact answer
/// (`internal/api/authentication.go` and `request_ip.go`): the 403 is plain
/// text or `{"error": ...}` by the Accept header, the 400 plain text. Any
/// other 403 or 400 is null.
StashBlock? stashBlockOf(int status, String body) {
  const String publicAccess =
      'Access denied: Stash cannot be accessed from public IPs when '
      'authentication is not configured';
  String text = body.trim();
  if (status == 400) {
    return text == 'Invalid IP address' ? StashBlock.untrustedProxy : null;
  }
  if (status != 403) return null;
  if (text.startsWith('{')) {
    try {
      final Object? json = jsonDecode(text);
      if (json is Map && json['error'] is String) {
        text = json['error'] as String;
      }
    } on FormatException {
      return null;
    }
  }
  return text == publicAccess ? StashBlock.publicAccess : null;
}

/// Classifies a refusal that came from a reverse proxy rather than from
/// Stash (D115), or null when it reads like Stash's own answer (or like
/// nothing proxy-specific):
///
/// * 401 with `WWW-Authenticate: Basic` → the proxy's sign-in; Stash
///   itself always answers `WWW-Authenticate: FormBased`;
/// * 401 with any other non-Stash challenge, or with none while proxy
///   headers were sent → the proxy refused them;
/// * 403 without Stash's challenge or a GraphQL body while proxy headers
///   were sent → the proxy blocked the request;
/// * a redirect to another host → a login page (SSO, Cloudflare Access).
///
/// [headers] are lowercase-keyed response headers.
///
/// [stashChallenges] (review L4): the request went to Stash's `/graphql`,
/// where every supported Stash (v0.30.0 to v0.31.1 checked,
/// `internal/api/authentication.go`) answers a 401 with
/// `WWW-Authenticate: FormBased`; a 401 there without any challenge is
/// then the proxy's, even before proxy headers are configured. Not for
/// `/login`, whose wrong-password 401 carries no challenge.
ProxyFailure? proxyRefusalOf({
  required int status,
  required Map<String, String> headers,
  required Uri requestUrl,
  required bool proxyHeadersSent,
  bool graphQLBody = false,
  bool stashChallenges = false,
}) {
  final String challenge = (headers['www-authenticate'] ?? '').toLowerCase();
  final bool stash = challenge.contains('formbased');
  switch (status) {
    case 401:
      if (stash) return null;
      if (challenge.startsWith('basic') || challenge.contains(' basic')) {
        return const ProxyFailure(ProxyRefusal.signIn, status: 401);
      }
      if (challenge.isNotEmpty ||
          ((proxyHeadersSent || stashChallenges) && !graphQLBody)) {
        return const ProxyFailure(ProxyRefusal.refused, status: 401);
      }
      return null;
    case 403:
      if (stash || graphQLBody || !proxyHeadersSent) return null;
      return const ProxyFailure(ProxyRefusal.blocked, status: 403);
    case 301 || 302 || 303 || 307 || 308:
      final String? location = headers['location'];
      if (location == null || location.trim().isEmpty) return null;
      if (requestUrl.host.isEmpty) return null;
      final Uri? next = Uri.tryParse(location.trim());
      if (next == null) return null;
      final Uri target = requestUrl.resolveUri(next);
      if (target.host.isEmpty ||
          target.host.toLowerCase() == requestUrl.host.toLowerCase()) {
        return null;
      }
      return ProxyFailure(
        ProxyRefusal.loginPage,
        status: status,
        loginHost: target.host.toLowerCase(),
      );
  }
  return null;
}
