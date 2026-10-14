import 'package:flutter/foundation.dart' show visibleForTesting;

/// The picture connection's measured speed (thumbnail-speed fix 4): how
/// fast the session's picture downloads arrive, and how big a picture
/// typically is, so a list can keep loading pictures while it scrolls when
/// the link can carry them (a LAN) and hold them back when it can't.
///
/// Throughput is bytes over *busy* time: the time at least one download
/// runs, so idle gaps between pages don't count and the six parallel
/// downloads add up to the link's speed (one download alone only sees its
/// share). A sample is taken once ≥ [sampleBusy] of busy time and
/// ≥ [sampleBytes] went by, or at the end of a burst (no download left)
/// after ≥ [burstBusy] and [sampleBytes] (a fast LAN loads a whole page
/// in less than [sampleBusy]); samples are smoothed (newest weighs
/// [weight]). Estimates older than [staleAfter] are dropped (the phone may
/// have left the Wi-Fi). O(1) per call, a few fields of memory.
class ImageLinkSpeed {
  ImageLinkSpeed(this._now);

  final Duration Function() _now;

  /// Least busy time and bytes per sample.
  static const Duration sampleBusy = Duration(milliseconds: 250);
  static const Duration burstBusy = Duration(milliseconds: 20);
  static const int sampleBytes = 64 * 1024;

  /// Weight of the newest sample in the running estimates.
  static const double weight = 0.3;

  /// An estimate this old no longer counts.
  static const Duration staleAfter = Duration(minutes: 5);

  /// Cards that fill about one phone screen (two columns of 16:9 cards
  /// with their text, ≈ 12 on a phone; fewer bytes per screen than a
  /// tablet's, which is the safe side only on fast links, see
  /// [screensPerSecond]).
  static const int cardsPerScreen = 12;

  /// Share of the measured throughput that scroll-time loading may use;
  /// the rest stays for the cards the list stops on.
  static const double scrollShare = 0.6;

  /// Fastest scroll (screens per second) at which pictures still load:
  /// above it a fling starts no downloads for cards nobody can see.
  static const double maxScreensPerSecond = 6;

  /// Slowest threshold (Flutter's own default, the app's former fixed
  /// value): the link is slow or unknown.
  static const double minScreensPerSecond = 1;

  int _active = 0;
  Duration _busySince = Duration.zero;
  Duration _busy = Duration.zero;
  int _bytes = 0;
  double? _bytesPerSecond;
  double? _pictureBytes;

  /// Pictures finished, and their bytes, since the last sample: the size
  /// estimate is taken from the same samples as the throughput, so a burst
  /// of tiny pictures (avatars) that never reaches a sample cannot pull the
  /// size down and raise the threshold on a slow link.
  int _windowPictures = 0;
  int _windowPictureBytes = 0;
  Duration? _sampledAt;

  /// Smoothed throughput in bytes per second (null until measured or once
  /// stale).
  double? get bytesPerSecond => _fresh ? _bytesPerSecond : null;

  /// Smoothed size of a downloaded picture in bytes (null until the first
  /// throughput sample or once stale).
  double? get pictureBytes => _fresh ? _pictureBytes : null;

  bool get _fresh {
    final Duration? at = _sampledAt;
    return at != null && _now() - at <= staleAfter;
  }

  /// A download began receiving (its slot is held).
  void start() {
    if (_active++ == 0) _busySince = _now();
  }

  /// [n] more body bytes arrived.
  void received(int n) {
    if (n > 0) _bytes += n;
  }

  /// A download ended; [pictureBytes] is its size when it succeeded.
  void end({int? pictureBytes}) {
    if (_active <= 0) return;
    final Duration now = _now();
    if (--_active == 0) {
      _busy += now - _busySince;
    }
    final int? size = pictureBytes;
    if (size != null && size > 0) {
      _windowPictures++;
      _windowPictureBytes += size;
    }
    _sample(now);
  }

  void _sample(Duration now) {
    final Duration busy = _active > 0 ? _busy + (now - _busySince) : _busy;
    if (_bytes < sampleBytes) return;
    if (busy < (_active > 0 ? sampleBusy : burstBusy)) return;
    final double rate = _bytes / (busy.inMicroseconds / 1e6);
    final double? old = _bytesPerSecond;
    // A stale estimate is replaced, not blended.
    _bytesPerSecond = old == null || !_fresh
        ? rate
        : old + (rate - old) * weight;
    if (_windowPictures > 0) {
      final double mean = _windowPictureBytes / _windowPictures;
      final double? oldSize = _pictureBytes;
      _pictureBytes = oldSize == null || !_fresh
          ? mean
          : oldSize + (mean - oldSize) * weight;
    }
    _windowPictures = 0;
    _windowPictureBytes = 0;
    _sampledAt = now;
    _bytes = 0;
    _busy = Duration.zero;
    if (_active > 0) _busySince = now;
  }

  /// Scroll speed, in screens per second, up to which pictures keep
  /// loading: what [scrollShare] of the measured throughput carries at
  /// [cardsPerScreen] pictures of the measured size per screen, between
  /// [minScreensPerSecond] and [maxScreensPerSecond]. Unknown or stale:
  /// the minimum. Examples (258 KB covers, 12 per screen ≈ 3.1 MB):
  /// 25 MB/s Wi-Fi ≈ 4.8, 60 MB/s → 6, 6 MB/s ≈ 1.2, 2.5 MB/s → 1.
  double screensPerSecond() {
    final double? bps = bytesPerSecond;
    final double? size = pictureBytes;
    if (bps == null || size == null || size <= 0) return minScreensPerSecond;
    final double screens = bps * scrollShare / (cardsPerScreen * size);
    if (screens < minScreensPerSecond) return minScreensPerSecond;
    if (screens > maxScreensPerSecond) return maxScreensPerSecond;
    return screens;
  }

  /// Downloads counted as running (tests).
  @visibleForTesting
  int get active => _active;
}
