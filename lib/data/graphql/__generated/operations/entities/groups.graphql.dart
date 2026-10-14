import '../../schema/types/filters.graphql.dart';
import 'common.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$GroupCard {
  Fragment$GroupCard({
    required this.id,
    required this.name,
    this.aliases,
    this.duration,
    this.date,
    this.rating100,
    this.director,
    this.front_image_path,
    this.back_image_path,
    this.o_counter,
    required this.scene_count,
    required this.performer_count,
    required this.sub_group_count,
    required this.created_at,
    required this.updated_at,
    this.studio,
    required this.tags,
    required this.containing_groups,
    this.$__typename = 'Group',
  });

  factory Fragment$GroupCard.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$aliases = json['aliases'];
    final l$duration = json['duration'];
    final l$date = json['date'];
    final l$rating100 = json['rating100'];
    final l$director = json['director'];
    final l$front_image_path = json['front_image_path'];
    final l$back_image_path = json['back_image_path'];
    final l$o_counter = json['o_counter'];
    final l$scene_count = json['scene_count'];
    final l$performer_count = json['performer_count'];
    final l$sub_group_count = json['sub_group_count'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$studio = json['studio'];
    final l$tags = json['tags'];
    final l$containing_groups = json['containing_groups'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupCard(
      id: (l$id as String),
      name: (l$name as String),
      aliases: (l$aliases as String?),
      duration: (l$duration as int?),
      date: (l$date as String?),
      rating100: (l$rating100 as int?),
      director: (l$director as String?),
      front_image_path: (l$front_image_path as String?),
      back_image_path: (l$back_image_path as String?),
      o_counter: (l$o_counter as int?),
      scene_count: (l$scene_count as int),
      performer_count: (l$performer_count as int),
      sub_group_count: (l$sub_group_count as int),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      studio: l$studio == null
          ? null
          : Fragment$StudioRef.fromJson((l$studio as Map<String, dynamic>)),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) =>
                Fragment$GroupCard$tags.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      containing_groups: (l$containing_groups as List<dynamic>)
          .map(
            (e) => Fragment$GroupCard$containing_groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? aliases;

  final int? duration;

  final String? date;

  final int? rating100;

  final String? director;

  final String? front_image_path;

  final String? back_image_path;

  final int? o_counter;

  final int scene_count;

  final int performer_count;

  final int sub_group_count;

  final DateTime created_at;

  final DateTime updated_at;

  final Fragment$StudioRef? studio;

  final List<Fragment$GroupCard$tags> tags;

  final List<Fragment$GroupCard$containing_groups> containing_groups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$aliases = aliases;
    _resultData['aliases'] = l$aliases;
    final l$duration = duration;
    _resultData['duration'] = l$duration;
    final l$date = date;
    _resultData['date'] = l$date;
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$director = director;
    _resultData['director'] = l$director;
    final l$front_image_path = front_image_path;
    _resultData['front_image_path'] = l$front_image_path;
    final l$back_image_path = back_image_path;
    _resultData['back_image_path'] = l$back_image_path;
    final l$o_counter = o_counter;
    _resultData['o_counter'] = l$o_counter;
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$performer_count = performer_count;
    _resultData['performer_count'] = l$performer_count;
    final l$sub_group_count = sub_group_count;
    _resultData['sub_group_count'] = l$sub_group_count;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$containing_groups = containing_groups;
    _resultData['containing_groups'] = l$containing_groups
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$aliases = aliases;
    final l$duration = duration;
    final l$date = date;
    final l$rating100 = rating100;
    final l$director = director;
    final l$front_image_path = front_image_path;
    final l$back_image_path = back_image_path;
    final l$o_counter = o_counter;
    final l$scene_count = scene_count;
    final l$performer_count = performer_count;
    final l$sub_group_count = sub_group_count;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$studio = studio;
    final l$tags = tags;
    final l$containing_groups = containing_groups;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$aliases,
      l$duration,
      l$date,
      l$rating100,
      l$director,
      l$front_image_path,
      l$back_image_path,
      l$o_counter,
      l$scene_count,
      l$performer_count,
      l$sub_group_count,
      l$created_at,
      l$updated_at,
      l$studio,
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$containing_groups.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GroupCard || runtimeType != other.runtimeType) {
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
    final l$aliases = aliases;
    final lOther$aliases = other.aliases;
    if (l$aliases != lOther$aliases) {
      return false;
    }
    final l$duration = duration;
    final lOther$duration = other.duration;
    if (l$duration != lOther$duration) {
      return false;
    }
    final l$date = date;
    final lOther$date = other.date;
    if (l$date != lOther$date) {
      return false;
    }
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
      return false;
    }
    final l$director = director;
    final lOther$director = other.director;
    if (l$director != lOther$director) {
      return false;
    }
    final l$front_image_path = front_image_path;
    final lOther$front_image_path = other.front_image_path;
    if (l$front_image_path != lOther$front_image_path) {
      return false;
    }
    final l$back_image_path = back_image_path;
    final lOther$back_image_path = other.back_image_path;
    if (l$back_image_path != lOther$back_image_path) {
      return false;
    }
    final l$o_counter = o_counter;
    final lOther$o_counter = other.o_counter;
    if (l$o_counter != lOther$o_counter) {
      return false;
    }
    final l$scene_count = scene_count;
    final lOther$scene_count = other.scene_count;
    if (l$scene_count != lOther$scene_count) {
      return false;
    }
    final l$performer_count = performer_count;
    final lOther$performer_count = other.performer_count;
    if (l$performer_count != lOther$performer_count) {
      return false;
    }
    final l$sub_group_count = sub_group_count;
    final lOther$sub_group_count = other.sub_group_count;
    if (l$sub_group_count != lOther$sub_group_count) {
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
    final l$studio = studio;
    final lOther$studio = other.studio;
    if (l$studio != lOther$studio) {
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
    final l$containing_groups = containing_groups;
    final lOther$containing_groups = other.containing_groups;
    if (l$containing_groups.length != lOther$containing_groups.length) {
      return false;
    }
    for (int i = 0; i < l$containing_groups.length; i++) {
      final l$containing_groups$entry = l$containing_groups[i];
      final lOther$containing_groups$entry = lOther$containing_groups[i];
      if (l$containing_groups$entry != lOther$containing_groups$entry) {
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

extension UtilityExtension$Fragment$GroupCard on Fragment$GroupCard {
  CopyWith$Fragment$GroupCard<Fragment$GroupCard> get copyWith =>
      CopyWith$Fragment$GroupCard(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupCard<TRes> {
  factory CopyWith$Fragment$GroupCard(
    Fragment$GroupCard instance,
    TRes Function(Fragment$GroupCard) then,
  ) = _CopyWithImpl$Fragment$GroupCard;

  factory CopyWith$Fragment$GroupCard.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupCard;

  TRes call({
    String? id,
    String? name,
    String? aliases,
    int? duration,
    String? date,
    int? rating100,
    String? director,
    String? front_image_path,
    String? back_image_path,
    int? o_counter,
    int? scene_count,
    int? performer_count,
    int? sub_group_count,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$StudioRef? studio,
    List<Fragment$GroupCard$tags>? tags,
    List<Fragment$GroupCard$containing_groups>? containing_groups,
    String? $__typename,
  });
  CopyWith$Fragment$StudioRef<TRes> get studio;
  TRes tags(
    Iterable<Fragment$GroupCard$tags> Function(
      Iterable<CopyWith$Fragment$GroupCard$tags<Fragment$GroupCard$tags>>,
    )
    _fn,
  );
  TRes containing_groups(
    Iterable<Fragment$GroupCard$containing_groups> Function(
      Iterable<
        CopyWith$Fragment$GroupCard$containing_groups<
          Fragment$GroupCard$containing_groups
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$GroupCard<TRes>
    implements CopyWith$Fragment$GroupCard<TRes> {
  _CopyWithImpl$Fragment$GroupCard(this._instance, this._then);

  final Fragment$GroupCard _instance;

  final TRes Function(Fragment$GroupCard) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? aliases = _undefined,
    Object? duration = _undefined,
    Object? date = _undefined,
    Object? rating100 = _undefined,
    Object? director = _undefined,
    Object? front_image_path = _undefined,
    Object? back_image_path = _undefined,
    Object? o_counter = _undefined,
    Object? scene_count = _undefined,
    Object? performer_count = _undefined,
    Object? sub_group_count = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? studio = _undefined,
    Object? tags = _undefined,
    Object? containing_groups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupCard(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      aliases: aliases == _undefined ? _instance.aliases : (aliases as String?),
      duration: duration == _undefined
          ? _instance.duration
          : (duration as int?),
      date: date == _undefined ? _instance.date : (date as String?),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      director: director == _undefined
          ? _instance.director
          : (director as String?),
      front_image_path: front_image_path == _undefined
          ? _instance.front_image_path
          : (front_image_path as String?),
      back_image_path: back_image_path == _undefined
          ? _instance.back_image_path
          : (back_image_path as String?),
      o_counter: o_counter == _undefined
          ? _instance.o_counter
          : (o_counter as int?),
      scene_count: scene_count == _undefined || scene_count == null
          ? _instance.scene_count
          : (scene_count as int),
      performer_count: performer_count == _undefined || performer_count == null
          ? _instance.performer_count
          : (performer_count as int),
      sub_group_count: sub_group_count == _undefined || sub_group_count == null
          ? _instance.sub_group_count
          : (sub_group_count as int),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$StudioRef?),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$GroupCard$tags>),
      containing_groups:
          containing_groups == _undefined || containing_groups == null
          ? _instance.containing_groups
          : (containing_groups as List<Fragment$GroupCard$containing_groups>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$StudioRef<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Fragment$StudioRef.stub(_then(_instance))
        : CopyWith$Fragment$StudioRef(local$studio, (e) => call(studio: e));
  }

  TRes tags(
    Iterable<Fragment$GroupCard$tags> Function(
      Iterable<CopyWith$Fragment$GroupCard$tags<Fragment$GroupCard$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map((e) => CopyWith$Fragment$GroupCard$tags(e, (i) => i)),
    ).toList(),
  );

  TRes containing_groups(
    Iterable<Fragment$GroupCard$containing_groups> Function(
      Iterable<
        CopyWith$Fragment$GroupCard$containing_groups<
          Fragment$GroupCard$containing_groups
        >
      >,
    )
    _fn,
  ) => call(
    containing_groups: _fn(
      _instance.containing_groups.map(
        (e) => CopyWith$Fragment$GroupCard$containing_groups(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$GroupCard<TRes>
    implements CopyWith$Fragment$GroupCard<TRes> {
  _CopyWithStubImpl$Fragment$GroupCard(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? aliases,
    int? duration,
    String? date,
    int? rating100,
    String? director,
    String? front_image_path,
    String? back_image_path,
    int? o_counter,
    int? scene_count,
    int? performer_count,
    int? sub_group_count,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$StudioRef? studio,
    List<Fragment$GroupCard$tags>? tags,
    List<Fragment$GroupCard$containing_groups>? containing_groups,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$StudioRef<TRes> get studio =>
      CopyWith$Fragment$StudioRef.stub(_res);

  tags(_fn) => _res;

  containing_groups(_fn) => _res;
}

const fragmentDefinitionGroupCard = FragmentDefinitionNode(
  name: NameNode(value: 'GroupCard'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Group'), isNonNull: false),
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
        name: NameNode(value: 'aliases'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'duration'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'date'),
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
        name: NameNode(value: 'director'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'front_image_path'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'back_image_path'),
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
        name: NameNode(value: 'scene_count'),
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
        name: NameNode(value: 'sub_group_count'),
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
        name: NameNode(value: 'studio'),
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
        name: NameNode(value: 'containing_groups'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: 'description'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'group'),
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
const documentNodeFragmentGroupCard = DocumentNode(
  definitions: [fragmentDefinitionGroupCard, fragmentDefinitionStudioRef],
);

extension ClientExtension$Fragment$GroupCard on graphql.GraphQLClient {
  void writeFragment$GroupCard({
    required Fragment$GroupCard data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'GroupCard',
        document: documentNodeFragmentGroupCard,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$GroupCard? readFragment$GroupCard({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'GroupCard',
          document: documentNodeFragmentGroupCard,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$GroupCard.fromJson(result);
  }
}

class Fragment$GroupCard$tags {
  Fragment$GroupCard$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$GroupCard$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupCard$tags(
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
    if (other is! Fragment$GroupCard$tags || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$GroupCard$tags on Fragment$GroupCard$tags {
  CopyWith$Fragment$GroupCard$tags<Fragment$GroupCard$tags> get copyWith =>
      CopyWith$Fragment$GroupCard$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupCard$tags<TRes> {
  factory CopyWith$Fragment$GroupCard$tags(
    Fragment$GroupCard$tags instance,
    TRes Function(Fragment$GroupCard$tags) then,
  ) = _CopyWithImpl$Fragment$GroupCard$tags;

  factory CopyWith$Fragment$GroupCard$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupCard$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$GroupCard$tags<TRes>
    implements CopyWith$Fragment$GroupCard$tags<TRes> {
  _CopyWithImpl$Fragment$GroupCard$tags(this._instance, this._then);

  final Fragment$GroupCard$tags _instance;

  final TRes Function(Fragment$GroupCard$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupCard$tags(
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

class _CopyWithStubImpl$Fragment$GroupCard$tags<TRes>
    implements CopyWith$Fragment$GroupCard$tags<TRes> {
  _CopyWithStubImpl$Fragment$GroupCard$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$GroupCard$containing_groups {
  Fragment$GroupCard$containing_groups({
    this.description,
    required this.group,
    this.$__typename = 'GroupDescription',
  });

  factory Fragment$GroupCard$containing_groups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$description = json['description'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupCard$containing_groups(
      description: (l$description as String?),
      group: Fragment$GroupCard$containing_groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String? description;

  final Fragment$GroupCard$containing_groups$group group;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$description = description;
    _resultData['description'] = l$description;
    final l$group = group;
    _resultData['group'] = l$group.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$description = description;
    final l$group = group;
    final l$$__typename = $__typename;
    return Object.hashAll([l$description, l$group, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GroupCard$containing_groups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$description = description;
    final lOther$description = other.description;
    if (l$description != lOther$description) {
      return false;
    }
    final l$group = group;
    final lOther$group = other.group;
    if (l$group != lOther$group) {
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

extension UtilityExtension$Fragment$GroupCard$containing_groups
    on Fragment$GroupCard$containing_groups {
  CopyWith$Fragment$GroupCard$containing_groups<
    Fragment$GroupCard$containing_groups
  >
  get copyWith => CopyWith$Fragment$GroupCard$containing_groups(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupCard$containing_groups<TRes> {
  factory CopyWith$Fragment$GroupCard$containing_groups(
    Fragment$GroupCard$containing_groups instance,
    TRes Function(Fragment$GroupCard$containing_groups) then,
  ) = _CopyWithImpl$Fragment$GroupCard$containing_groups;

  factory CopyWith$Fragment$GroupCard$containing_groups.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupCard$containing_groups;

  TRes call({
    String? description,
    Fragment$GroupCard$containing_groups$group? group,
    String? $__typename,
  });
  CopyWith$Fragment$GroupCard$containing_groups$group<TRes> get group;
}

class _CopyWithImpl$Fragment$GroupCard$containing_groups<TRes>
    implements CopyWith$Fragment$GroupCard$containing_groups<TRes> {
  _CopyWithImpl$Fragment$GroupCard$containing_groups(
    this._instance,
    this._then,
  );

  final Fragment$GroupCard$containing_groups _instance;

  final TRes Function(Fragment$GroupCard$containing_groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? description = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupCard$containing_groups(
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Fragment$GroupCard$containing_groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GroupCard$containing_groups$group<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Fragment$GroupCard$containing_groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$GroupCard$containing_groups<TRes>
    implements CopyWith$Fragment$GroupCard$containing_groups<TRes> {
  _CopyWithStubImpl$Fragment$GroupCard$containing_groups(this._res);

  TRes _res;

  call({
    String? description,
    Fragment$GroupCard$containing_groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$GroupCard$containing_groups$group<TRes> get group =>
      CopyWith$Fragment$GroupCard$containing_groups$group.stub(_res);
}

class Fragment$GroupCard$containing_groups$group {
  Fragment$GroupCard$containing_groups$group({
    required this.id,
    required this.name,
    this.$__typename = 'Group',
  });

  factory Fragment$GroupCard$containing_groups$group.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupCard$containing_groups$group(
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
    if (other is! Fragment$GroupCard$containing_groups$group ||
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

extension UtilityExtension$Fragment$GroupCard$containing_groups$group
    on Fragment$GroupCard$containing_groups$group {
  CopyWith$Fragment$GroupCard$containing_groups$group<
    Fragment$GroupCard$containing_groups$group
  >
  get copyWith =>
      CopyWith$Fragment$GroupCard$containing_groups$group(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupCard$containing_groups$group<TRes> {
  factory CopyWith$Fragment$GroupCard$containing_groups$group(
    Fragment$GroupCard$containing_groups$group instance,
    TRes Function(Fragment$GroupCard$containing_groups$group) then,
  ) = _CopyWithImpl$Fragment$GroupCard$containing_groups$group;

  factory CopyWith$Fragment$GroupCard$containing_groups$group.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupCard$containing_groups$group;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$GroupCard$containing_groups$group<TRes>
    implements CopyWith$Fragment$GroupCard$containing_groups$group<TRes> {
  _CopyWithImpl$Fragment$GroupCard$containing_groups$group(
    this._instance,
    this._then,
  );

  final Fragment$GroupCard$containing_groups$group _instance;

  final TRes Function(Fragment$GroupCard$containing_groups$group) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupCard$containing_groups$group(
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

class _CopyWithStubImpl$Fragment$GroupCard$containing_groups$group<TRes>
    implements CopyWith$Fragment$GroupCard$containing_groups$group<TRes> {
  _CopyWithStubImpl$Fragment$GroupCard$containing_groups$group(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$GroupDetail implements Fragment$GroupCard {
  Fragment$GroupDetail({
    required this.id,
    required this.name,
    this.aliases,
    this.duration,
    this.date,
    this.rating100,
    this.director,
    this.front_image_path,
    this.back_image_path,
    this.o_counter,
    required this.scene_count,
    required this.performer_count,
    required this.sub_group_count,
    required this.created_at,
    required this.updated_at,
    this.studio,
    required this.tags,
    required this.containing_groups,
    this.$__typename = 'Group',
    this.synopsis,
    required this.urls,
    required this.scene_count_all,
    required this.performer_count_all,
    required this.sub_group_count_all,
    required this.sub_groups,
    required this.custom_fields,
  });

  factory Fragment$GroupDetail.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$aliases = json['aliases'];
    final l$duration = json['duration'];
    final l$date = json['date'];
    final l$rating100 = json['rating100'];
    final l$director = json['director'];
    final l$front_image_path = json['front_image_path'];
    final l$back_image_path = json['back_image_path'];
    final l$o_counter = json['o_counter'];
    final l$scene_count = json['scene_count'];
    final l$performer_count = json['performer_count'];
    final l$sub_group_count = json['sub_group_count'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$studio = json['studio'];
    final l$tags = json['tags'];
    final l$containing_groups = json['containing_groups'];
    final l$$__typename = json['__typename'];
    final l$synopsis = json['synopsis'];
    final l$urls = json['urls'];
    final l$scene_count_all = json['scene_count_all'];
    final l$performer_count_all = json['performer_count_all'];
    final l$sub_group_count_all = json['sub_group_count_all'];
    final l$sub_groups = json['sub_groups'];
    final l$custom_fields = json['custom_fields'];
    return Fragment$GroupDetail(
      id: (l$id as String),
      name: (l$name as String),
      aliases: (l$aliases as String?),
      duration: (l$duration as int?),
      date: (l$date as String?),
      rating100: (l$rating100 as int?),
      director: (l$director as String?),
      front_image_path: (l$front_image_path as String?),
      back_image_path: (l$back_image_path as String?),
      o_counter: (l$o_counter as int?),
      scene_count: (l$scene_count as int),
      performer_count: (l$performer_count as int),
      sub_group_count: (l$sub_group_count as int),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      studio: l$studio == null
          ? null
          : Fragment$StudioRef.fromJson((l$studio as Map<String, dynamic>)),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) =>
                Fragment$GroupDetail$tags.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      containing_groups: (l$containing_groups as List<dynamic>)
          .map(
            (e) => Fragment$GroupDetail$containing_groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
      synopsis: (l$synopsis as String?),
      urls: (l$urls as List<dynamic>).map((e) => (e as String)).toList(),
      scene_count_all: (l$scene_count_all as int),
      performer_count_all: (l$performer_count_all as int),
      sub_group_count_all: (l$sub_group_count_all as int),
      sub_groups: (l$sub_groups as List<dynamic>)
          .map(
            (e) => Fragment$GroupDetail$sub_groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      custom_fields: mapFromJson(l$custom_fields),
    );
  }

  final String id;

  final String name;

  final String? aliases;

  final int? duration;

  final String? date;

  final int? rating100;

  final String? director;

  final String? front_image_path;

  final String? back_image_path;

  final int? o_counter;

  final int scene_count;

  final int performer_count;

  final int sub_group_count;

  final DateTime created_at;

  final DateTime updated_at;

  final Fragment$StudioRef? studio;

  final List<Fragment$GroupDetail$tags> tags;

  final List<Fragment$GroupDetail$containing_groups> containing_groups;

  final String $__typename;

  final String? synopsis;

  final List<String> urls;

  final int scene_count_all;

  final int performer_count_all;

  final int sub_group_count_all;

  final List<Fragment$GroupDetail$sub_groups> sub_groups;

  final Map<String, dynamic> custom_fields;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$aliases = aliases;
    _resultData['aliases'] = l$aliases;
    final l$duration = duration;
    _resultData['duration'] = l$duration;
    final l$date = date;
    _resultData['date'] = l$date;
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$director = director;
    _resultData['director'] = l$director;
    final l$front_image_path = front_image_path;
    _resultData['front_image_path'] = l$front_image_path;
    final l$back_image_path = back_image_path;
    _resultData['back_image_path'] = l$back_image_path;
    final l$o_counter = o_counter;
    _resultData['o_counter'] = l$o_counter;
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$performer_count = performer_count;
    _resultData['performer_count'] = l$performer_count;
    final l$sub_group_count = sub_group_count;
    _resultData['sub_group_count'] = l$sub_group_count;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$containing_groups = containing_groups;
    _resultData['containing_groups'] = l$containing_groups
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$synopsis = synopsis;
    _resultData['synopsis'] = l$synopsis;
    final l$urls = urls;
    _resultData['urls'] = l$urls.map((e) => e).toList();
    final l$scene_count_all = scene_count_all;
    _resultData['scene_count_all'] = l$scene_count_all;
    final l$performer_count_all = performer_count_all;
    _resultData['performer_count_all'] = l$performer_count_all;
    final l$sub_group_count_all = sub_group_count_all;
    _resultData['sub_group_count_all'] = l$sub_group_count_all;
    final l$sub_groups = sub_groups;
    _resultData['sub_groups'] = l$sub_groups.map((e) => e.toJson()).toList();
    final l$custom_fields = custom_fields;
    _resultData['custom_fields'] = mapToJson(l$custom_fields);
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$aliases = aliases;
    final l$duration = duration;
    final l$date = date;
    final l$rating100 = rating100;
    final l$director = director;
    final l$front_image_path = front_image_path;
    final l$back_image_path = back_image_path;
    final l$o_counter = o_counter;
    final l$scene_count = scene_count;
    final l$performer_count = performer_count;
    final l$sub_group_count = sub_group_count;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$studio = studio;
    final l$tags = tags;
    final l$containing_groups = containing_groups;
    final l$$__typename = $__typename;
    final l$synopsis = synopsis;
    final l$urls = urls;
    final l$scene_count_all = scene_count_all;
    final l$performer_count_all = performer_count_all;
    final l$sub_group_count_all = sub_group_count_all;
    final l$sub_groups = sub_groups;
    final l$custom_fields = custom_fields;
    return Object.hashAll([
      l$id,
      l$name,
      l$aliases,
      l$duration,
      l$date,
      l$rating100,
      l$director,
      l$front_image_path,
      l$back_image_path,
      l$o_counter,
      l$scene_count,
      l$performer_count,
      l$sub_group_count,
      l$created_at,
      l$updated_at,
      l$studio,
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$containing_groups.map((v) => v)),
      l$$__typename,
      l$synopsis,
      Object.hashAll(l$urls.map((v) => v)),
      l$scene_count_all,
      l$performer_count_all,
      l$sub_group_count_all,
      Object.hashAll(l$sub_groups.map((v) => v)),
      l$custom_fields,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GroupDetail || runtimeType != other.runtimeType) {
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
    final l$aliases = aliases;
    final lOther$aliases = other.aliases;
    if (l$aliases != lOther$aliases) {
      return false;
    }
    final l$duration = duration;
    final lOther$duration = other.duration;
    if (l$duration != lOther$duration) {
      return false;
    }
    final l$date = date;
    final lOther$date = other.date;
    if (l$date != lOther$date) {
      return false;
    }
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
      return false;
    }
    final l$director = director;
    final lOther$director = other.director;
    if (l$director != lOther$director) {
      return false;
    }
    final l$front_image_path = front_image_path;
    final lOther$front_image_path = other.front_image_path;
    if (l$front_image_path != lOther$front_image_path) {
      return false;
    }
    final l$back_image_path = back_image_path;
    final lOther$back_image_path = other.back_image_path;
    if (l$back_image_path != lOther$back_image_path) {
      return false;
    }
    final l$o_counter = o_counter;
    final lOther$o_counter = other.o_counter;
    if (l$o_counter != lOther$o_counter) {
      return false;
    }
    final l$scene_count = scene_count;
    final lOther$scene_count = other.scene_count;
    if (l$scene_count != lOther$scene_count) {
      return false;
    }
    final l$performer_count = performer_count;
    final lOther$performer_count = other.performer_count;
    if (l$performer_count != lOther$performer_count) {
      return false;
    }
    final l$sub_group_count = sub_group_count;
    final lOther$sub_group_count = other.sub_group_count;
    if (l$sub_group_count != lOther$sub_group_count) {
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
    final l$studio = studio;
    final lOther$studio = other.studio;
    if (l$studio != lOther$studio) {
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
    final l$containing_groups = containing_groups;
    final lOther$containing_groups = other.containing_groups;
    if (l$containing_groups.length != lOther$containing_groups.length) {
      return false;
    }
    for (int i = 0; i < l$containing_groups.length; i++) {
      final l$containing_groups$entry = l$containing_groups[i];
      final lOther$containing_groups$entry = lOther$containing_groups[i];
      if (l$containing_groups$entry != lOther$containing_groups$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$synopsis = synopsis;
    final lOther$synopsis = other.synopsis;
    if (l$synopsis != lOther$synopsis) {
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
    final l$scene_count_all = scene_count_all;
    final lOther$scene_count_all = other.scene_count_all;
    if (l$scene_count_all != lOther$scene_count_all) {
      return false;
    }
    final l$performer_count_all = performer_count_all;
    final lOther$performer_count_all = other.performer_count_all;
    if (l$performer_count_all != lOther$performer_count_all) {
      return false;
    }
    final l$sub_group_count_all = sub_group_count_all;
    final lOther$sub_group_count_all = other.sub_group_count_all;
    if (l$sub_group_count_all != lOther$sub_group_count_all) {
      return false;
    }
    final l$sub_groups = sub_groups;
    final lOther$sub_groups = other.sub_groups;
    if (l$sub_groups.length != lOther$sub_groups.length) {
      return false;
    }
    for (int i = 0; i < l$sub_groups.length; i++) {
      final l$sub_groups$entry = l$sub_groups[i];
      final lOther$sub_groups$entry = lOther$sub_groups[i];
      if (l$sub_groups$entry != lOther$sub_groups$entry) {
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

extension UtilityExtension$Fragment$GroupDetail on Fragment$GroupDetail {
  CopyWith$Fragment$GroupDetail<Fragment$GroupDetail> get copyWith =>
      CopyWith$Fragment$GroupDetail(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupDetail<TRes> {
  factory CopyWith$Fragment$GroupDetail(
    Fragment$GroupDetail instance,
    TRes Function(Fragment$GroupDetail) then,
  ) = _CopyWithImpl$Fragment$GroupDetail;

  factory CopyWith$Fragment$GroupDetail.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupDetail;

  TRes call({
    String? id,
    String? name,
    String? aliases,
    int? duration,
    String? date,
    int? rating100,
    String? director,
    String? front_image_path,
    String? back_image_path,
    int? o_counter,
    int? scene_count,
    int? performer_count,
    int? sub_group_count,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$StudioRef? studio,
    List<Fragment$GroupDetail$tags>? tags,
    List<Fragment$GroupDetail$containing_groups>? containing_groups,
    String? $__typename,
    String? synopsis,
    List<String>? urls,
    int? scene_count_all,
    int? performer_count_all,
    int? sub_group_count_all,
    List<Fragment$GroupDetail$sub_groups>? sub_groups,
    Map<String, dynamic>? custom_fields,
  });
  CopyWith$Fragment$StudioRef<TRes> get studio;
  TRes tags(
    Iterable<Fragment$GroupDetail$tags> Function(
      Iterable<CopyWith$Fragment$GroupDetail$tags<Fragment$GroupDetail$tags>>,
    )
    _fn,
  );
  TRes containing_groups(
    Iterable<Fragment$GroupDetail$containing_groups> Function(
      Iterable<
        CopyWith$Fragment$GroupDetail$containing_groups<
          Fragment$GroupDetail$containing_groups
        >
      >,
    )
    _fn,
  );
  TRes sub_groups(
    Iterable<Fragment$GroupDetail$sub_groups> Function(
      Iterable<
        CopyWith$Fragment$GroupDetail$sub_groups<
          Fragment$GroupDetail$sub_groups
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$GroupDetail<TRes>
    implements CopyWith$Fragment$GroupDetail<TRes> {
  _CopyWithImpl$Fragment$GroupDetail(this._instance, this._then);

  final Fragment$GroupDetail _instance;

  final TRes Function(Fragment$GroupDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? aliases = _undefined,
    Object? duration = _undefined,
    Object? date = _undefined,
    Object? rating100 = _undefined,
    Object? director = _undefined,
    Object? front_image_path = _undefined,
    Object? back_image_path = _undefined,
    Object? o_counter = _undefined,
    Object? scene_count = _undefined,
    Object? performer_count = _undefined,
    Object? sub_group_count = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? studio = _undefined,
    Object? tags = _undefined,
    Object? containing_groups = _undefined,
    Object? $__typename = _undefined,
    Object? synopsis = _undefined,
    Object? urls = _undefined,
    Object? scene_count_all = _undefined,
    Object? performer_count_all = _undefined,
    Object? sub_group_count_all = _undefined,
    Object? sub_groups = _undefined,
    Object? custom_fields = _undefined,
  }) => _then(
    Fragment$GroupDetail(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      aliases: aliases == _undefined ? _instance.aliases : (aliases as String?),
      duration: duration == _undefined
          ? _instance.duration
          : (duration as int?),
      date: date == _undefined ? _instance.date : (date as String?),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      director: director == _undefined
          ? _instance.director
          : (director as String?),
      front_image_path: front_image_path == _undefined
          ? _instance.front_image_path
          : (front_image_path as String?),
      back_image_path: back_image_path == _undefined
          ? _instance.back_image_path
          : (back_image_path as String?),
      o_counter: o_counter == _undefined
          ? _instance.o_counter
          : (o_counter as int?),
      scene_count: scene_count == _undefined || scene_count == null
          ? _instance.scene_count
          : (scene_count as int),
      performer_count: performer_count == _undefined || performer_count == null
          ? _instance.performer_count
          : (performer_count as int),
      sub_group_count: sub_group_count == _undefined || sub_group_count == null
          ? _instance.sub_group_count
          : (sub_group_count as int),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$StudioRef?),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$GroupDetail$tags>),
      containing_groups:
          containing_groups == _undefined || containing_groups == null
          ? _instance.containing_groups
          : (containing_groups as List<Fragment$GroupDetail$containing_groups>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      synopsis: synopsis == _undefined
          ? _instance.synopsis
          : (synopsis as String?),
      urls: urls == _undefined || urls == null
          ? _instance.urls
          : (urls as List<String>),
      scene_count_all: scene_count_all == _undefined || scene_count_all == null
          ? _instance.scene_count_all
          : (scene_count_all as int),
      performer_count_all:
          performer_count_all == _undefined || performer_count_all == null
          ? _instance.performer_count_all
          : (performer_count_all as int),
      sub_group_count_all:
          sub_group_count_all == _undefined || sub_group_count_all == null
          ? _instance.sub_group_count_all
          : (sub_group_count_all as int),
      sub_groups: sub_groups == _undefined || sub_groups == null
          ? _instance.sub_groups
          : (sub_groups as List<Fragment$GroupDetail$sub_groups>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
    ),
  );

  CopyWith$Fragment$StudioRef<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Fragment$StudioRef.stub(_then(_instance))
        : CopyWith$Fragment$StudioRef(local$studio, (e) => call(studio: e));
  }

  TRes tags(
    Iterable<Fragment$GroupDetail$tags> Function(
      Iterable<CopyWith$Fragment$GroupDetail$tags<Fragment$GroupDetail$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$GroupDetail$tags(e, (i) => i),
      ),
    ).toList(),
  );

  TRes containing_groups(
    Iterable<Fragment$GroupDetail$containing_groups> Function(
      Iterable<
        CopyWith$Fragment$GroupDetail$containing_groups<
          Fragment$GroupDetail$containing_groups
        >
      >,
    )
    _fn,
  ) => call(
    containing_groups: _fn(
      _instance.containing_groups.map(
        (e) => CopyWith$Fragment$GroupDetail$containing_groups(e, (i) => i),
      ),
    ).toList(),
  );

  TRes sub_groups(
    Iterable<Fragment$GroupDetail$sub_groups> Function(
      Iterable<
        CopyWith$Fragment$GroupDetail$sub_groups<
          Fragment$GroupDetail$sub_groups
        >
      >,
    )
    _fn,
  ) => call(
    sub_groups: _fn(
      _instance.sub_groups.map(
        (e) => CopyWith$Fragment$GroupDetail$sub_groups(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$GroupDetail<TRes>
    implements CopyWith$Fragment$GroupDetail<TRes> {
  _CopyWithStubImpl$Fragment$GroupDetail(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? aliases,
    int? duration,
    String? date,
    int? rating100,
    String? director,
    String? front_image_path,
    String? back_image_path,
    int? o_counter,
    int? scene_count,
    int? performer_count,
    int? sub_group_count,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$StudioRef? studio,
    List<Fragment$GroupDetail$tags>? tags,
    List<Fragment$GroupDetail$containing_groups>? containing_groups,
    String? $__typename,
    String? synopsis,
    List<String>? urls,
    int? scene_count_all,
    int? performer_count_all,
    int? sub_group_count_all,
    List<Fragment$GroupDetail$sub_groups>? sub_groups,
    Map<String, dynamic>? custom_fields,
  }) => _res;

  CopyWith$Fragment$StudioRef<TRes> get studio =>
      CopyWith$Fragment$StudioRef.stub(_res);

  tags(_fn) => _res;

  containing_groups(_fn) => _res;

  sub_groups(_fn) => _res;
}

const fragmentDefinitionGroupDetail = FragmentDefinitionNode(
  name: NameNode(value: 'GroupDetail'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Group'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FragmentSpreadNode(
        name: NameNode(value: 'GroupCard'),
        directives: [],
      ),
      FieldNode(
        name: NameNode(value: 'synopsis'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'urls'),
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
        name: NameNode(value: 'sub_group_count'),
        alias: NameNode(value: 'sub_group_count_all'),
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
        name: NameNode(value: 'containing_groups'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: 'description'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'group'),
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
        name: NameNode(value: 'sub_groups'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: 'description'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'group'),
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
const documentNodeFragmentGroupDetail = DocumentNode(
  definitions: [
    fragmentDefinitionGroupDetail,
    fragmentDefinitionGroupCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionGroupRef,
    fragmentDefinitionTagRef,
  ],
);

extension ClientExtension$Fragment$GroupDetail on graphql.GraphQLClient {
  void writeFragment$GroupDetail({
    required Fragment$GroupDetail data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'GroupDetail',
        document: documentNodeFragmentGroupDetail,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$GroupDetail? readFragment$GroupDetail({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'GroupDetail',
          document: documentNodeFragmentGroupDetail,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$GroupDetail.fromJson(result);
  }
}

class Fragment$GroupDetail$tags
    implements Fragment$GroupCard$tags, Fragment$TagRef {
  Fragment$GroupDetail$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
    this.image_path,
  });

  factory Fragment$GroupDetail$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    final l$image_path = json['image_path'];
    return Fragment$GroupDetail$tags(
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
    if (other is! Fragment$GroupDetail$tags ||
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

extension UtilityExtension$Fragment$GroupDetail$tags
    on Fragment$GroupDetail$tags {
  CopyWith$Fragment$GroupDetail$tags<Fragment$GroupDetail$tags> get copyWith =>
      CopyWith$Fragment$GroupDetail$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupDetail$tags<TRes> {
  factory CopyWith$Fragment$GroupDetail$tags(
    Fragment$GroupDetail$tags instance,
    TRes Function(Fragment$GroupDetail$tags) then,
  ) = _CopyWithImpl$Fragment$GroupDetail$tags;

  factory CopyWith$Fragment$GroupDetail$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupDetail$tags;

  TRes call({
    String? id,
    String? name,
    String? $__typename,
    String? image_path,
  });
}

class _CopyWithImpl$Fragment$GroupDetail$tags<TRes>
    implements CopyWith$Fragment$GroupDetail$tags<TRes> {
  _CopyWithImpl$Fragment$GroupDetail$tags(this._instance, this._then);

  final Fragment$GroupDetail$tags _instance;

  final TRes Function(Fragment$GroupDetail$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
    Object? image_path = _undefined,
  }) => _then(
    Fragment$GroupDetail$tags(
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

class _CopyWithStubImpl$Fragment$GroupDetail$tags<TRes>
    implements CopyWith$Fragment$GroupDetail$tags<TRes> {
  _CopyWithStubImpl$Fragment$GroupDetail$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename, String? image_path}) =>
      _res;
}

class Fragment$GroupDetail$containing_groups
    implements Fragment$GroupCard$containing_groups {
  Fragment$GroupDetail$containing_groups({
    this.description,
    required this.group,
    this.$__typename = 'GroupDescription',
  });

  factory Fragment$GroupDetail$containing_groups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$description = json['description'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupDetail$containing_groups(
      description: (l$description as String?),
      group: Fragment$GroupDetail$containing_groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String? description;

  final Fragment$GroupDetail$containing_groups$group group;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$description = description;
    _resultData['description'] = l$description;
    final l$group = group;
    _resultData['group'] = l$group.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$description = description;
    final l$group = group;
    final l$$__typename = $__typename;
    return Object.hashAll([l$description, l$group, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GroupDetail$containing_groups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$description = description;
    final lOther$description = other.description;
    if (l$description != lOther$description) {
      return false;
    }
    final l$group = group;
    final lOther$group = other.group;
    if (l$group != lOther$group) {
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

extension UtilityExtension$Fragment$GroupDetail$containing_groups
    on Fragment$GroupDetail$containing_groups {
  CopyWith$Fragment$GroupDetail$containing_groups<
    Fragment$GroupDetail$containing_groups
  >
  get copyWith =>
      CopyWith$Fragment$GroupDetail$containing_groups(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupDetail$containing_groups<TRes> {
  factory CopyWith$Fragment$GroupDetail$containing_groups(
    Fragment$GroupDetail$containing_groups instance,
    TRes Function(Fragment$GroupDetail$containing_groups) then,
  ) = _CopyWithImpl$Fragment$GroupDetail$containing_groups;

  factory CopyWith$Fragment$GroupDetail$containing_groups.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupDetail$containing_groups;

  TRes call({
    String? description,
    Fragment$GroupDetail$containing_groups$group? group,
    String? $__typename,
  });
  CopyWith$Fragment$GroupDetail$containing_groups$group<TRes> get group;
}

class _CopyWithImpl$Fragment$GroupDetail$containing_groups<TRes>
    implements CopyWith$Fragment$GroupDetail$containing_groups<TRes> {
  _CopyWithImpl$Fragment$GroupDetail$containing_groups(
    this._instance,
    this._then,
  );

  final Fragment$GroupDetail$containing_groups _instance;

  final TRes Function(Fragment$GroupDetail$containing_groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? description = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupDetail$containing_groups(
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Fragment$GroupDetail$containing_groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GroupDetail$containing_groups$group<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Fragment$GroupDetail$containing_groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$GroupDetail$containing_groups<TRes>
    implements CopyWith$Fragment$GroupDetail$containing_groups<TRes> {
  _CopyWithStubImpl$Fragment$GroupDetail$containing_groups(this._res);

  TRes _res;

  call({
    String? description,
    Fragment$GroupDetail$containing_groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$GroupDetail$containing_groups$group<TRes> get group =>
      CopyWith$Fragment$GroupDetail$containing_groups$group.stub(_res);
}

class Fragment$GroupDetail$containing_groups$group
    implements Fragment$GroupCard$containing_groups$group, Fragment$GroupRef {
  Fragment$GroupDetail$containing_groups$group({
    required this.id,
    required this.name,
    this.$__typename = 'Group',
    this.front_image_path,
  });

  factory Fragment$GroupDetail$containing_groups$group.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    final l$front_image_path = json['front_image_path'];
    return Fragment$GroupDetail$containing_groups$group(
      id: (l$id as String),
      name: (l$name as String),
      $__typename: (l$$__typename as String),
      front_image_path: (l$front_image_path as String?),
    );
  }

  final String id;

  final String name;

  final String $__typename;

  final String? front_image_path;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$front_image_path = front_image_path;
    _resultData['front_image_path'] = l$front_image_path;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$$__typename = $__typename;
    final l$front_image_path = front_image_path;
    return Object.hashAll([l$id, l$name, l$$__typename, l$front_image_path]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GroupDetail$containing_groups$group ||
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
    final l$front_image_path = front_image_path;
    final lOther$front_image_path = other.front_image_path;
    if (l$front_image_path != lOther$front_image_path) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GroupDetail$containing_groups$group
    on Fragment$GroupDetail$containing_groups$group {
  CopyWith$Fragment$GroupDetail$containing_groups$group<
    Fragment$GroupDetail$containing_groups$group
  >
  get copyWith =>
      CopyWith$Fragment$GroupDetail$containing_groups$group(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupDetail$containing_groups$group<TRes> {
  factory CopyWith$Fragment$GroupDetail$containing_groups$group(
    Fragment$GroupDetail$containing_groups$group instance,
    TRes Function(Fragment$GroupDetail$containing_groups$group) then,
  ) = _CopyWithImpl$Fragment$GroupDetail$containing_groups$group;

  factory CopyWith$Fragment$GroupDetail$containing_groups$group.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupDetail$containing_groups$group;

  TRes call({
    String? id,
    String? name,
    String? $__typename,
    String? front_image_path,
  });
}

class _CopyWithImpl$Fragment$GroupDetail$containing_groups$group<TRes>
    implements CopyWith$Fragment$GroupDetail$containing_groups$group<TRes> {
  _CopyWithImpl$Fragment$GroupDetail$containing_groups$group(
    this._instance,
    this._then,
  );

  final Fragment$GroupDetail$containing_groups$group _instance;

  final TRes Function(Fragment$GroupDetail$containing_groups$group) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
    Object? front_image_path = _undefined,
  }) => _then(
    Fragment$GroupDetail$containing_groups$group(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      front_image_path: front_image_path == _undefined
          ? _instance.front_image_path
          : (front_image_path as String?),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GroupDetail$containing_groups$group<TRes>
    implements CopyWith$Fragment$GroupDetail$containing_groups$group<TRes> {
  _CopyWithStubImpl$Fragment$GroupDetail$containing_groups$group(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? $__typename,
    String? front_image_path,
  }) => _res;
}

class Fragment$GroupDetail$sub_groups {
  Fragment$GroupDetail$sub_groups({
    this.description,
    required this.group,
    this.$__typename = 'GroupDescription',
  });

  factory Fragment$GroupDetail$sub_groups.fromJson(Map<String, dynamic> json) {
    final l$description = json['description'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupDetail$sub_groups(
      description: (l$description as String?),
      group: Fragment$GroupRef.fromJson((l$group as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final String? description;

  final Fragment$GroupRef group;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$description = description;
    _resultData['description'] = l$description;
    final l$group = group;
    _resultData['group'] = l$group.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$description = description;
    final l$group = group;
    final l$$__typename = $__typename;
    return Object.hashAll([l$description, l$group, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GroupDetail$sub_groups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$description = description;
    final lOther$description = other.description;
    if (l$description != lOther$description) {
      return false;
    }
    final l$group = group;
    final lOther$group = other.group;
    if (l$group != lOther$group) {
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

extension UtilityExtension$Fragment$GroupDetail$sub_groups
    on Fragment$GroupDetail$sub_groups {
  CopyWith$Fragment$GroupDetail$sub_groups<Fragment$GroupDetail$sub_groups>
  get copyWith => CopyWith$Fragment$GroupDetail$sub_groups(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupDetail$sub_groups<TRes> {
  factory CopyWith$Fragment$GroupDetail$sub_groups(
    Fragment$GroupDetail$sub_groups instance,
    TRes Function(Fragment$GroupDetail$sub_groups) then,
  ) = _CopyWithImpl$Fragment$GroupDetail$sub_groups;

  factory CopyWith$Fragment$GroupDetail$sub_groups.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupDetail$sub_groups;

  TRes call({
    String? description,
    Fragment$GroupRef? group,
    String? $__typename,
  });
  CopyWith$Fragment$GroupRef<TRes> get group;
}

class _CopyWithImpl$Fragment$GroupDetail$sub_groups<TRes>
    implements CopyWith$Fragment$GroupDetail$sub_groups<TRes> {
  _CopyWithImpl$Fragment$GroupDetail$sub_groups(this._instance, this._then);

  final Fragment$GroupDetail$sub_groups _instance;

  final TRes Function(Fragment$GroupDetail$sub_groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? description = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupDetail$sub_groups(
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Fragment$GroupRef),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GroupRef<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Fragment$GroupRef(local$group, (e) => call(group: e));
  }
}

class _CopyWithStubImpl$Fragment$GroupDetail$sub_groups<TRes>
    implements CopyWith$Fragment$GroupDetail$sub_groups<TRes> {
  _CopyWithStubImpl$Fragment$GroupDetail$sub_groups(this._res);

  TRes _res;

  call({String? description, Fragment$GroupRef? group, String? $__typename}) =>
      _res;

  CopyWith$Fragment$GroupRef<TRes> get group =>
      CopyWith$Fragment$GroupRef.stub(_res);
}

class Variables$Query$FindGroupsCards {
  factory Variables$Query$FindGroupsCards({
    Input$FindFilterType? filter,
    Input$GroupFilterType? group_filter,
    List<String>? ids,
  }) => Variables$Query$FindGroupsCards._({
    if (filter != null) r'filter': filter,
    if (group_filter != null) r'group_filter': group_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$FindGroupsCards._(this._$data);

  factory Variables$Query$FindGroupsCards.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('group_filter')) {
      final l$group_filter = data['group_filter'];
      result$data['group_filter'] = l$group_filter == null
          ? null
          : Input$GroupFilterType.fromJson(
              (l$group_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$FindGroupsCards._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$GroupFilterType? get group_filter =>
      (_$data['group_filter'] as Input$GroupFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('group_filter')) {
      final l$group_filter = group_filter;
      result$data['group_filter'] = l$group_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindGroupsCards<Variables$Query$FindGroupsCards>
  get copyWith => CopyWith$Variables$Query$FindGroupsCards(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindGroupsCards ||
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
    final l$group_filter = group_filter;
    final lOther$group_filter = other.group_filter;
    if (_$data.containsKey('group_filter') !=
        other._$data.containsKey('group_filter')) {
      return false;
    }
    if (l$group_filter != lOther$group_filter) {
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
    final l$group_filter = group_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('group_filter') ? l$group_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindGroupsCards<TRes> {
  factory CopyWith$Variables$Query$FindGroupsCards(
    Variables$Query$FindGroupsCards instance,
    TRes Function(Variables$Query$FindGroupsCards) then,
  ) = _CopyWithImpl$Variables$Query$FindGroupsCards;

  factory CopyWith$Variables$Query$FindGroupsCards.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindGroupsCards;

  TRes call({
    Input$FindFilterType? filter,
    Input$GroupFilterType? group_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$FindGroupsCards<TRes>
    implements CopyWith$Variables$Query$FindGroupsCards<TRes> {
  _CopyWithImpl$Variables$Query$FindGroupsCards(this._instance, this._then);

  final Variables$Query$FindGroupsCards _instance;

  final TRes Function(Variables$Query$FindGroupsCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? group_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$FindGroupsCards._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (group_filter != _undefined)
        'group_filter': (group_filter as Input$GroupFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindGroupsCards<TRes>
    implements CopyWith$Variables$Query$FindGroupsCards<TRes> {
  _CopyWithStubImpl$Variables$Query$FindGroupsCards(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$GroupFilterType? group_filter,
    List<String>? ids,
  }) => _res;
}

class Query$FindGroupsCards {
  Query$FindGroupsCards({required this.findGroups, this.$__typename = 'Query'});

  factory Query$FindGroupsCards.fromJson(Map<String, dynamic> json) {
    final l$findGroups = json['findGroups'];
    final l$$__typename = json['__typename'];
    return Query$FindGroupsCards(
      findGroups: Query$FindGroupsCards$findGroups.fromJson(
        (l$findGroups as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindGroupsCards$findGroups findGroups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGroups = findGroups;
    _resultData['findGroups'] = l$findGroups.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGroups = findGroups;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGroups, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindGroupsCards || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGroups = findGroups;
    final lOther$findGroups = other.findGroups;
    if (l$findGroups != lOther$findGroups) {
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

extension UtilityExtension$Query$FindGroupsCards on Query$FindGroupsCards {
  CopyWith$Query$FindGroupsCards<Query$FindGroupsCards> get copyWith =>
      CopyWith$Query$FindGroupsCards(this, (i) => i);
}

abstract class CopyWith$Query$FindGroupsCards<TRes> {
  factory CopyWith$Query$FindGroupsCards(
    Query$FindGroupsCards instance,
    TRes Function(Query$FindGroupsCards) then,
  ) = _CopyWithImpl$Query$FindGroupsCards;

  factory CopyWith$Query$FindGroupsCards.stub(TRes res) =
      _CopyWithStubImpl$Query$FindGroupsCards;

  TRes call({
    Query$FindGroupsCards$findGroups? findGroups,
    String? $__typename,
  });
  CopyWith$Query$FindGroupsCards$findGroups<TRes> get findGroups;
}

class _CopyWithImpl$Query$FindGroupsCards<TRes>
    implements CopyWith$Query$FindGroupsCards<TRes> {
  _CopyWithImpl$Query$FindGroupsCards(this._instance, this._then);

  final Query$FindGroupsCards _instance;

  final TRes Function(Query$FindGroupsCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGroups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindGroupsCards(
      findGroups: findGroups == _undefined || findGroups == null
          ? _instance.findGroups
          : (findGroups as Query$FindGroupsCards$findGroups),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindGroupsCards$findGroups<TRes> get findGroups {
    final local$findGroups = _instance.findGroups;
    return CopyWith$Query$FindGroupsCards$findGroups(
      local$findGroups,
      (e) => call(findGroups: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindGroupsCards<TRes>
    implements CopyWith$Query$FindGroupsCards<TRes> {
  _CopyWithStubImpl$Query$FindGroupsCards(this._res);

  TRes _res;

  call({Query$FindGroupsCards$findGroups? findGroups, String? $__typename}) =>
      _res;

  CopyWith$Query$FindGroupsCards$findGroups<TRes> get findGroups =>
      CopyWith$Query$FindGroupsCards$findGroups.stub(_res);
}

const documentNodeQueryFindGroupsCards = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindGroupsCards'),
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
          variable: VariableNode(name: NameNode(value: 'group_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'GroupFilterType'),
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
            name: NameNode(value: 'findGroups'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'group_filter'),
                value: VariableNode(name: NameNode(value: 'group_filter')),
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
                  name: NameNode(value: 'groups'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'GroupCard'),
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
    fragmentDefinitionGroupCard,
    fragmentDefinitionStudioRef,
  ],
);
Query$FindGroupsCards _parserFn$Query$FindGroupsCards(
  Map<String, dynamic> data,
) => Query$FindGroupsCards.fromJson(data);
typedef OnQueryComplete$Query$FindGroupsCards = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindGroupsCards?,
);

class Options$Query$FindGroupsCards
    extends graphql.QueryOptions<Query$FindGroupsCards> {
  Options$Query$FindGroupsCards({
    String? operationName,
    Variables$Query$FindGroupsCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindGroupsCards? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindGroupsCards? onComplete,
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
                 data == null ? null : _parserFn$Query$FindGroupsCards(data),
               ),
         onError: onError,
         document: documentNodeQueryFindGroupsCards,
         parserFn: _parserFn$Query$FindGroupsCards,
       );

  final OnQueryComplete$Query$FindGroupsCards? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindGroupsCards
    extends graphql.WatchQueryOptions<Query$FindGroupsCards> {
  WatchOptions$Query$FindGroupsCards({
    String? operationName,
    Variables$Query$FindGroupsCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindGroupsCards? typedOptimisticResult,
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
         document: documentNodeQueryFindGroupsCards,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindGroupsCards,
       );
}

class FetchMoreOptions$Query$FindGroupsCards extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindGroupsCards({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindGroupsCards? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindGroupsCards,
       );
}

extension ClientExtension$Query$FindGroupsCards on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindGroupsCards>> query$FindGroupsCards([
    Options$Query$FindGroupsCards? options,
  ]) async => await this.query(options ?? Options$Query$FindGroupsCards());

  graphql.ObservableQuery<Query$FindGroupsCards> watchQuery$FindGroupsCards([
    WatchOptions$Query$FindGroupsCards? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindGroupsCards());

  void writeQuery$FindGroupsCards({
    required Query$FindGroupsCards data,
    Variables$Query$FindGroupsCards? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindGroupsCards),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindGroupsCards? readQuery$FindGroupsCards({
    Variables$Query$FindGroupsCards? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindGroupsCards,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindGroupsCards.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindGroupsCards>
useQuery$FindGroupsCards([Options$Query$FindGroupsCards? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FindGroupsCards());
graphql.ObservableQuery<Query$FindGroupsCards> useWatchQuery$FindGroupsCards([
  WatchOptions$Query$FindGroupsCards? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindGroupsCards(),
);

class Query$FindGroupsCards$Widget
    extends graphql_flutter.Query<Query$FindGroupsCards> {
  Query$FindGroupsCards$Widget({
    widgets.Key? key,
    Options$Query$FindGroupsCards? options,
    required graphql_flutter.QueryBuilder<Query$FindGroupsCards> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindGroupsCards(),
         builder: builder,
       );
}

class Query$FindGroupsCards$findGroups {
  Query$FindGroupsCards$findGroups({
    required this.groups,
    this.$__typename = 'FindGroupsResultType',
  });

  factory Query$FindGroupsCards$findGroups.fromJson(Map<String, dynamic> json) {
    final l$groups = json['groups'];
    final l$$__typename = json['__typename'];
    return Query$FindGroupsCards$findGroups(
      groups: (l$groups as List<dynamic>)
          .map((e) => Fragment$GroupCard.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$GroupCard> groups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$groups = groups;
    _resultData['groups'] = l$groups.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$groups = groups;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$groups.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindGroupsCards$findGroups ||
        runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindGroupsCards$findGroups
    on Query$FindGroupsCards$findGroups {
  CopyWith$Query$FindGroupsCards$findGroups<Query$FindGroupsCards$findGroups>
  get copyWith => CopyWith$Query$FindGroupsCards$findGroups(this, (i) => i);
}

abstract class CopyWith$Query$FindGroupsCards$findGroups<TRes> {
  factory CopyWith$Query$FindGroupsCards$findGroups(
    Query$FindGroupsCards$findGroups instance,
    TRes Function(Query$FindGroupsCards$findGroups) then,
  ) = _CopyWithImpl$Query$FindGroupsCards$findGroups;

  factory CopyWith$Query$FindGroupsCards$findGroups.stub(TRes res) =
      _CopyWithStubImpl$Query$FindGroupsCards$findGroups;

  TRes call({List<Fragment$GroupCard>? groups, String? $__typename});
  TRes groups(
    Iterable<Fragment$GroupCard> Function(
      Iterable<CopyWith$Fragment$GroupCard<Fragment$GroupCard>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindGroupsCards$findGroups<TRes>
    implements CopyWith$Query$FindGroupsCards$findGroups<TRes> {
  _CopyWithImpl$Query$FindGroupsCards$findGroups(this._instance, this._then);

  final Query$FindGroupsCards$findGroups _instance;

  final TRes Function(Query$FindGroupsCards$findGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? groups = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindGroupsCards$findGroups(
          groups: groups == _undefined || groups == null
              ? _instance.groups
              : (groups as List<Fragment$GroupCard>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes groups(
    Iterable<Fragment$GroupCard> Function(
      Iterable<CopyWith$Fragment$GroupCard<Fragment$GroupCard>>,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map((e) => CopyWith$Fragment$GroupCard(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindGroupsCards$findGroups<TRes>
    implements CopyWith$Query$FindGroupsCards$findGroups<TRes> {
  _CopyWithStubImpl$Query$FindGroupsCards$findGroups(this._res);

  TRes _res;

  call({List<Fragment$GroupCard>? groups, String? $__typename}) => _res;

  groups(_fn) => _res;
}

class Variables$Query$CountGroups {
  factory Variables$Query$CountGroups({
    Input$FindFilterType? filter,
    Input$GroupFilterType? group_filter,
    List<String>? ids,
  }) => Variables$Query$CountGroups._({
    if (filter != null) r'filter': filter,
    if (group_filter != null) r'group_filter': group_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$CountGroups._(this._$data);

  factory Variables$Query$CountGroups.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('group_filter')) {
      final l$group_filter = data['group_filter'];
      result$data['group_filter'] = l$group_filter == null
          ? null
          : Input$GroupFilterType.fromJson(
              (l$group_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$CountGroups._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$GroupFilterType? get group_filter =>
      (_$data['group_filter'] as Input$GroupFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('group_filter')) {
      final l$group_filter = group_filter;
      result$data['group_filter'] = l$group_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$CountGroups<Variables$Query$CountGroups>
  get copyWith => CopyWith$Variables$Query$CountGroups(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$CountGroups ||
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
    final l$group_filter = group_filter;
    final lOther$group_filter = other.group_filter;
    if (_$data.containsKey('group_filter') !=
        other._$data.containsKey('group_filter')) {
      return false;
    }
    if (l$group_filter != lOther$group_filter) {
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
    final l$group_filter = group_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('group_filter') ? l$group_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$CountGroups<TRes> {
  factory CopyWith$Variables$Query$CountGroups(
    Variables$Query$CountGroups instance,
    TRes Function(Variables$Query$CountGroups) then,
  ) = _CopyWithImpl$Variables$Query$CountGroups;

  factory CopyWith$Variables$Query$CountGroups.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$CountGroups;

  TRes call({
    Input$FindFilterType? filter,
    Input$GroupFilterType? group_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$CountGroups<TRes>
    implements CopyWith$Variables$Query$CountGroups<TRes> {
  _CopyWithImpl$Variables$Query$CountGroups(this._instance, this._then);

  final Variables$Query$CountGroups _instance;

  final TRes Function(Variables$Query$CountGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? group_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$CountGroups._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (group_filter != _undefined)
        'group_filter': (group_filter as Input$GroupFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$CountGroups<TRes>
    implements CopyWith$Variables$Query$CountGroups<TRes> {
  _CopyWithStubImpl$Variables$Query$CountGroups(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$GroupFilterType? group_filter,
    List<String>? ids,
  }) => _res;
}

class Query$CountGroups {
  Query$CountGroups({required this.findGroups, this.$__typename = 'Query'});

  factory Query$CountGroups.fromJson(Map<String, dynamic> json) {
    final l$findGroups = json['findGroups'];
    final l$$__typename = json['__typename'];
    return Query$CountGroups(
      findGroups: Query$CountGroups$findGroups.fromJson(
        (l$findGroups as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$CountGroups$findGroups findGroups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGroups = findGroups;
    _resultData['findGroups'] = l$findGroups.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGroups = findGroups;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGroups, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$CountGroups || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGroups = findGroups;
    final lOther$findGroups = other.findGroups;
    if (l$findGroups != lOther$findGroups) {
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

extension UtilityExtension$Query$CountGroups on Query$CountGroups {
  CopyWith$Query$CountGroups<Query$CountGroups> get copyWith =>
      CopyWith$Query$CountGroups(this, (i) => i);
}

abstract class CopyWith$Query$CountGroups<TRes> {
  factory CopyWith$Query$CountGroups(
    Query$CountGroups instance,
    TRes Function(Query$CountGroups) then,
  ) = _CopyWithImpl$Query$CountGroups;

  factory CopyWith$Query$CountGroups.stub(TRes res) =
      _CopyWithStubImpl$Query$CountGroups;

  TRes call({Query$CountGroups$findGroups? findGroups, String? $__typename});
  CopyWith$Query$CountGroups$findGroups<TRes> get findGroups;
}

class _CopyWithImpl$Query$CountGroups<TRes>
    implements CopyWith$Query$CountGroups<TRes> {
  _CopyWithImpl$Query$CountGroups(this._instance, this._then);

  final Query$CountGroups _instance;

  final TRes Function(Query$CountGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGroups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$CountGroups(
      findGroups: findGroups == _undefined || findGroups == null
          ? _instance.findGroups
          : (findGroups as Query$CountGroups$findGroups),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$CountGroups$findGroups<TRes> get findGroups {
    final local$findGroups = _instance.findGroups;
    return CopyWith$Query$CountGroups$findGroups(
      local$findGroups,
      (e) => call(findGroups: e),
    );
  }
}

class _CopyWithStubImpl$Query$CountGroups<TRes>
    implements CopyWith$Query$CountGroups<TRes> {
  _CopyWithStubImpl$Query$CountGroups(this._res);

  TRes _res;

  call({Query$CountGroups$findGroups? findGroups, String? $__typename}) => _res;

  CopyWith$Query$CountGroups$findGroups<TRes> get findGroups =>
      CopyWith$Query$CountGroups$findGroups.stub(_res);
}

const documentNodeQueryCountGroups = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'CountGroups'),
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
          variable: VariableNode(name: NameNode(value: 'group_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'GroupFilterType'),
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
            name: NameNode(value: 'findGroups'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'group_filter'),
                value: VariableNode(name: NameNode(value: 'group_filter')),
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
Query$CountGroups _parserFn$Query$CountGroups(Map<String, dynamic> data) =>
    Query$CountGroups.fromJson(data);
typedef OnQueryComplete$Query$CountGroups = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$CountGroups?,
);

class Options$Query$CountGroups
    extends graphql.QueryOptions<Query$CountGroups> {
  Options$Query$CountGroups({
    String? operationName,
    Variables$Query$CountGroups? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountGroups? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$CountGroups? onComplete,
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
                 data == null ? null : _parserFn$Query$CountGroups(data),
               ),
         onError: onError,
         document: documentNodeQueryCountGroups,
         parserFn: _parserFn$Query$CountGroups,
       );

  final OnQueryComplete$Query$CountGroups? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$CountGroups
    extends graphql.WatchQueryOptions<Query$CountGroups> {
  WatchOptions$Query$CountGroups({
    String? operationName,
    Variables$Query$CountGroups? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountGroups? typedOptimisticResult,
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
         document: documentNodeQueryCountGroups,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$CountGroups,
       );
}

class FetchMoreOptions$Query$CountGroups extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$CountGroups({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$CountGroups? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryCountGroups,
       );
}

extension ClientExtension$Query$CountGroups on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$CountGroups>> query$CountGroups([
    Options$Query$CountGroups? options,
  ]) async => await this.query(options ?? Options$Query$CountGroups());

  graphql.ObservableQuery<Query$CountGroups> watchQuery$CountGroups([
    WatchOptions$Query$CountGroups? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$CountGroups());

  void writeQuery$CountGroups({
    required Query$CountGroups data,
    Variables$Query$CountGroups? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryCountGroups),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$CountGroups? readQuery$CountGroups({
    Variables$Query$CountGroups? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryCountGroups),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$CountGroups.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$CountGroups> useQuery$CountGroups([
  Options$Query$CountGroups? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$CountGroups());
graphql.ObservableQuery<Query$CountGroups> useWatchQuery$CountGroups([
  WatchOptions$Query$CountGroups? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$CountGroups());

class Query$CountGroups$Widget
    extends graphql_flutter.Query<Query$CountGroups> {
  Query$CountGroups$Widget({
    widgets.Key? key,
    Options$Query$CountGroups? options,
    required graphql_flutter.QueryBuilder<Query$CountGroups> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$CountGroups(),
         builder: builder,
       );
}

class Query$CountGroups$findGroups {
  Query$CountGroups$findGroups({
    required this.count,
    this.$__typename = 'FindGroupsResultType',
  });

  factory Query$CountGroups$findGroups.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$CountGroups$findGroups(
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
    if (other is! Query$CountGroups$findGroups ||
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

extension UtilityExtension$Query$CountGroups$findGroups
    on Query$CountGroups$findGroups {
  CopyWith$Query$CountGroups$findGroups<Query$CountGroups$findGroups>
  get copyWith => CopyWith$Query$CountGroups$findGroups(this, (i) => i);
}

abstract class CopyWith$Query$CountGroups$findGroups<TRes> {
  factory CopyWith$Query$CountGroups$findGroups(
    Query$CountGroups$findGroups instance,
    TRes Function(Query$CountGroups$findGroups) then,
  ) = _CopyWithImpl$Query$CountGroups$findGroups;

  factory CopyWith$Query$CountGroups$findGroups.stub(TRes res) =
      _CopyWithStubImpl$Query$CountGroups$findGroups;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$CountGroups$findGroups<TRes>
    implements CopyWith$Query$CountGroups$findGroups<TRes> {
  _CopyWithImpl$Query$CountGroups$findGroups(this._instance, this._then);

  final Query$CountGroups$findGroups _instance;

  final TRes Function(Query$CountGroups$findGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$CountGroups$findGroups(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$CountGroups$findGroups<TRes>
    implements CopyWith$Query$CountGroups$findGroups<TRes> {
  _CopyWithStubImpl$Query$CountGroups$findGroups(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Query$FindGroupDetail {
  factory Variables$Query$FindGroupDetail({required String id}) =>
      Variables$Query$FindGroupDetail._({r'id': id});

  Variables$Query$FindGroupDetail._(this._$data);

  factory Variables$Query$FindGroupDetail.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$FindGroupDetail._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$FindGroupDetail<Variables$Query$FindGroupDetail>
  get copyWith => CopyWith$Variables$Query$FindGroupDetail(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindGroupDetail ||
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

abstract class CopyWith$Variables$Query$FindGroupDetail<TRes> {
  factory CopyWith$Variables$Query$FindGroupDetail(
    Variables$Query$FindGroupDetail instance,
    TRes Function(Variables$Query$FindGroupDetail) then,
  ) = _CopyWithImpl$Variables$Query$FindGroupDetail;

  factory CopyWith$Variables$Query$FindGroupDetail.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindGroupDetail;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$FindGroupDetail<TRes>
    implements CopyWith$Variables$Query$FindGroupDetail<TRes> {
  _CopyWithImpl$Variables$Query$FindGroupDetail(this._instance, this._then);

  final Variables$Query$FindGroupDetail _instance;

  final TRes Function(Variables$Query$FindGroupDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$FindGroupDetail._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindGroupDetail<TRes>
    implements CopyWith$Variables$Query$FindGroupDetail<TRes> {
  _CopyWithStubImpl$Variables$Query$FindGroupDetail(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$FindGroupDetail {
  Query$FindGroupDetail({this.findGroup, this.$__typename = 'Query'});

  factory Query$FindGroupDetail.fromJson(Map<String, dynamic> json) {
    final l$findGroup = json['findGroup'];
    final l$$__typename = json['__typename'];
    return Query$FindGroupDetail(
      findGroup: l$findGroup == null
          ? null
          : Fragment$GroupDetail.fromJson(
              (l$findGroup as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$GroupDetail? findGroup;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGroup = findGroup;
    _resultData['findGroup'] = l$findGroup?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGroup = findGroup;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGroup, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindGroupDetail || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGroup = findGroup;
    final lOther$findGroup = other.findGroup;
    if (l$findGroup != lOther$findGroup) {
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

extension UtilityExtension$Query$FindGroupDetail on Query$FindGroupDetail {
  CopyWith$Query$FindGroupDetail<Query$FindGroupDetail> get copyWith =>
      CopyWith$Query$FindGroupDetail(this, (i) => i);
}

abstract class CopyWith$Query$FindGroupDetail<TRes> {
  factory CopyWith$Query$FindGroupDetail(
    Query$FindGroupDetail instance,
    TRes Function(Query$FindGroupDetail) then,
  ) = _CopyWithImpl$Query$FindGroupDetail;

  factory CopyWith$Query$FindGroupDetail.stub(TRes res) =
      _CopyWithStubImpl$Query$FindGroupDetail;

  TRes call({Fragment$GroupDetail? findGroup, String? $__typename});
  CopyWith$Fragment$GroupDetail<TRes> get findGroup;
}

class _CopyWithImpl$Query$FindGroupDetail<TRes>
    implements CopyWith$Query$FindGroupDetail<TRes> {
  _CopyWithImpl$Query$FindGroupDetail(this._instance, this._then);

  final Query$FindGroupDetail _instance;

  final TRes Function(Query$FindGroupDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGroup = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindGroupDetail(
      findGroup: findGroup == _undefined
          ? _instance.findGroup
          : (findGroup as Fragment$GroupDetail?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GroupDetail<TRes> get findGroup {
    final local$findGroup = _instance.findGroup;
    return local$findGroup == null
        ? CopyWith$Fragment$GroupDetail.stub(_then(_instance))
        : CopyWith$Fragment$GroupDetail(
            local$findGroup,
            (e) => call(findGroup: e),
          );
  }
}

class _CopyWithStubImpl$Query$FindGroupDetail<TRes>
    implements CopyWith$Query$FindGroupDetail<TRes> {
  _CopyWithStubImpl$Query$FindGroupDetail(this._res);

  TRes _res;

  call({Fragment$GroupDetail? findGroup, String? $__typename}) => _res;

  CopyWith$Fragment$GroupDetail<TRes> get findGroup =>
      CopyWith$Fragment$GroupDetail.stub(_res);
}

const documentNodeQueryFindGroupDetail = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindGroupDetail'),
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
            name: NameNode(value: 'findGroup'),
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
                  name: NameNode(value: 'GroupDetail'),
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
    fragmentDefinitionGroupDetail,
    fragmentDefinitionGroupCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionGroupRef,
    fragmentDefinitionTagRef,
  ],
);
Query$FindGroupDetail _parserFn$Query$FindGroupDetail(
  Map<String, dynamic> data,
) => Query$FindGroupDetail.fromJson(data);
typedef OnQueryComplete$Query$FindGroupDetail = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindGroupDetail?,
);

class Options$Query$FindGroupDetail
    extends graphql.QueryOptions<Query$FindGroupDetail> {
  Options$Query$FindGroupDetail({
    String? operationName,
    required Variables$Query$FindGroupDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindGroupDetail? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindGroupDetail? onComplete,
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
                 data == null ? null : _parserFn$Query$FindGroupDetail(data),
               ),
         onError: onError,
         document: documentNodeQueryFindGroupDetail,
         parserFn: _parserFn$Query$FindGroupDetail,
       );

  final OnQueryComplete$Query$FindGroupDetail? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindGroupDetail
    extends graphql.WatchQueryOptions<Query$FindGroupDetail> {
  WatchOptions$Query$FindGroupDetail({
    String? operationName,
    required Variables$Query$FindGroupDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindGroupDetail? typedOptimisticResult,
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
         document: documentNodeQueryFindGroupDetail,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindGroupDetail,
       );
}

class FetchMoreOptions$Query$FindGroupDetail extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindGroupDetail({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FindGroupDetail variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFindGroupDetail,
       );
}

extension ClientExtension$Query$FindGroupDetail on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindGroupDetail>> query$FindGroupDetail(
    Options$Query$FindGroupDetail options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$FindGroupDetail> watchQuery$FindGroupDetail(
    WatchOptions$Query$FindGroupDetail options,
  ) => this.watchQuery(options);

  void writeQuery$FindGroupDetail({
    required Query$FindGroupDetail data,
    required Variables$Query$FindGroupDetail variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindGroupDetail),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindGroupDetail? readQuery$FindGroupDetail({
    required Variables$Query$FindGroupDetail variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindGroupDetail,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindGroupDetail.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindGroupDetail> useQuery$FindGroupDetail(
  Options$Query$FindGroupDetail options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$FindGroupDetail> useWatchQuery$FindGroupDetail(
  WatchOptions$Query$FindGroupDetail options,
) => graphql_flutter.useWatchQuery(options);

class Query$FindGroupDetail$Widget
    extends graphql_flutter.Query<Query$FindGroupDetail> {
  Query$FindGroupDetail$Widget({
    widgets.Key? key,
    required Options$Query$FindGroupDetail options,
    required graphql_flutter.QueryBuilder<Query$FindGroupDetail> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Mutation$GroupUpdateRating {
  factory Variables$Mutation$GroupUpdateRating({
    required String id,
    int? rating100,
  }) => Variables$Mutation$GroupUpdateRating._({
    r'id': id,
    if (rating100 != null) r'rating100': rating100,
  });

  Variables$Mutation$GroupUpdateRating._(this._$data);

  factory Variables$Mutation$GroupUpdateRating.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    if (data.containsKey('rating100')) {
      final l$rating100 = data['rating100'];
      result$data['rating100'] = (l$rating100 as int?);
    }
    return Variables$Mutation$GroupUpdateRating._(result$data);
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

  CopyWith$Variables$Mutation$GroupUpdateRating<
    Variables$Mutation$GroupUpdateRating
  >
  get copyWith => CopyWith$Variables$Mutation$GroupUpdateRating(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$GroupUpdateRating ||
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

abstract class CopyWith$Variables$Mutation$GroupUpdateRating<TRes> {
  factory CopyWith$Variables$Mutation$GroupUpdateRating(
    Variables$Mutation$GroupUpdateRating instance,
    TRes Function(Variables$Mutation$GroupUpdateRating) then,
  ) = _CopyWithImpl$Variables$Mutation$GroupUpdateRating;

  factory CopyWith$Variables$Mutation$GroupUpdateRating.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$GroupUpdateRating;

  TRes call({String? id, int? rating100});
}

class _CopyWithImpl$Variables$Mutation$GroupUpdateRating<TRes>
    implements CopyWith$Variables$Mutation$GroupUpdateRating<TRes> {
  _CopyWithImpl$Variables$Mutation$GroupUpdateRating(
    this._instance,
    this._then,
  );

  final Variables$Mutation$GroupUpdateRating _instance;

  final TRes Function(Variables$Mutation$GroupUpdateRating) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? rating100 = _undefined}) => _then(
    Variables$Mutation$GroupUpdateRating._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
      if (rating100 != _undefined) 'rating100': (rating100 as int?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$GroupUpdateRating<TRes>
    implements CopyWith$Variables$Mutation$GroupUpdateRating<TRes> {
  _CopyWithStubImpl$Variables$Mutation$GroupUpdateRating(this._res);

  TRes _res;

  call({String? id, int? rating100}) => _res;
}

class Mutation$GroupUpdateRating {
  Mutation$GroupUpdateRating({this.groupUpdate, this.$__typename = 'Mutation'});

  factory Mutation$GroupUpdateRating.fromJson(Map<String, dynamic> json) {
    final l$groupUpdate = json['groupUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$GroupUpdateRating(
      groupUpdate: l$groupUpdate == null
          ? null
          : Mutation$GroupUpdateRating$groupUpdate.fromJson(
              (l$groupUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$GroupUpdateRating$groupUpdate? groupUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$groupUpdate = groupUpdate;
    _resultData['groupUpdate'] = l$groupUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$groupUpdate = groupUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$groupUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GroupUpdateRating ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$groupUpdate = groupUpdate;
    final lOther$groupUpdate = other.groupUpdate;
    if (l$groupUpdate != lOther$groupUpdate) {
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

extension UtilityExtension$Mutation$GroupUpdateRating
    on Mutation$GroupUpdateRating {
  CopyWith$Mutation$GroupUpdateRating<Mutation$GroupUpdateRating>
  get copyWith => CopyWith$Mutation$GroupUpdateRating(this, (i) => i);
}

abstract class CopyWith$Mutation$GroupUpdateRating<TRes> {
  factory CopyWith$Mutation$GroupUpdateRating(
    Mutation$GroupUpdateRating instance,
    TRes Function(Mutation$GroupUpdateRating) then,
  ) = _CopyWithImpl$Mutation$GroupUpdateRating;

  factory CopyWith$Mutation$GroupUpdateRating.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GroupUpdateRating;

  TRes call({
    Mutation$GroupUpdateRating$groupUpdate? groupUpdate,
    String? $__typename,
  });
  CopyWith$Mutation$GroupUpdateRating$groupUpdate<TRes> get groupUpdate;
}

class _CopyWithImpl$Mutation$GroupUpdateRating<TRes>
    implements CopyWith$Mutation$GroupUpdateRating<TRes> {
  _CopyWithImpl$Mutation$GroupUpdateRating(this._instance, this._then);

  final Mutation$GroupUpdateRating _instance;

  final TRes Function(Mutation$GroupUpdateRating) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? groupUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GroupUpdateRating(
      groupUpdate: groupUpdate == _undefined
          ? _instance.groupUpdate
          : (groupUpdate as Mutation$GroupUpdateRating$groupUpdate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$GroupUpdateRating$groupUpdate<TRes> get groupUpdate {
    final local$groupUpdate = _instance.groupUpdate;
    return local$groupUpdate == null
        ? CopyWith$Mutation$GroupUpdateRating$groupUpdate.stub(_then(_instance))
        : CopyWith$Mutation$GroupUpdateRating$groupUpdate(
            local$groupUpdate,
            (e) => call(groupUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$GroupUpdateRating<TRes>
    implements CopyWith$Mutation$GroupUpdateRating<TRes> {
  _CopyWithStubImpl$Mutation$GroupUpdateRating(this._res);

  TRes _res;

  call({
    Mutation$GroupUpdateRating$groupUpdate? groupUpdate,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$GroupUpdateRating$groupUpdate<TRes> get groupUpdate =>
      CopyWith$Mutation$GroupUpdateRating$groupUpdate.stub(_res);
}

const documentNodeMutationGroupUpdateRating = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GroupUpdateRating'),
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
            name: NameNode(value: 'groupUpdate'),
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
Mutation$GroupUpdateRating _parserFn$Mutation$GroupUpdateRating(
  Map<String, dynamic> data,
) => Mutation$GroupUpdateRating.fromJson(data);
typedef OnMutationCompleted$Mutation$GroupUpdateRating =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$GroupUpdateRating?);

class Options$Mutation$GroupUpdateRating
    extends graphql.MutationOptions<Mutation$GroupUpdateRating> {
  Options$Mutation$GroupUpdateRating({
    String? operationName,
    required Variables$Mutation$GroupUpdateRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GroupUpdateRating? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GroupUpdateRating? onCompleted,
    graphql.OnMutationUpdate<Mutation$GroupUpdateRating>? update,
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
                     : _parserFn$Mutation$GroupUpdateRating(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGroupUpdateRating,
         parserFn: _parserFn$Mutation$GroupUpdateRating,
       );

  final OnMutationCompleted$Mutation$GroupUpdateRating? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GroupUpdateRating
    extends graphql.WatchQueryOptions<Mutation$GroupUpdateRating> {
  WatchOptions$Mutation$GroupUpdateRating({
    String? operationName,
    required Variables$Mutation$GroupUpdateRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GroupUpdateRating? typedOptimisticResult,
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
         document: documentNodeMutationGroupUpdateRating,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GroupUpdateRating,
       );
}

extension ClientExtension$Mutation$GroupUpdateRating on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GroupUpdateRating>>
  mutate$GroupUpdateRating(Options$Mutation$GroupUpdateRating options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$GroupUpdateRating>
  watchMutation$GroupUpdateRating(
    WatchOptions$Mutation$GroupUpdateRating options,
  ) => this.watchMutation(options);
}

class Mutation$GroupUpdateRating$HookResult {
  Mutation$GroupUpdateRating$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$GroupUpdateRating runMutation;

  final graphql.QueryResult<Mutation$GroupUpdateRating> result;
}

Mutation$GroupUpdateRating$HookResult useMutation$GroupUpdateRating([
  WidgetOptions$Mutation$GroupUpdateRating? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$GroupUpdateRating(),
  );
  return Mutation$GroupUpdateRating$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$GroupUpdateRating>
useWatchMutation$GroupUpdateRating(
  WatchOptions$Mutation$GroupUpdateRating options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$GroupUpdateRating
    extends graphql.MutationOptions<Mutation$GroupUpdateRating> {
  WidgetOptions$Mutation$GroupUpdateRating({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GroupUpdateRating? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GroupUpdateRating? onCompleted,
    graphql.OnMutationUpdate<Mutation$GroupUpdateRating>? update,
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
                     : _parserFn$Mutation$GroupUpdateRating(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGroupUpdateRating,
         parserFn: _parserFn$Mutation$GroupUpdateRating,
       );

  final OnMutationCompleted$Mutation$GroupUpdateRating? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$GroupUpdateRating =
    graphql.MultiSourceResult<Mutation$GroupUpdateRating> Function(
      Variables$Mutation$GroupUpdateRating, {
      Object? optimisticResult,
      Mutation$GroupUpdateRating? typedOptimisticResult,
    });
typedef Builder$Mutation$GroupUpdateRating = widgets.Widget Function(
  RunMutation$Mutation$GroupUpdateRating,
  graphql.QueryResult<Mutation$GroupUpdateRating>?,
);

class Mutation$GroupUpdateRating$Widget
    extends graphql_flutter.Mutation<Mutation$GroupUpdateRating> {
  Mutation$GroupUpdateRating$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$GroupUpdateRating? options,
    required Builder$Mutation$GroupUpdateRating builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$GroupUpdateRating(),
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

class Mutation$GroupUpdateRating$groupUpdate {
  Mutation$GroupUpdateRating$groupUpdate({
    required this.id,
    this.rating100,
    this.$__typename = 'Group',
  });

  factory Mutation$GroupUpdateRating$groupUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$rating100 = json['rating100'];
    final l$$__typename = json['__typename'];
    return Mutation$GroupUpdateRating$groupUpdate(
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
    if (other is! Mutation$GroupUpdateRating$groupUpdate ||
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

extension UtilityExtension$Mutation$GroupUpdateRating$groupUpdate
    on Mutation$GroupUpdateRating$groupUpdate {
  CopyWith$Mutation$GroupUpdateRating$groupUpdate<
    Mutation$GroupUpdateRating$groupUpdate
  >
  get copyWith =>
      CopyWith$Mutation$GroupUpdateRating$groupUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$GroupUpdateRating$groupUpdate<TRes> {
  factory CopyWith$Mutation$GroupUpdateRating$groupUpdate(
    Mutation$GroupUpdateRating$groupUpdate instance,
    TRes Function(Mutation$GroupUpdateRating$groupUpdate) then,
  ) = _CopyWithImpl$Mutation$GroupUpdateRating$groupUpdate;

  factory CopyWith$Mutation$GroupUpdateRating$groupUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GroupUpdateRating$groupUpdate;

  TRes call({String? id, int? rating100, String? $__typename});
}

class _CopyWithImpl$Mutation$GroupUpdateRating$groupUpdate<TRes>
    implements CopyWith$Mutation$GroupUpdateRating$groupUpdate<TRes> {
  _CopyWithImpl$Mutation$GroupUpdateRating$groupUpdate(
    this._instance,
    this._then,
  );

  final Mutation$GroupUpdateRating$groupUpdate _instance;

  final TRes Function(Mutation$GroupUpdateRating$groupUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? rating100 = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GroupUpdateRating$groupUpdate(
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

class _CopyWithStubImpl$Mutation$GroupUpdateRating$groupUpdate<TRes>
    implements CopyWith$Mutation$GroupUpdateRating$groupUpdate<TRes> {
  _CopyWithStubImpl$Mutation$GroupUpdateRating$groupUpdate(this._res);

  TRes _res;

  call({String? id, int? rating100, String? $__typename}) => _res;
}
