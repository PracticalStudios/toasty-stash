/// Reads the videos of a list that is played ("Play all", D260): one page
/// of the list's own filter, sort and search words at a time, never the
/// whole list at once.
library;

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart'
    show EntityPage, SceneCard;
import '../../playlists/state/playlist_playback.dart';
import 'playlist_up_next.dart' show UpNextPageRead;

typedef SceneListReader = UpNextPageRead Function(SceneListQuery list);

/// The ids of [list] in its order now ([BulkRepository.sceneIdsInOrder]);
/// [total] is the count the list shows.
typedef SceneListIds =
    Future<Result<List<String>>> Function(SceneListQuery list, int total);

/// Spare room for videos added since the list was counted.
const int _idsMargin = 1000;

/// The snapshot read of the active server; null while no server is open.
final Provider<SceneListIds?> sceneListIdsProvider = Provider<SceneListIds?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  if (session == null) return null;
  return (SceneListQuery list, int total) => session.run(
    () => session.entities.bulk.sceneIdsInOrder(
      sort: list.sort,
      direction: list.direction,
      q: list.q,
      filter: list.filter,
      atMost: total + _idsMargin,
    ),
  );
});

/// The reader of the active server; null while no server is open.
final Provider<SceneListReader?> sceneListReaderProvider =
    Provider<SceneListReader?>((Ref ref) {
      final ServerSession? session = ref.watch(serverSessionProvider).value;
      if (session == null) return null;
      return (SceneListQuery list) {
        if (list.ids case final List<String> ids) {
          return idListReader(
            ids,
            (List<String> part) =>
                session.run(() => session.entities.scenes.cardsByIds(part)),
          );
        }
        return (int page, int perPage, int? shuffleSeed) => session.run(
          () => session.entities.scenes.list(
            page: page,
            perPage: perPage,
            sort: shuffleSeed == null ? list.sort : 'random_$shuffleSeed',
            direction: shuffleSeed == null ? list.direction : 'ASC',
            q: list.q,
            filter: list.filter,
          ),
        );
      };
    });

/// Pages of [ids] in their order (or [shuffleSeed]'s order of them), their
/// cards from [cards]. A video deleted meanwhile leaves the list.
UpNextPageRead idListReader(
  List<String> ids,
  Future<Result<List<SceneCard>>> Function(List<String> ids) cards,
) {
  final List<String> left = <String>[...ids];
  return (int page, int perPage, int? shuffleSeed) async {
    while (true) {
      final List<String> order = shuffleSeed == null
          ? left
          : (<String>[...left]..shuffle(Random(shuffleSeed)));
      final List<String> part = order
          .skip((page - 1) * perPage)
          .take(perPage)
          .toList();
      final Result<List<SceneCard>> r = part.isEmpty
          ? const Ok<List<SceneCard>>(<SceneCard>[])
          : await cards(part);
      if (r case Err<List<SceneCard>>(:final Failure failure)) {
        return Err<EntityPage<SceneCard>>(failure);
      }
      final Map<String, SceneCard> found = <String, SceneCard>{
        for (final SceneCard c in (r as Ok<List<SceneCard>>).value) c.id: c,
      };
      final Set<String> gone = <String>{
        for (final String id in part)
          if (!found.containsKey(id)) id,
      };
      if (gone.isEmpty) {
        return Ok<EntityPage<SceneCard>>(
          EntityPage<SceneCard>(
            items: <SceneCard>[for (final String id in part) found[id]!],
            page: page,
            perPage: perPage,
            count: left.length,
          ),
        );
      }
      left.removeWhere(gone.contains);
    }
  };
}
