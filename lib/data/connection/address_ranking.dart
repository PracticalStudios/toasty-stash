import 'local_network.dart';
import 'server_address.dart';

/// What kind of network an address lives on.
enum AddressKind {
  /// A private (home or office) address: 10/8, 172.16/12, 192.168/16,
  /// link-local, loopback, `localhost`, `*.local`.
  lan,

  /// A Tailscale address: a 100.64.0.0/10 IPv4 or a `*.ts.net` name.
  tailscale,

  /// Anything else: a public name or address.
  other,
}

/// Probe limit on the local network (spec 2.3).
const Duration kPrivateProbeTimeout = Duration(milliseconds: 2500);

/// Probe limit for every other address (spec 2.3).
const Duration kOtherProbeTimeout = Duration(seconds: 5);

/// One of a server's addresses, with what the ranking decided about it.
class RankedAddress {
  const RankedAddress({
    required this.baseUrl,
    required this.kind,
    required this.onPhoneSubnet,
    required this.lastGood,
  });

  final String baseUrl;
  final AddressKind kind;

  /// A private IPv4 address inside the phone's own /24.
  final bool onPhoneSubnet;

  /// This was the address that last answered.
  final bool lastGood;

  /// Probe limit: 2.5 s on the local network, 5 s elsewhere.
  Duration get timeout =>
      kind == AddressKind.lan ? kPrivateProbeTimeout : kOtherProbeTimeout;

  @override
  String toString() => baseUrl;
}

/// The kind of [baseUrl]; null when it is not a usable address.
AddressKind? addressKindOf(String baseUrl) {
  final ServerAddress? a = ServerAddress.tryParse(baseUrl);
  if (a == null) return null;
  final String host = a.base.host.toLowerCase();
  if (host.endsWith('.ts.net') || LocalNetwork.isTailscaleAddress(host)) {
    return AddressKind.tailscale;
  }
  if (a.isPrivate) return AddressKind.lan;
  return AddressKind.other;
}

bool _inPrefix(String baseUrl, String? prefix) {
  if (prefix == null) return false;
  final ServerAddress? a = ServerAddress.tryParse(baseUrl);
  return a != null && a.base.host.startsWith(prefix);
}

/// Orders a server's [addresses] for a connection attempt (spec 2.3).
/// Pure: the same input always gives the same list.
///
/// - Phone on a local network: a private address on the phone's own /24
///   first, then [lastGood], then Tailscale (when the phone has Tailscale),
///   then public, then Tailscale (when it does not), then other private
///   addresses.
/// - Phone on mobile data or offline with no local address
///   ([LocalNetworkInfo.offLocalNetwork]): private addresses are dropped
///   entirely (they cannot answer and would only cost their timeout);
///   [lastGood] first, then Tailscale (if the phone has it), then public.
///
/// Unusable strings are dropped and duplicates (same normalized address)
/// are kept once. Ties keep the input order.
List<RankedAddress> rankAddresses(
  List<String> addresses, {
  required LocalNetworkInfo net,
  String? lastGood,
}) {
  final String? good = lastGood == null
      ? null
      : ServerAddress.tryParse(lastGood)?.base.toString();
  final Set<String> seen = <String>{};
  final List<(RankedAddress, int)> items = <(RankedAddress, int)>[];
  for (final String raw in addresses) {
    final AddressKind? kind = addressKindOf(raw);
    if (kind == null) continue;
    final String key = ServerAddress.tryParse(raw)!.base.toString();
    if (!seen.add(key)) continue;
    // The transport decides (spec 2.3): on cellular or no network a LAN
    // address cannot answer, even when a stale Wi-Fi address is still read.
    if (kind == AddressKind.lan &&
        (net.transport == NetworkTransport.cellular ||
            net.transport == NetworkTransport.none)) {
      continue;
    }
    items.add((
      RankedAddress(
        baseUrl: raw,
        kind: kind,
        onPhoneSubnet: kind == AddressKind.lan && _inPrefix(raw, net.prefix),
        lastGood: good != null && key == good,
      ),
      items.length,
    ));
  }
  int score(RankedAddress r) {
    if (r.onPhoneSubnet) return 0;
    if (r.lastGood) return 1;
    switch (r.kind) {
      case AddressKind.tailscale:
        return net.hasTailscale ? 2 : 4;
      case AddressKind.other:
        return 3;
      case AddressKind.lan:
        return 5;
    }
  }

  items.sort(((RankedAddress, int) a, (RankedAddress, int) b) {
    final int c = score(a.$1).compareTo(score(b.$1));
    return c != 0 ? c : a.$2.compareTo(b.$2);
  });
  return <RankedAddress>[for (final (RankedAddress, int) e in items) e.$1];
}
