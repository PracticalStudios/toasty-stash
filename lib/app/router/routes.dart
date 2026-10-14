/// Route catalog (INFORMATION-ARCHITECTURE §3). Paths are centralized here;
/// features navigate through these constants, never string literals.
abstract final class AppRoutes {
  static const String home = '/home';
  static const String browse = '/browse';
  static const String reels = '/reels';
  static const String feed = '/feed';
  static const String settings = '/settings';

  /// Destination roots in shell order: Home · Reels · Feed · Browse · Settings
  /// (D2 — exactly five, invariant; order D132.1).
  static const List<String> destinationRoots = <String>[
    home,
    reels,
    feed,
    browse,
    settings,
  ];

  /// Query parameter carrying the chip a channel page opens on, e.g.
  /// `/browse/performer/1?tab=galleries` (`<chip.id>`, OC100).
  static const String chipTabParam = 'tab';

  /// Player overlay route pattern (above the active destination stack).
  static const String playerScenePattern = '/player/scene/:id';

  /// Player overlay for scene [id], optionally starting at [startSeconds]
  /// (`/player/scene/8?t=12.5`).
  ///
  /// [askResume] marks an entry that may show the resume prompt for a
  /// partly watched scene (O-F35: Browse, Home, search, detail shelves;
  /// `?resume=ask`). Entries without it — Feed, Reels, the queue — never
  /// prompt; an explicit [startSeconds] never prompts either.
  ///
  /// [fullscreen] opens straight into fullscreen and Back closes it (a
  /// Feed tap, D66.10; `?fs=1`).
  static String playerScene(
    String id, {
    double? startSeconds,
    bool askResume = false,
    bool fullscreen = false,
  }) {
    final double? t = startSeconds;
    final bool hasT = t != null && t >= 0;
    final Map<String, String> query = <String, String>{
      if (hasT) 't': _seconds(t),
      if (askResume && !hasT) playerResumeParam: playerResumeAsk,
      if (fullscreen) playerFullscreenParam: '1',
    };
    return Uri(
      path: '/player/scene/$id',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  /// Query parameter and value of [playerScene]'s `askResume`.
  static const String playerResumeParam = 'resume';
  static const String playerResumeAsk = 'ask';

  /// Query parameter of [playerScene]'s `fullscreen`.
  static const String playerFullscreenParam = 'fs';

  /// `12`, `12.5` (at most three decimals, trailing zeros dropped).
  static String _seconds(double s) {
    if (s == s.roundToDouble()) return s.round().toString();
    return s
        .toStringAsFixed(3)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
}
