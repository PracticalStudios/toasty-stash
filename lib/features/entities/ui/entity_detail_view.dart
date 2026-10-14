import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/router/routes.dart';
import '../../../app/session/load_shape.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../home/ui/item_open.dart' show entityLocation;
import '../../browse/data/browse_play_list.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../../browse/state/card_favorites.dart';
import '../../browse/state/sort_memory.dart';
import '../../browse/ui/browse_strings.dart';
import '../../browse/ui/scene_card_actions.dart';
import '../../connection/auth_recovery.dart';
import '../../edit/ui/edit_entry.dart';
import '../data/entity_detail_source.dart';
import '../domain/entity_detail.dart';
import '../domain/entity_related.dart';
import '../state/entity_channel.dart';
import '../state/entity_detail_controller.dart';
import 'entity_channel_page.dart';
import 'entity_detail_parts.dart';
import 'entity_format.dart';

part 'entity_detail_view_actions.dart';
part 'entity_detail_view_channel.dart';
part 'entity_detail_view_layouts.dart';
part 'entity_detail_view_sections.dart';

/// Detail body (P3.2a) for `/browse/<kind>/<id>` of performers, studios,
/// tags, groups and scene markers; the Browse detail frame supplies the app
/// bar.
///
/// * Compact: one column — hero (name as shadowed text on the media),
///   identity chips, favorite / rating, about, related shelves, key facts,
///   links, custom fields, stash IDs, More (prototype `detail.js`). A
///   landscape phone puts hero and identity side by side.
/// * Medium: hero and identity side by side (stacked under 720), sections
///   below.
/// * Expanded: sticky identity pane (440) + scrolling section pane.
///
/// The loaded entity, the include-children switch, the group cover side
/// and the More section live outside the layout, so rotation and resize
/// keep them and never refetch; the switch, cover side and More survive
/// process death through restoration.
class EntityDetailView extends ConsumerStatefulWidget {
  const EntityDetailView({
    super.key,
    required this.kind,
    required this.id,
    this.initialChip,
  });

  final BrowseKind kind;
  final String id;

  /// The chip a channel page selects when it first opens (OC100), from the
  /// entry point's route (`?tab=`). Ignored by non-channel kinds.
  final EntityChannelChip? initialChip;

  @override
  ConsumerState<EntityDetailView> createState() => _EntityDetailViewState();
}

class _EntityDetailViewState extends ConsumerState<EntityDetailView>
    with RestorationMixin {
  final RestorableBool _includeChildren = RestorableBool(false);
  final RestorableBool _showBack = RestorableBool(false);
  final RestorableBool _moreOpen = RestorableBool(false);
  final RestorableBool _markersOpen = RestorableBool(false);
  bool _startQueued = false;

  EntityKey get _key => (kind: widget.kind, id: widget.id);

  String get _prefix => '${widget.kind.segment}-${widget.id}';

  @override
  String? get restorationId => 'entity-detail-$_prefix';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_includeChildren, 'include-children');
    registerForRestoration(_showBack, 'show-back');
    registerForRestoration(_moreOpen, 'more-open');
    registerForRestoration(_markersOpen, 'markers-open');
  }

  @override
  void dispose() {
    _includeChildren.dispose();
    _showBack.dispose();
    _moreOpen.dispose();
    _markersOpen.dispose();
    super.dispose();
  }

  EntityDetailController get _ctl =>
      ref.read(entityDetailControllerProvider(_key).notifier);

  void _queueStart() {
    if (_startQueued) return;
    _startQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startQueued = false;
      if (mounted) _ctl.start();
    });
  }

  /// [setState] for the parts of this view (its extensions in the
  /// `entity_detail_view_*.dart` part files).
  void _rebuild(VoidCallback fn) => setState(fn);

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final EntityDetailState st = ref.watch(
      entityDetailControllerProvider(_key),
    );
    final String kindName = BrowseStrings.kindOne(l, widget.kind).toLowerCase();
    if (st.phase == EntityDetailPhase.loading) _queueStart();
    ref.listen(entityDetailControllerProvider(_key), (
      EntityDetailState? prev,
      EntityDetailState next,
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
    // Saved in the editor: show it.
    listenForItemEdits(
      ref,
      kind: widget.kind,
      id: widget.id,
      onSaved: () => unawaited(_ctl.refresh()),
    );

    // D172: one reveal for the whole page: the loading look is the real
    // layout's skeleton, and the page appears as a unit once its header
    // pictures (and a channel's first cards) are in, at most 0.5 s after
    // the details; every other state fades in over it.
    Widget reveal(Widget? content) => LoadReveal(
      key: const ValueKey<String>('entity-reveal'),
      placeholder: _skeleton(context, l, kindName),
      // D182 Q2 A: a swap between two shown states (an error and the
      // page) crossfades; the arrival from the skeleton is the reveal's.
      child: content == null ? null : StashStateSwap(child: content),
    );
    switch (st.phase) {
      case EntityDetailPhase.loading:
        return reveal(null);
      case EntityDetailPhase.noServer:
        return reveal(
          StateBlock(
            key: const ValueKey<String>('entity-no-server'),
            kind: StateBlockKind.empty,
            icon: Icons.dns_outlined,
            title: l.sceneNoServerTitle,
            message: l.sceneNoServerBody,
          ),
        );
      case EntityDetailPhase.notFound:
        return reveal(
          StateBlock(
            key: const ValueKey<String>('entity-not-found'),
            kind: StateBlockKind.empty,
            icon: Icons.search_off_rounded,
            title: l.entityNotFoundTitle(kindName),
            message: l.entityNotFoundBody,
          ),
        );
      case EntityDetailPhase.error:
        final Failure f = st.failure ?? const UnknownFailure('');
        if (isAuthRecoveryFailure(f)) {
          return reveal(
            AuthRecoveryBlock(
              key: const ValueKey<String>('entity-error'),
              failure: f,
            ),
          );
        }
        if (isConnectivityFailure(f)) {
          // D57.7–8: the quiet placeholder; the page loads when the server
          // answers, or on a pull.
          return reveal(
            QuietPlaceholder(
              key: const ValueKey<String>('entity-quiet'),
              onRefresh: _ctl.retry,
            ),
          );
        }
        return reveal(
          StateBlock(
            key: const ValueKey<String>('entity-error'),
            kind: StateBlockKind.error,
            title: l.entityErrorTitle(kindName),
            message: l.entityErrorBody,
            actionLabel: l.browseRetry,
            onAction: _ctl.retry,
          ),
        );
      case EntityDetailPhase.ready:
        break;
    }

    final EntityDetail d = st.detail!;
    // Before reveal() builds the placeholder: see _rememberPicture.
    _rememberPicture(d);
    final bool channel = isChannelKind(d.kind);
    // Keep every shelf's first page while this page is shown, so a shelf
    // scrolled out of the lazy list and back is not read again (and the
    // list's height does not change under the user). The channel page
    // keeps its own lists.
    if (!channel) {
      for (final RelatedSpec s in _specs(d)) {
        ref.listen(entityRelatedProvider(s), (_, _) {});
      }
    }
    final EntityDetailActions actions = EntityDetailActions(
      open: _open,
      openList: _openList,
      openSceneInList: _openSceneInList,
      playSceneInList: _playSceneInList,
      play: _play,
      setFavorite: _setFavorite,
      rate: _rate,
      writesEnabled: !st.writing,
    );

    final Widget content = channel
        ? _channel(l, d, actions)
        : LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) {
              final double width = box.maxWidth;
              final double gutter = width < StashTokens.roomyContentWidth
                  ? StashTokens.gutterCompact
                  : StashTokens.gutterRoomy;
              return switch (windowClassOf(context)) {
                WindowClass.expanded => _expanded(l, d, actions),
                WindowClass.medium => _medium(l, d, actions, width, gutter),
                WindowClass.compact => _phone(l, d, actions, width, gutter),
              };
            },
          );

    return reveal(content);
  }
}
