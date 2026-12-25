part of 'player_screen.dart';

/// Player screen: the resume prompt for a partly watched scene (O-F35,
/// D41.1).
extension _PlayerScreenResume on _PlayerScreenState {
  /// [stage] with the resume prompt over it while a choice is pending
  /// ([compact] on the embedded video). Always a [Stack], so the stage
  /// keeps its place in the tree.
  Widget _withResumePrompt(Widget stage, {bool compact = false}) => Stack(
    fit: StackFit.expand,
    children: <Widget>[
      stage,
      if (_resumeAsk case final Duration at)
        PlayerResumePrompt(
          resumeAt: at,
          durationSeconds: _detail?.card.durationSeconds,
          onChoose: _onResumeChoice,
          compact: compact,
        ),
    ],
  );

  /// The resume point of [d]: this device's newer one when kept, else the
  /// server's; zero when none.
  Duration _resumePointOf(SceneDetail d) {
    final String? server = ref.read(playbackServerIdProvider);
    double? local = localResumeOf(
      ref.read(localResumeProvider),
      server,
      d.card.id,
    );
    // A server holding the point of one of this device's timed-out saves
    // only took that save late: the point kept here stays.
    if (ref
            .read(localResumeProvider.notifier)
            .serverHasNewer(server, d.card.id, d) &&
        !_sender.isTimedOut(server, d.card.id, d.card.resumeTimeSeconds)) {
      local = null;
    }
    final double? resume = local ?? d.card.resumeTimeSeconds;
    return resume == null || resume <= 0 ? Duration.zero : _seconds(resume);
  }

  /// The resume prompt's answer (O-F35, D41.1). With "Don't ask again"
  /// ticked the choice becomes the "Resume behavior" setting, and the
  /// first time ever a hint says where to change it.
  void _onResumeChoice(bool continueWatching, bool dontAskAgain) {
    final SceneDetail? d = _detail;
    final Duration? resume = _resumeAsk;
    if (d == null || resume == null || d.card.id != _sceneId) return;
    _rebuild(() => _resumeAsk = null);
    if (dontAskAgain) {
      unawaited(
        _saveResumeChoice(
          continueWatching
              ? ResumeBehavior.alwaysContinue
              : ResumeBehavior.alwaysStartOver,
          AppLocalizations.of(context),
          GoRouter.of(context),
        ),
      );
    }
    unawaited(_open(d, continueWatching ? resume : Duration.zero));
  }

  /// Stores [choice] as the "Resume behavior" setting once the stored
  /// preferences are loaded (so the load never overwrites it), and the
  /// first time ever shows the hint to change it in Settings > Playback
  /// (D41.1b).
  Future<void> _saveResumeChoice(
    ResumeBehavior choice,
    AppLocalizations l,
    GoRouter router,
  ) async {
    final AppPreferencesController prefs = ref.read(
      appPreferencesProvider.notifier,
    );
    await prefs.ready;
    await prefs.set('resumeBehavior', choice.value);
    if (!mounted || ref.read(appPreferencesProvider).resumeHintShown) return;
    unawaited(prefs.markResumeHintShown());
    showStashToast(
      context,
      message: l.playerResumeSavedHint,
      actionLabel: l.playerResumeSettingsAction,
      // Closes the player and opens Playback on the tab below it, so
      // Back returns there (cross-tab jump; was a `go`, which lost it).
      onAction: () =>
          SettingsRoutes.openWith(router, SettingsSectionId.playback),
    );
  }
}
