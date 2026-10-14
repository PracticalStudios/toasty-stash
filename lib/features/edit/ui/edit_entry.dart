import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/card_menu_kinds.dart'
    show neverShowKindOf, toggleNeverShow;
import '../../entities/state/entity_detail_controller.dart'
    show entityDetailControllerProvider;
import '../../feed/engine/feed_engine.dart' show NamedRef, NeverShowKind;
import '../../foryou/state/foryou_feedback.dart' show forYouFeedbackProvider;
import '../../gallery/state/gallery_detail_controller.dart';
import '../data/edit_source.dart';
import '../state/edit_events.dart';
import '../state/editor_controller.dart';
import 'delete_confirm.dart';
import 'edit_strings.dart';
import 'entity_editor_screen.dart';
import 'entity_image.dart';
import 'gallery_manage.dart';
import 'group_order_screen.dart';
import 'merge_screen.dart';
import '../data/merge_source.dart' show mergeAvailableProvider;

export 'merge_screen.dart' show MergeOutcome, mergeItems;
export '../state/edit_events.dart'
    show EditEvent, EditEventType, editEventsProvider;
export 'delete_confirm.dart' show confirmAndDelete;
export 'edit_strings.dart' show browseKindOf, editKindOf;
export 'entity_editor_screen.dart' show openEntityEditor;
export '../state/editor_controller.dart' show EditTarget;

/// Opens the editor of [kind] [id].
void openItemEditor(BuildContext context, BrowseKind kind, String id) =>
    openEntityEditor(context, EditTarget.edit(editKindOf(kind), id));

/// Opens the editor of a new [kind] (performer, studio, tag, group,
/// gallery); it opens the new item's page after it is created.
void openItemCreator(BuildContext context, BrowseKind kind) =>
    openEntityEditor(context, EditTarget.create(editKindOf(kind)));

/// Whether a [kind] can be created from its Browse list.
bool browseKindCreatable(BrowseKind kind) {
  final EditEntity k = editKindOf(kind);
  return k.creatable && k != EditEntity.marker;
}

/// Calls [onSaved] when an edit of [kind] [id] is saved (or undone), and,
/// with [markersToo], when any marker is created, changed or deleted (a
/// scene page lists its markers). Detail pages reload with it.
void listenForItemEdits(
  WidgetRef ref, {
  required BrowseKind kind,
  required String id,
  bool markersToo = false,
  required VoidCallback onSaved,
}) {
  final EditEntity k = editKindOf(kind);
  ref.listen<EditEvent?>(editEventsProvider, (EditEvent? _, EditEvent? e) {
    if (e == null) return;
    final bool mine = e.type == EditEventType.updated && e.isAbout(k, id);
    final bool marker = markersToo && e.kind == EditEntity.marker;
    if (mine || marker) onSaved();
  });
}

/// Calls [onChange] when an item of [kind] is created or deleted (lists
/// reload with it).
void listenForListEdits(
  WidgetRef ref, {
  required BrowseKind kind,
  required VoidCallback onChange,
}) {
  final EditEntity k = editKindOf(kind);
  ref.listen<EditEvent?>(editEventsProvider, (EditEvent? _, EditEvent? e) {
    if (e != null && e.kind == k && e.type != EditEventType.updated) {
      onChange();
    }
  });
}

/// The "⋮" of a detail page's app bar: Edit and Delete (D6/D13/D16–D19,
/// D9, D11). After the item is deleted (here or in its editor) the page
/// closes as soon as it is on top again.
class EditItemMenu extends ConsumerStatefulWidget {
  const EditItemMenu({super.key, required this.kind, required this.id});

  final BrowseKind kind;
  final String id;

  @override
  ConsumerState<EditItemMenu> createState() => _EditItemMenuState();
}

class _EditItemMenuState extends ConsumerState<EditItemMenu> {
  /// The item is gone; the page closes once nothing covers it.
  bool _gone = false;

  void _closeWhenOnTop(ModalRoute<Object?>? route) {
    if (!_gone || route == null || !route.isCurrent) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_gone) return;
      _gone = false;
      Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final EditEntity k = editKindOf(widget.kind);
    // Rebuilds when the page comes back on top (a dialog or the editor
    // above it closed).
    final ModalRoute<Object?>? route = ModalRoute.of(context);
    ref.listen<EditEvent?>(editEventsProvider, (EditEvent? _, EditEvent? e) {
      if (e != null &&
          e.type == EditEventType.deleted &&
          e.isAbout(k, widget.id)) {
        _gone = true;
        _closeWhenOnTop(ModalRoute.of(context));
      }
    });
    _closeWhenOnTop(route);
    return PopupMenuButton<String>(
      key: const ValueKey<String>('edit-item-menu'),
      tooltip: l.editMenuMore,
      icon: const Icon(Icons.more_vert_rounded),
      iconSize: StashTokens.iconSm,
      onSelected: (String v) {
        if (v == 'edit') {
          openItemEditor(context, widget.kind, widget.id);
        } else if (v == 'delete') {
          unawaited(confirmAndDelete(context, kind: k, id: widget.id));
        } else {
          _extra(context, k, v);
        }
      },
      itemBuilder: (BuildContext c) => <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          key: const ValueKey<String>('edit-item-edit'),
          value: 'edit',
          child: ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(l.editMenuEdit),
          ),
        ),
        ..._extraEntries(l, k),
        PopupMenuItem<String>(
          key: const ValueKey<String>('edit-item-delete'),
          value: 'delete',
          child: ListTile(
            leading: const Icon(Icons.delete_outline_rounded),
            title: Text(l.editMenuDelete),
          ),
        ),
      ],
    );
  }
}

extension on _EditItemMenuState {
  /// Content actions of some kinds: gallery images, cover and chapters
  /// (D9), a group's order and images (D18), an entity's image (D15).
  List<PopupMenuEntry<String>> _extraEntries(AppLocalizations l, EditEntity k) {
    PopupMenuItem<String> item(String v, IconData icon, String label) =>
        PopupMenuItem<String>(
          key: ValueKey<String>('edit-item-$v'),
          value: v,
          child: ListTile(leading: Icon(icon), title: Text(label)),
        );
    return <PopupMenuEntry<String>>[
      if (k == EditEntity.gallery) ...<PopupMenuEntry<String>>[
        item(
          'add-images',
          Icons.add_photo_alternate_outlined,
          l.galleryAddImages,
        ),
        item('add-chapter', Icons.bookmark_add_outlined, l.galleryAddChapter),
        item('reset-cover', Icons.restart_alt_rounded, l.galleryResetCover),
      ],
      if (k == EditEntity.group) ...<PopupMenuEntry<String>>[
        item(
          'order-scenes',
          Icons.format_list_numbered_rounded,
          l.groupReorderScenes,
        ),
        item(
          'order-subgroups',
          Icons.low_priority_rounded,
          l.groupReorderSubGroups,
        ),
      ],
      if (hasSettableImage(k))
        item(
          'image',
          Icons.image_outlined,
          k == EditEntity.group ? l.entityImagesMenu : l.entityImageMenu,
        ),
      // P3.4: tags, performers (v0.31.0+, D31) and scenes can be merged.
      if (ref.watch(mergeAvailableProvider(k)))
        item('merge', Icons.merge_type_rounded, l.mergeAction),
      // D76.3: a performer, studio or tag page's way into Never show.
      if (neverShowKindOf(widget.kind) case final NeverShowKind n)
        ref.watch(forYouFeedbackProvider).never.contains(n, widget.id)
            ? item(
                'foryou-show',
                Icons.visibility_outlined,
                l.forYouShowAgainMenu,
              )
            : item(
                'foryou-never',
                Icons.block_rounded,
                l.forYouNeverWindowTitle,
              ),
    ];
  }

  void _extra(BuildContext context, EditEntity k, String v) {
    final String id = widget.id;
    switch (v) {
      case 'add-images':
        unawaited(addImagesToGallery(context, id));
      case 'add-chapter':
        final int count =
            ref
                .read(galleryDetailControllerProvider(id))
                .detail
                ?.card
                .imageCount ??
            0;
        unawaited(
          editGalleryChapter(context, galleryId: id, imageCount: count),
        );
      case 'reset-cover':
        unawaited(
          resetGalleryCover(
            context,
            id,
            previousCoverId: ref
                .read(galleryDetailControllerProvider(id))
                .detail
                ?.cover
                ?.id,
          ),
        );
      case 'order-scenes':
        openGroupOrder(context, groupId: id);
      case 'order-subgroups':
        openGroupOrder(context, groupId: id, subGroups: true);
      case 'image':
        unawaited(showEntityImageActions(context, kind: k, id: id));
      case 'foryou-never' || 'foryou-show':
        final NeverShowKind? n = neverShowKindOf(widget.kind);
        if (n == null) return;
        final String name =
            ref
                .read(
                  entityDetailControllerProvider((kind: widget.kind, id: id)),
                )
                .detail
                ?.name ??
            id;
        toggleNeverShow(
          context,
          ProviderScope.containerOf(context, listen: false),
          n,
          NamedRef(id, name),
          show: v == 'foryou-show',
        );
      case 'merge':
        // This item starts as the one kept; when another is picked and
        // this one is merged away, its page closes on the delete event.
        unawaited(
          mergeItems(
            context,
            kind: k,
            ids: <String>[id],
            destinationId: id,
            pageId: id,
          ),
        );
    }
  }
}

/// Menu entry label for creating a [kind] ("New performer").
String newItemLabel(AppLocalizations l, BrowseKind kind) =>
    l.editMenuNew(EditStrings.kind(l, editKindOf(kind)));
