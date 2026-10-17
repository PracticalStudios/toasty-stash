part of 'scene_detail_view.dart';

/// Scene detail: what the page does (play, open, rate, undo).
extension _SceneDetailViewActions on _SceneDetailViewState {
  /// Opens the player at once. Opened from a list with continuous
  /// playback on, the list still becomes the queue from this scene
  /// (D27.1) — in the background: the player has no queue since D45.5, so
  /// Play never waits for the list's ids (1–3 page reads) and a failed
  /// read is ignored (R4-1, R27).
  ///
  /// D241: Play, the hero play and "Resume from mm:ss" on the page of the
  /// scene docked in the mini player grow the mini player back at its live
  /// position (the saved point is older than the running video). A scene
  /// not docked keeps D41.1a. [_play] is the explicit-time path.
  void _resume(double? resumeSeconds) {
    if (ref.read(miniPlayerProvider).expandIfShowing(widget.sceneId)) return;
    _play(resumeSeconds);
  }

  /// Opens the player at [startSeconds] (null = from the start). Never
  /// grows a docked player: "Start from beginning" (0) starts over and a
  /// marker row jumps to its own time (D241 leaves those alone).
  void _play(double? startSeconds) {
    final PlayListHandoff? handoff = listHandoffToPlay(
      ref,
      widget.sceneId,
      widget.listToken,
    );
    if (handoff != null) {
      unawaited(
        queueHandoff(ref, handoff).then<void>((_) {}, onError: (Object _) {}),
      );
    }
    ref
        .read(navIntentsProvider)
        .push(
          AppRoutes.playerScene(widget.sceneId, startSeconds: startSeconds),
        );
  }

  /// A link opens its page in the stack shown now (NAV-BUG-06). A performer
  /// linked from the scene opens on Videos (OC100).
  void _open(BrowseKind kind, String id, String name) => ref
      .read(navIntentsProvider)
      .push(
        entityLocation(ref, kind, id, title: name, fromCard: BrowseKind.scene),
      );

  Future<void> _rate(int value) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final SceneDetailSource? source = ref.read(sceneDetailSourceProvider);
    final String id = widget.sceneId;
    final RatingChange change = await _ctl.setRating(value);
    if (!mounted) return;
    switch (change) {
      case RatingSaved(:final int? saved, :final int? previous):
        showStashToast(
          context,
          message: saved == null ? l.sceneRatingCleared : l.sceneRatingSaved,
          actionLabel: l.sceneUndo,
          onAction: () => _undo(l, source, id, previous),
        );
      case RatingNotSaved(:final Failure failure):
        _reportAuth(failure);
        showStashToast(context, message: _writeFailureText(l, failure));
    }
  }

  Future<void> _undo(
    AppLocalizations l,
    SceneDetailSource? source,
    String id,
    int? previous,
  ) async {
    // The page may be gone by the time Undo is pressed; the write still
    // goes to the server through the source captured with the change.
    if (!mounted) {
      await source?.setRating(id, previous);
      return;
    }
    final RatingChange change = await _ctl.setRating(previous);
    if (!mounted) return;
    showStashToast(
      context,
      message: switch (change) {
        RatingSaved() => l.sceneRatingRestored,
        RatingNotSaved(:final Failure failure) => _writeFailureText(l, failure),
      },
    );
    if (change case RatingNotSaved(:final Failure failure)) {
      _reportAuth(failure);
    }
  }

  /// O-count change (D21), with Undo when it can be put back.
  Future<void> _changeO(OCountChange change) async {
    final AppLocalizations l = AppLocalizations.of(context);
    if (change == OCountChange.reset) {
      final bool? ok = await showDialog<bool>(
        context: context,
        builder: (BuildContext c) => AlertDialog(
          key: const ValueKey<String>('scene-o-reset-dialog'),
          title: Text(l.sceneOResetTitle),
          content: Text(l.sceneOResetBody),
          actions: <Widget>[
            TextButton(
              key: const ValueKey<String>('scene-o-reset-cancel'),
              onPressed: () => Navigator.of(c).pop(false),
              child: Text(l.commonCancel),
            ),
            TextButton(
              key: const ValueKey<String>('scene-o-reset-confirm'),
              onPressed: () => Navigator.of(c).pop(true),
              child: Text(l.imageOReset),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    final OChange done = await _ctl.changeO(change);
    if (!mounted) return;
    switch (done.result) {
      case DetailChangeSaved<int>(:final int saved):
        showStashToast(
          context,
          message: l.sceneOCount(saved),
          actionLabel: done.undoable ? l.sceneUndo : null,
          onAction: done.undoable ? () => unawaited(_undoO(done)) : null,
        );
      case DetailChangeNotSaved<int>(:final Failure failure):
        _reportAuth(failure);
        showStashToast(
          context,
          message: isConnectivityFailure(failure)
              ? l.sceneWriteOffline
              : l.imageOFailed,
        );
    }
  }

  Future<void> _undoO(OChange done) async {
    if (!mounted) return;
    final AppLocalizations l = AppLocalizations.of(context);
    final DetailChange<int> r = await _ctl.undoO(done);
    if (!mounted) return;
    switch (r) {
      case DetailChangeSaved<int>():
        showStashToast(context, message: l.imageORestored);
      case DetailChangeNotSaved<int>(:final Failure failure):
        _reportAuth(failure);
        showStashToast(
          context,
          message: isConnectivityFailure(failure)
              ? l.sceneWriteOffline
              : l.imageOFailed,
        );
    }
  }

  /// A rejected sign-in (401/403) on a write or refresh raises the shared
  /// "sign in again" state, whose banner offers "Edit server".
  void _reportAuth(Failure failure) =>
      ref.read(authRecoveryProvider.notifier).report(failure);

  static String _writeFailureText(AppLocalizations l, Failure f) =>
      isConnectivityFailure(f) ? l.sceneWriteOffline : l.sceneRatingFailed;
}
