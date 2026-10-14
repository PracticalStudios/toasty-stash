part of 'playlist_repository.dart';

/// D147 deletion follows the existing D104 ownership convention: the marked
/// root and the marked shared tag. A child must carry that tag; the tag is
/// re-read here, never taken from the discovery that offered the menu.
/// Cached ids and names alone never authorize deletion.
extension PlaylistDeletion on PlaylistRepository {
  Future<Result<void>> deletePlaylist(PlaylistInfo info) async {
    if (info.isVirtual || info.isWatchLater) {
      return const Err<void>(ForbiddenFailure());
    }
    final Result<PlaylistLayout> read = await layout(refresh: true);
    if (read case Err<PlaylistLayout>(:final Failure failure)) {
      return Err<void>(failure);
    }
    final PlaylistLayout current = read.valueOrNull!;
    final String? rootId = current.rootId;
    final String? tagId = current.tagId;
    final PlaylistInfo? target = current.byId(info.id);
    if (rootId == null ||
        tagId == null ||
        info.id == rootId ||
        target == null ||
        target.isWatchLater) {
      return const Err<void>(ForbiddenFailure());
    }
    // Re-read both markers even when discovery used remembered ids: editing
    // a marker may be safe for reads/saves, but never for a destructive write.
    final Result<List<Map<String, dynamic>>> tags = await _tags(
      ids: <String>[tagId],
    );
    if (tags case Err<List<Map<String, dynamic>>>(:final Failure failure)) {
      return Err<void>(failure);
    }
    if (tags.valueOrNull!.length != 1 ||
        tags.valueOrNull!.single['id'] != tagId ||
        !PlaylistRepository._marked(
          tags.valueOrNull!.single['description'],
          PlaylistNames.tagMarker,
        )) {
      return const Err<void>(ForbiddenFailure());
    }
    final Result<Map<String, dynamic>?> root =
        await _run<Map<String, dynamic>?>(
          documentNodeQueryPlaylistRoot,
          'PlaylistRoot',
          <String, dynamic>{'id': rootId},
          (Map<String, dynamic> data) =>
              data['findGroup'] as Map<String, dynamic>?,
        );
    if (root case Err<Map<String, dynamic>?>(:final Failure failure)) {
      return Err<void>(failure);
    }
    final Map<String, dynamic>? group = root.valueOrNull;
    if (group == null ||
        group['id'] != rootId ||
        !PlaylistRepository._marked(
          group['synopsis'],
          PlaylistNames.rootMarker,
        )) {
      return const Err<void>(ForbiddenFailure());
    }
    final PlaylistIds? remembered = await idStore?.read();
    if (remembered?.watchLaterId == info.id) {
      return const Err<void>(ForbiddenFailure());
    }
    Map<String, dynamic>? child;
    for (final dynamic value
        in group['sub_groups'] as List<dynamic>? ?? <Object>[]) {
      final Map<String, dynamic> link = value as Map<String, dynamic>;
      final Map<String, dynamic> candidate =
          link['group'] as Map<String, dynamic>;
      if (candidate['id'] != info.id) continue;
      // Protect every captioned Watch later, including a duplicate from a
      // two-device first-save race, even when discovery chose another one.
      if (link['description'] == PlaylistNames.watchLaterCaption ||
          PlaylistRepository._marked(
            candidate['synopsis'],
            PlaylistNames.rootMarker,
          )) {
        return const Err<void>(ForbiddenFailure());
      }
      child = candidate;
    }
    // The app tag on the child is the only authorization. A playlist made
    // before the tag (or with the tag taken off in the web UI) stays: the
    // save path puts the tag back, and a delete of it is refused (D147 r2 P4).
    if (child == null ||
        !(child['tags'] as List<dynamic>? ?? <Object>[]).any(
          (dynamic tag) => (tag as Map)['id'] == tagId,
        )) {
      return const Err<void>(ForbiddenFailure());
    }
    // Destroying this single group also removes its tag and scene links in
    // Stash. Never detach first: a rejected delete leaves everything intact.
    // The shared tag, root, other groups, scenes and media files are not deleted.
    final Result<bool> deleted = await _run<bool>(
      documentNodeMutationEditDestroyGroup,
      'EditDestroyGroup',
      <String, dynamic>{
        'input': <String, dynamic>{'id': info.id},
      },
      (Map<String, dynamic> data) => data['groupDestroy'] == true,
      mutation: true,
    );
    // A lost response can mean the write happened. Drop only the repository
    // memo; the UI never claims success until it receives true.
    invalidate();
    if (deleted case Err<bool>(:final Failure failure)) {
      return Err<void>(failure);
    }
    return deleted.valueOrNull == true
        ? const Ok<void>(null)
        : const Err<void>(
            UnknownFailure('Playlist deletion was not confirmed'),
          );
  }
}
