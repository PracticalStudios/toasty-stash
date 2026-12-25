import 'dart:io';

import 'package:flutter/services.dart';

import 'server_address.dart' show isPrivateHost;

/// How the phone reaches the network right now.
enum NetworkTransport { wifi, ethernet, cellular, other, none, unknown }

/// The phone's own local address and how it is connected (D51.1: quick
/// key with the network prefix, same-subnet suggestion, mobile-data
/// warning, scan range). Read without any extra permission: the address
/// from `dart:io` interfaces, the transport over the app's own network
/// channel (ConnectivityManager, `ACCESS_NETWORK_STATE`).
class LocalNetworkInfo {
  const LocalNetworkInfo({
    this.ipv4,
    this.transport = NetworkTransport.unknown,
    this.hasTailscale = false,
  });

  static const LocalNetworkInfo unknown = LocalNetworkInfo();

  /// The phone's private IPv4 address on Wi-Fi or Ethernet, if any.
  final String? ipv4;

  final NetworkTransport transport;

  /// The device also has a Tailscale address (a 100.x IPv4, usually on a
  /// `tailscale0`/`tun` interface). Tailnets are never scanned (millions
  /// of addresses); the UI hints to type the address instead (D85.4).
  final bool hasTailscale;

  /// The /24 prefix with its trailing dot (`192.168.1.`), or null.
  String? get prefix {
    final String? ip = ipv4;
    if (ip == null) return null;
    return ip.substring(0, ip.lastIndexOf('.') + 1);
  }

  /// On mobile data (or no network) with no local address: addresses like
  /// 192.168.x.x can't be reached.
  bool get offLocalNetwork =>
      ipv4 == null &&
      (transport == NetworkTransport.cellular ||
          transport == NetworkTransport.none);

  /// Whether [other] is the same network for ranking addresses: same /24,
  /// transport and Tailscale. A changed host part alone is not a change.
  /// (Not `==`: state holders that compare readings keep seeing every new
  /// reading.)
  bool sameNetworkAs(LocalNetworkInfo other) =>
      other.prefix == prefix &&
      other.transport == transport &&
      other.hasTailscale == hasTailscale;
}

/// Whether the scan may run on [net]: Wi-Fi or Ethernet with a local
/// address (D85.4). On mobile data, without a network, or before the
/// network was read, it must not knock — the UI says to join Wi-Fi.
/// The Android local-network refusal itself still surfaces as blocked.
/// Only a transport the platform confirmed as Wi-Fi or Ethernet counts:
/// "unknown" (no platform channel, as in host tests) never scans, so an
/// automatic scan can't knock a real network from a test run.
bool canScanOn(LocalNetworkInfo net) =>
    net.prefix != null &&
    (net.transport == NetworkTransport.wifi ||
        net.transport == NetworkTransport.ethernet);

/// Reads [LocalNetworkInfo] and opens the system Wi-Fi settings.
class LocalNetwork {
  LocalNetwork({
    this.channel = const MethodChannel('toasty.stash/network'),
    Future<List<NetworkInterface>> Function()? interfaces,
  }) : _interfaces = interfaces ?? _listInterfaces;

  final MethodChannel channel;
  final Future<List<NetworkInterface>> Function() _interfaces;

  static Future<List<NetworkInterface>> _listInterfaces() =>
      NetworkInterface.list(type: InternetAddressType.IPv4);

  /// Interface names of mobile data and VPN tunnels on Android; their
  /// addresses are never the home network.
  static final RegExp _notLocal = RegExp(
    r'^(rmnet|ccmni|pdp|v4-|clat|tun|ppp|wwan|dummy|ipsec)',
    caseSensitive: false,
  );

  Future<LocalNetworkInfo> read() async {
    String? ip;
    bool tailscale = false;
    try {
      final List<NetworkInterface> all = await _interfaces();
      final List<(String, String)> pairs = <(String, String)>[
        for (final NetworkInterface i in all)
          for (final InternetAddress a in i.addresses)
            if (a.type == InternetAddressType.IPv4) (i.name, a.address),
      ];
      ip = pickLocalIpv4(pairs);
      // A Tailscale address is a 100.x IPv4 (100.64/10); tailnets are
      // never scanned, so the UI hints to type the address instead.
      tailscale = hasTailscaleIpv4(pairs);
    } catch (_) {
      ip = null;
    }
    return LocalNetworkInfo(
      ipv4: ip,
      transport: await _transport(),
      hasTailscale: tailscale,
    );
  }

  /// A Tailscale tailnet address: 100.64.0.0/10 (100.64–100.127).
  /// Other 100.x addresses are usually mobile-data carrier NAT
  /// (100.64/10 is carrier-grade NAT too, but on `rmnet*`, not on a
  /// tunnel interface), and 100.0–63.x are public addresses.
  static bool isTailscaleAddress(String ip) {
    final InternetAddress? a = InternetAddress.tryParse(ip);
    if (a == null || a.type != InternetAddressType.IPv4) return false;
    final List<int> b = a.rawAddress;
    return b[0] == 100 && b[1] >= 64 && b[1] <= 127;
  }

  /// Tunnel interface names Tailscale uses on Android.
  static final RegExp _tailscaleInterface = RegExp(
    r'^(tun|tailscale)',
    caseSensitive: false,
  );

  /// Any Tailscale address on a tunnel interface. A 100.x address on
  /// `rmnet*` (or any other interface) is carrier NAT or public space,
  /// not Tailscale, so it must not raise the Tailscale hint.
  static bool hasTailscaleIpv4(List<(String, String)> addresses) =>
      addresses.any(
        ((String, String) e) =>
            _tailscaleInterface.hasMatch(e.$1) && isTailscaleAddress(e.$2),
      );

  /// The best home-network address from (interface name, IPv4) pairs:
  /// Wi-Fi/Ethernet names first, never mobile data, VPN, loopback or
  /// link-local.
  static String? pickLocalIpv4(List<(String, String)> addresses) {
    String? fallback;
    for (final (String name, String ip) in addresses) {
      if (_notLocal.hasMatch(name)) continue;
      if (ip.startsWith('127.') || ip.startsWith('169.254.')) continue;
      if (!isPrivateHost(ip)) continue;
      if (RegExp(r'^(wlan|eth|en|ap|swlan|wl)', caseSensitive: false)
          .hasMatch(name)) {
        return ip;
      }
      fallback ??= ip;
    }
    return fallback;
  }

  /// The platform's transport name as an enum (null: not reported).
  static NetworkTransport parseTransport(String? t) => switch (t) {
    'wifi' => NetworkTransport.wifi,
    'ethernet' => NetworkTransport.ethernet,
    'cellular' => NetworkTransport.cellular,
    'none' => NetworkTransport.none,
    null => NetworkTransport.unknown,
    _ => NetworkTransport.other,
  };

  Future<NetworkTransport> _transport() async {
    try {
      return parseTransport(await channel.invokeMethod<String>('transport'));
    } on MissingPluginException {
      return NetworkTransport.unknown;
    } on PlatformException {
      return NetworkTransport.unknown;
    }
  }

  /// Opens Android's Wi-Fi settings; false where that isn't possible.
  Future<bool> openWifiSettings() async {
    try {
      return await channel.invokeMethod<bool>('wifiSettings') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
