import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../graphql/__generated/operations/system.graphql.dart'
    show documentNodeQueryStats;
import '../graphql/stash_client.dart' show NoRedirectHttpClient;
import 'connection_tester.dart';
import 'raw_graphql.dart';
import 'server_address.dart';
import 'server_probe.dart';
import 'tls_trust.dart';

/// TCP connect test: does [host] accept a connection on [port] within
/// [timeout]? Throws [LocalNetworkBlocked] when Android refuses local
/// network access to the app.
typedef PortKnock = Future<bool> Function(
  String host,
  int port,
  Duration timeout,
);

/// Says whether the open port at [host] is a Stash, and which.
typedef StashHostCheck = Future<ScanHit?> Function(String host, int port);

/// The system refused the app access to the local network (a future
/// Android local-network permission, or an OS policy).
class LocalNetworkBlocked implements Exception {
  const LocalNetworkBlocked();
}

/// A Stash found on the network.
class ScanHit {
  const ScanHit({
    required this.address,
    this.version,
    this.locked = false,
    this.ownCertificate = false,
    this.savedSignInWorks = false,
    this.savedSignInRefused = false,
    this.savedVersion,
  });

  final ServerAddress address;

  /// Reported version for an open server.
  final String? version;

  /// Asks for sign-in (HTTP 401, confirmed by Stash's login page).
  final bool locked;

  /// https with a certificate the phone doesn't trust yet.
  final bool ownCertificate;

  /// The saved server's API key works here: the same Stash at a new
  /// address.
  final bool savedSignInWorks;

  /// The saved key was sent here and the server refused it (401/403).
  /// Unlike a timeout or an unreadable answer, this is the server saying
  /// the key is not its own: the host may be blocked.
  final bool savedSignInRefused;

  /// The server version the saved key proved (the authenticated version
  /// query's answer at [address]); null unless [savedSignInWorks]. The
  /// automatic recovery compares it against the remembered version
  /// before offering anything.
  final String? savedVersion;
}

/// Progress snapshot of one scan.
class ScanProgress {
  const ScanProgress({
    required this.checked,
    required this.total,
    this.hits = const <ScanHit>[],
    this.done = false,
    this.blocked = false,
  });

  final int checked;
  final int total;
  final List<ScanHit> hits;
  final bool done;

  /// Android refused local network access: nothing can be found.
  final bool blocked;
}

/// Default [PortKnock]: a plain `dart:io` socket, closed at once.
Future<bool> tcpKnock(String host, int port, Duration timeout) async {
  try {
    final Socket s = await Socket.connect(host, port, timeout: timeout);
    s.destroy();
    return true;
  } on SocketException catch (e) {
    // EPERM / EACCES: the OS refused the connection itself.
    final int? code = e.osError?.errorCode;
    if (code == 1 || code == 13) throw const LocalNetworkBlocked();
    return false;
  }
}

/// "Find on my network" (D51.1, D85.4): TCP connect to each of [ports] on
/// every host of the phone's /24, [concurrency] at a time with a
/// [knockTimeout] each, then the normal version check on each open port.
/// Hits stream in as they are found.
///
/// Cost (254 hosts × 3 ports, 128 at a time, 250 ms): about 6 knock
/// rounds ≈ 1.5 s plus the version checks ≈ 2–3 s for a /24; about
/// 254 × 3 × 2 small packets ≈ 100–150 KB, plus ~1 KB per hit; at most
/// 128 sockets open, about 1 MB of memory.
class NetworkScanner {
  NetworkScanner({
    required this.check,
    this.knock = tcpKnock,
    List<int>? ports,
    int? port,
    this.concurrency = 128,
    this.knockTimeout = const Duration(milliseconds: 250),
  }) : ports = ports ?? (port == null ? defaultPorts : <int>[port]);

  /// Test-build switch: `--dart-define=CHAMP_TEST_SCAN_PORT=7777` adds one
  /// more port to the default list (the project's local test server).
  /// Release builds leave it unset, so only the real Stash ports ship.
  static const int testScanPort = int.fromEnvironment('CHAMP_TEST_SCAN_PORT');

  /// Ports tried on each host, in order: 9999 first, then 9998 (D85.4),
  /// plus [testScanPort] in test builds. A host is listed at the first
  /// port that answers as Stash.
  static const List<int> defaultPorts = <int>[
    9999,
    9998,
    if (testScanPort >= 1 && testScanPort <= 65535) testScanPort,
  ];

  static const int kStashPort = 9999;

  final PortKnock knock;
  final StashHostCheck check;

  /// Ports tried on each host, in order.
  final List<int> ports;
  final int concurrency;
  final Duration knockTimeout;

  /// The single port, when the scan covers exactly one.
  int get port => ports.first;

  /// Scans `<prefix>1` .. `<prefix>254` ([prefix] ends with a dot),
  /// skipping [skipHost] (the phone itself). Each host tries [ports] in
  /// order and is listed once, at the first port that answers as Stash.
  /// Cancelling the subscription stops new connections at once (in-flight
  /// knocks end with [knockTimeout]; their answers are dropped).
  Stream<ScanProgress> scan(String prefix, {String? skipHost}) {
    late final StreamController<ScanProgress> out;
    bool stopped = false;
    final List<String> hosts = <String>[
      for (int i = 1; i <= 254; i++)
        if ('$prefix$i' != skipHost) '$prefix$i',
    ];
    final List<ScanHit> hits = <ScanHit>[];
    int next = 0;
    int checked = 0;
    bool blocked = false;

    void emit({bool done = false}) {
      if (stopped || out.isClosed) return;
      out.add(
        ScanProgress(
          checked: checked,
          total: hosts.length,
          hits: List<ScanHit>.unmodifiable(hits),
          done: done,
          blocked: blocked,
        ),
      );
    }

    Future<void> worker() async {
      while (!stopped && !blocked && next < hosts.length) {
        final String host = hosts[next++];
        for (final int p in ports) {
          if (stopped || blocked) break;
          bool open = false;
          try {
            open = await knock(host, p, knockTimeout);
          } on LocalNetworkBlocked {
            blocked = true;
            break;
          } catch (_) {
            open = false;
          }
          if (stopped || blocked) break;
          if (open) {
            final ScanHit? hit = await check(
              host,
              p,
            ).catchError((Object _) => null);
            if (stopped) return;
            if (hit != null) {
              hits.add(hit);
              break;
            }
          }
        }
        if (stopped) return;
        checked++;
        emit();
      }
    }

    Future<void> run() async {
      emit();
      await Future.wait(<Future<void>>[
        for (int w = 0; w < concurrency && w < hosts.length; w++) worker(),
      ]);
      if (!stopped) {
        emit(done: true);
        await out.close();
      }
    }

    out = StreamController<ScanProgress>(
      onListen: () => unawaited(run()),
      onCancel: () => stopped = true,
    );
    return out.stream;
  }
}

/// Default [StashHostCheck] (D51.1 scan step 3): the connect screen's own
/// version check over http, then https when the port only speaks https.
/// A 401 counts as "Stash, locked" only when the server's `/login` page is
/// Stash's. The scan never carries a key (D89.4 A, D106.3); [identify]
/// takes one only from a caller that sends it to the one private-address
/// host the user named. An open Stash is never sent the key (it would
/// accept any key).
class StashIdentifier {
  StashIdentifier({
    required this.tester,
    required this.httpClientFactory,
    this.timeout = const Duration(seconds: 2),
  });

  final ConnectionTester tester;
  final ServerHttpClientFactory httpClientFactory;
  final Duration timeout;

  StashHostCheck forSaved({String? trustedCertSha256}) =>
      (String host, int port) =>
          identify(host, port, trustedCertSha256: trustedCertSha256);

  Future<ScanHit?> identify(
    String host,
    int port, {
    String? savedApiKey,
    String? trustedCertSha256,
    bool https = false,
  }) async {
    // [https]: the host was found on https, so this look never starts on
    // (or falls back to) plain http; the key can never be downgraded.
    ServerAddress a = ServerAddress.tryParse(
      '${https ? 'https' : 'http'}://$host:$port',
    )!;
    ConnectionResult r = await tester.test(address: a, timeout: timeout);
    if (!https && r is ConnectionSslRequired) {
      a = a.withHttps();
      r = await tester.test(address: a, timeout: timeout);
    }
    if (ServerProbe.outcomeFor(a, r) is! ProbeFound) return null;
    final bool keyAllowed =
        savedApiKey != null && savedApiKey.isNotEmpty && a.isPrivate;
    switch (r) {
      case ConnectionSuccess(:final version):
        // An open Stash accepts any key, so it proves nothing and is
        // never sent one.
        return ScanHit(address: a, version: version.version);
      case ConnectionUnsupportedVersion(:final serverVersion):
        return ScanHit(address: a, version: serverVersion);
      case ConnectionAuthRequired():
        if (!await _isStashLogin(a)) return null;
        // The key test below runs with the saved server's pinned
        // certificate, if any: an https hit whose certificate neither
        // matches the pin nor the system trust fails here, so it can
        // never be recognised as the saved server.
        final ConnectionResult? keyed = keyAllowed
            ? await _keyTest(
                a,
                savedApiKey,
                trustedCertSha256: trustedCertSha256,
              )
            : null;
        return ScanHit(
          address: a,
          locked: true,
          savedSignInWorks: keyed is ConnectionSuccess,
          savedSignInRefused: keyed is ConnectionAuthRequired,
          savedVersion: keyed is ConnectionSuccess
              ? keyed.version.version
              : null,
        );
      case ConnectionSelfSignedCertRequired():
        // Only the saved server's pin can tell this host from any other
        // self-signed one: without it no key is sent and nothing is
        // proven (P2-3). With it, the key test runs over the pinned
        // https connection only.
        if (!keyAllowed ||
            trustedCertSha256 == null ||
            trustedCertSha256.isEmpty) {
          return ScanHit(address: a, ownCertificate: true);
        }
        final ConnectionResult keyed = await _keyTest(
          a,
          savedApiKey,
          trustedCertSha256: trustedCertSha256,
        );
        return ScanHit(
          address: a,
          ownCertificate: true,
          savedSignInWorks: keyed is ConnectionSuccess,
          savedSignInRefused: keyed is ConnectionAuthRequired,
          savedVersion: keyed is ConnectionSuccess
              ? keyed.version.version
              : null,
        );
      default:
        return null;
    }
  }

  /// The answer to the saved key at [a]: [ConnectionSuccess] proves the
  /// key works; [ConnectionAuthRequired] means the server answered and
  /// refused it; anything else (timeout, TLS, unreadable answer) proves
  /// nothing either way. With [trustedCertSha256] the request runs over
  /// that pinned certificate only.
  Future<ConnectionResult> _keyTest(
    ServerAddress a,
    String key, {
    String? trustedCertSha256,
  }) => tester.test(
    address: a,
    apiKey: key,
    trustedCertSha256: trustedCertSha256,
    timeout: timeout,
  );

  /// The authenticated `stats` scene count at [a] (the automatic
  /// recovery's second identity check after the version): null when the
  /// key is refused or the answer is unreadable. Never follows a
  /// redirect, so the key stays on [a]'s origin.
  Future<int?> statsSceneCount(
    ServerAddress a,
    String key, {
    String? trustedCertSha256,
    Duration? timeout,
  }) async {
    final http.Client client = NoRedirectHttpClient(
      httpClientFactory(trust: trustFor(a.base, trustedCertSha256)),
    );
    try {
      final RawGraphQLResponse r = await postGraphQL(
        client: client,
        endpoint: a.graphqlEndpoint,
        document: documentNodeQueryStats,
        headers: <String, String>{'ApiKey': key},
        timeout: timeout ?? this.timeout,
      );
      if (r.statusCode != 200 || r.data == null) return null;
      final Object? stats = r.data!['stats'];
      if (stats is Map<String, dynamic>) {
        final Object? n = stats['scene_count'];
        if (n is int) return n;
        if (n is num) return n.toInt();
      }
      return null;
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  /// Stash serves its own sign-in page at `/login`.
  Future<bool> _isStashLogin(ServerAddress a) async {
    final http.Client client = httpClientFactory(
      trust: const SystemTrustOnly(),
    );
    try {
      final http.Response page = await client
          .get(a.loginEndpoint)
          .timeout(timeout);
      return page.statusCode == 200 &&
          page.body.toLowerCase().contains('stash');
    } catch (_) {
      return false;
    } finally {
      client.close();
    }
  }
}
