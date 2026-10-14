import '../../schema/types/filters.graphql.dart';
import 'common.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$StudioCard {
  Fragment$StudioCard({
    required this.id,
    required this.name,
    this.image_path,
    required this.favorite,
    this.rating100,
    required this.organized,
    this.o_counter,
    required this.created_at,
    required this.updated_at,
    required this.scene_count,
    required this.image_count,
    required this.gallery_count,
    required this.performer_count,
    required this.group_count,
    this.parent_studio,
    required this.child_studios,
    required this.tags,
    this.$__typename = 'Studio',
  });

  factory Fragment$StudioCard.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$image_path = json['image_path'];
    final l$favorite = json['favorite'];
    final l$rating100 = json['rating100'];
    final l$organized = json['organized'];
    final l$o_counter = json['o_counter'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$scene_count = json['scene_count'];
    final l$image_count = json['image_count'];
    final l$gallery_count = json['gallery_count'];
    final l$performer_count = json['performer_count'];
    final l$group_count = json['group_count'];
    final l$parent_studio = json['parent_studio'];
    final l$child_studios = json['child_studios'];
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Fragment$StudioCard(
      id: (l$id as String),
      name: (l$name as String),
      image_path: (l$image_path as String?),
      favorite: (l$favorite as bool),
      rating100: (l$rating100 as int?),
      organized: (l$organized as bool),
      o_counter: (l$o_counter as int?),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      scene_count: (l$scene_count as int),
      image_count: (l$image_count as int),
      gallery_count: (l$gallery_count as int),
      performer_count: (l$performer_count as int),
      group_count: (l$group_count as int),
      parent_studio: l$parent_studio == null
          ? null
          : Fragment$StudioCard$parent_studio.fromJson(
              (l$parent_studio as Map<String, dynamic>),
            ),
      child_studios: (l$child_studios as List<dynamic>)
          .map(
            (e) => Fragment$StudioCard$child_studios.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) =>
                Fragment$StudioCard$tags.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? image_path;

  final bool favorite;

  final int? rating100;

  final bool organized;

  final int? o_counter;

  final DateTime created_at;

  final DateTime updated_at;

  final int scene_count;

  final int image_count;

  final int gallery_count;

  final int performer_count;

  final int group_count;

  final Fragment$StudioCard$parent_studio? parent_studio;

  final List<Fragment$StudioCard$child_studios> child_studios;

  final List<Fragment$StudioCard$tags> tags;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$organized = organized;
    _resultData['organized'] = l$organized;
    final l$o_counter = o_counter;
    _resultData['o_counter'] = l$o_counter;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$image_count = image_count;
    _resultData['image_count'] = l$image_count;
    final l$gallery_count = gallery_count;
    _resultData['gallery_count'] = l$gallery_count;
    final l$performer_count = performer_count;
    _resultData['performer_count'] = l$performer_count;
    final l$group_count = group_count;
    _resultData['group_count'] = l$group_count;
    final l$parent_studio = parent_studio;
    _resultData['parent_studio'] = l$parent_studio?.toJson();
    final l$child_studios = child_studios;
    _resultData['child_studios'] = l$child_studios
        .map((e) => e.toJson())
        .toList();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$image_path = image_path;
    final l$favorite = favorite;
    final l$rating100 = rating100;
    final l$organized = organized;
    final l$o_counter = o_counter;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$scene_count = scene_count;
    final l$image_count = image_count;
    final l$gallery_count = gallery_count;
    final l$performer_count = performer_count;
    final l$group_count = group_count;
    final l$parent_studio = parent_studio;
    final l$child_studios = child_studios;
    final l$tags = tags;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$image_path,
      l$favorite,
      l$rating100,
      l$organized,
      l$o_counter,
      l$created_at,
      l$updated_at,
      l$scene_count,
      l$image_count,
      l$gallery_count,
      l$performer_count,
      l$group_count,
      l$parent_studio,
      Object.hashAll(l$child_studios.map((v) => v)),
      Object.hashAll(l$tags.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$StudioCard || runtimeType != other.runtimeType) {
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
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
      return false;
    }
    final l$organized = organized;
    final lOther$organized = other.organized;
    if (l$organized != lOther$organized) {
      return false;
    }
    final l$o_counter = o_counter;
    final lOther$o_counter = other.o_counter;
    if (l$o_counter != lOther$o_counter) {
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
    final l$group_count = group_count;
    final lOther$group_count = other.group_count;
    if (l$group_count != lOther$group_count) {
      return false;
    }
    final l$parent_studio = parent_studio;
    final lOther$parent_studio = other.parent_studio;
    if (l$parent_studio != lOther$parent_studio) {
      return false;
    }
    final l$child_studios = child_studios;
    final lOther$child_studios = other.child_studios;
    if (l$child_studios.length != lOther$child_studios.length) {
      return false;
    }
    for (int i = 0; i < l$child_studios.length; i++) {
      final l$child_studios$entry = l$child_studios[i];
      final lOther$child_studios$entry = lOther$child_studios[i];
      if (l$child_studios$entry != lOther$child_studios$entry) {
        return false;
      }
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

extension UtilityExtension$Fragment$StudioCard on Fragment$StudioCard {
  CopyWith$Fragment$StudioCard<Fragment$StudioCard> get copyWith =>
      CopyWith$Fragment$StudioCard(this, (i) => i);
}

abstract class CopyWith$Fragment$StudioCard<TRes> {
  factory CopyWith$Fragment$StudioCard(
    Fragment$StudioCard instance,
    TRes Function(Fragment$StudioCard) then,
  ) = _CopyWithImpl$Fragment$StudioCard;

  factory CopyWith$Fragment$StudioCard.stub(TRes res) =
      _CopyWithStubImpl$Fragment$StudioCard;

  TRes call({
    String? id,
    String? name,
    String? image_path,
    bool? favorite,
    int? rating100,
    bool? organized,
    int? o_counter,
    DateTime? created_at,
    DateTime? updated_at,
    int? scene_count,
    int? image_count,
    int? gallery_count,
    int? performer_count,
    int? group_count,
    Fragment$StudioCard$parent_studio? parent_studio,
    List<Fragment$StudioCard$child_studios>? child_studios,
    List<Fragment$StudioCard$tags>? tags,
    String? $__typename,
  });
  CopyWith$Fragment$StudioCard$parent_studio<TRes> get parent_studio;
  TRes child_studios(
    Iterable<Fragment$StudioCard$child_studios> Function(
      Iterable<
        CopyWith$Fragment$StudioCard$child_studios<
          Fragment$StudioCard$child_studios
        >
      >,
    )
    _fn,
  );
  TRes tags(
    Iterable<Fragment$StudioCard$tags> Function(
      Iterable<CopyWith$Fragment$StudioCard$tags<Fragment$StudioCard$tags>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$StudioCard<TRes>
    implements CopyWith$Fragment$StudioCard<TRes> {
  _CopyWithImpl$Fragment$StudioCard(this._instance, this._then);

  final Fragment$StudioCard _instance;

  final TRes Function(Fragment$StudioCard) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? image_path = _undefined,
    Object? favorite = _undefined,
    Object? rating100 = _undefined,
    Object? organized = _undefined,
    Object? o_counter = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? scene_count = _undefined,
    Object? image_count = _undefined,
    Object? gallery_count = _undefined,
    Object? performer_count = _undefined,
    Object? group_count = _undefined,
    Object? parent_studio = _undefined,
    Object? child_studios = _undefined,
    Object? tags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$StudioCard(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      image_path: image_path == _undefined
          ? _instance.image_path
          : (image_path as String?),
      favorite: favorite == _undefined || favorite == null
          ? _instance.favorite
          : (favorite as bool),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      organized: organized == _undefined || organized == null
          ? _instance.organized
          : (organized as bool),
      o_counter: o_counter == _undefined
          ? _instance.o_counter
          : (o_counter as int?),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      scene_count: scene_count == _undefined || scene_count == null
          ? _instance.scene_count
          : (scene_count as int),
      image_count: image_count == _undefined || image_count == null
          ? _instance.image_count
          : (image_count as int),
      gallery_count: gallery_count == _undefined || gallery_count == null
          ? _instance.gallery_count
          : (gallery_count as int),
      performer_count: performer_count == _undefined || performer_count == null
          ? _instance.performer_count
          : (performer_count as int),
      group_count: group_count == _undefined || group_count == null
          ? _instance.group_count
          : (group_count as int),
      parent_studio: parent_studio == _undefined
          ? _instance.parent_studio
          : (parent_studio as Fragment$StudioCard$parent_studio?),
      child_studios: child_studios == _undefined || child_studios == null
          ? _instance.child_studios
          : (child_studios as List<Fragment$StudioCard$child_studios>),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$StudioCard$tags>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$StudioCard$parent_studio<TRes> get parent_studio {
    final local$parent_studio = _instance.parent_studio;
    return local$parent_studio == null
        ? CopyWith$Fragment$StudioCard$parent_studio.stub(_then(_instance))
        : CopyWith$Fragment$StudioCard$parent_studio(
            local$parent_studio,
            (e) => call(parent_studio: e),
          );
  }

  TRes child_studios(
    Iterable<Fragment$StudioCard$child_studios> Function(
      Iterable<
        CopyWith$Fragment$StudioCard$child_studios<
          Fragment$StudioCard$child_studios
        >
      >,
    )
    _fn,
  ) => call(
    child_studios: _fn(
      _instance.child_studios.map(
        (e) => CopyWith$Fragment$StudioCard$child_studios(e, (i) => i),
      ),
    ).toList(),
  );

  TRes tags(
    Iterable<Fragment$StudioCard$tags> Function(
      Iterable<CopyWith$Fragment$StudioCard$tags<Fragment$StudioCard$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map((e) => CopyWith$Fragment$StudioCard$tags(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$StudioCard<TRes>
    implements CopyWith$Fragment$StudioCard<TRes> {
  _CopyWithStubImpl$Fragment$StudioCard(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? image_path,
    bool? favorite,
    int? rating100,
    bool? organized,
    int? o_counter,
    DateTime? created_at,
    DateTime? updated_at,
    int? scene_count,
    int? image_count,
    int? gallery_count,
    int? performer_count,
    int? group_count,
    Fragment$StudioCard$parent_studio? parent_studio,
    List<Fragment$StudioCard$child_studios>? child_studios,
    List<Fragment$StudioCard$tags>? tags,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$StudioCard$parent_studio<TRes> get parent_studio =>
      CopyWith$Fragment$StudioCard$parent_studio.stub(_res);

  child_studios(_fn) => _res;

  tags(_fn) => _res;
}

const fragmentDefinitionStudioCard = FragmentDefinitionNode(
  name: NameNode(value: 'StudioCard'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Studio'), isNonNull: false),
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
        name: NameNode(value: 'image_path'),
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
        name: NameNode(value: 'rating100'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'organized'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'o_counter'),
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
        name: NameNode(value: 'group_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'parent_studio'),
        alias: null,
        arguments: [],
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
        name: NameNode(value: 'child_studios'),
        alias: null,
        arguments: [],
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
        name: NameNode(value: 'tags'),
        alias: null,
        arguments: [],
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
const documentNodeFragmentStudioCard = DocumentNode(
  definitions: [fragmentDefinitionStudioCard],
);

extension ClientExtension$Fragment$StudioCard on graphql.GraphQLClient {
  void writeFragment$StudioCard({
    required Fragment$StudioCard data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'StudioCard',
        document: documentNodeFragmentStudioCard,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$StudioCard? readFragment$StudioCard({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'StudioCard',
          document: documentNodeFragmentStudioCard,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$StudioCard.fromJson(result);
  }
}

class Fragment$StudioCard$parent_studio {
  Fragment$StudioCard$parent_studio({
    required this.id,
    required this.name,
    this.$__typename = 'Studio',
  });

  factory Fragment$StudioCard$parent_studio.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$StudioCard$parent_studio(
      id: (l$id as String),
      name: (l$name as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$StudioCard$parent_studio ||
        runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$StudioCard$parent_studio
    on Fragment$StudioCard$parent_studio {
  CopyWith$Fragment$StudioCard$parent_studio<Fragment$StudioCard$parent_studio>
  get copyWith => CopyWith$Fragment$StudioCard$parent_studio(this, (i) => i);
}

abstract class CopyWith$Fragment$StudioCard$parent_studio<TRes> {
  factory CopyWith$Fragment$StudioCard$parent_studio(
    Fragment$StudioCard$parent_studio instance,
    TRes Function(Fragment$StudioCard$parent_studio) then,
  ) = _CopyWithImpl$Fragment$StudioCard$parent_studio;

  factory CopyWith$Fragment$StudioCard$parent_studio.stub(TRes res) =
      _CopyWithStubImpl$Fragment$StudioCard$parent_studio;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$StudioCard$parent_studio<TRes>
    implements CopyWith$Fragment$StudioCard$parent_studio<TRes> {
  _CopyWithImpl$Fragment$StudioCard$parent_studio(this._instance, this._then);

  final Fragment$StudioCard$parent_studio _instance;

  final TRes Function(Fragment$StudioCard$parent_studio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$StudioCard$parent_studio(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$StudioCard$parent_studio<TRes>
    implements CopyWith$Fragment$StudioCard$parent_studio<TRes> {
  _CopyWithStubImpl$Fragment$StudioCard$parent_studio(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$StudioCard$child_studios {
  Fragment$StudioCard$child_studios({
    required this.id,
    this.$__typename = 'Studio',
  });

  factory Fragment$StudioCard$child_studios.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$StudioCard$child_studios(
      id: (l$id as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$StudioCard$child_studios ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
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

extension UtilityExtension$Fragment$StudioCard$child_studios
    on Fragment$StudioCard$child_studios {
  CopyWith$Fragment$StudioCard$child_studios<Fragment$StudioCard$child_studios>
  get copyWith => CopyWith$Fragment$StudioCard$child_studios(this, (i) => i);
}

abstract class CopyWith$Fragment$StudioCard$child_studios<TRes> {
  factory CopyWith$Fragment$StudioCard$child_studios(
    Fragment$StudioCard$child_studios instance,
    TRes Function(Fragment$StudioCard$child_studios) then,
  ) = _CopyWithImpl$Fragment$StudioCard$child_studios;

  factory CopyWith$Fragment$StudioCard$child_studios.stub(TRes res) =
      _CopyWithStubImpl$Fragment$StudioCard$child_studios;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$StudioCard$child_studios<TRes>
    implements CopyWith$Fragment$StudioCard$child_studios<TRes> {
  _CopyWithImpl$Fragment$StudioCard$child_studios(this._instance, this._then);

  final Fragment$StudioCard$child_studios _instance;

  final TRes Function(Fragment$StudioCard$child_studios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$StudioCard$child_studios(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$StudioCard$child_studios<TRes>
    implements CopyWith$Fragment$StudioCard$child_studios<TRes> {
  _CopyWithStubImpl$Fragment$StudioCard$child_studios(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Fragment$StudioCard$tags {
  Fragment$StudioCard$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$StudioCard$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$StudioCard$tags(
      id: (l$id as String),
      name: (l$name as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$StudioCard$tags ||
        runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$StudioCard$tags
    on Fragment$StudioCard$tags {
  CopyWith$Fragment$StudioCard$tags<Fragment$StudioCard$tags> get copyWith =>
      CopyWith$Fragment$StudioCard$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$StudioCard$tags<TRes> {
  factory CopyWith$Fragment$StudioCard$tags(
    Fragment$StudioCard$tags instance,
    TRes Function(Fragment$StudioCard$tags) then,
  ) = _CopyWithImpl$Fragment$StudioCard$tags;

  factory CopyWith$Fragment$StudioCard$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$StudioCard$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$StudioCard$tags<TRes>
    implements CopyWith$Fragment$StudioCard$tags<TRes> {
  _CopyWithImpl$Fragment$StudioCard$tags(this._instance, this._then);

  final Fragment$StudioCard$tags _instance;

  final TRes Function(Fragment$StudioCard$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$StudioCard$tags(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$StudioCard$tags<TRes>
    implements CopyWith$Fragment$StudioCard$tags<TRes> {
  _CopyWithStubImpl$Fragment$StudioCard$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$StudioDetail implements Fragment$StudioCard {
  Fragment$StudioDetail({
    required this.id,
    required this.name,
    this.image_path,
    required this.favorite,
    this.rating100,
    required this.organized,
    this.o_counter,
    required this.created_at,
    required this.updated_at,
    required this.scene_count,
    required this.image_count,
    required this.gallery_count,
    required this.performer_count,
    required this.group_count,
    this.parent_studio,
    required this.child_studios,
    required this.tags,
    this.$__typename = 'Studio',
    required this.urls,
    required this.aliases,
    this.details,
    required this.ignore_auto_tag,
    required this.scene_count_all,
    required this.image_count_all,
    required this.gallery_count_all,
    required this.performer_count_all,
    required this.group_count_all,
    required this.groups,
    required this.stash_ids,
    required this.custom_fields,
  });

  factory Fragment$StudioDetail.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$image_path = json['image_path'];
    final l$favorite = json['favorite'];
    final l$rating100 = json['rating100'];
    final l$organized = json['organized'];
    final l$o_counter = json['o_counter'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$scene_count = json['scene_count'];
    final l$image_count = json['image_count'];
    final l$gallery_count = json['gallery_count'];
    final l$performer_count = json['performer_count'];
    final l$group_count = json['group_count'];
    final l$parent_studio = json['parent_studio'];
    final l$child_studios = json['child_studios'];
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    final l$urls = json['urls'];
    final l$aliases = json['aliases'];
    final l$details = json['details'];
    final l$ignore_auto_tag = json['ignore_auto_tag'];
    final l$scene_count_all = json['scene_count_all'];
    final l$image_count_all = json['image_count_all'];
    final l$gallery_count_all = json['gallery_count_all'];
    final l$performer_count_all = json['performer_count_all'];
    final l$group_count_all = json['group_count_all'];
    final l$groups = json['groups'];
    final l$stash_ids = json['stash_ids'];
    final l$custom_fields = json['custom_fields'];
    return Fragment$StudioDetail(
      id: (l$id as String),
      name: (l$name as String),
      image_path: (l$image_path as String?),
      favorite: (l$favorite as bool),
      rating100: (l$rating100 as int?),
      organized: (l$organized as bool),
      o_counter: (l$o_counter as int?),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      scene_count: (l$scene_count as int),
      image_count: (l$image_count as int),
      gallery_count: (l$gallery_count as int),
      performer_count: (l$performer_count as int),
      group_count: (l$group_count as int),
      parent_studio: l$parent_studio == null
          ? null
          : Fragment$StudioDetail$parent_studio.fromJson(
              (l$parent_studio as Map<String, dynamic>),
            ),
      child_studios: (l$child_studios as List<dynamic>)
          .map(
            (e) => Fragment$StudioDetail$child_studios.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Fragment$StudioDetail$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
      urls: (l$urls as List<dynamic>).map((e) => (e as String)).toList(),
      aliases: (l$aliases as List<dynamic>).map((e) => (e as String)).toList(),
      details: (l$details as String?),
      ignore_auto_tag: (l$ignore_auto_tag as bool),
      scene_count_all: (l$scene_count_all as int),
      image_count_all: (l$image_count_all as int),
      gallery_count_all: (l$gallery_count_all as int),
      performer_count_all: (l$performer_count_all as int),
      group_count_all: (l$group_count_all as int),
      groups: (l$groups as List<dynamic>)
          .map((e) => Fragment$GroupRef.fromJson((e as Map<String, dynamic>)))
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

  final String? image_path;

  final bool favorite;

  final int? rating100;

  final bool organized;

  final int? o_counter;

  final DateTime created_at;

  final DateTime updated_at;

  final int scene_count;

  final int image_count;

  final int gallery_count;

  final int performer_count;

  final int group_count;

  final Fragment$StudioDetail$parent_studio? parent_studio;

  final List<Fragment$StudioDetail$child_studios> child_studios;

  final List<Fragment$StudioDetail$tags> tags;

  final String $__typename;

  final List<String> urls;

  final List<String> aliases;

  final String? details;

  final bool ignore_auto_tag;

  final int scene_count_all;

  final int image_count_all;

  final int gallery_count_all;

  final int performer_count_all;

  final int group_count_all;

  final List<Fragment$GroupRef> groups;

  final List<Fragment$StashIdFields> stash_ids;

  final Map<String, dynamic> custom_fields;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$organized = organized;
    _resultData['organized'] = l$organized;
    final l$o_counter = o_counter;
    _resultData['o_counter'] = l$o_counter;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$image_count = image_count;
    _resultData['image_count'] = l$image_count;
    final l$gallery_count = gallery_count;
    _resultData['gallery_count'] = l$gallery_count;
    final l$performer_count = performer_count;
    _resultData['performer_count'] = l$performer_count;
    final l$group_count = group_count;
    _resultData['group_count'] = l$group_count;
    final l$parent_studio = parent_studio;
    _resultData['parent_studio'] = l$parent_studio?.toJson();
    final l$child_studios = child_studios;
    _resultData['child_studios'] = l$child_studios
        .map((e) => e.toJson())
        .toList();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$urls = urls;
    _resultData['urls'] = l$urls.map((e) => e).toList();
    final l$aliases = aliases;
    _resultData['aliases'] = l$aliases.map((e) => e).toList();
    final l$details = details;
    _resultData['details'] = l$details;
    final l$ignore_auto_tag = ignore_auto_tag;
    _resultData['ignore_auto_tag'] = l$ignore_auto_tag;
    final l$scene_count_all = scene_count_all;
    _resultData['scene_count_all'] = l$scene_count_all;
    final l$image_count_all = image_count_all;
    _resultData['image_count_all'] = l$image_count_all;
    final l$gallery_count_all = gallery_count_all;
    _resultData['gallery_count_all'] = l$gallery_count_all;
    final l$performer_count_all = performer_count_all;
    _resultData['performer_count_all'] = l$performer_count_all;
    final l$group_count_all = group_count_all;
    _resultData['group_count_all'] = l$group_count_all;
    final l$groups = groups;
    _resultData['groups'] = l$groups.map((e) => e.toJson()).toList();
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
    final l$image_path = image_path;
    final l$favorite = favorite;
    final l$rating100 = rating100;
    final l$organized = organized;
    final l$o_counter = o_counter;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$scene_count = scene_count;
    final l$image_count = image_count;
    final l$gallery_count = gallery_count;
    final l$performer_count = performer_count;
    final l$group_count = group_count;
    final l$parent_studio = parent_studio;
    final l$child_studios = child_studios;
    final l$tags = tags;
    final l$$__typename = $__typename;
    final l$urls = urls;
    final l$aliases = aliases;
    final l$details = details;
    final l$ignore_auto_tag = ignore_auto_tag;
    final l$scene_count_all = scene_count_all;
    final l$image_count_all = image_count_all;
    final l$gallery_count_all = gallery_count_all;
    final l$performer_count_all = performer_count_all;
    final l$group_count_all = group_count_all;
    final l$groups = groups;
    final l$stash_ids = stash_ids;
    final l$custom_fields = custom_fields;
    return Object.hashAll([
      l$id,
      l$name,
      l$image_path,
      l$favorite,
      l$rating100,
      l$organized,
      l$o_counter,
      l$created_at,
      l$updated_at,
      l$scene_count,
      l$image_count,
      l$gallery_count,
      l$performer_count,
      l$group_count,
      l$parent_studio,
      Object.hashAll(l$child_studios.map((v) => v)),
      Object.hashAll(l$tags.map((v) => v)),
      l$$__typename,
      Object.hashAll(l$urls.map((v) => v)),
      Object.hashAll(l$aliases.map((v) => v)),
      l$details,
      l$ignore_auto_tag,
      l$scene_count_all,
      l$image_count_all,
      l$gallery_count_all,
      l$performer_count_all,
      l$group_count_all,
      Object.hashAll(l$groups.map((v) => v)),
      Object.hashAll(l$stash_ids.map((v) => v)),
      l$custom_fields,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$StudioDetail || runtimeType != other.runtimeType) {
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
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
      return false;
    }
    final l$organized = organized;
    final lOther$organized = other.organized;
    if (l$organized != lOther$organized) {
      return false;
    }
    final l$o_counter = o_counter;
    final lOther$o_counter = other.o_counter;
    if (l$o_counter != lOther$o_counter) {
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
    final l$group_count = group_count;
    final lOther$group_count = other.group_count;
    if (l$group_count != lOther$group_count) {
      return false;
    }
    final l$parent_studio = parent_studio;
    final lOther$parent_studio = other.parent_studio;
    if (l$parent_studio != lOther$parent_studio) {
      return false;
    }
    final l$child_studios = child_studios;
    final lOther$child_studios = other.child_studios;
    if (l$child_studios.length != lOther$child_studios.length) {
      return false;
    }
    for (int i = 0; i < l$child_studios.length; i++) {
      final l$child_studios$entry = l$child_studios[i];
      final lOther$child_studios$entry = lOther$child_studios[i];
      if (l$child_studios$entry != lOther$child_studios$entry) {
        return false;
      }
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
    final l$urls = urls;
    final lOther$urls = other.urls;
    if (l$urls.length != lOther$urls.length) {
      return false;
    }
    for (int i = 0; i < l$urls.length; i++) {
      final l$urls$entry = l$urls[i];
      final lOther$urls$entry = lOther$urls[i];
      if (l$urls$entry != lOther$urls$entry) {
        return false;
      }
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
    final l$details = details;
    final lOther$details = other.details;
    if (l$details != lOther$details) {
      return false;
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
    final l$group_count_all = group_count_all;
    final lOther$group_count_all = other.group_count_all;
    if (l$group_count_all != lOther$group_count_all) {
      return false;
    }
    final l$groups = groups;
    final lOther$groups = other.groups;
    if (l$groups.length != lOther$groups.length) {
      return false;
    }
    for (int i = 0; i < l$groups.length; i++) {
      final l$groups$entry = l$groups[i];
      final lOther$groups$entry = lOther$groups[i];
      if (l$groups$entry != lOther$groups$entry) {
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

extension UtilityExtension$Fragment$StudioDetail on Fragment$StudioDetail {
  CopyWith$Fragment$StudioDetail<Fragment$StudioDetail> get copyWith =>
      CopyWith$Fragment$StudioDetail(this, (i) => i);
}

abstract class CopyWith$Fragment$StudioDetail<TRes> {
  factory CopyWith$Fragment$StudioDetail(
    Fragment$StudioDetail instance,
    TRes Function(Fragment$StudioDetail) then,
  ) = _CopyWithImpl$Fragment$StudioDetail;

  factory CopyWith$Fragment$StudioDetail.stub(TRes res) =
      _CopyWithStubImpl$Fragment$StudioDetail;

  TRes call({
    String? id,
    String? name,
    String? image_path,
    bool? favorite,
    int? rating100,
    bool? organized,
    int? o_counter,
    DateTime? created_at,
    DateTime? updated_at,
    int? scene_count,
    int? image_count,
    int? gallery_count,
    int? performer_count,
    int? group_count,
    Fragment$StudioDetail$parent_studio? parent_studio,
    List<Fragment$StudioDetail$child_studios>? child_studios,
    List<Fragment$StudioDetail$tags>? tags,
    String? $__typename,
    List<String>? urls,
    List<String>? aliases,
    String? details,
    bool? ignore_auto_tag,
    int? scene_count_all,
    int? image_count_all,
    int? gallery_count_all,
    int? performer_count_all,
    int? group_count_all,
    List<Fragment$GroupRef>? groups,
    List<Fragment$StashIdFields>? stash_ids,
    Map<String, dynamic>? custom_fields,
  });
  CopyWith$Fragment$StudioDetail$parent_studio<TRes> get parent_studio;
  TRes child_studios(
    Iterable<Fragment$StudioDetail$child_studios> Function(
      Iterable<
        CopyWith$Fragment$StudioDetail$child_studios<
          Fragment$StudioDetail$child_studios
        >
      >,
    )
    _fn,
  );
  TRes tags(
    Iterable<Fragment$StudioDetail$tags> Function(
      Iterable<CopyWith$Fragment$StudioDetail$tags<Fragment$StudioDetail$tags>>,
    )
    _fn,
  );
  TRes groups(
    Iterable<Fragment$GroupRef> Function(
      Iterable<CopyWith$Fragment$GroupRef<Fragment$GroupRef>>,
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

class _CopyWithImpl$Fragment$StudioDetail<TRes>
    implements CopyWith$Fragment$StudioDetail<TRes> {
  _CopyWithImpl$Fragment$StudioDetail(this._instance, this._then);

  final Fragment$StudioDetail _instance;

  final TRes Function(Fragment$StudioDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? image_path = _undefined,
    Object? favorite = _undefined,
    Object? rating100 = _undefined,
    Object? organized = _undefined,
    Object? o_counter = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? scene_count = _undefined,
    Object? image_count = _undefined,
    Object? gallery_count = _undefined,
    Object? performer_count = _undefined,
    Object? group_count = _undefined,
    Object? parent_studio = _undefined,
    Object? child_studios = _undefined,
    Object? tags = _undefined,
    Object? $__typename = _undefined,
    Object? urls = _undefined,
    Object? aliases = _undefined,
    Object? details = _undefined,
    Object? ignore_auto_tag = _undefined,
    Object? scene_count_all = _undefined,
    Object? image_count_all = _undefined,
    Object? gallery_count_all = _undefined,
    Object? performer_count_all = _undefined,
    Object? group_count_all = _undefined,
    Object? groups = _undefined,
    Object? stash_ids = _undefined,
    Object? custom_fields = _undefined,
  }) => _then(
    Fragment$StudioDetail(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      image_path: image_path == _undefined
          ? _instance.image_path
          : (image_path as String?),
      favorite: favorite == _undefined || favorite == null
          ? _instance.favorite
          : (favorite as bool),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      organized: organized == _undefined || organized == null
          ? _instance.organized
          : (organized as bool),
      o_counter: o_counter == _undefined
          ? _instance.o_counter
          : (o_counter as int?),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      scene_count: scene_count == _undefined || scene_count == null
          ? _instance.scene_count
          : (scene_count as int),
      image_count: image_count == _undefined || image_count == null
          ? _instance.image_count
          : (image_count as int),
      gallery_count: gallery_count == _undefined || gallery_count == null
          ? _instance.gallery_count
          : (gallery_count as int),
      performer_count: performer_count == _undefined || performer_count == null
          ? _instance.performer_count
          : (performer_count as int),
      group_count: group_count == _undefined || group_count == null
          ? _instance.group_count
          : (group_count as int),
      parent_studio: parent_studio == _undefined
          ? _instance.parent_studio
          : (parent_studio as Fragment$StudioDetail$parent_studio?),
      child_studios: child_studios == _undefined || child_studios == null
          ? _instance.child_studios
          : (child_studios as List<Fragment$StudioDetail$child_studios>),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$StudioDetail$tags>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      urls: urls == _undefined || urls == null
          ? _instance.urls
          : (urls as List<String>),
      aliases: aliases == _undefined || aliases == null
          ? _instance.aliases
          : (aliases as List<String>),
      details: details == _undefined ? _instance.details : (details as String?),
      ignore_auto_tag: ignore_auto_tag == _undefined || ignore_auto_tag == null
          ? _instance.ignore_auto_tag
          : (ignore_auto_tag as bool),
      scene_count_all: scene_count_all == _undefined || scene_count_all == null
          ? _instance.scene_count_all
          : (scene_count_all as int),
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
      group_count_all: group_count_all == _undefined || group_count_all == null
          ? _instance.group_count_all
          : (group_count_all as int),
      groups: groups == _undefined || groups == null
          ? _instance.groups
          : (groups as List<Fragment$GroupRef>),
      stash_ids: stash_ids == _undefined || stash_ids == null
          ? _instance.stash_ids
          : (stash_ids as List<Fragment$StashIdFields>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
    ),
  );

  CopyWith$Fragment$StudioDetail$parent_studio<TRes> get parent_studio {
    final local$parent_studio = _instance.parent_studio;
    return local$parent_studio == null
        ? CopyWith$Fragment$StudioDetail$parent_studio.stub(_then(_instance))
        : CopyWith$Fragment$StudioDetail$parent_studio(
            local$parent_studio,
            (e) => call(parent_studio: e),
          );
  }

  TRes child_studios(
    Iterable<Fragment$StudioDetail$child_studios> Function(
      Iterable<
        CopyWith$Fragment$StudioDetail$child_studios<
          Fragment$StudioDetail$child_studios
        >
      >,
    )
    _fn,
  ) => call(
    child_studios: _fn(
      _instance.child_studios.map(
        (e) => CopyWith$Fragment$StudioDetail$child_studios(e, (i) => i),
      ),
    ).toList(),
  );

  TRes tags(
    Iterable<Fragment$StudioDetail$tags> Function(
      Iterable<CopyWith$Fragment$StudioDetail$tags<Fragment$StudioDetail$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$StudioDetail$tags(e, (i) => i),
      ),
    ).toList(),
  );

  TRes groups(
    Iterable<Fragment$GroupRef> Function(
      Iterable<CopyWith$Fragment$GroupRef<Fragment$GroupRef>>,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map((e) => CopyWith$Fragment$GroupRef(e, (i) => i)),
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

class _CopyWithStubImpl$Fragment$StudioDetail<TRes>
    implements CopyWith$Fragment$StudioDetail<TRes> {
  _CopyWithStubImpl$Fragment$StudioDetail(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? image_path,
    bool? favorite,
    int? rating100,
    bool? organized,
    int? o_counter,
    DateTime? created_at,
    DateTime? updated_at,
    int? scene_count,
    int? image_count,
    int? gallery_count,
    int? performer_count,
    int? group_count,
    Fragment$StudioDetail$parent_studio? parent_studio,
    List<Fragment$StudioDetail$child_studios>? child_studios,
    List<Fragment$StudioDetail$tags>? tags,
    String? $__typename,
    List<String>? urls,
    List<String>? aliases,
    String? details,
    bool? ignore_auto_tag,
    int? scene_count_all,
    int? image_count_all,
    int? gallery_count_all,
    int? performer_count_all,
    int? group_count_all,
    List<Fragment$GroupRef>? groups,
    List<Fragment$StashIdFields>? stash_ids,
    Map<String, dynamic>? custom_fields,
  }) => _res;

  CopyWith$Fragment$StudioDetail$parent_studio<TRes> get parent_studio =>
      CopyWith$Fragment$StudioDetail$parent_studio.stub(_res);

  child_studios(_fn) => _res;

  tags(_fn) => _res;

  groups(_fn) => _res;

  stash_ids(_fn) => _res;
}

const fragmentDefinitionStudioDetail = FragmentDefinitionNode(
  name: NameNode(value: 'StudioDetail'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Studio'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FragmentSpreadNode(
        name: NameNode(value: 'StudioCard'),
        directives: [],
      ),
      FieldNode(
        name: NameNode(value: 'urls'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'aliases'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'details'),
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
        name: NameNode(value: 'parent_studio'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'StudioRef'),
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
        name: NameNode(value: 'child_studios'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'StudioRef'),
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
        name: NameNode(value: 'tags'),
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
        name: NameNode(value: 'groups'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'GroupRef'),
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
const documentNodeFragmentStudioDetail = DocumentNode(
  definitions: [
    fragmentDefinitionStudioDetail,
    fragmentDefinitionStudioCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionTagRef,
    fragmentDefinitionGroupRef,
    fragmentDefinitionStashIdFields,
  ],
);

extension ClientExtension$Fragment$StudioDetail on graphql.GraphQLClient {
  void writeFragment$StudioDetail({
    required Fragment$StudioDetail data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'StudioDetail',
        document: documentNodeFragmentStudioDetail,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$StudioDetail? readFragment$StudioDetail({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'StudioDetail',
          document: documentNodeFragmentStudioDetail,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$StudioDetail.fromJson(result);
  }
}

class Fragment$StudioDetail$parent_studio
    implements Fragment$StudioCard$parent_studio, Fragment$StudioRef {
  Fragment$StudioDetail$parent_studio({
    required this.id,
    required this.name,
    this.$__typename = 'Studio',
    this.image_path,
  });

  factory Fragment$StudioDetail$parent_studio.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    final l$image_path = json['image_path'];
    return Fragment$StudioDetail$parent_studio(
      id: (l$id as String),
      name: (l$name as String),
      $__typename: (l$$__typename as String),
      image_path: (l$image_path as String?),
    );
  }

  final String id;

  final String name;

  final String $__typename;

  final String? image_path;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$$__typename = $__typename;
    final l$image_path = image_path;
    return Object.hashAll([l$id, l$name, l$$__typename, l$image_path]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$StudioDetail$parent_studio ||
        runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$StudioDetail$parent_studio
    on Fragment$StudioDetail$parent_studio {
  CopyWith$Fragment$StudioDetail$parent_studio<
    Fragment$StudioDetail$parent_studio
  >
  get copyWith => CopyWith$Fragment$StudioDetail$parent_studio(this, (i) => i);
}

abstract class CopyWith$Fragment$StudioDetail$parent_studio<TRes> {
  factory CopyWith$Fragment$StudioDetail$parent_studio(
    Fragment$StudioDetail$parent_studio instance,
    TRes Function(Fragment$StudioDetail$parent_studio) then,
  ) = _CopyWithImpl$Fragment$StudioDetail$parent_studio;

  factory CopyWith$Fragment$StudioDetail$parent_studio.stub(TRes res) =
      _CopyWithStubImpl$Fragment$StudioDetail$parent_studio;

  TRes call({
    String? id,
    String? name,
    String? $__typename,
    String? image_path,
  });
}

class _CopyWithImpl$Fragment$StudioDetail$parent_studio<TRes>
    implements CopyWith$Fragment$StudioDetail$parent_studio<TRes> {
  _CopyWithImpl$Fragment$StudioDetail$parent_studio(this._instance, this._then);

  final Fragment$StudioDetail$parent_studio _instance;

  final TRes Function(Fragment$StudioDetail$parent_studio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
    Object? image_path = _undefined,
  }) => _then(
    Fragment$StudioDetail$parent_studio(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      image_path: image_path == _undefined
          ? _instance.image_path
          : (image_path as String?),
    ),
  );
}

class _CopyWithStubImpl$Fragment$StudioDetail$parent_studio<TRes>
    implements CopyWith$Fragment$StudioDetail$parent_studio<TRes> {
  _CopyWithStubImpl$Fragment$StudioDetail$parent_studio(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename, String? image_path}) =>
      _res;
}

class Fragment$StudioDetail$child_studios
    implements Fragment$StudioCard$child_studios, Fragment$StudioRef {
  Fragment$StudioDetail$child_studios({
    required this.id,
    this.$__typename = 'Studio',
    required this.name,
    this.image_path,
  });

  factory Fragment$StudioDetail$child_studios.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    final l$name = json['name'];
    final l$image_path = json['image_path'];
    return Fragment$StudioDetail$child_studios(
      id: (l$id as String),
      $__typename: (l$$__typename as String),
      name: (l$name as String),
      image_path: (l$image_path as String?),
    );
  }

  final String id;

  final String $__typename;

  final String name;

  final String? image_path;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$$__typename = $__typename;
    final l$name = name;
    final l$image_path = image_path;
    return Object.hashAll([l$id, l$$__typename, l$name, l$image_path]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$StudioDetail$child_studios ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$StudioDetail$child_studios
    on Fragment$StudioDetail$child_studios {
  CopyWith$Fragment$StudioDetail$child_studios<
    Fragment$StudioDetail$child_studios
  >
  get copyWith => CopyWith$Fragment$StudioDetail$child_studios(this, (i) => i);
}

abstract class CopyWith$Fragment$StudioDetail$child_studios<TRes> {
  factory CopyWith$Fragment$StudioDetail$child_studios(
    Fragment$StudioDetail$child_studios instance,
    TRes Function(Fragment$StudioDetail$child_studios) then,
  ) = _CopyWithImpl$Fragment$StudioDetail$child_studios;

  factory CopyWith$Fragment$StudioDetail$child_studios.stub(TRes res) =
      _CopyWithStubImpl$Fragment$StudioDetail$child_studios;

  TRes call({
    String? id,
    String? $__typename,
    String? name,
    String? image_path,
  });
}

class _CopyWithImpl$Fragment$StudioDetail$child_studios<TRes>
    implements CopyWith$Fragment$StudioDetail$child_studios<TRes> {
  _CopyWithImpl$Fragment$StudioDetail$child_studios(this._instance, this._then);

  final Fragment$StudioDetail$child_studios _instance;

  final TRes Function(Fragment$StudioDetail$child_studios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? $__typename = _undefined,
    Object? name = _undefined,
    Object? image_path = _undefined,
  }) => _then(
    Fragment$StudioDetail$child_studios(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      image_path: image_path == _undefined
          ? _instance.image_path
          : (image_path as String?),
    ),
  );
}

class _CopyWithStubImpl$Fragment$StudioDetail$child_studios<TRes>
    implements CopyWith$Fragment$StudioDetail$child_studios<TRes> {
  _CopyWithStubImpl$Fragment$StudioDetail$child_studios(this._res);

  TRes _res;

  call({String? id, String? $__typename, String? name, String? image_path}) =>
      _res;
}

class Fragment$StudioDetail$tags
    implements Fragment$StudioCard$tags, Fragment$TagRef {
  Fragment$StudioDetail$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
    this.image_path,
  });

  factory Fragment$StudioDetail$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    final l$image_path = json['image_path'];
    return Fragment$StudioDetail$tags(
      id: (l$id as String),
      name: (l$name as String),
      $__typename: (l$$__typename as String),
      image_path: (l$image_path as String?),
    );
  }

  final String id;

  final String name;

  final String $__typename;

  final String? image_path;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$$__typename = $__typename;
    final l$image_path = image_path;
    return Object.hashAll([l$id, l$name, l$$__typename, l$image_path]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$StudioDetail$tags ||
        runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$StudioDetail$tags
    on Fragment$StudioDetail$tags {
  CopyWith$Fragment$StudioDetail$tags<Fragment$StudioDetail$tags>
  get copyWith => CopyWith$Fragment$StudioDetail$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$StudioDetail$tags<TRes> {
  factory CopyWith$Fragment$StudioDetail$tags(
    Fragment$StudioDetail$tags instance,
    TRes Function(Fragment$StudioDetail$tags) then,
  ) = _CopyWithImpl$Fragment$StudioDetail$tags;

  factory CopyWith$Fragment$StudioDetail$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$StudioDetail$tags;

  TRes call({
    String? id,
    String? name,
    String? $__typename,
    String? image_path,
  });
}

class _CopyWithImpl$Fragment$StudioDetail$tags<TRes>
    implements CopyWith$Fragment$StudioDetail$tags<TRes> {
  _CopyWithImpl$Fragment$StudioDetail$tags(this._instance, this._then);

  final Fragment$StudioDetail$tags _instance;

  final TRes Function(Fragment$StudioDetail$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
    Object? image_path = _undefined,
  }) => _then(
    Fragment$StudioDetail$tags(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      image_path: image_path == _undefined
          ? _instance.image_path
          : (image_path as String?),
    ),
  );
}

class _CopyWithStubImpl$Fragment$StudioDetail$tags<TRes>
    implements CopyWith$Fragment$StudioDetail$tags<TRes> {
  _CopyWithStubImpl$Fragment$StudioDetail$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename, String? image_path}) =>
      _res;
}

class Variables$Query$FindStudiosCards {
  factory Variables$Query$FindStudiosCards({
    Input$FindFilterType? filter,
    Input$StudioFilterType? studio_filter,
    List<String>? ids,
  }) => Variables$Query$FindStudiosCards._({
    if (filter != null) r'filter': filter,
    if (studio_filter != null) r'studio_filter': studio_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$FindStudiosCards._(this._$data);

  factory Variables$Query$FindStudiosCards.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('studio_filter')) {
      final l$studio_filter = data['studio_filter'];
      result$data['studio_filter'] = l$studio_filter == null
          ? null
          : Input$StudioFilterType.fromJson(
              (l$studio_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$FindStudiosCards._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$StudioFilterType? get studio_filter =>
      (_$data['studio_filter'] as Input$StudioFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('studio_filter')) {
      final l$studio_filter = studio_filter;
      result$data['studio_filter'] = l$studio_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindStudiosCards<Variables$Query$FindStudiosCards>
  get copyWith => CopyWith$Variables$Query$FindStudiosCards(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindStudiosCards ||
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
    final l$studio_filter = studio_filter;
    final lOther$studio_filter = other.studio_filter;
    if (_$data.containsKey('studio_filter') !=
        other._$data.containsKey('studio_filter')) {
      return false;
    }
    if (l$studio_filter != lOther$studio_filter) {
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
    final l$studio_filter = studio_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('studio_filter') ? l$studio_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindStudiosCards<TRes> {
  factory CopyWith$Variables$Query$FindStudiosCards(
    Variables$Query$FindStudiosCards instance,
    TRes Function(Variables$Query$FindStudiosCards) then,
  ) = _CopyWithImpl$Variables$Query$FindStudiosCards;

  factory CopyWith$Variables$Query$FindStudiosCards.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindStudiosCards;

  TRes call({
    Input$FindFilterType? filter,
    Input$StudioFilterType? studio_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$FindStudiosCards<TRes>
    implements CopyWith$Variables$Query$FindStudiosCards<TRes> {
  _CopyWithImpl$Variables$Query$FindStudiosCards(this._instance, this._then);

  final Variables$Query$FindStudiosCards _instance;

  final TRes Function(Variables$Query$FindStudiosCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? studio_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$FindStudiosCards._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (studio_filter != _undefined)
        'studio_filter': (studio_filter as Input$StudioFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindStudiosCards<TRes>
    implements CopyWith$Variables$Query$FindStudiosCards<TRes> {
  _CopyWithStubImpl$Variables$Query$FindStudiosCards(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$StudioFilterType? studio_filter,
    List<String>? ids,
  }) => _res;
}

class Query$FindStudiosCards {
  Query$FindStudiosCards({
    required this.findStudios,
    this.$__typename = 'Query',
  });

  factory Query$FindStudiosCards.fromJson(Map<String, dynamic> json) {
    final l$findStudios = json['findStudios'];
    final l$$__typename = json['__typename'];
    return Query$FindStudiosCards(
      findStudios: Query$FindStudiosCards$findStudios.fromJson(
        (l$findStudios as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindStudiosCards$findStudios findStudios;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findStudios = findStudios;
    _resultData['findStudios'] = l$findStudios.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findStudios = findStudios;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findStudios, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindStudiosCards || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findStudios = findStudios;
    final lOther$findStudios = other.findStudios;
    if (l$findStudios != lOther$findStudios) {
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

extension UtilityExtension$Query$FindStudiosCards on Query$FindStudiosCards {
  CopyWith$Query$FindStudiosCards<Query$FindStudiosCards> get copyWith =>
      CopyWith$Query$FindStudiosCards(this, (i) => i);
}

abstract class CopyWith$Query$FindStudiosCards<TRes> {
  factory CopyWith$Query$FindStudiosCards(
    Query$FindStudiosCards instance,
    TRes Function(Query$FindStudiosCards) then,
  ) = _CopyWithImpl$Query$FindStudiosCards;

  factory CopyWith$Query$FindStudiosCards.stub(TRes res) =
      _CopyWithStubImpl$Query$FindStudiosCards;

  TRes call({
    Query$FindStudiosCards$findStudios? findStudios,
    String? $__typename,
  });
  CopyWith$Query$FindStudiosCards$findStudios<TRes> get findStudios;
}

class _CopyWithImpl$Query$FindStudiosCards<TRes>
    implements CopyWith$Query$FindStudiosCards<TRes> {
  _CopyWithImpl$Query$FindStudiosCards(this._instance, this._then);

  final Query$FindStudiosCards _instance;

  final TRes Function(Query$FindStudiosCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findStudios = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindStudiosCards(
      findStudios: findStudios == _undefined || findStudios == null
          ? _instance.findStudios
          : (findStudios as Query$FindStudiosCards$findStudios),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindStudiosCards$findStudios<TRes> get findStudios {
    final local$findStudios = _instance.findStudios;
    return CopyWith$Query$FindStudiosCards$findStudios(
      local$findStudios,
      (e) => call(findStudios: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindStudiosCards<TRes>
    implements CopyWith$Query$FindStudiosCards<TRes> {
  _CopyWithStubImpl$Query$FindStudiosCards(this._res);

  TRes _res;

  call({
    Query$FindStudiosCards$findStudios? findStudios,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FindStudiosCards$findStudios<TRes> get findStudios =>
      CopyWith$Query$FindStudiosCards$findStudios.stub(_res);
}

const documentNodeQueryFindStudiosCards = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindStudiosCards'),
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
          variable: VariableNode(name: NameNode(value: 'studio_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'StudioFilterType'),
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
            name: NameNode(value: 'findStudios'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'studio_filter'),
                value: VariableNode(name: NameNode(value: 'studio_filter')),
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
                  name: NameNode(value: 'studios'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'StudioCard'),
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
    fragmentDefinitionStudioCard,
  ],
);
Query$FindStudiosCards _parserFn$Query$FindStudiosCards(
  Map<String, dynamic> data,
) => Query$FindStudiosCards.fromJson(data);
typedef OnQueryComplete$Query$FindStudiosCards = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindStudiosCards?,
);

class Options$Query$FindStudiosCards
    extends graphql.QueryOptions<Query$FindStudiosCards> {
  Options$Query$FindStudiosCards({
    String? operationName,
    Variables$Query$FindStudiosCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindStudiosCards? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindStudiosCards? onComplete,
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
                 data == null ? null : _parserFn$Query$FindStudiosCards(data),
               ),
         onError: onError,
         document: documentNodeQueryFindStudiosCards,
         parserFn: _parserFn$Query$FindStudiosCards,
       );

  final OnQueryComplete$Query$FindStudiosCards? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindStudiosCards
    extends graphql.WatchQueryOptions<Query$FindStudiosCards> {
  WatchOptions$Query$FindStudiosCards({
    String? operationName,
    Variables$Query$FindStudiosCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindStudiosCards? typedOptimisticResult,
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
         document: documentNodeQueryFindStudiosCards,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindStudiosCards,
       );
}

class FetchMoreOptions$Query$FindStudiosCards extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindStudiosCards({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindStudiosCards? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindStudiosCards,
       );
}

extension ClientExtension$Query$FindStudiosCards on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindStudiosCards>> query$FindStudiosCards([
    Options$Query$FindStudiosCards? options,
  ]) async => await this.query(options ?? Options$Query$FindStudiosCards());

  graphql.ObservableQuery<Query$FindStudiosCards> watchQuery$FindStudiosCards([
    WatchOptions$Query$FindStudiosCards? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindStudiosCards());

  void writeQuery$FindStudiosCards({
    required Query$FindStudiosCards data,
    Variables$Query$FindStudiosCards? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindStudiosCards),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindStudiosCards? readQuery$FindStudiosCards({
    Variables$Query$FindStudiosCards? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindStudiosCards,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindStudiosCards.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindStudiosCards>
useQuery$FindStudiosCards([Options$Query$FindStudiosCards? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FindStudiosCards());
graphql.ObservableQuery<Query$FindStudiosCards> useWatchQuery$FindStudiosCards([
  WatchOptions$Query$FindStudiosCards? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindStudiosCards(),
);

class Query$FindStudiosCards$Widget
    extends graphql_flutter.Query<Query$FindStudiosCards> {
  Query$FindStudiosCards$Widget({
    widgets.Key? key,
    Options$Query$FindStudiosCards? options,
    required graphql_flutter.QueryBuilder<Query$FindStudiosCards> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindStudiosCards(),
         builder: builder,
       );
}

class Query$FindStudiosCards$findStudios {
  Query$FindStudiosCards$findStudios({
    required this.studios,
    this.$__typename = 'FindStudiosResultType',
  });

  factory Query$FindStudiosCards$findStudios.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$studios = json['studios'];
    final l$$__typename = json['__typename'];
    return Query$FindStudiosCards$findStudios(
      studios: (l$studios as List<dynamic>)
          .map((e) => Fragment$StudioCard.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$StudioCard> studios;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$studios = studios;
    _resultData['studios'] = l$studios.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$studios = studios;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$studios.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindStudiosCards$findStudios ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$studios = studios;
    final lOther$studios = other.studios;
    if (l$studios.length != lOther$studios.length) {
      return false;
    }
    for (int i = 0; i < l$studios.length; i++) {
      final l$studios$entry = l$studios[i];
      final lOther$studios$entry = lOther$studios[i];
      if (l$studios$entry != lOther$studios$entry) {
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

extension UtilityExtension$Query$FindStudiosCards$findStudios
    on Query$FindStudiosCards$findStudios {
  CopyWith$Query$FindStudiosCards$findStudios<
    Query$FindStudiosCards$findStudios
  >
  get copyWith => CopyWith$Query$FindStudiosCards$findStudios(this, (i) => i);
}

abstract class CopyWith$Query$FindStudiosCards$findStudios<TRes> {
  factory CopyWith$Query$FindStudiosCards$findStudios(
    Query$FindStudiosCards$findStudios instance,
    TRes Function(Query$FindStudiosCards$findStudios) then,
  ) = _CopyWithImpl$Query$FindStudiosCards$findStudios;

  factory CopyWith$Query$FindStudiosCards$findStudios.stub(TRes res) =
      _CopyWithStubImpl$Query$FindStudiosCards$findStudios;

  TRes call({List<Fragment$StudioCard>? studios, String? $__typename});
  TRes studios(
    Iterable<Fragment$StudioCard> Function(
      Iterable<CopyWith$Fragment$StudioCard<Fragment$StudioCard>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindStudiosCards$findStudios<TRes>
    implements CopyWith$Query$FindStudiosCards$findStudios<TRes> {
  _CopyWithImpl$Query$FindStudiosCards$findStudios(this._instance, this._then);

  final Query$FindStudiosCards$findStudios _instance;

  final TRes Function(Query$FindStudiosCards$findStudios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? studios = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindStudiosCards$findStudios(
          studios: studios == _undefined || studios == null
              ? _instance.studios
              : (studios as List<Fragment$StudioCard>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes studios(
    Iterable<Fragment$StudioCard> Function(
      Iterable<CopyWith$Fragment$StudioCard<Fragment$StudioCard>>,
    )
    _fn,
  ) => call(
    studios: _fn(
      _instance.studios.map((e) => CopyWith$Fragment$StudioCard(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindStudiosCards$findStudios<TRes>
    implements CopyWith$Query$FindStudiosCards$findStudios<TRes> {
  _CopyWithStubImpl$Query$FindStudiosCards$findStudios(this._res);

  TRes _res;

  call({List<Fragment$StudioCard>? studios, String? $__typename}) => _res;

  studios(_fn) => _res;
}

class Variables$Query$CountStudios {
  factory Variables$Query$CountStudios({
    Input$FindFilterType? filter,
    Input$StudioFilterType? studio_filter,
    List<String>? ids,
  }) => Variables$Query$CountStudios._({
    if (filter != null) r'filter': filter,
    if (studio_filter != null) r'studio_filter': studio_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$CountStudios._(this._$data);

  factory Variables$Query$CountStudios.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('studio_filter')) {
      final l$studio_filter = data['studio_filter'];
      result$data['studio_filter'] = l$studio_filter == null
          ? null
          : Input$StudioFilterType.fromJson(
              (l$studio_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$CountStudios._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$StudioFilterType? get studio_filter =>
      (_$data['studio_filter'] as Input$StudioFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('studio_filter')) {
      final l$studio_filter = studio_filter;
      result$data['studio_filter'] = l$studio_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$CountStudios<Variables$Query$CountStudios>
  get copyWith => CopyWith$Variables$Query$CountStudios(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$CountStudios ||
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
    final l$studio_filter = studio_filter;
    final lOther$studio_filter = other.studio_filter;
    if (_$data.containsKey('studio_filter') !=
        other._$data.containsKey('studio_filter')) {
      return false;
    }
    if (l$studio_filter != lOther$studio_filter) {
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
    final l$studio_filter = studio_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('studio_filter') ? l$studio_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$CountStudios<TRes> {
  factory CopyWith$Variables$Query$CountStudios(
    Variables$Query$CountStudios instance,
    TRes Function(Variables$Query$CountStudios) then,
  ) = _CopyWithImpl$Variables$Query$CountStudios;

  factory CopyWith$Variables$Query$CountStudios.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$CountStudios;

  TRes call({
    Input$FindFilterType? filter,
    Input$StudioFilterType? studio_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$CountStudios<TRes>
    implements CopyWith$Variables$Query$CountStudios<TRes> {
  _CopyWithImpl$Variables$Query$CountStudios(this._instance, this._then);

  final Variables$Query$CountStudios _instance;

  final TRes Function(Variables$Query$CountStudios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? studio_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$CountStudios._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (studio_filter != _undefined)
        'studio_filter': (studio_filter as Input$StudioFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$CountStudios<TRes>
    implements CopyWith$Variables$Query$CountStudios<TRes> {
  _CopyWithStubImpl$Variables$Query$CountStudios(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$StudioFilterType? studio_filter,
    List<String>? ids,
  }) => _res;
}

class Query$CountStudios {
  Query$CountStudios({required this.findStudios, this.$__typename = 'Query'});

  factory Query$CountStudios.fromJson(Map<String, dynamic> json) {
    final l$findStudios = json['findStudios'];
    final l$$__typename = json['__typename'];
    return Query$CountStudios(
      findStudios: Query$CountStudios$findStudios.fromJson(
        (l$findStudios as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$CountStudios$findStudios findStudios;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findStudios = findStudios;
    _resultData['findStudios'] = l$findStudios.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findStudios = findStudios;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findStudios, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$CountStudios || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findStudios = findStudios;
    final lOther$findStudios = other.findStudios;
    if (l$findStudios != lOther$findStudios) {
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

extension UtilityExtension$Query$CountStudios on Query$CountStudios {
  CopyWith$Query$CountStudios<Query$CountStudios> get copyWith =>
      CopyWith$Query$CountStudios(this, (i) => i);
}

abstract class CopyWith$Query$CountStudios<TRes> {
  factory CopyWith$Query$CountStudios(
    Query$CountStudios instance,
    TRes Function(Query$CountStudios) then,
  ) = _CopyWithImpl$Query$CountStudios;

  factory CopyWith$Query$CountStudios.stub(TRes res) =
      _CopyWithStubImpl$Query$CountStudios;

  TRes call({Query$CountStudios$findStudios? findStudios, String? $__typename});
  CopyWith$Query$CountStudios$findStudios<TRes> get findStudios;
}

class _CopyWithImpl$Query$CountStudios<TRes>
    implements CopyWith$Query$CountStudios<TRes> {
  _CopyWithImpl$Query$CountStudios(this._instance, this._then);

  final Query$CountStudios _instance;

  final TRes Function(Query$CountStudios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findStudios = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$CountStudios(
      findStudios: findStudios == _undefined || findStudios == null
          ? _instance.findStudios
          : (findStudios as Query$CountStudios$findStudios),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$CountStudios$findStudios<TRes> get findStudios {
    final local$findStudios = _instance.findStudios;
    return CopyWith$Query$CountStudios$findStudios(
      local$findStudios,
      (e) => call(findStudios: e),
    );
  }
}

class _CopyWithStubImpl$Query$CountStudios<TRes>
    implements CopyWith$Query$CountStudios<TRes> {
  _CopyWithStubImpl$Query$CountStudios(this._res);

  TRes _res;

  call({Query$CountStudios$findStudios? findStudios, String? $__typename}) =>
      _res;

  CopyWith$Query$CountStudios$findStudios<TRes> get findStudios =>
      CopyWith$Query$CountStudios$findStudios.stub(_res);
}

const documentNodeQueryCountStudios = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'CountStudios'),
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
          variable: VariableNode(name: NameNode(value: 'studio_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'StudioFilterType'),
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
            name: NameNode(value: 'findStudios'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'studio_filter'),
                value: VariableNode(name: NameNode(value: 'studio_filter')),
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
Query$CountStudios _parserFn$Query$CountStudios(Map<String, dynamic> data) =>
    Query$CountStudios.fromJson(data);
typedef OnQueryComplete$Query$CountStudios = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$CountStudios?,
);

class Options$Query$CountStudios
    extends graphql.QueryOptions<Query$CountStudios> {
  Options$Query$CountStudios({
    String? operationName,
    Variables$Query$CountStudios? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountStudios? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$CountStudios? onComplete,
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
                 data == null ? null : _parserFn$Query$CountStudios(data),
               ),
         onError: onError,
         document: documentNodeQueryCountStudios,
         parserFn: _parserFn$Query$CountStudios,
       );

  final OnQueryComplete$Query$CountStudios? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$CountStudios
    extends graphql.WatchQueryOptions<Query$CountStudios> {
  WatchOptions$Query$CountStudios({
    String? operationName,
    Variables$Query$CountStudios? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountStudios? typedOptimisticResult,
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
         document: documentNodeQueryCountStudios,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$CountStudios,
       );
}

class FetchMoreOptions$Query$CountStudios extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$CountStudios({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$CountStudios? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryCountStudios,
       );
}

extension ClientExtension$Query$CountStudios on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$CountStudios>> query$CountStudios([
    Options$Query$CountStudios? options,
  ]) async => await this.query(options ?? Options$Query$CountStudios());

  graphql.ObservableQuery<Query$CountStudios> watchQuery$CountStudios([
    WatchOptions$Query$CountStudios? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$CountStudios());

  void writeQuery$CountStudios({
    required Query$CountStudios data,
    Variables$Query$CountStudios? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryCountStudios),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$CountStudios? readQuery$CountStudios({
    Variables$Query$CountStudios? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryCountStudios),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$CountStudios.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$CountStudios> useQuery$CountStudios([
  Options$Query$CountStudios? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$CountStudios());
graphql.ObservableQuery<Query$CountStudios> useWatchQuery$CountStudios([
  WatchOptions$Query$CountStudios? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$CountStudios());

class Query$CountStudios$Widget
    extends graphql_flutter.Query<Query$CountStudios> {
  Query$CountStudios$Widget({
    widgets.Key? key,
    Options$Query$CountStudios? options,
    required graphql_flutter.QueryBuilder<Query$CountStudios> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$CountStudios(),
         builder: builder,
       );
}

class Query$CountStudios$findStudios {
  Query$CountStudios$findStudios({
    required this.count,
    this.$__typename = 'FindStudiosResultType',
  });

  factory Query$CountStudios$findStudios.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$CountStudios$findStudios(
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
    if (other is! Query$CountStudios$findStudios ||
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

extension UtilityExtension$Query$CountStudios$findStudios
    on Query$CountStudios$findStudios {
  CopyWith$Query$CountStudios$findStudios<Query$CountStudios$findStudios>
  get copyWith => CopyWith$Query$CountStudios$findStudios(this, (i) => i);
}

abstract class CopyWith$Query$CountStudios$findStudios<TRes> {
  factory CopyWith$Query$CountStudios$findStudios(
    Query$CountStudios$findStudios instance,
    TRes Function(Query$CountStudios$findStudios) then,
  ) = _CopyWithImpl$Query$CountStudios$findStudios;

  factory CopyWith$Query$CountStudios$findStudios.stub(TRes res) =
      _CopyWithStubImpl$Query$CountStudios$findStudios;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$CountStudios$findStudios<TRes>
    implements CopyWith$Query$CountStudios$findStudios<TRes> {
  _CopyWithImpl$Query$CountStudios$findStudios(this._instance, this._then);

  final Query$CountStudios$findStudios _instance;

  final TRes Function(Query$CountStudios$findStudios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$CountStudios$findStudios(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$CountStudios$findStudios<TRes>
    implements CopyWith$Query$CountStudios$findStudios<TRes> {
  _CopyWithStubImpl$Query$CountStudios$findStudios(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Query$FindStudioDetail {
  factory Variables$Query$FindStudioDetail({required String id}) =>
      Variables$Query$FindStudioDetail._({r'id': id});

  Variables$Query$FindStudioDetail._(this._$data);

  factory Variables$Query$FindStudioDetail.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$FindStudioDetail._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$FindStudioDetail<Variables$Query$FindStudioDetail>
  get copyWith => CopyWith$Variables$Query$FindStudioDetail(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindStudioDetail ||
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

abstract class CopyWith$Variables$Query$FindStudioDetail<TRes> {
  factory CopyWith$Variables$Query$FindStudioDetail(
    Variables$Query$FindStudioDetail instance,
    TRes Function(Variables$Query$FindStudioDetail) then,
  ) = _CopyWithImpl$Variables$Query$FindStudioDetail;

  factory CopyWith$Variables$Query$FindStudioDetail.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindStudioDetail;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$FindStudioDetail<TRes>
    implements CopyWith$Variables$Query$FindStudioDetail<TRes> {
  _CopyWithImpl$Variables$Query$FindStudioDetail(this._instance, this._then);

  final Variables$Query$FindStudioDetail _instance;

  final TRes Function(Variables$Query$FindStudioDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$FindStudioDetail._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindStudioDetail<TRes>
    implements CopyWith$Variables$Query$FindStudioDetail<TRes> {
  _CopyWithStubImpl$Variables$Query$FindStudioDetail(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$FindStudioDetail {
  Query$FindStudioDetail({this.findStudio, this.$__typename = 'Query'});

  factory Query$FindStudioDetail.fromJson(Map<String, dynamic> json) {
    final l$findStudio = json['findStudio'];
    final l$$__typename = json['__typename'];
    return Query$FindStudioDetail(
      findStudio: l$findStudio == null
          ? null
          : Fragment$StudioDetail.fromJson(
              (l$findStudio as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$StudioDetail? findStudio;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findStudio = findStudio;
    _resultData['findStudio'] = l$findStudio?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findStudio = findStudio;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findStudio, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindStudioDetail || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findStudio = findStudio;
    final lOther$findStudio = other.findStudio;
    if (l$findStudio != lOther$findStudio) {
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

extension UtilityExtension$Query$FindStudioDetail on Query$FindStudioDetail {
  CopyWith$Query$FindStudioDetail<Query$FindStudioDetail> get copyWith =>
      CopyWith$Query$FindStudioDetail(this, (i) => i);
}

abstract class CopyWith$Query$FindStudioDetail<TRes> {
  factory CopyWith$Query$FindStudioDetail(
    Query$FindStudioDetail instance,
    TRes Function(Query$FindStudioDetail) then,
  ) = _CopyWithImpl$Query$FindStudioDetail;

  factory CopyWith$Query$FindStudioDetail.stub(TRes res) =
      _CopyWithStubImpl$Query$FindStudioDetail;

  TRes call({Fragment$StudioDetail? findStudio, String? $__typename});
  CopyWith$Fragment$StudioDetail<TRes> get findStudio;
}

class _CopyWithImpl$Query$FindStudioDetail<TRes>
    implements CopyWith$Query$FindStudioDetail<TRes> {
  _CopyWithImpl$Query$FindStudioDetail(this._instance, this._then);

  final Query$FindStudioDetail _instance;

  final TRes Function(Query$FindStudioDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findStudio = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindStudioDetail(
      findStudio: findStudio == _undefined
          ? _instance.findStudio
          : (findStudio as Fragment$StudioDetail?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$StudioDetail<TRes> get findStudio {
    final local$findStudio = _instance.findStudio;
    return local$findStudio == null
        ? CopyWith$Fragment$StudioDetail.stub(_then(_instance))
        : CopyWith$Fragment$StudioDetail(
            local$findStudio,
            (e) => call(findStudio: e),
          );
  }
}

class _CopyWithStubImpl$Query$FindStudioDetail<TRes>
    implements CopyWith$Query$FindStudioDetail<TRes> {
  _CopyWithStubImpl$Query$FindStudioDetail(this._res);

  TRes _res;

  call({Fragment$StudioDetail? findStudio, String? $__typename}) => _res;

  CopyWith$Fragment$StudioDetail<TRes> get findStudio =>
      CopyWith$Fragment$StudioDetail.stub(_res);
}

const documentNodeQueryFindStudioDetail = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindStudioDetail'),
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
            name: NameNode(value: 'findStudio'),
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
                  name: NameNode(value: 'StudioDetail'),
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
    fragmentDefinitionStudioDetail,
    fragmentDefinitionStudioCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionTagRef,
    fragmentDefinitionGroupRef,
    fragmentDefinitionStashIdFields,
  ],
);
Query$FindStudioDetail _parserFn$Query$FindStudioDetail(
  Map<String, dynamic> data,
) => Query$FindStudioDetail.fromJson(data);
typedef OnQueryComplete$Query$FindStudioDetail = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindStudioDetail?,
);

class Options$Query$FindStudioDetail
    extends graphql.QueryOptions<Query$FindStudioDetail> {
  Options$Query$FindStudioDetail({
    String? operationName,
    required Variables$Query$FindStudioDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindStudioDetail? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindStudioDetail? onComplete,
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
                 data == null ? null : _parserFn$Query$FindStudioDetail(data),
               ),
         onError: onError,
         document: documentNodeQueryFindStudioDetail,
         parserFn: _parserFn$Query$FindStudioDetail,
       );

  final OnQueryComplete$Query$FindStudioDetail? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindStudioDetail
    extends graphql.WatchQueryOptions<Query$FindStudioDetail> {
  WatchOptions$Query$FindStudioDetail({
    String? operationName,
    required Variables$Query$FindStudioDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindStudioDetail? typedOptimisticResult,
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
         document: documentNodeQueryFindStudioDetail,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindStudioDetail,
       );
}

class FetchMoreOptions$Query$FindStudioDetail extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindStudioDetail({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FindStudioDetail variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFindStudioDetail,
       );
}

extension ClientExtension$Query$FindStudioDetail on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindStudioDetail>> query$FindStudioDetail(
    Options$Query$FindStudioDetail options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$FindStudioDetail> watchQuery$FindStudioDetail(
    WatchOptions$Query$FindStudioDetail options,
  ) => this.watchQuery(options);

  void writeQuery$FindStudioDetail({
    required Query$FindStudioDetail data,
    required Variables$Query$FindStudioDetail variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindStudioDetail),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindStudioDetail? readQuery$FindStudioDetail({
    required Variables$Query$FindStudioDetail variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindStudioDetail,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindStudioDetail.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindStudioDetail>
useQuery$FindStudioDetail(Options$Query$FindStudioDetail options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$FindStudioDetail> useWatchQuery$FindStudioDetail(
  WatchOptions$Query$FindStudioDetail options,
) => graphql_flutter.useWatchQuery(options);

class Query$FindStudioDetail$Widget
    extends graphql_flutter.Query<Query$FindStudioDetail> {
  Query$FindStudioDetail$Widget({
    widgets.Key? key,
    required Options$Query$FindStudioDetail options,
    required graphql_flutter.QueryBuilder<Query$FindStudioDetail> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Mutation$StudioUpdateFavorite {
  factory Variables$Mutation$StudioUpdateFavorite({
    required String id,
    required bool favorite,
  }) => Variables$Mutation$StudioUpdateFavorite._({
    r'id': id,
    r'favorite': favorite,
  });

  Variables$Mutation$StudioUpdateFavorite._(this._$data);

  factory Variables$Mutation$StudioUpdateFavorite.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    final l$favorite = data['favorite'];
    result$data['favorite'] = (l$favorite as bool);
    return Variables$Mutation$StudioUpdateFavorite._(result$data);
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

  CopyWith$Variables$Mutation$StudioUpdateFavorite<
    Variables$Mutation$StudioUpdateFavorite
  >
  get copyWith =>
      CopyWith$Variables$Mutation$StudioUpdateFavorite(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$StudioUpdateFavorite ||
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

abstract class CopyWith$Variables$Mutation$StudioUpdateFavorite<TRes> {
  factory CopyWith$Variables$Mutation$StudioUpdateFavorite(
    Variables$Mutation$StudioUpdateFavorite instance,
    TRes Function(Variables$Mutation$StudioUpdateFavorite) then,
  ) = _CopyWithImpl$Variables$Mutation$StudioUpdateFavorite;

  factory CopyWith$Variables$Mutation$StudioUpdateFavorite.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$StudioUpdateFavorite;

  TRes call({String? id, bool? favorite});
}

class _CopyWithImpl$Variables$Mutation$StudioUpdateFavorite<TRes>
    implements CopyWith$Variables$Mutation$StudioUpdateFavorite<TRes> {
  _CopyWithImpl$Variables$Mutation$StudioUpdateFavorite(
    this._instance,
    this._then,
  );

  final Variables$Mutation$StudioUpdateFavorite _instance;

  final TRes Function(Variables$Mutation$StudioUpdateFavorite) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? favorite = _undefined}) => _then(
    Variables$Mutation$StudioUpdateFavorite._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
      if (favorite != _undefined && favorite != null)
        'favorite': (favorite as bool),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$StudioUpdateFavorite<TRes>
    implements CopyWith$Variables$Mutation$StudioUpdateFavorite<TRes> {
  _CopyWithStubImpl$Variables$Mutation$StudioUpdateFavorite(this._res);

  TRes _res;

  call({String? id, bool? favorite}) => _res;
}

class Mutation$StudioUpdateFavorite {
  Mutation$StudioUpdateFavorite({
    this.studioUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$StudioUpdateFavorite.fromJson(Map<String, dynamic> json) {
    final l$studioUpdate = json['studioUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$StudioUpdateFavorite(
      studioUpdate: l$studioUpdate == null
          ? null
          : Mutation$StudioUpdateFavorite$studioUpdate.fromJson(
              (l$studioUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$StudioUpdateFavorite$studioUpdate? studioUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$studioUpdate = studioUpdate;
    _resultData['studioUpdate'] = l$studioUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$studioUpdate = studioUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$studioUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$StudioUpdateFavorite ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$studioUpdate = studioUpdate;
    final lOther$studioUpdate = other.studioUpdate;
    if (l$studioUpdate != lOther$studioUpdate) {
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

extension UtilityExtension$Mutation$StudioUpdateFavorite
    on Mutation$StudioUpdateFavorite {
  CopyWith$Mutation$StudioUpdateFavorite<Mutation$StudioUpdateFavorite>
  get copyWith => CopyWith$Mutation$StudioUpdateFavorite(this, (i) => i);
}

abstract class CopyWith$Mutation$StudioUpdateFavorite<TRes> {
  factory CopyWith$Mutation$StudioUpdateFavorite(
    Mutation$StudioUpdateFavorite instance,
    TRes Function(Mutation$StudioUpdateFavorite) then,
  ) = _CopyWithImpl$Mutation$StudioUpdateFavorite;

  factory CopyWith$Mutation$StudioUpdateFavorite.stub(TRes res) =
      _CopyWithStubImpl$Mutation$StudioUpdateFavorite;

  TRes call({
    Mutation$StudioUpdateFavorite$studioUpdate? studioUpdate,
    String? $__typename,
  });
  CopyWith$Mutation$StudioUpdateFavorite$studioUpdate<TRes> get studioUpdate;
}

class _CopyWithImpl$Mutation$StudioUpdateFavorite<TRes>
    implements CopyWith$Mutation$StudioUpdateFavorite<TRes> {
  _CopyWithImpl$Mutation$StudioUpdateFavorite(this._instance, this._then);

  final Mutation$StudioUpdateFavorite _instance;

  final TRes Function(Mutation$StudioUpdateFavorite) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? studioUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$StudioUpdateFavorite(
      studioUpdate: studioUpdate == _undefined
          ? _instance.studioUpdate
          : (studioUpdate as Mutation$StudioUpdateFavorite$studioUpdate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$StudioUpdateFavorite$studioUpdate<TRes> get studioUpdate {
    final local$studioUpdate = _instance.studioUpdate;
    return local$studioUpdate == null
        ? CopyWith$Mutation$StudioUpdateFavorite$studioUpdate.stub(
            _then(_instance),
          )
        : CopyWith$Mutation$StudioUpdateFavorite$studioUpdate(
            local$studioUpdate,
            (e) => call(studioUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$StudioUpdateFavorite<TRes>
    implements CopyWith$Mutation$StudioUpdateFavorite<TRes> {
  _CopyWithStubImpl$Mutation$StudioUpdateFavorite(this._res);

  TRes _res;

  call({
    Mutation$StudioUpdateFavorite$studioUpdate? studioUpdate,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$StudioUpdateFavorite$studioUpdate<TRes> get studioUpdate =>
      CopyWith$Mutation$StudioUpdateFavorite$studioUpdate.stub(_res);
}

const documentNodeMutationStudioUpdateFavorite = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'StudioUpdateFavorite'),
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
            name: NameNode(value: 'studioUpdate'),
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
Mutation$StudioUpdateFavorite _parserFn$Mutation$StudioUpdateFavorite(
  Map<String, dynamic> data,
) => Mutation$StudioUpdateFavorite.fromJson(data);
typedef OnMutationCompleted$Mutation$StudioUpdateFavorite =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$StudioUpdateFavorite?,
    );

class Options$Mutation$StudioUpdateFavorite
    extends graphql.MutationOptions<Mutation$StudioUpdateFavorite> {
  Options$Mutation$StudioUpdateFavorite({
    String? operationName,
    required Variables$Mutation$StudioUpdateFavorite variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$StudioUpdateFavorite? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$StudioUpdateFavorite? onCompleted,
    graphql.OnMutationUpdate<Mutation$StudioUpdateFavorite>? update,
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
                     : _parserFn$Mutation$StudioUpdateFavorite(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationStudioUpdateFavorite,
         parserFn: _parserFn$Mutation$StudioUpdateFavorite,
       );

  final OnMutationCompleted$Mutation$StudioUpdateFavorite?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$StudioUpdateFavorite
    extends graphql.WatchQueryOptions<Mutation$StudioUpdateFavorite> {
  WatchOptions$Mutation$StudioUpdateFavorite({
    String? operationName,
    required Variables$Mutation$StudioUpdateFavorite variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$StudioUpdateFavorite? typedOptimisticResult,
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
         document: documentNodeMutationStudioUpdateFavorite,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$StudioUpdateFavorite,
       );
}

extension ClientExtension$Mutation$StudioUpdateFavorite
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$StudioUpdateFavorite>>
  mutate$StudioUpdateFavorite(
    Options$Mutation$StudioUpdateFavorite options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$StudioUpdateFavorite>
  watchMutation$StudioUpdateFavorite(
    WatchOptions$Mutation$StudioUpdateFavorite options,
  ) => this.watchMutation(options);
}

class Mutation$StudioUpdateFavorite$HookResult {
  Mutation$StudioUpdateFavorite$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$StudioUpdateFavorite runMutation;

  final graphql.QueryResult<Mutation$StudioUpdateFavorite> result;
}

Mutation$StudioUpdateFavorite$HookResult useMutation$StudioUpdateFavorite([
  WidgetOptions$Mutation$StudioUpdateFavorite? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$StudioUpdateFavorite(),
  );
  return Mutation$StudioUpdateFavorite$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$StudioUpdateFavorite>
useWatchMutation$StudioUpdateFavorite(
  WatchOptions$Mutation$StudioUpdateFavorite options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$StudioUpdateFavorite
    extends graphql.MutationOptions<Mutation$StudioUpdateFavorite> {
  WidgetOptions$Mutation$StudioUpdateFavorite({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$StudioUpdateFavorite? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$StudioUpdateFavorite? onCompleted,
    graphql.OnMutationUpdate<Mutation$StudioUpdateFavorite>? update,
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
                     : _parserFn$Mutation$StudioUpdateFavorite(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationStudioUpdateFavorite,
         parserFn: _parserFn$Mutation$StudioUpdateFavorite,
       );

  final OnMutationCompleted$Mutation$StudioUpdateFavorite?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$StudioUpdateFavorite =
    graphql.MultiSourceResult<Mutation$StudioUpdateFavorite> Function(
      Variables$Mutation$StudioUpdateFavorite, {
      Object? optimisticResult,
      Mutation$StudioUpdateFavorite? typedOptimisticResult,
    });
typedef Builder$Mutation$StudioUpdateFavorite = widgets.Widget Function(
  RunMutation$Mutation$StudioUpdateFavorite,
  graphql.QueryResult<Mutation$StudioUpdateFavorite>?,
);

class Mutation$StudioUpdateFavorite$Widget
    extends graphql_flutter.Mutation<Mutation$StudioUpdateFavorite> {
  Mutation$StudioUpdateFavorite$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$StudioUpdateFavorite? options,
    required Builder$Mutation$StudioUpdateFavorite builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$StudioUpdateFavorite(),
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

class Mutation$StudioUpdateFavorite$studioUpdate {
  Mutation$StudioUpdateFavorite$studioUpdate({
    required this.id,
    required this.favorite,
    this.$__typename = 'Studio',
  });

  factory Mutation$StudioUpdateFavorite$studioUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$favorite = json['favorite'];
    final l$$__typename = json['__typename'];
    return Mutation$StudioUpdateFavorite$studioUpdate(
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
    if (other is! Mutation$StudioUpdateFavorite$studioUpdate ||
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

extension UtilityExtension$Mutation$StudioUpdateFavorite$studioUpdate
    on Mutation$StudioUpdateFavorite$studioUpdate {
  CopyWith$Mutation$StudioUpdateFavorite$studioUpdate<
    Mutation$StudioUpdateFavorite$studioUpdate
  >
  get copyWith =>
      CopyWith$Mutation$StudioUpdateFavorite$studioUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$StudioUpdateFavorite$studioUpdate<TRes> {
  factory CopyWith$Mutation$StudioUpdateFavorite$studioUpdate(
    Mutation$StudioUpdateFavorite$studioUpdate instance,
    TRes Function(Mutation$StudioUpdateFavorite$studioUpdate) then,
  ) = _CopyWithImpl$Mutation$StudioUpdateFavorite$studioUpdate;

  factory CopyWith$Mutation$StudioUpdateFavorite$studioUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$StudioUpdateFavorite$studioUpdate;

  TRes call({String? id, bool? favorite, String? $__typename});
}

class _CopyWithImpl$Mutation$StudioUpdateFavorite$studioUpdate<TRes>
    implements CopyWith$Mutation$StudioUpdateFavorite$studioUpdate<TRes> {
  _CopyWithImpl$Mutation$StudioUpdateFavorite$studioUpdate(
    this._instance,
    this._then,
  );

  final Mutation$StudioUpdateFavorite$studioUpdate _instance;

  final TRes Function(Mutation$StudioUpdateFavorite$studioUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? favorite = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$StudioUpdateFavorite$studioUpdate(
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

class _CopyWithStubImpl$Mutation$StudioUpdateFavorite$studioUpdate<TRes>
    implements CopyWith$Mutation$StudioUpdateFavorite$studioUpdate<TRes> {
  _CopyWithStubImpl$Mutation$StudioUpdateFavorite$studioUpdate(this._res);

  TRes _res;

  call({String? id, bool? favorite, String? $__typename}) => _res;
}

class Variables$Mutation$StudioUpdateRating {
  factory Variables$Mutation$StudioUpdateRating({
    required String id,
    int? rating100,
  }) => Variables$Mutation$StudioUpdateRating._({
    r'id': id,
    if (rating100 != null) r'rating100': rating100,
  });

  Variables$Mutation$StudioUpdateRating._(this._$data);

  factory Variables$Mutation$StudioUpdateRating.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    if (data.containsKey('rating100')) {
      final l$rating100 = data['rating100'];
      result$data['rating100'] = (l$rating100 as int?);
    }
    return Variables$Mutation$StudioUpdateRating._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  int? get rating100 => (_$data['rating100'] as int?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    if (_$data.containsKey('rating100')) {
      final l$rating100 = rating100;
      result$data['rating100'] = l$rating100;
    }
    return result$data;
  }

  CopyWith$Variables$Mutation$StudioUpdateRating<
    Variables$Mutation$StudioUpdateRating
  >
  get copyWith =>
      CopyWith$Variables$Mutation$StudioUpdateRating(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$StudioUpdateRating ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (_$data.containsKey('rating100') !=
        other._$data.containsKey('rating100')) {
      return false;
    }
    if (l$rating100 != lOther$rating100) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$rating100 = rating100;
    return Object.hashAll([
      l$id,
      _$data.containsKey('rating100') ? l$rating100 : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Mutation$StudioUpdateRating<TRes> {
  factory CopyWith$Variables$Mutation$StudioUpdateRating(
    Variables$Mutation$StudioUpdateRating instance,
    TRes Function(Variables$Mutation$StudioUpdateRating) then,
  ) = _CopyWithImpl$Variables$Mutation$StudioUpdateRating;

  factory CopyWith$Variables$Mutation$StudioUpdateRating.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$StudioUpdateRating;

  TRes call({String? id, int? rating100});
}

class _CopyWithImpl$Variables$Mutation$StudioUpdateRating<TRes>
    implements CopyWith$Variables$Mutation$StudioUpdateRating<TRes> {
  _CopyWithImpl$Variables$Mutation$StudioUpdateRating(
    this._instance,
    this._then,
  );

  final Variables$Mutation$StudioUpdateRating _instance;

  final TRes Function(Variables$Mutation$StudioUpdateRating) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? rating100 = _undefined}) => _then(
    Variables$Mutation$StudioUpdateRating._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
      if (rating100 != _undefined) 'rating100': (rating100 as int?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$StudioUpdateRating<TRes>
    implements CopyWith$Variables$Mutation$StudioUpdateRating<TRes> {
  _CopyWithStubImpl$Variables$Mutation$StudioUpdateRating(this._res);

  TRes _res;

  call({String? id, int? rating100}) => _res;
}

class Mutation$StudioUpdateRating {
  Mutation$StudioUpdateRating({
    this.studioUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$StudioUpdateRating.fromJson(Map<String, dynamic> json) {
    final l$studioUpdate = json['studioUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$StudioUpdateRating(
      studioUpdate: l$studioUpdate == null
          ? null
          : Mutation$StudioUpdateRating$studioUpdate.fromJson(
              (l$studioUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$StudioUpdateRating$studioUpdate? studioUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$studioUpdate = studioUpdate;
    _resultData['studioUpdate'] = l$studioUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$studioUpdate = studioUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$studioUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$StudioUpdateRating ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$studioUpdate = studioUpdate;
    final lOther$studioUpdate = other.studioUpdate;
    if (l$studioUpdate != lOther$studioUpdate) {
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

extension UtilityExtension$Mutation$StudioUpdateRating
    on Mutation$StudioUpdateRating {
  CopyWith$Mutation$StudioUpdateRating<Mutation$StudioUpdateRating>
  get copyWith => CopyWith$Mutation$StudioUpdateRating(this, (i) => i);
}

abstract class CopyWith$Mutation$StudioUpdateRating<TRes> {
  factory CopyWith$Mutation$StudioUpdateRating(
    Mutation$StudioUpdateRating instance,
    TRes Function(Mutation$StudioUpdateRating) then,
  ) = _CopyWithImpl$Mutation$StudioUpdateRating;

  factory CopyWith$Mutation$StudioUpdateRating.stub(TRes res) =
      _CopyWithStubImpl$Mutation$StudioUpdateRating;

  TRes call({
    Mutation$StudioUpdateRating$studioUpdate? studioUpdate,
    String? $__typename,
  });
  CopyWith$Mutation$StudioUpdateRating$studioUpdate<TRes> get studioUpdate;
}

class _CopyWithImpl$Mutation$StudioUpdateRating<TRes>
    implements CopyWith$Mutation$StudioUpdateRating<TRes> {
  _CopyWithImpl$Mutation$StudioUpdateRating(this._instance, this._then);

  final Mutation$StudioUpdateRating _instance;

  final TRes Function(Mutation$StudioUpdateRating) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? studioUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$StudioUpdateRating(
      studioUpdate: studioUpdate == _undefined
          ? _instance.studioUpdate
          : (studioUpdate as Mutation$StudioUpdateRating$studioUpdate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$StudioUpdateRating$studioUpdate<TRes> get studioUpdate {
    final local$studioUpdate = _instance.studioUpdate;
    return local$studioUpdate == null
        ? CopyWith$Mutation$StudioUpdateRating$studioUpdate.stub(
            _then(_instance),
          )
        : CopyWith$Mutation$StudioUpdateRating$studioUpdate(
            local$studioUpdate,
            (e) => call(studioUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$StudioUpdateRating<TRes>
    implements CopyWith$Mutation$StudioUpdateRating<TRes> {
  _CopyWithStubImpl$Mutation$StudioUpdateRating(this._res);

  TRes _res;

  call({
    Mutation$StudioUpdateRating$studioUpdate? studioUpdate,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$StudioUpdateRating$studioUpdate<TRes> get studioUpdate =>
      CopyWith$Mutation$StudioUpdateRating$studioUpdate.stub(_res);
}

const documentNodeMutationStudioUpdateRating = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'StudioUpdateRating'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'rating100')),
          type: NamedTypeNode(name: NameNode(value: 'Int'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'studioUpdate'),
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
                      name: NameNode(value: 'rating100'),
                      value: VariableNode(name: NameNode(value: 'rating100')),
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
                  name: NameNode(value: 'rating100'),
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
Mutation$StudioUpdateRating _parserFn$Mutation$StudioUpdateRating(
  Map<String, dynamic> data,
) => Mutation$StudioUpdateRating.fromJson(data);
typedef OnMutationCompleted$Mutation$StudioUpdateRating =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$StudioUpdateRating?,
    );

class Options$Mutation$StudioUpdateRating
    extends graphql.MutationOptions<Mutation$StudioUpdateRating> {
  Options$Mutation$StudioUpdateRating({
    String? operationName,
    required Variables$Mutation$StudioUpdateRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$StudioUpdateRating? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$StudioUpdateRating? onCompleted,
    graphql.OnMutationUpdate<Mutation$StudioUpdateRating>? update,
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
                     : _parserFn$Mutation$StudioUpdateRating(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationStudioUpdateRating,
         parserFn: _parserFn$Mutation$StudioUpdateRating,
       );

  final OnMutationCompleted$Mutation$StudioUpdateRating? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$StudioUpdateRating
    extends graphql.WatchQueryOptions<Mutation$StudioUpdateRating> {
  WatchOptions$Mutation$StudioUpdateRating({
    String? operationName,
    required Variables$Mutation$StudioUpdateRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$StudioUpdateRating? typedOptimisticResult,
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
         document: documentNodeMutationStudioUpdateRating,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$StudioUpdateRating,
       );
}

extension ClientExtension$Mutation$StudioUpdateRating on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$StudioUpdateRating>>
  mutate$StudioUpdateRating(
    Options$Mutation$StudioUpdateRating options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$StudioUpdateRating>
  watchMutation$StudioUpdateRating(
    WatchOptions$Mutation$StudioUpdateRating options,
  ) => this.watchMutation(options);
}

class Mutation$StudioUpdateRating$HookResult {
  Mutation$StudioUpdateRating$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$StudioUpdateRating runMutation;

  final graphql.QueryResult<Mutation$StudioUpdateRating> result;
}

Mutation$StudioUpdateRating$HookResult useMutation$StudioUpdateRating([
  WidgetOptions$Mutation$StudioUpdateRating? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$StudioUpdateRating(),
  );
  return Mutation$StudioUpdateRating$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$StudioUpdateRating>
useWatchMutation$StudioUpdateRating(
  WatchOptions$Mutation$StudioUpdateRating options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$StudioUpdateRating
    extends graphql.MutationOptions<Mutation$StudioUpdateRating> {
  WidgetOptions$Mutation$StudioUpdateRating({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$StudioUpdateRating? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$StudioUpdateRating? onCompleted,
    graphql.OnMutationUpdate<Mutation$StudioUpdateRating>? update,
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
                     : _parserFn$Mutation$StudioUpdateRating(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationStudioUpdateRating,
         parserFn: _parserFn$Mutation$StudioUpdateRating,
       );

  final OnMutationCompleted$Mutation$StudioUpdateRating? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$StudioUpdateRating =
    graphql.MultiSourceResult<Mutation$StudioUpdateRating> Function(
      Variables$Mutation$StudioUpdateRating, {
      Object? optimisticResult,
      Mutation$StudioUpdateRating? typedOptimisticResult,
    });
typedef Builder$Mutation$StudioUpdateRating = widgets.Widget Function(
  RunMutation$Mutation$StudioUpdateRating,
  graphql.QueryResult<Mutation$StudioUpdateRating>?,
);

class Mutation$StudioUpdateRating$Widget
    extends graphql_flutter.Mutation<Mutation$StudioUpdateRating> {
  Mutation$StudioUpdateRating$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$StudioUpdateRating? options,
    required Builder$Mutation$StudioUpdateRating builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$StudioUpdateRating(),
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

class Mutation$StudioUpdateRating$studioUpdate {
  Mutation$StudioUpdateRating$studioUpdate({
    required this.id,
    this.rating100,
    this.$__typename = 'Studio',
  });

  factory Mutation$StudioUpdateRating$studioUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$rating100 = json['rating100'];
    final l$$__typename = json['__typename'];
    return Mutation$StudioUpdateRating$studioUpdate(
      id: (l$id as String),
      rating100: (l$rating100 as int?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final int? rating100;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$rating100 = rating100;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$rating100, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$StudioUpdateRating$studioUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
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

extension UtilityExtension$Mutation$StudioUpdateRating$studioUpdate
    on Mutation$StudioUpdateRating$studioUpdate {
  CopyWith$Mutation$StudioUpdateRating$studioUpdate<
    Mutation$StudioUpdateRating$studioUpdate
  >
  get copyWith =>
      CopyWith$Mutation$StudioUpdateRating$studioUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$StudioUpdateRating$studioUpdate<TRes> {
  factory CopyWith$Mutation$StudioUpdateRating$studioUpdate(
    Mutation$StudioUpdateRating$studioUpdate instance,
    TRes Function(Mutation$StudioUpdateRating$studioUpdate) then,
  ) = _CopyWithImpl$Mutation$StudioUpdateRating$studioUpdate;

  factory CopyWith$Mutation$StudioUpdateRating$studioUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$StudioUpdateRating$studioUpdate;

  TRes call({String? id, int? rating100, String? $__typename});
}

class _CopyWithImpl$Mutation$StudioUpdateRating$studioUpdate<TRes>
    implements CopyWith$Mutation$StudioUpdateRating$studioUpdate<TRes> {
  _CopyWithImpl$Mutation$StudioUpdateRating$studioUpdate(
    this._instance,
    this._then,
  );

  final Mutation$StudioUpdateRating$studioUpdate _instance;

  final TRes Function(Mutation$StudioUpdateRating$studioUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? rating100 = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$StudioUpdateRating$studioUpdate(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$StudioUpdateRating$studioUpdate<TRes>
    implements CopyWith$Mutation$StudioUpdateRating$studioUpdate<TRes> {
  _CopyWithStubImpl$Mutation$StudioUpdateRating$studioUpdate(this._res);

  TRes _res;

  call({String? id, int? rating100, String? $__typename}) => _res;
}
