/// D97.1: which image a gallery card shows.
///
/// The Stash cover is always preferred; only when the cover is LANDSCAPE
/// (wider than tall) the earliest portrait image among the gallery's first
/// 8 images (Stash's own order, path ascending) replaces it on cards. No
/// portrait among them, an unknown cover shape, a server without the read
/// or a failure: the Stash cover stays. Never reshuffles once chosen.
///
/// The user must never SEE a switch from the cover to the pick: the pick
/// is resolved before the card is drawn, in batches, remembered across
/// launches, and a card that still waits shows the loading placeholder,
/// never the cover first. See [GalleryCoverPicker] (gallery_cover_picker)
/// for the design and its costs; this file holds the rule and the
/// providers.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/session/snapshot_providers.dart';
import '../../browse/model/browse_item.dart';
import 'gallery_cover_picker.dart';

/// A gallery card whose Stash cover is landscape and whose portrait
/// replacement still has to be looked up (D97.1). The values double as the
/// provider key: one query per gallery identity per session.
@immutable
class GalleryCoverPick {
  const GalleryCoverPick({
    required this.galleryId,
    required this.coverUrl,
    required this.coverWidth,
    required this.coverHeight,
    required this.imageCount,
  });

  /// The pick [item]'s portrait card should make, or null when the Stash
  /// cover is kept: a portrait or square cover, unknown dimensions (an
  /// older answer), or no images to look through.
  static GalleryCoverPick? maybeOf(BrowseItem item) {
    final int? w = item.coverWidth;
    final int? h = item.coverHeight;
    if (item.id.isEmpty || item.imageCount <= 0) return null;
    if (w == null || h == null || w <= 0 || h <= 0) return null;
    if (h >= w) return null;
    return GalleryCoverPick(
      galleryId: item.id,
      coverUrl: item.imageUrl,
      coverWidth: w,
      coverHeight: h,
      imageCount: item.imageCount,
    );
  }

  final String galleryId;
  final String? coverUrl;
  final int coverWidth;
  final int coverHeight;
  final int imageCount;

  /// Identity of the answer: the gallery, its cover (path and query, so a
  /// changed cover asks again) and shape, and its image count. Not the
  /// server (the remembered file is per server).
  String get key {
    final Uri? u = coverUrl == null ? null : Uri.tryParse(coverUrl!);
    final String cover = u == null ? '' : '${u.path}?${u.query}';
    return '$galleryId|$cover|${coverWidth}x$coverHeight|$imageCount';
  }

  @override
  bool operator ==(Object other) =>
      other is GalleryCoverPick &&
      other.galleryId == galleryId &&
      other.coverUrl == coverUrl &&
      other.coverWidth == coverWidth &&
      other.coverHeight == coverHeight &&
      other.imageCount == imageCount;

  @override
  int get hashCode =>
      Object.hash(galleryId, coverUrl, coverWidth, coverHeight, imageCount);

  @override
  String toString() => 'GalleryCoverPick($galleryId, $coverWidth×$coverHeight)';
}

/// The picker of the active session (null without one): sources hand it
/// pages, cards read their pick from it. Remembers picks across launches
/// in the snapshot store.
final Provider<GalleryCoverPicker?> galleryCoverPickerProvider =
    Provider<GalleryCoverPicker?>((Ref ref) {
      final ServerSession? session = ref.watch(serverSessionProvider).value;
      if (session == null) return null;
      final GalleryCoverPicker picker = GalleryCoverPicker.of(
        session,
        store: ref.read(jsonSnapshotStoreProvider),
      );
      ref.onDispose(() => unawaited(picker.flush()));
      final AppLifecycleListener? life = _pickerLifecycle(picker);
      if (life != null) ref.onDispose(life.dispose);
      return picker;
    });

/// Writes the picks when the app is hidden or paused, so a kill after the
/// app went to the background keeps them. Null where no widgets binding
/// exists (plain unit tests).
AppLifecycleListener? _pickerLifecycle(GalleryCoverPicker picker) {
  try {
    return AppLifecycleListener(
      onHide: () => unawaited(picker.flush()),
      onPause: () => unawaited(picker.flush()),
    );
  } catch (_) {
    return null;
  }
}

/// What [pick]'s card draws (see [GalleryCoverPicker]): the loading
/// placeholder while the pick is unknown, for at most the picker's cap;
/// then the portrait image, or the Stash cover, for good in this session.
/// The state lives in the picker, so a card scrolled away and back (or a
/// second card of the same gallery) gets the same answer on its first
/// frame.
final galleryCoverChoiceProvider = Provider.autoDispose
    .family<GalleryCoverChoice, GalleryCoverPick>((
      Ref ref,
      GalleryCoverPick pick,
    ) {
      final GalleryCoverPicker? picker = ref.watch(galleryCoverPickerProvider);
      if (picker == null) return GalleryCoverChoice.keep;
      final GalleryCoverChoice known = picker.peek(pick);
      if (!known.pending) return known;
      // Not known: ask (visible cards first), and decide when the answer
      // comes or the cap runs out, whichever is first.
      final Future<void> asked = picker.request(<GalleryCoverPick>[
        pick,
      ], urgent: true);
      final Timer cap = Timer(picker.remaining(pick), () {
        if (!ref.mounted) return;
        picker.giveUp(pick);
        ref.invalidateSelf();
      });
      ref.onDispose(cap.cancel);
      unawaited(
        asked.then((_) {
          if (!ref.mounted) return;
          // Answered, or the read failed: a failed read keeps the cover.
          if (picker.peek(pick).pending) picker.giveUp(pick);
          ref.invalidateSelf();
        }),
      );
      return GalleryCoverChoice.waiting;
    });
