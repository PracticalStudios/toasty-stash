import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/push_transition.dart';
import '../../../app/router/nav_intents.dart';
import '../../../app/session/image_providers.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/browse_routes.dart';
import '../../connection/auth_recovery.dart';
import '../data/edit_source.dart';
import '../domain/edit_fields.dart';
import '../domain/edit_forms.dart' show storedOfDraft;
import '../domain/edit_validation.dart';
import '../domain/scrape_mapping.dart';
import '../data/scrape_source.dart' show scrapeAvailable;
import '../state/edit_events.dart';
import '../state/editor_controller.dart';
import 'delete_confirm.dart';
import 'edit_field_widgets.dart';
import 'edit_strings.dart';
import 'edit_value_text.dart';
import 'link_picker.dart';
import 'scrape_screen.dart';
import 'tag_picker.dart';
import 'toast_anchor.dart';

part 'entity_editor_parts.dart';

/// Opens the editor for [target] full screen above the whole shell
/// (prototype editor overlay). The route is restorable: after the app is
/// killed in the background it comes back with the stored draft. With
/// [scrape] the scrape page opens on it as soon as the item is loaded
/// (the batch tagger, D8); it is not part of the restorable route, so a
/// restored editor does not open it again.
void openEntityEditor(
  BuildContext context,
  EditTarget target, {
  ScrapeLaunch? scrape,
}) {
  if (scrape != null) _pendingLaunches[target.draftKey] = scrape;
  Navigator.of(
    context,
    rootNavigator: true,
  ).restorablePush<void>(_editorRoute, arguments: target.toJson());
}

/// Scrape launches waiting for their editor to load, by draft key.
final Map<String, ScrapeLaunch> _pendingLaunches = <String, ScrapeLaunch>{};

@pragma('vm:entry-point')
Route<void> _editorRoute(BuildContext context, Object? arguments) =>
    StashPushRoute<void>(
      context: context,
      fullscreenDialog: true,
      builder: (BuildContext _) {
        final EditTarget? target = EditTarget.fromJson(arguments);
        return target == null
            ? const SizedBox.shrink()
            : EntityEditorScreen(target: target);
      },
    );

/// Widest the editor's content grows on tablets.
const double editorMaxWidth = 760;

/// Full-screen editor of one item (P3.2 edit, P3.3 create, P3.5 fields),
/// after the owner's prototype `editors.js`: close / title / Save bar,
/// section jump chips, field rows by section, and a footer with Delete and
/// Save. The draft is kept by [EditorController] (rotation, leaving and
/// process death keep it until it is saved or discarded); closing with
/// changes asks first.
class EntityEditorScreen extends ConsumerStatefulWidget {
  const EntityEditorScreen({super.key, required this.target});

  final EditTarget target;

  @override
  ConsumerState<EntityEditorScreen> createState() => _EntityEditorScreenState();
}

class _EntityEditorScreenState extends ConsumerState<EntityEditorScreen>
    with WidgetsBindingObserver {
  final ScrollController _scroll = ScrollController();
  final Map<EditSection, GlobalKey> _sectionKeys = <EditSection, GlobalKey>{};
  final Map<String, GlobalKey> _fieldKeys = <String, GlobalKey>{};
  EditSection? _jumped;
  bool _startQueued = false;
  bool _closing = false;

  EditTarget get _target => widget.target;

  EditorController get _ctl =>
      ref.read(editorControllerProvider(_target).notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Going to the background may end in a process kill: store now.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _ctl.flush();
    }
  }

  /// Opens the scrape page of a pending launch (batch tagger) once the
  /// item is loaded.
  void _queueLaunch() {
    final ScrapeLaunch? launch = _pendingLaunches.remove(_target.draftKey);
    if (launch == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_scrape(launch: launch));
    });
  }

  void _queueStart() {
    if (_startQueued) return;
    _startQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startQueued = false;
      if (mounted) unawaited(_ctl.start());
    });
  }

  Future<List<EditPick>?> _pick(
    EditEntity kind,
    List<EditPick> selected, {
    required bool multiple,
    Set<String> exclude = const <String>{},
  }) {
    // The shared tag picker (D93 2 A) for an item's own tags; the old
    // picker stays for every other kind and for a tag's own parent / child
    // picks (they exclude the edited item itself).
    if (kind == EditEntity.tag && multiple && exclude.isEmpty) {
      return showTagPicker(context, selected: selected);
    }
    return showLinkPicker(
      context,
      kind: kind,
      selected: selected,
      multiple: multiple,
      exclude: exclude,
    );
  }

  void _close() {
    _closing = true;
    Navigator.of(context).pop();
  }

  /// Removes the editor's route even when another route is above it.
  void _closeRoute() {
    final ModalRoute<Object?>? route = ModalRoute.of(context);
    if (route == null || route.isCurrent) {
      _close();
      return;
    }
    _closing = true;
    Navigator.of(context).removeRoute(route);
  }

  Future<void> _requestClose() async {
    if (!_ctl.dirty) {
      _close();
      return;
    }
    final AppLocalizations l = AppLocalizations.of(context);
    final bool? discard = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        key: const ValueKey<String>('edit-discard-dialog'),
        title: Text(l.editDiscardTitle),
        content: Text(l.editDiscardBody),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('edit-keep-editing'),
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(l.editKeepEditing),
          ),
          TextButton(
            key: const ValueKey<String>('edit-discard'),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(l.editDiscard),
          ),
        ],
      ),
    );
    if (discard != true || !mounted) return;
    await _ctl.discard();
    if (mounted) _close();
  }

  Future<void> _save() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final NavIntents nav = ref.read(navIntentsProvider);
    final EditSaveOutcome outcome = await _ctl.save();
    if (!mounted) return;
    // Toasts after the editor closes go where they outlive it.
    final BuildContext toast = lastingToastContext(context) ?? context;
    if (!toast.mounted) return;
    switch (outcome) {
      case EditUnchanged():
        showStashToast(toast, message: l.editUnchanged);
        _close();
      case EditInvalid(:final List<EditIssue> issues):
        showStashToast(context, message: l.editFixFields);
        _reveal(issues.first.key);
      case EditFailed(:final Failure failure):
        ref.read(authRecoveryProvider.notifier).report(failure);
        showStashToast(
          context,
          message: isConnectivityFailure(failure)
              ? l.editSaveOffline
              : l.editSaveFailed(EditStrings.failureReason(l, failure)),
        );
      case EditSaved(:final EditSnapshot snapshot, :final EditUndo? undo):
        _close();
        if (undo == null) {
          showStashToast(toast, message: l.editCreated);
          if (_target.creating && _openCreated) {
            nav.push(
              BrowseRoutes.detail(
                browseKindOf(_target.kind),
                snapshot.id,
                title: snapshot.name,
              ),
            );
          }
          return;
        }
        showStashToast(
          toast,
          message: l.editSaved,
          actionLabel: l.sceneUndo,
          onAction: () => unawaited(runUndoToast(toast, l, undo)),
        );
    }
  }

  /// A new performer, studio, tag, group or gallery opens its page after
  /// it is created (a marker stays where it was made).
  bool get _openCreated => _target.kind != EditEntity.marker;

  /// Whether this editor offers Scrape (P3.4, D31 gated).
  bool _scrapable() =>
      _target.kind != EditEntity.marker &&
      scrapeAvailable(
        ref.watch(capabilitiesProvider).value?.valueOrNull,
        _target.kind,
      );

  /// Opens the scrape page; picked values go into the draft only.
  Future<void> _scrape({ScrapeLaunch? launch}) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final EditorState st = ref.read(editorControllerProvider(_target));
    if (st.phase != EditorPhase.ready || st.saving) return;
    final Set<String>? keys = ref
        .read(capabilitiesProvider)
        .value
        ?.valueOrNull
        ?.inputKeys(editUpdateInputType(_target.kind));
    final ScrapeApplication? a = await openScrapeScreen(
      context,
      kind: _target.kind,
      itemId: _target.id,
      fields: st.fields,
      current: storedOfDraft(st.fields, st.draft),
      pendingImages: st.pendingImages,
      imageSlots: <String>[
        for (final String slot in scrapeImageSlots(_target.kind))
          if (keys == null || keys.contains(slot)) slot,
      ],
      launch: launch,
    );
    if (a == null || !mounted) return;
    final int n = _ctl.applyScraped(a.values, images: a.images);
    if (n > 0) showStashToast(context, message: l.scrapeApplied(n));
  }

  Future<void> _delete() async {
    final String? id = _target.id;
    if (id == null) return;
    final bool deleted = await confirmAndDelete(
      context,
      kind: _target.kind,
      id: id,
    );
    if (!deleted || !mounted) return;
    await _ctl.discard();
    // The delete event usually closed the editor already.
    if (mounted && !_closing) _close();
  }

  void _reveal(String fieldKey) {
    final BuildContext? c = _fieldKeys[fieldKey]?.currentContext;
    if (c == null) return;
    unawaited(
      Scrollable.ensureVisible(
        c,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : StashTokens.durFade,
        curve: StashTokens.easeSheet,
        alignment: 0.1,
      ),
    );
  }

  void _jump(EditSection s) {
    setState(() => _jumped = s);
    final BuildContext? c = _sectionKeys[s]?.currentContext;
    if (c == null) return;
    unawaited(
      Scrollable.ensureVisible(
        c,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : StashTokens.durPush,
        curve: StashTokens.easeSheet,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final EditorState st = ref.watch(editorControllerProvider(_target));
    if (st.phase == EditorPhase.loading) _queueStart();
    if (st.phase == EditorPhase.ready) _queueLaunch();
    ref.listen<EditEvent?>(editEventsProvider, (EditEvent? _, EditEvent? e) {
      // Deleted while open (here or elsewhere): nothing left to edit. A
      // dialog above the editor (the delete confirmation) stays on top, so
      // only the editor's own route is taken away.
      if (e != null &&
          e.type == EditEventType.deleted &&
          _target.id != null &&
          e.isAbout(_target.kind, _target.id!) &&
          !_closing &&
          mounted) {
        unawaited(_ctl.discard());
        _closeRoute();
      }
    });

    final String kind = EditStrings.kind(l, _target.kind);
    final String title = _target.creating
        ? l.editTitleNew(kind)
        : l.editTitleEdit(kind);
    final bool ready = st.phase == EditorPhase.ready;
    final bool canSave = ready && !st.saving;
    final String saveLabel = _target.creating ? l.editCreate : l.editSave;

    return PopScope<void>(
      canPop: _closing || !ready || !_ctl.dirty,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) unawaited(_requestClose());
      },
      child: Scaffold(
        key: ValueKey<String>('edit-screen-${_target.kind.name}'),
        appBar: AppBar(
          leading: IconButton(
            key: const ValueKey<String>('edit-close'),
            tooltip: l.editClose,
            icon: const Icon(Icons.close_rounded),
            onPressed: st.saving ? null : _requestClose,
          ),
          title: Text(
            title,
            key: const ValueKey<String>('edit-title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: <Widget>[
            if (ready && _scrapable())
              IconButton(
                key: const ValueKey<String>('edit-scrape'),
                tooltip: l.scrapeAction,
                icon: const Icon(Icons.travel_explore_rounded),
                onPressed: st.saving ? null : () => unawaited(_scrape()),
              ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: StashTokens.space2,
              ),
              child: Center(
                child: StashButton(
                  key: const ValueKey<String>('edit-save-top'),
                  label: saveLabel,
                  size: StashButtonSize.small,
                  loading: st.saving,
                  loadingSemanticLabel: l.editSaving,
                  onPressed: canSave ? _save : null,
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          // D182 Q2 A: the states crossfade (each carries its own key).
          child: StashStateSwap(child: _body(context, l, st)),
        ),
        bottomNavigationBar: ready
            ? _Footer(
                deleteLabel: _target.creating ? null : l.editDelete,
                saveLabel: saveLabel,
                saving: st.saving,
                savingLabel: l.editSaving,
                onDelete: st.saving ? null : _delete,
                onSave: canSave ? _save : null,
              )
            : null,
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l, EditorState st) {
    switch (st.phase) {
      case EditorPhase.loading:
        return const Center(
          key: ValueKey<String>('edit-loading'),
          child: StashSpinner(),
        );
      case EditorPhase.noServer:
        return StateBlock(
          key: const ValueKey<String>('edit-no-server'),
          kind: StateBlockKind.empty,
          icon: Icons.dns_outlined,
          title: l.editNoServer,
        );
      case EditorPhase.notFound:
        return StateBlock(
          key: const ValueKey<String>('edit-not-found'),
          kind: StateBlockKind.empty,
          icon: Icons.search_off_rounded,
          title: l.editNotFound,
          message: l.editNotFoundBody,
        );
      case EditorPhase.error:
        final Failure f = st.failure ?? const UnknownFailure('');
        if (isAuthRecoveryFailure(f)) {
          return AuthRecoveryBlock(
            key: const ValueKey<String>('edit-error'),
            failure: f,
          );
        }
        final bool unreachable = isConnectivityFailure(f);
        return StateBlock(
          key: const ValueKey<String>('edit-error'),
          kind: unreachable ? StateBlockKind.offline : StateBlockKind.error,
          title: l.editLoadFailed,
          message: l.editLoadFailedBody,
          actionLabel: l.browseRetry,
          onAction: _ctl.retry,
        );
      case EditorPhase.ready:
        break;
    }

    final List<EditSection> sections = editSectionsOf(st.fields);
    final bool enabled = !st.saving;
    return Column(
      children: <Widget>[
        if (sections.length > 2)
          _JumpChips(sections: sections, active: _jumped, onJump: _jump),
        if (st.restored)
          _Notice(
            key: const ValueKey<String>('edit-restored'),
            icon: Icons.history_rounded,
            message: st.serverChanged
                ? '${l.editRestored} ${l.editServerChanged}'
                : l.editRestored,
            actionLabel: l.editStartOver,
            onAction: enabled
                ? () async {
                    await _ctl.discard();
                    await _ctl.retry();
                  }
                : null,
          ),
        Expanded(
          child: SingleChildScrollView(
            key: const ValueKey<String>('edit-scroll'),
            controller: _scroll,
            padding: const EdgeInsets.only(bottom: StashTokens.space5),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: editorMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (st.sceneTitle != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          StashTokens.space4,
                          StashTokens.space3,
                          StashTokens.space4,
                          0,
                        ),
                        child: Text(
                          l.editMarkerScene(st.sceneTitle!),
                          key: const ValueKey<String>('edit-marker-scene'),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: StashPalette.of(context).textMuted,
                              ),
                        ),
                      ),
                    for (final MapEntry<String, String> e
                        in st.pendingImages.entries)
                      _PendingImageRow(
                        key: ValueKey<String>('edit-pending-image-${e.key}'),
                        slot: e.key,
                        url: e.value,
                        onRemove: enabled
                            ? () => _ctl.removePendingImage(e.key)
                            : null,
                      ),
                    for (final EditSection s in sections)
                      _section(context, l, st, s, enabled),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _section(
    BuildContext context,
    AppLocalizations l,
    EditorState st,
    EditSection s,
    bool enabled,
  ) {
    final StashPalette p = StashPalette.of(context);
    final GlobalKey key = _sectionKeys.putIfAbsent(s, GlobalKey.new);
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space4,
            StashTokens.space4,
            StashTokens.space2,
          ),
          child: Semantics(
            header: true,
            child: Text(
              EditStrings.section(l, s).toUpperCase(),
              key: ValueKey<String>('edit-section-${s.name}'),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: p.textMuted,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
        for (final EditFieldSpec f in st.fields)
          if (f.section == s)
            KeyedSubtree(
              key: _fieldKeys.putIfAbsent(f.key, GlobalKey.new),
              child: EditFieldRow(
                spec: f,
                value: st.draft[f.key],
                issues: st.issuesOf(f.key),
                enabled: enabled,
                itemId: _target.id,
                partialDates: st.partialDates,
                pickLinks: _pick,
                onChanged: (Object? v) => _ctl.set(f.key, v),
              ),
            ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: p.outlineVariant)),
          ),
          child: const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
