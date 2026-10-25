part of 'entity_repositories.dart';

// Performer, studio, tag and group repositories, moved out of
// entity_repositories.dart unchanged (R27 size headroom).

class PerformerRepository
    extends EntityRepository<PerformerCard, PerformerDetail> {
  PerformerRepository(GraphQLClient client, MediaUrlResolver media, {super.log})
    : super(client, media, _ops);

  static final EntityOperations<PerformerCard, PerformerDetail>
  _ops = EntityOperations<PerformerCard, PerformerDetail>(
    filterVariable: 'performer_filter',
    names: EntityNamesOperation(
      operationName: 'FindPerformerNames',
      root: 'findPerformers',
      list: 'performers',
      filterVariable: 'performer_filter',
      filterType: 'PerformerFilterType',
      imageField: 'image_path',
      countField: 'scene_count',
    ),
    listDocument: documentNodeQueryFindPerformersCards,
    listOperationName: 'FindPerformersCards',
    countDocument: documentNodeQueryCountPerformers,
    countOperationName: 'CountPerformers',
    detailDocument: documentNodeQueryFindPerformerDetail,
    detailOperationName: 'FindPerformerDetail',
    readList: (Map<String, dynamic> d, MediaUrlResolver m) => <PerformerCard>[
      for (final Fragment$PerformerCard p in Query$FindPerformersCards.fromJson(
        d,
      ).findPerformers.performers)
        mapPerformerCard(p, m),
    ],
    readCount: (Map<String, dynamic> d) => ListTotals(
      count: Query$CountPerformers.fromJson(d).findPerformers.count,
    ),
    readDetail: (Map<String, dynamic> d, MediaUrlResolver m) {
      final Fragment$PerformerDetail? p = Query$FindPerformerDetail.fromJson(d)
          .findPerformer;
      return p == null ? null : mapPerformerDetail(p, m);
    },
  );

  /// Favorite-only write (E8): sends only `id` and `favorite`. Returns
  /// the value the server stored.
  Future<Result<bool>> setFavorite(String id, bool favorite) => writeField(
    documentNodeMutationPerformerUpdateFavorite,
    'PerformerUpdateFavorite',
    Variables$Mutation$PerformerUpdateFavorite(
      id: id,
      favorite: favorite,
    ).toJson(),
    (Map<String, dynamic> d) {
      final Mutation$PerformerUpdateFavorite$performerUpdate? e =
          Mutation$PerformerUpdateFavorite.fromJson(d).performerUpdate;
      if (e == null) {
        throw const FormatException('performerUpdate returned nothing');
      }
      return e.favorite;
    },
  );

  /// Rating-only write (E8): sends only `id` and `rating100`; null clears
  /// the rating. Returns the rating the server stored.
  Future<Result<int?>> setRating(String id, int? rating100) => writeField(
    documentNodeMutationPerformerUpdateRating,
    'PerformerUpdateRating',
    Variables$Mutation$PerformerUpdateRating.fromJson(<String, dynamic>{
      'id': id,
      'rating100': rating100,
    }).toJson(),
    (Map<String, dynamic> d) {
      final Mutation$PerformerUpdateRating$performerUpdate? e =
          Mutation$PerformerUpdateRating.fromJson(d).performerUpdate;
      if (e == null) {
        throw const FormatException('performerUpdate returned nothing');
      }
      return e.rating100;
    },
  );
}

class StudioRepository extends EntityRepository<StudioCard, StudioDetail> {
  StudioRepository(GraphQLClient client, MediaUrlResolver media, {super.log})
    : super(client, media, _ops);

  static final EntityOperations<StudioCard, StudioDetail> _ops =
      EntityOperations<StudioCard, StudioDetail>(
        filterVariable: 'studio_filter',
        names: EntityNamesOperation(
          operationName: 'FindStudioNames',
          root: 'findStudios',
          list: 'studios',
          filterVariable: 'studio_filter',
          filterType: 'StudioFilterType',
          imageField: 'image_path',
          countField: 'scene_count',
        ),
        listDocument: documentNodeQueryFindStudiosCards,
        listOperationName: 'FindStudiosCards',
        countDocument: documentNodeQueryCountStudios,
        countOperationName: 'CountStudios',
        detailDocument: documentNodeQueryFindStudioDetail,
        detailOperationName: 'FindStudioDetail',
        readList: (Map<String, dynamic> d, MediaUrlResolver m) => <StudioCard>[
          for (final Fragment$StudioCard s in Query$FindStudiosCards.fromJson(
            d,
          ).findStudios.studios)
            mapStudioCard(s, m),
        ],
        readCount: (Map<String, dynamic> d) =>
            ListTotals(count: Query$CountStudios.fromJson(d).findStudios.count),
        readDetail: (Map<String, dynamic> d, MediaUrlResolver m) {
          final Fragment$StudioDetail? s = Query$FindStudioDetail.fromJson(d)
              .findStudio;
          return s == null ? null : mapStudioDetail(s, m);
        },
      );

  /// Favorite-only write (E8): sends only `id` and `favorite`. Returns
  /// the value the server stored.
  Future<Result<bool>> setFavorite(String id, bool favorite) => writeField(
    documentNodeMutationStudioUpdateFavorite,
    'StudioUpdateFavorite',
    Variables$Mutation$StudioUpdateFavorite(
      id: id,
      favorite: favorite,
    ).toJson(),
    (Map<String, dynamic> d) {
      final Mutation$StudioUpdateFavorite$studioUpdate? e =
          Mutation$StudioUpdateFavorite.fromJson(d).studioUpdate;
      if (e == null) {
        throw const FormatException('studioUpdate returned nothing');
      }
      return e.favorite;
    },
  );

  /// Rating-only write (E8): sends only `id` and `rating100`; null clears
  /// the rating. Returns the rating the server stored.
  Future<Result<int?>> setRating(String id, int? rating100) => writeField(
    documentNodeMutationStudioUpdateRating,
    'StudioUpdateRating',
    Variables$Mutation$StudioUpdateRating.fromJson(<String, dynamic>{
      'id': id,
      'rating100': rating100,
    }).toJson(),
    (Map<String, dynamic> d) {
      final Mutation$StudioUpdateRating$studioUpdate? e =
          Mutation$StudioUpdateRating.fromJson(d).studioUpdate;
      if (e == null) {
        throw const FormatException('studioUpdate returned nothing');
      }
      return e.rating100;
    },
  );
}

class TagRepository extends EntityRepository<TagCard, TagDetail> {
  TagRepository(GraphQLClient client, MediaUrlResolver media, {super.log})
    : super(client, media, _ops);

  static final EntityOperations<TagCard, TagDetail> _ops =
      EntityOperations<TagCard, TagDetail>(
        filterVariable: 'tag_filter',
        names: EntityNamesOperation(
          operationName: 'FindTagNames',
          root: 'findTags',
          list: 'tags',
          filterVariable: 'tag_filter',
          filterType: 'TagFilterType',
          imageField: 'image_path',
          countField: 'scene_count',
        ),
        listDocument: documentNodeQueryFindTagsCards,
        listOperationName: 'FindTagsCards',
        countDocument: documentNodeQueryCountTags,
        countOperationName: 'CountTags',
        detailDocument: documentNodeQueryFindTagDetail,
        detailOperationName: 'FindTagDetail',
        readList: (Map<String, dynamic> d, MediaUrlResolver m) => <TagCard>[
          for (final Fragment$TagCard t in Query$FindTagsCards.fromJson(
            d,
          ).findTags.tags)
            mapTagCard(t, m),
        ],
        readCount: (Map<String, dynamic> d) =>
            ListTotals(count: Query$CountTags.fromJson(d).findTags.count),
        readDetail: (Map<String, dynamic> d, MediaUrlResolver m) {
          final Fragment$TagDetail? t = Query$FindTagDetail.fromJson(d).findTag;
          return t == null ? null : mapTagDetail(t, m);
        },
      );

  /// Favorite-only write (E8): sends only `id` and `favorite`. Returns
  /// the value the server stored.
  Future<Result<bool>> setFavorite(String id, bool favorite) => writeField(
    documentNodeMutationTagUpdateFavorite,
    'TagUpdateFavorite',
    Variables$Mutation$TagUpdateFavorite(id: id, favorite: favorite).toJson(),
    (Map<String, dynamic> d) {
      final Mutation$TagUpdateFavorite$tagUpdate? e =
          Mutation$TagUpdateFavorite.fromJson(d).tagUpdate;
      if (e == null) throw const FormatException('tagUpdate returned nothing');
      return e.favorite;
    },
  );
}

class GroupRepository extends EntityRepository<GroupCard, GroupDetail> {
  GroupRepository(GraphQLClient client, MediaUrlResolver media, {super.log})
    : super(client, media, _ops);

  /// Playlist groups are hidden from every list and count of this
  /// repository (D104 8): the filter gets "not the Playlist tag, not inside
  /// the Playlists root". Null (tests, no session): nothing is hidden.
  PlaylistRepository? playlists;

  @override
  Future<Result<EntityPage<GroupCard>>> list({
    int page = 1,
    int perPage = 25,
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
    List<String>? ids,
    RequestAbortToken? cancel,
    bool withCount = true,
  }) async => super.list(
    page: page,
    perPage: perPage,
    sort: sort,
    direction: direction,
    q: q,
    filter: ids == null && playlists != null
        ? await playlists!.withoutPlaylists(filter)
        : filter,
    ids: ids,
    cancel: cancel,
    withCount: withCount,
  );

  @override
  Future<Result<EntityNames>> namesPage({
    int page = 1,
    int perPage = 25,
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
    RequestAbortToken? cancel,
    bool withSceneCounts = false,
  }) async => super.namesPage(
    page: page,
    perPage: perPage,
    sort: sort,
    direction: direction,
    q: q,
    filter: playlists != null
        ? await playlists!.withoutPlaylists(filter)
        : filter,
    cancel: cancel,
    withSceneCounts: withSceneCounts,
  );

  @override
  Future<Result<ListTotals>> count({
    String? q,
    Map<String, dynamic>? filter,
    List<String>? ids,
    RequestAbortToken? cancel,
  }) async => super.count(
    q: q,
    filter: ids == null && playlists != null
        ? await playlists!.withoutPlaylists(filter)
        : filter,
    ids: ids,
    cancel: cancel,
  );

  static final EntityOperations<GroupCard, GroupDetail> _ops =
      EntityOperations<GroupCard, GroupDetail>(
        filterVariable: 'group_filter',
        names: EntityNamesOperation(
          operationName: 'FindGroupNames',
          root: 'findGroups',
          list: 'groups',
          filterVariable: 'group_filter',
          filterType: 'GroupFilterType',
          imageField: 'front_image_path',
          countField: 'scene_count',
        ),
        listDocument: documentNodeQueryFindGroupsCards,
        listOperationName: 'FindGroupsCards',
        countDocument: documentNodeQueryCountGroups,
        countOperationName: 'CountGroups',
        detailDocument: documentNodeQueryFindGroupDetail,
        detailOperationName: 'FindGroupDetail',
        readList: (Map<String, dynamic> d, MediaUrlResolver m) => <GroupCard>[
          for (final Fragment$GroupCard g in Query$FindGroupsCards.fromJson(
            d,
          ).findGroups.groups)
            mapGroupCard(g, m),
        ],
        readCount: (Map<String, dynamic> d) =>
            ListTotals(count: Query$CountGroups.fromJson(d).findGroups.count),
        readDetail: (Map<String, dynamic> d, MediaUrlResolver m) {
          final Fragment$GroupDetail? g = Query$FindGroupDetail.fromJson(d)
              .findGroup;
          return g == null ? null : mapGroupDetail(g, m);
        },
      );

  /// Rating-only write (E8): sends only `id` and `rating100`; null clears
  /// the rating. Returns the rating the server stored.
  Future<Result<int?>> setRating(String id, int? rating100) => writeField(
    documentNodeMutationGroupUpdateRating,
    'GroupUpdateRating',
    Variables$Mutation$GroupUpdateRating.fromJson(<String, dynamic>{
      'id': id,
      'rating100': rating100,
    }).toJson(),
    (Map<String, dynamic> d) {
      final Mutation$GroupUpdateRating$groupUpdate? e =
          Mutation$GroupUpdateRating.fromJson(d).groupUpdate;
      if (e == null) {
        throw const FormatException('groupUpdate returned nothing');
      }
      return e.rating100;
    },
  );
}
