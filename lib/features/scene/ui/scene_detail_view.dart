import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/router/routes.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../home/ui/item_open.dart' show entityLocation;
import '../../browse/model/browse_kind.dart';
import '../../connection/auth_recovery.dart';
import '../../edit/ui/edit_entry.dart';
import '../../player/mini/mini_player.dart' show miniPlayerProvider;
import '../../player/queue/play_list_handoff.dart';
import '../../playlists/domain/playlist_labels.dart';
import '../../playlists/state/playlist_state.dart'
    show playlistGroupIdsProvider;
import '../data/scene_detail_source.dart';
import '../state/scene_detail_controller.dart';
import 'scene_detail_parts.dart';
import 'scene_format.dart';

part 'scene_detail_view_actions.dart';
part 'scene_detail_view_layouts.dart';
part 'scene_detail_view_sections.dart';

// Tab ids (restored).
const String _tabDetails = 'details';
const String _tabMarkers = 'markers';
const String _tabFiles = 'files';
const String _tabGalleries = 'galleries';
const String _tabGroups = 'groups';

/// Scene detail body (P2.3) for `/browse/scene/<id>`; the Browse detail
/// frame supplies the app bar.
///
/// * Compact: one column — hero, identity, actions, rating, ribbon strip,
///   then About, Markers, Performers, Tags, Groups, Galleries, Details,
///   Links, Custom fields, Stash IDs, File info and History (prototype
///   `detail.js` buildScene). A landscape phone puts hero and identity
///   side by side.
/// * Medium: hero and identity side by side (stacked under 720), tabs
///   below (tablet mockup §5).
/// * Expanded: sticky identity pane (440) + scrolling tab pane.
///
/// Layout follows the window size on every build; the loaded scene, the
/// tab and the open sections live outside the layout, so rotation and
/// resize keep them (and never refetch).
class SceneDetailView extends ConsumerStatefulWidget {
  const SceneDetailView({super.key, required this.sceneId, this.listToken});

  final String sceneId;

  /// Set when the scene was opened from a list (Browse, "See all", a
  /// detail shelf): Play then plays that list from this scene (D27.1).
  final String? listToken;

  @override
  ConsumerState<SceneDetailView> createState() => _SceneDetailViewState();
}

class _SceneDetailViewState extends ConsumerState<SceneDetailView>
    with RestorationMixin {
  final RestorableString _tab = RestorableString(_tabDetails);
  final RestorableBool _filesOpen = RestorableBool(false);
  final RestorableBool _historyOpen = RestorableBool(false);
  final RestorableBool _stashIdsOpen = RestorableBool(false);
  final RestorableBool _markersOpen = RestorableBool(false);
  bool _startQueued = false;

  @override
  String? get restorationId => 'scene-detail-${widget.sceneId}';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_tab, 'tab-id');
    registerForRestoration(_filesOpen, 'files-open');
    registerForRestoration(_historyOpen, 'history-open');
    registerForRestoration(_stashIdsOpen, 'stash-ids-open');
    registerForRestoration(_markersOpen, 'markers-open');
  }

  @override
  void dispose() {
    _tab.dispose();
    _filesOpen.dispose();
    _historyOpen.dispose();
    _stashIdsOpen.dispose();
    _markersOpen.dispose();
    super.dispose();
  }

  SceneDetailController get _ctl =>
      ref.read(sceneDetailControllerProvider(widget.sceneId).notifier);

  void _queueStart() {
    if (_startQueued) return;
    _startQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startQueued = false;
      if (mounted) _ctl.start();
    });
  }

  /// [setState] for the parts of this view (its extensions in the
  /// `scene_detail_view_*.dart` part files).
  void _rebuild(VoidCallback fn) => setState(fn);

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) =>
      StashStateSwap(child: _buildState(context));

  /// The page for its current state (D182 Q2 A: [build] crossfades the
  /// skeleton, the blocks and the page; each block carries its own key,
  /// the loaded page is the one keyless content).
  Widget _buildState(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SceneDetailState st = ref.watch(
      sceneDetailControllerProvider(widget.sceneId),
    );
    if (st.phase == SceneDetailPhase.loading) _queueStart();
    ref.listen(sceneDetailControllerProvider(widget.sceneId), (
      SceneDetailState? prev,
      SceneDetailState next,
    ) {
      final Failure? f = next.refreshFailure;
      if (f == null || f == prev?.refreshFailure) return;
      _reportAuth(f);
      // D57.7–8: an unreachable server keeps the details quietly; only a
      // real refresh error gets one short line.
      if (!isConnectivityFailure(f) && !isAuthRecoveryFailure(f)) {
        showStashToast(
          context,
          message: AppLocalizations.of(context).sceneRefreshFailed,
        );
      }
    });
    // Saved in the editor (or a marker added or changed): show it.
    listenForItemEdits(
      ref,
      kind: BrowseKind.scene,
      id: widget.sceneId,
      markersToo: true,
      onSaved: () => unawaited(_ctl.refresh()),
    );

    switch (st.phase) {
      case SceneDetailPhase.loading:
        return _skeleton(context, l);
      case SceneDetailPhase.noServer:
        return StateBlock(
          key: const ValueKey<String>('scene-no-server'),
          kind: StateBlockKind.empty,
          icon: Icons.dns_outlined,
          title: l.sceneNoServerTitle,
          message: l.sceneNoServerBody,
        );
      case SceneDetailPhase.notFound:
        return StateBlock(
          key: const ValueKey<String>('scene-not-found'),
          kind: StateBlockKind.empty,
          icon: Icons.search_off_rounded,
          title: l.sceneNotFoundTitle,
          message: l.sceneNotFoundBody,
        );
      case SceneDetailPhase.error:
        final Failure f = st.failure ?? const UnknownFailure('');
        if (isAuthRecoveryFailure(f)) {
          return AuthRecoveryBlock(
            key: const ValueKey<String>('scene-error'),
            failure: f,
          );
        }
        if (isConnectivityFailure(f)) {
          // D57.7–8: the quiet placeholder; the page loads when the server
          // answers, or on a pull.
          return QuietPlaceholder(
            key: const ValueKey<String>('scene-quiet'),
            onRefresh: _ctl.retry,
          );
        }
        return StateBlock(
          key: const ValueKey<String>('scene-error'),
          kind: StateBlockKind.error,
          title: l.sceneErrorTitle,
          message: l.sceneErrorBody,
          actionLabel: l.browseRetry,
          onAction: _ctl.retry,
        );
      case SceneDetailPhase.ready:
        break;
    }

    final SceneDetail d = st.detail!;
    final SceneDetailActions actions = SceneDetailActions(
      play: _play,
      resume: _resume,
      open: _open,
      rate: _rate,
      ratingEnabled: !st.writing,
      changeO: (OCountChange c) => unawaited(_changeO(c)),
    );
    final Widget content = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double width = box.maxWidth;
        final double gutter = width < StashTokens.roomyContentWidth
            ? StashTokens.gutterCompact
            : StashTokens.gutterRoomy;
        return switch (windowClassOf(context)) {
          WindowClass.expanded => _expanded(context, l, d, actions),
          WindowClass.medium => _medium(context, l, d, actions, width, gutter),
          WindowClass.compact => _phone(context, l, d, actions, width, gutter),
        };
      },
    );

    return content;
  }
}
