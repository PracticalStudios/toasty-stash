import '../../schema/types/filters.graphql.dart';
import '../../schema/types/group.graphql.dart';
import '../../schema/types/scene.graphql.dart';
import '../../schema/types/tag.graphql.dart';

import 'dart:async';

import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$PlaylistGroupRow {
  Fragment$PlaylistGroupRow({
    required this.id,
    required this.name,
    this.synopsis,
    required this.scene_count,
    required this.tags,
    required this.containing_groups,
    this.$__typename = 'Group',
  });

  factory Fragment$PlaylistGroupRow.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$synopsis = json['synopsis'];
    final l$scene_count = json['scene_count'];
    final l$tags = json['tags'];
    final l$containing_groups = json['containing_groups'];
    final l$$__typename = json['__typename'];
    return Fragment$PlaylistGroupRow(
      id: (l$id as String),
      name: (l$name as String),
      synopsis: (l$synopsis as String?),
      scene_count: (l$scene_count as int),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Fragment$PlaylistGroupRow$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      containing_groups: (l$containing_groups as List<dynamic>)
          .map(
            (e) => Fragment$PlaylistGroupRow$containing_groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? synopsis;

  final int scene_count;

  final List<Fragment$PlaylistGroupRow$tags> tags;

  final List<Fragment$PlaylistGroupRow$containing_groups> containing_groups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$synopsis = synopsis;
    _resultData['synopsis'] = l$synopsis;
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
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
    final l$synopsis = synopsis;
    final l$scene_count = scene_count;
    final l$tags = tags;
    final l$containing_groups = containing_groups;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$synopsis,
      l$scene_count,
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
    if (other is! Fragment$PlaylistGroupRow ||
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
    final l$synopsis = synopsis;
    final lOther$synopsis = other.synopsis;
    if (l$synopsis != lOther$synopsis) {
      return false;
    }
    final l$scene_count = scene_count;
    final lOther$scene_count = other.scene_count;
    if (l$scene_count != lOther$scene_count) {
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

extension UtilityExtension$Fragment$PlaylistGroupRow
    on Fragment$PlaylistGroupRow {
  CopyWith$Fragment$PlaylistGroupRow<Fragment$PlaylistGroupRow> get copyWith =>
      CopyWith$Fragment$PlaylistGroupRow(this, (i) => i);
}

abstract class CopyWith$Fragment$PlaylistGroupRow<TRes> {
  factory CopyWith$Fragment$PlaylistGroupRow(
    Fragment$PlaylistGroupRow instance,
    TRes Function(Fragment$PlaylistGroupRow) then,
  ) = _CopyWithImpl$Fragment$PlaylistGroupRow;

  factory CopyWith$Fragment$PlaylistGroupRow.stub(TRes res) =
      _CopyWithStubImpl$Fragment$PlaylistGroupRow;

  TRes call({
    String? id,
    String? name,
    String? synopsis,
    int? scene_count,
    List<Fragment$PlaylistGroupRow$tags>? tags,
    List<Fragment$PlaylistGroupRow$containing_groups>? containing_groups,
    String? $__typename,
  });
  TRes tags(
    Iterable<Fragment$PlaylistGroupRow$tags> Function(
      Iterable<
        CopyWith$Fragment$PlaylistGroupRow$tags<Fragment$PlaylistGroupRow$tags>
      >,
    )
    _fn,
  );
  TRes containing_groups(
    Iterable<Fragment$PlaylistGroupRow$containing_groups> Function(
      Iterable<
        CopyWith$Fragment$PlaylistGroupRow$containing_groups<
          Fragment$PlaylistGroupRow$containing_groups
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$PlaylistGroupRow<TRes>
    implements CopyWith$Fragment$PlaylistGroupRow<TRes> {
  _CopyWithImpl$Fragment$PlaylistGroupRow(this._instance, this._then);

  final Fragment$PlaylistGroupRow _instance;

  final TRes Function(Fragment$PlaylistGroupRow) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? synopsis = _undefined,
    Object? scene_count = _undefined,
    Object? tags = _undefined,
    Object? containing_groups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$PlaylistGroupRow(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      synopsis: synopsis == _undefined
          ? _instance.synopsis
          : (synopsis as String?),
      scene_count: scene_count == _undefined || scene_count == null
          ? _instance.scene_count
          : (scene_count as int),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$PlaylistGroupRow$tags>),
      containing_groups:
          containing_groups == _undefined || containing_groups == null
          ? _instance.containing_groups
          : (containing_groups
                as List<Fragment$PlaylistGroupRow$containing_groups>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes tags(
    Iterable<Fragment$PlaylistGroupRow$tags> Function(
      Iterable<
        CopyWith$Fragment$PlaylistGroupRow$tags<Fragment$PlaylistGroupRow$tags>
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$PlaylistGroupRow$tags(e, (i) => i),
      ),
    ).toList(),
  );

  TRes containing_groups(
    Iterable<Fragment$PlaylistGroupRow$containing_groups> Function(
      Iterable<
        CopyWith$Fragment$PlaylistGroupRow$containing_groups<
          Fragment$PlaylistGroupRow$containing_groups
        >
      >,
    )
    _fn,
  ) => call(
    containing_groups: _fn(
      _instance.containing_groups.map(
        (e) =>
            CopyWith$Fragment$PlaylistGroupRow$containing_groups(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$PlaylistGroupRow<TRes>
    implements CopyWith$Fragment$PlaylistGroupRow<TRes> {
  _CopyWithStubImpl$Fragment$PlaylistGroupRow(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? synopsis,
    int? scene_count,
    List<Fragment$PlaylistGroupRow$tags>? tags,
    List<Fragment$PlaylistGroupRow$containing_groups>? containing_groups,
    String? $__typename,
  }) => _res;

  tags(_fn) => _res;

  containing_groups(_fn) => _res;
}

const fragmentDefinitionPlaylistGroupRow = FragmentDefinitionNode(
  name: NameNode(value: 'PlaylistGroupRow'),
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
        name: NameNode(value: 'synopsis'),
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
const documentNodeFragmentPlaylistGroupRow = DocumentNode(
  definitions: [fragmentDefinitionPlaylistGroupRow],
);

extension ClientExtension$Fragment$PlaylistGroupRow on graphql.GraphQLClient {
  void writeFragment$PlaylistGroupRow({
    required Fragment$PlaylistGroupRow data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'PlaylistGroupRow',
        document: documentNodeFragmentPlaylistGroupRow,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$PlaylistGroupRow? readFragment$PlaylistGroupRow({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'PlaylistGroupRow',
          document: documentNodeFragmentPlaylistGroupRow,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$PlaylistGroupRow.fromJson(result);
  }
}

class Fragment$PlaylistGroupRow$tags {
  Fragment$PlaylistGroupRow$tags({required this.id, this.$__typename = 'Tag'});

  factory Fragment$PlaylistGroupRow$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$PlaylistGroupRow$tags(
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
    if (other is! Fragment$PlaylistGroupRow$tags ||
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

extension UtilityExtension$Fragment$PlaylistGroupRow$tags
    on Fragment$PlaylistGroupRow$tags {
  CopyWith$Fragment$PlaylistGroupRow$tags<Fragment$PlaylistGroupRow$tags>
  get copyWith => CopyWith$Fragment$PlaylistGroupRow$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$PlaylistGroupRow$tags<TRes> {
  factory CopyWith$Fragment$PlaylistGroupRow$tags(
    Fragment$PlaylistGroupRow$tags instance,
    TRes Function(Fragment$PlaylistGroupRow$tags) then,
  ) = _CopyWithImpl$Fragment$PlaylistGroupRow$tags;

  factory CopyWith$Fragment$PlaylistGroupRow$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$PlaylistGroupRow$tags;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$PlaylistGroupRow$tags<TRes>
    implements CopyWith$Fragment$PlaylistGroupRow$tags<TRes> {
  _CopyWithImpl$Fragment$PlaylistGroupRow$tags(this._instance, this._then);

  final Fragment$PlaylistGroupRow$tags _instance;

  final TRes Function(Fragment$PlaylistGroupRow$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$PlaylistGroupRow$tags(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$PlaylistGroupRow$tags<TRes>
    implements CopyWith$Fragment$PlaylistGroupRow$tags<TRes> {
  _CopyWithStubImpl$Fragment$PlaylistGroupRow$tags(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Fragment$PlaylistGroupRow$containing_groups {
  Fragment$PlaylistGroupRow$containing_groups({
    this.description,
    required this.group,
    this.$__typename = 'GroupDescription',
  });

  factory Fragment$PlaylistGroupRow$containing_groups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$description = json['description'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Fragment$PlaylistGroupRow$containing_groups(
      description: (l$description as String?),
      group: Fragment$PlaylistGroupRow$containing_groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String? description;

  final Fragment$PlaylistGroupRow$containing_groups$group group;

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
    if (other is! Fragment$PlaylistGroupRow$containing_groups ||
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

extension UtilityExtension$Fragment$PlaylistGroupRow$containing_groups
    on Fragment$PlaylistGroupRow$containing_groups {
  CopyWith$Fragment$PlaylistGroupRow$containing_groups<
    Fragment$PlaylistGroupRow$containing_groups
  >
  get copyWith =>
      CopyWith$Fragment$PlaylistGroupRow$containing_groups(this, (i) => i);
}

abstract class CopyWith$Fragment$PlaylistGroupRow$containing_groups<TRes> {
  factory CopyWith$Fragment$PlaylistGroupRow$containing_groups(
    Fragment$PlaylistGroupRow$containing_groups instance,
    TRes Function(Fragment$PlaylistGroupRow$containing_groups) then,
  ) = _CopyWithImpl$Fragment$PlaylistGroupRow$containing_groups;

  factory CopyWith$Fragment$PlaylistGroupRow$containing_groups.stub(TRes res) =
      _CopyWithStubImpl$Fragment$PlaylistGroupRow$containing_groups;

  TRes call({
    String? description,
    Fragment$PlaylistGroupRow$containing_groups$group? group,
    String? $__typename,
  });
  CopyWith$Fragment$PlaylistGroupRow$containing_groups$group<TRes> get group;
}

class _CopyWithImpl$Fragment$PlaylistGroupRow$containing_groups<TRes>
    implements CopyWith$Fragment$PlaylistGroupRow$containing_groups<TRes> {
  _CopyWithImpl$Fragment$PlaylistGroupRow$containing_groups(
    this._instance,
    this._then,
  );

  final Fragment$PlaylistGroupRow$containing_groups _instance;

  final TRes Function(Fragment$PlaylistGroupRow$containing_groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? description = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$PlaylistGroupRow$containing_groups(
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Fragment$PlaylistGroupRow$containing_groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$PlaylistGroupRow$containing_groups$group<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Fragment$PlaylistGroupRow$containing_groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$PlaylistGroupRow$containing_groups<TRes>
    implements CopyWith$Fragment$PlaylistGroupRow$containing_groups<TRes> {
  _CopyWithStubImpl$Fragment$PlaylistGroupRow$containing_groups(this._res);

  TRes _res;

  call({
    String? description,
    Fragment$PlaylistGroupRow$containing_groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$PlaylistGroupRow$containing_groups$group<TRes> get group =>
      CopyWith$Fragment$PlaylistGroupRow$containing_groups$group.stub(_res);
}

class Fragment$PlaylistGroupRow$containing_groups$group {
  Fragment$PlaylistGroupRow$containing_groups$group({
    required this.id,
    this.$__typename = 'Group',
  });

  factory Fragment$PlaylistGroupRow$containing_groups$group.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$PlaylistGroupRow$containing_groups$group(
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
    if (other is! Fragment$PlaylistGroupRow$containing_groups$group ||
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

extension UtilityExtension$Fragment$PlaylistGroupRow$containing_groups$group
    on Fragment$PlaylistGroupRow$containing_groups$group {
  CopyWith$Fragment$PlaylistGroupRow$containing_groups$group<
    Fragment$PlaylistGroupRow$containing_groups$group
  >
  get copyWith => CopyWith$Fragment$PlaylistGroupRow$containing_groups$group(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Fragment$PlaylistGroupRow$containing_groups$group<
  TRes
> {
  factory CopyWith$Fragment$PlaylistGroupRow$containing_groups$group(
    Fragment$PlaylistGroupRow$containing_groups$group instance,
    TRes Function(Fragment$PlaylistGroupRow$containing_groups$group) then,
  ) = _CopyWithImpl$Fragment$PlaylistGroupRow$containing_groups$group;

  factory CopyWith$Fragment$PlaylistGroupRow$containing_groups$group.stub(
    TRes res,
  ) = _CopyWithStubImpl$Fragment$PlaylistGroupRow$containing_groups$group;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$PlaylistGroupRow$containing_groups$group<TRes>
    implements
        CopyWith$Fragment$PlaylistGroupRow$containing_groups$group<TRes> {
  _CopyWithImpl$Fragment$PlaylistGroupRow$containing_groups$group(
    this._instance,
    this._then,
  );

  final Fragment$PlaylistGroupRow$containing_groups$group _instance;

  final TRes Function(Fragment$PlaylistGroupRow$containing_groups$group) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$PlaylistGroupRow$containing_groups$group(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$PlaylistGroupRow$containing_groups$group<TRes>
    implements
        CopyWith$Fragment$PlaylistGroupRow$containing_groups$group<TRes> {
  _CopyWithStubImpl$Fragment$PlaylistGroupRow$containing_groups$group(
    this._res,
  );

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Fragment$PlaylistSceneLinks {
  Fragment$PlaylistSceneLinks({
    required this.id,
    required this.groups,
    this.$__typename = 'Scene',
  });

  factory Fragment$PlaylistSceneLinks.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$groups = json['groups'];
    final l$$__typename = json['__typename'];
    return Fragment$PlaylistSceneLinks(
      id: (l$id as String),
      groups: (l$groups as List<dynamic>)
          .map(
            (e) => Fragment$PlaylistSceneLinks$groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final List<Fragment$PlaylistSceneLinks$groups> groups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$groups = groups;
    _resultData['groups'] = l$groups.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$groups = groups;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      Object.hashAll(l$groups.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$PlaylistSceneLinks ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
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

extension UtilityExtension$Fragment$PlaylistSceneLinks
    on Fragment$PlaylistSceneLinks {
  CopyWith$Fragment$PlaylistSceneLinks<Fragment$PlaylistSceneLinks>
  get copyWith => CopyWith$Fragment$PlaylistSceneLinks(this, (i) => i);
}

abstract class CopyWith$Fragment$PlaylistSceneLinks<TRes> {
  factory CopyWith$Fragment$PlaylistSceneLinks(
    Fragment$PlaylistSceneLinks instance,
    TRes Function(Fragment$PlaylistSceneLinks) then,
  ) = _CopyWithImpl$Fragment$PlaylistSceneLinks;

  factory CopyWith$Fragment$PlaylistSceneLinks.stub(TRes res) =
      _CopyWithStubImpl$Fragment$PlaylistSceneLinks;

  TRes call({
    String? id,
    List<Fragment$PlaylistSceneLinks$groups>? groups,
    String? $__typename,
  });
  TRes groups(
    Iterable<Fragment$PlaylistSceneLinks$groups> Function(
      Iterable<
        CopyWith$Fragment$PlaylistSceneLinks$groups<
          Fragment$PlaylistSceneLinks$groups
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$PlaylistSceneLinks<TRes>
    implements CopyWith$Fragment$PlaylistSceneLinks<TRes> {
  _CopyWithImpl$Fragment$PlaylistSceneLinks(this._instance, this._then);

  final Fragment$PlaylistSceneLinks _instance;

  final TRes Function(Fragment$PlaylistSceneLinks) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? groups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$PlaylistSceneLinks(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      groups: groups == _undefined || groups == null
          ? _instance.groups
          : (groups as List<Fragment$PlaylistSceneLinks$groups>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes groups(
    Iterable<Fragment$PlaylistSceneLinks$groups> Function(
      Iterable<
        CopyWith$Fragment$PlaylistSceneLinks$groups<
          Fragment$PlaylistSceneLinks$groups
        >
      >,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map(
        (e) => CopyWith$Fragment$PlaylistSceneLinks$groups(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$PlaylistSceneLinks<TRes>
    implements CopyWith$Fragment$PlaylistSceneLinks<TRes> {
  _CopyWithStubImpl$Fragment$PlaylistSceneLinks(this._res);

  TRes _res;

  call({
    String? id,
    List<Fragment$PlaylistSceneLinks$groups>? groups,
    String? $__typename,
  }) => _res;

  groups(_fn) => _res;
}

const fragmentDefinitionPlaylistSceneLinks = FragmentDefinitionNode(
  name: NameNode(value: 'PlaylistSceneLinks'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Scene'), isNonNull: false),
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
        name: NameNode(value: 'groups'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: 'scene_index'),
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
const documentNodeFragmentPlaylistSceneLinks = DocumentNode(
  definitions: [fragmentDefinitionPlaylistSceneLinks],
);

extension ClientExtension$Fragment$PlaylistSceneLinks on graphql.GraphQLClient {
  void writeFragment$PlaylistSceneLinks({
    required Fragment$PlaylistSceneLinks data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'PlaylistSceneLinks',
        document: documentNodeFragmentPlaylistSceneLinks,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$PlaylistSceneLinks? readFragment$PlaylistSceneLinks({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'PlaylistSceneLinks',
          document: documentNodeFragmentPlaylistSceneLinks,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$PlaylistSceneLinks.fromJson(result);
  }
}

class Fragment$PlaylistSceneLinks$groups {
  Fragment$PlaylistSceneLinks$groups({
    this.scene_index,
    required this.group,
    this.$__typename = 'SceneGroup',
  });

  factory Fragment$PlaylistSceneLinks$groups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$scene_index = json['scene_index'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Fragment$PlaylistSceneLinks$groups(
      scene_index: (l$scene_index as int?),
      group: Fragment$PlaylistSceneLinks$groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final int? scene_index;

  final Fragment$PlaylistSceneLinks$groups$group group;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scene_index = scene_index;
    _resultData['scene_index'] = l$scene_index;
    final l$group = group;
    _resultData['group'] = l$group.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scene_index = scene_index;
    final l$group = group;
    final l$$__typename = $__typename;
    return Object.hashAll([l$scene_index, l$group, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$PlaylistSceneLinks$groups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scene_index = scene_index;
    final lOther$scene_index = other.scene_index;
    if (l$scene_index != lOther$scene_index) {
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

extension UtilityExtension$Fragment$PlaylistSceneLinks$groups
    on Fragment$PlaylistSceneLinks$groups {
  CopyWith$Fragment$PlaylistSceneLinks$groups<
    Fragment$PlaylistSceneLinks$groups
  >
  get copyWith => CopyWith$Fragment$PlaylistSceneLinks$groups(this, (i) => i);
}

abstract class CopyWith$Fragment$PlaylistSceneLinks$groups<TRes> {
  factory CopyWith$Fragment$PlaylistSceneLinks$groups(
    Fragment$PlaylistSceneLinks$groups instance,
    TRes Function(Fragment$PlaylistSceneLinks$groups) then,
  ) = _CopyWithImpl$Fragment$PlaylistSceneLinks$groups;

  factory CopyWith$Fragment$PlaylistSceneLinks$groups.stub(TRes res) =
      _CopyWithStubImpl$Fragment$PlaylistSceneLinks$groups;

  TRes call({
    int? scene_index,
    Fragment$PlaylistSceneLinks$groups$group? group,
    String? $__typename,
  });
  CopyWith$Fragment$PlaylistSceneLinks$groups$group<TRes> get group;
}

class _CopyWithImpl$Fragment$PlaylistSceneLinks$groups<TRes>
    implements CopyWith$Fragment$PlaylistSceneLinks$groups<TRes> {
  _CopyWithImpl$Fragment$PlaylistSceneLinks$groups(this._instance, this._then);

  final Fragment$PlaylistSceneLinks$groups _instance;

  final TRes Function(Fragment$PlaylistSceneLinks$groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scene_index = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$PlaylistSceneLinks$groups(
      scene_index: scene_index == _undefined
          ? _instance.scene_index
          : (scene_index as int?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Fragment$PlaylistSceneLinks$groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$PlaylistSceneLinks$groups$group<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Fragment$PlaylistSceneLinks$groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$PlaylistSceneLinks$groups<TRes>
    implements CopyWith$Fragment$PlaylistSceneLinks$groups<TRes> {
  _CopyWithStubImpl$Fragment$PlaylistSceneLinks$groups(this._res);

  TRes _res;

  call({
    int? scene_index,
    Fragment$PlaylistSceneLinks$groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$PlaylistSceneLinks$groups$group<TRes> get group =>
      CopyWith$Fragment$PlaylistSceneLinks$groups$group.stub(_res);
}

class Fragment$PlaylistSceneLinks$groups$group {
  Fragment$PlaylistSceneLinks$groups$group({
    required this.id,
    this.$__typename = 'Group',
  });

  factory Fragment$PlaylistSceneLinks$groups$group.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$PlaylistSceneLinks$groups$group(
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
    if (other is! Fragment$PlaylistSceneLinks$groups$group ||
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

extension UtilityExtension$Fragment$PlaylistSceneLinks$groups$group
    on Fragment$PlaylistSceneLinks$groups$group {
  CopyWith$Fragment$PlaylistSceneLinks$groups$group<
    Fragment$PlaylistSceneLinks$groups$group
  >
  get copyWith =>
      CopyWith$Fragment$PlaylistSceneLinks$groups$group(this, (i) => i);
}

abstract class CopyWith$Fragment$PlaylistSceneLinks$groups$group<TRes> {
  factory CopyWith$Fragment$PlaylistSceneLinks$groups$group(
    Fragment$PlaylistSceneLinks$groups$group instance,
    TRes Function(Fragment$PlaylistSceneLinks$groups$group) then,
  ) = _CopyWithImpl$Fragment$PlaylistSceneLinks$groups$group;

  factory CopyWith$Fragment$PlaylistSceneLinks$groups$group.stub(TRes res) =
      _CopyWithStubImpl$Fragment$PlaylistSceneLinks$groups$group;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$PlaylistSceneLinks$groups$group<TRes>
    implements CopyWith$Fragment$PlaylistSceneLinks$groups$group<TRes> {
  _CopyWithImpl$Fragment$PlaylistSceneLinks$groups$group(
    this._instance,
    this._then,
  );

  final Fragment$PlaylistSceneLinks$groups$group _instance;

  final TRes Function(Fragment$PlaylistSceneLinks$groups$group) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$PlaylistSceneLinks$groups$group(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$PlaylistSceneLinks$groups$group<TRes>
    implements CopyWith$Fragment$PlaylistSceneLinks$groups$group<TRes> {
  _CopyWithStubImpl$Fragment$PlaylistSceneLinks$groups$group(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$PlaylistFindTags {
  factory Variables$Query$PlaylistFindTags({
    Input$TagFilterType? tag_filter,
    List<String>? ids,
  }) => Variables$Query$PlaylistFindTags._({
    if (tag_filter != null) r'tag_filter': tag_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$PlaylistFindTags._(this._$data);

  factory Variables$Query$PlaylistFindTags.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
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
    return Variables$Query$PlaylistFindTags._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$TagFilterType? get tag_filter =>
      (_$data['tag_filter'] as Input$TagFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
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

  CopyWith$Variables$Query$PlaylistFindTags<Variables$Query$PlaylistFindTags>
  get copyWith => CopyWith$Variables$Query$PlaylistFindTags(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$PlaylistFindTags ||
        runtimeType != other.runtimeType) {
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
    final l$tag_filter = tag_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('tag_filter') ? l$tag_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$PlaylistFindTags<TRes> {
  factory CopyWith$Variables$Query$PlaylistFindTags(
    Variables$Query$PlaylistFindTags instance,
    TRes Function(Variables$Query$PlaylistFindTags) then,
  ) = _CopyWithImpl$Variables$Query$PlaylistFindTags;

  factory CopyWith$Variables$Query$PlaylistFindTags.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$PlaylistFindTags;

  TRes call({Input$TagFilterType? tag_filter, List<String>? ids});
}

class _CopyWithImpl$Variables$Query$PlaylistFindTags<TRes>
    implements CopyWith$Variables$Query$PlaylistFindTags<TRes> {
  _CopyWithImpl$Variables$Query$PlaylistFindTags(this._instance, this._then);

  final Variables$Query$PlaylistFindTags _instance;

  final TRes Function(Variables$Query$PlaylistFindTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? tag_filter = _undefined, Object? ids = _undefined}) =>
      _then(
        Variables$Query$PlaylistFindTags._({
          ..._instance._$data,
          if (tag_filter != _undefined)
            'tag_filter': (tag_filter as Input$TagFilterType?),
          if (ids != _undefined) 'ids': (ids as List<String>?),
        }),
      );
}

class _CopyWithStubImpl$Variables$Query$PlaylistFindTags<TRes>
    implements CopyWith$Variables$Query$PlaylistFindTags<TRes> {
  _CopyWithStubImpl$Variables$Query$PlaylistFindTags(this._res);

  TRes _res;

  call({Input$TagFilterType? tag_filter, List<String>? ids}) => _res;
}

class Query$PlaylistFindTags {
  Query$PlaylistFindTags({required this.findTags, this.$__typename = 'Query'});

  factory Query$PlaylistFindTags.fromJson(Map<String, dynamic> json) {
    final l$findTags = json['findTags'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistFindTags(
      findTags: Query$PlaylistFindTags$findTags.fromJson(
        (l$findTags as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$PlaylistFindTags$findTags findTags;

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
    if (other is! Query$PlaylistFindTags || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$PlaylistFindTags on Query$PlaylistFindTags {
  CopyWith$Query$PlaylistFindTags<Query$PlaylistFindTags> get copyWith =>
      CopyWith$Query$PlaylistFindTags(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistFindTags<TRes> {
  factory CopyWith$Query$PlaylistFindTags(
    Query$PlaylistFindTags instance,
    TRes Function(Query$PlaylistFindTags) then,
  ) = _CopyWithImpl$Query$PlaylistFindTags;

  factory CopyWith$Query$PlaylistFindTags.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistFindTags;

  TRes call({Query$PlaylistFindTags$findTags? findTags, String? $__typename});
  CopyWith$Query$PlaylistFindTags$findTags<TRes> get findTags;
}

class _CopyWithImpl$Query$PlaylistFindTags<TRes>
    implements CopyWith$Query$PlaylistFindTags<TRes> {
  _CopyWithImpl$Query$PlaylistFindTags(this._instance, this._then);

  final Query$PlaylistFindTags _instance;

  final TRes Function(Query$PlaylistFindTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findTags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PlaylistFindTags(
      findTags: findTags == _undefined || findTags == null
          ? _instance.findTags
          : (findTags as Query$PlaylistFindTags$findTags),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$PlaylistFindTags$findTags<TRes> get findTags {
    final local$findTags = _instance.findTags;
    return CopyWith$Query$PlaylistFindTags$findTags(
      local$findTags,
      (e) => call(findTags: e),
    );
  }
}

class _CopyWithStubImpl$Query$PlaylistFindTags<TRes>
    implements CopyWith$Query$PlaylistFindTags<TRes> {
  _CopyWithStubImpl$Query$PlaylistFindTags(this._res);

  TRes _res;

  call({Query$PlaylistFindTags$findTags? findTags, String? $__typename}) =>
      _res;

  CopyWith$Query$PlaylistFindTags$findTags<TRes> get findTags =>
      CopyWith$Query$PlaylistFindTags$findTags.stub(_res);
}

const documentNodeQueryPlaylistFindTags = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'PlaylistFindTags'),
      variableDefinitions: [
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
                name: NameNode(value: 'tag_filter'),
                value: VariableNode(name: NameNode(value: 'tag_filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '20'),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'sort'),
                      value: StringValueNode(value: 'id', isBlock: false),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'direction'),
                      value: EnumValueNode(name: NameNode(value: 'ASC')),
                    ),
                  ],
                ),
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
                        name: NameNode(value: 'description'),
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
    ),
  ],
);
Query$PlaylistFindTags _parserFn$Query$PlaylistFindTags(
  Map<String, dynamic> data,
) => Query$PlaylistFindTags.fromJson(data);
typedef OnQueryComplete$Query$PlaylistFindTags = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$PlaylistFindTags?,
);

class Options$Query$PlaylistFindTags
    extends graphql.QueryOptions<Query$PlaylistFindTags> {
  Options$Query$PlaylistFindTags({
    String? operationName,
    Variables$Query$PlaylistFindTags? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PlaylistFindTags? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$PlaylistFindTags? onComplete,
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
                 data == null ? null : _parserFn$Query$PlaylistFindTags(data),
               ),
         onError: onError,
         document: documentNodeQueryPlaylistFindTags,
         parserFn: _parserFn$Query$PlaylistFindTags,
       );

  final OnQueryComplete$Query$PlaylistFindTags? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$PlaylistFindTags
    extends graphql.WatchQueryOptions<Query$PlaylistFindTags> {
  WatchOptions$Query$PlaylistFindTags({
    String? operationName,
    Variables$Query$PlaylistFindTags? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PlaylistFindTags? typedOptimisticResult,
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
         document: documentNodeQueryPlaylistFindTags,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$PlaylistFindTags,
       );
}

class FetchMoreOptions$Query$PlaylistFindTags extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$PlaylistFindTags({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$PlaylistFindTags? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryPlaylistFindTags,
       );
}

extension ClientExtension$Query$PlaylistFindTags on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$PlaylistFindTags>> query$PlaylistFindTags([
    Options$Query$PlaylistFindTags? options,
  ]) async => await this.query(options ?? Options$Query$PlaylistFindTags());

  graphql.ObservableQuery<Query$PlaylistFindTags> watchQuery$PlaylistFindTags([
    WatchOptions$Query$PlaylistFindTags? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$PlaylistFindTags());

  void writeQuery$PlaylistFindTags({
    required Query$PlaylistFindTags data,
    Variables$Query$PlaylistFindTags? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryPlaylistFindTags),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$PlaylistFindTags? readQuery$PlaylistFindTags({
    Variables$Query$PlaylistFindTags? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryPlaylistFindTags,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$PlaylistFindTags.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$PlaylistFindTags>
useQuery$PlaylistFindTags([Options$Query$PlaylistFindTags? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$PlaylistFindTags());
graphql.ObservableQuery<Query$PlaylistFindTags> useWatchQuery$PlaylistFindTags([
  WatchOptions$Query$PlaylistFindTags? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$PlaylistFindTags(),
);

class Query$PlaylistFindTags$Widget
    extends graphql_flutter.Query<Query$PlaylistFindTags> {
  Query$PlaylistFindTags$Widget({
    widgets.Key? key,
    Options$Query$PlaylistFindTags? options,
    required graphql_flutter.QueryBuilder<Query$PlaylistFindTags> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$PlaylistFindTags(),
         builder: builder,
       );
}

class Query$PlaylistFindTags$findTags {
  Query$PlaylistFindTags$findTags({
    required this.tags,
    this.$__typename = 'FindTagsResultType',
  });

  factory Query$PlaylistFindTags$findTags.fromJson(Map<String, dynamic> json) {
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistFindTags$findTags(
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Query$PlaylistFindTags$findTags$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$PlaylistFindTags$findTags$tags> tags;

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
    if (other is! Query$PlaylistFindTags$findTags ||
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

extension UtilityExtension$Query$PlaylistFindTags$findTags
    on Query$PlaylistFindTags$findTags {
  CopyWith$Query$PlaylistFindTags$findTags<Query$PlaylistFindTags$findTags>
  get copyWith => CopyWith$Query$PlaylistFindTags$findTags(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistFindTags$findTags<TRes> {
  factory CopyWith$Query$PlaylistFindTags$findTags(
    Query$PlaylistFindTags$findTags instance,
    TRes Function(Query$PlaylistFindTags$findTags) then,
  ) = _CopyWithImpl$Query$PlaylistFindTags$findTags;

  factory CopyWith$Query$PlaylistFindTags$findTags.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistFindTags$findTags;

  TRes call({
    List<Query$PlaylistFindTags$findTags$tags>? tags,
    String? $__typename,
  });
  TRes tags(
    Iterable<Query$PlaylistFindTags$findTags$tags> Function(
      Iterable<
        CopyWith$Query$PlaylistFindTags$findTags$tags<
          Query$PlaylistFindTags$findTags$tags
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$PlaylistFindTags$findTags<TRes>
    implements CopyWith$Query$PlaylistFindTags$findTags<TRes> {
  _CopyWithImpl$Query$PlaylistFindTags$findTags(this._instance, this._then);

  final Query$PlaylistFindTags$findTags _instance;

  final TRes Function(Query$PlaylistFindTags$findTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? tags = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$PlaylistFindTags$findTags(
          tags: tags == _undefined || tags == null
              ? _instance.tags
              : (tags as List<Query$PlaylistFindTags$findTags$tags>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes tags(
    Iterable<Query$PlaylistFindTags$findTags$tags> Function(
      Iterable<
        CopyWith$Query$PlaylistFindTags$findTags$tags<
          Query$PlaylistFindTags$findTags$tags
        >
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Query$PlaylistFindTags$findTags$tags(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$PlaylistFindTags$findTags<TRes>
    implements CopyWith$Query$PlaylistFindTags$findTags<TRes> {
  _CopyWithStubImpl$Query$PlaylistFindTags$findTags(this._res);

  TRes _res;

  call({
    List<Query$PlaylistFindTags$findTags$tags>? tags,
    String? $__typename,
  }) => _res;

  tags(_fn) => _res;
}

class Query$PlaylistFindTags$findTags$tags {
  Query$PlaylistFindTags$findTags$tags({
    required this.id,
    required this.name,
    this.description,
    this.$__typename = 'Tag',
  });

  factory Query$PlaylistFindTags$findTags$tags.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$description = json['description'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistFindTags$findTags$tags(
      id: (l$id as String),
      name: (l$name as String),
      description: (l$description as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? description;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$description = description;
    _resultData['description'] = l$description;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$description = description;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$description, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PlaylistFindTags$findTags$tags ||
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
    final l$description = description;
    final lOther$description = other.description;
    if (l$description != lOther$description) {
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

extension UtilityExtension$Query$PlaylistFindTags$findTags$tags
    on Query$PlaylistFindTags$findTags$tags {
  CopyWith$Query$PlaylistFindTags$findTags$tags<
    Query$PlaylistFindTags$findTags$tags
  >
  get copyWith => CopyWith$Query$PlaylistFindTags$findTags$tags(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistFindTags$findTags$tags<TRes> {
  factory CopyWith$Query$PlaylistFindTags$findTags$tags(
    Query$PlaylistFindTags$findTags$tags instance,
    TRes Function(Query$PlaylistFindTags$findTags$tags) then,
  ) = _CopyWithImpl$Query$PlaylistFindTags$findTags$tags;

  factory CopyWith$Query$PlaylistFindTags$findTags$tags.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistFindTags$findTags$tags;

  TRes call({
    String? id,
    String? name,
    String? description,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$PlaylistFindTags$findTags$tags<TRes>
    implements CopyWith$Query$PlaylistFindTags$findTags$tags<TRes> {
  _CopyWithImpl$Query$PlaylistFindTags$findTags$tags(
    this._instance,
    this._then,
  );

  final Query$PlaylistFindTags$findTags$tags _instance;

  final TRes Function(Query$PlaylistFindTags$findTags$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? description = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PlaylistFindTags$findTags$tags(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$PlaylistFindTags$findTags$tags<TRes>
    implements CopyWith$Query$PlaylistFindTags$findTags$tags<TRes> {
  _CopyWithStubImpl$Query$PlaylistFindTags$findTags$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? description, String? $__typename}) =>
      _res;
}

class Variables$Query$PlaylistFindGroups {
  factory Variables$Query$PlaylistFindGroups({
    Input$GroupFilterType? group_filter,
    List<String>? ids,
    int? per_page,
  }) => Variables$Query$PlaylistFindGroups._({
    if (group_filter != null) r'group_filter': group_filter,
    if (ids != null) r'ids': ids,
    if (per_page != null) r'per_page': per_page,
  });

  Variables$Query$PlaylistFindGroups._(this._$data);

  factory Variables$Query$PlaylistFindGroups.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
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
    if (data.containsKey('per_page')) {
      final l$per_page = data['per_page'];
      result$data['per_page'] = (l$per_page as int?);
    }
    return Variables$Query$PlaylistFindGroups._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GroupFilterType? get group_filter =>
      (_$data['group_filter'] as Input$GroupFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  int? get per_page => (_$data['per_page'] as int?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('group_filter')) {
      final l$group_filter = group_filter;
      result$data['group_filter'] = l$group_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    if (_$data.containsKey('per_page')) {
      final l$per_page = per_page;
      result$data['per_page'] = l$per_page;
    }
    return result$data;
  }

  CopyWith$Variables$Query$PlaylistFindGroups<
    Variables$Query$PlaylistFindGroups
  >
  get copyWith => CopyWith$Variables$Query$PlaylistFindGroups(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$PlaylistFindGroups ||
        runtimeType != other.runtimeType) {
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
    final l$per_page = per_page;
    final lOther$per_page = other.per_page;
    if (_$data.containsKey('per_page') !=
        other._$data.containsKey('per_page')) {
      return false;
    }
    if (l$per_page != lOther$per_page) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$group_filter = group_filter;
    final l$ids = ids;
    final l$per_page = per_page;
    return Object.hashAll([
      _$data.containsKey('group_filter') ? l$group_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
      _$data.containsKey('per_page') ? l$per_page : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$PlaylistFindGroups<TRes> {
  factory CopyWith$Variables$Query$PlaylistFindGroups(
    Variables$Query$PlaylistFindGroups instance,
    TRes Function(Variables$Query$PlaylistFindGroups) then,
  ) = _CopyWithImpl$Variables$Query$PlaylistFindGroups;

  factory CopyWith$Variables$Query$PlaylistFindGroups.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$PlaylistFindGroups;

  TRes call({
    Input$GroupFilterType? group_filter,
    List<String>? ids,
    int? per_page,
  });
}

class _CopyWithImpl$Variables$Query$PlaylistFindGroups<TRes>
    implements CopyWith$Variables$Query$PlaylistFindGroups<TRes> {
  _CopyWithImpl$Variables$Query$PlaylistFindGroups(this._instance, this._then);

  final Variables$Query$PlaylistFindGroups _instance;

  final TRes Function(Variables$Query$PlaylistFindGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? group_filter = _undefined,
    Object? ids = _undefined,
    Object? per_page = _undefined,
  }) => _then(
    Variables$Query$PlaylistFindGroups._({
      ..._instance._$data,
      if (group_filter != _undefined)
        'group_filter': (group_filter as Input$GroupFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
      if (per_page != _undefined) 'per_page': (per_page as int?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$PlaylistFindGroups<TRes>
    implements CopyWith$Variables$Query$PlaylistFindGroups<TRes> {
  _CopyWithStubImpl$Variables$Query$PlaylistFindGroups(this._res);

  TRes _res;

  call({
    Input$GroupFilterType? group_filter,
    List<String>? ids,
    int? per_page,
  }) => _res;
}

class Query$PlaylistFindGroups {
  Query$PlaylistFindGroups({
    required this.findGroups,
    this.$__typename = 'Query',
  });

  factory Query$PlaylistFindGroups.fromJson(Map<String, dynamic> json) {
    final l$findGroups = json['findGroups'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistFindGroups(
      findGroups: Query$PlaylistFindGroups$findGroups.fromJson(
        (l$findGroups as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$PlaylistFindGroups$findGroups findGroups;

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
    if (other is! Query$PlaylistFindGroups ||
        runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$PlaylistFindGroups
    on Query$PlaylistFindGroups {
  CopyWith$Query$PlaylistFindGroups<Query$PlaylistFindGroups> get copyWith =>
      CopyWith$Query$PlaylistFindGroups(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistFindGroups<TRes> {
  factory CopyWith$Query$PlaylistFindGroups(
    Query$PlaylistFindGroups instance,
    TRes Function(Query$PlaylistFindGroups) then,
  ) = _CopyWithImpl$Query$PlaylistFindGroups;

  factory CopyWith$Query$PlaylistFindGroups.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistFindGroups;

  TRes call({
    Query$PlaylistFindGroups$findGroups? findGroups,
    String? $__typename,
  });
  CopyWith$Query$PlaylistFindGroups$findGroups<TRes> get findGroups;
}

class _CopyWithImpl$Query$PlaylistFindGroups<TRes>
    implements CopyWith$Query$PlaylistFindGroups<TRes> {
  _CopyWithImpl$Query$PlaylistFindGroups(this._instance, this._then);

  final Query$PlaylistFindGroups _instance;

  final TRes Function(Query$PlaylistFindGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGroups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PlaylistFindGroups(
      findGroups: findGroups == _undefined || findGroups == null
          ? _instance.findGroups
          : (findGroups as Query$PlaylistFindGroups$findGroups),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$PlaylistFindGroups$findGroups<TRes> get findGroups {
    final local$findGroups = _instance.findGroups;
    return CopyWith$Query$PlaylistFindGroups$findGroups(
      local$findGroups,
      (e) => call(findGroups: e),
    );
  }
}

class _CopyWithStubImpl$Query$PlaylistFindGroups<TRes>
    implements CopyWith$Query$PlaylistFindGroups<TRes> {
  _CopyWithStubImpl$Query$PlaylistFindGroups(this._res);

  TRes _res;

  call({
    Query$PlaylistFindGroups$findGroups? findGroups,
    String? $__typename,
  }) => _res;

  CopyWith$Query$PlaylistFindGroups$findGroups<TRes> get findGroups =>
      CopyWith$Query$PlaylistFindGroups$findGroups.stub(_res);
}

const documentNodeQueryPlaylistFindGroups = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'PlaylistFindGroups'),
      variableDefinitions: [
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
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'per_page')),
          type: NamedTypeNode(name: NameNode(value: 'Int'), isNonNull: false),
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
                name: NameNode(value: 'group_filter'),
                value: VariableNode(name: NameNode(value: 'group_filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: VariableNode(name: NameNode(value: 'per_page')),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'sort'),
                      value: StringValueNode(value: 'id', isBlock: false),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'direction'),
                      value: EnumValueNode(name: NameNode(value: 'ASC')),
                    ),
                  ],
                ),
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
                        name: NameNode(value: 'PlaylistGroupRow'),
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
    fragmentDefinitionPlaylistGroupRow,
  ],
);
Query$PlaylistFindGroups _parserFn$Query$PlaylistFindGroups(
  Map<String, dynamic> data,
) => Query$PlaylistFindGroups.fromJson(data);
typedef OnQueryComplete$Query$PlaylistFindGroups = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$PlaylistFindGroups?,
);

class Options$Query$PlaylistFindGroups
    extends graphql.QueryOptions<Query$PlaylistFindGroups> {
  Options$Query$PlaylistFindGroups({
    String? operationName,
    Variables$Query$PlaylistFindGroups? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PlaylistFindGroups? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$PlaylistFindGroups? onComplete,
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
                 data == null ? null : _parserFn$Query$PlaylistFindGroups(data),
               ),
         onError: onError,
         document: documentNodeQueryPlaylistFindGroups,
         parserFn: _parserFn$Query$PlaylistFindGroups,
       );

  final OnQueryComplete$Query$PlaylistFindGroups? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$PlaylistFindGroups
    extends graphql.WatchQueryOptions<Query$PlaylistFindGroups> {
  WatchOptions$Query$PlaylistFindGroups({
    String? operationName,
    Variables$Query$PlaylistFindGroups? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PlaylistFindGroups? typedOptimisticResult,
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
         document: documentNodeQueryPlaylistFindGroups,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$PlaylistFindGroups,
       );
}

class FetchMoreOptions$Query$PlaylistFindGroups
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$PlaylistFindGroups({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$PlaylistFindGroups? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryPlaylistFindGroups,
       );
}

extension ClientExtension$Query$PlaylistFindGroups on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$PlaylistFindGroups>>
  query$PlaylistFindGroups([Options$Query$PlaylistFindGroups? options]) async =>
      await this.query(options ?? Options$Query$PlaylistFindGroups());

  graphql.ObservableQuery<Query$PlaylistFindGroups>
  watchQuery$PlaylistFindGroups([
    WatchOptions$Query$PlaylistFindGroups? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$PlaylistFindGroups());

  void writeQuery$PlaylistFindGroups({
    required Query$PlaylistFindGroups data,
    Variables$Query$PlaylistFindGroups? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryPlaylistFindGroups,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$PlaylistFindGroups? readQuery$PlaylistFindGroups({
    Variables$Query$PlaylistFindGroups? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryPlaylistFindGroups,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$PlaylistFindGroups.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$PlaylistFindGroups>
useQuery$PlaylistFindGroups([Options$Query$PlaylistFindGroups? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$PlaylistFindGroups());
graphql.ObservableQuery<Query$PlaylistFindGroups>
useWatchQuery$PlaylistFindGroups([
  WatchOptions$Query$PlaylistFindGroups? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$PlaylistFindGroups(),
);

class Query$PlaylistFindGroups$Widget
    extends graphql_flutter.Query<Query$PlaylistFindGroups> {
  Query$PlaylistFindGroups$Widget({
    widgets.Key? key,
    Options$Query$PlaylistFindGroups? options,
    required graphql_flutter.QueryBuilder<Query$PlaylistFindGroups> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$PlaylistFindGroups(),
         builder: builder,
       );
}

class Query$PlaylistFindGroups$findGroups {
  Query$PlaylistFindGroups$findGroups({
    required this.groups,
    this.$__typename = 'FindGroupsResultType',
  });

  factory Query$PlaylistFindGroups$findGroups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$groups = json['groups'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistFindGroups$findGroups(
      groups: (l$groups as List<dynamic>)
          .map(
            (e) =>
                Fragment$PlaylistGroupRow.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$PlaylistGroupRow> groups;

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
    if (other is! Query$PlaylistFindGroups$findGroups ||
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

extension UtilityExtension$Query$PlaylistFindGroups$findGroups
    on Query$PlaylistFindGroups$findGroups {
  CopyWith$Query$PlaylistFindGroups$findGroups<
    Query$PlaylistFindGroups$findGroups
  >
  get copyWith => CopyWith$Query$PlaylistFindGroups$findGroups(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistFindGroups$findGroups<TRes> {
  factory CopyWith$Query$PlaylistFindGroups$findGroups(
    Query$PlaylistFindGroups$findGroups instance,
    TRes Function(Query$PlaylistFindGroups$findGroups) then,
  ) = _CopyWithImpl$Query$PlaylistFindGroups$findGroups;

  factory CopyWith$Query$PlaylistFindGroups$findGroups.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistFindGroups$findGroups;

  TRes call({List<Fragment$PlaylistGroupRow>? groups, String? $__typename});
  TRes groups(
    Iterable<Fragment$PlaylistGroupRow> Function(
      Iterable<CopyWith$Fragment$PlaylistGroupRow<Fragment$PlaylistGroupRow>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$PlaylistFindGroups$findGroups<TRes>
    implements CopyWith$Query$PlaylistFindGroups$findGroups<TRes> {
  _CopyWithImpl$Query$PlaylistFindGroups$findGroups(this._instance, this._then);

  final Query$PlaylistFindGroups$findGroups _instance;

  final TRes Function(Query$PlaylistFindGroups$findGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? groups = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$PlaylistFindGroups$findGroups(
          groups: groups == _undefined || groups == null
              ? _instance.groups
              : (groups as List<Fragment$PlaylistGroupRow>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes groups(
    Iterable<Fragment$PlaylistGroupRow> Function(
      Iterable<CopyWith$Fragment$PlaylistGroupRow<Fragment$PlaylistGroupRow>>,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map(
        (e) => CopyWith$Fragment$PlaylistGroupRow(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$PlaylistFindGroups$findGroups<TRes>
    implements CopyWith$Query$PlaylistFindGroups$findGroups<TRes> {
  _CopyWithStubImpl$Query$PlaylistFindGroups$findGroups(this._res);

  TRes _res;

  call({List<Fragment$PlaylistGroupRow>? groups, String? $__typename}) => _res;

  groups(_fn) => _res;
}

class Variables$Query$PlaylistRoot {
  factory Variables$Query$PlaylistRoot({required String id}) =>
      Variables$Query$PlaylistRoot._({r'id': id});

  Variables$Query$PlaylistRoot._(this._$data);

  factory Variables$Query$PlaylistRoot.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$PlaylistRoot._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$PlaylistRoot<Variables$Query$PlaylistRoot>
  get copyWith => CopyWith$Variables$Query$PlaylistRoot(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$PlaylistRoot ||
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

abstract class CopyWith$Variables$Query$PlaylistRoot<TRes> {
  factory CopyWith$Variables$Query$PlaylistRoot(
    Variables$Query$PlaylistRoot instance,
    TRes Function(Variables$Query$PlaylistRoot) then,
  ) = _CopyWithImpl$Variables$Query$PlaylistRoot;

  factory CopyWith$Variables$Query$PlaylistRoot.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$PlaylistRoot;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$PlaylistRoot<TRes>
    implements CopyWith$Variables$Query$PlaylistRoot<TRes> {
  _CopyWithImpl$Variables$Query$PlaylistRoot(this._instance, this._then);

  final Variables$Query$PlaylistRoot _instance;

  final TRes Function(Variables$Query$PlaylistRoot) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$PlaylistRoot._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$PlaylistRoot<TRes>
    implements CopyWith$Variables$Query$PlaylistRoot<TRes> {
  _CopyWithStubImpl$Variables$Query$PlaylistRoot(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$PlaylistRoot {
  Query$PlaylistRoot({this.findGroup, this.$__typename = 'Query'});

  factory Query$PlaylistRoot.fromJson(Map<String, dynamic> json) {
    final l$findGroup = json['findGroup'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistRoot(
      findGroup: l$findGroup == null
          ? null
          : Query$PlaylistRoot$findGroup.fromJson(
              (l$findGroup as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$PlaylistRoot$findGroup? findGroup;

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
    if (other is! Query$PlaylistRoot || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$PlaylistRoot on Query$PlaylistRoot {
  CopyWith$Query$PlaylistRoot<Query$PlaylistRoot> get copyWith =>
      CopyWith$Query$PlaylistRoot(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistRoot<TRes> {
  factory CopyWith$Query$PlaylistRoot(
    Query$PlaylistRoot instance,
    TRes Function(Query$PlaylistRoot) then,
  ) = _CopyWithImpl$Query$PlaylistRoot;

  factory CopyWith$Query$PlaylistRoot.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistRoot;

  TRes call({Query$PlaylistRoot$findGroup? findGroup, String? $__typename});
  CopyWith$Query$PlaylistRoot$findGroup<TRes> get findGroup;
}

class _CopyWithImpl$Query$PlaylistRoot<TRes>
    implements CopyWith$Query$PlaylistRoot<TRes> {
  _CopyWithImpl$Query$PlaylistRoot(this._instance, this._then);

  final Query$PlaylistRoot _instance;

  final TRes Function(Query$PlaylistRoot) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGroup = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PlaylistRoot(
      findGroup: findGroup == _undefined
          ? _instance.findGroup
          : (findGroup as Query$PlaylistRoot$findGroup?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$PlaylistRoot$findGroup<TRes> get findGroup {
    final local$findGroup = _instance.findGroup;
    return local$findGroup == null
        ? CopyWith$Query$PlaylistRoot$findGroup.stub(_then(_instance))
        : CopyWith$Query$PlaylistRoot$findGroup(
            local$findGroup,
            (e) => call(findGroup: e),
          );
  }
}

class _CopyWithStubImpl$Query$PlaylistRoot<TRes>
    implements CopyWith$Query$PlaylistRoot<TRes> {
  _CopyWithStubImpl$Query$PlaylistRoot(this._res);

  TRes _res;

  call({Query$PlaylistRoot$findGroup? findGroup, String? $__typename}) => _res;

  CopyWith$Query$PlaylistRoot$findGroup<TRes> get findGroup =>
      CopyWith$Query$PlaylistRoot$findGroup.stub(_res);
}

const documentNodeQueryPlaylistRoot = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'PlaylistRoot'),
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
                  name: NameNode(value: 'PlaylistGroupRow'),
                  directives: [],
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
                              name: NameNode(value: 'PlaylistGroupRow'),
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
    fragmentDefinitionPlaylistGroupRow,
  ],
);
Query$PlaylistRoot _parserFn$Query$PlaylistRoot(Map<String, dynamic> data) =>
    Query$PlaylistRoot.fromJson(data);
typedef OnQueryComplete$Query$PlaylistRoot = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$PlaylistRoot?,
);

class Options$Query$PlaylistRoot
    extends graphql.QueryOptions<Query$PlaylistRoot> {
  Options$Query$PlaylistRoot({
    String? operationName,
    required Variables$Query$PlaylistRoot variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PlaylistRoot? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$PlaylistRoot? onComplete,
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
                 data == null ? null : _parserFn$Query$PlaylistRoot(data),
               ),
         onError: onError,
         document: documentNodeQueryPlaylistRoot,
         parserFn: _parserFn$Query$PlaylistRoot,
       );

  final OnQueryComplete$Query$PlaylistRoot? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$PlaylistRoot
    extends graphql.WatchQueryOptions<Query$PlaylistRoot> {
  WatchOptions$Query$PlaylistRoot({
    String? operationName,
    required Variables$Query$PlaylistRoot variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PlaylistRoot? typedOptimisticResult,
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
         document: documentNodeQueryPlaylistRoot,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$PlaylistRoot,
       );
}

class FetchMoreOptions$Query$PlaylistRoot extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$PlaylistRoot({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$PlaylistRoot variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryPlaylistRoot,
       );
}

extension ClientExtension$Query$PlaylistRoot on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$PlaylistRoot>> query$PlaylistRoot(
    Options$Query$PlaylistRoot options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$PlaylistRoot> watchQuery$PlaylistRoot(
    WatchOptions$Query$PlaylistRoot options,
  ) => this.watchQuery(options);

  void writeQuery$PlaylistRoot({
    required Query$PlaylistRoot data,
    required Variables$Query$PlaylistRoot variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryPlaylistRoot),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$PlaylistRoot? readQuery$PlaylistRoot({
    required Variables$Query$PlaylistRoot variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryPlaylistRoot),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$PlaylistRoot.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$PlaylistRoot> useQuery$PlaylistRoot(
  Options$Query$PlaylistRoot options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$PlaylistRoot> useWatchQuery$PlaylistRoot(
  WatchOptions$Query$PlaylistRoot options,
) => graphql_flutter.useWatchQuery(options);

class Query$PlaylistRoot$Widget
    extends graphql_flutter.Query<Query$PlaylistRoot> {
  Query$PlaylistRoot$Widget({
    widgets.Key? key,
    required Options$Query$PlaylistRoot options,
    required graphql_flutter.QueryBuilder<Query$PlaylistRoot> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Query$PlaylistRoot$findGroup implements Fragment$PlaylistGroupRow {
  Query$PlaylistRoot$findGroup({
    required this.id,
    required this.name,
    this.synopsis,
    required this.scene_count,
    required this.tags,
    required this.containing_groups,
    this.$__typename = 'Group',
    required this.sub_groups,
  });

  factory Query$PlaylistRoot$findGroup.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$synopsis = json['synopsis'];
    final l$scene_count = json['scene_count'];
    final l$tags = json['tags'];
    final l$containing_groups = json['containing_groups'];
    final l$$__typename = json['__typename'];
    final l$sub_groups = json['sub_groups'];
    return Query$PlaylistRoot$findGroup(
      id: (l$id as String),
      name: (l$name as String),
      synopsis: (l$synopsis as String?),
      scene_count: (l$scene_count as int),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Query$PlaylistRoot$findGroup$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      containing_groups: (l$containing_groups as List<dynamic>)
          .map(
            (e) => Query$PlaylistRoot$findGroup$containing_groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
      sub_groups: (l$sub_groups as List<dynamic>)
          .map(
            (e) => Query$PlaylistRoot$findGroup$sub_groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
    );
  }

  final String id;

  final String name;

  final String? synopsis;

  final int scene_count;

  final List<Query$PlaylistRoot$findGroup$tags> tags;

  final List<Query$PlaylistRoot$findGroup$containing_groups> containing_groups;

  final String $__typename;

  final List<Query$PlaylistRoot$findGroup$sub_groups> sub_groups;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$synopsis = synopsis;
    _resultData['synopsis'] = l$synopsis;
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$containing_groups = containing_groups;
    _resultData['containing_groups'] = l$containing_groups
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$sub_groups = sub_groups;
    _resultData['sub_groups'] = l$sub_groups.map((e) => e.toJson()).toList();
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$synopsis = synopsis;
    final l$scene_count = scene_count;
    final l$tags = tags;
    final l$containing_groups = containing_groups;
    final l$$__typename = $__typename;
    final l$sub_groups = sub_groups;
    return Object.hashAll([
      l$id,
      l$name,
      l$synopsis,
      l$scene_count,
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$containing_groups.map((v) => v)),
      l$$__typename,
      Object.hashAll(l$sub_groups.map((v) => v)),
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PlaylistRoot$findGroup ||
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
    final l$synopsis = synopsis;
    final lOther$synopsis = other.synopsis;
    if (l$synopsis != lOther$synopsis) {
      return false;
    }
    final l$scene_count = scene_count;
    final lOther$scene_count = other.scene_count;
    if (l$scene_count != lOther$scene_count) {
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
    return true;
  }
}

extension UtilityExtension$Query$PlaylistRoot$findGroup
    on Query$PlaylistRoot$findGroup {
  CopyWith$Query$PlaylistRoot$findGroup<Query$PlaylistRoot$findGroup>
  get copyWith => CopyWith$Query$PlaylistRoot$findGroup(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistRoot$findGroup<TRes> {
  factory CopyWith$Query$PlaylistRoot$findGroup(
    Query$PlaylistRoot$findGroup instance,
    TRes Function(Query$PlaylistRoot$findGroup) then,
  ) = _CopyWithImpl$Query$PlaylistRoot$findGroup;

  factory CopyWith$Query$PlaylistRoot$findGroup.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistRoot$findGroup;

  TRes call({
    String? id,
    String? name,
    String? synopsis,
    int? scene_count,
    List<Query$PlaylistRoot$findGroup$tags>? tags,
    List<Query$PlaylistRoot$findGroup$containing_groups>? containing_groups,
    String? $__typename,
    List<Query$PlaylistRoot$findGroup$sub_groups>? sub_groups,
  });
  TRes tags(
    Iterable<Query$PlaylistRoot$findGroup$tags> Function(
      Iterable<
        CopyWith$Query$PlaylistRoot$findGroup$tags<
          Query$PlaylistRoot$findGroup$tags
        >
      >,
    )
    _fn,
  );
  TRes containing_groups(
    Iterable<Query$PlaylistRoot$findGroup$containing_groups> Function(
      Iterable<
        CopyWith$Query$PlaylistRoot$findGroup$containing_groups<
          Query$PlaylistRoot$findGroup$containing_groups
        >
      >,
    )
    _fn,
  );
  TRes sub_groups(
    Iterable<Query$PlaylistRoot$findGroup$sub_groups> Function(
      Iterable<
        CopyWith$Query$PlaylistRoot$findGroup$sub_groups<
          Query$PlaylistRoot$findGroup$sub_groups
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$PlaylistRoot$findGroup<TRes>
    implements CopyWith$Query$PlaylistRoot$findGroup<TRes> {
  _CopyWithImpl$Query$PlaylistRoot$findGroup(this._instance, this._then);

  final Query$PlaylistRoot$findGroup _instance;

  final TRes Function(Query$PlaylistRoot$findGroup) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? synopsis = _undefined,
    Object? scene_count = _undefined,
    Object? tags = _undefined,
    Object? containing_groups = _undefined,
    Object? $__typename = _undefined,
    Object? sub_groups = _undefined,
  }) => _then(
    Query$PlaylistRoot$findGroup(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      synopsis: synopsis == _undefined
          ? _instance.synopsis
          : (synopsis as String?),
      scene_count: scene_count == _undefined || scene_count == null
          ? _instance.scene_count
          : (scene_count as int),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Query$PlaylistRoot$findGroup$tags>),
      containing_groups:
          containing_groups == _undefined || containing_groups == null
          ? _instance.containing_groups
          : (containing_groups
                as List<Query$PlaylistRoot$findGroup$containing_groups>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      sub_groups: sub_groups == _undefined || sub_groups == null
          ? _instance.sub_groups
          : (sub_groups as List<Query$PlaylistRoot$findGroup$sub_groups>),
    ),
  );

  TRes tags(
    Iterable<Query$PlaylistRoot$findGroup$tags> Function(
      Iterable<
        CopyWith$Query$PlaylistRoot$findGroup$tags<
          Query$PlaylistRoot$findGroup$tags
        >
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Query$PlaylistRoot$findGroup$tags(e, (i) => i),
      ),
    ).toList(),
  );

  TRes containing_groups(
    Iterable<Query$PlaylistRoot$findGroup$containing_groups> Function(
      Iterable<
        CopyWith$Query$PlaylistRoot$findGroup$containing_groups<
          Query$PlaylistRoot$findGroup$containing_groups
        >
      >,
    )
    _fn,
  ) => call(
    containing_groups: _fn(
      _instance.containing_groups.map(
        (e) => CopyWith$Query$PlaylistRoot$findGroup$containing_groups(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );

  TRes sub_groups(
    Iterable<Query$PlaylistRoot$findGroup$sub_groups> Function(
      Iterable<
        CopyWith$Query$PlaylistRoot$findGroup$sub_groups<
          Query$PlaylistRoot$findGroup$sub_groups
        >
      >,
    )
    _fn,
  ) => call(
    sub_groups: _fn(
      _instance.sub_groups.map(
        (e) => CopyWith$Query$PlaylistRoot$findGroup$sub_groups(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$PlaylistRoot$findGroup<TRes>
    implements CopyWith$Query$PlaylistRoot$findGroup<TRes> {
  _CopyWithStubImpl$Query$PlaylistRoot$findGroup(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? synopsis,
    int? scene_count,
    List<Query$PlaylistRoot$findGroup$tags>? tags,
    List<Query$PlaylistRoot$findGroup$containing_groups>? containing_groups,
    String? $__typename,
    List<Query$PlaylistRoot$findGroup$sub_groups>? sub_groups,
  }) => _res;

  tags(_fn) => _res;

  containing_groups(_fn) => _res;

  sub_groups(_fn) => _res;
}

class Query$PlaylistRoot$findGroup$tags
    implements Fragment$PlaylistGroupRow$tags {
  Query$PlaylistRoot$findGroup$tags({
    required this.id,
    this.$__typename = 'Tag',
  });

  factory Query$PlaylistRoot$findGroup$tags.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistRoot$findGroup$tags(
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
    if (other is! Query$PlaylistRoot$findGroup$tags ||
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

extension UtilityExtension$Query$PlaylistRoot$findGroup$tags
    on Query$PlaylistRoot$findGroup$tags {
  CopyWith$Query$PlaylistRoot$findGroup$tags<Query$PlaylistRoot$findGroup$tags>
  get copyWith => CopyWith$Query$PlaylistRoot$findGroup$tags(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistRoot$findGroup$tags<TRes> {
  factory CopyWith$Query$PlaylistRoot$findGroup$tags(
    Query$PlaylistRoot$findGroup$tags instance,
    TRes Function(Query$PlaylistRoot$findGroup$tags) then,
  ) = _CopyWithImpl$Query$PlaylistRoot$findGroup$tags;

  factory CopyWith$Query$PlaylistRoot$findGroup$tags.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistRoot$findGroup$tags;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$PlaylistRoot$findGroup$tags<TRes>
    implements CopyWith$Query$PlaylistRoot$findGroup$tags<TRes> {
  _CopyWithImpl$Query$PlaylistRoot$findGroup$tags(this._instance, this._then);

  final Query$PlaylistRoot$findGroup$tags _instance;

  final TRes Function(Query$PlaylistRoot$findGroup$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$PlaylistRoot$findGroup$tags(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$PlaylistRoot$findGroup$tags<TRes>
    implements CopyWith$Query$PlaylistRoot$findGroup$tags<TRes> {
  _CopyWithStubImpl$Query$PlaylistRoot$findGroup$tags(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Query$PlaylistRoot$findGroup$containing_groups
    implements Fragment$PlaylistGroupRow$containing_groups {
  Query$PlaylistRoot$findGroup$containing_groups({
    this.description,
    required this.group,
    this.$__typename = 'GroupDescription',
  });

  factory Query$PlaylistRoot$findGroup$containing_groups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$description = json['description'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistRoot$findGroup$containing_groups(
      description: (l$description as String?),
      group: Query$PlaylistRoot$findGroup$containing_groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String? description;

  final Query$PlaylistRoot$findGroup$containing_groups$group group;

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
    if (other is! Query$PlaylistRoot$findGroup$containing_groups ||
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

extension UtilityExtension$Query$PlaylistRoot$findGroup$containing_groups
    on Query$PlaylistRoot$findGroup$containing_groups {
  CopyWith$Query$PlaylistRoot$findGroup$containing_groups<
    Query$PlaylistRoot$findGroup$containing_groups
  >
  get copyWith =>
      CopyWith$Query$PlaylistRoot$findGroup$containing_groups(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistRoot$findGroup$containing_groups<TRes> {
  factory CopyWith$Query$PlaylistRoot$findGroup$containing_groups(
    Query$PlaylistRoot$findGroup$containing_groups instance,
    TRes Function(Query$PlaylistRoot$findGroup$containing_groups) then,
  ) = _CopyWithImpl$Query$PlaylistRoot$findGroup$containing_groups;

  factory CopyWith$Query$PlaylistRoot$findGroup$containing_groups.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$PlaylistRoot$findGroup$containing_groups;

  TRes call({
    String? description,
    Query$PlaylistRoot$findGroup$containing_groups$group? group,
    String? $__typename,
  });
  CopyWith$Query$PlaylistRoot$findGroup$containing_groups$group<TRes> get group;
}

class _CopyWithImpl$Query$PlaylistRoot$findGroup$containing_groups<TRes>
    implements CopyWith$Query$PlaylistRoot$findGroup$containing_groups<TRes> {
  _CopyWithImpl$Query$PlaylistRoot$findGroup$containing_groups(
    this._instance,
    this._then,
  );

  final Query$PlaylistRoot$findGroup$containing_groups _instance;

  final TRes Function(Query$PlaylistRoot$findGroup$containing_groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? description = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PlaylistRoot$findGroup$containing_groups(
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Query$PlaylistRoot$findGroup$containing_groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$PlaylistRoot$findGroup$containing_groups$group<TRes>
  get group {
    final local$group = _instance.group;
    return CopyWith$Query$PlaylistRoot$findGroup$containing_groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Query$PlaylistRoot$findGroup$containing_groups<TRes>
    implements CopyWith$Query$PlaylistRoot$findGroup$containing_groups<TRes> {
  _CopyWithStubImpl$Query$PlaylistRoot$findGroup$containing_groups(this._res);

  TRes _res;

  call({
    String? description,
    Query$PlaylistRoot$findGroup$containing_groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Query$PlaylistRoot$findGroup$containing_groups$group<TRes>
  get group =>
      CopyWith$Query$PlaylistRoot$findGroup$containing_groups$group.stub(_res);
}

class Query$PlaylistRoot$findGroup$containing_groups$group
    implements Fragment$PlaylistGroupRow$containing_groups$group {
  Query$PlaylistRoot$findGroup$containing_groups$group({
    required this.id,
    this.$__typename = 'Group',
  });

  factory Query$PlaylistRoot$findGroup$containing_groups$group.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistRoot$findGroup$containing_groups$group(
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
    if (other is! Query$PlaylistRoot$findGroup$containing_groups$group ||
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

extension UtilityExtension$Query$PlaylistRoot$findGroup$containing_groups$group
    on Query$PlaylistRoot$findGroup$containing_groups$group {
  CopyWith$Query$PlaylistRoot$findGroup$containing_groups$group<
    Query$PlaylistRoot$findGroup$containing_groups$group
  >
  get copyWith => CopyWith$Query$PlaylistRoot$findGroup$containing_groups$group(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Query$PlaylistRoot$findGroup$containing_groups$group<
  TRes
> {
  factory CopyWith$Query$PlaylistRoot$findGroup$containing_groups$group(
    Query$PlaylistRoot$findGroup$containing_groups$group instance,
    TRes Function(Query$PlaylistRoot$findGroup$containing_groups$group) then,
  ) = _CopyWithImpl$Query$PlaylistRoot$findGroup$containing_groups$group;

  factory CopyWith$Query$PlaylistRoot$findGroup$containing_groups$group.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$PlaylistRoot$findGroup$containing_groups$group;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$PlaylistRoot$findGroup$containing_groups$group<TRes>
    implements
        CopyWith$Query$PlaylistRoot$findGroup$containing_groups$group<TRes> {
  _CopyWithImpl$Query$PlaylistRoot$findGroup$containing_groups$group(
    this._instance,
    this._then,
  );

  final Query$PlaylistRoot$findGroup$containing_groups$group _instance;

  final TRes Function(Query$PlaylistRoot$findGroup$containing_groups$group)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$PlaylistRoot$findGroup$containing_groups$group(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$PlaylistRoot$findGroup$containing_groups$group<
  TRes
>
    implements
        CopyWith$Query$PlaylistRoot$findGroup$containing_groups$group<TRes> {
  _CopyWithStubImpl$Query$PlaylistRoot$findGroup$containing_groups$group(
    this._res,
  );

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Query$PlaylistRoot$findGroup$sub_groups {
  Query$PlaylistRoot$findGroup$sub_groups({
    this.description,
    required this.group,
    this.$__typename = 'GroupDescription',
  });

  factory Query$PlaylistRoot$findGroup$sub_groups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$description = json['description'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistRoot$findGroup$sub_groups(
      description: (l$description as String?),
      group: Fragment$PlaylistGroupRow.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String? description;

  final Fragment$PlaylistGroupRow group;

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
    if (other is! Query$PlaylistRoot$findGroup$sub_groups ||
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

extension UtilityExtension$Query$PlaylistRoot$findGroup$sub_groups
    on Query$PlaylistRoot$findGroup$sub_groups {
  CopyWith$Query$PlaylistRoot$findGroup$sub_groups<
    Query$PlaylistRoot$findGroup$sub_groups
  >
  get copyWith =>
      CopyWith$Query$PlaylistRoot$findGroup$sub_groups(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistRoot$findGroup$sub_groups<TRes> {
  factory CopyWith$Query$PlaylistRoot$findGroup$sub_groups(
    Query$PlaylistRoot$findGroup$sub_groups instance,
    TRes Function(Query$PlaylistRoot$findGroup$sub_groups) then,
  ) = _CopyWithImpl$Query$PlaylistRoot$findGroup$sub_groups;

  factory CopyWith$Query$PlaylistRoot$findGroup$sub_groups.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistRoot$findGroup$sub_groups;

  TRes call({
    String? description,
    Fragment$PlaylistGroupRow? group,
    String? $__typename,
  });
  CopyWith$Fragment$PlaylistGroupRow<TRes> get group;
}

class _CopyWithImpl$Query$PlaylistRoot$findGroup$sub_groups<TRes>
    implements CopyWith$Query$PlaylistRoot$findGroup$sub_groups<TRes> {
  _CopyWithImpl$Query$PlaylistRoot$findGroup$sub_groups(
    this._instance,
    this._then,
  );

  final Query$PlaylistRoot$findGroup$sub_groups _instance;

  final TRes Function(Query$PlaylistRoot$findGroup$sub_groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? description = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PlaylistRoot$findGroup$sub_groups(
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Fragment$PlaylistGroupRow),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$PlaylistGroupRow<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Fragment$PlaylistGroupRow(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Query$PlaylistRoot$findGroup$sub_groups<TRes>
    implements CopyWith$Query$PlaylistRoot$findGroup$sub_groups<TRes> {
  _CopyWithStubImpl$Query$PlaylistRoot$findGroup$sub_groups(this._res);

  TRes _res;

  call({
    String? description,
    Fragment$PlaylistGroupRow? group,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$PlaylistGroupRow<TRes> get group =>
      CopyWith$Fragment$PlaylistGroupRow.stub(_res);
}

class Variables$Query$PlaylistSceneGroups {
  factory Variables$Query$PlaylistSceneGroups({
    List<String>? ids,
    int? per_page,
  }) => Variables$Query$PlaylistSceneGroups._({
    if (ids != null) r'ids': ids,
    if (per_page != null) r'per_page': per_page,
  });

  Variables$Query$PlaylistSceneGroups._(this._$data);

  factory Variables$Query$PlaylistSceneGroups.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    if (data.containsKey('per_page')) {
      final l$per_page = data['per_page'];
      result$data['per_page'] = (l$per_page as int?);
    }
    return Variables$Query$PlaylistSceneGroups._(result$data);
  }

  Map<String, dynamic> _$data;

  List<String>? get ids => (_$data['ids'] as List<String>?);

  int? get per_page => (_$data['per_page'] as int?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    if (_$data.containsKey('per_page')) {
      final l$per_page = per_page;
      result$data['per_page'] = l$per_page;
    }
    return result$data;
  }

  CopyWith$Variables$Query$PlaylistSceneGroups<
    Variables$Query$PlaylistSceneGroups
  >
  get copyWith => CopyWith$Variables$Query$PlaylistSceneGroups(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$PlaylistSceneGroups ||
        runtimeType != other.runtimeType) {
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
    final l$per_page = per_page;
    final lOther$per_page = other.per_page;
    if (_$data.containsKey('per_page') !=
        other._$data.containsKey('per_page')) {
      return false;
    }
    if (l$per_page != lOther$per_page) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$ids = ids;
    final l$per_page = per_page;
    return Object.hashAll([
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
      _$data.containsKey('per_page') ? l$per_page : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$PlaylistSceneGroups<TRes> {
  factory CopyWith$Variables$Query$PlaylistSceneGroups(
    Variables$Query$PlaylistSceneGroups instance,
    TRes Function(Variables$Query$PlaylistSceneGroups) then,
  ) = _CopyWithImpl$Variables$Query$PlaylistSceneGroups;

  factory CopyWith$Variables$Query$PlaylistSceneGroups.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$PlaylistSceneGroups;

  TRes call({List<String>? ids, int? per_page});
}

class _CopyWithImpl$Variables$Query$PlaylistSceneGroups<TRes>
    implements CopyWith$Variables$Query$PlaylistSceneGroups<TRes> {
  _CopyWithImpl$Variables$Query$PlaylistSceneGroups(this._instance, this._then);

  final Variables$Query$PlaylistSceneGroups _instance;

  final TRes Function(Variables$Query$PlaylistSceneGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? ids = _undefined, Object? per_page = _undefined}) => _then(
    Variables$Query$PlaylistSceneGroups._({
      ..._instance._$data,
      if (ids != _undefined) 'ids': (ids as List<String>?),
      if (per_page != _undefined) 'per_page': (per_page as int?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$PlaylistSceneGroups<TRes>
    implements CopyWith$Variables$Query$PlaylistSceneGroups<TRes> {
  _CopyWithStubImpl$Variables$Query$PlaylistSceneGroups(this._res);

  TRes _res;

  call({List<String>? ids, int? per_page}) => _res;
}

class Query$PlaylistSceneGroups {
  Query$PlaylistSceneGroups({
    required this.findScenes,
    this.$__typename = 'Query',
  });

  factory Query$PlaylistSceneGroups.fromJson(Map<String, dynamic> json) {
    final l$findScenes = json['findScenes'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistSceneGroups(
      findScenes: Query$PlaylistSceneGroups$findScenes.fromJson(
        (l$findScenes as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$PlaylistSceneGroups$findScenes findScenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findScenes = findScenes;
    _resultData['findScenes'] = l$findScenes.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findScenes = findScenes;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findScenes, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PlaylistSceneGroups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$findScenes = findScenes;
    final lOther$findScenes = other.findScenes;
    if (l$findScenes != lOther$findScenes) {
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

extension UtilityExtension$Query$PlaylistSceneGroups
    on Query$PlaylistSceneGroups {
  CopyWith$Query$PlaylistSceneGroups<Query$PlaylistSceneGroups> get copyWith =>
      CopyWith$Query$PlaylistSceneGroups(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistSceneGroups<TRes> {
  factory CopyWith$Query$PlaylistSceneGroups(
    Query$PlaylistSceneGroups instance,
    TRes Function(Query$PlaylistSceneGroups) then,
  ) = _CopyWithImpl$Query$PlaylistSceneGroups;

  factory CopyWith$Query$PlaylistSceneGroups.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistSceneGroups;

  TRes call({
    Query$PlaylistSceneGroups$findScenes? findScenes,
    String? $__typename,
  });
  CopyWith$Query$PlaylistSceneGroups$findScenes<TRes> get findScenes;
}

class _CopyWithImpl$Query$PlaylistSceneGroups<TRes>
    implements CopyWith$Query$PlaylistSceneGroups<TRes> {
  _CopyWithImpl$Query$PlaylistSceneGroups(this._instance, this._then);

  final Query$PlaylistSceneGroups _instance;

  final TRes Function(Query$PlaylistSceneGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PlaylistSceneGroups(
      findScenes: findScenes == _undefined || findScenes == null
          ? _instance.findScenes
          : (findScenes as Query$PlaylistSceneGroups$findScenes),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$PlaylistSceneGroups$findScenes<TRes> get findScenes {
    final local$findScenes = _instance.findScenes;
    return CopyWith$Query$PlaylistSceneGroups$findScenes(
      local$findScenes,
      (e) => call(findScenes: e),
    );
  }
}

class _CopyWithStubImpl$Query$PlaylistSceneGroups<TRes>
    implements CopyWith$Query$PlaylistSceneGroups<TRes> {
  _CopyWithStubImpl$Query$PlaylistSceneGroups(this._res);

  TRes _res;

  call({
    Query$PlaylistSceneGroups$findScenes? findScenes,
    String? $__typename,
  }) => _res;

  CopyWith$Query$PlaylistSceneGroups$findScenes<TRes> get findScenes =>
      CopyWith$Query$PlaylistSceneGroups$findScenes.stub(_res);
}

const documentNodeQueryPlaylistSceneGroups = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'PlaylistSceneGroups'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'ids')),
          type: ListTypeNode(
            type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'per_page')),
          type: NamedTypeNode(name: NameNode(value: 'Int'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findScenes'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: VariableNode(name: NameNode(value: 'per_page')),
                    ),
                  ],
                ),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'scenes'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'PlaylistSceneLinks'),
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
    fragmentDefinitionPlaylistSceneLinks,
  ],
);
Query$PlaylistSceneGroups _parserFn$Query$PlaylistSceneGroups(
  Map<String, dynamic> data,
) => Query$PlaylistSceneGroups.fromJson(data);
typedef OnQueryComplete$Query$PlaylistSceneGroups = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$PlaylistSceneGroups?,
);

class Options$Query$PlaylistSceneGroups
    extends graphql.QueryOptions<Query$PlaylistSceneGroups> {
  Options$Query$PlaylistSceneGroups({
    String? operationName,
    Variables$Query$PlaylistSceneGroups? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PlaylistSceneGroups? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$PlaylistSceneGroups? onComplete,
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
                 data == null
                     ? null
                     : _parserFn$Query$PlaylistSceneGroups(data),
               ),
         onError: onError,
         document: documentNodeQueryPlaylistSceneGroups,
         parserFn: _parserFn$Query$PlaylistSceneGroups,
       );

  final OnQueryComplete$Query$PlaylistSceneGroups? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$PlaylistSceneGroups
    extends graphql.WatchQueryOptions<Query$PlaylistSceneGroups> {
  WatchOptions$Query$PlaylistSceneGroups({
    String? operationName,
    Variables$Query$PlaylistSceneGroups? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PlaylistSceneGroups? typedOptimisticResult,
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
         document: documentNodeQueryPlaylistSceneGroups,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$PlaylistSceneGroups,
       );
}

class FetchMoreOptions$Query$PlaylistSceneGroups
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$PlaylistSceneGroups({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$PlaylistSceneGroups? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryPlaylistSceneGroups,
       );
}

extension ClientExtension$Query$PlaylistSceneGroups on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$PlaylistSceneGroups>>
  query$PlaylistSceneGroups([
    Options$Query$PlaylistSceneGroups? options,
  ]) async => await this.query(options ?? Options$Query$PlaylistSceneGroups());

  graphql.ObservableQuery<Query$PlaylistSceneGroups>
  watchQuery$PlaylistSceneGroups([
    WatchOptions$Query$PlaylistSceneGroups? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$PlaylistSceneGroups());

  void writeQuery$PlaylistSceneGroups({
    required Query$PlaylistSceneGroups data,
    Variables$Query$PlaylistSceneGroups? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryPlaylistSceneGroups,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$PlaylistSceneGroups? readQuery$PlaylistSceneGroups({
    Variables$Query$PlaylistSceneGroups? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryPlaylistSceneGroups,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$PlaylistSceneGroups.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$PlaylistSceneGroups>
useQuery$PlaylistSceneGroups([Options$Query$PlaylistSceneGroups? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$PlaylistSceneGroups());
graphql.ObservableQuery<Query$PlaylistSceneGroups>
useWatchQuery$PlaylistSceneGroups([
  WatchOptions$Query$PlaylistSceneGroups? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$PlaylistSceneGroups(),
);

class Query$PlaylistSceneGroups$Widget
    extends graphql_flutter.Query<Query$PlaylistSceneGroups> {
  Query$PlaylistSceneGroups$Widget({
    widgets.Key? key,
    Options$Query$PlaylistSceneGroups? options,
    required graphql_flutter.QueryBuilder<Query$PlaylistSceneGroups> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$PlaylistSceneGroups(),
         builder: builder,
       );
}

class Query$PlaylistSceneGroups$findScenes {
  Query$PlaylistSceneGroups$findScenes({
    required this.scenes,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$PlaylistSceneGroups$findScenes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$scenes = json['scenes'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistSceneGroups$findScenes(
      scenes: (l$scenes as List<dynamic>)
          .map(
            (e) => Fragment$PlaylistSceneLinks.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$PlaylistSceneLinks> scenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scenes = scenes;
    _resultData['scenes'] = l$scenes.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scenes = scenes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$scenes.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PlaylistSceneGroups$findScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scenes = scenes;
    final lOther$scenes = other.scenes;
    if (l$scenes.length != lOther$scenes.length) {
      return false;
    }
    for (int i = 0; i < l$scenes.length; i++) {
      final l$scenes$entry = l$scenes[i];
      final lOther$scenes$entry = lOther$scenes[i];
      if (l$scenes$entry != lOther$scenes$entry) {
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

extension UtilityExtension$Query$PlaylistSceneGroups$findScenes
    on Query$PlaylistSceneGroups$findScenes {
  CopyWith$Query$PlaylistSceneGroups$findScenes<
    Query$PlaylistSceneGroups$findScenes
  >
  get copyWith => CopyWith$Query$PlaylistSceneGroups$findScenes(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistSceneGroups$findScenes<TRes> {
  factory CopyWith$Query$PlaylistSceneGroups$findScenes(
    Query$PlaylistSceneGroups$findScenes instance,
    TRes Function(Query$PlaylistSceneGroups$findScenes) then,
  ) = _CopyWithImpl$Query$PlaylistSceneGroups$findScenes;

  factory CopyWith$Query$PlaylistSceneGroups$findScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistSceneGroups$findScenes;

  TRes call({List<Fragment$PlaylistSceneLinks>? scenes, String? $__typename});
  TRes scenes(
    Iterable<Fragment$PlaylistSceneLinks> Function(
      Iterable<
        CopyWith$Fragment$PlaylistSceneLinks<Fragment$PlaylistSceneLinks>
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$PlaylistSceneGroups$findScenes<TRes>
    implements CopyWith$Query$PlaylistSceneGroups$findScenes<TRes> {
  _CopyWithImpl$Query$PlaylistSceneGroups$findScenes(
    this._instance,
    this._then,
  );

  final Query$PlaylistSceneGroups$findScenes _instance;

  final TRes Function(Query$PlaylistSceneGroups$findScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? scenes = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$PlaylistSceneGroups$findScenes(
          scenes: scenes == _undefined || scenes == null
              ? _instance.scenes
              : (scenes as List<Fragment$PlaylistSceneLinks>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes scenes(
    Iterable<Fragment$PlaylistSceneLinks> Function(
      Iterable<
        CopyWith$Fragment$PlaylistSceneLinks<Fragment$PlaylistSceneLinks>
      >,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map(
        (e) => CopyWith$Fragment$PlaylistSceneLinks(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$PlaylistSceneGroups$findScenes<TRes>
    implements CopyWith$Query$PlaylistSceneGroups$findScenes<TRes> {
  _CopyWithStubImpl$Query$PlaylistSceneGroups$findScenes(this._res);

  TRes _res;

  call({List<Fragment$PlaylistSceneLinks>? scenes, String? $__typename}) =>
      _res;

  scenes(_fn) => _res;
}

class Variables$Query$PlaylistLastIndex {
  factory Variables$Query$PlaylistLastIndex({
    Input$SceneFilterType? scene_filter,
  }) => Variables$Query$PlaylistLastIndex._({
    if (scene_filter != null) r'scene_filter': scene_filter,
  });

  Variables$Query$PlaylistLastIndex._(this._$data);

  factory Variables$Query$PlaylistLastIndex.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('scene_filter')) {
      final l$scene_filter = data['scene_filter'];
      result$data['scene_filter'] = l$scene_filter == null
          ? null
          : Input$SceneFilterType.fromJson(
              (l$scene_filter as Map<String, dynamic>),
            );
    }
    return Variables$Query$PlaylistLastIndex._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$SceneFilterType? get scene_filter =>
      (_$data['scene_filter'] as Input$SceneFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('scene_filter')) {
      final l$scene_filter = scene_filter;
      result$data['scene_filter'] = l$scene_filter?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$PlaylistLastIndex<Variables$Query$PlaylistLastIndex>
  get copyWith => CopyWith$Variables$Query$PlaylistLastIndex(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$PlaylistLastIndex ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scene_filter = scene_filter;
    final lOther$scene_filter = other.scene_filter;
    if (_$data.containsKey('scene_filter') !=
        other._$data.containsKey('scene_filter')) {
      return false;
    }
    if (l$scene_filter != lOther$scene_filter) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$scene_filter = scene_filter;
    return Object.hashAll([
      _$data.containsKey('scene_filter') ? l$scene_filter : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$PlaylistLastIndex<TRes> {
  factory CopyWith$Variables$Query$PlaylistLastIndex(
    Variables$Query$PlaylistLastIndex instance,
    TRes Function(Variables$Query$PlaylistLastIndex) then,
  ) = _CopyWithImpl$Variables$Query$PlaylistLastIndex;

  factory CopyWith$Variables$Query$PlaylistLastIndex.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$PlaylistLastIndex;

  TRes call({Input$SceneFilterType? scene_filter});
}

class _CopyWithImpl$Variables$Query$PlaylistLastIndex<TRes>
    implements CopyWith$Variables$Query$PlaylistLastIndex<TRes> {
  _CopyWithImpl$Variables$Query$PlaylistLastIndex(this._instance, this._then);

  final Variables$Query$PlaylistLastIndex _instance;

  final TRes Function(Variables$Query$PlaylistLastIndex) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? scene_filter = _undefined}) => _then(
    Variables$Query$PlaylistLastIndex._({
      ..._instance._$data,
      if (scene_filter != _undefined)
        'scene_filter': (scene_filter as Input$SceneFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$PlaylistLastIndex<TRes>
    implements CopyWith$Variables$Query$PlaylistLastIndex<TRes> {
  _CopyWithStubImpl$Variables$Query$PlaylistLastIndex(this._res);

  TRes _res;

  call({Input$SceneFilterType? scene_filter}) => _res;
}

class Query$PlaylistLastIndex {
  Query$PlaylistLastIndex({
    required this.findScenes,
    this.$__typename = 'Query',
  });

  factory Query$PlaylistLastIndex.fromJson(Map<String, dynamic> json) {
    final l$findScenes = json['findScenes'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistLastIndex(
      findScenes: Query$PlaylistLastIndex$findScenes.fromJson(
        (l$findScenes as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$PlaylistLastIndex$findScenes findScenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findScenes = findScenes;
    _resultData['findScenes'] = l$findScenes.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findScenes = findScenes;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findScenes, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PlaylistLastIndex || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findScenes = findScenes;
    final lOther$findScenes = other.findScenes;
    if (l$findScenes != lOther$findScenes) {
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

extension UtilityExtension$Query$PlaylistLastIndex on Query$PlaylistLastIndex {
  CopyWith$Query$PlaylistLastIndex<Query$PlaylistLastIndex> get copyWith =>
      CopyWith$Query$PlaylistLastIndex(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistLastIndex<TRes> {
  factory CopyWith$Query$PlaylistLastIndex(
    Query$PlaylistLastIndex instance,
    TRes Function(Query$PlaylistLastIndex) then,
  ) = _CopyWithImpl$Query$PlaylistLastIndex;

  factory CopyWith$Query$PlaylistLastIndex.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistLastIndex;

  TRes call({
    Query$PlaylistLastIndex$findScenes? findScenes,
    String? $__typename,
  });
  CopyWith$Query$PlaylistLastIndex$findScenes<TRes> get findScenes;
}

class _CopyWithImpl$Query$PlaylistLastIndex<TRes>
    implements CopyWith$Query$PlaylistLastIndex<TRes> {
  _CopyWithImpl$Query$PlaylistLastIndex(this._instance, this._then);

  final Query$PlaylistLastIndex _instance;

  final TRes Function(Query$PlaylistLastIndex) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PlaylistLastIndex(
      findScenes: findScenes == _undefined || findScenes == null
          ? _instance.findScenes
          : (findScenes as Query$PlaylistLastIndex$findScenes),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$PlaylistLastIndex$findScenes<TRes> get findScenes {
    final local$findScenes = _instance.findScenes;
    return CopyWith$Query$PlaylistLastIndex$findScenes(
      local$findScenes,
      (e) => call(findScenes: e),
    );
  }
}

class _CopyWithStubImpl$Query$PlaylistLastIndex<TRes>
    implements CopyWith$Query$PlaylistLastIndex<TRes> {
  _CopyWithStubImpl$Query$PlaylistLastIndex(this._res);

  TRes _res;

  call({Query$PlaylistLastIndex$findScenes? findScenes, String? $__typename}) =>
      _res;

  CopyWith$Query$PlaylistLastIndex$findScenes<TRes> get findScenes =>
      CopyWith$Query$PlaylistLastIndex$findScenes.stub(_res);
}

const documentNodeQueryPlaylistLastIndex = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'PlaylistLastIndex'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'scene_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneFilterType'),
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
            name: NameNode(value: 'findScenes'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'scene_filter'),
                value: VariableNode(name: NameNode(value: 'scene_filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '1'),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'sort'),
                      value: StringValueNode(
                        value: 'group_scene_number',
                        isBlock: false,
                      ),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'direction'),
                      value: EnumValueNode(name: NameNode(value: 'DESC')),
                    ),
                  ],
                ),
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
                  name: NameNode(value: 'scenes'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'PlaylistSceneLinks'),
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
    fragmentDefinitionPlaylistSceneLinks,
  ],
);
Query$PlaylistLastIndex _parserFn$Query$PlaylistLastIndex(
  Map<String, dynamic> data,
) => Query$PlaylistLastIndex.fromJson(data);
typedef OnQueryComplete$Query$PlaylistLastIndex = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$PlaylistLastIndex?,
);

class Options$Query$PlaylistLastIndex
    extends graphql.QueryOptions<Query$PlaylistLastIndex> {
  Options$Query$PlaylistLastIndex({
    String? operationName,
    Variables$Query$PlaylistLastIndex? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PlaylistLastIndex? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$PlaylistLastIndex? onComplete,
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
                 data == null ? null : _parserFn$Query$PlaylistLastIndex(data),
               ),
         onError: onError,
         document: documentNodeQueryPlaylistLastIndex,
         parserFn: _parserFn$Query$PlaylistLastIndex,
       );

  final OnQueryComplete$Query$PlaylistLastIndex? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$PlaylistLastIndex
    extends graphql.WatchQueryOptions<Query$PlaylistLastIndex> {
  WatchOptions$Query$PlaylistLastIndex({
    String? operationName,
    Variables$Query$PlaylistLastIndex? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PlaylistLastIndex? typedOptimisticResult,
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
         document: documentNodeQueryPlaylistLastIndex,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$PlaylistLastIndex,
       );
}

class FetchMoreOptions$Query$PlaylistLastIndex
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$PlaylistLastIndex({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$PlaylistLastIndex? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryPlaylistLastIndex,
       );
}

extension ClientExtension$Query$PlaylistLastIndex on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$PlaylistLastIndex>> query$PlaylistLastIndex([
    Options$Query$PlaylistLastIndex? options,
  ]) async => await this.query(options ?? Options$Query$PlaylistLastIndex());

  graphql.ObservableQuery<Query$PlaylistLastIndex>
  watchQuery$PlaylistLastIndex([
    WatchOptions$Query$PlaylistLastIndex? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$PlaylistLastIndex());

  void writeQuery$PlaylistLastIndex({
    required Query$PlaylistLastIndex data,
    Variables$Query$PlaylistLastIndex? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryPlaylistLastIndex,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$PlaylistLastIndex? readQuery$PlaylistLastIndex({
    Variables$Query$PlaylistLastIndex? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryPlaylistLastIndex,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$PlaylistLastIndex.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$PlaylistLastIndex>
useQuery$PlaylistLastIndex([Options$Query$PlaylistLastIndex? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$PlaylistLastIndex());
graphql.ObservableQuery<Query$PlaylistLastIndex>
useWatchQuery$PlaylistLastIndex([
  WatchOptions$Query$PlaylistLastIndex? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$PlaylistLastIndex(),
);

class Query$PlaylistLastIndex$Widget
    extends graphql_flutter.Query<Query$PlaylistLastIndex> {
  Query$PlaylistLastIndex$Widget({
    widgets.Key? key,
    Options$Query$PlaylistLastIndex? options,
    required graphql_flutter.QueryBuilder<Query$PlaylistLastIndex> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$PlaylistLastIndex(),
         builder: builder,
       );
}

class Query$PlaylistLastIndex$findScenes {
  Query$PlaylistLastIndex$findScenes({
    required this.count,
    required this.scenes,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$PlaylistLastIndex$findScenes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$scenes = json['scenes'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistLastIndex$findScenes(
      count: (l$count as int),
      scenes: (l$scenes as List<dynamic>)
          .map(
            (e) => Fragment$PlaylistSceneLinks.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final List<Fragment$PlaylistSceneLinks> scenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$scenes = scenes;
    _resultData['scenes'] = l$scenes.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$scenes = scenes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$count,
      Object.hashAll(l$scenes.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PlaylistLastIndex$findScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
      return false;
    }
    final l$scenes = scenes;
    final lOther$scenes = other.scenes;
    if (l$scenes.length != lOther$scenes.length) {
      return false;
    }
    for (int i = 0; i < l$scenes.length; i++) {
      final l$scenes$entry = l$scenes[i];
      final lOther$scenes$entry = lOther$scenes[i];
      if (l$scenes$entry != lOther$scenes$entry) {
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

extension UtilityExtension$Query$PlaylistLastIndex$findScenes
    on Query$PlaylistLastIndex$findScenes {
  CopyWith$Query$PlaylistLastIndex$findScenes<
    Query$PlaylistLastIndex$findScenes
  >
  get copyWith => CopyWith$Query$PlaylistLastIndex$findScenes(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistLastIndex$findScenes<TRes> {
  factory CopyWith$Query$PlaylistLastIndex$findScenes(
    Query$PlaylistLastIndex$findScenes instance,
    TRes Function(Query$PlaylistLastIndex$findScenes) then,
  ) = _CopyWithImpl$Query$PlaylistLastIndex$findScenes;

  factory CopyWith$Query$PlaylistLastIndex$findScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistLastIndex$findScenes;

  TRes call({
    int? count,
    List<Fragment$PlaylistSceneLinks>? scenes,
    String? $__typename,
  });
  TRes scenes(
    Iterable<Fragment$PlaylistSceneLinks> Function(
      Iterable<
        CopyWith$Fragment$PlaylistSceneLinks<Fragment$PlaylistSceneLinks>
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$PlaylistLastIndex$findScenes<TRes>
    implements CopyWith$Query$PlaylistLastIndex$findScenes<TRes> {
  _CopyWithImpl$Query$PlaylistLastIndex$findScenes(this._instance, this._then);

  final Query$PlaylistLastIndex$findScenes _instance;

  final TRes Function(Query$PlaylistLastIndex$findScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? count = _undefined,
    Object? scenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PlaylistLastIndex$findScenes(
      count: count == _undefined || count == null
          ? _instance.count
          : (count as int),
      scenes: scenes == _undefined || scenes == null
          ? _instance.scenes
          : (scenes as List<Fragment$PlaylistSceneLinks>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scenes(
    Iterable<Fragment$PlaylistSceneLinks> Function(
      Iterable<
        CopyWith$Fragment$PlaylistSceneLinks<Fragment$PlaylistSceneLinks>
      >,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map(
        (e) => CopyWith$Fragment$PlaylistSceneLinks(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$PlaylistLastIndex$findScenes<TRes>
    implements CopyWith$Query$PlaylistLastIndex$findScenes<TRes> {
  _CopyWithStubImpl$Query$PlaylistLastIndex$findScenes(this._res);

  TRes _res;

  call({
    int? count,
    List<Fragment$PlaylistSceneLinks>? scenes,
    String? $__typename,
  }) => _res;

  scenes(_fn) => _res;
}

class Variables$Query$PlaylistWatched {
  factory Variables$Query$PlaylistWatched({
    Input$SceneFilterType? scene_filter,
    int? page,
    int? per_page,
  }) => Variables$Query$PlaylistWatched._({
    if (scene_filter != null) r'scene_filter': scene_filter,
    if (page != null) r'page': page,
    if (per_page != null) r'per_page': per_page,
  });

  Variables$Query$PlaylistWatched._(this._$data);

  factory Variables$Query$PlaylistWatched.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('scene_filter')) {
      final l$scene_filter = data['scene_filter'];
      result$data['scene_filter'] = l$scene_filter == null
          ? null
          : Input$SceneFilterType.fromJson(
              (l$scene_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('page')) {
      final l$page = data['page'];
      result$data['page'] = (l$page as int?);
    }
    if (data.containsKey('per_page')) {
      final l$per_page = data['per_page'];
      result$data['per_page'] = (l$per_page as int?);
    }
    return Variables$Query$PlaylistWatched._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$SceneFilterType? get scene_filter =>
      (_$data['scene_filter'] as Input$SceneFilterType?);

  int? get page => (_$data['page'] as int?);

  int? get per_page => (_$data['per_page'] as int?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('scene_filter')) {
      final l$scene_filter = scene_filter;
      result$data['scene_filter'] = l$scene_filter?.toJson();
    }
    if (_$data.containsKey('page')) {
      final l$page = page;
      result$data['page'] = l$page;
    }
    if (_$data.containsKey('per_page')) {
      final l$per_page = per_page;
      result$data['per_page'] = l$per_page;
    }
    return result$data;
  }

  CopyWith$Variables$Query$PlaylistWatched<Variables$Query$PlaylistWatched>
  get copyWith => CopyWith$Variables$Query$PlaylistWatched(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$PlaylistWatched ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scene_filter = scene_filter;
    final lOther$scene_filter = other.scene_filter;
    if (_$data.containsKey('scene_filter') !=
        other._$data.containsKey('scene_filter')) {
      return false;
    }
    if (l$scene_filter != lOther$scene_filter) {
      return false;
    }
    final l$page = page;
    final lOther$page = other.page;
    if (_$data.containsKey('page') != other._$data.containsKey('page')) {
      return false;
    }
    if (l$page != lOther$page) {
      return false;
    }
    final l$per_page = per_page;
    final lOther$per_page = other.per_page;
    if (_$data.containsKey('per_page') !=
        other._$data.containsKey('per_page')) {
      return false;
    }
    if (l$per_page != lOther$per_page) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$scene_filter = scene_filter;
    final l$page = page;
    final l$per_page = per_page;
    return Object.hashAll([
      _$data.containsKey('scene_filter') ? l$scene_filter : const {},
      _$data.containsKey('page') ? l$page : const {},
      _$data.containsKey('per_page') ? l$per_page : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$PlaylistWatched<TRes> {
  factory CopyWith$Variables$Query$PlaylistWatched(
    Variables$Query$PlaylistWatched instance,
    TRes Function(Variables$Query$PlaylistWatched) then,
  ) = _CopyWithImpl$Variables$Query$PlaylistWatched;

  factory CopyWith$Variables$Query$PlaylistWatched.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$PlaylistWatched;

  TRes call({Input$SceneFilterType? scene_filter, int? page, int? per_page});
}

class _CopyWithImpl$Variables$Query$PlaylistWatched<TRes>
    implements CopyWith$Variables$Query$PlaylistWatched<TRes> {
  _CopyWithImpl$Variables$Query$PlaylistWatched(this._instance, this._then);

  final Variables$Query$PlaylistWatched _instance;

  final TRes Function(Variables$Query$PlaylistWatched) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scene_filter = _undefined,
    Object? page = _undefined,
    Object? per_page = _undefined,
  }) => _then(
    Variables$Query$PlaylistWatched._({
      ..._instance._$data,
      if (scene_filter != _undefined)
        'scene_filter': (scene_filter as Input$SceneFilterType?),
      if (page != _undefined) 'page': (page as int?),
      if (per_page != _undefined) 'per_page': (per_page as int?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$PlaylistWatched<TRes>
    implements CopyWith$Variables$Query$PlaylistWatched<TRes> {
  _CopyWithStubImpl$Variables$Query$PlaylistWatched(this._res);

  TRes _res;

  call({Input$SceneFilterType? scene_filter, int? page, int? per_page}) => _res;
}

class Query$PlaylistWatched {
  Query$PlaylistWatched({required this.findScenes, this.$__typename = 'Query'});

  factory Query$PlaylistWatched.fromJson(Map<String, dynamic> json) {
    final l$findScenes = json['findScenes'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistWatched(
      findScenes: Query$PlaylistWatched$findScenes.fromJson(
        (l$findScenes as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$PlaylistWatched$findScenes findScenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findScenes = findScenes;
    _resultData['findScenes'] = l$findScenes.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findScenes = findScenes;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findScenes, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PlaylistWatched || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findScenes = findScenes;
    final lOther$findScenes = other.findScenes;
    if (l$findScenes != lOther$findScenes) {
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

extension UtilityExtension$Query$PlaylistWatched on Query$PlaylistWatched {
  CopyWith$Query$PlaylistWatched<Query$PlaylistWatched> get copyWith =>
      CopyWith$Query$PlaylistWatched(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistWatched<TRes> {
  factory CopyWith$Query$PlaylistWatched(
    Query$PlaylistWatched instance,
    TRes Function(Query$PlaylistWatched) then,
  ) = _CopyWithImpl$Query$PlaylistWatched;

  factory CopyWith$Query$PlaylistWatched.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistWatched;

  TRes call({
    Query$PlaylistWatched$findScenes? findScenes,
    String? $__typename,
  });
  CopyWith$Query$PlaylistWatched$findScenes<TRes> get findScenes;
}

class _CopyWithImpl$Query$PlaylistWatched<TRes>
    implements CopyWith$Query$PlaylistWatched<TRes> {
  _CopyWithImpl$Query$PlaylistWatched(this._instance, this._then);

  final Query$PlaylistWatched _instance;

  final TRes Function(Query$PlaylistWatched) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PlaylistWatched(
      findScenes: findScenes == _undefined || findScenes == null
          ? _instance.findScenes
          : (findScenes as Query$PlaylistWatched$findScenes),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$PlaylistWatched$findScenes<TRes> get findScenes {
    final local$findScenes = _instance.findScenes;
    return CopyWith$Query$PlaylistWatched$findScenes(
      local$findScenes,
      (e) => call(findScenes: e),
    );
  }
}

class _CopyWithStubImpl$Query$PlaylistWatched<TRes>
    implements CopyWith$Query$PlaylistWatched<TRes> {
  _CopyWithStubImpl$Query$PlaylistWatched(this._res);

  TRes _res;

  call({Query$PlaylistWatched$findScenes? findScenes, String? $__typename}) =>
      _res;

  CopyWith$Query$PlaylistWatched$findScenes<TRes> get findScenes =>
      CopyWith$Query$PlaylistWatched$findScenes.stub(_res);
}

const documentNodeQueryPlaylistWatched = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'PlaylistWatched'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'scene_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'page')),
          type: NamedTypeNode(name: NameNode(value: 'Int'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'per_page')),
          type: NamedTypeNode(name: NameNode(value: 'Int'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findScenes'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'scene_filter'),
                value: VariableNode(name: NameNode(value: 'scene_filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'page'),
                      value: VariableNode(name: NameNode(value: 'page')),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: VariableNode(name: NameNode(value: 'per_page')),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'sort'),
                      value: StringValueNode(
                        value: 'group_scene_number',
                        isBlock: false,
                      ),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'direction'),
                      value: EnumValueNode(name: NameNode(value: 'ASC')),
                    ),
                  ],
                ),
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
                  name: NameNode(value: 'scenes'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'PlaylistSceneLinks'),
                        directives: [],
                      ),
                      FieldNode(
                        name: NameNode(value: 'play_count'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'resume_time'),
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
    ),
    fragmentDefinitionPlaylistSceneLinks,
  ],
);
Query$PlaylistWatched _parserFn$Query$PlaylistWatched(
  Map<String, dynamic> data,
) => Query$PlaylistWatched.fromJson(data);
typedef OnQueryComplete$Query$PlaylistWatched = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$PlaylistWatched?,
);

class Options$Query$PlaylistWatched
    extends graphql.QueryOptions<Query$PlaylistWatched> {
  Options$Query$PlaylistWatched({
    String? operationName,
    Variables$Query$PlaylistWatched? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PlaylistWatched? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$PlaylistWatched? onComplete,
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
                 data == null ? null : _parserFn$Query$PlaylistWatched(data),
               ),
         onError: onError,
         document: documentNodeQueryPlaylistWatched,
         parserFn: _parserFn$Query$PlaylistWatched,
       );

  final OnQueryComplete$Query$PlaylistWatched? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$PlaylistWatched
    extends graphql.WatchQueryOptions<Query$PlaylistWatched> {
  WatchOptions$Query$PlaylistWatched({
    String? operationName,
    Variables$Query$PlaylistWatched? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PlaylistWatched? typedOptimisticResult,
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
         document: documentNodeQueryPlaylistWatched,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$PlaylistWatched,
       );
}

class FetchMoreOptions$Query$PlaylistWatched extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$PlaylistWatched({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$PlaylistWatched? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryPlaylistWatched,
       );
}

extension ClientExtension$Query$PlaylistWatched on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$PlaylistWatched>> query$PlaylistWatched([
    Options$Query$PlaylistWatched? options,
  ]) async => await this.query(options ?? Options$Query$PlaylistWatched());

  graphql.ObservableQuery<Query$PlaylistWatched> watchQuery$PlaylistWatched([
    WatchOptions$Query$PlaylistWatched? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$PlaylistWatched());

  void writeQuery$PlaylistWatched({
    required Query$PlaylistWatched data,
    Variables$Query$PlaylistWatched? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryPlaylistWatched),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$PlaylistWatched? readQuery$PlaylistWatched({
    Variables$Query$PlaylistWatched? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryPlaylistWatched,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$PlaylistWatched.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$PlaylistWatched>
useQuery$PlaylistWatched([Options$Query$PlaylistWatched? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$PlaylistWatched());
graphql.ObservableQuery<Query$PlaylistWatched> useWatchQuery$PlaylistWatched([
  WatchOptions$Query$PlaylistWatched? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$PlaylistWatched(),
);

class Query$PlaylistWatched$Widget
    extends graphql_flutter.Query<Query$PlaylistWatched> {
  Query$PlaylistWatched$Widget({
    widgets.Key? key,
    Options$Query$PlaylistWatched? options,
    required graphql_flutter.QueryBuilder<Query$PlaylistWatched> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$PlaylistWatched(),
         builder: builder,
       );
}

class Query$PlaylistWatched$findScenes {
  Query$PlaylistWatched$findScenes({
    required this.count,
    required this.scenes,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$PlaylistWatched$findScenes.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$scenes = json['scenes'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistWatched$findScenes(
      count: (l$count as int),
      scenes: (l$scenes as List<dynamic>)
          .map(
            (e) => Query$PlaylistWatched$findScenes$scenes.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final List<Query$PlaylistWatched$findScenes$scenes> scenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$scenes = scenes;
    _resultData['scenes'] = l$scenes.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$scenes = scenes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$count,
      Object.hashAll(l$scenes.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PlaylistWatched$findScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
      return false;
    }
    final l$scenes = scenes;
    final lOther$scenes = other.scenes;
    if (l$scenes.length != lOther$scenes.length) {
      return false;
    }
    for (int i = 0; i < l$scenes.length; i++) {
      final l$scenes$entry = l$scenes[i];
      final lOther$scenes$entry = lOther$scenes[i];
      if (l$scenes$entry != lOther$scenes$entry) {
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

extension UtilityExtension$Query$PlaylistWatched$findScenes
    on Query$PlaylistWatched$findScenes {
  CopyWith$Query$PlaylistWatched$findScenes<Query$PlaylistWatched$findScenes>
  get copyWith => CopyWith$Query$PlaylistWatched$findScenes(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistWatched$findScenes<TRes> {
  factory CopyWith$Query$PlaylistWatched$findScenes(
    Query$PlaylistWatched$findScenes instance,
    TRes Function(Query$PlaylistWatched$findScenes) then,
  ) = _CopyWithImpl$Query$PlaylistWatched$findScenes;

  factory CopyWith$Query$PlaylistWatched$findScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistWatched$findScenes;

  TRes call({
    int? count,
    List<Query$PlaylistWatched$findScenes$scenes>? scenes,
    String? $__typename,
  });
  TRes scenes(
    Iterable<Query$PlaylistWatched$findScenes$scenes> Function(
      Iterable<
        CopyWith$Query$PlaylistWatched$findScenes$scenes<
          Query$PlaylistWatched$findScenes$scenes
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$PlaylistWatched$findScenes<TRes>
    implements CopyWith$Query$PlaylistWatched$findScenes<TRes> {
  _CopyWithImpl$Query$PlaylistWatched$findScenes(this._instance, this._then);

  final Query$PlaylistWatched$findScenes _instance;

  final TRes Function(Query$PlaylistWatched$findScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? count = _undefined,
    Object? scenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PlaylistWatched$findScenes(
      count: count == _undefined || count == null
          ? _instance.count
          : (count as int),
      scenes: scenes == _undefined || scenes == null
          ? _instance.scenes
          : (scenes as List<Query$PlaylistWatched$findScenes$scenes>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scenes(
    Iterable<Query$PlaylistWatched$findScenes$scenes> Function(
      Iterable<
        CopyWith$Query$PlaylistWatched$findScenes$scenes<
          Query$PlaylistWatched$findScenes$scenes
        >
      >,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map(
        (e) => CopyWith$Query$PlaylistWatched$findScenes$scenes(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$PlaylistWatched$findScenes<TRes>
    implements CopyWith$Query$PlaylistWatched$findScenes<TRes> {
  _CopyWithStubImpl$Query$PlaylistWatched$findScenes(this._res);

  TRes _res;

  call({
    int? count,
    List<Query$PlaylistWatched$findScenes$scenes>? scenes,
    String? $__typename,
  }) => _res;

  scenes(_fn) => _res;
}

class Query$PlaylistWatched$findScenes$scenes
    implements Fragment$PlaylistSceneLinks {
  Query$PlaylistWatched$findScenes$scenes({
    required this.id,
    required this.groups,
    this.$__typename = 'Scene',
    this.play_count,
    this.resume_time,
  });

  factory Query$PlaylistWatched$findScenes$scenes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$groups = json['groups'];
    final l$$__typename = json['__typename'];
    final l$play_count = json['play_count'];
    final l$resume_time = json['resume_time'];
    return Query$PlaylistWatched$findScenes$scenes(
      id: (l$id as String),
      groups: (l$groups as List<dynamic>)
          .map(
            (e) => Query$PlaylistWatched$findScenes$scenes$groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
      play_count: (l$play_count as int?),
      resume_time: (l$resume_time as num?)?.toDouble(),
    );
  }

  final String id;

  final List<Query$PlaylistWatched$findScenes$scenes$groups> groups;

  final String $__typename;

  final int? play_count;

  final double? resume_time;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$groups = groups;
    _resultData['groups'] = l$groups.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$play_count = play_count;
    _resultData['play_count'] = l$play_count;
    final l$resume_time = resume_time;
    _resultData['resume_time'] = l$resume_time;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$groups = groups;
    final l$$__typename = $__typename;
    final l$play_count = play_count;
    final l$resume_time = resume_time;
    return Object.hashAll([
      l$id,
      Object.hashAll(l$groups.map((v) => v)),
      l$$__typename,
      l$play_count,
      l$resume_time,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PlaylistWatched$findScenes$scenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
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
    final l$play_count = play_count;
    final lOther$play_count = other.play_count;
    if (l$play_count != lOther$play_count) {
      return false;
    }
    final l$resume_time = resume_time;
    final lOther$resume_time = other.resume_time;
    if (l$resume_time != lOther$resume_time) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$PlaylistWatched$findScenes$scenes
    on Query$PlaylistWatched$findScenes$scenes {
  CopyWith$Query$PlaylistWatched$findScenes$scenes<
    Query$PlaylistWatched$findScenes$scenes
  >
  get copyWith =>
      CopyWith$Query$PlaylistWatched$findScenes$scenes(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistWatched$findScenes$scenes<TRes> {
  factory CopyWith$Query$PlaylistWatched$findScenes$scenes(
    Query$PlaylistWatched$findScenes$scenes instance,
    TRes Function(Query$PlaylistWatched$findScenes$scenes) then,
  ) = _CopyWithImpl$Query$PlaylistWatched$findScenes$scenes;

  factory CopyWith$Query$PlaylistWatched$findScenes$scenes.stub(TRes res) =
      _CopyWithStubImpl$Query$PlaylistWatched$findScenes$scenes;

  TRes call({
    String? id,
    List<Query$PlaylistWatched$findScenes$scenes$groups>? groups,
    String? $__typename,
    int? play_count,
    double? resume_time,
  });
  TRes groups(
    Iterable<Query$PlaylistWatched$findScenes$scenes$groups> Function(
      Iterable<
        CopyWith$Query$PlaylistWatched$findScenes$scenes$groups<
          Query$PlaylistWatched$findScenes$scenes$groups
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$PlaylistWatched$findScenes$scenes<TRes>
    implements CopyWith$Query$PlaylistWatched$findScenes$scenes<TRes> {
  _CopyWithImpl$Query$PlaylistWatched$findScenes$scenes(
    this._instance,
    this._then,
  );

  final Query$PlaylistWatched$findScenes$scenes _instance;

  final TRes Function(Query$PlaylistWatched$findScenes$scenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? groups = _undefined,
    Object? $__typename = _undefined,
    Object? play_count = _undefined,
    Object? resume_time = _undefined,
  }) => _then(
    Query$PlaylistWatched$findScenes$scenes(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      groups: groups == _undefined || groups == null
          ? _instance.groups
          : (groups as List<Query$PlaylistWatched$findScenes$scenes$groups>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      play_count: play_count == _undefined
          ? _instance.play_count
          : (play_count as int?),
      resume_time: resume_time == _undefined
          ? _instance.resume_time
          : (resume_time as double?),
    ),
  );

  TRes groups(
    Iterable<Query$PlaylistWatched$findScenes$scenes$groups> Function(
      Iterable<
        CopyWith$Query$PlaylistWatched$findScenes$scenes$groups<
          Query$PlaylistWatched$findScenes$scenes$groups
        >
      >,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map(
        (e) => CopyWith$Query$PlaylistWatched$findScenes$scenes$groups(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$PlaylistWatched$findScenes$scenes<TRes>
    implements CopyWith$Query$PlaylistWatched$findScenes$scenes<TRes> {
  _CopyWithStubImpl$Query$PlaylistWatched$findScenes$scenes(this._res);

  TRes _res;

  call({
    String? id,
    List<Query$PlaylistWatched$findScenes$scenes$groups>? groups,
    String? $__typename,
    int? play_count,
    double? resume_time,
  }) => _res;

  groups(_fn) => _res;
}

class Query$PlaylistWatched$findScenes$scenes$groups
    implements Fragment$PlaylistSceneLinks$groups {
  Query$PlaylistWatched$findScenes$scenes$groups({
    this.scene_index,
    required this.group,
    this.$__typename = 'SceneGroup',
  });

  factory Query$PlaylistWatched$findScenes$scenes$groups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$scene_index = json['scene_index'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistWatched$findScenes$scenes$groups(
      scene_index: (l$scene_index as int?),
      group: Query$PlaylistWatched$findScenes$scenes$groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final int? scene_index;

  final Query$PlaylistWatched$findScenes$scenes$groups$group group;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scene_index = scene_index;
    _resultData['scene_index'] = l$scene_index;
    final l$group = group;
    _resultData['group'] = l$group.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scene_index = scene_index;
    final l$group = group;
    final l$$__typename = $__typename;
    return Object.hashAll([l$scene_index, l$group, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PlaylistWatched$findScenes$scenes$groups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scene_index = scene_index;
    final lOther$scene_index = other.scene_index;
    if (l$scene_index != lOther$scene_index) {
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

extension UtilityExtension$Query$PlaylistWatched$findScenes$scenes$groups
    on Query$PlaylistWatched$findScenes$scenes$groups {
  CopyWith$Query$PlaylistWatched$findScenes$scenes$groups<
    Query$PlaylistWatched$findScenes$scenes$groups
  >
  get copyWith =>
      CopyWith$Query$PlaylistWatched$findScenes$scenes$groups(this, (i) => i);
}

abstract class CopyWith$Query$PlaylistWatched$findScenes$scenes$groups<TRes> {
  factory CopyWith$Query$PlaylistWatched$findScenes$scenes$groups(
    Query$PlaylistWatched$findScenes$scenes$groups instance,
    TRes Function(Query$PlaylistWatched$findScenes$scenes$groups) then,
  ) = _CopyWithImpl$Query$PlaylistWatched$findScenes$scenes$groups;

  factory CopyWith$Query$PlaylistWatched$findScenes$scenes$groups.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$PlaylistWatched$findScenes$scenes$groups;

  TRes call({
    int? scene_index,
    Query$PlaylistWatched$findScenes$scenes$groups$group? group,
    String? $__typename,
  });
  CopyWith$Query$PlaylistWatched$findScenes$scenes$groups$group<TRes> get group;
}

class _CopyWithImpl$Query$PlaylistWatched$findScenes$scenes$groups<TRes>
    implements CopyWith$Query$PlaylistWatched$findScenes$scenes$groups<TRes> {
  _CopyWithImpl$Query$PlaylistWatched$findScenes$scenes$groups(
    this._instance,
    this._then,
  );

  final Query$PlaylistWatched$findScenes$scenes$groups _instance;

  final TRes Function(Query$PlaylistWatched$findScenes$scenes$groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scene_index = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PlaylistWatched$findScenes$scenes$groups(
      scene_index: scene_index == _undefined
          ? _instance.scene_index
          : (scene_index as int?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Query$PlaylistWatched$findScenes$scenes$groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$PlaylistWatched$findScenes$scenes$groups$group<TRes>
  get group {
    final local$group = _instance.group;
    return CopyWith$Query$PlaylistWatched$findScenes$scenes$groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Query$PlaylistWatched$findScenes$scenes$groups<TRes>
    implements CopyWith$Query$PlaylistWatched$findScenes$scenes$groups<TRes> {
  _CopyWithStubImpl$Query$PlaylistWatched$findScenes$scenes$groups(this._res);

  TRes _res;

  call({
    int? scene_index,
    Query$PlaylistWatched$findScenes$scenes$groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Query$PlaylistWatched$findScenes$scenes$groups$group<TRes>
  get group =>
      CopyWith$Query$PlaylistWatched$findScenes$scenes$groups$group.stub(_res);
}

class Query$PlaylistWatched$findScenes$scenes$groups$group
    implements Fragment$PlaylistSceneLinks$groups$group {
  Query$PlaylistWatched$findScenes$scenes$groups$group({
    required this.id,
    this.$__typename = 'Group',
  });

  factory Query$PlaylistWatched$findScenes$scenes$groups$group.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$PlaylistWatched$findScenes$scenes$groups$group(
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
    if (other is! Query$PlaylistWatched$findScenes$scenes$groups$group ||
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

extension UtilityExtension$Query$PlaylistWatched$findScenes$scenes$groups$group
    on Query$PlaylistWatched$findScenes$scenes$groups$group {
  CopyWith$Query$PlaylistWatched$findScenes$scenes$groups$group<
    Query$PlaylistWatched$findScenes$scenes$groups$group
  >
  get copyWith => CopyWith$Query$PlaylistWatched$findScenes$scenes$groups$group(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Query$PlaylistWatched$findScenes$scenes$groups$group<
  TRes
> {
  factory CopyWith$Query$PlaylistWatched$findScenes$scenes$groups$group(
    Query$PlaylistWatched$findScenes$scenes$groups$group instance,
    TRes Function(Query$PlaylistWatched$findScenes$scenes$groups$group) then,
  ) = _CopyWithImpl$Query$PlaylistWatched$findScenes$scenes$groups$group;

  factory CopyWith$Query$PlaylistWatched$findScenes$scenes$groups$group.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$PlaylistWatched$findScenes$scenes$groups$group;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$PlaylistWatched$findScenes$scenes$groups$group<TRes>
    implements
        CopyWith$Query$PlaylistWatched$findScenes$scenes$groups$group<TRes> {
  _CopyWithImpl$Query$PlaylistWatched$findScenes$scenes$groups$group(
    this._instance,
    this._then,
  );

  final Query$PlaylistWatched$findScenes$scenes$groups$group _instance;

  final TRes Function(Query$PlaylistWatched$findScenes$scenes$groups$group)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$PlaylistWatched$findScenes$scenes$groups$group(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$PlaylistWatched$findScenes$scenes$groups$group<
  TRes
>
    implements
        CopyWith$Query$PlaylistWatched$findScenes$scenes$groups$group<TRes> {
  _CopyWithStubImpl$Query$PlaylistWatched$findScenes$scenes$groups$group(
    this._res,
  );

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Mutation$PlaylistTagCreate {
  factory Variables$Mutation$PlaylistTagCreate({
    required Input$TagCreateInput input,
  }) => Variables$Mutation$PlaylistTagCreate._({r'input': input});

  Variables$Mutation$PlaylistTagCreate._(this._$data);

  factory Variables$Mutation$PlaylistTagCreate.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$TagCreateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$PlaylistTagCreate._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$TagCreateInput get input => (_$data['input'] as Input$TagCreateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$PlaylistTagCreate<
    Variables$Mutation$PlaylistTagCreate
  >
  get copyWith => CopyWith$Variables$Mutation$PlaylistTagCreate(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$PlaylistTagCreate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$PlaylistTagCreate<TRes> {
  factory CopyWith$Variables$Mutation$PlaylistTagCreate(
    Variables$Mutation$PlaylistTagCreate instance,
    TRes Function(Variables$Mutation$PlaylistTagCreate) then,
  ) = _CopyWithImpl$Variables$Mutation$PlaylistTagCreate;

  factory CopyWith$Variables$Mutation$PlaylistTagCreate.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$PlaylistTagCreate;

  TRes call({Input$TagCreateInput? input});
}

class _CopyWithImpl$Variables$Mutation$PlaylistTagCreate<TRes>
    implements CopyWith$Variables$Mutation$PlaylistTagCreate<TRes> {
  _CopyWithImpl$Variables$Mutation$PlaylistTagCreate(
    this._instance,
    this._then,
  );

  final Variables$Mutation$PlaylistTagCreate _instance;

  final TRes Function(Variables$Mutation$PlaylistTagCreate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$PlaylistTagCreate._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$TagCreateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$PlaylistTagCreate<TRes>
    implements CopyWith$Variables$Mutation$PlaylistTagCreate<TRes> {
  _CopyWithStubImpl$Variables$Mutation$PlaylistTagCreate(this._res);

  TRes _res;

  call({Input$TagCreateInput? input}) => _res;
}

class Mutation$PlaylistTagCreate {
  Mutation$PlaylistTagCreate({this.tagCreate, this.$__typename = 'Mutation'});

  factory Mutation$PlaylistTagCreate.fromJson(Map<String, dynamic> json) {
    final l$tagCreate = json['tagCreate'];
    final l$$__typename = json['__typename'];
    return Mutation$PlaylistTagCreate(
      tagCreate: l$tagCreate == null
          ? null
          : Mutation$PlaylistTagCreate$tagCreate.fromJson(
              (l$tagCreate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$PlaylistTagCreate$tagCreate? tagCreate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$tagCreate = tagCreate;
    _resultData['tagCreate'] = l$tagCreate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$tagCreate = tagCreate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$tagCreate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PlaylistTagCreate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$tagCreate = tagCreate;
    final lOther$tagCreate = other.tagCreate;
    if (l$tagCreate != lOther$tagCreate) {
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

extension UtilityExtension$Mutation$PlaylistTagCreate
    on Mutation$PlaylistTagCreate {
  CopyWith$Mutation$PlaylistTagCreate<Mutation$PlaylistTagCreate>
  get copyWith => CopyWith$Mutation$PlaylistTagCreate(this, (i) => i);
}

abstract class CopyWith$Mutation$PlaylistTagCreate<TRes> {
  factory CopyWith$Mutation$PlaylistTagCreate(
    Mutation$PlaylistTagCreate instance,
    TRes Function(Mutation$PlaylistTagCreate) then,
  ) = _CopyWithImpl$Mutation$PlaylistTagCreate;

  factory CopyWith$Mutation$PlaylistTagCreate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$PlaylistTagCreate;

  TRes call({
    Mutation$PlaylistTagCreate$tagCreate? tagCreate,
    String? $__typename,
  });
  CopyWith$Mutation$PlaylistTagCreate$tagCreate<TRes> get tagCreate;
}

class _CopyWithImpl$Mutation$PlaylistTagCreate<TRes>
    implements CopyWith$Mutation$PlaylistTagCreate<TRes> {
  _CopyWithImpl$Mutation$PlaylistTagCreate(this._instance, this._then);

  final Mutation$PlaylistTagCreate _instance;

  final TRes Function(Mutation$PlaylistTagCreate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? tagCreate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$PlaylistTagCreate(
      tagCreate: tagCreate == _undefined
          ? _instance.tagCreate
          : (tagCreate as Mutation$PlaylistTagCreate$tagCreate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$PlaylistTagCreate$tagCreate<TRes> get tagCreate {
    final local$tagCreate = _instance.tagCreate;
    return local$tagCreate == null
        ? CopyWith$Mutation$PlaylistTagCreate$tagCreate.stub(_then(_instance))
        : CopyWith$Mutation$PlaylistTagCreate$tagCreate(
            local$tagCreate,
            (e) => call(tagCreate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$PlaylistTagCreate<TRes>
    implements CopyWith$Mutation$PlaylistTagCreate<TRes> {
  _CopyWithStubImpl$Mutation$PlaylistTagCreate(this._res);

  TRes _res;

  call({
    Mutation$PlaylistTagCreate$tagCreate? tagCreate,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$PlaylistTagCreate$tagCreate<TRes> get tagCreate =>
      CopyWith$Mutation$PlaylistTagCreate$tagCreate.stub(_res);
}

const documentNodeMutationPlaylistTagCreate = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'PlaylistTagCreate'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'TagCreateInput'),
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
            name: NameNode(value: 'tagCreate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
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
  ],
);
Mutation$PlaylistTagCreate _parserFn$Mutation$PlaylistTagCreate(
  Map<String, dynamic> data,
) => Mutation$PlaylistTagCreate.fromJson(data);
typedef OnMutationCompleted$Mutation$PlaylistTagCreate =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$PlaylistTagCreate?);

class Options$Mutation$PlaylistTagCreate
    extends graphql.MutationOptions<Mutation$PlaylistTagCreate> {
  Options$Mutation$PlaylistTagCreate({
    String? operationName,
    required Variables$Mutation$PlaylistTagCreate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistTagCreate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PlaylistTagCreate? onCompleted,
    graphql.OnMutationUpdate<Mutation$PlaylistTagCreate>? update,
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
                     : _parserFn$Mutation$PlaylistTagCreate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPlaylistTagCreate,
         parserFn: _parserFn$Mutation$PlaylistTagCreate,
       );

  final OnMutationCompleted$Mutation$PlaylistTagCreate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$PlaylistTagCreate
    extends graphql.WatchQueryOptions<Mutation$PlaylistTagCreate> {
  WatchOptions$Mutation$PlaylistTagCreate({
    String? operationName,
    required Variables$Mutation$PlaylistTagCreate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistTagCreate? typedOptimisticResult,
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
         document: documentNodeMutationPlaylistTagCreate,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$PlaylistTagCreate,
       );
}

extension ClientExtension$Mutation$PlaylistTagCreate on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$PlaylistTagCreate>>
  mutate$PlaylistTagCreate(Options$Mutation$PlaylistTagCreate options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$PlaylistTagCreate>
  watchMutation$PlaylistTagCreate(
    WatchOptions$Mutation$PlaylistTagCreate options,
  ) => this.watchMutation(options);
}

class Mutation$PlaylistTagCreate$HookResult {
  Mutation$PlaylistTagCreate$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$PlaylistTagCreate runMutation;

  final graphql.QueryResult<Mutation$PlaylistTagCreate> result;
}

Mutation$PlaylistTagCreate$HookResult useMutation$PlaylistTagCreate([
  WidgetOptions$Mutation$PlaylistTagCreate? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$PlaylistTagCreate(),
  );
  return Mutation$PlaylistTagCreate$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$PlaylistTagCreate>
useWatchMutation$PlaylistTagCreate(
  WatchOptions$Mutation$PlaylistTagCreate options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$PlaylistTagCreate
    extends graphql.MutationOptions<Mutation$PlaylistTagCreate> {
  WidgetOptions$Mutation$PlaylistTagCreate({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistTagCreate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PlaylistTagCreate? onCompleted,
    graphql.OnMutationUpdate<Mutation$PlaylistTagCreate>? update,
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
                     : _parserFn$Mutation$PlaylistTagCreate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPlaylistTagCreate,
         parserFn: _parserFn$Mutation$PlaylistTagCreate,
       );

  final OnMutationCompleted$Mutation$PlaylistTagCreate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$PlaylistTagCreate =
    graphql.MultiSourceResult<Mutation$PlaylistTagCreate> Function(
      Variables$Mutation$PlaylistTagCreate, {
      Object? optimisticResult,
      Mutation$PlaylistTagCreate? typedOptimisticResult,
    });
typedef Builder$Mutation$PlaylistTagCreate = widgets.Widget Function(
  RunMutation$Mutation$PlaylistTagCreate,
  graphql.QueryResult<Mutation$PlaylistTagCreate>?,
);

class Mutation$PlaylistTagCreate$Widget
    extends graphql_flutter.Mutation<Mutation$PlaylistTagCreate> {
  Mutation$PlaylistTagCreate$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$PlaylistTagCreate? options,
    required Builder$Mutation$PlaylistTagCreate builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$PlaylistTagCreate(),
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

class Mutation$PlaylistTagCreate$tagCreate {
  Mutation$PlaylistTagCreate$tagCreate({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Mutation$PlaylistTagCreate$tagCreate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Mutation$PlaylistTagCreate$tagCreate(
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
    if (other is! Mutation$PlaylistTagCreate$tagCreate ||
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

extension UtilityExtension$Mutation$PlaylistTagCreate$tagCreate
    on Mutation$PlaylistTagCreate$tagCreate {
  CopyWith$Mutation$PlaylistTagCreate$tagCreate<
    Mutation$PlaylistTagCreate$tagCreate
  >
  get copyWith => CopyWith$Mutation$PlaylistTagCreate$tagCreate(this, (i) => i);
}

abstract class CopyWith$Mutation$PlaylistTagCreate$tagCreate<TRes> {
  factory CopyWith$Mutation$PlaylistTagCreate$tagCreate(
    Mutation$PlaylistTagCreate$tagCreate instance,
    TRes Function(Mutation$PlaylistTagCreate$tagCreate) then,
  ) = _CopyWithImpl$Mutation$PlaylistTagCreate$tagCreate;

  factory CopyWith$Mutation$PlaylistTagCreate$tagCreate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$PlaylistTagCreate$tagCreate;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Mutation$PlaylistTagCreate$tagCreate<TRes>
    implements CopyWith$Mutation$PlaylistTagCreate$tagCreate<TRes> {
  _CopyWithImpl$Mutation$PlaylistTagCreate$tagCreate(
    this._instance,
    this._then,
  );

  final Mutation$PlaylistTagCreate$tagCreate _instance;

  final TRes Function(Mutation$PlaylistTagCreate$tagCreate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$PlaylistTagCreate$tagCreate(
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

class _CopyWithStubImpl$Mutation$PlaylistTagCreate$tagCreate<TRes>
    implements CopyWith$Mutation$PlaylistTagCreate$tagCreate<TRes> {
  _CopyWithStubImpl$Mutation$PlaylistTagCreate$tagCreate(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Variables$Mutation$PlaylistGroupCreate {
  factory Variables$Mutation$PlaylistGroupCreate({
    required Input$GroupCreateInput input,
  }) => Variables$Mutation$PlaylistGroupCreate._({r'input': input});

  Variables$Mutation$PlaylistGroupCreate._(this._$data);

  factory Variables$Mutation$PlaylistGroupCreate.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GroupCreateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$PlaylistGroupCreate._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GroupCreateInput get input =>
      (_$data['input'] as Input$GroupCreateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$PlaylistGroupCreate<
    Variables$Mutation$PlaylistGroupCreate
  >
  get copyWith =>
      CopyWith$Variables$Mutation$PlaylistGroupCreate(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$PlaylistGroupCreate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$PlaylistGroupCreate<TRes> {
  factory CopyWith$Variables$Mutation$PlaylistGroupCreate(
    Variables$Mutation$PlaylistGroupCreate instance,
    TRes Function(Variables$Mutation$PlaylistGroupCreate) then,
  ) = _CopyWithImpl$Variables$Mutation$PlaylistGroupCreate;

  factory CopyWith$Variables$Mutation$PlaylistGroupCreate.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$PlaylistGroupCreate;

  TRes call({Input$GroupCreateInput? input});
}

class _CopyWithImpl$Variables$Mutation$PlaylistGroupCreate<TRes>
    implements CopyWith$Variables$Mutation$PlaylistGroupCreate<TRes> {
  _CopyWithImpl$Variables$Mutation$PlaylistGroupCreate(
    this._instance,
    this._then,
  );

  final Variables$Mutation$PlaylistGroupCreate _instance;

  final TRes Function(Variables$Mutation$PlaylistGroupCreate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$PlaylistGroupCreate._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GroupCreateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$PlaylistGroupCreate<TRes>
    implements CopyWith$Variables$Mutation$PlaylistGroupCreate<TRes> {
  _CopyWithStubImpl$Variables$Mutation$PlaylistGroupCreate(this._res);

  TRes _res;

  call({Input$GroupCreateInput? input}) => _res;
}

class Mutation$PlaylistGroupCreate {
  Mutation$PlaylistGroupCreate({
    this.groupCreate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$PlaylistGroupCreate.fromJson(Map<String, dynamic> json) {
    final l$groupCreate = json['groupCreate'];
    final l$$__typename = json['__typename'];
    return Mutation$PlaylistGroupCreate(
      groupCreate: l$groupCreate == null
          ? null
          : Fragment$PlaylistGroupRow.fromJson(
              (l$groupCreate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$PlaylistGroupRow? groupCreate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$groupCreate = groupCreate;
    _resultData['groupCreate'] = l$groupCreate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$groupCreate = groupCreate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$groupCreate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PlaylistGroupCreate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$groupCreate = groupCreate;
    final lOther$groupCreate = other.groupCreate;
    if (l$groupCreate != lOther$groupCreate) {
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

extension UtilityExtension$Mutation$PlaylistGroupCreate
    on Mutation$PlaylistGroupCreate {
  CopyWith$Mutation$PlaylistGroupCreate<Mutation$PlaylistGroupCreate>
  get copyWith => CopyWith$Mutation$PlaylistGroupCreate(this, (i) => i);
}

abstract class CopyWith$Mutation$PlaylistGroupCreate<TRes> {
  factory CopyWith$Mutation$PlaylistGroupCreate(
    Mutation$PlaylistGroupCreate instance,
    TRes Function(Mutation$PlaylistGroupCreate) then,
  ) = _CopyWithImpl$Mutation$PlaylistGroupCreate;

  factory CopyWith$Mutation$PlaylistGroupCreate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$PlaylistGroupCreate;

  TRes call({Fragment$PlaylistGroupRow? groupCreate, String? $__typename});
  CopyWith$Fragment$PlaylistGroupRow<TRes> get groupCreate;
}

class _CopyWithImpl$Mutation$PlaylistGroupCreate<TRes>
    implements CopyWith$Mutation$PlaylistGroupCreate<TRes> {
  _CopyWithImpl$Mutation$PlaylistGroupCreate(this._instance, this._then);

  final Mutation$PlaylistGroupCreate _instance;

  final TRes Function(Mutation$PlaylistGroupCreate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? groupCreate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$PlaylistGroupCreate(
      groupCreate: groupCreate == _undefined
          ? _instance.groupCreate
          : (groupCreate as Fragment$PlaylistGroupRow?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$PlaylistGroupRow<TRes> get groupCreate {
    final local$groupCreate = _instance.groupCreate;
    return local$groupCreate == null
        ? CopyWith$Fragment$PlaylistGroupRow.stub(_then(_instance))
        : CopyWith$Fragment$PlaylistGroupRow(
            local$groupCreate,
            (e) => call(groupCreate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$PlaylistGroupCreate<TRes>
    implements CopyWith$Mutation$PlaylistGroupCreate<TRes> {
  _CopyWithStubImpl$Mutation$PlaylistGroupCreate(this._res);

  TRes _res;

  call({Fragment$PlaylistGroupRow? groupCreate, String? $__typename}) => _res;

  CopyWith$Fragment$PlaylistGroupRow<TRes> get groupCreate =>
      CopyWith$Fragment$PlaylistGroupRow.stub(_res);
}

const documentNodeMutationPlaylistGroupCreate = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'PlaylistGroupCreate'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GroupCreateInput'),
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
            name: NameNode(value: 'groupCreate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'PlaylistGroupRow'),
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
    fragmentDefinitionPlaylistGroupRow,
  ],
);
Mutation$PlaylistGroupCreate _parserFn$Mutation$PlaylistGroupCreate(
  Map<String, dynamic> data,
) => Mutation$PlaylistGroupCreate.fromJson(data);
typedef OnMutationCompleted$Mutation$PlaylistGroupCreate =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$PlaylistGroupCreate?,
    );

class Options$Mutation$PlaylistGroupCreate
    extends graphql.MutationOptions<Mutation$PlaylistGroupCreate> {
  Options$Mutation$PlaylistGroupCreate({
    String? operationName,
    required Variables$Mutation$PlaylistGroupCreate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistGroupCreate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PlaylistGroupCreate? onCompleted,
    graphql.OnMutationUpdate<Mutation$PlaylistGroupCreate>? update,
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
                     : _parserFn$Mutation$PlaylistGroupCreate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPlaylistGroupCreate,
         parserFn: _parserFn$Mutation$PlaylistGroupCreate,
       );

  final OnMutationCompleted$Mutation$PlaylistGroupCreate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$PlaylistGroupCreate
    extends graphql.WatchQueryOptions<Mutation$PlaylistGroupCreate> {
  WatchOptions$Mutation$PlaylistGroupCreate({
    String? operationName,
    required Variables$Mutation$PlaylistGroupCreate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistGroupCreate? typedOptimisticResult,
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
         document: documentNodeMutationPlaylistGroupCreate,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$PlaylistGroupCreate,
       );
}

extension ClientExtension$Mutation$PlaylistGroupCreate
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$PlaylistGroupCreate>>
  mutate$PlaylistGroupCreate(
    Options$Mutation$PlaylistGroupCreate options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$PlaylistGroupCreate>
  watchMutation$PlaylistGroupCreate(
    WatchOptions$Mutation$PlaylistGroupCreate options,
  ) => this.watchMutation(options);
}

class Mutation$PlaylistGroupCreate$HookResult {
  Mutation$PlaylistGroupCreate$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$PlaylistGroupCreate runMutation;

  final graphql.QueryResult<Mutation$PlaylistGroupCreate> result;
}

Mutation$PlaylistGroupCreate$HookResult useMutation$PlaylistGroupCreate([
  WidgetOptions$Mutation$PlaylistGroupCreate? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$PlaylistGroupCreate(),
  );
  return Mutation$PlaylistGroupCreate$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$PlaylistGroupCreate>
useWatchMutation$PlaylistGroupCreate(
  WatchOptions$Mutation$PlaylistGroupCreate options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$PlaylistGroupCreate
    extends graphql.MutationOptions<Mutation$PlaylistGroupCreate> {
  WidgetOptions$Mutation$PlaylistGroupCreate({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistGroupCreate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PlaylistGroupCreate? onCompleted,
    graphql.OnMutationUpdate<Mutation$PlaylistGroupCreate>? update,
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
                     : _parserFn$Mutation$PlaylistGroupCreate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPlaylistGroupCreate,
         parserFn: _parserFn$Mutation$PlaylistGroupCreate,
       );

  final OnMutationCompleted$Mutation$PlaylistGroupCreate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$PlaylistGroupCreate =
    graphql.MultiSourceResult<Mutation$PlaylistGroupCreate> Function(
      Variables$Mutation$PlaylistGroupCreate, {
      Object? optimisticResult,
      Mutation$PlaylistGroupCreate? typedOptimisticResult,
    });
typedef Builder$Mutation$PlaylistGroupCreate = widgets.Widget Function(
  RunMutation$Mutation$PlaylistGroupCreate,
  graphql.QueryResult<Mutation$PlaylistGroupCreate>?,
);

class Mutation$PlaylistGroupCreate$Widget
    extends graphql_flutter.Mutation<Mutation$PlaylistGroupCreate> {
  Mutation$PlaylistGroupCreate$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$PlaylistGroupCreate? options,
    required Builder$Mutation$PlaylistGroupCreate builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$PlaylistGroupCreate(),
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

class Variables$Mutation$PlaylistGroupUpdate {
  factory Variables$Mutation$PlaylistGroupUpdate({
    required Input$GroupUpdateInput input,
  }) => Variables$Mutation$PlaylistGroupUpdate._({r'input': input});

  Variables$Mutation$PlaylistGroupUpdate._(this._$data);

  factory Variables$Mutation$PlaylistGroupUpdate.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GroupUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$PlaylistGroupUpdate._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GroupUpdateInput get input =>
      (_$data['input'] as Input$GroupUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$PlaylistGroupUpdate<
    Variables$Mutation$PlaylistGroupUpdate
  >
  get copyWith =>
      CopyWith$Variables$Mutation$PlaylistGroupUpdate(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$PlaylistGroupUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$PlaylistGroupUpdate<TRes> {
  factory CopyWith$Variables$Mutation$PlaylistGroupUpdate(
    Variables$Mutation$PlaylistGroupUpdate instance,
    TRes Function(Variables$Mutation$PlaylistGroupUpdate) then,
  ) = _CopyWithImpl$Variables$Mutation$PlaylistGroupUpdate;

  factory CopyWith$Variables$Mutation$PlaylistGroupUpdate.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$PlaylistGroupUpdate;

  TRes call({Input$GroupUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$PlaylistGroupUpdate<TRes>
    implements CopyWith$Variables$Mutation$PlaylistGroupUpdate<TRes> {
  _CopyWithImpl$Variables$Mutation$PlaylistGroupUpdate(
    this._instance,
    this._then,
  );

  final Variables$Mutation$PlaylistGroupUpdate _instance;

  final TRes Function(Variables$Mutation$PlaylistGroupUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$PlaylistGroupUpdate._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GroupUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$PlaylistGroupUpdate<TRes>
    implements CopyWith$Variables$Mutation$PlaylistGroupUpdate<TRes> {
  _CopyWithStubImpl$Variables$Mutation$PlaylistGroupUpdate(this._res);

  TRes _res;

  call({Input$GroupUpdateInput? input}) => _res;
}

class Mutation$PlaylistGroupUpdate {
  Mutation$PlaylistGroupUpdate({
    this.groupUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$PlaylistGroupUpdate.fromJson(Map<String, dynamic> json) {
    final l$groupUpdate = json['groupUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$PlaylistGroupUpdate(
      groupUpdate: l$groupUpdate == null
          ? null
          : Mutation$PlaylistGroupUpdate$groupUpdate.fromJson(
              (l$groupUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$PlaylistGroupUpdate$groupUpdate? groupUpdate;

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
    if (other is! Mutation$PlaylistGroupUpdate ||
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

extension UtilityExtension$Mutation$PlaylistGroupUpdate
    on Mutation$PlaylistGroupUpdate {
  CopyWith$Mutation$PlaylistGroupUpdate<Mutation$PlaylistGroupUpdate>
  get copyWith => CopyWith$Mutation$PlaylistGroupUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$PlaylistGroupUpdate<TRes> {
  factory CopyWith$Mutation$PlaylistGroupUpdate(
    Mutation$PlaylistGroupUpdate instance,
    TRes Function(Mutation$PlaylistGroupUpdate) then,
  ) = _CopyWithImpl$Mutation$PlaylistGroupUpdate;

  factory CopyWith$Mutation$PlaylistGroupUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$PlaylistGroupUpdate;

  TRes call({
    Mutation$PlaylistGroupUpdate$groupUpdate? groupUpdate,
    String? $__typename,
  });
  CopyWith$Mutation$PlaylistGroupUpdate$groupUpdate<TRes> get groupUpdate;
}

class _CopyWithImpl$Mutation$PlaylistGroupUpdate<TRes>
    implements CopyWith$Mutation$PlaylistGroupUpdate<TRes> {
  _CopyWithImpl$Mutation$PlaylistGroupUpdate(this._instance, this._then);

  final Mutation$PlaylistGroupUpdate _instance;

  final TRes Function(Mutation$PlaylistGroupUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? groupUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$PlaylistGroupUpdate(
      groupUpdate: groupUpdate == _undefined
          ? _instance.groupUpdate
          : (groupUpdate as Mutation$PlaylistGroupUpdate$groupUpdate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$PlaylistGroupUpdate$groupUpdate<TRes> get groupUpdate {
    final local$groupUpdate = _instance.groupUpdate;
    return local$groupUpdate == null
        ? CopyWith$Mutation$PlaylistGroupUpdate$groupUpdate.stub(
            _then(_instance),
          )
        : CopyWith$Mutation$PlaylistGroupUpdate$groupUpdate(
            local$groupUpdate,
            (e) => call(groupUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$PlaylistGroupUpdate<TRes>
    implements CopyWith$Mutation$PlaylistGroupUpdate<TRes> {
  _CopyWithStubImpl$Mutation$PlaylistGroupUpdate(this._res);

  TRes _res;

  call({
    Mutation$PlaylistGroupUpdate$groupUpdate? groupUpdate,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$PlaylistGroupUpdate$groupUpdate<TRes> get groupUpdate =>
      CopyWith$Mutation$PlaylistGroupUpdate$groupUpdate.stub(_res);
}

const documentNodeMutationPlaylistGroupUpdate = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'PlaylistGroupUpdate'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GroupUpdateInput'),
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
            name: NameNode(value: 'groupUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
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
Mutation$PlaylistGroupUpdate _parserFn$Mutation$PlaylistGroupUpdate(
  Map<String, dynamic> data,
) => Mutation$PlaylistGroupUpdate.fromJson(data);
typedef OnMutationCompleted$Mutation$PlaylistGroupUpdate =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$PlaylistGroupUpdate?,
    );

class Options$Mutation$PlaylistGroupUpdate
    extends graphql.MutationOptions<Mutation$PlaylistGroupUpdate> {
  Options$Mutation$PlaylistGroupUpdate({
    String? operationName,
    required Variables$Mutation$PlaylistGroupUpdate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistGroupUpdate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PlaylistGroupUpdate? onCompleted,
    graphql.OnMutationUpdate<Mutation$PlaylistGroupUpdate>? update,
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
                     : _parserFn$Mutation$PlaylistGroupUpdate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPlaylistGroupUpdate,
         parserFn: _parserFn$Mutation$PlaylistGroupUpdate,
       );

  final OnMutationCompleted$Mutation$PlaylistGroupUpdate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$PlaylistGroupUpdate
    extends graphql.WatchQueryOptions<Mutation$PlaylistGroupUpdate> {
  WatchOptions$Mutation$PlaylistGroupUpdate({
    String? operationName,
    required Variables$Mutation$PlaylistGroupUpdate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistGroupUpdate? typedOptimisticResult,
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
         document: documentNodeMutationPlaylistGroupUpdate,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$PlaylistGroupUpdate,
       );
}

extension ClientExtension$Mutation$PlaylistGroupUpdate
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$PlaylistGroupUpdate>>
  mutate$PlaylistGroupUpdate(
    Options$Mutation$PlaylistGroupUpdate options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$PlaylistGroupUpdate>
  watchMutation$PlaylistGroupUpdate(
    WatchOptions$Mutation$PlaylistGroupUpdate options,
  ) => this.watchMutation(options);
}

class Mutation$PlaylistGroupUpdate$HookResult {
  Mutation$PlaylistGroupUpdate$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$PlaylistGroupUpdate runMutation;

  final graphql.QueryResult<Mutation$PlaylistGroupUpdate> result;
}

Mutation$PlaylistGroupUpdate$HookResult useMutation$PlaylistGroupUpdate([
  WidgetOptions$Mutation$PlaylistGroupUpdate? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$PlaylistGroupUpdate(),
  );
  return Mutation$PlaylistGroupUpdate$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$PlaylistGroupUpdate>
useWatchMutation$PlaylistGroupUpdate(
  WatchOptions$Mutation$PlaylistGroupUpdate options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$PlaylistGroupUpdate
    extends graphql.MutationOptions<Mutation$PlaylistGroupUpdate> {
  WidgetOptions$Mutation$PlaylistGroupUpdate({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistGroupUpdate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PlaylistGroupUpdate? onCompleted,
    graphql.OnMutationUpdate<Mutation$PlaylistGroupUpdate>? update,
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
                     : _parserFn$Mutation$PlaylistGroupUpdate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPlaylistGroupUpdate,
         parserFn: _parserFn$Mutation$PlaylistGroupUpdate,
       );

  final OnMutationCompleted$Mutation$PlaylistGroupUpdate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$PlaylistGroupUpdate =
    graphql.MultiSourceResult<Mutation$PlaylistGroupUpdate> Function(
      Variables$Mutation$PlaylistGroupUpdate, {
      Object? optimisticResult,
      Mutation$PlaylistGroupUpdate? typedOptimisticResult,
    });
typedef Builder$Mutation$PlaylistGroupUpdate = widgets.Widget Function(
  RunMutation$Mutation$PlaylistGroupUpdate,
  graphql.QueryResult<Mutation$PlaylistGroupUpdate>?,
);

class Mutation$PlaylistGroupUpdate$Widget
    extends graphql_flutter.Mutation<Mutation$PlaylistGroupUpdate> {
  Mutation$PlaylistGroupUpdate$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$PlaylistGroupUpdate? options,
    required Builder$Mutation$PlaylistGroupUpdate builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$PlaylistGroupUpdate(),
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

class Mutation$PlaylistGroupUpdate$groupUpdate {
  Mutation$PlaylistGroupUpdate$groupUpdate({
    required this.id,
    this.$__typename = 'Group',
  });

  factory Mutation$PlaylistGroupUpdate$groupUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$PlaylistGroupUpdate$groupUpdate(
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
    if (other is! Mutation$PlaylistGroupUpdate$groupUpdate ||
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

extension UtilityExtension$Mutation$PlaylistGroupUpdate$groupUpdate
    on Mutation$PlaylistGroupUpdate$groupUpdate {
  CopyWith$Mutation$PlaylistGroupUpdate$groupUpdate<
    Mutation$PlaylistGroupUpdate$groupUpdate
  >
  get copyWith =>
      CopyWith$Mutation$PlaylistGroupUpdate$groupUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$PlaylistGroupUpdate$groupUpdate<TRes> {
  factory CopyWith$Mutation$PlaylistGroupUpdate$groupUpdate(
    Mutation$PlaylistGroupUpdate$groupUpdate instance,
    TRes Function(Mutation$PlaylistGroupUpdate$groupUpdate) then,
  ) = _CopyWithImpl$Mutation$PlaylistGroupUpdate$groupUpdate;

  factory CopyWith$Mutation$PlaylistGroupUpdate$groupUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$PlaylistGroupUpdate$groupUpdate;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Mutation$PlaylistGroupUpdate$groupUpdate<TRes>
    implements CopyWith$Mutation$PlaylistGroupUpdate$groupUpdate<TRes> {
  _CopyWithImpl$Mutation$PlaylistGroupUpdate$groupUpdate(
    this._instance,
    this._then,
  );

  final Mutation$PlaylistGroupUpdate$groupUpdate _instance;

  final TRes Function(Mutation$PlaylistGroupUpdate$groupUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$PlaylistGroupUpdate$groupUpdate(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$PlaylistGroupUpdate$groupUpdate<TRes>
    implements CopyWith$Mutation$PlaylistGroupUpdate$groupUpdate<TRes> {
  _CopyWithStubImpl$Mutation$PlaylistGroupUpdate$groupUpdate(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Mutation$PlaylistScenesUpdate {
  factory Variables$Mutation$PlaylistScenesUpdate({
    required List<Input$SceneUpdateInput> input,
  }) => Variables$Mutation$PlaylistScenesUpdate._({r'input': input});

  Variables$Mutation$PlaylistScenesUpdate._(this._$data);

  factory Variables$Mutation$PlaylistScenesUpdate.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = (l$input as List<dynamic>)
        .map(
          (e) => Input$SceneUpdateInput.fromJson((e as Map<String, dynamic>)),
        )
        .toList();
    return Variables$Mutation$PlaylistScenesUpdate._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input$SceneUpdateInput> get input =>
      (_$data['input'] as List<Input$SceneUpdateInput>);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.map((e) => e.toJson()).toList();
    return result$data;
  }

  CopyWith$Variables$Mutation$PlaylistScenesUpdate<
    Variables$Mutation$PlaylistScenesUpdate
  >
  get copyWith =>
      CopyWith$Variables$Mutation$PlaylistScenesUpdate(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$PlaylistScenesUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input.length != lOther$input.length) {
      return false;
    }
    for (int i = 0; i < l$input.length; i++) {
      final l$input$entry = l$input[i];
      final lOther$input$entry = lOther$input[i];
      if (l$input$entry != lOther$input$entry) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([Object.hashAll(l$input.map((v) => v))]);
  }
}

abstract class CopyWith$Variables$Mutation$PlaylistScenesUpdate<TRes> {
  factory CopyWith$Variables$Mutation$PlaylistScenesUpdate(
    Variables$Mutation$PlaylistScenesUpdate instance,
    TRes Function(Variables$Mutation$PlaylistScenesUpdate) then,
  ) = _CopyWithImpl$Variables$Mutation$PlaylistScenesUpdate;

  factory CopyWith$Variables$Mutation$PlaylistScenesUpdate.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$PlaylistScenesUpdate;

  TRes call({List<Input$SceneUpdateInput>? input});
}

class _CopyWithImpl$Variables$Mutation$PlaylistScenesUpdate<TRes>
    implements CopyWith$Variables$Mutation$PlaylistScenesUpdate<TRes> {
  _CopyWithImpl$Variables$Mutation$PlaylistScenesUpdate(
    this._instance,
    this._then,
  );

  final Variables$Mutation$PlaylistScenesUpdate _instance;

  final TRes Function(Variables$Mutation$PlaylistScenesUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$PlaylistScenesUpdate._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as List<Input$SceneUpdateInput>),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$PlaylistScenesUpdate<TRes>
    implements CopyWith$Variables$Mutation$PlaylistScenesUpdate<TRes> {
  _CopyWithStubImpl$Variables$Mutation$PlaylistScenesUpdate(this._res);

  TRes _res;

  call({List<Input$SceneUpdateInput>? input}) => _res;
}

class Mutation$PlaylistScenesUpdate {
  Mutation$PlaylistScenesUpdate({
    this.scenesUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$PlaylistScenesUpdate.fromJson(Map<String, dynamic> json) {
    final l$scenesUpdate = json['scenesUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$PlaylistScenesUpdate(
      scenesUpdate: (l$scenesUpdate as List<dynamic>?)
          ?.map(
            (e) => e == null
                ? null
                : Mutation$PlaylistScenesUpdate$scenesUpdate.fromJson(
                    (e as Map<String, dynamic>),
                  ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Mutation$PlaylistScenesUpdate$scenesUpdate?>? scenesUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scenesUpdate = scenesUpdate;
    _resultData['scenesUpdate'] = l$scenesUpdate
        ?.map((e) => e?.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scenesUpdate = scenesUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$scenesUpdate == null
          ? null
          : Object.hashAll(l$scenesUpdate.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PlaylistScenesUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scenesUpdate = scenesUpdate;
    final lOther$scenesUpdate = other.scenesUpdate;
    if (l$scenesUpdate != null && lOther$scenesUpdate != null) {
      if (l$scenesUpdate.length != lOther$scenesUpdate.length) {
        return false;
      }
      for (int i = 0; i < l$scenesUpdate.length; i++) {
        final l$scenesUpdate$entry = l$scenesUpdate[i];
        final lOther$scenesUpdate$entry = lOther$scenesUpdate[i];
        if (l$scenesUpdate$entry != lOther$scenesUpdate$entry) {
          return false;
        }
      }
    } else if (l$scenesUpdate != lOther$scenesUpdate) {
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

extension UtilityExtension$Mutation$PlaylistScenesUpdate
    on Mutation$PlaylistScenesUpdate {
  CopyWith$Mutation$PlaylistScenesUpdate<Mutation$PlaylistScenesUpdate>
  get copyWith => CopyWith$Mutation$PlaylistScenesUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$PlaylistScenesUpdate<TRes> {
  factory CopyWith$Mutation$PlaylistScenesUpdate(
    Mutation$PlaylistScenesUpdate instance,
    TRes Function(Mutation$PlaylistScenesUpdate) then,
  ) = _CopyWithImpl$Mutation$PlaylistScenesUpdate;

  factory CopyWith$Mutation$PlaylistScenesUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$PlaylistScenesUpdate;

  TRes call({
    List<Mutation$PlaylistScenesUpdate$scenesUpdate?>? scenesUpdate,
    String? $__typename,
  });
  TRes scenesUpdate(
    Iterable<Mutation$PlaylistScenesUpdate$scenesUpdate?>? Function(
      Iterable<
        CopyWith$Mutation$PlaylistScenesUpdate$scenesUpdate<
          Mutation$PlaylistScenesUpdate$scenesUpdate
        >?
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl$Mutation$PlaylistScenesUpdate<TRes>
    implements CopyWith$Mutation$PlaylistScenesUpdate<TRes> {
  _CopyWithImpl$Mutation$PlaylistScenesUpdate(this._instance, this._then);

  final Mutation$PlaylistScenesUpdate _instance;

  final TRes Function(Mutation$PlaylistScenesUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scenesUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$PlaylistScenesUpdate(
      scenesUpdate: scenesUpdate == _undefined
          ? _instance.scenesUpdate
          : (scenesUpdate
                as List<Mutation$PlaylistScenesUpdate$scenesUpdate?>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scenesUpdate(
    Iterable<Mutation$PlaylistScenesUpdate$scenesUpdate?>? Function(
      Iterable<
        CopyWith$Mutation$PlaylistScenesUpdate$scenesUpdate<
          Mutation$PlaylistScenesUpdate$scenesUpdate
        >?
      >?,
    )
    _fn,
  ) => call(
    scenesUpdate: _fn(
      _instance.scenesUpdate?.map(
        (e) => e == null
            ? null
            : CopyWith$Mutation$PlaylistScenesUpdate$scenesUpdate(e, (i) => i),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Mutation$PlaylistScenesUpdate<TRes>
    implements CopyWith$Mutation$PlaylistScenesUpdate<TRes> {
  _CopyWithStubImpl$Mutation$PlaylistScenesUpdate(this._res);

  TRes _res;

  call({
    List<Mutation$PlaylistScenesUpdate$scenesUpdate?>? scenesUpdate,
    String? $__typename,
  }) => _res;

  scenesUpdate(_fn) => _res;
}

const documentNodeMutationPlaylistScenesUpdate = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'PlaylistScenesUpdate'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: ListTypeNode(
            type: NamedTypeNode(
              name: NameNode(value: 'SceneUpdateInput'),
              isNonNull: true,
            ),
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
            name: NameNode(value: 'scenesUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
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
Mutation$PlaylistScenesUpdate _parserFn$Mutation$PlaylistScenesUpdate(
  Map<String, dynamic> data,
) => Mutation$PlaylistScenesUpdate.fromJson(data);
typedef OnMutationCompleted$Mutation$PlaylistScenesUpdate =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$PlaylistScenesUpdate?,
    );

class Options$Mutation$PlaylistScenesUpdate
    extends graphql.MutationOptions<Mutation$PlaylistScenesUpdate> {
  Options$Mutation$PlaylistScenesUpdate({
    String? operationName,
    required Variables$Mutation$PlaylistScenesUpdate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistScenesUpdate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PlaylistScenesUpdate? onCompleted,
    graphql.OnMutationUpdate<Mutation$PlaylistScenesUpdate>? update,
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
                     : _parserFn$Mutation$PlaylistScenesUpdate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPlaylistScenesUpdate,
         parserFn: _parserFn$Mutation$PlaylistScenesUpdate,
       );

  final OnMutationCompleted$Mutation$PlaylistScenesUpdate?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$PlaylistScenesUpdate
    extends graphql.WatchQueryOptions<Mutation$PlaylistScenesUpdate> {
  WatchOptions$Mutation$PlaylistScenesUpdate({
    String? operationName,
    required Variables$Mutation$PlaylistScenesUpdate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistScenesUpdate? typedOptimisticResult,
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
         document: documentNodeMutationPlaylistScenesUpdate,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$PlaylistScenesUpdate,
       );
}

extension ClientExtension$Mutation$PlaylistScenesUpdate
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$PlaylistScenesUpdate>>
  mutate$PlaylistScenesUpdate(
    Options$Mutation$PlaylistScenesUpdate options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$PlaylistScenesUpdate>
  watchMutation$PlaylistScenesUpdate(
    WatchOptions$Mutation$PlaylistScenesUpdate options,
  ) => this.watchMutation(options);
}

class Mutation$PlaylistScenesUpdate$HookResult {
  Mutation$PlaylistScenesUpdate$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$PlaylistScenesUpdate runMutation;

  final graphql.QueryResult<Mutation$PlaylistScenesUpdate> result;
}

Mutation$PlaylistScenesUpdate$HookResult useMutation$PlaylistScenesUpdate([
  WidgetOptions$Mutation$PlaylistScenesUpdate? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$PlaylistScenesUpdate(),
  );
  return Mutation$PlaylistScenesUpdate$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$PlaylistScenesUpdate>
useWatchMutation$PlaylistScenesUpdate(
  WatchOptions$Mutation$PlaylistScenesUpdate options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$PlaylistScenesUpdate
    extends graphql.MutationOptions<Mutation$PlaylistScenesUpdate> {
  WidgetOptions$Mutation$PlaylistScenesUpdate({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistScenesUpdate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PlaylistScenesUpdate? onCompleted,
    graphql.OnMutationUpdate<Mutation$PlaylistScenesUpdate>? update,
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
                     : _parserFn$Mutation$PlaylistScenesUpdate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPlaylistScenesUpdate,
         parserFn: _parserFn$Mutation$PlaylistScenesUpdate,
       );

  final OnMutationCompleted$Mutation$PlaylistScenesUpdate?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$PlaylistScenesUpdate =
    graphql.MultiSourceResult<Mutation$PlaylistScenesUpdate> Function(
      Variables$Mutation$PlaylistScenesUpdate, {
      Object? optimisticResult,
      Mutation$PlaylistScenesUpdate? typedOptimisticResult,
    });
typedef Builder$Mutation$PlaylistScenesUpdate = widgets.Widget Function(
  RunMutation$Mutation$PlaylistScenesUpdate,
  graphql.QueryResult<Mutation$PlaylistScenesUpdate>?,
);

class Mutation$PlaylistScenesUpdate$Widget
    extends graphql_flutter.Mutation<Mutation$PlaylistScenesUpdate> {
  Mutation$PlaylistScenesUpdate$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$PlaylistScenesUpdate? options,
    required Builder$Mutation$PlaylistScenesUpdate builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$PlaylistScenesUpdate(),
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

class Mutation$PlaylistScenesUpdate$scenesUpdate {
  Mutation$PlaylistScenesUpdate$scenesUpdate({
    required this.id,
    this.$__typename = 'Scene',
  });

  factory Mutation$PlaylistScenesUpdate$scenesUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$PlaylistScenesUpdate$scenesUpdate(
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
    if (other is! Mutation$PlaylistScenesUpdate$scenesUpdate ||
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

extension UtilityExtension$Mutation$PlaylistScenesUpdate$scenesUpdate
    on Mutation$PlaylistScenesUpdate$scenesUpdate {
  CopyWith$Mutation$PlaylistScenesUpdate$scenesUpdate<
    Mutation$PlaylistScenesUpdate$scenesUpdate
  >
  get copyWith =>
      CopyWith$Mutation$PlaylistScenesUpdate$scenesUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$PlaylistScenesUpdate$scenesUpdate<TRes> {
  factory CopyWith$Mutation$PlaylistScenesUpdate$scenesUpdate(
    Mutation$PlaylistScenesUpdate$scenesUpdate instance,
    TRes Function(Mutation$PlaylistScenesUpdate$scenesUpdate) then,
  ) = _CopyWithImpl$Mutation$PlaylistScenesUpdate$scenesUpdate;

  factory CopyWith$Mutation$PlaylistScenesUpdate$scenesUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$PlaylistScenesUpdate$scenesUpdate;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Mutation$PlaylistScenesUpdate$scenesUpdate<TRes>
    implements CopyWith$Mutation$PlaylistScenesUpdate$scenesUpdate<TRes> {
  _CopyWithImpl$Mutation$PlaylistScenesUpdate$scenesUpdate(
    this._instance,
    this._then,
  );

  final Mutation$PlaylistScenesUpdate$scenesUpdate _instance;

  final TRes Function(Mutation$PlaylistScenesUpdate$scenesUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$PlaylistScenesUpdate$scenesUpdate(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$PlaylistScenesUpdate$scenesUpdate<TRes>
    implements CopyWith$Mutation$PlaylistScenesUpdate$scenesUpdate<TRes> {
  _CopyWithStubImpl$Mutation$PlaylistScenesUpdate$scenesUpdate(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Mutation$PlaylistReorderSubGroups {
  factory Variables$Mutation$PlaylistReorderSubGroups({
    required Input$ReorderSubGroupsInput input,
  }) => Variables$Mutation$PlaylistReorderSubGroups._({r'input': input});

  Variables$Mutation$PlaylistReorderSubGroups._(this._$data);

  factory Variables$Mutation$PlaylistReorderSubGroups.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$ReorderSubGroupsInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$PlaylistReorderSubGroups._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ReorderSubGroupsInput get input =>
      (_$data['input'] as Input$ReorderSubGroupsInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$PlaylistReorderSubGroups<
    Variables$Mutation$PlaylistReorderSubGroups
  >
  get copyWith =>
      CopyWith$Variables$Mutation$PlaylistReorderSubGroups(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$PlaylistReorderSubGroups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$PlaylistReorderSubGroups<TRes> {
  factory CopyWith$Variables$Mutation$PlaylistReorderSubGroups(
    Variables$Mutation$PlaylistReorderSubGroups instance,
    TRes Function(Variables$Mutation$PlaylistReorderSubGroups) then,
  ) = _CopyWithImpl$Variables$Mutation$PlaylistReorderSubGroups;

  factory CopyWith$Variables$Mutation$PlaylistReorderSubGroups.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$PlaylistReorderSubGroups;

  TRes call({Input$ReorderSubGroupsInput? input});
}

class _CopyWithImpl$Variables$Mutation$PlaylistReorderSubGroups<TRes>
    implements CopyWith$Variables$Mutation$PlaylistReorderSubGroups<TRes> {
  _CopyWithImpl$Variables$Mutation$PlaylistReorderSubGroups(
    this._instance,
    this._then,
  );

  final Variables$Mutation$PlaylistReorderSubGroups _instance;

  final TRes Function(Variables$Mutation$PlaylistReorderSubGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$PlaylistReorderSubGroups._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$ReorderSubGroupsInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$PlaylistReorderSubGroups<TRes>
    implements CopyWith$Variables$Mutation$PlaylistReorderSubGroups<TRes> {
  _CopyWithStubImpl$Variables$Mutation$PlaylistReorderSubGroups(this._res);

  TRes _res;

  call({Input$ReorderSubGroupsInput? input}) => _res;
}

class Mutation$PlaylistReorderSubGroups {
  Mutation$PlaylistReorderSubGroups({
    required this.reorderSubGroups,
    this.$__typename = 'Mutation',
  });

  factory Mutation$PlaylistReorderSubGroups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$reorderSubGroups = json['reorderSubGroups'];
    final l$$__typename = json['__typename'];
    return Mutation$PlaylistReorderSubGroups(
      reorderSubGroups: (l$reorderSubGroups as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool reorderSubGroups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$reorderSubGroups = reorderSubGroups;
    _resultData['reorderSubGroups'] = l$reorderSubGroups;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$reorderSubGroups = reorderSubGroups;
    final l$$__typename = $__typename;
    return Object.hashAll([l$reorderSubGroups, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PlaylistReorderSubGroups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$reorderSubGroups = reorderSubGroups;
    final lOther$reorderSubGroups = other.reorderSubGroups;
    if (l$reorderSubGroups != lOther$reorderSubGroups) {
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

extension UtilityExtension$Mutation$PlaylistReorderSubGroups
    on Mutation$PlaylistReorderSubGroups {
  CopyWith$Mutation$PlaylistReorderSubGroups<Mutation$PlaylistReorderSubGroups>
  get copyWith => CopyWith$Mutation$PlaylistReorderSubGroups(this, (i) => i);
}

abstract class CopyWith$Mutation$PlaylistReorderSubGroups<TRes> {
  factory CopyWith$Mutation$PlaylistReorderSubGroups(
    Mutation$PlaylistReorderSubGroups instance,
    TRes Function(Mutation$PlaylistReorderSubGroups) then,
  ) = _CopyWithImpl$Mutation$PlaylistReorderSubGroups;

  factory CopyWith$Mutation$PlaylistReorderSubGroups.stub(TRes res) =
      _CopyWithStubImpl$Mutation$PlaylistReorderSubGroups;

  TRes call({bool? reorderSubGroups, String? $__typename});
}

class _CopyWithImpl$Mutation$PlaylistReorderSubGroups<TRes>
    implements CopyWith$Mutation$PlaylistReorderSubGroups<TRes> {
  _CopyWithImpl$Mutation$PlaylistReorderSubGroups(this._instance, this._then);

  final Mutation$PlaylistReorderSubGroups _instance;

  final TRes Function(Mutation$PlaylistReorderSubGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? reorderSubGroups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$PlaylistReorderSubGroups(
      reorderSubGroups:
          reorderSubGroups == _undefined || reorderSubGroups == null
          ? _instance.reorderSubGroups
          : (reorderSubGroups as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$PlaylistReorderSubGroups<TRes>
    implements CopyWith$Mutation$PlaylistReorderSubGroups<TRes> {
  _CopyWithStubImpl$Mutation$PlaylistReorderSubGroups(this._res);

  TRes _res;

  call({bool? reorderSubGroups, String? $__typename}) => _res;
}

const documentNodeMutationPlaylistReorderSubGroups = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'PlaylistReorderSubGroups'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ReorderSubGroupsInput'),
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
            name: NameNode(value: 'reorderSubGroups'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$PlaylistReorderSubGroups _parserFn$Mutation$PlaylistReorderSubGroups(
  Map<String, dynamic> data,
) => Mutation$PlaylistReorderSubGroups.fromJson(data);
typedef OnMutationCompleted$Mutation$PlaylistReorderSubGroups =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$PlaylistReorderSubGroups?,
    );

class Options$Mutation$PlaylistReorderSubGroups
    extends graphql.MutationOptions<Mutation$PlaylistReorderSubGroups> {
  Options$Mutation$PlaylistReorderSubGroups({
    String? operationName,
    required Variables$Mutation$PlaylistReorderSubGroups variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistReorderSubGroups? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PlaylistReorderSubGroups? onCompleted,
    graphql.OnMutationUpdate<Mutation$PlaylistReorderSubGroups>? update,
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
                     : _parserFn$Mutation$PlaylistReorderSubGroups(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPlaylistReorderSubGroups,
         parserFn: _parserFn$Mutation$PlaylistReorderSubGroups,
       );

  final OnMutationCompleted$Mutation$PlaylistReorderSubGroups?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$PlaylistReorderSubGroups
    extends graphql.WatchQueryOptions<Mutation$PlaylistReorderSubGroups> {
  WatchOptions$Mutation$PlaylistReorderSubGroups({
    String? operationName,
    required Variables$Mutation$PlaylistReorderSubGroups variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistReorderSubGroups? typedOptimisticResult,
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
         document: documentNodeMutationPlaylistReorderSubGroups,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$PlaylistReorderSubGroups,
       );
}

extension ClientExtension$Mutation$PlaylistReorderSubGroups
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$PlaylistReorderSubGroups>>
  mutate$PlaylistReorderSubGroups(
    Options$Mutation$PlaylistReorderSubGroups options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$PlaylistReorderSubGroups>
  watchMutation$PlaylistReorderSubGroups(
    WatchOptions$Mutation$PlaylistReorderSubGroups options,
  ) => this.watchMutation(options);
}

class Mutation$PlaylistReorderSubGroups$HookResult {
  Mutation$PlaylistReorderSubGroups$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$PlaylistReorderSubGroups runMutation;

  final graphql.QueryResult<Mutation$PlaylistReorderSubGroups> result;
}

Mutation$PlaylistReorderSubGroups$HookResult
useMutation$PlaylistReorderSubGroups([
  WidgetOptions$Mutation$PlaylistReorderSubGroups? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$PlaylistReorderSubGroups(),
  );
  return Mutation$PlaylistReorderSubGroups$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$PlaylistReorderSubGroups>
useWatchMutation$PlaylistReorderSubGroups(
  WatchOptions$Mutation$PlaylistReorderSubGroups options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$PlaylistReorderSubGroups
    extends graphql.MutationOptions<Mutation$PlaylistReorderSubGroups> {
  WidgetOptions$Mutation$PlaylistReorderSubGroups({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PlaylistReorderSubGroups? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PlaylistReorderSubGroups? onCompleted,
    graphql.OnMutationUpdate<Mutation$PlaylistReorderSubGroups>? update,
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
                     : _parserFn$Mutation$PlaylistReorderSubGroups(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPlaylistReorderSubGroups,
         parserFn: _parserFn$Mutation$PlaylistReorderSubGroups,
       );

  final OnMutationCompleted$Mutation$PlaylistReorderSubGroups?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$PlaylistReorderSubGroups =
    graphql.MultiSourceResult<Mutation$PlaylistReorderSubGroups> Function(
      Variables$Mutation$PlaylistReorderSubGroups, {
      Object? optimisticResult,
      Mutation$PlaylistReorderSubGroups? typedOptimisticResult,
    });
typedef Builder$Mutation$PlaylistReorderSubGroups = widgets.Widget Function(
  RunMutation$Mutation$PlaylistReorderSubGroups,
  graphql.QueryResult<Mutation$PlaylistReorderSubGroups>?,
);

class Mutation$PlaylistReorderSubGroups$Widget
    extends graphql_flutter.Mutation<Mutation$PlaylistReorderSubGroups> {
  Mutation$PlaylistReorderSubGroups$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$PlaylistReorderSubGroups? options,
    required Builder$Mutation$PlaylistReorderSubGroups builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$PlaylistReorderSubGroups(),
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
