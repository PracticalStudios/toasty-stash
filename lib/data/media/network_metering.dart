/// Whether the active network is metered and whether Android's Data Saver
/// is on. Read over the app's own `toasty.stash/network` channel
/// (MainActivity, ConnectivityManager); no plugin (D32).
///
/// Still read by the Feed index build (D58.3: a large build waits for an
/// unmetered network) and by stream quality (D50.5: the mobile-data
/// height). The video start cache no longer throttles (D61: a local app).
library;

import 'package:flutter/services.dart';

/// Network cost state.
class NetworkCost {
  const NetworkCost({required this.metered, required this.dataSaver});

  /// Unknown platform (tests, desktop): not metered.
  static const NetworkCost free = NetworkCost(metered: false, dataSaver: false);

  /// `ConnectivityManager.isActiveNetworkMetered` (mobile data, metered
  /// Wi-Fi, hotspots).
  final bool metered;

  /// Data Saver restricts this app's background data.
  final bool dataSaver;
}

/// Reads [NetworkCost], at most once per [maxAge] (a pre-fetch burst asks
/// once). O(1); one platform call per [maxAge].
class NetworkMetering {
  NetworkMetering({
    this.channel = const MethodChannel('toasty.stash/network'),
    this.maxAge = const Duration(seconds: 10),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final MethodChannel channel;
  final Duration maxAge;
  final DateTime Function() _now;
  NetworkCost? _last;
  DateTime? _at;

  Future<NetworkCost> cost() async {
    final DateTime now = _now();
    final NetworkCost? last = _last;
    final DateTime? at = _at;
    if (last != null && at != null && now.difference(at) < maxAge) {
      return last;
    }
    NetworkCost c;
    try {
      final Map<Object?, Object?>? m = await channel
          .invokeMapMethod<Object?, Object?>('cost');
      c = NetworkCost(
        metered: m?['metered'] == true,
        dataSaver: m?['dataSaver'] == true,
      );
    } on MissingPluginException {
      c = NetworkCost.free;
    } on PlatformException {
      // Unknown on the device: treat as metered (the careful choice).
      c = const NetworkCost(metered: true, dataSaver: false);
    }
    _last = c;
    _at = now;
    return c;
  }
}

/// A network cost holder whose cached answer can be dropped (a test fake
/// that models the 10 s cache may implement it).
abstract interface class CostCacheOwner {
  void dropCostCache();
}

/// A fresh answer, never the cached one: for a reader that must see Data
/// Saver or a switch to mobile data at once (the Home chip prefetch). The
/// real metering drops its cache first; a [CostCacheOwner] drops its own.
/// One platform call.
extension FreshNetworkCost on NetworkMetering {
  Future<NetworkCost> freshCost() {
    final Object self = this;
    if (self is CostCacheOwner) {
      self.dropCostCache();
    } else if (runtimeType == NetworkMetering) {
      _at = null;
    }
    return cost();
  }
}
