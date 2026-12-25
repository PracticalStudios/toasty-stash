import 'dart:convert';
import 'dart:io' show InternetAddress, InternetAddressType;

import 'package:crypto/crypto.dart';

/// The oldest Stash release this app supports. Older servers are refused
/// with a "server too old" message; newer ones are assumed compatible, with
/// no upper limit.
const String kMinimumStashVersion = 'v0.30.0';

/// Why a typed-in server address was rejected.
enum ServerAddressProblem { empty, invalid, unsupportedScheme, containsCredentials }

/// A normalized Stash server location (A1/A4).
///
/// [base] is `scheme://host:port/path` with a lowercase scheme and host, no
/// trailing slash, no trailing `/graphql`, no query, fragment, or user info.
/// Two spellings of the same server ("HTTP://Host/", "http://host:80/graphql")
/// normalize to the same [base] and therefore the same [id].
class ServerAddress {
  ServerAddress._(this.base);

  final Uri base;

  /// Stable server id: SHA-256 (lowercase hex) of the normalized
  /// `scheme://host:port/path` string. Everything stored per server is keyed
  /// by it (ARCHITECTURE §3, A10).
  late final String id = sha256.convert(utf8.encode(canonical)).toString();

  /// A second, third... id for this address, for a server added at an address
  /// whose [id] a saved server already holds (that server's first address was
  /// edited later and it kept its id). [variant] 1 is [id].
  String idVariant(int variant) => variant <= 1
      ? id
      : sha256.convert(utf8.encode('$canonical#$variant')).toString();

  /// `scheme://host:port/path` with the port always explicit.
  String get canonical =>
      '${base.scheme}://$hostPart:${base.port}${base.path}';

  /// `scheme://host:port` — the only origin allowed to receive the API key.
  String get origin => '${base.scheme}://$hostPart:${base.port}';

  /// The host as written in a URL: an IPv6 literal keeps its brackets
  /// (`[fe80::1]`), so `host:port` stays unambiguous and parses back.
  String get hostPart =>
      base.host.contains(':') ? '[${base.host}]' : base.host;

  bool get isHttps => base.scheme == 'https';

  /// The host is on this device or the local network (see
  /// [isPrivateHost]).
  bool get isPrivate => isPrivateHost(base.host);

  /// Plain `http://` to a host outside the local network: the API key would
  /// travel unencrypted over the internet. Allowed only after the user
  /// explicitly opts in (SECURITY-PRIVACY §2), and then shown as a
  /// persistent warning.
  bool get needsCleartextOptIn => !isHttps && !isPrivate;

  Uri get graphqlEndpoint => _child('graphql');
  Uri get loginEndpoint => _child('login');
  Uri get webSocketEndpoint =>
      graphqlEndpoint.replace(scheme: isHttps ? 'wss' : 'ws');

  /// Same server reached over HTTPS (the "switch to HTTPS" recovery).
  ServerAddress withHttps() => ServerAddress._(Uri(
      scheme: 'https',
      host: base.host,
      port: base.port == 80 ? 443 : base.port,
      path: base.path));

  Uri _child(String segment) =>
      base.replace(path: '${base.path}/$segment');

  /// Display form without a default port.
  String get display => base.hasPort &&
          !((base.scheme == 'http' && base.port == 80) ||
              (base.scheme == 'https' && base.port == 443))
      ? '${base.scheme}://$hostPart:${base.port}${base.path}'
      : '${base.scheme}://$hostPart${base.path}';

  /// Accepted address or null.
  static ServerAddress? tryParse(String input) => switch (parse(input)) {
        AddressAccepted(:final address) => address,
        AddressRejected() => null,
      };

  /// Normalizes user input. A missing scheme means `http` (matching the
  /// Android client's behavior). User info in the URL is rejected so a
  /// password can never end up in plain storage.
  static AddressParse parse(String input) {
    final String trimmed = input.trim();
    if (trimmed.isEmpty) {
      return const AddressRejected(ServerAddressProblem.empty);
    }
    final String withScheme =
        trimmed.contains('://') ? trimmed : 'http://$trimmed';
    final Uri? uri = Uri.tryParse(withScheme);
    if (uri == null || uri.host.isEmpty) {
      return const AddressRejected(ServerAddressProblem.invalid);
    }
    final String scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') {
      return const AddressRejected(ServerAddressProblem.unsupportedScheme);
    }
    if (uri.userInfo.isNotEmpty) {
      return const AddressRejected(ServerAddressProblem.containsCredentials);
    }
    final List<String> segments = <String>[
      for (final String s in uri.pathSegments)
        if (s.isNotEmpty) s,
    ];
    if (segments.isNotEmpty && segments.last.toLowerCase() == 'graphql') {
      segments.removeLast();
    }
    final Uri base = Uri(
      scheme: scheme,
      host: uri.host.toLowerCase(),
      port: uri.port,
      path: segments.isEmpty ? '' : '/${segments.join('/')}',
    );
    return AddressAccepted(ServerAddress._(base));
  }

  @override
  bool operator ==(Object other) =>
      other is ServerAddress && other.canonical == canonical;

  @override
  int get hashCode => canonical.hashCode;

  @override
  String toString() => 'ServerAddress($display)';
}

/// Outcome of [ServerAddress.parse].
sealed class AddressParse {
  const AddressParse();
}

final class AddressAccepted extends AddressParse {
  const AddressAccepted(this.address);
  final ServerAddress address;
}

final class AddressRejected extends AddressParse {
  const AddressRejected(this.problem);
  final ServerAddressProblem problem;
}

/// Whether [host] is a private address where plain HTTP is acceptable
/// without an extra opt-in (SECURITY-PRIVACY §2): loopback (`localhost`,
/// 127.0.0.0/8, ::1), RFC 1918 ranges (10/8, 172.16/12, 192.168/16),
/// link-local (169.254/16, fe80::/10), or an mDNS `.local` name.
bool isPrivateHost(String host) {
  String h = host.trim().toLowerCase();
  if (h.startsWith('[') && h.endsWith(']')) h = h.substring(1, h.length - 1);
  if (h.endsWith('.')) h = h.substring(0, h.length - 1);
  if (h.isEmpty) return false;
  if (h == 'localhost' || h.endsWith('.localhost')) return true;
  if (h.endsWith('.local')) return true;
  final InternetAddress? ip = InternetAddress.tryParse(h);
  if (ip == null) return false;
  if (ip.isLoopback || ip.isLinkLocal) return true;
  if (ip.type != InternetAddressType.IPv4) return false;
  final List<int> b = ip.rawAddress;
  return b[0] == 10 ||
      (b[0] == 172 && b[1] >= 16 && b[1] <= 31) ||
      (b[0] == 192 && b[1] == 168);
}
