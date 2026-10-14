/// Setting and clearing the image of a performer, studio or tag, and a
/// group's front and back images (D15, D18). A local photo is picked with
/// the system photo picker (no storage permission), scaled down and
/// compressed on the device ([PhotoPicker]) and sent as a base64 data URL,
/// which is what the server's `image` / `front_image` / `back_image`
/// update fields take. Clearing sends the field as null. The server keeps
/// no copy of the old image, so neither can be undone; clearing asks
/// first.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../connection/auth_recovery.dart';
import '../data/edit_source.dart';
import '../data/photo_picker.dart';
import '../state/edit_events.dart';
import 'gallery_manage.dart' show EditSheetAction, showEditActionSheet;
import 'edit_strings.dart';
import 'toast_anchor.dart';

/// Kinds with an image the app can set.
bool hasSettableImage(EditEntity kind) =>
    kind == EditEntity.performer ||
    kind == EditEntity.studio ||
    kind == EditEntity.tag ||
    kind == EditEntity.group;

/// The image fields of [kind] (update input names).
List<String> imageSlotsOf(EditEntity kind) => kind == EditEntity.group
    ? const <String>['front_image', 'back_image']
    : const <String>['image'];

/// The image menu of [kind] [id]: choose or remove each image.
Future<void> showEntityImageActions(
  BuildContext context, {
  required EditEntity kind,
  required String id,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final List<EditSheetAction> actions = <EditSheetAction>[
    for (final String slot in imageSlotsOf(kind)) ...<EditSheetAction>[
      EditSheetAction(
        'choose:$slot',
        Icons.add_photo_alternate_outlined,
        switch (slot) {
          'front_image' => l.entityImageChooseFront,
          'back_image' => l.entityImageChooseBack,
          _ => l.entityImageChoose,
        },
      ),
      EditSheetAction(
        'remove:$slot',
        Icons.hide_image_outlined,
        switch (slot) {
          'front_image' => l.entityImageRemoveFront,
          'back_image' => l.entityImageRemoveBack,
          _ => l.entityImageRemove,
        },
        danger: true,
      ),
    ],
  ];
  final String? v = await showEditActionSheet(
    context,
    title: kind == EditEntity.group ? l.entityImagesMenu : l.entityImageMenu,
    actions: actions,
  );
  if (v == null || !context.mounted) return;
  final List<String> parts = v.split(':');
  if (parts.first == 'choose') {
    await chooseEntityImage(context, kind: kind, id: id, slot: parts.last);
  } else {
    await removeEntityImage(context, kind: kind, id: id, slot: parts.last);
  }
}

/// Picks a photo and saves it as [slot] of [kind] [id].
Future<bool> chooseEntityImage(
  BuildContext context, {
  required EditEntity kind,
  required String id,
  String slot = 'image',
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer c = ProviderScope.containerOf(context, listen: false);
  final EditSource? source = c.read(editSourceProvider);
  if (source == null) return false;
  final BuildContext toast = lastingToastContext(context) ?? context;
  final PickedPhoto? photo;
  try {
    photo = await c.read(photoPickerProvider).pick();
  } on PhotoPickException catch (e) {
    if (toast.mounted) {
      showStashToast(
        toast,
        message: switch (e.error) {
          PhotoPickError.tooLarge => l.entityImageTooLarge,
          PhotoPickError.unreadable => l.entityImageUnreadable,
          PhotoPickError.unavailable => l.entityImageUnavailable,
        },
      );
    }
    return false;
  }
  if (photo == null) return false;
  if (toast.mounted) {
    // D212: spinner only; the words stay as the spinner's screen-reader label.
    showStashToast(toast, message: l.entityImageUploading, busy: true);
  }
  final Result<EditSnapshot> r = await source.update(
    kind,
    id,
    <String, Object?>{slot: photo.toDataUrl()},
  );
  if (!toast.mounted) return r.isOk;
  return _settle(toast, c, l, r, kind, id, l.entityImageSaved);
}

/// Asks, then clears [slot] of [kind] [id].
Future<bool> removeEntityImage(
  BuildContext context, {
  required EditEntity kind,
  required String id,
  String slot = 'image',
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer c = ProviderScope.containerOf(context, listen: false);
  final EditSource? source = c.read(editSourceProvider);
  if (source == null) return false;
  final BuildContext toast = lastingToastContext(context) ?? context;
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (BuildContext d) => AlertDialog(
      key: const ValueKey<String>('entity-image-remove-dialog'),
      title: Text(l.entityImageRemoveTitle),
      content: Text(l.entityImageRemoveBody),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('entity-image-remove-cancel'),
          onPressed: () => Navigator.of(d).pop(false),
          child: Text(l.commonCancel),
        ),
        StashButton(
          key: const ValueKey<String>('entity-image-remove-confirm'),
          label: l.entityImageRemoveConfirm,
          variant: StashButtonVariant.danger,
          onPressed: () => Navigator.of(d).pop(true),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  final Result<EditSnapshot> r = await source.update(
    kind,
    id,
    <String, Object?>{slot: null},
  );
  if (!toast.mounted) return r.isOk;
  return _settle(toast, c, l, r, kind, id, l.entityImageRemoved);
}

bool _settle(
  BuildContext toast,
  ProviderContainer c,
  AppLocalizations l,
  Result<EditSnapshot> r,
  EditEntity kind,
  String id,
  String saved,
) {
  switch (r) {
    case Ok<EditSnapshot>():
      c
          .read(editEventsProvider.notifier)
          .report(EditEventType.updated, kind, id);
      if (toast.mounted) showStashToast(toast, message: saved);
      return true;
    case Err<EditSnapshot>(:final Failure failure):
      c.read(authRecoveryProvider.notifier).report(failure);
      if (toast.mounted) {
        showStashToast(
          toast,
          message: isConnectivityFailure(failure)
              ? l.editSaveOffline
              : l.editSaveFailed(EditStrings.failureReason(l, failure)),
        );
      }
      return false;
  }
}
