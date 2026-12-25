import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';

import '../../app/session/address_adding.dart' show AddressProof;
import '../../app/session/session_providers.dart' show serversProvider;
import '../../core/result.dart';
import '../../data/connection/server_address.dart';
import '../../data/connection/stash_server.dart';
import 'landing/status_line.dart' show shortAddress;
import 'same_server_offer.dart';
import 'server_merge_dialogs.dart';
import 'setup/setup_controller.dart';

/// Editing server [editId] to an address that proved to be the saved server
/// [match] (multi-address). Rule A: [findSavedMatch] returns a
/// match only when BOTH servers are strongly proven at the address, so this
/// always shows the merge offer (a Yes runs the merge of [match] into the
/// edited server inside a dialog with progress and result). `handled` is
/// true when the merge was run (the edit is not saved then); `done` when it
/// and the saving of the typed address finished.
Future<({bool handled, bool done})> offerMergeOnEdit(
  BuildContext context,
  WidgetRef ref, {
  required String editId,
  required ({StashServer server, AddressProof proof, AddressProof? mine}) match,
  required ServerAddress address,
  // The edited address is not the merged server's own, so the
  // survivor gets it after the merge (when given).
  SetupController? controller,
}) async {
  final String into =
      ref.read(serversProvider).value?.registry.byId(editId)?.name ?? '';
  final bool addressIsTheirs = match.server.allAddresses.any(
    (ServerAddressEntry e) => e.baseUrl == address.canonical,
  );
  final bool merge = await showMergeOffer(
    context,
    name: match.server.name,
    into: into,
    address: shortAddress(address),
  );
  if (!merge || !context.mounted) return (handled: false, done: false);
  final bool done = await showServerMergeRun(
    context,
    mergedName: match.server.name,
    intoName: into,
    run: () => ref
        .read(serversProvider.notifier)
        .mergeInto(
          editId,
          match.server.id,
          provenAddress: address.canonical,
          // A proof that could not read the /24 confirms
          // nothing.
          proofPrefix: match.proof.phonePrefix ?? '',
          survivorProof: match.mine,
          mergedProof: match.proof,
        ),
  );
  if (!done || controller == null || !context.mounted) {
    return (handled: true, done: done);
  }
  // The list was read again after the merge: the survivor takes the address
  // the user typed (it was proven for both servers). When
  // the address was the merged server's own, the survivor lists it already
  // with that server's OLD proxy settings and certificate pin; saving it
  // again writes the ones typed and trusted just now.
  final StashServer? survivor =
      (await ref.read(serversProvider.future)).registry.byId(editId);
  if (survivor != null &&
      (addressIsTheirs ||
          !survivor.allAddresses.any(
            (ServerAddressEntry e) => e.baseUrl == address.canonical,
          ))) {
    // A failed save is not "done": the screen
    // stays, with the save problem the controller set, instead of going
    // home as if the address was saved. The edited server stays active.
    final Result<StashServer> saved = await controller.addAsAddress(
      survivor,
      proofPrefix: match.proof.phonePrefix ?? '',
      switchActive: false,
    );
    if (!saved.isOk) return (handled: true, done: false);
  }
  return (handled: true, done: true);
}

/// Before a server is saved, or an edit is saved: the saved server it may
/// be. Adding: the same-server offer, only for a strong proof (rule
/// A); Yes saves it as another address of that server and goes home.
/// Editing: [offerMergeOnEdit]. True when this was handled (nothing more is
/// saved); "keep as new server", No and a dismissed dialog return false.
Future<bool> offerSameServerOrMerge(
  BuildContext context,
  WidgetRef ref, {
  required SetupController controller,
  required SetupArgs args,
  required String? editId,
}) async {
  final ({StashServer server, AddressProof proof, AddressProof? mine})? match =
      await controller.findSavedMatch();
  final ServerAddress? address = ref.read(setupControllerProvider(args)).address;
  if (!context.mounted || match == null || address == null) return false;
  if (editId != null) {
    final ({bool handled, bool done}) r = await offerMergeOnEdit(
      context,
      ref,
      editId: editId,
      match: match,
      address: address,
      controller: controller,
    );
    if (r.done && context.mounted) context.go(AppRoutes.home);
    return r.handled;
  }
  final bool add = await showSameServerOffer(
    context,
    name: match.server.name,
    address: shortAddress(address),
  );
  if (!add || !context.mounted) return false;
  final Result<StashServer> saved = await controller.addAsAddress(
    match.server,
    // Confirmed only on the /24 the proof ran on.
    proofPrefix: match.proof.phonePrefix ?? '',
  );
  if (saved.isOk && context.mounted) context.go(AppRoutes.home);
  return saved.isOk;
}
