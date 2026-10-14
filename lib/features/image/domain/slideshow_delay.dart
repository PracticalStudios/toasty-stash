/// The slideshow delay the glass menu's slider edits (D160 Q3 A, D168.1):
/// whole seconds over 1–60 s, with a gentle pull toward the usual values.
/// The setting itself is the server's shared `imageLightbox.slideshowDelay`
/// (1–3600 s); values above 60 s stay editable in Settings → Interface.
abstract final class SlideshowDelay {
  /// Server key of the shared setting (interface configuration).
  static const String serverPath = 'imageLightbox.slideshowDelay';

  /// Ends of the slider (seconds).
  static const int min = 1;
  static const int max = 60;

  /// The viewer's delay when the server has none (fork default).
  static const int fallback = 5;

  /// Values the slider pulls toward.
  static const List<int> snaps = <int>[1, 3, 5, 10, 15, 30, 60];

  /// How far (seconds of slider travel) a snap value pulls: a little more
  /// than half a second, so each snap value holds about 1.5 s of travel
  /// instead of 1 s and nothing is out of reach.
  static const double pull = 0.75;

  /// The row collapses after this long without a touch or key.
  static const Duration idle = Duration(seconds: 2);

  /// Whole seconds for a raw slider position: clamped to [min]..[max],
  /// pulled to a snap value within [pull], else rounded.
  static int snap(double raw) {
    final double v = raw.clamp(min.toDouble(), max.toDouble());
    for (final int n in snaps) {
      if ((v - n).abs() < pull) return n;
    }
    return v.round();
  }

  /// Slider position (seconds, [min]..[max]) for a stored value, which
  /// may be outside the slider's range (up to 3600 s on the server).
  static double position(int seconds) => seconds.clamp(min, max).toDouble();

  /// The stored value as whole seconds; null for a missing or invalid one
  /// (the viewer then uses its 5 s default).
  static int? fromServer(Object? v) => v is num && v > 0 ? v.toInt() : null;
}
