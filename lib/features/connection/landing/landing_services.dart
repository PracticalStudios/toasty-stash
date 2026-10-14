import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart';
import '../../../data/connection/connection_tester.dart';
import '../../../data/connection/local_network.dart';
import '../../../data/connection/network_scanner.dart';
import '../../../data/connection/server_probe.dart';
import '../../../data/connection/stash_server.dart';
import '../../../data/connection/tls_trust.dart';

/// Test-build switch: `--dart-define=CHAMP_SKIP_LAN_SCAN=true` stops the
/// first-run auto-scan from ever starting (no sockets, no probes), so test
/// runs on an emulator cannot reach a real Stash on the host's network.
/// The first-run page then shows the manual address field alone. Default
/// false: every normal build scans as before. The user-started "Find on my
/// network" is not affected.
const bool kSkipLanScan = bool.fromEnvironment('CHAMP_SKIP_LAN_SCAN');

/// Checks a saved server once at app start (with its saved key and pin).
typedef SavedServerCheck = Future<ConnectionResult> Function(
  StashServer server,
  String? apiKey,
);

/// What the connect screen, the start gate and "Find on my network" talk
/// to (D51.1). One provider, so tests swap the network for fakes in one
/// place and the first frame creates nothing extra (O-F17).
class LandingServices {
  LandingServices({
    required this.probe,
    required this.network,
    required this.identifier,
    required this.checkSaved,
    this.knock = tcpKnock,
  });

  /// Default services over dart:io and the app's HTTP client factory.
  factory LandingServices.live(ServerHttpClientFactory factory) {
    final ConnectionTester tester = ConnectionTester(
      httpClientFactory: factory,
    );
    final ServerProbe probe = ServerProbe(tester: tester);
    return LandingServices(
      probe: probe,
      network: LocalNetwork(),
      identifier: StashIdentifier(tester: tester, httpClientFactory: factory),
      checkSaved: (StashServer s, String? key) => tester.test(
        address: s.address,
        apiKey: key,
        trustedCertSha256: s.trustedCertSha256,
        timeout: probe.timeoutFor(s.address),
      ),
    );
  }

  final ServerProbe probe;
  final LocalNetwork network;
  final StashIdentifier identifier;
  final SavedServerCheck checkSaved;
  final PortKnock knock;

  /// A keyless /24 scanner (D89.4 A, D106.3): it never sends any sign-in
  /// key; locked Stash servers are only listed. The saved key is tried
  /// separately, on the user's tap, at one address
  /// ([StashIdentifier.identify]). [trustedCertSha256] is the saved
  /// server's pinned certificate. [extraPort] is a user-typed port
  /// ("Try another port", D85.4) scanned after the defaults; anything
  /// outside 1–65535 is ignored.
  NetworkScanner scanner({String? trustedCertSha256, int? extraPort}) {
    final List<int> ports = <int>[...NetworkScanner.defaultPorts];
    if (extraPort != null &&
        extraPort >= 1 &&
        extraPort <= 65535 &&
        !ports.contains(extraPort)) {
      ports.add(extraPort);
    }
    return NetworkScanner(
      check: identifier.forSaved(trustedCertSha256: trustedCertSha256),
      knock: knock,
      ports: ports,
    );
  }
}

final Provider<LandingServices> landingServicesProvider =
    Provider<LandingServices>(
      (Ref ref) =>
          LandingServices.live(ref.watch(serverHttpClientFactoryProvider)),
    );
