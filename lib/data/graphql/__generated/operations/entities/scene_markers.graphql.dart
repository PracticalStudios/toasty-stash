import '../../schema/types/filters.graphql.dart';
import 'common.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

import 'scenes.graphql.dart';

class Fragment$SceneMarkerCard {
  Fragment$SceneMarkerCard({
    required this.id,
    required this.title,
    required this.seconds,
    this.end_seconds,
    required this.stream,
    required this.preview,
    required this.screenshot,
    required this.created_at,
    required this.updated_at,
    required this.primary_tag,
    required this.tags,
    required this.scene,
    this.$__typename = 'SceneMarker',
  });

  factory Fragment$SceneMarkerCard.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$seconds = json['seconds'];
    final l$end_seconds = json['end_seconds'];
    final l$stream = json['stream'];
    final l$preview = json['preview'];
    final l$screenshot = json['screenshot'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$primary_tag = json['primary_tag'];
    final l$tags = json['tags'];
    final l$scene = json['scene'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneMarkerCard(
      id: (l$id as String),
      title: (l$title as String),
      seconds: (l$seconds as num).toDouble(),
      end_seconds: (l$end_seconds as num?)?.toDouble(),
      stream: (l$stream as String),
      preview: (l$preview as String),
      screenshot: (l$screenshot as String),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      primary_tag: Fragment$SceneMarkerCard$primary_tag.fromJson(
        (l$primary_tag as Map<String, dynamic>),
      ),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Fragment$SceneMarkerCard$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      scene: Fragment$SceneMarkerCard$scene.fromJson(
        (l$scene as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String title;

  final double seconds;

  final double? end_seconds;

  final String stream;

  final String preview;

  final String screenshot;

  final DateTime created_at;

  final DateTime updated_at;

  final Fragment$SceneMarkerCard$primary_tag primary_tag;

  final List<Fragment$SceneMarkerCard$tags> tags;

  final Fragment$SceneMarkerCard$scene scene;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$seconds = seconds;
    _resultData['seconds'] = l$seconds;
    final l$end_seconds = end_seconds;
    _resultData['end_seconds'] = l$end_seconds;
    final l$stream = stream;
    _resultData['stream'] = l$stream;
    final l$preview = preview;
    _resultData['preview'] = l$preview;
    final l$screenshot = screenshot;
    _resultData['screenshot'] = l$screenshot;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$primary_tag = primary_tag;
    _resultData['primary_tag'] = l$primary_tag.toJson();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$scene = scene;
    _resultData['scene'] = l$scene.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$seconds = seconds;
    final l$end_seconds = end_seconds;
    final l$stream = stream;
    final l$preview = preview;
    final l$screenshot = screenshot;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$primary_tag = primary_tag;
    final l$tags = tags;
    final l$scene = scene;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$seconds,
      l$end_seconds,
      l$stream,
      l$preview,
      l$screenshot,
      l$created_at,
      l$updated_at,
      l$primary_tag,
      Object.hashAll(l$tags.map((v) => v)),
      l$scene,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneMarkerCard ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$title = title;
    final lOther$title = other.title;
    if (l$title != lOther$title) {
      return false;
    }
    final l$seconds = seconds;
    final lOther$seconds = other.seconds;
    if (l$seconds != lOther$seconds) {
      return false;
    }
    final l$end_seconds = end_seconds;
    final lOther$end_seconds = other.end_seconds;
    if (l$end_seconds != lOther$end_seconds) {
      return false;
    }
    final l$stream = stream;
    final lOther$stream = other.stream;
    if (l$stream != lOther$stream) {
      return false;
    }
    final l$preview = preview;
    final lOther$preview = other.preview;
    if (l$preview != lOther$preview) {
      return false;
    }
    final l$screenshot = screenshot;
    final lOther$screenshot = other.screenshot;
    if (l$screenshot != lOther$screenshot) {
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
    final l$primary_tag = primary_tag;
    final lOther$primary_tag = other.primary_tag;
    if (l$primary_tag != lOther$primary_tag) {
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
    final l$scene = scene;
    final lOther$scene = other.scene;
    if (l$scene != lOther$scene) {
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

extension UtilityExtension$Fragment$SceneMarkerCard
    on Fragment$SceneMarkerCard {
  CopyWith$Fragment$SceneMarkerCard<Fragment$SceneMarkerCard> get copyWith =>
      CopyWith$Fragment$SceneMarkerCard(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerCard<TRes> {
  factory CopyWith$Fragment$SceneMarkerCard(
    Fragment$SceneMarkerCard instance,
    TRes Function(Fragment$SceneMarkerCard) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerCard;

  factory CopyWith$Fragment$SceneMarkerCard.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerCard;

  TRes call({
    String? id,
    String? title,
    double? seconds,
    double? end_seconds,
    String? stream,
    String? preview,
    String? screenshot,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$SceneMarkerCard$primary_tag? primary_tag,
    List<Fragment$SceneMarkerCard$tags>? tags,
    Fragment$SceneMarkerCard$scene? scene,
    String? $__typename,
  });
  CopyWith$Fragment$SceneMarkerCard$primary_tag<TRes> get primary_tag;
  TRes tags(
    Iterable<Fragment$SceneMarkerCard$tags> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerCard$tags<Fragment$SceneMarkerCard$tags>
      >,
    )
    _fn,
  );
  CopyWith$Fragment$SceneMarkerCard$scene<TRes> get scene;
}

class _CopyWithImpl$Fragment$SceneMarkerCard<TRes>
    implements CopyWith$Fragment$SceneMarkerCard<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerCard(this._instance, this._then);

  final Fragment$SceneMarkerCard _instance;

  final TRes Function(Fragment$SceneMarkerCard) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? seconds = _undefined,
    Object? end_seconds = _undefined,
    Object? stream = _undefined,
    Object? preview = _undefined,
    Object? screenshot = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? primary_tag = _undefined,
    Object? tags = _undefined,
    Object? scene = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneMarkerCard(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined || title == null
          ? _instance.title
          : (title as String),
      seconds: seconds == _undefined || seconds == null
          ? _instance.seconds
          : (seconds as double),
      end_seconds: end_seconds == _undefined
          ? _instance.end_seconds
          : (end_seconds as double?),
      stream: stream == _undefined || stream == null
          ? _instance.stream
          : (stream as String),
      preview: preview == _undefined || preview == null
          ? _instance.preview
          : (preview as String),
      screenshot: screenshot == _undefined || screenshot == null
          ? _instance.screenshot
          : (screenshot as String),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      primary_tag: primary_tag == _undefined || primary_tag == null
          ? _instance.primary_tag
          : (primary_tag as Fragment$SceneMarkerCard$primary_tag),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$SceneMarkerCard$tags>),
      scene: scene == _undefined || scene == null
          ? _instance.scene
          : (scene as Fragment$SceneMarkerCard$scene),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SceneMarkerCard$primary_tag<TRes> get primary_tag {
    final local$primary_tag = _instance.primary_tag;
    return CopyWith$Fragment$SceneMarkerCard$primary_tag(
      local$primary_tag,
      (e) => call(primary_tag: e),
    );
  }

  TRes tags(
    Iterable<Fragment$SceneMarkerCard$tags> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerCard$tags<Fragment$SceneMarkerCard$tags>
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$SceneMarkerCard$tags(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$SceneMarkerCard$scene<TRes> get scene {
    final local$scene = _instance.scene;
    return CopyWith$Fragment$SceneMarkerCard$scene(
      local$scene,
      (e) => call(scene: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$SceneMarkerCard<TRes>
    implements CopyWith$Fragment$SceneMarkerCard<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerCard(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    double? seconds,
    double? end_seconds,
    String? stream,
    String? preview,
    String? screenshot,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$SceneMarkerCard$primary_tag? primary_tag,
    List<Fragment$SceneMarkerCard$tags>? tags,
    Fragment$SceneMarkerCard$scene? scene,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$SceneMarkerCard$primary_tag<TRes> get primary_tag =>
      CopyWith$Fragment$SceneMarkerCard$primary_tag.stub(_res);

  tags(_fn) => _res;

  CopyWith$Fragment$SceneMarkerCard$scene<TRes> get scene =>
      CopyWith$Fragment$SceneMarkerCard$scene.stub(_res);
}

const fragmentDefinitionSceneMarkerCard = FragmentDefinitionNode(
  name: NameNode(value: 'SceneMarkerCard'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'SceneMarker'), isNonNull: false),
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
        name: NameNode(value: 'title'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'seconds'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'end_seconds'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'stream'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'preview'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'screenshot'),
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
        name: NameNode(value: 'primary_tag'),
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
        name: NameNode(value: 'scene'),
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
              name: NameNode(value: 'title'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'files'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: SelectionSetNode(
                selections: [
                  FieldNode(
                    name: NameNode(value: 'basename'),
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
              name: NameNode(value: 'paths'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: SelectionSetNode(
                selections: [
                  FieldNode(
                    name: NameNode(value: 'screenshot'),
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
const documentNodeFragmentSceneMarkerCard = DocumentNode(
  definitions: [fragmentDefinitionSceneMarkerCard],
);

extension ClientExtension$Fragment$SceneMarkerCard on graphql.GraphQLClient {
  void writeFragment$SceneMarkerCard({
    required Fragment$SceneMarkerCard data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'SceneMarkerCard',
        document: documentNodeFragmentSceneMarkerCard,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$SceneMarkerCard? readFragment$SceneMarkerCard({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'SceneMarkerCard',
          document: documentNodeFragmentSceneMarkerCard,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$SceneMarkerCard.fromJson(result);
  }
}

class Fragment$SceneMarkerCard$primary_tag {
  Fragment$SceneMarkerCard$primary_tag({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$SceneMarkerCard$primary_tag.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneMarkerCard$primary_tag(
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
    if (other is! Fragment$SceneMarkerCard$primary_tag ||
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

extension UtilityExtension$Fragment$SceneMarkerCard$primary_tag
    on Fragment$SceneMarkerCard$primary_tag {
  CopyWith$Fragment$SceneMarkerCard$primary_tag<
    Fragment$SceneMarkerCard$primary_tag
  >
  get copyWith => CopyWith$Fragment$SceneMarkerCard$primary_tag(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerCard$primary_tag<TRes> {
  factory CopyWith$Fragment$SceneMarkerCard$primary_tag(
    Fragment$SceneMarkerCard$primary_tag instance,
    TRes Function(Fragment$SceneMarkerCard$primary_tag) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerCard$primary_tag;

  factory CopyWith$Fragment$SceneMarkerCard$primary_tag.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerCard$primary_tag;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneMarkerCard$primary_tag<TRes>
    implements CopyWith$Fragment$SceneMarkerCard$primary_tag<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerCard$primary_tag(
    this._instance,
    this._then,
  );

  final Fragment$SceneMarkerCard$primary_tag _instance;

  final TRes Function(Fragment$SceneMarkerCard$primary_tag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneMarkerCard$primary_tag(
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

class _CopyWithStubImpl$Fragment$SceneMarkerCard$primary_tag<TRes>
    implements CopyWith$Fragment$SceneMarkerCard$primary_tag<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerCard$primary_tag(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$SceneMarkerCard$tags {
  Fragment$SceneMarkerCard$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$SceneMarkerCard$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneMarkerCard$tags(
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
    if (other is! Fragment$SceneMarkerCard$tags ||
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

extension UtilityExtension$Fragment$SceneMarkerCard$tags
    on Fragment$SceneMarkerCard$tags {
  CopyWith$Fragment$SceneMarkerCard$tags<Fragment$SceneMarkerCard$tags>
  get copyWith => CopyWith$Fragment$SceneMarkerCard$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerCard$tags<TRes> {
  factory CopyWith$Fragment$SceneMarkerCard$tags(
    Fragment$SceneMarkerCard$tags instance,
    TRes Function(Fragment$SceneMarkerCard$tags) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerCard$tags;

  factory CopyWith$Fragment$SceneMarkerCard$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerCard$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneMarkerCard$tags<TRes>
    implements CopyWith$Fragment$SceneMarkerCard$tags<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerCard$tags(this._instance, this._then);

  final Fragment$SceneMarkerCard$tags _instance;

  final TRes Function(Fragment$SceneMarkerCard$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneMarkerCard$tags(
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

class _CopyWithStubImpl$Fragment$SceneMarkerCard$tags<TRes>
    implements CopyWith$Fragment$SceneMarkerCard$tags<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerCard$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$SceneMarkerCard$scene {
  Fragment$SceneMarkerCard$scene({
    required this.id,
    this.title,
    required this.files,
    required this.paths,
    this.$__typename = 'Scene',
  });

  factory Fragment$SceneMarkerCard$scene.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$files = json['files'];
    final l$paths = json['paths'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneMarkerCard$scene(
      id: (l$id as String),
      title: (l$title as String?),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$SceneMarkerCard$scene$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      paths: Fragment$SceneMarkerCard$scene$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final List<Fragment$SceneMarkerCard$scene$files> files;

  final Fragment$SceneMarkerCard$scene$paths paths;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$files = files;
    final l$paths = paths;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      Object.hashAll(l$files.map((v) => v)),
      l$paths,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneMarkerCard$scene ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$title = title;
    final lOther$title = other.title;
    if (l$title != lOther$title) {
      return false;
    }
    final l$files = files;
    final lOther$files = other.files;
    if (l$files.length != lOther$files.length) {
      return false;
    }
    for (int i = 0; i < l$files.length; i++) {
      final l$files$entry = l$files[i];
      final lOther$files$entry = lOther$files[i];
      if (l$files$entry != lOther$files$entry) {
        return false;
      }
    }
    final l$paths = paths;
    final lOther$paths = other.paths;
    if (l$paths != lOther$paths) {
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

extension UtilityExtension$Fragment$SceneMarkerCard$scene
    on Fragment$SceneMarkerCard$scene {
  CopyWith$Fragment$SceneMarkerCard$scene<Fragment$SceneMarkerCard$scene>
  get copyWith => CopyWith$Fragment$SceneMarkerCard$scene(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerCard$scene<TRes> {
  factory CopyWith$Fragment$SceneMarkerCard$scene(
    Fragment$SceneMarkerCard$scene instance,
    TRes Function(Fragment$SceneMarkerCard$scene) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerCard$scene;

  factory CopyWith$Fragment$SceneMarkerCard$scene.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerCard$scene;

  TRes call({
    String? id,
    String? title,
    List<Fragment$SceneMarkerCard$scene$files>? files,
    Fragment$SceneMarkerCard$scene$paths? paths,
    String? $__typename,
  });
  TRes files(
    Iterable<Fragment$SceneMarkerCard$scene$files> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerCard$scene$files<
          Fragment$SceneMarkerCard$scene$files
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$SceneMarkerCard$scene$paths<TRes> get paths;
}

class _CopyWithImpl$Fragment$SceneMarkerCard$scene<TRes>
    implements CopyWith$Fragment$SceneMarkerCard$scene<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerCard$scene(this._instance, this._then);

  final Fragment$SceneMarkerCard$scene _instance;

  final TRes Function(Fragment$SceneMarkerCard$scene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? files = _undefined,
    Object? paths = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneMarkerCard$scene(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$SceneMarkerCard$scene$files>),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$SceneMarkerCard$scene$paths),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes files(
    Iterable<Fragment$SceneMarkerCard$scene$files> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerCard$scene$files<
          Fragment$SceneMarkerCard$scene$files
        >
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$SceneMarkerCard$scene$files(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$SceneMarkerCard$scene$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$SceneMarkerCard$scene$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$SceneMarkerCard$scene<TRes>
    implements CopyWith$Fragment$SceneMarkerCard$scene<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerCard$scene(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    List<Fragment$SceneMarkerCard$scene$files>? files,
    Fragment$SceneMarkerCard$scene$paths? paths,
    String? $__typename,
  }) => _res;

  files(_fn) => _res;

  CopyWith$Fragment$SceneMarkerCard$scene$paths<TRes> get paths =>
      CopyWith$Fragment$SceneMarkerCard$scene$paths.stub(_res);
}

class Fragment$SceneMarkerCard$scene$files {
  Fragment$SceneMarkerCard$scene$files({
    required this.basename,
    required this.duration,
    this.$__typename = 'VideoFile',
  });

  factory Fragment$SceneMarkerCard$scene$files.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$basename = json['basename'];
    final l$duration = json['duration'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneMarkerCard$scene$files(
      basename: (l$basename as String),
      duration: (l$duration as num).toDouble(),
      $__typename: (l$$__typename as String),
    );
  }

  final String basename;

  final double duration;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$duration = duration;
    _resultData['duration'] = l$duration;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$basename = basename;
    final l$duration = duration;
    final l$$__typename = $__typename;
    return Object.hashAll([l$basename, l$duration, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneMarkerCard$scene$files ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$basename = basename;
    final lOther$basename = other.basename;
    if (l$basename != lOther$basename) {
      return false;
    }
    final l$duration = duration;
    final lOther$duration = other.duration;
    if (l$duration != lOther$duration) {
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

extension UtilityExtension$Fragment$SceneMarkerCard$scene$files
    on Fragment$SceneMarkerCard$scene$files {
  CopyWith$Fragment$SceneMarkerCard$scene$files<
    Fragment$SceneMarkerCard$scene$files
  >
  get copyWith => CopyWith$Fragment$SceneMarkerCard$scene$files(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerCard$scene$files<TRes> {
  factory CopyWith$Fragment$SceneMarkerCard$scene$files(
    Fragment$SceneMarkerCard$scene$files instance,
    TRes Function(Fragment$SceneMarkerCard$scene$files) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerCard$scene$files;

  factory CopyWith$Fragment$SceneMarkerCard$scene$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerCard$scene$files;

  TRes call({String? basename, double? duration, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneMarkerCard$scene$files<TRes>
    implements CopyWith$Fragment$SceneMarkerCard$scene$files<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerCard$scene$files(
    this._instance,
    this._then,
  );

  final Fragment$SceneMarkerCard$scene$files _instance;

  final TRes Function(Fragment$SceneMarkerCard$scene$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? basename = _undefined,
    Object? duration = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneMarkerCard$scene$files(
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      duration: duration == _undefined || duration == null
          ? _instance.duration
          : (duration as double),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SceneMarkerCard$scene$files<TRes>
    implements CopyWith$Fragment$SceneMarkerCard$scene$files<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerCard$scene$files(this._res);

  TRes _res;

  call({String? basename, double? duration, String? $__typename}) => _res;
}

class Fragment$SceneMarkerCard$scene$paths {
  Fragment$SceneMarkerCard$scene$paths({
    this.screenshot,
    this.$__typename = 'ScenePathsType',
  });

  factory Fragment$SceneMarkerCard$scene$paths.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$screenshot = json['screenshot'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneMarkerCard$scene$paths(
      screenshot: (l$screenshot as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String? screenshot;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$screenshot = screenshot;
    _resultData['screenshot'] = l$screenshot;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$screenshot = screenshot;
    final l$$__typename = $__typename;
    return Object.hashAll([l$screenshot, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneMarkerCard$scene$paths ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$screenshot = screenshot;
    final lOther$screenshot = other.screenshot;
    if (l$screenshot != lOther$screenshot) {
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

extension UtilityExtension$Fragment$SceneMarkerCard$scene$paths
    on Fragment$SceneMarkerCard$scene$paths {
  CopyWith$Fragment$SceneMarkerCard$scene$paths<
    Fragment$SceneMarkerCard$scene$paths
  >
  get copyWith => CopyWith$Fragment$SceneMarkerCard$scene$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerCard$scene$paths<TRes> {
  factory CopyWith$Fragment$SceneMarkerCard$scene$paths(
    Fragment$SceneMarkerCard$scene$paths instance,
    TRes Function(Fragment$SceneMarkerCard$scene$paths) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerCard$scene$paths;

  factory CopyWith$Fragment$SceneMarkerCard$scene$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerCard$scene$paths;

  TRes call({String? screenshot, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneMarkerCard$scene$paths<TRes>
    implements CopyWith$Fragment$SceneMarkerCard$scene$paths<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerCard$scene$paths(
    this._instance,
    this._then,
  );

  final Fragment$SceneMarkerCard$scene$paths _instance;

  final TRes Function(Fragment$SceneMarkerCard$scene$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? screenshot = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneMarkerCard$scene$paths(
      screenshot: screenshot == _undefined
          ? _instance.screenshot
          : (screenshot as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SceneMarkerCard$scene$paths<TRes>
    implements CopyWith$Fragment$SceneMarkerCard$scene$paths<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerCard$scene$paths(this._res);

  TRes _res;

  call({String? screenshot, String? $__typename}) => _res;
}

class Fragment$SceneMarkerDetail implements Fragment$SceneMarkerCard {
  Fragment$SceneMarkerDetail({
    required this.id,
    required this.title,
    required this.seconds,
    this.end_seconds,
    required this.stream,
    required this.preview,
    required this.screenshot,
    required this.created_at,
    required this.updated_at,
    required this.primary_tag,
    required this.tags,
    required this.scene,
    this.$__typename = 'SceneMarker',
  });

  factory Fragment$SceneMarkerDetail.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$seconds = json['seconds'];
    final l$end_seconds = json['end_seconds'];
    final l$stream = json['stream'];
    final l$preview = json['preview'];
    final l$screenshot = json['screenshot'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$primary_tag = json['primary_tag'];
    final l$tags = json['tags'];
    final l$scene = json['scene'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneMarkerDetail(
      id: (l$id as String),
      title: (l$title as String),
      seconds: (l$seconds as num).toDouble(),
      end_seconds: (l$end_seconds as num?)?.toDouble(),
      stream: (l$stream as String),
      preview: (l$preview as String),
      screenshot: (l$screenshot as String),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      primary_tag: Fragment$SceneMarkerDetail$primary_tag.fromJson(
        (l$primary_tag as Map<String, dynamic>),
      ),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Fragment$SceneMarkerDetail$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      scene: Fragment$SceneMarkerDetail$scene.fromJson(
        (l$scene as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String title;

  final double seconds;

  final double? end_seconds;

  final String stream;

  final String preview;

  final String screenshot;

  final DateTime created_at;

  final DateTime updated_at;

  final Fragment$SceneMarkerDetail$primary_tag primary_tag;

  final List<Fragment$SceneMarkerDetail$tags> tags;

  final Fragment$SceneMarkerDetail$scene scene;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$seconds = seconds;
    _resultData['seconds'] = l$seconds;
    final l$end_seconds = end_seconds;
    _resultData['end_seconds'] = l$end_seconds;
    final l$stream = stream;
    _resultData['stream'] = l$stream;
    final l$preview = preview;
    _resultData['preview'] = l$preview;
    final l$screenshot = screenshot;
    _resultData['screenshot'] = l$screenshot;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$primary_tag = primary_tag;
    _resultData['primary_tag'] = l$primary_tag.toJson();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$scene = scene;
    _resultData['scene'] = l$scene.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$seconds = seconds;
    final l$end_seconds = end_seconds;
    final l$stream = stream;
    final l$preview = preview;
    final l$screenshot = screenshot;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$primary_tag = primary_tag;
    final l$tags = tags;
    final l$scene = scene;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$seconds,
      l$end_seconds,
      l$stream,
      l$preview,
      l$screenshot,
      l$created_at,
      l$updated_at,
      l$primary_tag,
      Object.hashAll(l$tags.map((v) => v)),
      l$scene,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneMarkerDetail ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$title = title;
    final lOther$title = other.title;
    if (l$title != lOther$title) {
      return false;
    }
    final l$seconds = seconds;
    final lOther$seconds = other.seconds;
    if (l$seconds != lOther$seconds) {
      return false;
    }
    final l$end_seconds = end_seconds;
    final lOther$end_seconds = other.end_seconds;
    if (l$end_seconds != lOther$end_seconds) {
      return false;
    }
    final l$stream = stream;
    final lOther$stream = other.stream;
    if (l$stream != lOther$stream) {
      return false;
    }
    final l$preview = preview;
    final lOther$preview = other.preview;
    if (l$preview != lOther$preview) {
      return false;
    }
    final l$screenshot = screenshot;
    final lOther$screenshot = other.screenshot;
    if (l$screenshot != lOther$screenshot) {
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
    final l$primary_tag = primary_tag;
    final lOther$primary_tag = other.primary_tag;
    if (l$primary_tag != lOther$primary_tag) {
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
    final l$scene = scene;
    final lOther$scene = other.scene;
    if (l$scene != lOther$scene) {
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

extension UtilityExtension$Fragment$SceneMarkerDetail
    on Fragment$SceneMarkerDetail {
  CopyWith$Fragment$SceneMarkerDetail<Fragment$SceneMarkerDetail>
  get copyWith => CopyWith$Fragment$SceneMarkerDetail(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerDetail<TRes> {
  factory CopyWith$Fragment$SceneMarkerDetail(
    Fragment$SceneMarkerDetail instance,
    TRes Function(Fragment$SceneMarkerDetail) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerDetail;

  factory CopyWith$Fragment$SceneMarkerDetail.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerDetail;

  TRes call({
    String? id,
    String? title,
    double? seconds,
    double? end_seconds,
    String? stream,
    String? preview,
    String? screenshot,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$SceneMarkerDetail$primary_tag? primary_tag,
    List<Fragment$SceneMarkerDetail$tags>? tags,
    Fragment$SceneMarkerDetail$scene? scene,
    String? $__typename,
  });
  CopyWith$Fragment$SceneMarkerDetail$primary_tag<TRes> get primary_tag;
  TRes tags(
    Iterable<Fragment$SceneMarkerDetail$tags> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerDetail$tags<
          Fragment$SceneMarkerDetail$tags
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$SceneMarkerDetail$scene<TRes> get scene;
}

class _CopyWithImpl$Fragment$SceneMarkerDetail<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerDetail(this._instance, this._then);

  final Fragment$SceneMarkerDetail _instance;

  final TRes Function(Fragment$SceneMarkerDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? seconds = _undefined,
    Object? end_seconds = _undefined,
    Object? stream = _undefined,
    Object? preview = _undefined,
    Object? screenshot = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? primary_tag = _undefined,
    Object? tags = _undefined,
    Object? scene = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneMarkerDetail(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined || title == null
          ? _instance.title
          : (title as String),
      seconds: seconds == _undefined || seconds == null
          ? _instance.seconds
          : (seconds as double),
      end_seconds: end_seconds == _undefined
          ? _instance.end_seconds
          : (end_seconds as double?),
      stream: stream == _undefined || stream == null
          ? _instance.stream
          : (stream as String),
      preview: preview == _undefined || preview == null
          ? _instance.preview
          : (preview as String),
      screenshot: screenshot == _undefined || screenshot == null
          ? _instance.screenshot
          : (screenshot as String),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      primary_tag: primary_tag == _undefined || primary_tag == null
          ? _instance.primary_tag
          : (primary_tag as Fragment$SceneMarkerDetail$primary_tag),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$SceneMarkerDetail$tags>),
      scene: scene == _undefined || scene == null
          ? _instance.scene
          : (scene as Fragment$SceneMarkerDetail$scene),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SceneMarkerDetail$primary_tag<TRes> get primary_tag {
    final local$primary_tag = _instance.primary_tag;
    return CopyWith$Fragment$SceneMarkerDetail$primary_tag(
      local$primary_tag,
      (e) => call(primary_tag: e),
    );
  }

  TRes tags(
    Iterable<Fragment$SceneMarkerDetail$tags> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerDetail$tags<
          Fragment$SceneMarkerDetail$tags
        >
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$SceneMarkerDetail$tags(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$SceneMarkerDetail$scene<TRes> get scene {
    final local$scene = _instance.scene;
    return CopyWith$Fragment$SceneMarkerDetail$scene(
      local$scene,
      (e) => call(scene: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$SceneMarkerDetail<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerDetail(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    double? seconds,
    double? end_seconds,
    String? stream,
    String? preview,
    String? screenshot,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$SceneMarkerDetail$primary_tag? primary_tag,
    List<Fragment$SceneMarkerDetail$tags>? tags,
    Fragment$SceneMarkerDetail$scene? scene,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$SceneMarkerDetail$primary_tag<TRes> get primary_tag =>
      CopyWith$Fragment$SceneMarkerDetail$primary_tag.stub(_res);

  tags(_fn) => _res;

  CopyWith$Fragment$SceneMarkerDetail$scene<TRes> get scene =>
      CopyWith$Fragment$SceneMarkerDetail$scene.stub(_res);
}

const fragmentDefinitionSceneMarkerDetail = FragmentDefinitionNode(
  name: NameNode(value: 'SceneMarkerDetail'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'SceneMarker'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FragmentSpreadNode(
        name: NameNode(value: 'SceneMarkerCard'),
        directives: [],
      ),
      FieldNode(
        name: NameNode(value: 'primary_tag'),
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
        name: NameNode(value: 'scene'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'SceneCard'),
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
const documentNodeFragmentSceneMarkerDetail = DocumentNode(
  definitions: [
    fragmentDefinitionSceneMarkerDetail,
    fragmentDefinitionSceneMarkerCard,
    fragmentDefinitionTagRef,
    fragmentDefinitionSceneCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionPerformerRef,
  ],
);

extension ClientExtension$Fragment$SceneMarkerDetail on graphql.GraphQLClient {
  void writeFragment$SceneMarkerDetail({
    required Fragment$SceneMarkerDetail data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'SceneMarkerDetail',
        document: documentNodeFragmentSceneMarkerDetail,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$SceneMarkerDetail? readFragment$SceneMarkerDetail({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'SceneMarkerDetail',
          document: documentNodeFragmentSceneMarkerDetail,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$SceneMarkerDetail.fromJson(result);
  }
}

class Fragment$SceneMarkerDetail$primary_tag
    implements Fragment$SceneMarkerCard$primary_tag, Fragment$TagRef {
  Fragment$SceneMarkerDetail$primary_tag({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
    this.image_path,
  });

  factory Fragment$SceneMarkerDetail$primary_tag.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    final l$image_path = json['image_path'];
    return Fragment$SceneMarkerDetail$primary_tag(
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
    if (other is! Fragment$SceneMarkerDetail$primary_tag ||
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

extension UtilityExtension$Fragment$SceneMarkerDetail$primary_tag
    on Fragment$SceneMarkerDetail$primary_tag {
  CopyWith$Fragment$SceneMarkerDetail$primary_tag<
    Fragment$SceneMarkerDetail$primary_tag
  >
  get copyWith =>
      CopyWith$Fragment$SceneMarkerDetail$primary_tag(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerDetail$primary_tag<TRes> {
  factory CopyWith$Fragment$SceneMarkerDetail$primary_tag(
    Fragment$SceneMarkerDetail$primary_tag instance,
    TRes Function(Fragment$SceneMarkerDetail$primary_tag) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerDetail$primary_tag;

  factory CopyWith$Fragment$SceneMarkerDetail$primary_tag.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerDetail$primary_tag;

  TRes call({
    String? id,
    String? name,
    String? $__typename,
    String? image_path,
  });
}

class _CopyWithImpl$Fragment$SceneMarkerDetail$primary_tag<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$primary_tag<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerDetail$primary_tag(
    this._instance,
    this._then,
  );

  final Fragment$SceneMarkerDetail$primary_tag _instance;

  final TRes Function(Fragment$SceneMarkerDetail$primary_tag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
    Object? image_path = _undefined,
  }) => _then(
    Fragment$SceneMarkerDetail$primary_tag(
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

class _CopyWithStubImpl$Fragment$SceneMarkerDetail$primary_tag<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$primary_tag<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerDetail$primary_tag(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename, String? image_path}) =>
      _res;
}

class Fragment$SceneMarkerDetail$tags
    implements Fragment$SceneMarkerCard$tags, Fragment$TagRef {
  Fragment$SceneMarkerDetail$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
    this.image_path,
  });

  factory Fragment$SceneMarkerDetail$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    final l$image_path = json['image_path'];
    return Fragment$SceneMarkerDetail$tags(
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
    if (other is! Fragment$SceneMarkerDetail$tags ||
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

extension UtilityExtension$Fragment$SceneMarkerDetail$tags
    on Fragment$SceneMarkerDetail$tags {
  CopyWith$Fragment$SceneMarkerDetail$tags<Fragment$SceneMarkerDetail$tags>
  get copyWith => CopyWith$Fragment$SceneMarkerDetail$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerDetail$tags<TRes> {
  factory CopyWith$Fragment$SceneMarkerDetail$tags(
    Fragment$SceneMarkerDetail$tags instance,
    TRes Function(Fragment$SceneMarkerDetail$tags) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerDetail$tags;

  factory CopyWith$Fragment$SceneMarkerDetail$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerDetail$tags;

  TRes call({
    String? id,
    String? name,
    String? $__typename,
    String? image_path,
  });
}

class _CopyWithImpl$Fragment$SceneMarkerDetail$tags<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$tags<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerDetail$tags(this._instance, this._then);

  final Fragment$SceneMarkerDetail$tags _instance;

  final TRes Function(Fragment$SceneMarkerDetail$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
    Object? image_path = _undefined,
  }) => _then(
    Fragment$SceneMarkerDetail$tags(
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

class _CopyWithStubImpl$Fragment$SceneMarkerDetail$tags<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$tags<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerDetail$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename, String? image_path}) =>
      _res;
}

class Fragment$SceneMarkerDetail$scene
    implements Fragment$SceneMarkerCard$scene, Fragment$SceneCard {
  Fragment$SceneMarkerDetail$scene({
    required this.id,
    this.title,
    required this.files,
    required this.paths,
    this.$__typename = 'Scene',
    this.code,
    this.date,
    this.rating100,
    required this.organized,
    this.o_counter,
    required this.interactive,
    this.resume_time,
    this.play_duration,
    this.play_count,
    this.last_played_at,
    required this.created_at,
    required this.updated_at,
    this.studio,
    required this.performers,
    required this.tags,
    required this.scene_markers,
    required this.galleries,
    required this.groups,
  });

  factory Fragment$SceneMarkerDetail$scene.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$files = json['files'];
    final l$paths = json['paths'];
    final l$$__typename = json['__typename'];
    final l$code = json['code'];
    final l$date = json['date'];
    final l$rating100 = json['rating100'];
    final l$organized = json['organized'];
    final l$o_counter = json['o_counter'];
    final l$interactive = json['interactive'];
    final l$resume_time = json['resume_time'];
    final l$play_duration = json['play_duration'];
    final l$play_count = json['play_count'];
    final l$last_played_at = json['last_played_at'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$studio = json['studio'];
    final l$performers = json['performers'];
    final l$tags = json['tags'];
    final l$scene_markers = json['scene_markers'];
    final l$galleries = json['galleries'];
    final l$groups = json['groups'];
    return Fragment$SceneMarkerDetail$scene(
      id: (l$id as String),
      title: (l$title as String?),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$SceneMarkerDetail$scene$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      paths: Fragment$SceneMarkerDetail$scene$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
      code: (l$code as String?),
      date: (l$date as String?),
      rating100: (l$rating100 as int?),
      organized: (l$organized as bool),
      o_counter: (l$o_counter as int?),
      interactive: (l$interactive as bool),
      resume_time: (l$resume_time as num?)?.toDouble(),
      play_duration: (l$play_duration as num?)?.toDouble(),
      play_count: (l$play_count as int?),
      last_played_at: l$last_played_at == null
          ? null
          : timeFromJson(l$last_played_at),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      studio: l$studio == null
          ? null
          : Fragment$StudioRef.fromJson((l$studio as Map<String, dynamic>)),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Fragment$PerformerRef.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Fragment$SceneMarkerDetail$scene$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      scene_markers: (l$scene_markers as List<dynamic>)
          .map(
            (e) => Fragment$SceneMarkerDetail$scene$scene_markers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Fragment$SceneMarkerDetail$scene$galleries.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      groups: (l$groups as List<dynamic>)
          .map(
            (e) => Fragment$SceneMarkerDetail$scene$groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
    );
  }

  final String id;

  final String? title;

  final List<Fragment$SceneMarkerDetail$scene$files> files;

  final Fragment$SceneMarkerDetail$scene$paths paths;

  final String $__typename;

  final String? code;

  final String? date;

  final int? rating100;

  final bool organized;

  final int? o_counter;

  final bool interactive;

  final double? resume_time;

  final double? play_duration;

  final int? play_count;

  final DateTime? last_played_at;

  final DateTime created_at;

  final DateTime updated_at;

  final Fragment$StudioRef? studio;

  final List<Fragment$PerformerRef> performers;

  final List<Fragment$SceneMarkerDetail$scene$tags> tags;

  final List<Fragment$SceneMarkerDetail$scene$scene_markers> scene_markers;

  final List<Fragment$SceneMarkerDetail$scene$galleries> galleries;

  final List<Fragment$SceneMarkerDetail$scene$groups> groups;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$code = code;
    _resultData['code'] = l$code;
    final l$date = date;
    _resultData['date'] = l$date;
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$organized = organized;
    _resultData['organized'] = l$organized;
    final l$o_counter = o_counter;
    _resultData['o_counter'] = l$o_counter;
    final l$interactive = interactive;
    _resultData['interactive'] = l$interactive;
    final l$resume_time = resume_time;
    _resultData['resume_time'] = l$resume_time;
    final l$play_duration = play_duration;
    _resultData['play_duration'] = l$play_duration;
    final l$play_count = play_count;
    _resultData['play_count'] = l$play_count;
    final l$last_played_at = last_played_at;
    _resultData['last_played_at'] = l$last_played_at == null
        ? null
        : timeToJson(l$last_played_at);
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$scene_markers = scene_markers;
    _resultData['scene_markers'] = l$scene_markers
        .map((e) => e.toJson())
        .toList();
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.map((e) => e.toJson()).toList();
    final l$groups = groups;
    _resultData['groups'] = l$groups.map((e) => e.toJson()).toList();
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$files = files;
    final l$paths = paths;
    final l$$__typename = $__typename;
    final l$code = code;
    final l$date = date;
    final l$rating100 = rating100;
    final l$organized = organized;
    final l$o_counter = o_counter;
    final l$interactive = interactive;
    final l$resume_time = resume_time;
    final l$play_duration = play_duration;
    final l$play_count = play_count;
    final l$last_played_at = last_played_at;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$studio = studio;
    final l$performers = performers;
    final l$tags = tags;
    final l$scene_markers = scene_markers;
    final l$galleries = galleries;
    final l$groups = groups;
    return Object.hashAll([
      l$id,
      l$title,
      Object.hashAll(l$files.map((v) => v)),
      l$paths,
      l$$__typename,
      l$code,
      l$date,
      l$rating100,
      l$organized,
      l$o_counter,
      l$interactive,
      l$resume_time,
      l$play_duration,
      l$play_count,
      l$last_played_at,
      l$created_at,
      l$updated_at,
      l$studio,
      Object.hashAll(l$performers.map((v) => v)),
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$scene_markers.map((v) => v)),
      Object.hashAll(l$galleries.map((v) => v)),
      Object.hashAll(l$groups.map((v) => v)),
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneMarkerDetail$scene ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$title = title;
    final lOther$title = other.title;
    if (l$title != lOther$title) {
      return false;
    }
    final l$files = files;
    final lOther$files = other.files;
    if (l$files.length != lOther$files.length) {
      return false;
    }
    for (int i = 0; i < l$files.length; i++) {
      final l$files$entry = l$files[i];
      final lOther$files$entry = lOther$files[i];
      if (l$files$entry != lOther$files$entry) {
        return false;
      }
    }
    final l$paths = paths;
    final lOther$paths = other.paths;
    if (l$paths != lOther$paths) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$code = code;
    final lOther$code = other.code;
    if (l$code != lOther$code) {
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
    final l$interactive = interactive;
    final lOther$interactive = other.interactive;
    if (l$interactive != lOther$interactive) {
      return false;
    }
    final l$resume_time = resume_time;
    final lOther$resume_time = other.resume_time;
    if (l$resume_time != lOther$resume_time) {
      return false;
    }
    final l$play_duration = play_duration;
    final lOther$play_duration = other.play_duration;
    if (l$play_duration != lOther$play_duration) {
      return false;
    }
    final l$play_count = play_count;
    final lOther$play_count = other.play_count;
    if (l$play_count != lOther$play_count) {
      return false;
    }
    final l$last_played_at = last_played_at;
    final lOther$last_played_at = other.last_played_at;
    if (l$last_played_at != lOther$last_played_at) {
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
    final l$performers = performers;
    final lOther$performers = other.performers;
    if (l$performers.length != lOther$performers.length) {
      return false;
    }
    for (int i = 0; i < l$performers.length; i++) {
      final l$performers$entry = l$performers[i];
      final lOther$performers$entry = lOther$performers[i];
      if (l$performers$entry != lOther$performers$entry) {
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
    final l$scene_markers = scene_markers;
    final lOther$scene_markers = other.scene_markers;
    if (l$scene_markers.length != lOther$scene_markers.length) {
      return false;
    }
    for (int i = 0; i < l$scene_markers.length; i++) {
      final l$scene_markers$entry = l$scene_markers[i];
      final lOther$scene_markers$entry = lOther$scene_markers[i];
      if (l$scene_markers$entry != lOther$scene_markers$entry) {
        return false;
      }
    }
    final l$galleries = galleries;
    final lOther$galleries = other.galleries;
    if (l$galleries.length != lOther$galleries.length) {
      return false;
    }
    for (int i = 0; i < l$galleries.length; i++) {
      final l$galleries$entry = l$galleries[i];
      final lOther$galleries$entry = lOther$galleries[i];
      if (l$galleries$entry != lOther$galleries$entry) {
        return false;
      }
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
    return true;
  }
}

extension UtilityExtension$Fragment$SceneMarkerDetail$scene
    on Fragment$SceneMarkerDetail$scene {
  CopyWith$Fragment$SceneMarkerDetail$scene<Fragment$SceneMarkerDetail$scene>
  get copyWith => CopyWith$Fragment$SceneMarkerDetail$scene(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerDetail$scene<TRes> {
  factory CopyWith$Fragment$SceneMarkerDetail$scene(
    Fragment$SceneMarkerDetail$scene instance,
    TRes Function(Fragment$SceneMarkerDetail$scene) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerDetail$scene;

  factory CopyWith$Fragment$SceneMarkerDetail$scene.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene;

  TRes call({
    String? id,
    String? title,
    List<Fragment$SceneMarkerDetail$scene$files>? files,
    Fragment$SceneMarkerDetail$scene$paths? paths,
    String? $__typename,
    String? code,
    String? date,
    int? rating100,
    bool? organized,
    int? o_counter,
    bool? interactive,
    double? resume_time,
    double? play_duration,
    int? play_count,
    DateTime? last_played_at,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$StudioRef? studio,
    List<Fragment$PerformerRef>? performers,
    List<Fragment$SceneMarkerDetail$scene$tags>? tags,
    List<Fragment$SceneMarkerDetail$scene$scene_markers>? scene_markers,
    List<Fragment$SceneMarkerDetail$scene$galleries>? galleries,
    List<Fragment$SceneMarkerDetail$scene$groups>? groups,
  });
  TRes files(
    Iterable<Fragment$SceneMarkerDetail$scene$files> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerDetail$scene$files<
          Fragment$SceneMarkerDetail$scene$files
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$SceneMarkerDetail$scene$paths<TRes> get paths;
  CopyWith$Fragment$StudioRef<TRes> get studio;
  TRes performers(
    Iterable<Fragment$PerformerRef> Function(
      Iterable<CopyWith$Fragment$PerformerRef<Fragment$PerformerRef>>,
    )
    _fn,
  );
  TRes tags(
    Iterable<Fragment$SceneMarkerDetail$scene$tags> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerDetail$scene$tags<
          Fragment$SceneMarkerDetail$scene$tags
        >
      >,
    )
    _fn,
  );
  TRes scene_markers(
    Iterable<Fragment$SceneMarkerDetail$scene$scene_markers> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerDetail$scene$scene_markers<
          Fragment$SceneMarkerDetail$scene$scene_markers
        >
      >,
    )
    _fn,
  );
  TRes galleries(
    Iterable<Fragment$SceneMarkerDetail$scene$galleries> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerDetail$scene$galleries<
          Fragment$SceneMarkerDetail$scene$galleries
        >
      >,
    )
    _fn,
  );
  TRes groups(
    Iterable<Fragment$SceneMarkerDetail$scene$groups> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerDetail$scene$groups<
          Fragment$SceneMarkerDetail$scene$groups
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$SceneMarkerDetail$scene<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerDetail$scene(this._instance, this._then);

  final Fragment$SceneMarkerDetail$scene _instance;

  final TRes Function(Fragment$SceneMarkerDetail$scene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? files = _undefined,
    Object? paths = _undefined,
    Object? $__typename = _undefined,
    Object? code = _undefined,
    Object? date = _undefined,
    Object? rating100 = _undefined,
    Object? organized = _undefined,
    Object? o_counter = _undefined,
    Object? interactive = _undefined,
    Object? resume_time = _undefined,
    Object? play_duration = _undefined,
    Object? play_count = _undefined,
    Object? last_played_at = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? studio = _undefined,
    Object? performers = _undefined,
    Object? tags = _undefined,
    Object? scene_markers = _undefined,
    Object? galleries = _undefined,
    Object? groups = _undefined,
  }) => _then(
    Fragment$SceneMarkerDetail$scene(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$SceneMarkerDetail$scene$files>),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$SceneMarkerDetail$scene$paths),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      code: code == _undefined ? _instance.code : (code as String?),
      date: date == _undefined ? _instance.date : (date as String?),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      organized: organized == _undefined || organized == null
          ? _instance.organized
          : (organized as bool),
      o_counter: o_counter == _undefined
          ? _instance.o_counter
          : (o_counter as int?),
      interactive: interactive == _undefined || interactive == null
          ? _instance.interactive
          : (interactive as bool),
      resume_time: resume_time == _undefined
          ? _instance.resume_time
          : (resume_time as double?),
      play_duration: play_duration == _undefined
          ? _instance.play_duration
          : (play_duration as double?),
      play_count: play_count == _undefined
          ? _instance.play_count
          : (play_count as int?),
      last_played_at: last_played_at == _undefined
          ? _instance.last_played_at
          : (last_played_at as DateTime?),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$StudioRef?),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers as List<Fragment$PerformerRef>),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$SceneMarkerDetail$scene$tags>),
      scene_markers: scene_markers == _undefined || scene_markers == null
          ? _instance.scene_markers
          : (scene_markers
                as List<Fragment$SceneMarkerDetail$scene$scene_markers>),
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Fragment$SceneMarkerDetail$scene$galleries>),
      groups: groups == _undefined || groups == null
          ? _instance.groups
          : (groups as List<Fragment$SceneMarkerDetail$scene$groups>),
    ),
  );

  TRes files(
    Iterable<Fragment$SceneMarkerDetail$scene$files> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerDetail$scene$files<
          Fragment$SceneMarkerDetail$scene$files
        >
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$SceneMarkerDetail$scene$files(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$SceneMarkerDetail$scene$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$SceneMarkerDetail$scene$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  CopyWith$Fragment$StudioRef<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Fragment$StudioRef.stub(_then(_instance))
        : CopyWith$Fragment$StudioRef(local$studio, (e) => call(studio: e));
  }

  TRes performers(
    Iterable<Fragment$PerformerRef> Function(
      Iterable<CopyWith$Fragment$PerformerRef<Fragment$PerformerRef>>,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Fragment$PerformerRef(e, (i) => i),
      ),
    ).toList(),
  );

  TRes tags(
    Iterable<Fragment$SceneMarkerDetail$scene$tags> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerDetail$scene$tags<
          Fragment$SceneMarkerDetail$scene$tags
        >
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$SceneMarkerDetail$scene$tags(e, (i) => i),
      ),
    ).toList(),
  );

  TRes scene_markers(
    Iterable<Fragment$SceneMarkerDetail$scene$scene_markers> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerDetail$scene$scene_markers<
          Fragment$SceneMarkerDetail$scene$scene_markers
        >
      >,
    )
    _fn,
  ) => call(
    scene_markers: _fn(
      _instance.scene_markers.map(
        (e) => CopyWith$Fragment$SceneMarkerDetail$scene$scene_markers(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );

  TRes galleries(
    Iterable<Fragment$SceneMarkerDetail$scene$galleries> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerDetail$scene$galleries<
          Fragment$SceneMarkerDetail$scene$galleries
        >
      >,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) => CopyWith$Fragment$SceneMarkerDetail$scene$galleries(e, (i) => i),
      ),
    ).toList(),
  );

  TRes groups(
    Iterable<Fragment$SceneMarkerDetail$scene$groups> Function(
      Iterable<
        CopyWith$Fragment$SceneMarkerDetail$scene$groups<
          Fragment$SceneMarkerDetail$scene$groups
        >
      >,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map(
        (e) => CopyWith$Fragment$SceneMarkerDetail$scene$groups(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    List<Fragment$SceneMarkerDetail$scene$files>? files,
    Fragment$SceneMarkerDetail$scene$paths? paths,
    String? $__typename,
    String? code,
    String? date,
    int? rating100,
    bool? organized,
    int? o_counter,
    bool? interactive,
    double? resume_time,
    double? play_duration,
    int? play_count,
    DateTime? last_played_at,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$StudioRef? studio,
    List<Fragment$PerformerRef>? performers,
    List<Fragment$SceneMarkerDetail$scene$tags>? tags,
    List<Fragment$SceneMarkerDetail$scene$scene_markers>? scene_markers,
    List<Fragment$SceneMarkerDetail$scene$galleries>? galleries,
    List<Fragment$SceneMarkerDetail$scene$groups>? groups,
  }) => _res;

  files(_fn) => _res;

  CopyWith$Fragment$SceneMarkerDetail$scene$paths<TRes> get paths =>
      CopyWith$Fragment$SceneMarkerDetail$scene$paths.stub(_res);

  CopyWith$Fragment$StudioRef<TRes> get studio =>
      CopyWith$Fragment$StudioRef.stub(_res);

  performers(_fn) => _res;

  tags(_fn) => _res;

  scene_markers(_fn) => _res;

  galleries(_fn) => _res;

  groups(_fn) => _res;
}

class Fragment$SceneMarkerDetail$scene$files
    implements Fragment$SceneMarkerCard$scene$files, Fragment$SceneCard$files {
  Fragment$SceneMarkerDetail$scene$files({
    required this.basename,
    required this.duration,
    this.$__typename = 'VideoFile',
    required this.id,
    required this.width,
    required this.height,
    required this.size,
    required this.video_codec,
    required this.frame_rate,
  });

  factory Fragment$SceneMarkerDetail$scene$files.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$basename = json['basename'];
    final l$duration = json['duration'];
    final l$$__typename = json['__typename'];
    final l$id = json['id'];
    final l$width = json['width'];
    final l$height = json['height'];
    final l$size = json['size'];
    final l$video_codec = json['video_codec'];
    final l$frame_rate = json['frame_rate'];
    return Fragment$SceneMarkerDetail$scene$files(
      basename: (l$basename as String),
      duration: (l$duration as num).toDouble(),
      $__typename: (l$$__typename as String),
      id: (l$id as String),
      width: (l$width as int),
      height: (l$height as int),
      size: int64FromJson(l$size),
      video_codec: (l$video_codec as String),
      frame_rate: (l$frame_rate as num).toDouble(),
    );
  }

  final String basename;

  final double duration;

  final String $__typename;

  final String id;

  final int width;

  final int height;

  final int size;

  final String video_codec;

  final double frame_rate;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$duration = duration;
    _resultData['duration'] = l$duration;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$id = id;
    _resultData['id'] = l$id;
    final l$width = width;
    _resultData['width'] = l$width;
    final l$height = height;
    _resultData['height'] = l$height;
    final l$size = size;
    _resultData['size'] = int64ToJson(l$size);
    final l$video_codec = video_codec;
    _resultData['video_codec'] = l$video_codec;
    final l$frame_rate = frame_rate;
    _resultData['frame_rate'] = l$frame_rate;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$basename = basename;
    final l$duration = duration;
    final l$$__typename = $__typename;
    final l$id = id;
    final l$width = width;
    final l$height = height;
    final l$size = size;
    final l$video_codec = video_codec;
    final l$frame_rate = frame_rate;
    return Object.hashAll([
      l$basename,
      l$duration,
      l$$__typename,
      l$id,
      l$width,
      l$height,
      l$size,
      l$video_codec,
      l$frame_rate,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneMarkerDetail$scene$files ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$basename = basename;
    final lOther$basename = other.basename;
    if (l$basename != lOther$basename) {
      return false;
    }
    final l$duration = duration;
    final lOther$duration = other.duration;
    if (l$duration != lOther$duration) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$width = width;
    final lOther$width = other.width;
    if (l$width != lOther$width) {
      return false;
    }
    final l$height = height;
    final lOther$height = other.height;
    if (l$height != lOther$height) {
      return false;
    }
    final l$size = size;
    final lOther$size = other.size;
    if (l$size != lOther$size) {
      return false;
    }
    final l$video_codec = video_codec;
    final lOther$video_codec = other.video_codec;
    if (l$video_codec != lOther$video_codec) {
      return false;
    }
    final l$frame_rate = frame_rate;
    final lOther$frame_rate = other.frame_rate;
    if (l$frame_rate != lOther$frame_rate) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$SceneMarkerDetail$scene$files
    on Fragment$SceneMarkerDetail$scene$files {
  CopyWith$Fragment$SceneMarkerDetail$scene$files<
    Fragment$SceneMarkerDetail$scene$files
  >
  get copyWith =>
      CopyWith$Fragment$SceneMarkerDetail$scene$files(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerDetail$scene$files<TRes> {
  factory CopyWith$Fragment$SceneMarkerDetail$scene$files(
    Fragment$SceneMarkerDetail$scene$files instance,
    TRes Function(Fragment$SceneMarkerDetail$scene$files) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerDetail$scene$files;

  factory CopyWith$Fragment$SceneMarkerDetail$scene$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$files;

  TRes call({
    String? basename,
    double? duration,
    String? $__typename,
    String? id,
    int? width,
    int? height,
    int? size,
    String? video_codec,
    double? frame_rate,
  });
}

class _CopyWithImpl$Fragment$SceneMarkerDetail$scene$files<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$files<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerDetail$scene$files(
    this._instance,
    this._then,
  );

  final Fragment$SceneMarkerDetail$scene$files _instance;

  final TRes Function(Fragment$SceneMarkerDetail$scene$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? basename = _undefined,
    Object? duration = _undefined,
    Object? $__typename = _undefined,
    Object? id = _undefined,
    Object? width = _undefined,
    Object? height = _undefined,
    Object? size = _undefined,
    Object? video_codec = _undefined,
    Object? frame_rate = _undefined,
  }) => _then(
    Fragment$SceneMarkerDetail$scene$files(
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      duration: duration == _undefined || duration == null
          ? _instance.duration
          : (duration as double),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      id: id == _undefined || id == null ? _instance.id : (id as String),
      width: width == _undefined || width == null
          ? _instance.width
          : (width as int),
      height: height == _undefined || height == null
          ? _instance.height
          : (height as int),
      size: size == _undefined || size == null ? _instance.size : (size as int),
      video_codec: video_codec == _undefined || video_codec == null
          ? _instance.video_codec
          : (video_codec as String),
      frame_rate: frame_rate == _undefined || frame_rate == null
          ? _instance.frame_rate
          : (frame_rate as double),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$files<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$files<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$files(this._res);

  TRes _res;

  call({
    String? basename,
    double? duration,
    String? $__typename,
    String? id,
    int? width,
    int? height,
    int? size,
    String? video_codec,
    double? frame_rate,
  }) => _res;
}

class Fragment$SceneMarkerDetail$scene$paths
    implements Fragment$SceneMarkerCard$scene$paths, Fragment$SceneCard$paths {
  Fragment$SceneMarkerDetail$scene$paths({
    this.screenshot,
    this.$__typename = 'ScenePathsType',
    this.preview,
    this.webp,
    this.vtt,
    this.sprite,
  });

  factory Fragment$SceneMarkerDetail$scene$paths.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$screenshot = json['screenshot'];
    final l$$__typename = json['__typename'];
    final l$preview = json['preview'];
    final l$webp = json['webp'];
    final l$vtt = json['vtt'];
    final l$sprite = json['sprite'];
    return Fragment$SceneMarkerDetail$scene$paths(
      screenshot: (l$screenshot as String?),
      $__typename: (l$$__typename as String),
      preview: (l$preview as String?),
      webp: (l$webp as String?),
      vtt: (l$vtt as String?),
      sprite: (l$sprite as String?),
    );
  }

  final String? screenshot;

  final String $__typename;

  final String? preview;

  final String? webp;

  final String? vtt;

  final String? sprite;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$screenshot = screenshot;
    _resultData['screenshot'] = l$screenshot;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$preview = preview;
    _resultData['preview'] = l$preview;
    final l$webp = webp;
    _resultData['webp'] = l$webp;
    final l$vtt = vtt;
    _resultData['vtt'] = l$vtt;
    final l$sprite = sprite;
    _resultData['sprite'] = l$sprite;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$screenshot = screenshot;
    final l$$__typename = $__typename;
    final l$preview = preview;
    final l$webp = webp;
    final l$vtt = vtt;
    final l$sprite = sprite;
    return Object.hashAll([
      l$screenshot,
      l$$__typename,
      l$preview,
      l$webp,
      l$vtt,
      l$sprite,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneMarkerDetail$scene$paths ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$screenshot = screenshot;
    final lOther$screenshot = other.screenshot;
    if (l$screenshot != lOther$screenshot) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$preview = preview;
    final lOther$preview = other.preview;
    if (l$preview != lOther$preview) {
      return false;
    }
    final l$webp = webp;
    final lOther$webp = other.webp;
    if (l$webp != lOther$webp) {
      return false;
    }
    final l$vtt = vtt;
    final lOther$vtt = other.vtt;
    if (l$vtt != lOther$vtt) {
      return false;
    }
    final l$sprite = sprite;
    final lOther$sprite = other.sprite;
    if (l$sprite != lOther$sprite) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$SceneMarkerDetail$scene$paths
    on Fragment$SceneMarkerDetail$scene$paths {
  CopyWith$Fragment$SceneMarkerDetail$scene$paths<
    Fragment$SceneMarkerDetail$scene$paths
  >
  get copyWith =>
      CopyWith$Fragment$SceneMarkerDetail$scene$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerDetail$scene$paths<TRes> {
  factory CopyWith$Fragment$SceneMarkerDetail$scene$paths(
    Fragment$SceneMarkerDetail$scene$paths instance,
    TRes Function(Fragment$SceneMarkerDetail$scene$paths) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerDetail$scene$paths;

  factory CopyWith$Fragment$SceneMarkerDetail$scene$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$paths;

  TRes call({
    String? screenshot,
    String? $__typename,
    String? preview,
    String? webp,
    String? vtt,
    String? sprite,
  });
}

class _CopyWithImpl$Fragment$SceneMarkerDetail$scene$paths<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$paths<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerDetail$scene$paths(
    this._instance,
    this._then,
  );

  final Fragment$SceneMarkerDetail$scene$paths _instance;

  final TRes Function(Fragment$SceneMarkerDetail$scene$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? screenshot = _undefined,
    Object? $__typename = _undefined,
    Object? preview = _undefined,
    Object? webp = _undefined,
    Object? vtt = _undefined,
    Object? sprite = _undefined,
  }) => _then(
    Fragment$SceneMarkerDetail$scene$paths(
      screenshot: screenshot == _undefined
          ? _instance.screenshot
          : (screenshot as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      preview: preview == _undefined ? _instance.preview : (preview as String?),
      webp: webp == _undefined ? _instance.webp : (webp as String?),
      vtt: vtt == _undefined ? _instance.vtt : (vtt as String?),
      sprite: sprite == _undefined ? _instance.sprite : (sprite as String?),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$paths<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$paths<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$paths(this._res);

  TRes _res;

  call({
    String? screenshot,
    String? $__typename,
    String? preview,
    String? webp,
    String? vtt,
    String? sprite,
  }) => _res;
}

class Fragment$SceneMarkerDetail$scene$tags implements Fragment$SceneCard$tags {
  Fragment$SceneMarkerDetail$scene$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$SceneMarkerDetail$scene$tags.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneMarkerDetail$scene$tags(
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
    if (other is! Fragment$SceneMarkerDetail$scene$tags ||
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

extension UtilityExtension$Fragment$SceneMarkerDetail$scene$tags
    on Fragment$SceneMarkerDetail$scene$tags {
  CopyWith$Fragment$SceneMarkerDetail$scene$tags<
    Fragment$SceneMarkerDetail$scene$tags
  >
  get copyWith =>
      CopyWith$Fragment$SceneMarkerDetail$scene$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerDetail$scene$tags<TRes> {
  factory CopyWith$Fragment$SceneMarkerDetail$scene$tags(
    Fragment$SceneMarkerDetail$scene$tags instance,
    TRes Function(Fragment$SceneMarkerDetail$scene$tags) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerDetail$scene$tags;

  factory CopyWith$Fragment$SceneMarkerDetail$scene$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneMarkerDetail$scene$tags<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$tags<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerDetail$scene$tags(
    this._instance,
    this._then,
  );

  final Fragment$SceneMarkerDetail$scene$tags _instance;

  final TRes Function(Fragment$SceneMarkerDetail$scene$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneMarkerDetail$scene$tags(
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

class _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$tags<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$tags<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$SceneMarkerDetail$scene$scene_markers
    implements Fragment$SceneCard$scene_markers {
  Fragment$SceneMarkerDetail$scene$scene_markers({
    required this.id,
    this.$__typename = 'SceneMarker',
  });

  factory Fragment$SceneMarkerDetail$scene$scene_markers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneMarkerDetail$scene$scene_markers(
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
    if (other is! Fragment$SceneMarkerDetail$scene$scene_markers ||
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

extension UtilityExtension$Fragment$SceneMarkerDetail$scene$scene_markers
    on Fragment$SceneMarkerDetail$scene$scene_markers {
  CopyWith$Fragment$SceneMarkerDetail$scene$scene_markers<
    Fragment$SceneMarkerDetail$scene$scene_markers
  >
  get copyWith =>
      CopyWith$Fragment$SceneMarkerDetail$scene$scene_markers(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerDetail$scene$scene_markers<TRes> {
  factory CopyWith$Fragment$SceneMarkerDetail$scene$scene_markers(
    Fragment$SceneMarkerDetail$scene$scene_markers instance,
    TRes Function(Fragment$SceneMarkerDetail$scene$scene_markers) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerDetail$scene$scene_markers;

  factory CopyWith$Fragment$SceneMarkerDetail$scene$scene_markers.stub(
    TRes res,
  ) = _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$scene_markers;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneMarkerDetail$scene$scene_markers<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$scene_markers<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerDetail$scene$scene_markers(
    this._instance,
    this._then,
  );

  final Fragment$SceneMarkerDetail$scene$scene_markers _instance;

  final TRes Function(Fragment$SceneMarkerDetail$scene$scene_markers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$SceneMarkerDetail$scene$scene_markers(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$scene_markers<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$scene_markers<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$scene_markers(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Fragment$SceneMarkerDetail$scene$galleries
    implements Fragment$SceneCard$galleries {
  Fragment$SceneMarkerDetail$scene$galleries({
    required this.id,
    this.$__typename = 'Gallery',
  });

  factory Fragment$SceneMarkerDetail$scene$galleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneMarkerDetail$scene$galleries(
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
    if (other is! Fragment$SceneMarkerDetail$scene$galleries ||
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

extension UtilityExtension$Fragment$SceneMarkerDetail$scene$galleries
    on Fragment$SceneMarkerDetail$scene$galleries {
  CopyWith$Fragment$SceneMarkerDetail$scene$galleries<
    Fragment$SceneMarkerDetail$scene$galleries
  >
  get copyWith =>
      CopyWith$Fragment$SceneMarkerDetail$scene$galleries(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerDetail$scene$galleries<TRes> {
  factory CopyWith$Fragment$SceneMarkerDetail$scene$galleries(
    Fragment$SceneMarkerDetail$scene$galleries instance,
    TRes Function(Fragment$SceneMarkerDetail$scene$galleries) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerDetail$scene$galleries;

  factory CopyWith$Fragment$SceneMarkerDetail$scene$galleries.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$galleries;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneMarkerDetail$scene$galleries<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$galleries<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerDetail$scene$galleries(
    this._instance,
    this._then,
  );

  final Fragment$SceneMarkerDetail$scene$galleries _instance;

  final TRes Function(Fragment$SceneMarkerDetail$scene$galleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$SceneMarkerDetail$scene$galleries(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$galleries<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$galleries<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$galleries(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Fragment$SceneMarkerDetail$scene$groups
    implements Fragment$SceneCard$groups {
  Fragment$SceneMarkerDetail$scene$groups({
    this.scene_index,
    required this.group,
    this.$__typename = 'SceneGroup',
  });

  factory Fragment$SceneMarkerDetail$scene$groups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$scene_index = json['scene_index'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneMarkerDetail$scene$groups(
      scene_index: (l$scene_index as int?),
      group: Fragment$SceneMarkerDetail$scene$groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final int? scene_index;

  final Fragment$SceneMarkerDetail$scene$groups$group group;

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
    if (other is! Fragment$SceneMarkerDetail$scene$groups ||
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

extension UtilityExtension$Fragment$SceneMarkerDetail$scene$groups
    on Fragment$SceneMarkerDetail$scene$groups {
  CopyWith$Fragment$SceneMarkerDetail$scene$groups<
    Fragment$SceneMarkerDetail$scene$groups
  >
  get copyWith =>
      CopyWith$Fragment$SceneMarkerDetail$scene$groups(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerDetail$scene$groups<TRes> {
  factory CopyWith$Fragment$SceneMarkerDetail$scene$groups(
    Fragment$SceneMarkerDetail$scene$groups instance,
    TRes Function(Fragment$SceneMarkerDetail$scene$groups) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerDetail$scene$groups;

  factory CopyWith$Fragment$SceneMarkerDetail$scene$groups.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$groups;

  TRes call({
    int? scene_index,
    Fragment$SceneMarkerDetail$scene$groups$group? group,
    String? $__typename,
  });
  CopyWith$Fragment$SceneMarkerDetail$scene$groups$group<TRes> get group;
}

class _CopyWithImpl$Fragment$SceneMarkerDetail$scene$groups<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$groups<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerDetail$scene$groups(
    this._instance,
    this._then,
  );

  final Fragment$SceneMarkerDetail$scene$groups _instance;

  final TRes Function(Fragment$SceneMarkerDetail$scene$groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scene_index = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneMarkerDetail$scene$groups(
      scene_index: scene_index == _undefined
          ? _instance.scene_index
          : (scene_index as int?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Fragment$SceneMarkerDetail$scene$groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SceneMarkerDetail$scene$groups$group<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Fragment$SceneMarkerDetail$scene$groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$groups<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$groups<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$groups(this._res);

  TRes _res;

  call({
    int? scene_index,
    Fragment$SceneMarkerDetail$scene$groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$SceneMarkerDetail$scene$groups$group<TRes> get group =>
      CopyWith$Fragment$SceneMarkerDetail$scene$groups$group.stub(_res);
}

class Fragment$SceneMarkerDetail$scene$groups$group
    implements Fragment$SceneCard$groups$group {
  Fragment$SceneMarkerDetail$scene$groups$group({
    required this.id,
    required this.name,
    this.$__typename = 'Group',
  });

  factory Fragment$SceneMarkerDetail$scene$groups$group.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneMarkerDetail$scene$groups$group(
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
    if (other is! Fragment$SceneMarkerDetail$scene$groups$group ||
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

extension UtilityExtension$Fragment$SceneMarkerDetail$scene$groups$group
    on Fragment$SceneMarkerDetail$scene$groups$group {
  CopyWith$Fragment$SceneMarkerDetail$scene$groups$group<
    Fragment$SceneMarkerDetail$scene$groups$group
  >
  get copyWith =>
      CopyWith$Fragment$SceneMarkerDetail$scene$groups$group(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerDetail$scene$groups$group<TRes> {
  factory CopyWith$Fragment$SceneMarkerDetail$scene$groups$group(
    Fragment$SceneMarkerDetail$scene$groups$group instance,
    TRes Function(Fragment$SceneMarkerDetail$scene$groups$group) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerDetail$scene$groups$group;

  factory CopyWith$Fragment$SceneMarkerDetail$scene$groups$group.stub(
    TRes res,
  ) = _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$groups$group;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneMarkerDetail$scene$groups$group<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$groups$group<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerDetail$scene$groups$group(
    this._instance,
    this._then,
  );

  final Fragment$SceneMarkerDetail$scene$groups$group _instance;

  final TRes Function(Fragment$SceneMarkerDetail$scene$groups$group) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneMarkerDetail$scene$groups$group(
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

class _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$groups$group<TRes>
    implements CopyWith$Fragment$SceneMarkerDetail$scene$groups$group<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerDetail$scene$groups$group(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Variables$Query$FindSceneMarkersCards {
  factory Variables$Query$FindSceneMarkersCards({
    Input$FindFilterType? filter,
    Input$SceneMarkerFilterType? scene_marker_filter,
    List<String>? ids,
  }) => Variables$Query$FindSceneMarkersCards._({
    if (filter != null) r'filter': filter,
    if (scene_marker_filter != null)
      r'scene_marker_filter': scene_marker_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$FindSceneMarkersCards._(this._$data);

  factory Variables$Query$FindSceneMarkersCards.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('scene_marker_filter')) {
      final l$scene_marker_filter = data['scene_marker_filter'];
      result$data['scene_marker_filter'] = l$scene_marker_filter == null
          ? null
          : Input$SceneMarkerFilterType.fromJson(
              (l$scene_marker_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$FindSceneMarkersCards._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$SceneMarkerFilterType? get scene_marker_filter =>
      (_$data['scene_marker_filter'] as Input$SceneMarkerFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('scene_marker_filter')) {
      final l$scene_marker_filter = scene_marker_filter;
      result$data['scene_marker_filter'] = l$scene_marker_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindSceneMarkersCards<
    Variables$Query$FindSceneMarkersCards
  >
  get copyWith =>
      CopyWith$Variables$Query$FindSceneMarkersCards(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindSceneMarkersCards ||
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
    final l$scene_marker_filter = scene_marker_filter;
    final lOther$scene_marker_filter = other.scene_marker_filter;
    if (_$data.containsKey('scene_marker_filter') !=
        other._$data.containsKey('scene_marker_filter')) {
      return false;
    }
    if (l$scene_marker_filter != lOther$scene_marker_filter) {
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
    final l$scene_marker_filter = scene_marker_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('scene_marker_filter')
          ? l$scene_marker_filter
          : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindSceneMarkersCards<TRes> {
  factory CopyWith$Variables$Query$FindSceneMarkersCards(
    Variables$Query$FindSceneMarkersCards instance,
    TRes Function(Variables$Query$FindSceneMarkersCards) then,
  ) = _CopyWithImpl$Variables$Query$FindSceneMarkersCards;

  factory CopyWith$Variables$Query$FindSceneMarkersCards.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindSceneMarkersCards;

  TRes call({
    Input$FindFilterType? filter,
    Input$SceneMarkerFilterType? scene_marker_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$FindSceneMarkersCards<TRes>
    implements CopyWith$Variables$Query$FindSceneMarkersCards<TRes> {
  _CopyWithImpl$Variables$Query$FindSceneMarkersCards(
    this._instance,
    this._then,
  );

  final Variables$Query$FindSceneMarkersCards _instance;

  final TRes Function(Variables$Query$FindSceneMarkersCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? scene_marker_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$FindSceneMarkersCards._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (scene_marker_filter != _undefined)
        'scene_marker_filter':
            (scene_marker_filter as Input$SceneMarkerFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindSceneMarkersCards<TRes>
    implements CopyWith$Variables$Query$FindSceneMarkersCards<TRes> {
  _CopyWithStubImpl$Variables$Query$FindSceneMarkersCards(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$SceneMarkerFilterType? scene_marker_filter,
    List<String>? ids,
  }) => _res;
}

class Query$FindSceneMarkersCards {
  Query$FindSceneMarkersCards({
    required this.findSceneMarkers,
    this.$__typename = 'Query',
  });

  factory Query$FindSceneMarkersCards.fromJson(Map<String, dynamic> json) {
    final l$findSceneMarkers = json['findSceneMarkers'];
    final l$$__typename = json['__typename'];
    return Query$FindSceneMarkersCards(
      findSceneMarkers: Query$FindSceneMarkersCards$findSceneMarkers.fromJson(
        (l$findSceneMarkers as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindSceneMarkersCards$findSceneMarkers findSceneMarkers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findSceneMarkers = findSceneMarkers;
    _resultData['findSceneMarkers'] = l$findSceneMarkers.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findSceneMarkers = findSceneMarkers;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findSceneMarkers, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindSceneMarkersCards ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$findSceneMarkers = findSceneMarkers;
    final lOther$findSceneMarkers = other.findSceneMarkers;
    if (l$findSceneMarkers != lOther$findSceneMarkers) {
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

extension UtilityExtension$Query$FindSceneMarkersCards
    on Query$FindSceneMarkersCards {
  CopyWith$Query$FindSceneMarkersCards<Query$FindSceneMarkersCards>
  get copyWith => CopyWith$Query$FindSceneMarkersCards(this, (i) => i);
}

abstract class CopyWith$Query$FindSceneMarkersCards<TRes> {
  factory CopyWith$Query$FindSceneMarkersCards(
    Query$FindSceneMarkersCards instance,
    TRes Function(Query$FindSceneMarkersCards) then,
  ) = _CopyWithImpl$Query$FindSceneMarkersCards;

  factory CopyWith$Query$FindSceneMarkersCards.stub(TRes res) =
      _CopyWithStubImpl$Query$FindSceneMarkersCards;

  TRes call({
    Query$FindSceneMarkersCards$findSceneMarkers? findSceneMarkers,
    String? $__typename,
  });
  CopyWith$Query$FindSceneMarkersCards$findSceneMarkers<TRes>
  get findSceneMarkers;
}

class _CopyWithImpl$Query$FindSceneMarkersCards<TRes>
    implements CopyWith$Query$FindSceneMarkersCards<TRes> {
  _CopyWithImpl$Query$FindSceneMarkersCards(this._instance, this._then);

  final Query$FindSceneMarkersCards _instance;

  final TRes Function(Query$FindSceneMarkersCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findSceneMarkers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindSceneMarkersCards(
      findSceneMarkers:
          findSceneMarkers == _undefined || findSceneMarkers == null
          ? _instance.findSceneMarkers
          : (findSceneMarkers as Query$FindSceneMarkersCards$findSceneMarkers),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindSceneMarkersCards$findSceneMarkers<TRes>
  get findSceneMarkers {
    final local$findSceneMarkers = _instance.findSceneMarkers;
    return CopyWith$Query$FindSceneMarkersCards$findSceneMarkers(
      local$findSceneMarkers,
      (e) => call(findSceneMarkers: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindSceneMarkersCards<TRes>
    implements CopyWith$Query$FindSceneMarkersCards<TRes> {
  _CopyWithStubImpl$Query$FindSceneMarkersCards(this._res);

  TRes _res;

  call({
    Query$FindSceneMarkersCards$findSceneMarkers? findSceneMarkers,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FindSceneMarkersCards$findSceneMarkers<TRes>
  get findSceneMarkers =>
      CopyWith$Query$FindSceneMarkersCards$findSceneMarkers.stub(_res);
}

const documentNodeQueryFindSceneMarkersCards = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindSceneMarkersCards'),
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
          variable: VariableNode(name: NameNode(value: 'scene_marker_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneMarkerFilterType'),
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
            name: NameNode(value: 'findSceneMarkers'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'scene_marker_filter'),
                value: VariableNode(
                  name: NameNode(value: 'scene_marker_filter'),
                ),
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
                  name: NameNode(value: 'scene_markers'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'SceneMarkerCard'),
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
    fragmentDefinitionSceneMarkerCard,
  ],
);
Query$FindSceneMarkersCards _parserFn$Query$FindSceneMarkersCards(
  Map<String, dynamic> data,
) => Query$FindSceneMarkersCards.fromJson(data);
typedef OnQueryComplete$Query$FindSceneMarkersCards = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindSceneMarkersCards?,
);

class Options$Query$FindSceneMarkersCards
    extends graphql.QueryOptions<Query$FindSceneMarkersCards> {
  Options$Query$FindSceneMarkersCards({
    String? operationName,
    Variables$Query$FindSceneMarkersCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindSceneMarkersCards? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindSceneMarkersCards? onComplete,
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
                     : _parserFn$Query$FindSceneMarkersCards(data),
               ),
         onError: onError,
         document: documentNodeQueryFindSceneMarkersCards,
         parserFn: _parserFn$Query$FindSceneMarkersCards,
       );

  final OnQueryComplete$Query$FindSceneMarkersCards? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindSceneMarkersCards
    extends graphql.WatchQueryOptions<Query$FindSceneMarkersCards> {
  WatchOptions$Query$FindSceneMarkersCards({
    String? operationName,
    Variables$Query$FindSceneMarkersCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindSceneMarkersCards? typedOptimisticResult,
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
         document: documentNodeQueryFindSceneMarkersCards,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindSceneMarkersCards,
       );
}

class FetchMoreOptions$Query$FindSceneMarkersCards
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindSceneMarkersCards({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindSceneMarkersCards? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindSceneMarkersCards,
       );
}

extension ClientExtension$Query$FindSceneMarkersCards on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindSceneMarkersCards>>
  query$FindSceneMarkersCards([
    Options$Query$FindSceneMarkersCards? options,
  ]) async =>
      await this.query(options ?? Options$Query$FindSceneMarkersCards());

  graphql.ObservableQuery<Query$FindSceneMarkersCards>
  watchQuery$FindSceneMarkersCards([
    WatchOptions$Query$FindSceneMarkersCards? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindSceneMarkersCards());

  void writeQuery$FindSceneMarkersCards({
    required Query$FindSceneMarkersCards data,
    Variables$Query$FindSceneMarkersCards? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFindSceneMarkersCards,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindSceneMarkersCards? readQuery$FindSceneMarkersCards({
    Variables$Query$FindSceneMarkersCards? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindSceneMarkersCards,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindSceneMarkersCards.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindSceneMarkersCards>
useQuery$FindSceneMarkersCards([
  Options$Query$FindSceneMarkersCards? options,
]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FindSceneMarkersCards());
graphql.ObservableQuery<Query$FindSceneMarkersCards>
useWatchQuery$FindSceneMarkersCards([
  WatchOptions$Query$FindSceneMarkersCards? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindSceneMarkersCards(),
);

class Query$FindSceneMarkersCards$Widget
    extends graphql_flutter.Query<Query$FindSceneMarkersCards> {
  Query$FindSceneMarkersCards$Widget({
    widgets.Key? key,
    Options$Query$FindSceneMarkersCards? options,
    required graphql_flutter.QueryBuilder<Query$FindSceneMarkersCards> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindSceneMarkersCards(),
         builder: builder,
       );
}

class Query$FindSceneMarkersCards$findSceneMarkers {
  Query$FindSceneMarkersCards$findSceneMarkers({
    required this.scene_markers,
    this.$__typename = 'FindSceneMarkersResultType',
  });

  factory Query$FindSceneMarkersCards$findSceneMarkers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$scene_markers = json['scene_markers'];
    final l$$__typename = json['__typename'];
    return Query$FindSceneMarkersCards$findSceneMarkers(
      scene_markers: (l$scene_markers as List<dynamic>)
          .map(
            (e) =>
                Fragment$SceneMarkerCard.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$SceneMarkerCard> scene_markers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scene_markers = scene_markers;
    _resultData['scene_markers'] = l$scene_markers
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scene_markers = scene_markers;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$scene_markers.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindSceneMarkersCards$findSceneMarkers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scene_markers = scene_markers;
    final lOther$scene_markers = other.scene_markers;
    if (l$scene_markers.length != lOther$scene_markers.length) {
      return false;
    }
    for (int i = 0; i < l$scene_markers.length; i++) {
      final l$scene_markers$entry = l$scene_markers[i];
      final lOther$scene_markers$entry = lOther$scene_markers[i];
      if (l$scene_markers$entry != lOther$scene_markers$entry) {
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

extension UtilityExtension$Query$FindSceneMarkersCards$findSceneMarkers
    on Query$FindSceneMarkersCards$findSceneMarkers {
  CopyWith$Query$FindSceneMarkersCards$findSceneMarkers<
    Query$FindSceneMarkersCards$findSceneMarkers
  >
  get copyWith =>
      CopyWith$Query$FindSceneMarkersCards$findSceneMarkers(this, (i) => i);
}

abstract class CopyWith$Query$FindSceneMarkersCards$findSceneMarkers<TRes> {
  factory CopyWith$Query$FindSceneMarkersCards$findSceneMarkers(
    Query$FindSceneMarkersCards$findSceneMarkers instance,
    TRes Function(Query$FindSceneMarkersCards$findSceneMarkers) then,
  ) = _CopyWithImpl$Query$FindSceneMarkersCards$findSceneMarkers;

  factory CopyWith$Query$FindSceneMarkersCards$findSceneMarkers.stub(TRes res) =
      _CopyWithStubImpl$Query$FindSceneMarkersCards$findSceneMarkers;

  TRes call({
    List<Fragment$SceneMarkerCard>? scene_markers,
    String? $__typename,
  });
  TRes scene_markers(
    Iterable<Fragment$SceneMarkerCard> Function(
      Iterable<CopyWith$Fragment$SceneMarkerCard<Fragment$SceneMarkerCard>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindSceneMarkersCards$findSceneMarkers<TRes>
    implements CopyWith$Query$FindSceneMarkersCards$findSceneMarkers<TRes> {
  _CopyWithImpl$Query$FindSceneMarkersCards$findSceneMarkers(
    this._instance,
    this._then,
  );

  final Query$FindSceneMarkersCards$findSceneMarkers _instance;

  final TRes Function(Query$FindSceneMarkersCards$findSceneMarkers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scene_markers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindSceneMarkersCards$findSceneMarkers(
      scene_markers: scene_markers == _undefined || scene_markers == null
          ? _instance.scene_markers
          : (scene_markers as List<Fragment$SceneMarkerCard>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scene_markers(
    Iterable<Fragment$SceneMarkerCard> Function(
      Iterable<CopyWith$Fragment$SceneMarkerCard<Fragment$SceneMarkerCard>>,
    )
    _fn,
  ) => call(
    scene_markers: _fn(
      _instance.scene_markers.map(
        (e) => CopyWith$Fragment$SceneMarkerCard(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindSceneMarkersCards$findSceneMarkers<TRes>
    implements CopyWith$Query$FindSceneMarkersCards$findSceneMarkers<TRes> {
  _CopyWithStubImpl$Query$FindSceneMarkersCards$findSceneMarkers(this._res);

  TRes _res;

  call({List<Fragment$SceneMarkerCard>? scene_markers, String? $__typename}) =>
      _res;

  scene_markers(_fn) => _res;
}

class Variables$Query$CountSceneMarkers {
  factory Variables$Query$CountSceneMarkers({
    Input$FindFilterType? filter,
    Input$SceneMarkerFilterType? scene_marker_filter,
    List<String>? ids,
  }) => Variables$Query$CountSceneMarkers._({
    if (filter != null) r'filter': filter,
    if (scene_marker_filter != null)
      r'scene_marker_filter': scene_marker_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$CountSceneMarkers._(this._$data);

  factory Variables$Query$CountSceneMarkers.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('scene_marker_filter')) {
      final l$scene_marker_filter = data['scene_marker_filter'];
      result$data['scene_marker_filter'] = l$scene_marker_filter == null
          ? null
          : Input$SceneMarkerFilterType.fromJson(
              (l$scene_marker_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$CountSceneMarkers._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$SceneMarkerFilterType? get scene_marker_filter =>
      (_$data['scene_marker_filter'] as Input$SceneMarkerFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('scene_marker_filter')) {
      final l$scene_marker_filter = scene_marker_filter;
      result$data['scene_marker_filter'] = l$scene_marker_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$CountSceneMarkers<Variables$Query$CountSceneMarkers>
  get copyWith => CopyWith$Variables$Query$CountSceneMarkers(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$CountSceneMarkers ||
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
    final l$scene_marker_filter = scene_marker_filter;
    final lOther$scene_marker_filter = other.scene_marker_filter;
    if (_$data.containsKey('scene_marker_filter') !=
        other._$data.containsKey('scene_marker_filter')) {
      return false;
    }
    if (l$scene_marker_filter != lOther$scene_marker_filter) {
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
    final l$scene_marker_filter = scene_marker_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('scene_marker_filter')
          ? l$scene_marker_filter
          : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$CountSceneMarkers<TRes> {
  factory CopyWith$Variables$Query$CountSceneMarkers(
    Variables$Query$CountSceneMarkers instance,
    TRes Function(Variables$Query$CountSceneMarkers) then,
  ) = _CopyWithImpl$Variables$Query$CountSceneMarkers;

  factory CopyWith$Variables$Query$CountSceneMarkers.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$CountSceneMarkers;

  TRes call({
    Input$FindFilterType? filter,
    Input$SceneMarkerFilterType? scene_marker_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$CountSceneMarkers<TRes>
    implements CopyWith$Variables$Query$CountSceneMarkers<TRes> {
  _CopyWithImpl$Variables$Query$CountSceneMarkers(this._instance, this._then);

  final Variables$Query$CountSceneMarkers _instance;

  final TRes Function(Variables$Query$CountSceneMarkers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? scene_marker_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$CountSceneMarkers._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (scene_marker_filter != _undefined)
        'scene_marker_filter':
            (scene_marker_filter as Input$SceneMarkerFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$CountSceneMarkers<TRes>
    implements CopyWith$Variables$Query$CountSceneMarkers<TRes> {
  _CopyWithStubImpl$Variables$Query$CountSceneMarkers(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$SceneMarkerFilterType? scene_marker_filter,
    List<String>? ids,
  }) => _res;
}

class Query$CountSceneMarkers {
  Query$CountSceneMarkers({
    required this.findSceneMarkers,
    this.$__typename = 'Query',
  });

  factory Query$CountSceneMarkers.fromJson(Map<String, dynamic> json) {
    final l$findSceneMarkers = json['findSceneMarkers'];
    final l$$__typename = json['__typename'];
    return Query$CountSceneMarkers(
      findSceneMarkers: Query$CountSceneMarkers$findSceneMarkers.fromJson(
        (l$findSceneMarkers as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$CountSceneMarkers$findSceneMarkers findSceneMarkers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findSceneMarkers = findSceneMarkers;
    _resultData['findSceneMarkers'] = l$findSceneMarkers.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findSceneMarkers = findSceneMarkers;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findSceneMarkers, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$CountSceneMarkers || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findSceneMarkers = findSceneMarkers;
    final lOther$findSceneMarkers = other.findSceneMarkers;
    if (l$findSceneMarkers != lOther$findSceneMarkers) {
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

extension UtilityExtension$Query$CountSceneMarkers on Query$CountSceneMarkers {
  CopyWith$Query$CountSceneMarkers<Query$CountSceneMarkers> get copyWith =>
      CopyWith$Query$CountSceneMarkers(this, (i) => i);
}

abstract class CopyWith$Query$CountSceneMarkers<TRes> {
  factory CopyWith$Query$CountSceneMarkers(
    Query$CountSceneMarkers instance,
    TRes Function(Query$CountSceneMarkers) then,
  ) = _CopyWithImpl$Query$CountSceneMarkers;

  factory CopyWith$Query$CountSceneMarkers.stub(TRes res) =
      _CopyWithStubImpl$Query$CountSceneMarkers;

  TRes call({
    Query$CountSceneMarkers$findSceneMarkers? findSceneMarkers,
    String? $__typename,
  });
  CopyWith$Query$CountSceneMarkers$findSceneMarkers<TRes> get findSceneMarkers;
}

class _CopyWithImpl$Query$CountSceneMarkers<TRes>
    implements CopyWith$Query$CountSceneMarkers<TRes> {
  _CopyWithImpl$Query$CountSceneMarkers(this._instance, this._then);

  final Query$CountSceneMarkers _instance;

  final TRes Function(Query$CountSceneMarkers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findSceneMarkers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$CountSceneMarkers(
      findSceneMarkers:
          findSceneMarkers == _undefined || findSceneMarkers == null
          ? _instance.findSceneMarkers
          : (findSceneMarkers as Query$CountSceneMarkers$findSceneMarkers),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$CountSceneMarkers$findSceneMarkers<TRes> get findSceneMarkers {
    final local$findSceneMarkers = _instance.findSceneMarkers;
    return CopyWith$Query$CountSceneMarkers$findSceneMarkers(
      local$findSceneMarkers,
      (e) => call(findSceneMarkers: e),
    );
  }
}

class _CopyWithStubImpl$Query$CountSceneMarkers<TRes>
    implements CopyWith$Query$CountSceneMarkers<TRes> {
  _CopyWithStubImpl$Query$CountSceneMarkers(this._res);

  TRes _res;

  call({
    Query$CountSceneMarkers$findSceneMarkers? findSceneMarkers,
    String? $__typename,
  }) => _res;

  CopyWith$Query$CountSceneMarkers$findSceneMarkers<TRes>
  get findSceneMarkers =>
      CopyWith$Query$CountSceneMarkers$findSceneMarkers.stub(_res);
}

const documentNodeQueryCountSceneMarkers = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'CountSceneMarkers'),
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
          variable: VariableNode(name: NameNode(value: 'scene_marker_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneMarkerFilterType'),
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
            name: NameNode(value: 'findSceneMarkers'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'scene_marker_filter'),
                value: VariableNode(
                  name: NameNode(value: 'scene_marker_filter'),
                ),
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
Query$CountSceneMarkers _parserFn$Query$CountSceneMarkers(
  Map<String, dynamic> data,
) => Query$CountSceneMarkers.fromJson(data);
typedef OnQueryComplete$Query$CountSceneMarkers = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$CountSceneMarkers?,
);

class Options$Query$CountSceneMarkers
    extends graphql.QueryOptions<Query$CountSceneMarkers> {
  Options$Query$CountSceneMarkers({
    String? operationName,
    Variables$Query$CountSceneMarkers? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountSceneMarkers? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$CountSceneMarkers? onComplete,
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
                 data == null ? null : _parserFn$Query$CountSceneMarkers(data),
               ),
         onError: onError,
         document: documentNodeQueryCountSceneMarkers,
         parserFn: _parserFn$Query$CountSceneMarkers,
       );

  final OnQueryComplete$Query$CountSceneMarkers? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$CountSceneMarkers
    extends graphql.WatchQueryOptions<Query$CountSceneMarkers> {
  WatchOptions$Query$CountSceneMarkers({
    String? operationName,
    Variables$Query$CountSceneMarkers? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountSceneMarkers? typedOptimisticResult,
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
         document: documentNodeQueryCountSceneMarkers,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$CountSceneMarkers,
       );
}

class FetchMoreOptions$Query$CountSceneMarkers
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$CountSceneMarkers({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$CountSceneMarkers? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryCountSceneMarkers,
       );
}

extension ClientExtension$Query$CountSceneMarkers on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$CountSceneMarkers>> query$CountSceneMarkers([
    Options$Query$CountSceneMarkers? options,
  ]) async => await this.query(options ?? Options$Query$CountSceneMarkers());

  graphql.ObservableQuery<Query$CountSceneMarkers>
  watchQuery$CountSceneMarkers([
    WatchOptions$Query$CountSceneMarkers? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$CountSceneMarkers());

  void writeQuery$CountSceneMarkers({
    required Query$CountSceneMarkers data,
    Variables$Query$CountSceneMarkers? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryCountSceneMarkers,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$CountSceneMarkers? readQuery$CountSceneMarkers({
    Variables$Query$CountSceneMarkers? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryCountSceneMarkers,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$CountSceneMarkers.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$CountSceneMarkers>
useQuery$CountSceneMarkers([Options$Query$CountSceneMarkers? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$CountSceneMarkers());
graphql.ObservableQuery<Query$CountSceneMarkers>
useWatchQuery$CountSceneMarkers([
  WatchOptions$Query$CountSceneMarkers? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$CountSceneMarkers(),
);

class Query$CountSceneMarkers$Widget
    extends graphql_flutter.Query<Query$CountSceneMarkers> {
  Query$CountSceneMarkers$Widget({
    widgets.Key? key,
    Options$Query$CountSceneMarkers? options,
    required graphql_flutter.QueryBuilder<Query$CountSceneMarkers> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$CountSceneMarkers(),
         builder: builder,
       );
}

class Query$CountSceneMarkers$findSceneMarkers {
  Query$CountSceneMarkers$findSceneMarkers({
    required this.count,
    this.$__typename = 'FindSceneMarkersResultType',
  });

  factory Query$CountSceneMarkers$findSceneMarkers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$CountSceneMarkers$findSceneMarkers(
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
    if (other is! Query$CountSceneMarkers$findSceneMarkers ||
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

extension UtilityExtension$Query$CountSceneMarkers$findSceneMarkers
    on Query$CountSceneMarkers$findSceneMarkers {
  CopyWith$Query$CountSceneMarkers$findSceneMarkers<
    Query$CountSceneMarkers$findSceneMarkers
  >
  get copyWith =>
      CopyWith$Query$CountSceneMarkers$findSceneMarkers(this, (i) => i);
}

abstract class CopyWith$Query$CountSceneMarkers$findSceneMarkers<TRes> {
  factory CopyWith$Query$CountSceneMarkers$findSceneMarkers(
    Query$CountSceneMarkers$findSceneMarkers instance,
    TRes Function(Query$CountSceneMarkers$findSceneMarkers) then,
  ) = _CopyWithImpl$Query$CountSceneMarkers$findSceneMarkers;

  factory CopyWith$Query$CountSceneMarkers$findSceneMarkers.stub(TRes res) =
      _CopyWithStubImpl$Query$CountSceneMarkers$findSceneMarkers;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$CountSceneMarkers$findSceneMarkers<TRes>
    implements CopyWith$Query$CountSceneMarkers$findSceneMarkers<TRes> {
  _CopyWithImpl$Query$CountSceneMarkers$findSceneMarkers(
    this._instance,
    this._then,
  );

  final Query$CountSceneMarkers$findSceneMarkers _instance;

  final TRes Function(Query$CountSceneMarkers$findSceneMarkers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$CountSceneMarkers$findSceneMarkers(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$CountSceneMarkers$findSceneMarkers<TRes>
    implements CopyWith$Query$CountSceneMarkers$findSceneMarkers<TRes> {
  _CopyWithStubImpl$Query$CountSceneMarkers$findSceneMarkers(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Query$FindSceneMarkerDetail {
  factory Variables$Query$FindSceneMarkerDetail({List<String>? ids}) =>
      Variables$Query$FindSceneMarkerDetail._({if (ids != null) r'ids': ids});

  Variables$Query$FindSceneMarkerDetail._(this._$data);

  factory Variables$Query$FindSceneMarkerDetail.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$FindSceneMarkerDetail._(result$data);
  }

  Map<String, dynamic> _$data;

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindSceneMarkerDetail<
    Variables$Query$FindSceneMarkerDetail
  >
  get copyWith =>
      CopyWith$Variables$Query$FindSceneMarkerDetail(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindSceneMarkerDetail ||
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
    return true;
  }

  @override
  int get hashCode {
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindSceneMarkerDetail<TRes> {
  factory CopyWith$Variables$Query$FindSceneMarkerDetail(
    Variables$Query$FindSceneMarkerDetail instance,
    TRes Function(Variables$Query$FindSceneMarkerDetail) then,
  ) = _CopyWithImpl$Variables$Query$FindSceneMarkerDetail;

  factory CopyWith$Variables$Query$FindSceneMarkerDetail.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindSceneMarkerDetail;

  TRes call({List<String>? ids});
}

class _CopyWithImpl$Variables$Query$FindSceneMarkerDetail<TRes>
    implements CopyWith$Variables$Query$FindSceneMarkerDetail<TRes> {
  _CopyWithImpl$Variables$Query$FindSceneMarkerDetail(
    this._instance,
    this._then,
  );

  final Variables$Query$FindSceneMarkerDetail _instance;

  final TRes Function(Variables$Query$FindSceneMarkerDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? ids = _undefined}) => _then(
    Variables$Query$FindSceneMarkerDetail._({
      ..._instance._$data,
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindSceneMarkerDetail<TRes>
    implements CopyWith$Variables$Query$FindSceneMarkerDetail<TRes> {
  _CopyWithStubImpl$Variables$Query$FindSceneMarkerDetail(this._res);

  TRes _res;

  call({List<String>? ids}) => _res;
}

class Query$FindSceneMarkerDetail {
  Query$FindSceneMarkerDetail({
    required this.findSceneMarkers,
    this.$__typename = 'Query',
  });

  factory Query$FindSceneMarkerDetail.fromJson(Map<String, dynamic> json) {
    final l$findSceneMarkers = json['findSceneMarkers'];
    final l$$__typename = json['__typename'];
    return Query$FindSceneMarkerDetail(
      findSceneMarkers: Query$FindSceneMarkerDetail$findSceneMarkers.fromJson(
        (l$findSceneMarkers as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindSceneMarkerDetail$findSceneMarkers findSceneMarkers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findSceneMarkers = findSceneMarkers;
    _resultData['findSceneMarkers'] = l$findSceneMarkers.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findSceneMarkers = findSceneMarkers;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findSceneMarkers, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindSceneMarkerDetail ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$findSceneMarkers = findSceneMarkers;
    final lOther$findSceneMarkers = other.findSceneMarkers;
    if (l$findSceneMarkers != lOther$findSceneMarkers) {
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

extension UtilityExtension$Query$FindSceneMarkerDetail
    on Query$FindSceneMarkerDetail {
  CopyWith$Query$FindSceneMarkerDetail<Query$FindSceneMarkerDetail>
  get copyWith => CopyWith$Query$FindSceneMarkerDetail(this, (i) => i);
}

abstract class CopyWith$Query$FindSceneMarkerDetail<TRes> {
  factory CopyWith$Query$FindSceneMarkerDetail(
    Query$FindSceneMarkerDetail instance,
    TRes Function(Query$FindSceneMarkerDetail) then,
  ) = _CopyWithImpl$Query$FindSceneMarkerDetail;

  factory CopyWith$Query$FindSceneMarkerDetail.stub(TRes res) =
      _CopyWithStubImpl$Query$FindSceneMarkerDetail;

  TRes call({
    Query$FindSceneMarkerDetail$findSceneMarkers? findSceneMarkers,
    String? $__typename,
  });
  CopyWith$Query$FindSceneMarkerDetail$findSceneMarkers<TRes>
  get findSceneMarkers;
}

class _CopyWithImpl$Query$FindSceneMarkerDetail<TRes>
    implements CopyWith$Query$FindSceneMarkerDetail<TRes> {
  _CopyWithImpl$Query$FindSceneMarkerDetail(this._instance, this._then);

  final Query$FindSceneMarkerDetail _instance;

  final TRes Function(Query$FindSceneMarkerDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findSceneMarkers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindSceneMarkerDetail(
      findSceneMarkers:
          findSceneMarkers == _undefined || findSceneMarkers == null
          ? _instance.findSceneMarkers
          : (findSceneMarkers as Query$FindSceneMarkerDetail$findSceneMarkers),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindSceneMarkerDetail$findSceneMarkers<TRes>
  get findSceneMarkers {
    final local$findSceneMarkers = _instance.findSceneMarkers;
    return CopyWith$Query$FindSceneMarkerDetail$findSceneMarkers(
      local$findSceneMarkers,
      (e) => call(findSceneMarkers: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindSceneMarkerDetail<TRes>
    implements CopyWith$Query$FindSceneMarkerDetail<TRes> {
  _CopyWithStubImpl$Query$FindSceneMarkerDetail(this._res);

  TRes _res;

  call({
    Query$FindSceneMarkerDetail$findSceneMarkers? findSceneMarkers,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FindSceneMarkerDetail$findSceneMarkers<TRes>
  get findSceneMarkers =>
      CopyWith$Query$FindSceneMarkerDetail$findSceneMarkers.stub(_res);
}

const documentNodeQueryFindSceneMarkerDetail = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindSceneMarkerDetail'),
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
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findSceneMarkers'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'scene_markers'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'SceneMarkerDetail'),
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
    fragmentDefinitionSceneMarkerDetail,
    fragmentDefinitionSceneMarkerCard,
    fragmentDefinitionTagRef,
    fragmentDefinitionSceneCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionPerformerRef,
  ],
);
Query$FindSceneMarkerDetail _parserFn$Query$FindSceneMarkerDetail(
  Map<String, dynamic> data,
) => Query$FindSceneMarkerDetail.fromJson(data);
typedef OnQueryComplete$Query$FindSceneMarkerDetail = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindSceneMarkerDetail?,
);

class Options$Query$FindSceneMarkerDetail
    extends graphql.QueryOptions<Query$FindSceneMarkerDetail> {
  Options$Query$FindSceneMarkerDetail({
    String? operationName,
    Variables$Query$FindSceneMarkerDetail? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindSceneMarkerDetail? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindSceneMarkerDetail? onComplete,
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
                     : _parserFn$Query$FindSceneMarkerDetail(data),
               ),
         onError: onError,
         document: documentNodeQueryFindSceneMarkerDetail,
         parserFn: _parserFn$Query$FindSceneMarkerDetail,
       );

  final OnQueryComplete$Query$FindSceneMarkerDetail? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindSceneMarkerDetail
    extends graphql.WatchQueryOptions<Query$FindSceneMarkerDetail> {
  WatchOptions$Query$FindSceneMarkerDetail({
    String? operationName,
    Variables$Query$FindSceneMarkerDetail? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindSceneMarkerDetail? typedOptimisticResult,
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
         document: documentNodeQueryFindSceneMarkerDetail,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindSceneMarkerDetail,
       );
}

class FetchMoreOptions$Query$FindSceneMarkerDetail
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindSceneMarkerDetail({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindSceneMarkerDetail? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindSceneMarkerDetail,
       );
}

extension ClientExtension$Query$FindSceneMarkerDetail on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindSceneMarkerDetail>>
  query$FindSceneMarkerDetail([
    Options$Query$FindSceneMarkerDetail? options,
  ]) async =>
      await this.query(options ?? Options$Query$FindSceneMarkerDetail());

  graphql.ObservableQuery<Query$FindSceneMarkerDetail>
  watchQuery$FindSceneMarkerDetail([
    WatchOptions$Query$FindSceneMarkerDetail? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindSceneMarkerDetail());

  void writeQuery$FindSceneMarkerDetail({
    required Query$FindSceneMarkerDetail data,
    Variables$Query$FindSceneMarkerDetail? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFindSceneMarkerDetail,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindSceneMarkerDetail? readQuery$FindSceneMarkerDetail({
    Variables$Query$FindSceneMarkerDetail? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindSceneMarkerDetail,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindSceneMarkerDetail.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindSceneMarkerDetail>
useQuery$FindSceneMarkerDetail([
  Options$Query$FindSceneMarkerDetail? options,
]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FindSceneMarkerDetail());
graphql.ObservableQuery<Query$FindSceneMarkerDetail>
useWatchQuery$FindSceneMarkerDetail([
  WatchOptions$Query$FindSceneMarkerDetail? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindSceneMarkerDetail(),
);

class Query$FindSceneMarkerDetail$Widget
    extends graphql_flutter.Query<Query$FindSceneMarkerDetail> {
  Query$FindSceneMarkerDetail$Widget({
    widgets.Key? key,
    Options$Query$FindSceneMarkerDetail? options,
    required graphql_flutter.QueryBuilder<Query$FindSceneMarkerDetail> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindSceneMarkerDetail(),
         builder: builder,
       );
}

class Query$FindSceneMarkerDetail$findSceneMarkers {
  Query$FindSceneMarkerDetail$findSceneMarkers({
    required this.scene_markers,
    this.$__typename = 'FindSceneMarkersResultType',
  });

  factory Query$FindSceneMarkerDetail$findSceneMarkers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$scene_markers = json['scene_markers'];
    final l$$__typename = json['__typename'];
    return Query$FindSceneMarkerDetail$findSceneMarkers(
      scene_markers: (l$scene_markers as List<dynamic>)
          .map(
            (e) => Fragment$SceneMarkerDetail.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$SceneMarkerDetail> scene_markers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scene_markers = scene_markers;
    _resultData['scene_markers'] = l$scene_markers
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scene_markers = scene_markers;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$scene_markers.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindSceneMarkerDetail$findSceneMarkers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scene_markers = scene_markers;
    final lOther$scene_markers = other.scene_markers;
    if (l$scene_markers.length != lOther$scene_markers.length) {
      return false;
    }
    for (int i = 0; i < l$scene_markers.length; i++) {
      final l$scene_markers$entry = l$scene_markers[i];
      final lOther$scene_markers$entry = lOther$scene_markers[i];
      if (l$scene_markers$entry != lOther$scene_markers$entry) {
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

extension UtilityExtension$Query$FindSceneMarkerDetail$findSceneMarkers
    on Query$FindSceneMarkerDetail$findSceneMarkers {
  CopyWith$Query$FindSceneMarkerDetail$findSceneMarkers<
    Query$FindSceneMarkerDetail$findSceneMarkers
  >
  get copyWith =>
      CopyWith$Query$FindSceneMarkerDetail$findSceneMarkers(this, (i) => i);
}

abstract class CopyWith$Query$FindSceneMarkerDetail$findSceneMarkers<TRes> {
  factory CopyWith$Query$FindSceneMarkerDetail$findSceneMarkers(
    Query$FindSceneMarkerDetail$findSceneMarkers instance,
    TRes Function(Query$FindSceneMarkerDetail$findSceneMarkers) then,
  ) = _CopyWithImpl$Query$FindSceneMarkerDetail$findSceneMarkers;

  factory CopyWith$Query$FindSceneMarkerDetail$findSceneMarkers.stub(TRes res) =
      _CopyWithStubImpl$Query$FindSceneMarkerDetail$findSceneMarkers;

  TRes call({
    List<Fragment$SceneMarkerDetail>? scene_markers,
    String? $__typename,
  });
  TRes scene_markers(
    Iterable<Fragment$SceneMarkerDetail> Function(
      Iterable<CopyWith$Fragment$SceneMarkerDetail<Fragment$SceneMarkerDetail>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindSceneMarkerDetail$findSceneMarkers<TRes>
    implements CopyWith$Query$FindSceneMarkerDetail$findSceneMarkers<TRes> {
  _CopyWithImpl$Query$FindSceneMarkerDetail$findSceneMarkers(
    this._instance,
    this._then,
  );

  final Query$FindSceneMarkerDetail$findSceneMarkers _instance;

  final TRes Function(Query$FindSceneMarkerDetail$findSceneMarkers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scene_markers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindSceneMarkerDetail$findSceneMarkers(
      scene_markers: scene_markers == _undefined || scene_markers == null
          ? _instance.scene_markers
          : (scene_markers as List<Fragment$SceneMarkerDetail>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scene_markers(
    Iterable<Fragment$SceneMarkerDetail> Function(
      Iterable<CopyWith$Fragment$SceneMarkerDetail<Fragment$SceneMarkerDetail>>,
    )
    _fn,
  ) => call(
    scene_markers: _fn(
      _instance.scene_markers.map(
        (e) => CopyWith$Fragment$SceneMarkerDetail(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindSceneMarkerDetail$findSceneMarkers<TRes>
    implements CopyWith$Query$FindSceneMarkerDetail$findSceneMarkers<TRes> {
  _CopyWithStubImpl$Query$FindSceneMarkerDetail$findSceneMarkers(this._res);

  TRes _res;

  call({
    List<Fragment$SceneMarkerDetail>? scene_markers,
    String? $__typename,
  }) => _res;

  scene_markers(_fn) => _res;
}

class Variables$Query$MarkerWall {
  factory Variables$Query$MarkerWall({String? q}) =>
      Variables$Query$MarkerWall._({if (q != null) r'q': q});

  Variables$Query$MarkerWall._(this._$data);

  factory Variables$Query$MarkerWall.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('q')) {
      final l$q = data['q'];
      result$data['q'] = (l$q as String?);
    }
    return Variables$Query$MarkerWall._(result$data);
  }

  Map<String, dynamic> _$data;

  String? get q => (_$data['q'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('q')) {
      final l$q = q;
      result$data['q'] = l$q;
    }
    return result$data;
  }

  CopyWith$Variables$Query$MarkerWall<Variables$Query$MarkerWall>
  get copyWith => CopyWith$Variables$Query$MarkerWall(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$MarkerWall ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$q = q;
    final lOther$q = other.q;
    if (_$data.containsKey('q') != other._$data.containsKey('q')) {
      return false;
    }
    if (l$q != lOther$q) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$q = q;
    return Object.hashAll([_$data.containsKey('q') ? l$q : const {}]);
  }
}

abstract class CopyWith$Variables$Query$MarkerWall<TRes> {
  factory CopyWith$Variables$Query$MarkerWall(
    Variables$Query$MarkerWall instance,
    TRes Function(Variables$Query$MarkerWall) then,
  ) = _CopyWithImpl$Variables$Query$MarkerWall;

  factory CopyWith$Variables$Query$MarkerWall.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$MarkerWall;

  TRes call({String? q});
}

class _CopyWithImpl$Variables$Query$MarkerWall<TRes>
    implements CopyWith$Variables$Query$MarkerWall<TRes> {
  _CopyWithImpl$Variables$Query$MarkerWall(this._instance, this._then);

  final Variables$Query$MarkerWall _instance;

  final TRes Function(Variables$Query$MarkerWall) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? q = _undefined}) => _then(
    Variables$Query$MarkerWall._({
      ..._instance._$data,
      if (q != _undefined) 'q': (q as String?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$MarkerWall<TRes>
    implements CopyWith$Variables$Query$MarkerWall<TRes> {
  _CopyWithStubImpl$Variables$Query$MarkerWall(this._res);

  TRes _res;

  call({String? q}) => _res;
}

class Query$MarkerWall {
  Query$MarkerWall({required this.markerWall, this.$__typename = 'Query'});

  factory Query$MarkerWall.fromJson(Map<String, dynamic> json) {
    final l$markerWall = json['markerWall'];
    final l$$__typename = json['__typename'];
    return Query$MarkerWall(
      markerWall: (l$markerWall as List<dynamic>)
          .map(
            (e) =>
                Fragment$SceneMarkerCard.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$SceneMarkerCard> markerWall;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$markerWall = markerWall;
    _resultData['markerWall'] = l$markerWall.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$markerWall = markerWall;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$markerWall.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$MarkerWall || runtimeType != other.runtimeType) {
      return false;
    }
    final l$markerWall = markerWall;
    final lOther$markerWall = other.markerWall;
    if (l$markerWall.length != lOther$markerWall.length) {
      return false;
    }
    for (int i = 0; i < l$markerWall.length; i++) {
      final l$markerWall$entry = l$markerWall[i];
      final lOther$markerWall$entry = lOther$markerWall[i];
      if (l$markerWall$entry != lOther$markerWall$entry) {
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

extension UtilityExtension$Query$MarkerWall on Query$MarkerWall {
  CopyWith$Query$MarkerWall<Query$MarkerWall> get copyWith =>
      CopyWith$Query$MarkerWall(this, (i) => i);
}

abstract class CopyWith$Query$MarkerWall<TRes> {
  factory CopyWith$Query$MarkerWall(
    Query$MarkerWall instance,
    TRes Function(Query$MarkerWall) then,
  ) = _CopyWithImpl$Query$MarkerWall;

  factory CopyWith$Query$MarkerWall.stub(TRes res) =
      _CopyWithStubImpl$Query$MarkerWall;

  TRes call({List<Fragment$SceneMarkerCard>? markerWall, String? $__typename});
  TRes markerWall(
    Iterable<Fragment$SceneMarkerCard> Function(
      Iterable<CopyWith$Fragment$SceneMarkerCard<Fragment$SceneMarkerCard>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$MarkerWall<TRes>
    implements CopyWith$Query$MarkerWall<TRes> {
  _CopyWithImpl$Query$MarkerWall(this._instance, this._then);

  final Query$MarkerWall _instance;

  final TRes Function(Query$MarkerWall) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? markerWall = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$MarkerWall(
      markerWall: markerWall == _undefined || markerWall == null
          ? _instance.markerWall
          : (markerWall as List<Fragment$SceneMarkerCard>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes markerWall(
    Iterable<Fragment$SceneMarkerCard> Function(
      Iterable<CopyWith$Fragment$SceneMarkerCard<Fragment$SceneMarkerCard>>,
    )
    _fn,
  ) => call(
    markerWall: _fn(
      _instance.markerWall.map(
        (e) => CopyWith$Fragment$SceneMarkerCard(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$MarkerWall<TRes>
    implements CopyWith$Query$MarkerWall<TRes> {
  _CopyWithStubImpl$Query$MarkerWall(this._res);

  TRes _res;

  call({List<Fragment$SceneMarkerCard>? markerWall, String? $__typename}) =>
      _res;

  markerWall(_fn) => _res;
}

const documentNodeQueryMarkerWall = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'MarkerWall'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'q')),
          type: NamedTypeNode(
            name: NameNode(value: 'String'),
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
            name: NameNode(value: 'markerWall'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'q'),
                value: VariableNode(name: NameNode(value: 'q')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'SceneMarkerCard'),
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
    fragmentDefinitionSceneMarkerCard,
  ],
);
Query$MarkerWall _parserFn$Query$MarkerWall(Map<String, dynamic> data) =>
    Query$MarkerWall.fromJson(data);
typedef OnQueryComplete$Query$MarkerWall = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$MarkerWall?,
);

class Options$Query$MarkerWall extends graphql.QueryOptions<Query$MarkerWall> {
  Options$Query$MarkerWall({
    String? operationName,
    Variables$Query$MarkerWall? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$MarkerWall? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$MarkerWall? onComplete,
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
                 data == null ? null : _parserFn$Query$MarkerWall(data),
               ),
         onError: onError,
         document: documentNodeQueryMarkerWall,
         parserFn: _parserFn$Query$MarkerWall,
       );

  final OnQueryComplete$Query$MarkerWall? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$MarkerWall
    extends graphql.WatchQueryOptions<Query$MarkerWall> {
  WatchOptions$Query$MarkerWall({
    String? operationName,
    Variables$Query$MarkerWall? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$MarkerWall? typedOptimisticResult,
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
         document: documentNodeQueryMarkerWall,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$MarkerWall,
       );
}

class FetchMoreOptions$Query$MarkerWall extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$MarkerWall({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$MarkerWall? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryMarkerWall,
       );
}

extension ClientExtension$Query$MarkerWall on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$MarkerWall>> query$MarkerWall([
    Options$Query$MarkerWall? options,
  ]) async => await this.query(options ?? Options$Query$MarkerWall());

  graphql.ObservableQuery<Query$MarkerWall> watchQuery$MarkerWall([
    WatchOptions$Query$MarkerWall? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$MarkerWall());

  void writeQuery$MarkerWall({
    required Query$MarkerWall data,
    Variables$Query$MarkerWall? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryMarkerWall),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$MarkerWall? readQuery$MarkerWall({
    Variables$Query$MarkerWall? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryMarkerWall),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$MarkerWall.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$MarkerWall> useQuery$MarkerWall([
  Options$Query$MarkerWall? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$MarkerWall());
graphql.ObservableQuery<Query$MarkerWall> useWatchQuery$MarkerWall([
  WatchOptions$Query$MarkerWall? options,
]) => graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$MarkerWall());

class Query$MarkerWall$Widget extends graphql_flutter.Query<Query$MarkerWall> {
  Query$MarkerWall$Widget({
    widgets.Key? key,
    Options$Query$MarkerWall? options,
    required graphql_flutter.QueryBuilder<Query$MarkerWall> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$MarkerWall(),
         builder: builder,
       );
}
