import '../../schema/types/filters.graphql.dart';
import 'common.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$TagCard {
  Fragment$TagCard({
    required this.id,
    required this.name,
    this.sort_name,
    this.description,
    required this.favorite,
    this.image_path,
    required this.created_at,
    required this.updated_at,
    required this.scene_count,
    required this.scene_marker_count,
    required this.image_count,
    required this.gallery_count,
    required this.performer_count,
    required this.studio_count,
    required this.group_count,
    required this.parent_count,
    required this.child_count,
    required this.parents,
    this.$__typename = 'Tag',
  });

  factory Fragment$TagCard.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$sort_name = json['sort_name'];
    final l$description = json['description'];
    final l$favorite = json['favorite'];
    final l$image_path = json['image_path'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$scene_count = json['scene_count'];
    final l$scene_marker_count = json['scene_marker_count'];
    final l$image_count = json['image_count'];
    final l$gallery_count = json['gallery_count'];
    final l$performer_count = json['performer_count'];
    final l$studio_count = json['studio_count'];
    final l$group_count = json['group_count'];
    final l$parent_count = json['parent_count'];
    final l$child_count = json['child_count'];
    final l$parents = json['parents'];
    final l$$__typename = json['__typename'];
    return Fragment$TagCard(
      id: (l$id as String),
      name: (l$name as String),
      sort_name: (l$sort_name as String?),
      description: (l$description as String?),
      favorite: (l$favorite as bool),
      image_path: (l$image_path as String?),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      scene_count: (l$scene_count as int),
      scene_marker_count: (l$scene_marker_count as int),
      image_count: (l$image_count as int),
      gallery_count: (l$gallery_count as int),
      performer_count: (l$performer_count as int),
      studio_count: (l$studio_count as int),
      group_count: (l$group_count as int),
      parent_count: (l$parent_count as int),
      child_count: (l$child_count as int),
      parents: (l$parents as List<dynamic>)
          .map((e) => Fragment$TagRef.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? sort_name;

  final String? description;

  final bool favorite;

  final String? image_path;

  final DateTime created_at;

  final DateTime updated_at;

  final int scene_count;

  final int scene_marker_count;

  final int image_count;

  final int gallery_count;

  final int performer_count;

  final int studio_count;

  final int group_count;

  final int parent_count;

  final int child_count;

  final List<Fragment$TagRef> parents;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$sort_name = sort_name;
    _resultData['sort_name'] = l$sort_name;
    final l$description = description;
    _resultData['description'] = l$description;
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$scene_marker_count = scene_marker_count;
    _resultData['scene_marker_count'] = l$scene_marker_count;
    final l$image_count = image_count;
    _resultData['image_count'] = l$image_count;
    final l$gallery_count = gallery_count;
    _resultData['gallery_count'] = l$gallery_count;
    final l$performer_count = performer_count;
    _resultData['performer_count'] = l$performer_count;
    final l$studio_count = studio_count;
    _resultData['studio_count'] = l$studio_count;
    final l$group_count = group_count;
    _resultData['group_count'] = l$group_count;
    final l$parent_count = parent_count;
    _resultData['parent_count'] = l$parent_count;
    final l$child_count = child_count;
    _resultData['child_count'] = l$child_count;
    final l$parents = parents;
    _resultData['parents'] = l$parents.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$sort_name = sort_name;
    final l$description = description;
    final l$favorite = favorite;
    final l$image_path = image_path;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$scene_count = scene_count;
    final l$scene_marker_count = scene_marker_count;
    final l$image_count = image_count;
    final l$gallery_count = gallery_count;
    final l$performer_count = performer_count;
    final l$studio_count = studio_count;
    final l$group_count = group_count;
    final l$parent_count = parent_count;
    final l$child_count = child_count;
    final l$parents = parents;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$sort_name,
      l$description,
      l$favorite,
      l$image_path,
      l$created_at,
      l$updated_at,
      l$scene_count,
      l$scene_marker_count,
      l$image_count,
      l$gallery_count,
      l$performer_count,
      l$studio_count,
      l$group_count,
      l$parent_count,
      l$child_count,
      Object.hashAll(l$parents.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$TagCard || runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    final l$sort_name = sort_name;
    final lOther$sort_name = other.sort_name;
    if (l$sort_name != lOther$sort_name) {
      return false;
    }
    final l$description = description;
    final lOther$description = other.description;
    if (l$description != lOther$description) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
      return false;
    }
    final l$created_at = created_at;
    final lOther$created_at = other.created_at;
    if (l$created_at != lOther$created_at) {
      return false;
    }
    final l$updated_at = updated_at;
    final lOther$updated_at = other.updated_at;
    if (l$updated_at != lOther$updated_at) {
      return false;
    }
    final l$scene_count = scene_count;
    final lOther$scene_count = other.scene_count;
    if (l$scene_count != lOther$scene_count) {
      return false;
    }
    final l$scene_marker_count = scene_marker_count;
    final lOther$scene_marker_count = other.scene_marker_count;
    if (l$scene_marker_count != lOther$scene_marker_count) {
      return false;
    }
    final l$image_count = image_count;
    final lOther$image_count = other.image_count;
    if (l$image_count != lOther$image_count) {
      return false;
    }
    final l$gallery_count = gallery_count;
    final lOther$gallery_count = other.gallery_count;
    if (l$gallery_count != lOther$gallery_count) {
      return false;
    }
    final l$performer_count = performer_count;
    final lOther$performer_count = other.performer_count;
    if (l$performer_count != lOther$performer_count) {
      return false;
    }
    final l$studio_count = studio_count;
    final lOther$studio_count = other.studio_count;
    if (l$studio_count != lOther$studio_count) {
      return false;
    }
    final l$group_count = group_count;
    final lOther$group_count = other.group_count;
    if (l$group_count != lOther$group_count) {
      return false;
    }
    final l$parent_count = parent_count;
    final lOther$parent_count = other.parent_count;
    if (l$parent_count != lOther$parent_count) {
      return false;
    }
    final l$child_count = child_count;
    final lOther$child_count = other.child_count;
    if (l$child_count != lOther$child_count) {
      return false;
    }
    final l$parents = parents;
    final lOther$parents = other.parents;
    if (l$parents.length != lOther$parents.length) {
      return false;
    }
    for (int i = 0; i < l$parents.length; i++) {
      final l$parents$entry = l$parents[i];
      final lOther$parents$entry = lOther$parents[i];
      if (l$parents$entry != lOther$parents$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$TagCard on Fragment$TagCard {
  CopyWith$Fragment$TagCard<Fragment$TagCard> get copyWith =>
      CopyWith$Fragment$TagCard(this, (i) => i);
}

abstract class CopyWith$Fragment$TagCard<TRes> {
  factory CopyWith$Fragment$TagCard(
    Fragment$TagCard instance,
    TRes Function(Fragment$TagCard) then,
  ) = _CopyWithImpl$Fragment$TagCard;

  factory CopyWith$Fragment$TagCard.stub(TRes res) =
      _CopyWithStubImpl$Fragment$TagCard;

  TRes call({
    String? id,
    String? name,
    String? sort_name,
    String? description,
    bool? favorite,
    String? image_path,
    DateTime? created_at,
    DateTime? updated_at,
    int? scene_count,
    int? scene_marker_count,
    int? image_count,
    int? gallery_count,
    int? performer_count,
    int? studio_count,
    int? group_count,
    int? parent_count,
    int? child_count,
    List<Fragment$TagRef>? parents,
    String? $__typename,
  });
  TRes parents(
    Iterable<Fragment$TagRef> Function(
      Iterable<CopyWith$Fragment$TagRef<Fragment$TagRef>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$TagCard<TRes>
    implements CopyWith$Fragment$TagCard<TRes> {
  _CopyWithImpl$Fragment$TagCard(this._instance, this._then);

  final Fragment$TagCard _instance;

  final TRes Function(Fragment$TagCard) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? sort_name = _undefined,
    Object? description = _undefined,
    Object? favorite = _undefined,
    Object? image_path = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? scene_count = _undefined,
    Object? scene_marker_count = _undefined,
    Object? image_count = _undefined,
    Object? gallery_count = _undefined,
    Object? performer_count = _undefined,
    Object? studio_count = _undefined,
    Object? group_count = _undefined,
    Object? parent_count = _undefined,
    Object? child_count = _undefined,
    Object? parents = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$TagCard(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      sort_name: sort_name == _undefined
          ? _instance.sort_name
          : (sort_name as String?),
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      favorite: favorite == _undefined || favorite == null
          ? _instance.favorite
          : (favorite as bool),
      image_path: image_path == _undefined
          ? _instance.image_path
          : (image_path as String?),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      scene_count: scene_count == _undefined || scene_count == null
          ? _instance.scene_count
          : (scene_count as int),
      scene_marker_count:
          scene_marker_count == _undefined || scene_marker_count == null
          ? _instance.scene_marker_count
          : (scene_marker_count as int),
      image_count: image_count == _undefined || image_count == null
          ? _instance.image_count
          : (image_count as int),
      gallery_count: gallery_count == _undefined || gallery_count == null
          ? _instance.gallery_count
          : (gallery_count as int),
      performer_count: performer_count == _undefined || performer_count == null
          ? _instance.performer_count
          : (performer_count as int),
      studio_count: studio_count == _undefined || studio_count == null
          ? _instance.studio_count
          : (studio_count as int),
      group_count: group_count == _undefined || group_count == null
          ? _instance.group_count
          : (group_count as int),
      parent_count: parent_count == _undefined || parent_count == null
          ? _instance.parent_count
          : (parent_count as int),
      child_count: child_count == _undefined || child_count == null
          ? _instance.child_count
          : (child_count as int),
      parents: parents == _undefined || parents == null
          ? _instance.parents
          : (parents as List<Fragment$TagRef>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes parents(
    Iterable<Fragment$TagRef> Function(
      Iterable<CopyWith$Fragment$TagRef<Fragment$TagRef>>,
    )
    _fn,
  ) => call(
    parents: _fn(
      _instance.parents.map((e) => CopyWith$Fragment$TagRef(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$TagCard<TRes>
    implements CopyWith$Fragment$TagCard<TRes> {
  _CopyWithStubImpl$Fragment$TagCard(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? sort_name,
    String? description,
    bool? favorite,
    String? image_path,
    DateTime? created_at,
    DateTime? updated_at,
    int? scene_count,
    int? scene_marker_count,
    int? image_count,
    int? gallery_count,
    int? performer_count,
    int? studio_count,
    int? group_count,
    int? parent_count,
    int? child_count,
    List<Fragment$TagRef>? parents,
    String? $__typename,
  }) => _res;

  parents(_fn) => _res;
}

const fragmentDefinitionTagCard = FragmentDefinitionNode(
  name: NameNode(value: 'TagCard'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Tag'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FieldNode(
        name: NameNode(value: 'id'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'name'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'sort_name'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'description'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'favorite'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'image_path'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'created_at'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'updated_at'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'scene_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'scene_marker_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'image_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'gallery_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'performer_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'studio_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'group_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'parent_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'child_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'parents'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'TagRef'),
              directives: [],
            ),
            FieldNode(
              name: NameNode(value: '__typename'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
          ],
        ),
      ),
      FieldNode(
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentTagCard = DocumentNode(
  definitions: [fragmentDefinitionTagCard, fragmentDefinitionTagRef],
);

extension ClientExtension$Fragment$TagCard on graphql.GraphQLClient {
  void writeFragment$TagCard({
    required Fragment$TagCard data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'TagCard',
        document: documentNodeFragmentTagCard,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$TagCard? readFragment$TagCard({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'TagCard',
          document: documentNodeFragmentTagCard,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$TagCard.fromJson(result);
  }
}

class Fragment$TagDetail implements Fragment$TagCard {
  Fragment$TagDetail({
    required this.id,
    required this.name,
    this.sort_name,
    this.description,
    required this.favorite,
    this.image_path,
    required this.created_at,
    required this.updated_at,
    required this.scene_count,
    required this.scene_marker_count,
    required this.image_count,
    required this.gallery_count,
    required this.performer_count,
    required this.studio_count,
    required this.group_count,
    required this.parent_count,
    required this.child_count,
    required this.parents,
    this.$__typename = 'Tag',
    required this.aliases,
    required this.ignore_auto_tag,
    required this.scene_count_all,
    required this.scene_marker_count_all,
    required this.image_count_all,
    required this.gallery_count_all,
    required this.performer_count_all,
    required this.studio_count_all,
    required this.group_count_all,
    required this.children,
    required this.stash_ids,
    required this.custom_fields,
  });

  factory Fragment$TagDetail.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$sort_name = json['sort_name'];
    final l$description = json['description'];
    final l$favorite = json['favorite'];
    final l$image_path = json['image_path'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$scene_count = json['scene_count'];
    final l$scene_marker_count = json['scene_marker_count'];
    final l$image_count = json['image_count'];
    final l$gallery_count = json['gallery_count'];
    final l$performer_count = json['performer_count'];
    final l$studio_count = json['studio_count'];
    final l$group_count = json['group_count'];
    final l$parent_count = json['parent_count'];
    final l$child_count = json['child_count'];
    final l$parents = json['parents'];
    final l$$__typename = json['__typename'];
    final l$aliases = json['aliases'];
    final l$ignore_auto_tag = json['ignore_auto_tag'];
    final l$scene_count_all = json['scene_count_all'];
    final l$scene_marker_count_all = json['scene_marker_count_all'];
    final l$image_count_all = json['image_count_all'];
    final l$gallery_count_all = json['gallery_count_all'];
    final l$performer_count_all = json['performer_count_all'];
    final l$studio_count_all = json['studio_count_all'];
    final l$group_count_all = json['group_count_all'];
    final l$children = json['children'];
    final l$stash_ids = json['stash_ids'];
    final l$custom_fields = json['custom_fields'];
    return Fragment$TagDetail(
      id: (l$id as String),
      name: (l$name as String),
      sort_name: (l$sort_name as String?),
      description: (l$description as String?),
      favorite: (l$favorite as bool),
      image_path: (l$image_path as String?),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      scene_count: (l$scene_count as int),
      scene_marker_count: (l$scene_marker_count as int),
      image_count: (l$image_count as int),
      gallery_count: (l$gallery_count as int),
      performer_count: (l$performer_count as int),
      studio_count: (l$studio_count as int),
      group_count: (l$group_count as int),
      parent_count: (l$parent_count as int),
      child_count: (l$child_count as int),
      parents: (l$parents as List<dynamic>)
          .map((e) => Fragment$TagRef.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
      aliases: (l$aliases as List<dynamic>).map((e) => (e as String)).toList(),
      ignore_auto_tag: (l$ignore_auto_tag as bool),
      scene_count_all: (l$scene_count_all as int),
      scene_marker_count_all: (l$scene_marker_count_all as int),
      image_count_all: (l$image_count_all as int),
      gallery_count_all: (l$gallery_count_all as int),
      performer_count_all: (l$performer_count_all as int),
      studio_count_all: (l$studio_count_all as int),
      group_count_all: (l$group_count_all as int),
      children: (l$children as List<dynamic>)
          .map((e) => Fragment$TagRef.fromJson((e as Map<String, dynamic>)))
          .toList(),
      stash_ids: (l$stash_ids as List<dynamic>)
          .map(
            (e) => Fragment$StashIdFields.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      custom_fields: mapFromJson(l$custom_fields),
    );
  }

  final String id;

  final String name;

  final String? sort_name;

  final String? description;

  final bool favorite;

  final String? image_path;

  final DateTime created_at;

  final DateTime updated_at;

  final int scene_count;

  final int scene_marker_count;

  final int image_count;

  final int gallery_count;

  final int performer_count;

  final int studio_count;

  final int group_count;

  final int parent_count;

  final int child_count;

  final List<Fragment$TagRef> parents;

  final String $__typename;

  final List<String> aliases;

  final bool ignore_auto_tag;

  final int scene_count_all;

  final int scene_marker_count_all;

  final int image_count_all;

  final int gallery_count_all;

  final int performer_count_all;

  final int studio_count_all;

  final int group_count_all;

  final List<Fragment$TagRef> children;

  final List<Fragment$StashIdFields> stash_ids;

  final Map<String, dynamic> custom_fields;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$sort_name = sort_name;
    _resultData['sort_name'] = l$sort_name;
    final l$description = description;
    _resultData['description'] = l$description;
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$scene_marker_count = scene_marker_count;
    _resultData['scene_marker_count'] = l$scene_marker_count;
    final l$image_count = image_count;
    _resultData['image_count'] = l$image_count;
    final l$gallery_count = gallery_count;
    _resultData['gallery_count'] = l$gallery_count;
    final l$performer_count = performer_count;
    _resultData['performer_count'] = l$performer_count;
    final l$studio_count = studio_count;
    _resultData['studio_count'] = l$studio_count;
    final l$group_count = group_count;
    _resultData['group_count'] = l$group_count;
    final l$parent_count = parent_count;
    _resultData['parent_count'] = l$parent_count;
    final l$child_count = child_count;
    _resultData['child_count'] = l$child_count;
    final l$parents = parents;
    _resultData['parents'] = l$parents.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$aliases = aliases;
    _resultData['aliases'] = l$aliases.map((e) => e).toList();
    final l$ignore_auto_tag = ignore_auto_tag;
    _resultData['ignore_auto_tag'] = l$ignore_auto_tag;
    final l$scene_count_all = scene_count_all;
    _resultData['scene_count_all'] = l$scene_count_all;
    final l$scene_marker_count_all = scene_marker_count_all;
    _resultData['scene_marker_count_all'] = l$scene_marker_count_all;
    final l$image_count_all = image_count_all;
    _resultData['image_count_all'] = l$image_count_all;
    final l$gallery_count_all = gallery_count_all;
    _resultData['gallery_count_all'] = l$gallery_count_all;
    final l$performer_count_all = performer_count_all;
    _resultData['performer_count_all'] = l$performer_count_all;
    final l$studio_count_all = studio_count_all;
    _resultData['studio_count_all'] = l$studio_count_all;
    final l$group_count_all = group_count_all;
    _resultData['group_count_all'] = l$group_count_all;
    final l$children = children;
    _resultData['children'] = l$children.map((e) => e.toJson()).toList();
    final l$stash_ids = stash_ids;
    _resultData['stash_ids'] = l$stash_ids.map((e) => e.toJson()).toList();
    final l$custom_fields = custom_fields;
    _resultData['custom_fields'] = mapToJson(l$custom_fields);
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$sort_name = sort_name;
    final l$description = description;
    final l$favorite = favorite;
    final l$image_path = image_path;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$scene_count = scene_count;
    final l$scene_marker_count = scene_marker_count;
    final l$image_count = image_count;
    final l$gallery_count = gallery_count;
    final l$performer_count = performer_count;
    final l$studio_count = studio_count;
    final l$group_count = group_count;
    final l$parent_count = parent_count;
    final l$child_count = child_count;
    final l$parents = parents;
    final l$$__typename = $__typename;
    final l$aliases = aliases;
    final l$ignore_auto_tag = ignore_auto_tag;
    final l$scene_count_all = scene_count_all;
    final l$scene_marker_count_all = scene_marker_count_all;
    final l$image_count_all = image_count_all;
    final l$gallery_count_all = gallery_count_all;
    final l$performer_count_all = performer_count_all;
    final l$studio_count_all = studio_count_all;
    final l$group_count_all = group_count_all;
    final l$children = children;
    final l$stash_ids = stash_ids;
    final l$custom_fields = custom_fields;
    return Object.hashAll([
      l$id,
      l$name,
      l$sort_name,
      l$description,
      l$favorite,
      l$image_path,
      l$created_at,
      l$updated_at,
      l$scene_count,
      l$scene_marker_count,
      l$image_count,
      l$gallery_count,
      l$performer_count,
      l$studio_count,
      l$group_count,
      l$parent_count,
      l$child_count,
      Object.hashAll(l$parents.map((v) => v)),
      l$$__typename,
      Object.hashAll(l$aliases.map((v) => v)),
      l$ignore_auto_tag,
      l$scene_count_all,
      l$scene_marker_count_all,
      l$image_count_all,
      l$gallery_count_all,
      l$performer_count_all,
      l$studio_count_all,
      l$group_count_all,
      Object.hashAll(l$children.map((v) => v)),
      Object.hashAll(l$stash_ids.map((v) => v)),
      l$custom_fields,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$TagDetail || runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    final l$sort_name = sort_name;
    final lOther$sort_name = other.sort_name;
    if (l$sort_name != lOther$sort_name) {
      return false;
    }
    final l$description = description;
    final lOther$description = other.description;
    if (l$description != lOther$description) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
      return false;
    }
    final l$created_at = created_at;
    final lOther$created_at = other.created_at;
    if (l$created_at != lOther$created_at) {
      return false;
    }
    final l$updated_at = updated_at;
    final lOther$updated_at = other.updated_at;
    if (l$updated_at != lOther$updated_at) {
      return false;
    }
    final l$scene_count = scene_count;
    final lOther$scene_count = other.scene_count;
    if (l$scene_count != lOther$scene_count) {
      return false;
    }
    final l$scene_marker_count = scene_marker_count;
    final lOther$scene_marker_count = other.scene_marker_count;
    if (l$scene_marker_count != lOther$scene_marker_count) {
      return false;
    }
    final l$image_count = image_count;
    final lOther$image_count = other.image_count;
    if (l$image_count != lOther$image_count) {
      return false;
    }
    final l$gallery_count = gallery_count;
    final lOther$gallery_count = other.gallery_count;
    if (l$gallery_count != lOther$gallery_count) {
      return false;
    }
    final l$performer_count = performer_count;
    final lOther$performer_count = other.performer_count;
    if (l$performer_count != lOther$performer_count) {
      return false;
    }
    final l$studio_count = studio_count;
    final lOther$studio_count = other.studio_count;
    if (l$studio_count != lOther$studio_count) {
      return false;
    }
    final l$group_count = group_count;
    final lOther$group_count = other.group_count;
    if (l$group_count != lOther$group_count) {
      return false;
    }
    final l$parent_count = parent_count;
    final lOther$parent_count = other.parent_count;
    if (l$parent_count != lOther$parent_count) {
      return false;
    }
    final l$child_count = child_count;
    final lOther$child_count = other.child_count;
    if (l$child_count != lOther$child_count) {
      return false;
    }
    final l$parents = parents;
    final lOther$parents = other.parents;
    if (l$parents.length != lOther$parents.length) {
      return false;
    }
    for (int i = 0; i < l$parents.length; i++) {
      final l$parents$entry = l$parents[i];
      final lOther$parents$entry = lOther$parents[i];
      if (l$parents$entry != lOther$parents$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$aliases = aliases;
    final lOther$aliases = other.aliases;
    if (l$aliases.length != lOther$aliases.length) {
      return false;
    }
    for (int i = 0; i < l$aliases.length; i++) {
      final l$aliases$entry = l$aliases[i];
      final lOther$aliases$entry = lOther$aliases[i];
      if (l$aliases$entry != lOther$aliases$entry) {
        return false;
      }
    }
    final l$ignore_auto_tag = ignore_auto_tag;
    final lOther$ignore_auto_tag = other.ignore_auto_tag;
    if (l$ignore_auto_tag != lOther$ignore_auto_tag) {
      return false;
    }
    final l$scene_count_all = scene_count_all;
    final lOther$scene_count_all = other.scene_count_all;
    if (l$scene_count_all != lOther$scene_count_all) {
      return false;
    }
    final l$scene_marker_count_all = scene_marker_count_all;
    final lOther$scene_marker_count_all = other.scene_marker_count_all;
    if (l$scene_marker_count_all != lOther$scene_marker_count_all) {
      return false;
    }
    final l$image_count_all = image_count_all;
    final lOther$image_count_all = other.image_count_all;
    if (l$image_count_all != lOther$image_count_all) {
      return false;
    }
    final l$gallery_count_all = gallery_count_all;
    final lOther$gallery_count_all = other.gallery_count_all;
    if (l$gallery_count_all != lOther$gallery_count_all) {
      return false;
    }
    final l$performer_count_all = performer_count_all;
    final lOther$performer_count_all = other.performer_count_all;
    if (l$performer_count_all != lOther$performer_count_all) {
      return false;
    }
    final l$studio_count_all = studio_count_all;
    final lOther$studio_count_all = other.studio_count_all;
    if (l$studio_count_all != lOther$studio_count_all) {
      return false;
    }
    final l$group_count_all = group_count_all;
    final lOther$group_count_all = other.group_count_all;
    if (l$group_count_all != lOther$group_count_all) {
      return false;
    }
    final l$children = children;
    final lOther$children = other.children;
    if (l$children.length != lOther$children.length) {
      return false;
    }
    for (int i = 0; i < l$children.length; i++) {
      final l$children$entry = l$children[i];
      final lOther$children$entry = lOther$children[i];
      if (l$children$entry != lOther$children$entry) {
        return false;
      }
    }
    final l$stash_ids = stash_ids;
    final lOther$stash_ids = other.stash_ids;
    if (l$stash_ids.length != lOther$stash_ids.length) {
      return false;
    }
    for (int i = 0; i < l$stash_ids.length; i++) {
      final l$stash_ids$entry = l$stash_ids[i];
      final lOther$stash_ids$entry = lOther$stash_ids[i];
      if (l$stash_ids$entry != lOther$stash_ids$entry) {
        return false;
      }
    }
    final l$custom_fields = custom_fields;
    final lOther$custom_fields = other.custom_fields;
    if (l$custom_fields != lOther$custom_fields) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$TagDetail on Fragment$TagDetail {
  CopyWith$Fragment$TagDetail<Fragment$TagDetail> get copyWith =>
      CopyWith$Fragment$TagDetail(this, (i) => i);
}

abstract class CopyWith$Fragment$TagDetail<TRes> {
  factory CopyWith$Fragment$TagDetail(
    Fragment$TagDetail instance,
    TRes Function(Fragment$TagDetail) then,
  ) = _CopyWithImpl$Fragment$TagDetail;

  factory CopyWith$Fragment$TagDetail.stub(TRes res) =
      _CopyWithStubImpl$Fragment$TagDetail;

  TRes call({
    String? id,
    String? name,
    String? sort_name,
    String? description,
    bool? favorite,
    String? image_path,
    DateTime? created_at,
    DateTime? updated_at,
    int? scene_count,
    int? scene_marker_count,
    int? image_count,
    int? gallery_count,
    int? performer_count,
    int? studio_count,
    int? group_count,
    int? parent_count,
    int? child_count,
    List<Fragment$TagRef>? parents,
    String? $__typename,
    List<String>? aliases,
    bool? ignore_auto_tag,
    int? scene_count_all,
    int? scene_marker_count_all,
    int? image_count_all,
    int? gallery_count_all,
    int? performer_count_all,
    int? studio_count_all,
    int? group_count_all,
    List<Fragment$TagRef>? children,
    List<Fragment$StashIdFields>? stash_ids,
    Map<String, dynamic>? custom_fields,
  });
  TRes parents(
    Iterable<Fragment$TagRef> Function(
      Iterable<CopyWith$Fragment$TagRef<Fragment$TagRef>>,
    )
    _fn,
  );
  TRes children(
    Iterable<Fragment$TagRef> Function(
      Iterable<CopyWith$Fragment$TagRef<Fragment$TagRef>>,
    )
    _fn,
  );
  TRes stash_ids(
    Iterable<Fragment$StashIdFields> Function(
      Iterable<CopyWith$Fragment$StashIdFields<Fragment$StashIdFields>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$TagDetail<TRes>
    implements CopyWith$Fragment$TagDetail<TRes> {
  _CopyWithImpl$Fragment$TagDetail(this._instance, this._then);

  final Fragment$TagDetail _instance;

  final TRes Function(Fragment$TagDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? sort_name = _undefined,
    Object? description = _undefined,
    Object? favorite = _undefined,
    Object? image_path = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? scene_count = _undefined,
    Object? scene_marker_count = _undefined,
    Object? image_count = _undefined,
    Object? gallery_count = _undefined,
    Object? performer_count = _undefined,
    Object? studio_count = _undefined,
    Object? group_count = _undefined,
    Object? parent_count = _undefined,
    Object? child_count = _undefined,
    Object? parents = _undefined,
    Object? $__typename = _undefined,
    Object? aliases = _undefined,
    Object? ignore_auto_tag = _undefined,
    Object? scene_count_all = _undefined,
    Object? scene_marker_count_all = _undefined,
    Object? image_count_all = _undefined,
    Object? gallery_count_all = _undefined,
    Object? performer_count_all = _undefined,
    Object? studio_count_all = _undefined,
    Object? group_count_all = _undefined,
    Object? children = _undefined,
    Object? stash_ids = _undefined,
    Object? custom_fields = _undefined,
  }) => _then(
    Fragment$TagDetail(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      sort_name: sort_name == _undefined
          ? _instance.sort_name
          : (sort_name as String?),
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      favorite: favorite == _undefined || favorite == null
          ? _instance.favorite
          : (favorite as bool),
      image_path: image_path == _undefined
          ? _instance.image_path
          : (image_path as String?),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      scene_count: scene_count == _undefined || scene_count == null
          ? _instance.scene_count
          : (scene_count as int),
      scene_marker_count:
          scene_marker_count == _undefined || scene_marker_count == null
          ? _instance.scene_marker_count
          : (scene_marker_count as int),
      image_count: image_count == _undefined || image_count == null
          ? _instance.image_count
          : (image_count as int),
      gallery_count: gallery_count == _undefined || gallery_count == null
          ? _instance.gallery_count
          : (gallery_count as int),
      performer_count: performer_count == _undefined || performer_count == null
          ? _instance.performer_count
          : (performer_count as int),
      studio_count: studio_count == _undefined || studio_count == null
          ? _instance.studio_count
          : (studio_count as int),
      group_count: group_count == _undefined || group_count == null
          ? _instance.group_count
          : (group_count as int),
      parent_count: parent_count == _undefined || parent_count == null
          ? _instance.parent_count
          : (parent_count as int),
      child_count: child_count == _undefined || child_count == null
          ? _instance.child_count
          : (child_count as int),
      parents: parents == _undefined || parents == null
          ? _instance.parents
          : (parents as List<Fragment$TagRef>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      aliases: aliases == _undefined || aliases == null
          ? _instance.aliases
          : (aliases as List<String>),
      ignore_auto_tag: ignore_auto_tag == _undefined || ignore_auto_tag == null
          ? _instance.ignore_auto_tag
          : (ignore_auto_tag as bool),
      scene_count_all: scene_count_all == _undefined || scene_count_all == null
          ? _instance.scene_count_all
          : (scene_count_all as int),
      scene_marker_count_all:
          scene_marker_count_all == _undefined || scene_marker_count_all == null
          ? _instance.scene_marker_count_all
          : (scene_marker_count_all as int),
      image_count_all: image_count_all == _undefined || image_count_all == null
          ? _instance.image_count_all
          : (image_count_all as int),
      gallery_count_all:
          gallery_count_all == _undefined || gallery_count_all == null
          ? _instance.gallery_count_all
          : (gallery_count_all as int),
      performer_count_all:
          performer_count_all == _undefined || performer_count_all == null
          ? _instance.performer_count_all
          : (performer_count_all as int),
      studio_count_all:
          studio_count_all == _undefined || studio_count_all == null
          ? _instance.studio_count_all
          : (studio_count_all as int),
      group_count_all: group_count_all == _undefined || group_count_all == null
          ? _instance.group_count_all
          : (group_count_all as int),
      children: children == _undefined || children == null
          ? _instance.children
          : (children as List<Fragment$TagRef>),
      stash_ids: stash_ids == _undefined || stash_ids == null
          ? _instance.stash_ids
          : (stash_ids as List<Fragment$StashIdFields>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
    ),
  );

  TRes parents(
    Iterable<Fragment$TagRef> Function(
      Iterable<CopyWith$Fragment$TagRef<Fragment$TagRef>>,
    )
    _fn,
  ) => call(
    parents: _fn(
      _instance.parents.map((e) => CopyWith$Fragment$TagRef(e, (i) => i)),
    ).toList(),
  );

  TRes children(
    Iterable<Fragment$TagRef> Function(
      Iterable<CopyWith$Fragment$TagRef<Fragment$TagRef>>,
    )
    _fn,
  ) => call(
    children: _fn(
      _instance.children.map((e) => CopyWith$Fragment$TagRef(e, (i) => i)),
    ).toList(),
  );

  TRes stash_ids(
    Iterable<Fragment$StashIdFields> Function(
      Iterable<CopyWith$Fragment$StashIdFields<Fragment$StashIdFields>>,
    )
    _fn,
  ) => call(
    stash_ids: _fn(
      _instance.stash_ids.map(
        (e) => CopyWith$Fragment$StashIdFields(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$TagDetail<TRes>
    implements CopyWith$Fragment$TagDetail<TRes> {
  _CopyWithStubImpl$Fragment$TagDetail(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? sort_name,
    String? description,
    bool? favorite,
    String? image_path,
    DateTime? created_at,
    DateTime? updated_at,
    int? scene_count,
    int? scene_marker_count,
    int? image_count,
    int? gallery_count,
    int? performer_count,
    int? studio_count,
    int? group_count,
    int? parent_count,
    int? child_count,
    List<Fragment$TagRef>? parents,
    String? $__typename,
    List<String>? aliases,
    bool? ignore_auto_tag,
    int? scene_count_all,
    int? scene_marker_count_all,
    int? image_count_all,
    int? gallery_count_all,
    int? performer_count_all,
    int? studio_count_all,
    int? group_count_all,
    List<Fragment$TagRef>? children,
    List<Fragment$StashIdFields>? stash_ids,
    Map<String, dynamic>? custom_fields,
  }) => _res;

  parents(_fn) => _res;

  children(_fn) => _res;

  stash_ids(_fn) => _res;
}

const fragmentDefinitionTagDetail = FragmentDefinitionNode(
  name: NameNode(value: 'TagDetail'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Tag'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FragmentSpreadNode(
        name: NameNode(value: 'TagCard'),
        directives: [],
      ),
      FieldNode(
        name: NameNode(value: 'aliases'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'ignore_auto_tag'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'scene_count'),
        alias: NameNode(value: 'scene_count_all'),
        arguments: [
          ArgumentNode(
            name: NameNode(value: 'depth'),
            value: IntValueNode(value: '-1'),
          ),
        ],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'scene_marker_count'),
        alias: NameNode(value: 'scene_marker_count_all'),
        arguments: [
          ArgumentNode(
            name: NameNode(value: 'depth'),
            value: IntValueNode(value: '-1'),
          ),
        ],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'image_count'),
        alias: NameNode(value: 'image_count_all'),
        arguments: [
          ArgumentNode(
            name: NameNode(value: 'depth'),
            value: IntValueNode(value: '-1'),
          ),
        ],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'gallery_count'),
        alias: NameNode(value: 'gallery_count_all'),
        arguments: [
          ArgumentNode(
            name: NameNode(value: 'depth'),
            value: IntValueNode(value: '-1'),
          ),
        ],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'performer_count'),
        alias: NameNode(value: 'performer_count_all'),
        arguments: [
          ArgumentNode(
            name: NameNode(value: 'depth'),
            value: IntValueNode(value: '-1'),
          ),
        ],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'studio_count'),
        alias: NameNode(value: 'studio_count_all'),
        arguments: [
          ArgumentNode(
            name: NameNode(value: 'depth'),
            value: IntValueNode(value: '-1'),
          ),
        ],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'group_count'),
        alias: NameNode(value: 'group_count_all'),
        arguments: [
          ArgumentNode(
            name: NameNode(value: 'depth'),
            value: IntValueNode(value: '-1'),
          ),
        ],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'parents'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'TagRef'),
              directives: [],
            ),
            FieldNode(
              name: NameNode(value: '__typename'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
          ],
        ),
      ),
      FieldNode(
        name: NameNode(value: 'children'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'TagRef'),
              directives: [],
            ),
            FieldNode(
              name: NameNode(value: '__typename'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
          ],
        ),
      ),
      FieldNode(
        name: NameNode(value: 'stash_ids'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'StashIdFields'),
              directives: [],
            ),
            FieldNode(
              name: NameNode(value: '__typename'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
          ],
        ),
      ),
      FieldNode(
        name: NameNode(value: 'custom_fields'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentTagDetail = DocumentNode(
  definitions: [
    fragmentDefinitionTagDetail,
    fragmentDefinitionTagCard,
    fragmentDefinitionTagRef,
    fragmentDefinitionStashIdFields,
  ],
);

extension ClientExtension$Fragment$TagDetail on graphql.GraphQLClient {
  void writeFragment$TagDetail({
    required Fragment$TagDetail data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'TagDetail',
        document: documentNodeFragmentTagDetail,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$TagDetail? readFragment$TagDetail({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'TagDetail',
          document: documentNodeFragmentTagDetail,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$TagDetail.fromJson(result);
  }
}

class Variables$Query$FindTagsCards {
  factory Variables$Query$FindTagsCards({
    Input$FindFilterType? filter,
    Input$TagFilterType? tag_filter,
    List<String>? ids,
  }) => Variables$Query$FindTagsCards._({
    if (filter != null) r'filter': filter,
    if (tag_filter != null) r'tag_filter': tag_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$FindTagsCards._(this._$data);

  factory Variables$Query$FindTagsCards.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('tag_filter')) {
      final l$tag_filter = data['tag_filter'];
      result$data['tag_filter'] = l$tag_filter == null
          ? null
          : Input$TagFilterType.fromJson(
              (l$tag_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$FindTagsCards._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$TagFilterType? get tag_filter =>
      (_$data['tag_filter'] as Input$TagFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('tag_filter')) {
      final l$tag_filter = tag_filter;
      result$data['tag_filter'] = l$tag_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindTagsCards<Variables$Query$FindTagsCards>
  get copyWith => CopyWith$Variables$Query$FindTagsCards(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindTagsCards ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$filter = filter;
    final lOther$filter = other.filter;
    if (_$data.containsKey('filter') != other._$data.containsKey('filter')) {
      return false;
    }
    if (l$filter != lOther$filter) {
      return false;
    }
    final l$tag_filter = tag_filter;
    final lOther$tag_filter = other.tag_filter;
    if (_$data.containsKey('tag_filter') !=
        other._$data.containsKey('tag_filter')) {
      return false;
    }
    if (l$tag_filter != lOther$tag_filter) {
      return false;
    }
    final l$ids = ids;
    final lOther$ids = other.ids;
    if (_$data.containsKey('ids') != other._$data.containsKey('ids')) {
      return false;
    }
    if (l$ids != null && lOther$ids != null) {
      if (l$ids.length != lOther$ids.length) {
        return false;
      }
      for (int i = 0; i < l$ids.length; i++) {
        final l$ids$entry = l$ids[i];
        final lOther$ids$entry = lOther$ids[i];
        if (l$ids$entry != lOther$ids$entry) {
          return false;
        }
      }
    } else if (l$ids != lOther$ids) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$tag_filter = tag_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('tag_filter') ? l$tag_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindTagsCards<TRes> {
  factory CopyWith$Variables$Query$FindTagsCards(
    Variables$Query$FindTagsCards instance,
    TRes Function(Variables$Query$FindTagsCards) then,
  ) = _CopyWithImpl$Variables$Query$FindTagsCards;

  factory CopyWith$Variables$Query$FindTagsCards.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindTagsCards;

  TRes call({
    Input$FindFilterType? filter,
    Input$TagFilterType? tag_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$FindTagsCards<TRes>
    implements CopyWith$Variables$Query$FindTagsCards<TRes> {
  _CopyWithImpl$Variables$Query$FindTagsCards(this._instance, this._then);

  final Variables$Query$FindTagsCards _instance;

  final TRes Function(Variables$Query$FindTagsCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? tag_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$FindTagsCards._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (tag_filter != _undefined)
        'tag_filter': (tag_filter as Input$TagFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindTagsCards<TRes>
    implements CopyWith$Variables$Query$FindTagsCards<TRes> {
  _CopyWithStubImpl$Variables$Query$FindTagsCards(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$TagFilterType? tag_filter,
    List<String>? ids,
  }) => _res;
}

class Query$FindTagsCards {
  Query$FindTagsCards({required this.findTags, this.$__typename = 'Query'});

  factory Query$FindTagsCards.fromJson(Map<String, dynamic> json) {
    final l$findTags = json['findTags'];
    final l$$__typename = json['__typename'];
    return Query$FindTagsCards(
      findTags: Query$FindTagsCards$findTags.fromJson(
        (l$findTags as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindTagsCards$findTags findTags;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findTags = findTags;
    _resultData['findTags'] = l$findTags.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findTags = findTags;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findTags, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindTagsCards || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findTags = findTags;
    final lOther$findTags = other.findTags;
    if (l$findTags != lOther$findTags) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindTagsCards on Query$FindTagsCards {
  CopyWith$Query$FindTagsCards<Query$FindTagsCards> get copyWith =>
      CopyWith$Query$FindTagsCards(this, (i) => i);
}

abstract class CopyWith$Query$FindTagsCards<TRes> {
  factory CopyWith$Query$FindTagsCards(
    Query$FindTagsCards instance,
    TRes Function(Query$FindTagsCards) then,
  ) = _CopyWithImpl$Query$FindTagsCards;

  factory CopyWith$Query$FindTagsCards.stub(TRes res) =
      _CopyWithStubImpl$Query$FindTagsCards;

  TRes call({Query$FindTagsCards$findTags? findTags, String? $__typename});
  CopyWith$Query$FindTagsCards$findTags<TRes> get findTags;
}

class _CopyWithImpl$Query$FindTagsCards<TRes>
    implements CopyWith$Query$FindTagsCards<TRes> {
  _CopyWithImpl$Query$FindTagsCards(this._instance, this._then);

  final Query$FindTagsCards _instance;

  final TRes Function(Query$FindTagsCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findTags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindTagsCards(
      findTags: findTags == _undefined || findTags == null
          ? _instance.findTags
          : (findTags as Query$FindTagsCards$findTags),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindTagsCards$findTags<TRes> get findTags {
    final local$findTags = _instance.findTags;
    return CopyWith$Query$FindTagsCards$findTags(
      local$findTags,
      (e) => call(findTags: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindTagsCards<TRes>
    implements CopyWith$Query$FindTagsCards<TRes> {
  _CopyWithStubImpl$Query$FindTagsCards(this._res);

  TRes _res;

  call({Query$FindTagsCards$findTags? findTags, String? $__typename}) => _res;

  CopyWith$Query$FindTagsCards$findTags<TRes> get findTags =>
      CopyWith$Query$FindTagsCards$findTags.stub(_res);
}

const documentNodeQueryFindTagsCards = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindTagsCards'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'FindFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'tag_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'TagFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'ids')),
          type: ListTypeNode(
            type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findTags'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'tag_filter'),
                value: VariableNode(name: NameNode(value: 'tag_filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'tags'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'TagCard'),
                        directives: [],
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
    fragmentDefinitionTagCard,
    fragmentDefinitionTagRef,
  ],
);
Query$FindTagsCards _parserFn$Query$FindTagsCards(Map<String, dynamic> data) =>
    Query$FindTagsCards.fromJson(data);
typedef OnQueryComplete$Query$FindTagsCards = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindTagsCards?,
);

class Options$Query$FindTagsCards
    extends graphql.QueryOptions<Query$FindTagsCards> {
  Options$Query$FindTagsCards({
    String? operationName,
    Variables$Query$FindTagsCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindTagsCards? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindTagsCards? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables?.toJson() ?? {},
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null ? null : _parserFn$Query$FindTagsCards(data),
               ),
         onError: onError,
         document: documentNodeQueryFindTagsCards,
         parserFn: _parserFn$Query$FindTagsCards,
       );

  final OnQueryComplete$Query$FindTagsCards? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindTagsCards
    extends graphql.WatchQueryOptions<Query$FindTagsCards> {
  WatchOptions$Query$FindTagsCards({
    String? operationName,
    Variables$Query$FindTagsCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindTagsCards? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables?.toJson() ?? {},
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryFindTagsCards,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindTagsCards,
       );
}

class FetchMoreOptions$Query$FindTagsCards extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindTagsCards({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindTagsCards? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindTagsCards,
       );
}

extension ClientExtension$Query$FindTagsCards on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindTagsCards>> query$FindTagsCards([
    Options$Query$FindTagsCards? options,
  ]) async => await this.query(options ?? Options$Query$FindTagsCards());

  graphql.ObservableQuery<Query$FindTagsCards> watchQuery$FindTagsCards([
    WatchOptions$Query$FindTagsCards? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindTagsCards());

  void writeQuery$FindTagsCards({
    required Query$FindTagsCards data,
    Variables$Query$FindTagsCards? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindTagsCards),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindTagsCards? readQuery$FindTagsCards({
    Variables$Query$FindTagsCards? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFindTagsCards),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindTagsCards.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindTagsCards> useQuery$FindTagsCards([
  Options$Query$FindTagsCards? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$FindTagsCards());
graphql.ObservableQuery<Query$FindTagsCards> useWatchQuery$FindTagsCards([
  WatchOptions$Query$FindTagsCards? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindTagsCards(),
);

class Query$FindTagsCards$Widget
    extends graphql_flutter.Query<Query$FindTagsCards> {
  Query$FindTagsCards$Widget({
    widgets.Key? key,
    Options$Query$FindTagsCards? options,
    required graphql_flutter.QueryBuilder<Query$FindTagsCards> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindTagsCards(),
         builder: builder,
       );
}

class Query$FindTagsCards$findTags {
  Query$FindTagsCards$findTags({
    required this.tags,
    this.$__typename = 'FindTagsResultType',
  });

  factory Query$FindTagsCards$findTags.fromJson(Map<String, dynamic> json) {
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Query$FindTagsCards$findTags(
      tags: (l$tags as List<dynamic>)
          .map((e) => Fragment$TagCard.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$TagCard> tags;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$tags = tags;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$tags.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindTagsCards$findTags ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$tags = tags;
    final lOther$tags = other.tags;
    if (l$tags.length != lOther$tags.length) {
      return false;
    }
    for (int i = 0; i < l$tags.length; i++) {
      final l$tags$entry = l$tags[i];
      final lOther$tags$entry = lOther$tags[i];
      if (l$tags$entry != lOther$tags$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindTagsCards$findTags
    on Query$FindTagsCards$findTags {
  CopyWith$Query$FindTagsCards$findTags<Query$FindTagsCards$findTags>
  get copyWith => CopyWith$Query$FindTagsCards$findTags(this, (i) => i);
}

abstract class CopyWith$Query$FindTagsCards$findTags<TRes> {
  factory CopyWith$Query$FindTagsCards$findTags(
    Query$FindTagsCards$findTags instance,
    TRes Function(Query$FindTagsCards$findTags) then,
  ) = _CopyWithImpl$Query$FindTagsCards$findTags;

  factory CopyWith$Query$FindTagsCards$findTags.stub(TRes res) =
      _CopyWithStubImpl$Query$FindTagsCards$findTags;

  TRes call({List<Fragment$TagCard>? tags, String? $__typename});
  TRes tags(
    Iterable<Fragment$TagCard> Function(
      Iterable<CopyWith$Fragment$TagCard<Fragment$TagCard>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindTagsCards$findTags<TRes>
    implements CopyWith$Query$FindTagsCards$findTags<TRes> {
  _CopyWithImpl$Query$FindTagsCards$findTags(this._instance, this._then);

  final Query$FindTagsCards$findTags _instance;

  final TRes Function(Query$FindTagsCards$findTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? tags = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindTagsCards$findTags(
          tags: tags == _undefined || tags == null
              ? _instance.tags
              : (tags as List<Fragment$TagCard>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes tags(
    Iterable<Fragment$TagCard> Function(
      Iterable<CopyWith$Fragment$TagCard<Fragment$TagCard>>,
    )
    _fn,
  ) => call(
    tags: _fn(_instance.tags.map((e) => CopyWith$Fragment$TagCard(e, (i) => i)))
        .toList(),
  );
}

class _CopyWithStubImpl$Query$FindTagsCards$findTags<TRes>
    implements CopyWith$Query$FindTagsCards$findTags<TRes> {
  _CopyWithStubImpl$Query$FindTagsCards$findTags(this._res);

  TRes _res;

  call({List<Fragment$TagCard>? tags, String? $__typename}) => _res;

  tags(_fn) => _res;
}

class Variables$Query$CountTags {
  factory Variables$Query$CountTags({
    Input$FindFilterType? filter,
    Input$TagFilterType? tag_filter,
    List<String>? ids,
  }) => Variables$Query$CountTags._({
    if (filter != null) r'filter': filter,
    if (tag_filter != null) r'tag_filter': tag_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$CountTags._(this._$data);

  factory Variables$Query$CountTags.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('tag_filter')) {
      final l$tag_filter = data['tag_filter'];
      result$data['tag_filter'] = l$tag_filter == null
          ? null
          : Input$TagFilterType.fromJson(
              (l$tag_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$CountTags._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$TagFilterType? get tag_filter =>
      (_$data['tag_filter'] as Input$TagFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('tag_filter')) {
      final l$tag_filter = tag_filter;
      result$data['tag_filter'] = l$tag_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$CountTags<Variables$Query$CountTags> get copyWith =>
      CopyWith$Variables$Query$CountTags(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$CountTags ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$filter = filter;
    final lOther$filter = other.filter;
    if (_$data.containsKey('filter') != other._$data.containsKey('filter')) {
      return false;
    }
    if (l$filter != lOther$filter) {
      return false;
    }
    final l$tag_filter = tag_filter;
    final lOther$tag_filter = other.tag_filter;
    if (_$data.containsKey('tag_filter') !=
        other._$data.containsKey('tag_filter')) {
      return false;
    }
    if (l$tag_filter != lOther$tag_filter) {
      return false;
    }
    final l$ids = ids;
    final lOther$ids = other.ids;
    if (_$data.containsKey('ids') != other._$data.containsKey('ids')) {
      return false;
    }
    if (l$ids != null && lOther$ids != null) {
      if (l$ids.length != lOther$ids.length) {
        return false;
      }
      for (int i = 0; i < l$ids.length; i++) {
        final l$ids$entry = l$ids[i];
        final lOther$ids$entry = lOther$ids[i];
        if (l$ids$entry != lOther$ids$entry) {
          return false;
        }
      }
    } else if (l$ids != lOther$ids) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$tag_filter = tag_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('tag_filter') ? l$tag_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$CountTags<TRes> {
  factory CopyWith$Variables$Query$CountTags(
    Variables$Query$CountTags instance,
    TRes Function(Variables$Query$CountTags) then,
  ) = _CopyWithImpl$Variables$Query$CountTags;

  factory CopyWith$Variables$Query$CountTags.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$CountTags;

  TRes call({
    Input$FindFilterType? filter,
    Input$TagFilterType? tag_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$CountTags<TRes>
    implements CopyWith$Variables$Query$CountTags<TRes> {
  _CopyWithImpl$Variables$Query$CountTags(this._instance, this._then);

  final Variables$Query$CountTags _instance;

  final TRes Function(Variables$Query$CountTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? tag_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$CountTags._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (tag_filter != _undefined)
        'tag_filter': (tag_filter as Input$TagFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$CountTags<TRes>
    implements CopyWith$Variables$Query$CountTags<TRes> {
  _CopyWithStubImpl$Variables$Query$CountTags(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$TagFilterType? tag_filter,
    List<String>? ids,
  }) => _res;
}

class Query$CountTags {
  Query$CountTags({required this.findTags, this.$__typename = 'Query'});

  factory Query$CountTags.fromJson(Map<String, dynamic> json) {
    final l$findTags = json['findTags'];
    final l$$__typename = json['__typename'];
    return Query$CountTags(
      findTags: Query$CountTags$findTags.fromJson(
        (l$findTags as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$CountTags$findTags findTags;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findTags = findTags;
    _resultData['findTags'] = l$findTags.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findTags = findTags;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findTags, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$CountTags || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findTags = findTags;
    final lOther$findTags = other.findTags;
    if (l$findTags != lOther$findTags) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$CountTags on Query$CountTags {
  CopyWith$Query$CountTags<Query$CountTags> get copyWith =>
      CopyWith$Query$CountTags(this, (i) => i);
}

abstract class CopyWith$Query$CountTags<TRes> {
  factory CopyWith$Query$CountTags(
    Query$CountTags instance,
    TRes Function(Query$CountTags) then,
  ) = _CopyWithImpl$Query$CountTags;

  factory CopyWith$Query$CountTags.stub(TRes res) =
      _CopyWithStubImpl$Query$CountTags;

  TRes call({Query$CountTags$findTags? findTags, String? $__typename});
  CopyWith$Query$CountTags$findTags<TRes> get findTags;
}

class _CopyWithImpl$Query$CountTags<TRes>
    implements CopyWith$Query$CountTags<TRes> {
  _CopyWithImpl$Query$CountTags(this._instance, this._then);

  final Query$CountTags _instance;

  final TRes Function(Query$CountTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findTags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$CountTags(
      findTags: findTags == _undefined || findTags == null
          ? _instance.findTags
          : (findTags as Query$CountTags$findTags),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$CountTags$findTags<TRes> get findTags {
    final local$findTags = _instance.findTags;
    return CopyWith$Query$CountTags$findTags(
      local$findTags,
      (e) => call(findTags: e),
    );
  }
}

class _CopyWithStubImpl$Query$CountTags<TRes>
    implements CopyWith$Query$CountTags<TRes> {
  _CopyWithStubImpl$Query$CountTags(this._res);

  TRes _res;

  call({Query$CountTags$findTags? findTags, String? $__typename}) => _res;

  CopyWith$Query$CountTags$findTags<TRes> get findTags =>
      CopyWith$Query$CountTags$findTags.stub(_res);
}

const documentNodeQueryCountTags = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'CountTags'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'FindFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'tag_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'TagFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'ids')),
          type: ListTypeNode(
            type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findTags'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'tag_filter'),
                value: VariableNode(name: NameNode(value: 'tag_filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Query$CountTags _parserFn$Query$CountTags(Map<String, dynamic> data) =>
    Query$CountTags.fromJson(data);
typedef OnQueryComplete$Query$CountTags = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$CountTags?,
);

class Options$Query$CountTags extends graphql.QueryOptions<Query$CountTags> {
  Options$Query$CountTags({
    String? operationName,
    Variables$Query$CountTags? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountTags? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$CountTags? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables?.toJson() ?? {},
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null ? null : _parserFn$Query$CountTags(data),
               ),
         onError: onError,
         document: documentNodeQueryCountTags,
         parserFn: _parserFn$Query$CountTags,
       );

  final OnQueryComplete$Query$CountTags? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$CountTags
    extends graphql.WatchQueryOptions<Query$CountTags> {
  WatchOptions$Query$CountTags({
    String? operationName,
    Variables$Query$CountTags? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountTags? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables?.toJson() ?? {},
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryCountTags,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$CountTags,
       );
}

class FetchMoreOptions$Query$CountTags extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$CountTags({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$CountTags? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryCountTags,
       );
}

extension ClientExtension$Query$CountTags on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$CountTags>> query$CountTags([
    Options$Query$CountTags? options,
  ]) async => await this.query(options ?? Options$Query$CountTags());

  graphql.ObservableQuery<Query$CountTags> watchQuery$CountTags([
    WatchOptions$Query$CountTags? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$CountTags());

  void writeQuery$CountTags({
    required Query$CountTags data,
    Variables$Query$CountTags? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryCountTags),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$CountTags? readQuery$CountTags({
    Variables$Query$CountTags? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryCountTags),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$CountTags.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$CountTags> useQuery$CountTags([
  Options$Query$CountTags? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$CountTags());
graphql.ObservableQuery<Query$CountTags> useWatchQuery$CountTags([
  WatchOptions$Query$CountTags? options,
]) => graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$CountTags());

class Query$CountTags$Widget extends graphql_flutter.Query<Query$CountTags> {
  Query$CountTags$Widget({
    widgets.Key? key,
    Options$Query$CountTags? options,
    required graphql_flutter.QueryBuilder<Query$CountTags> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$CountTags(),
         builder: builder,
       );
}

class Query$CountTags$findTags {
  Query$CountTags$findTags({
    required this.count,
    this.$__typename = 'FindTagsResultType',
  });

  factory Query$CountTags$findTags.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$CountTags$findTags(
      count: (l$count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$CountTags$findTags ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$CountTags$findTags
    on Query$CountTags$findTags {
  CopyWith$Query$CountTags$findTags<Query$CountTags$findTags> get copyWith =>
      CopyWith$Query$CountTags$findTags(this, (i) => i);
}

abstract class CopyWith$Query$CountTags$findTags<TRes> {
  factory CopyWith$Query$CountTags$findTags(
    Query$CountTags$findTags instance,
    TRes Function(Query$CountTags$findTags) then,
  ) = _CopyWithImpl$Query$CountTags$findTags;

  factory CopyWith$Query$CountTags$findTags.stub(TRes res) =
      _CopyWithStubImpl$Query$CountTags$findTags;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$CountTags$findTags<TRes>
    implements CopyWith$Query$CountTags$findTags<TRes> {
  _CopyWithImpl$Query$CountTags$findTags(this._instance, this._then);

  final Query$CountTags$findTags _instance;

  final TRes Function(Query$CountTags$findTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$CountTags$findTags(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$CountTags$findTags<TRes>
    implements CopyWith$Query$CountTags$findTags<TRes> {
  _CopyWithStubImpl$Query$CountTags$findTags(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Query$FindTagDetail {
  factory Variables$Query$FindTagDetail({required String id}) =>
      Variables$Query$FindTagDetail._({r'id': id});

  Variables$Query$FindTagDetail._(this._$data);

  factory Variables$Query$FindTagDetail.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$FindTagDetail._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$FindTagDetail<Variables$Query$FindTagDetail>
  get copyWith => CopyWith$Variables$Query$FindTagDetail(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindTagDetail ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    return Object.hashAll([l$id]);
  }
}

abstract class CopyWith$Variables$Query$FindTagDetail<TRes> {
  factory CopyWith$Variables$Query$FindTagDetail(
    Variables$Query$FindTagDetail instance,
    TRes Function(Variables$Query$FindTagDetail) then,
  ) = _CopyWithImpl$Variables$Query$FindTagDetail;

  factory CopyWith$Variables$Query$FindTagDetail.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindTagDetail;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$FindTagDetail<TRes>
    implements CopyWith$Variables$Query$FindTagDetail<TRes> {
  _CopyWithImpl$Variables$Query$FindTagDetail(this._instance, this._then);

  final Variables$Query$FindTagDetail _instance;

  final TRes Function(Variables$Query$FindTagDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$FindTagDetail._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindTagDetail<TRes>
    implements CopyWith$Variables$Query$FindTagDetail<TRes> {
  _CopyWithStubImpl$Variables$Query$FindTagDetail(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$FindTagDetail {
  Query$FindTagDetail({this.findTag, this.$__typename = 'Query'});

  factory Query$FindTagDetail.fromJson(Map<String, dynamic> json) {
    final l$findTag = json['findTag'];
    final l$$__typename = json['__typename'];
    return Query$FindTagDetail(
      findTag: l$findTag == null
          ? null
          : Fragment$TagDetail.fromJson((l$findTag as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$TagDetail? findTag;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findTag = findTag;
    _resultData['findTag'] = l$findTag?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findTag = findTag;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findTag, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindTagDetail || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findTag = findTag;
    final lOther$findTag = other.findTag;
    if (l$findTag != lOther$findTag) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindTagDetail on Query$FindTagDetail {
  CopyWith$Query$FindTagDetail<Query$FindTagDetail> get copyWith =>
      CopyWith$Query$FindTagDetail(this, (i) => i);
}

abstract class CopyWith$Query$FindTagDetail<TRes> {
  factory CopyWith$Query$FindTagDetail(
    Query$FindTagDetail instance,
    TRes Function(Query$FindTagDetail) then,
  ) = _CopyWithImpl$Query$FindTagDetail;

  factory CopyWith$Query$FindTagDetail.stub(TRes res) =
      _CopyWithStubImpl$Query$FindTagDetail;

  TRes call({Fragment$TagDetail? findTag, String? $__typename});
  CopyWith$Fragment$TagDetail<TRes> get findTag;
}

class _CopyWithImpl$Query$FindTagDetail<TRes>
    implements CopyWith$Query$FindTagDetail<TRes> {
  _CopyWithImpl$Query$FindTagDetail(this._instance, this._then);

  final Query$FindTagDetail _instance;

  final TRes Function(Query$FindTagDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? findTag = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindTagDetail(
          findTag: findTag == _undefined
              ? _instance.findTag
              : (findTag as Fragment$TagDetail?),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Fragment$TagDetail<TRes> get findTag {
    final local$findTag = _instance.findTag;
    return local$findTag == null
        ? CopyWith$Fragment$TagDetail.stub(_then(_instance))
        : CopyWith$Fragment$TagDetail(local$findTag, (e) => call(findTag: e));
  }
}

class _CopyWithStubImpl$Query$FindTagDetail<TRes>
    implements CopyWith$Query$FindTagDetail<TRes> {
  _CopyWithStubImpl$Query$FindTagDetail(this._res);

  TRes _res;

  call({Fragment$TagDetail? findTag, String? $__typename}) => _res;

  CopyWith$Fragment$TagDetail<TRes> get findTag =>
      CopyWith$Fragment$TagDetail.stub(_res);
}

const documentNodeQueryFindTagDetail = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindTagDetail'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findTag'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'id'),
                value: VariableNode(name: NameNode(value: 'id')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'TagDetail'),
                  directives: [],
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
    fragmentDefinitionTagDetail,
    fragmentDefinitionTagCard,
    fragmentDefinitionTagRef,
    fragmentDefinitionStashIdFields,
  ],
);
Query$FindTagDetail _parserFn$Query$FindTagDetail(Map<String, dynamic> data) =>
    Query$FindTagDetail.fromJson(data);
typedef OnQueryComplete$Query$FindTagDetail = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindTagDetail?,
);

class Options$Query$FindTagDetail
    extends graphql.QueryOptions<Query$FindTagDetail> {
  Options$Query$FindTagDetail({
    String? operationName,
    required Variables$Query$FindTagDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindTagDetail? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindTagDetail? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null ? null : _parserFn$Query$FindTagDetail(data),
               ),
         onError: onError,
         document: documentNodeQueryFindTagDetail,
         parserFn: _parserFn$Query$FindTagDetail,
       );

  final OnQueryComplete$Query$FindTagDetail? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindTagDetail
    extends graphql.WatchQueryOptions<Query$FindTagDetail> {
  WatchOptions$Query$FindTagDetail({
    String? operationName,
    required Variables$Query$FindTagDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindTagDetail? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryFindTagDetail,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindTagDetail,
       );
}

class FetchMoreOptions$Query$FindTagDetail extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindTagDetail({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FindTagDetail variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFindTagDetail,
       );
}

extension ClientExtension$Query$FindTagDetail on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindTagDetail>> query$FindTagDetail(
    Options$Query$FindTagDetail options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$FindTagDetail> watchQuery$FindTagDetail(
    WatchOptions$Query$FindTagDetail options,
  ) => this.watchQuery(options);

  void writeQuery$FindTagDetail({
    required Query$FindTagDetail data,
    required Variables$Query$FindTagDetail variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindTagDetail),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindTagDetail? readQuery$FindTagDetail({
    required Variables$Query$FindTagDetail variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFindTagDetail),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindTagDetail.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindTagDetail> useQuery$FindTagDetail(
  Options$Query$FindTagDetail options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$FindTagDetail> useWatchQuery$FindTagDetail(
  WatchOptions$Query$FindTagDetail options,
) => graphql_flutter.useWatchQuery(options);

class Query$FindTagDetail$Widget
    extends graphql_flutter.Query<Query$FindTagDetail> {
  Query$FindTagDetail$Widget({
    widgets.Key? key,
    required Options$Query$FindTagDetail options,
    required graphql_flutter.QueryBuilder<Query$FindTagDetail> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Mutation$TagUpdateFavorite {
  factory Variables$Mutation$TagUpdateFavorite({
    required String id,
    required bool favorite,
  }) => Variables$Mutation$TagUpdateFavorite._({
    r'id': id,
    r'favorite': favorite,
  });

  Variables$Mutation$TagUpdateFavorite._(this._$data);

  factory Variables$Mutation$TagUpdateFavorite.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    final l$favorite = data['favorite'];
    result$data['favorite'] = (l$favorite as bool);
    return Variables$Mutation$TagUpdateFavorite._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  bool get favorite => (_$data['favorite'] as bool);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    final l$favorite = favorite;
    result$data['favorite'] = l$favorite;
    return result$data;
  }

  CopyWith$Variables$Mutation$TagUpdateFavorite<
    Variables$Mutation$TagUpdateFavorite
  >
  get copyWith => CopyWith$Variables$Mutation$TagUpdateFavorite(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$TagUpdateFavorite ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$favorite = favorite;
    return Object.hashAll([l$id, l$favorite]);
  }
}

abstract class CopyWith$Variables$Mutation$TagUpdateFavorite<TRes> {
  factory CopyWith$Variables$Mutation$TagUpdateFavorite(
    Variables$Mutation$TagUpdateFavorite instance,
    TRes Function(Variables$Mutation$TagUpdateFavorite) then,
  ) = _CopyWithImpl$Variables$Mutation$TagUpdateFavorite;

  factory CopyWith$Variables$Mutation$TagUpdateFavorite.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$TagUpdateFavorite;

  TRes call({String? id, bool? favorite});
}

class _CopyWithImpl$Variables$Mutation$TagUpdateFavorite<TRes>
    implements CopyWith$Variables$Mutation$TagUpdateFavorite<TRes> {
  _CopyWithImpl$Variables$Mutation$TagUpdateFavorite(
    this._instance,
    this._then,
  );

  final Variables$Mutation$TagUpdateFavorite _instance;

  final TRes Function(Variables$Mutation$TagUpdateFavorite) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? favorite = _undefined}) => _then(
    Variables$Mutation$TagUpdateFavorite._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
      if (favorite != _undefined && favorite != null)
        'favorite': (favorite as bool),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$TagUpdateFavorite<TRes>
    implements CopyWith$Variables$Mutation$TagUpdateFavorite<TRes> {
  _CopyWithStubImpl$Variables$Mutation$TagUpdateFavorite(this._res);

  TRes _res;

  call({String? id, bool? favorite}) => _res;
}

class Mutation$TagUpdateFavorite {
  Mutation$TagUpdateFavorite({this.tagUpdate, this.$__typename = 'Mutation'});

  factory Mutation$TagUpdateFavorite.fromJson(Map<String, dynamic> json) {
    final l$tagUpdate = json['tagUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$TagUpdateFavorite(
      tagUpdate: l$tagUpdate == null
          ? null
          : Mutation$TagUpdateFavorite$tagUpdate.fromJson(
              (l$tagUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$TagUpdateFavorite$tagUpdate? tagUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$tagUpdate = tagUpdate;
    _resultData['tagUpdate'] = l$tagUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$tagUpdate = tagUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$tagUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$TagUpdateFavorite ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$tagUpdate = tagUpdate;
    final lOther$tagUpdate = other.tagUpdate;
    if (l$tagUpdate != lOther$tagUpdate) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$TagUpdateFavorite
    on Mutation$TagUpdateFavorite {
  CopyWith$Mutation$TagUpdateFavorite<Mutation$TagUpdateFavorite>
  get copyWith => CopyWith$Mutation$TagUpdateFavorite(this, (i) => i);
}

abstract class CopyWith$Mutation$TagUpdateFavorite<TRes> {
  factory CopyWith$Mutation$TagUpdateFavorite(
    Mutation$TagUpdateFavorite instance,
    TRes Function(Mutation$TagUpdateFavorite) then,
  ) = _CopyWithImpl$Mutation$TagUpdateFavorite;

  factory CopyWith$Mutation$TagUpdateFavorite.stub(TRes res) =
      _CopyWithStubImpl$Mutation$TagUpdateFavorite;

  TRes call({
    Mutation$TagUpdateFavorite$tagUpdate? tagUpdate,
    String? $__typename,
  });
  CopyWith$Mutation$TagUpdateFavorite$tagUpdate<TRes> get tagUpdate;
}

class _CopyWithImpl$Mutation$TagUpdateFavorite<TRes>
    implements CopyWith$Mutation$TagUpdateFavorite<TRes> {
  _CopyWithImpl$Mutation$TagUpdateFavorite(this._instance, this._then);

  final Mutation$TagUpdateFavorite _instance;

  final TRes Function(Mutation$TagUpdateFavorite) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? tagUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$TagUpdateFavorite(
      tagUpdate: tagUpdate == _undefined
          ? _instance.tagUpdate
          : (tagUpdate as Mutation$TagUpdateFavorite$tagUpdate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$TagUpdateFavorite$tagUpdate<TRes> get tagUpdate {
    final local$tagUpdate = _instance.tagUpdate;
    return local$tagUpdate == null
        ? CopyWith$Mutation$TagUpdateFavorite$tagUpdate.stub(_then(_instance))
        : CopyWith$Mutation$TagUpdateFavorite$tagUpdate(
            local$tagUpdate,
            (e) => call(tagUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$TagUpdateFavorite<TRes>
    implements CopyWith$Mutation$TagUpdateFavorite<TRes> {
  _CopyWithStubImpl$Mutation$TagUpdateFavorite(this._res);

  TRes _res;

  call({
    Mutation$TagUpdateFavorite$tagUpdate? tagUpdate,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$TagUpdateFavorite$tagUpdate<TRes> get tagUpdate =>
      CopyWith$Mutation$TagUpdateFavorite$tagUpdate.stub(_res);
}

const documentNodeMutationTagUpdateFavorite = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'TagUpdateFavorite'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'favorite')),
          type: NamedTypeNode(
            name: NameNode(value: 'Boolean'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'tagUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'id'),
                      value: VariableNode(name: NameNode(value: 'id')),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'favorite'),
                      value: VariableNode(name: NameNode(value: 'favorite')),
                    ),
                  ],
                ),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'id'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'favorite'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Mutation$TagUpdateFavorite _parserFn$Mutation$TagUpdateFavorite(
  Map<String, dynamic> data,
) => Mutation$TagUpdateFavorite.fromJson(data);
typedef OnMutationCompleted$Mutation$TagUpdateFavorite =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$TagUpdateFavorite?);

class Options$Mutation$TagUpdateFavorite
    extends graphql.MutationOptions<Mutation$TagUpdateFavorite> {
  Options$Mutation$TagUpdateFavorite({
    String? operationName,
    required Variables$Mutation$TagUpdateFavorite variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TagUpdateFavorite? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TagUpdateFavorite? onCompleted,
    graphql.OnMutationUpdate<Mutation$TagUpdateFavorite>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$TagUpdateFavorite(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTagUpdateFavorite,
         parserFn: _parserFn$Mutation$TagUpdateFavorite,
       );

  final OnMutationCompleted$Mutation$TagUpdateFavorite? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$TagUpdateFavorite
    extends graphql.WatchQueryOptions<Mutation$TagUpdateFavorite> {
  WatchOptions$Mutation$TagUpdateFavorite({
    String? operationName,
    required Variables$Mutation$TagUpdateFavorite variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TagUpdateFavorite? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationTagUpdateFavorite,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$TagUpdateFavorite,
       );
}

extension ClientExtension$Mutation$TagUpdateFavorite on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$TagUpdateFavorite>>
  mutate$TagUpdateFavorite(Options$Mutation$TagUpdateFavorite options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$TagUpdateFavorite>
  watchMutation$TagUpdateFavorite(
    WatchOptions$Mutation$TagUpdateFavorite options,
  ) => this.watchMutation(options);
}

class Mutation$TagUpdateFavorite$HookResult {
  Mutation$TagUpdateFavorite$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$TagUpdateFavorite runMutation;

  final graphql.QueryResult<Mutation$TagUpdateFavorite> result;
}

Mutation$TagUpdateFavorite$HookResult useMutation$TagUpdateFavorite([
  WidgetOptions$Mutation$TagUpdateFavorite? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$TagUpdateFavorite(),
  );
  return Mutation$TagUpdateFavorite$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$TagUpdateFavorite>
useWatchMutation$TagUpdateFavorite(
  WatchOptions$Mutation$TagUpdateFavorite options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$TagUpdateFavorite
    extends graphql.MutationOptions<Mutation$TagUpdateFavorite> {
  WidgetOptions$Mutation$TagUpdateFavorite({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TagUpdateFavorite? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TagUpdateFavorite? onCompleted,
    graphql.OnMutationUpdate<Mutation$TagUpdateFavorite>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$TagUpdateFavorite(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTagUpdateFavorite,
         parserFn: _parserFn$Mutation$TagUpdateFavorite,
       );

  final OnMutationCompleted$Mutation$TagUpdateFavorite? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$TagUpdateFavorite =
    graphql.MultiSourceResult<Mutation$TagUpdateFavorite> Function(
      Variables$Mutation$TagUpdateFavorite, {
      Object? optimisticResult,
      Mutation$TagUpdateFavorite? typedOptimisticResult,
    });
typedef Builder$Mutation$TagUpdateFavorite = widgets.Widget Function(
  RunMutation$Mutation$TagUpdateFavorite,
  graphql.QueryResult<Mutation$TagUpdateFavorite>?,
);

class Mutation$TagUpdateFavorite$Widget
    extends graphql_flutter.Mutation<Mutation$TagUpdateFavorite> {
  Mutation$TagUpdateFavorite$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$TagUpdateFavorite? options,
    required Builder$Mutation$TagUpdateFavorite builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$TagUpdateFavorite(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$TagUpdateFavorite$tagUpdate {
  Mutation$TagUpdateFavorite$tagUpdate({
    required this.id,
    required this.favorite,
    this.$__typename = 'Tag',
  });

  factory Mutation$TagUpdateFavorite$tagUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$favorite = json['favorite'];
    final l$$__typename = json['__typename'];
    return Mutation$TagUpdateFavorite$tagUpdate(
      id: (l$id as String),
      favorite: (l$favorite as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final bool favorite;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$favorite = favorite;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$favorite, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$TagUpdateFavorite$tagUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$TagUpdateFavorite$tagUpdate
    on Mutation$TagUpdateFavorite$tagUpdate {
  CopyWith$Mutation$TagUpdateFavorite$tagUpdate<
    Mutation$TagUpdateFavorite$tagUpdate
  >
  get copyWith => CopyWith$Mutation$TagUpdateFavorite$tagUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$TagUpdateFavorite$tagUpdate<TRes> {
  factory CopyWith$Mutation$TagUpdateFavorite$tagUpdate(
    Mutation$TagUpdateFavorite$tagUpdate instance,
    TRes Function(Mutation$TagUpdateFavorite$tagUpdate) then,
  ) = _CopyWithImpl$Mutation$TagUpdateFavorite$tagUpdate;

  factory CopyWith$Mutation$TagUpdateFavorite$tagUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$TagUpdateFavorite$tagUpdate;

  TRes call({String? id, bool? favorite, String? $__typename});
}

class _CopyWithImpl$Mutation$TagUpdateFavorite$tagUpdate<TRes>
    implements CopyWith$Mutation$TagUpdateFavorite$tagUpdate<TRes> {
  _CopyWithImpl$Mutation$TagUpdateFavorite$tagUpdate(
    this._instance,
    this._then,
  );

  final Mutation$TagUpdateFavorite$tagUpdate _instance;

  final TRes Function(Mutation$TagUpdateFavorite$tagUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? favorite = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$TagUpdateFavorite$tagUpdate(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      favorite: favorite == _undefined || favorite == null
          ? _instance.favorite
          : (favorite as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$TagUpdateFavorite$tagUpdate<TRes>
    implements CopyWith$Mutation$TagUpdateFavorite$tagUpdate<TRes> {
  _CopyWithStubImpl$Mutation$TagUpdateFavorite$tagUpdate(this._res);

  TRes _res;

  call({String? id, bool? favorite, String? $__typename}) => _res;
}
