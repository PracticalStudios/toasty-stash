import 'server_address.dart';

/// Forgiving address cleaner for the connect screen (D51.1, landing
/// round 2 "Address rules"). Accepts whatever a user types or pastes and
/// works out the Stash addresses worth trying, in order of preference:
///
/// * full-width characters (`１９２．１６８`), ideographic full stops,
///   zero-width characters and no-break spaces are turned into plain text;
///   quotes or brackets around the address are dropped;
/// * scheme typos (`http//`, `htp:`, `https;//`) are fixed; a non-web
///   scheme (`ftp://`) is refused with its own message;
/// * a space, `;` or `,` before the port reads as `:`; commas in an IPv4
///   address read as dots; leading zeros are removed;
/// * a bare IPv6 address gets its brackets;
/// * a pasted web-UI page (`/scenes?sortby=…`) is cut at the first Stash
///   route, keeping a reverse-proxy prefix (`/stash`);
/// * `user:pass@` is taken out and handed to the sign-in step instead of
///   being refused (it is never stored);
/// * no port: 9999 (Stash's default) first, then the scheme's default; no
///   scheme: https first, then http; a single-word host also tries
///   `name.local`.
///
/// Pure and synchronous: O(length of the input), no I/O.
AddressClean cleanAddress(String raw) => _Cleaner(raw).run();

/// Stash web-UI routes. A pasted page address is cut before the first one.
const List<String> _routes = <String>[
  'scenes',
  'performers',
  'studios',
  'tags',
  'groups',
  'movies',
  'images',
  'galleries',
  'markers',
  'scenemarkers',
  'settings',
  'stats',
  'graphql',
  'playground',
  'login',
  'scenefilter',
  'scene',
];

/// Stash's default port.
const int kStashDefaultPort = 9999;

/// What the cleaner changed, for the "what the app did" line.
enum CleanNote {
  fullWidth,
  schemeFixed,
  portRead,
  userInfo,
  ipv6Brackets,
  commas,
  leadingZeros,
  droppedPath,
  defaultPortTried,
  bothSchemesTried,
}

/// An address that will be tried but most likely isn't what the user
/// means.
enum CleanWarning {
  /// `localhost`, `127.x`, `[::1]`: that is the phone itself.
  thisDevice,

  /// `10.0.2.2` only reaches the PC from inside the Android emulator.
  emulatorOnly,
}

/// Why the input can't be used yet.
enum CleanProblem {
  /// The start of an IPv4 address (`192.168.1`): waits for more.
  partial,

  /// One of the four numbers is over 255.
  numberOver255,

  /// A scheme that isn't http or https (`ftp://`).
  notWeb,

  /// Characters no address can hold.
  invalid,

  /// A port outside 1..65535.
  badPort,
}

/// Outcome of [cleanAddress].
sealed class AddressClean {
  const AddressClean();
}

/// Nothing typed.
final class CleanEmpty extends AddressClean {
  const CleanEmpty();
}

/// The input can't be used; [scheme] names a refused non-web scheme.
final class CleanRejected extends AddressClean {
  const CleanRejected(this.problem, {this.scheme});
  final CleanProblem problem;
  final String? scheme;
}

/// A usable address and the candidates to try, best first.
final class CleanAccepted extends AddressClean {
  const CleanAccepted({
    required this.host,
    required this.candidates,
    required this.cleaned,
    this.port,
    this.scheme,
    this.prefix = '',
    this.username,
    this.password,
    this.notes = const <CleanNote>[],
    this.warning,
    this.droppedPath,
    this.fixedScheme,
    this.readPort,
  });

  /// Lowercase host; an IPv6 literal keeps its brackets.
  final String host;
  final int? port;

  /// `http` or `https` when the input named one.
  final String? scheme;

  /// Reverse-proxy path prefix (`/stash`), or empty.
  final String prefix;

  /// From `user:pass@`; memory only, pre-fills the sign-in step.
  final String? username;
  final String? password;

  final List<CleanNote> notes;
  final CleanWarning? warning;

  /// The page part that was left out (`/scenes?sortby=date`).
  final String? droppedPath;

  /// The scheme typo that was fixed (`http//`).
  final String? fixedScheme;

  /// The separator read as the port (`;9999`).
  final String? readPort;

  /// Every address to try, in order of preference (never empty).
  final List<ServerAddress> candidates;

  /// The cleaned text: `[scheme://]host[:port][prefix]`.
  final String cleaned;

  /// The input left the port to the app.
  bool get portMissing => port == null;

  /// The input left http/https to the app.
  bool get schemeMissing => scheme == null;

  bool get hasUserInfo => username != null;

  /// Candidates that may be contacted right away: https, or plain http on
  /// the local network. Plain http to a public host waits for the user's
  /// explicit opt-in (SECURITY-PRIVACY §2); nothing is sent there before.
  List<ServerAddress> get safeCandidates => <ServerAddress>[
    for (final ServerAddress a in candidates)
      if (!a.needsCleartextOptIn) a,
  ];

  /// Plain-http candidates to a public host (need the opt-in).
  List<ServerAddress> get cleartextCandidates => <ServerAddress>[
    for (final ServerAddress a in candidates)
      if (a.needsCleartextOptIn) a,
  ];
}

class _Cleaner {
  _Cleaner(this.raw);

  final String raw;
  final List<CleanNote> notes = <CleanNote>[];

  static final RegExp _scheme = RegExp(
    r'^(h?t{1,3}p{1,2}s?)(://|:/|//|;//|:(?=[a-z\[])|/(?=[a-z0-9]))',
    caseSensitive: false,
  );
  static final RegExp _otherScheme = RegExp(
    r'^([a-z][a-z0-9+.\-]*)://',
    caseSensitive: false,
  );

  AddressClean run() {
    String s = _plain(raw);
    final String before = s;
    s = s
        .trim()
        .replaceAll(RegExp(r'''^["'<({]+|["'>)}]+$'''), '')
        .trim();
    if (s.isEmpty) return const CleanEmpty();
    s = s.replaceFirstMapped(
      RegExp(r'(\d)\s+(\d{2,5})\s*$'),
      (Match m) => '${m[1]}:${m[2]}',
    );
    s = s.replaceAll(RegExp(r'\s+'), '');
    if (before.trim() != raw.trim() && RegExp(r'[^\x00-\x7f]').hasMatch(raw)) {
      notes.add(CleanNote.fullWidth);
    }

    String? scheme;
    String? fixedScheme;
    final Match? m = _scheme.firstMatch(s);
    if (m != null && RegExp(r'^h|^tt', caseSensitive: false).hasMatch(m[1]!)) {
      scheme = m[1]!.toLowerCase().endsWith('s') ? 'https' : 'http';
      if (!RegExp(r'^https?://$', caseSensitive: false).hasMatch(m[0]!)) {
        fixedScheme = m[0];
        notes.add(CleanNote.schemeFixed);
      }
      s = s.substring(m[0]!.length);
    } else {
      final Match? other = _otherScheme.firstMatch(s);
      if (other != null) {
        return CleanRejected(CleanProblem.notWeb, scheme: other[1]);
      }
    }

    String hp = s.split(RegExp(r'[/?#]')).first;
    final String rest = s.substring(hp.length);
    String? username;
    String? password;
    if (hp.contains('@')) {
      final int at = hp.lastIndexOf('@');
      final String user = hp.substring(0, at);
      hp = hp.substring(at + 1);
      final int colon = user.indexOf(':');
      username = _decode(colon < 0 ? user : user.substring(0, colon));
      password = colon < 0 ? null : _decode(user.substring(colon + 1));
      notes.add(CleanNote.userInfo);
    }

    String host = hp;
    String? port;
    String? readPort;
    final Match? v6 = RegExp(r'^\[([^\]]+)\](?::(\d+))?$').firstMatch(hp);
    if (v6 != null) {
      host = '[${v6[1]!.toLowerCase()}]';
      port = v6[2];
    } else if (':'.allMatches(hp).length > 1 &&
        !RegExp(r'[;,]\d+$').hasMatch(hp)) {
      host = '[${hp.toLowerCase()}]';
      notes.add(CleanNote.ipv6Brackets);
    } else {
      final Match? pm = RegExp(r'^(.*?)[:;,](\d{1,6})$').firstMatch(hp);
      if (pm != null && !RegExp(r'^\d+,\d+,\d+,\d+$').hasMatch(hp)) {
        host = pm[1]!;
        port = pm[2];
        final Match? odd = RegExp(r'[;,]\d+$').firstMatch(hp);
        if (odd != null) {
          readPort = odd[0];
          notes.add(CleanNote.portRead);
        }
      } else if (hp.endsWith(':')) {
        host = hp.substring(0, hp.length - 1);
      }
    }

    host = host.toLowerCase().replaceAll(RegExp(r'\.+$'), '');
    if (RegExp(r'^\d{1,3}(,\d{1,3}){3}$').hasMatch(host)) {
      host = host.replaceAll(',', '.');
      notes.add(CleanNote.commas);
    }
    if (RegExp(r'^\d{1,3}(\.\d{1,3}){0,2}\.?$').hasMatch(host)) {
      return const CleanRejected(CleanProblem.partial);
    }
    if (RegExp(r'^\d+(\.\d+){3}$').hasMatch(host)) {
      final List<int> parts = host.split('.').map(int.parse).toList();
      if (parts.any((int n) => n > 255)) {
        return const CleanRejected(CleanProblem.numberOver255);
      }
      final String plain = parts.join('.');
      if (plain != host) notes.add(CleanNote.leadingZeros);
      host = plain;
    }
    if (host.isEmpty || RegExp(r'[^a-z0-9.\-\[\]:%]').hasMatch(host)) {
      return const CleanRejected(CleanProblem.invalid);
    }
    int? portNumber;
    if (port != null) {
      portNumber = int.parse(port);
      if (portNumber < 1 || portNumber > 65535) {
        return const CleanRejected(CleanProblem.badPort);
      }
    }

    CleanWarning? warning;
    if (RegExp(r'^(localhost|127\.|\[::1\])').hasMatch(host)) {
      warning = CleanWarning.thisDevice;
    } else if (host == '10.0.2.2') {
      warning = CleanWarning.emulatorOnly;
    }

    // Path: cut at the first web-UI route, keep a proxy prefix.
    List<String> segs = rest
        .split(RegExp(r'[?#]'))
        .first
        .split('/')
        .where((String x) => x.isNotEmpty)
        .toList();
    final int cut = segs.indexWhere(
      (String x) => _routes.contains(x.toLowerCase()),
    );
    final String dropped = rest == '/' ? '' : rest;
    if (cut >= 0) segs = segs.sublist(0, cut);
    final String prefix = segs.isEmpty ? '' : '/${segs.join('/')}';
    String? droppedPath;
    if (dropped.isNotEmpty && dropped != prefix) {
      droppedPath = dropped;
      notes.add(CleanNote.droppedPath);
    }

    final List<String> schemes =
        scheme == null ? <String>['https', 'http'] : <String>[scheme];
    final List<int?> ports =
        portNumber == null ? <int?>[kStashDefaultPort, null] : <int?>[portNumber];
    final List<String> hosts = <String>[
      host,
      if (!host.contains('.') && !host.startsWith('[') && host != 'localhost')
        '$host.local',
    ];
    final List<ServerAddress> candidates = <ServerAddress>[];
    final Set<String> seen = <String>{};
    for (final String pre in prefix.isEmpty ? <String>[''] : <String>[prefix, '']) {
      for (final String h in hosts) {
        for (final int? p in ports) {
          for (final String sc in schemes) {
            final ServerAddress? a = ServerAddress.tryParse(
              '$sc://$h${p == null ? '' : ':$p'}$pre',
            );
            if (a != null && seen.add(a.canonical)) candidates.add(a);
          }
        }
      }
    }
    if (candidates.isEmpty) return const CleanRejected(CleanProblem.invalid);
    if (portNumber == null) notes.add(CleanNote.defaultPortTried);
    if (scheme == null) notes.add(CleanNote.bothSchemesTried);
    return CleanAccepted(
      host: host,
      port: portNumber,
      scheme: scheme,
      prefix: prefix,
      username: username,
      password: password,
      notes: List<CleanNote>.unmodifiable(notes),
      warning: warning,
      droppedPath: droppedPath,
      fixedScheme: fixedScheme,
      readPort: readPort,
      candidates: List<ServerAddress>.unmodifiable(candidates),
      cleaned: '${scheme == null ? '' : '$scheme://'}$host'
          '${portNumber == null ? '' : ':$portNumber'}$prefix',
    );
  }

  /// Full-width forms (U+FF01..U+FF5E) and the ideographic space become
  /// ASCII (the part of NFKC an address needs); ideographic and halfwidth
  /// full stops and the ideographic comma become dots; zero-width
  /// characters and no-break spaces become spaces.
  static String _plain(String input) {
    final StringBuffer out = StringBuffer();
    for (final int c in input.runes) {
      if (c >= 0xFF01 && c <= 0xFF5E) {
        out.writeCharCode(c - 0xFEE0);
      } else if (c == 0x3000) {
        out.write(' ');
      } else if (c == 0x3002 || c == 0xFF61 || c == 0x3001) {
        out.write('.');
      } else if ((c >= 0x200B && c <= 0x200D) || c == 0xFEFF || c == 0xA0) {
        out.write(' ');
      } else {
        out.writeCharCode(c);
      }
    }
    return out.toString();
  }

  static String _decode(String s) {
    try {
      return Uri.decodeComponent(s);
    } on ArgumentError {
      return s;
    } on FormatException {
      return s;
    }
  }
}
