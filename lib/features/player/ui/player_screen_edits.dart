part of 'player_screen.dart';

/// Player screen: keeping this scene's detail fresh (D93 1 C).
extension _PlayerScreenEdits on _PlayerScreenState {
  /// Watches the scene's detail, starts its controller on first load, and
  /// reloads it when the scene is edited here (a tag added in the More
  /// sheet) or on another page so Details shows the change.
  SceneDetailState _watchSceneDetail() {
    final SceneDetailState st = ref.watch(
      sceneDetailControllerProvider(_sceneId),
    );
    // A tag added or removed here (or on another page) reloads the scene so
    // Details shows it (D93 1 C).
    listenForItemEdits(
      ref,
      kind: BrowseKind.scene,
      id: _sceneId,
      onSaved: () => unawaited(
        ref.read(sceneDetailControllerProvider(_sceneId).notifier).refresh(),
      ),
    );
    if (st.phase == SceneDetailPhase.loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(sceneDetailControllerProvider(_sceneId).notifier).start();
        }
      });
    }
    return st;
  }
}
