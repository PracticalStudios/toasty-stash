part of 'player_screen.dart';

/// Player screen: the page around the stage (Back, keys, system bars, the
/// dock frame, the scaffold and the layout around the video).
extension _PlayerScreenPage on _PlayerScreenState {
  Widget _page(
    BuildContext context, {
    required PlayerLayoutMode mode,
    required Widget stage,
    required SceneDetail? detail,
    required PlayerActionData actions,
    required UpNextState upNext,
    required bool loading,
  }) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) _back();
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: (FocusNode node, KeyEvent e) => _onKey(node, e, upNext),
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: _barStyle(context, mode),
          child: _dockFrame(
            context,
            Scaffold(
              key: const ValueKey<String>('player-screen'),
              backgroundColor: _seeThrough
                  ? Colors.transparent
                  : StashTokens.playerBackground,
              body: UpNextListActions(
                onRow: _pickListRow,
                onSuggestion: _openSuggestion,
                child: UpNextPerformerOpener(
                  open: _openPerformerPage,
                  child: _withMenu(
                    context,
                    PlayerSurround(
                      chrome: _dockMotion?.chrome ?? kAlwaysCompleteAnimation,
                      mode: mode,
                      stage: stage,
                      detail: detail,
                      actions: actions,
                      onPickUpNext: _pickUpNext,
                      video: (_peekLive() ?? _service)?.state, // D89 3a
                      videoAspectHint: PlayerSurround.metadataAspectOf(detail),
                      // A skeleton only while a server is there to load from.
                      loading: loading,
                      onPerformer: _openPerformerPage,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
