import '../../schema/types/gallery.graphql.dart';
import '../../schema/types/group.graphql.dart';
import '../../schema/types/image.graphql.dart';
import '../../schema/types/performer.graphql.dart';
import '../../schema/types/scene-marker.graphql.dart';
import '../../schema/types/scene.graphql.dart';
import '../../schema/types/studio.graphql.dart';
import '../../schema/types/tag.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$EditStashId {
  Fragment$EditStashId({
    required this.endpoint,
    required this.stash_id,
    required this.updated_at,
    this.$__typename = 'StashID',
  });

  factory Fragment$EditStashId.fromJson(Map<String, dynamic> json) {
    final l$endpoint = json['endpoint'];
    final l$stash_id = json['stash_id'];
    final l$updated_at = json['updated_at'];
    final l$$__typename = json['__typename'];
    return Fragment$EditStashId(
      endpoint: (l$endpoint as String),
      stash_id: (l$stash_id as String),
      updated_at: timeFromJson(l$updated_at),
      $__typename: (l$$__typename as String),
    );
  }

  final String endpoint;

  final String stash_id;

  final DateTime updated_at;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$endpoint = endpoint;
    _resultData['endpoint'] = l$endpoint;
    final l$stash_id = stash_id;
    _resultData['stash_id'] = l$stash_id;
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$endpoint = endpoint;
    final l$stash_id = stash_id;
    final l$updated_at = updated_at;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$endpoint,
      l$stash_id,
      l$updated_at,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$EditStashId || runtimeType != other.runtimeType) {
      return false;
    }
    final l$endpoint = endpoint;
    final lOther$endpoint = other.endpoint;
    if (l$endpoint != lOther$endpoint) {
      return false;
    }
    final l$stash_id = stash_id;
    final lOther$stash_id = other.stash_id;
    if (l$stash_id != lOther$stash_id) {
      return false;
    }
    final l$updated_at = updated_at;
    final lOther$updated_at = other.updated_at;
    if (l$updated_at != lOther$updated_at) {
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

extension UtilityExtension$Fragment$EditStashId on Fragment$EditStashId {
  CopyWith$Fragment$EditStashId<Fragment$EditStashId> get copyWith =>
      CopyWith$Fragment$EditStashId(this, (i) => i);
}

abstract class CopyWith$Fragment$EditStashId<TRes> {
  factory CopyWith$Fragment$EditStashId(
    Fragment$EditStashId instance,
    TRes Function(Fragment$EditStashId) then,
  ) = _CopyWithImpl$Fragment$EditStashId;

  factory CopyWith$Fragment$EditStashId.stub(TRes res) =
      _CopyWithStubImpl$Fragment$EditStashId;

  TRes call({
    String? endpoint,
    String? stash_id,
    DateTime? updated_at,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$EditStashId<TRes>
    implements CopyWith$Fragment$EditStashId<TRes> {
  _CopyWithImpl$Fragment$EditStashId(this._instance, this._then);

  final Fragment$EditStashId _instance;

  final TRes Function(Fragment$EditStashId) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? endpoint = _undefined,
    Object? stash_id = _undefined,
    Object? updated_at = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$EditStashId(
      endpoint: endpoint == _undefined || endpoint == null
          ? _instance.endpoint
          : (endpoint as String),
      stash_id: stash_id == _undefined || stash_id == null
          ? _instance.stash_id
          : (stash_id as String),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$EditStashId<TRes>
    implements CopyWith$Fragment$EditStashId<TRes> {
  _CopyWithStubImpl$Fragment$EditStashId(this._res);

  TRes _res;

  call({
    String? endpoint,
    String? stash_id,
    DateTime? updated_at,
    String? $__typename,
  }) => _res;
}

const fragmentDefinitionEditStashId = FragmentDefinitionNode(
  name: NameNode(value: 'EditStashId'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'StashID'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FieldNode(
        name: NameNode(value: 'endpoint'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'stash_id'),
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
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentEditStashId = DocumentNode(
  definitions: [fragmentDefinitionEditStashId],
);

extension ClientExtension$Fragment$EditStashId on graphql.GraphQLClient {
  void writeFragment$EditStashId({
    required Fragment$EditStashId data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'EditStashId',
        document: documentNodeFragmentEditStashId,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$EditStashId? readFragment$EditStashId({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'EditStashId',
          document: documentNodeFragmentEditStashId,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$EditStashId.fromJson(result);
  }
}

class Fragment$SceneEdit {
  Fragment$SceneEdit({
    required this.id,
    this.title,
    this.code,
    this.date,
    this.director,
    required this.urls,
    this.rating100,
    required this.organized,
    this.details,
    this.studio,
    required this.performers,
    required this.tags,
    required this.groups,
    required this.galleries,
    required this.stash_ids,
    required this.custom_fields,
    required this.files,
    this.$__typename = 'Scene',
  });

  factory Fragment$SceneEdit.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$code = json['code'];
    final l$date = json['date'];
    final l$director = json['director'];
    final l$urls = json['urls'];
    final l$rating100 = json['rating100'];
    final l$organized = json['organized'];
    final l$details = json['details'];
    final l$studio = json['studio'];
    final l$performers = json['performers'];
    final l$tags = json['tags'];
    final l$groups = json['groups'];
    final l$galleries = json['galleries'];
    final l$stash_ids = json['stash_ids'];
    final l$custom_fields = json['custom_fields'];
    final l$files = json['files'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneEdit(
      id: (l$id as String),
      title: (l$title as String?),
      code: (l$code as String?),
      date: (l$date as String?),
      director: (l$director as String?),
      urls: (l$urls as List<dynamic>).map((e) => (e as String)).toList(),
      rating100: (l$rating100 as int?),
      organized: (l$organized as bool),
      details: (l$details as String?),
      studio: l$studio == null
          ? null
          : Fragment$SceneEdit$studio.fromJson(
              (l$studio as Map<String, dynamic>),
            ),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Fragment$SceneEdit$performers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) =>
                Fragment$SceneEdit$tags.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      groups: (l$groups as List<dynamic>)
          .map(
            (e) =>
                Fragment$SceneEdit$groups.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Fragment$SceneEdit$galleries.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      stash_ids: (l$stash_ids as List<dynamic>)
          .map(
            (e) => Fragment$EditStashId.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      custom_fields: mapFromJson(l$custom_fields),
      files: (l$files as List<dynamic>)
          .map(
            (e) =>
                Fragment$SceneEdit$files.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final String? code;

  final String? date;

  final String? director;

  final List<String> urls;

  final int? rating100;

  final bool organized;

  final String? details;

  final Fragment$SceneEdit$studio? studio;

  final List<Fragment$SceneEdit$performers> performers;

  final List<Fragment$SceneEdit$tags> tags;

  final List<Fragment$SceneEdit$groups> groups;

  final List<Fragment$SceneEdit$galleries> galleries;

  final List<Fragment$EditStashId> stash_ids;

  final Map<String, dynamic> custom_fields;

  final List<Fragment$SceneEdit$files> files;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$code = code;
    _resultData['code'] = l$code;
    final l$date = date;
    _resultData['date'] = l$date;
    final l$director = director;
    _resultData['director'] = l$director;
    final l$urls = urls;
    _resultData['urls'] = l$urls.map((e) => e).toList();
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$organized = organized;
    _resultData['organized'] = l$organized;
    final l$details = details;
    _resultData['details'] = l$details;
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$groups = groups;
    _resultData['groups'] = l$groups.map((e) => e.toJson()).toList();
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.map((e) => e.toJson()).toList();
    final l$stash_ids = stash_ids;
    _resultData['stash_ids'] = l$stash_ids.map((e) => e.toJson()).toList();
    final l$custom_fields = custom_fields;
    _resultData['custom_fields'] = mapToJson(l$custom_fields);
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$code = code;
    final l$date = date;
    final l$director = director;
    final l$urls = urls;
    final l$rating100 = rating100;
    final l$organized = organized;
    final l$details = details;
    final l$studio = studio;
    final l$performers = performers;
    final l$tags = tags;
    final l$groups = groups;
    final l$galleries = galleries;
    final l$stash_ids = stash_ids;
    final l$custom_fields = custom_fields;
    final l$files = files;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$code,
      l$date,
      l$director,
      Object.hashAll(l$urls.map((v) => v)),
      l$rating100,
      l$organized,
      l$details,
      l$studio,
      Object.hashAll(l$performers.map((v) => v)),
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$groups.map((v) => v)),
      Object.hashAll(l$galleries.map((v) => v)),
      Object.hashAll(l$stash_ids.map((v) => v)),
      l$custom_fields,
      Object.hashAll(l$files.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneEdit || runtimeType != other.runtimeType) {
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
    final l$director = director;
    final lOther$director = other.director;
    if (l$director != lOther$director) {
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
    final l$details = details;
    final lOther$details = other.details;
    if (l$details != lOther$details) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$SceneEdit on Fragment$SceneEdit {
  CopyWith$Fragment$SceneEdit<Fragment$SceneEdit> get copyWith =>
      CopyWith$Fragment$SceneEdit(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneEdit<TRes> {
  factory CopyWith$Fragment$SceneEdit(
    Fragment$SceneEdit instance,
    TRes Function(Fragment$SceneEdit) then,
  ) = _CopyWithImpl$Fragment$SceneEdit;

  factory CopyWith$Fragment$SceneEdit.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneEdit;

  TRes call({
    String? id,
    String? title,
    String? code,
    String? date,
    String? director,
    List<String>? urls,
    int? rating100,
    bool? organized,
    String? details,
    Fragment$SceneEdit$studio? studio,
    List<Fragment$SceneEdit$performers>? performers,
    List<Fragment$SceneEdit$tags>? tags,
    List<Fragment$SceneEdit$groups>? groups,
    List<Fragment$SceneEdit$galleries>? galleries,
    List<Fragment$EditStashId>? stash_ids,
    Map<String, dynamic>? custom_fields,
    List<Fragment$SceneEdit$files>? files,
    String? $__typename,
  });
  CopyWith$Fragment$SceneEdit$studio<TRes> get studio;
  TRes performers(
    Iterable<Fragment$SceneEdit$performers> Function(
      Iterable<
        CopyWith$Fragment$SceneEdit$performers<Fragment$SceneEdit$performers>
      >,
    )
    _fn,
  );
  TRes tags(
    Iterable<Fragment$SceneEdit$tags> Function(
      Iterable<CopyWith$Fragment$SceneEdit$tags<Fragment$SceneEdit$tags>>,
    )
    _fn,
  );
  TRes groups(
    Iterable<Fragment$SceneEdit$groups> Function(
      Iterable<CopyWith$Fragment$SceneEdit$groups<Fragment$SceneEdit$groups>>,
    )
    _fn,
  );
  TRes galleries(
    Iterable<Fragment$SceneEdit$galleries> Function(
      Iterable<
        CopyWith$Fragment$SceneEdit$galleries<Fragment$SceneEdit$galleries>
      >,
    )
    _fn,
  );
  TRes stash_ids(
    Iterable<Fragment$EditStashId> Function(
      Iterable<CopyWith$Fragment$EditStashId<Fragment$EditStashId>>,
    )
    _fn,
  );
  TRes files(
    Iterable<Fragment$SceneEdit$files> Function(
      Iterable<CopyWith$Fragment$SceneEdit$files<Fragment$SceneEdit$files>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$SceneEdit<TRes>
    implements CopyWith$Fragment$SceneEdit<TRes> {
  _CopyWithImpl$Fragment$SceneEdit(this._instance, this._then);

  final Fragment$SceneEdit _instance;

  final TRes Function(Fragment$SceneEdit) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? code = _undefined,
    Object? date = _undefined,
    Object? director = _undefined,
    Object? urls = _undefined,
    Object? rating100 = _undefined,
    Object? organized = _undefined,
    Object? details = _undefined,
    Object? studio = _undefined,
    Object? performers = _undefined,
    Object? tags = _undefined,
    Object? groups = _undefined,
    Object? galleries = _undefined,
    Object? stash_ids = _undefined,
    Object? custom_fields = _undefined,
    Object? files = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneEdit(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      code: code == _undefined ? _instance.code : (code as String?),
      date: date == _undefined ? _instance.date : (date as String?),
      director: director == _undefined
          ? _instance.director
          : (director as String?),
      urls: urls == _undefined || urls == null
          ? _instance.urls
          : (urls as List<String>),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      organized: organized == _undefined || organized == null
          ? _instance.organized
          : (organized as bool),
      details: details == _undefined ? _instance.details : (details as String?),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$SceneEdit$studio?),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers as List<Fragment$SceneEdit$performers>),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$SceneEdit$tags>),
      groups: groups == _undefined || groups == null
          ? _instance.groups
          : (groups as List<Fragment$SceneEdit$groups>),
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Fragment$SceneEdit$galleries>),
      stash_ids: stash_ids == _undefined || stash_ids == null
          ? _instance.stash_ids
          : (stash_ids as List<Fragment$EditStashId>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$SceneEdit$files>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SceneEdit$studio<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Fragment$SceneEdit$studio.stub(_then(_instance))
        : CopyWith$Fragment$SceneEdit$studio(
            local$studio,
            (e) => call(studio: e),
          );
  }

  TRes performers(
    Iterable<Fragment$SceneEdit$performers> Function(
      Iterable<
        CopyWith$Fragment$SceneEdit$performers<Fragment$SceneEdit$performers>
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Fragment$SceneEdit$performers(e, (i) => i),
      ),
    ).toList(),
  );

  TRes tags(
    Iterable<Fragment$SceneEdit$tags> Function(
      Iterable<CopyWith$Fragment$SceneEdit$tags<Fragment$SceneEdit$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map((e) => CopyWith$Fragment$SceneEdit$tags(e, (i) => i)),
    ).toList(),
  );

  TRes groups(
    Iterable<Fragment$SceneEdit$groups> Function(
      Iterable<CopyWith$Fragment$SceneEdit$groups<Fragment$SceneEdit$groups>>,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map(
        (e) => CopyWith$Fragment$SceneEdit$groups(e, (i) => i),
      ),
    ).toList(),
  );

  TRes galleries(
    Iterable<Fragment$SceneEdit$galleries> Function(
      Iterable<
        CopyWith$Fragment$SceneEdit$galleries<Fragment$SceneEdit$galleries>
      >,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) => CopyWith$Fragment$SceneEdit$galleries(e, (i) => i),
      ),
    ).toList(),
  );

  TRes stash_ids(
    Iterable<Fragment$EditStashId> Function(
      Iterable<CopyWith$Fragment$EditStashId<Fragment$EditStashId>>,
    )
    _fn,
  ) => call(
    stash_ids: _fn(
      _instance.stash_ids.map(
        (e) => CopyWith$Fragment$EditStashId(e, (i) => i),
      ),
    ).toList(),
  );

  TRes files(
    Iterable<Fragment$SceneEdit$files> Function(
      Iterable<CopyWith$Fragment$SceneEdit$files<Fragment$SceneEdit$files>>,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$SceneEdit$files(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$SceneEdit<TRes>
    implements CopyWith$Fragment$SceneEdit<TRes> {
  _CopyWithStubImpl$Fragment$SceneEdit(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    String? code,
    String? date,
    String? director,
    List<String>? urls,
    int? rating100,
    bool? organized,
    String? details,
    Fragment$SceneEdit$studio? studio,
    List<Fragment$SceneEdit$performers>? performers,
    List<Fragment$SceneEdit$tags>? tags,
    List<Fragment$SceneEdit$groups>? groups,
    List<Fragment$SceneEdit$galleries>? galleries,
    List<Fragment$EditStashId>? stash_ids,
    Map<String, dynamic>? custom_fields,
    List<Fragment$SceneEdit$files>? files,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$SceneEdit$studio<TRes> get studio =>
      CopyWith$Fragment$SceneEdit$studio.stub(_res);

  performers(_fn) => _res;

  tags(_fn) => _res;

  groups(_fn) => _res;

  galleries(_fn) => _res;

  stash_ids(_fn) => _res;

  files(_fn) => _res;
}

const fragmentDefinitionSceneEdit = FragmentDefinitionNode(
  name: NameNode(value: 'SceneEdit'),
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
        name: NameNode(value: 'title'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'code'),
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
        name: NameNode(value: 'director'),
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
        name: NameNode(value: 'details'),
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
        name: NameNode(value: 'performers'),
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
              name: NameNode(value: 'disambiguation'),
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
        name: NameNode(value: 'galleries'),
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
              name: NameNode(value: 'folder'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: SelectionSetNode(
                selections: [
                  FieldNode(
                    name: NameNode(value: 'path'),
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
        name: NameNode(value: 'stash_ids'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'EditStashId'),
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
        name: NameNode(value: 'files'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: 'path'),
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
const documentNodeFragmentSceneEdit = DocumentNode(
  definitions: [fragmentDefinitionSceneEdit, fragmentDefinitionEditStashId],
);

extension ClientExtension$Fragment$SceneEdit on graphql.GraphQLClient {
  void writeFragment$SceneEdit({
    required Fragment$SceneEdit data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'SceneEdit',
        document: documentNodeFragmentSceneEdit,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$SceneEdit? readFragment$SceneEdit({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'SceneEdit',
          document: documentNodeFragmentSceneEdit,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$SceneEdit.fromJson(result);
  }
}

class Fragment$SceneEdit$studio {
  Fragment$SceneEdit$studio({
    required this.id,
    required this.name,
    this.$__typename = 'Studio',
  });

  factory Fragment$SceneEdit$studio.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneEdit$studio(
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
    if (other is! Fragment$SceneEdit$studio ||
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

extension UtilityExtension$Fragment$SceneEdit$studio
    on Fragment$SceneEdit$studio {
  CopyWith$Fragment$SceneEdit$studio<Fragment$SceneEdit$studio> get copyWith =>
      CopyWith$Fragment$SceneEdit$studio(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneEdit$studio<TRes> {
  factory CopyWith$Fragment$SceneEdit$studio(
    Fragment$SceneEdit$studio instance,
    TRes Function(Fragment$SceneEdit$studio) then,
  ) = _CopyWithImpl$Fragment$SceneEdit$studio;

  factory CopyWith$Fragment$SceneEdit$studio.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneEdit$studio;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneEdit$studio<TRes>
    implements CopyWith$Fragment$SceneEdit$studio<TRes> {
  _CopyWithImpl$Fragment$SceneEdit$studio(this._instance, this._then);

  final Fragment$SceneEdit$studio _instance;

  final TRes Function(Fragment$SceneEdit$studio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneEdit$studio(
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

class _CopyWithStubImpl$Fragment$SceneEdit$studio<TRes>
    implements CopyWith$Fragment$SceneEdit$studio<TRes> {
  _CopyWithStubImpl$Fragment$SceneEdit$studio(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$SceneEdit$performers {
  Fragment$SceneEdit$performers({
    required this.id,
    required this.name,
    this.disambiguation,
    this.$__typename = 'Performer',
  });

  factory Fragment$SceneEdit$performers.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$disambiguation = json['disambiguation'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneEdit$performers(
      id: (l$id as String),
      name: (l$name as String),
      disambiguation: (l$disambiguation as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? disambiguation;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$disambiguation = disambiguation;
    _resultData['disambiguation'] = l$disambiguation;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$disambiguation = disambiguation;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$disambiguation, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneEdit$performers ||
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
    final l$disambiguation = disambiguation;
    final lOther$disambiguation = other.disambiguation;
    if (l$disambiguation != lOther$disambiguation) {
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

extension UtilityExtension$Fragment$SceneEdit$performers
    on Fragment$SceneEdit$performers {
  CopyWith$Fragment$SceneEdit$performers<Fragment$SceneEdit$performers>
  get copyWith => CopyWith$Fragment$SceneEdit$performers(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneEdit$performers<TRes> {
  factory CopyWith$Fragment$SceneEdit$performers(
    Fragment$SceneEdit$performers instance,
    TRes Function(Fragment$SceneEdit$performers) then,
  ) = _CopyWithImpl$Fragment$SceneEdit$performers;

  factory CopyWith$Fragment$SceneEdit$performers.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneEdit$performers;

  TRes call({
    String? id,
    String? name,
    String? disambiguation,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$SceneEdit$performers<TRes>
    implements CopyWith$Fragment$SceneEdit$performers<TRes> {
  _CopyWithImpl$Fragment$SceneEdit$performers(this._instance, this._then);

  final Fragment$SceneEdit$performers _instance;

  final TRes Function(Fragment$SceneEdit$performers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? disambiguation = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneEdit$performers(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      disambiguation: disambiguation == _undefined
          ? _instance.disambiguation
          : (disambiguation as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SceneEdit$performers<TRes>
    implements CopyWith$Fragment$SceneEdit$performers<TRes> {
  _CopyWithStubImpl$Fragment$SceneEdit$performers(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? disambiguation,
    String? $__typename,
  }) => _res;
}

class Fragment$SceneEdit$tags {
  Fragment$SceneEdit$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$SceneEdit$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneEdit$tags(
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
    if (other is! Fragment$SceneEdit$tags || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$SceneEdit$tags on Fragment$SceneEdit$tags {
  CopyWith$Fragment$SceneEdit$tags<Fragment$SceneEdit$tags> get copyWith =>
      CopyWith$Fragment$SceneEdit$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneEdit$tags<TRes> {
  factory CopyWith$Fragment$SceneEdit$tags(
    Fragment$SceneEdit$tags instance,
    TRes Function(Fragment$SceneEdit$tags) then,
  ) = _CopyWithImpl$Fragment$SceneEdit$tags;

  factory CopyWith$Fragment$SceneEdit$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneEdit$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneEdit$tags<TRes>
    implements CopyWith$Fragment$SceneEdit$tags<TRes> {
  _CopyWithImpl$Fragment$SceneEdit$tags(this._instance, this._then);

  final Fragment$SceneEdit$tags _instance;

  final TRes Function(Fragment$SceneEdit$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneEdit$tags(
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

class _CopyWithStubImpl$Fragment$SceneEdit$tags<TRes>
    implements CopyWith$Fragment$SceneEdit$tags<TRes> {
  _CopyWithStubImpl$Fragment$SceneEdit$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$SceneEdit$groups {
  Fragment$SceneEdit$groups({
    this.scene_index,
    required this.group,
    this.$__typename = 'SceneGroup',
  });

  factory Fragment$SceneEdit$groups.fromJson(Map<String, dynamic> json) {
    final l$scene_index = json['scene_index'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneEdit$groups(
      scene_index: (l$scene_index as int?),
      group: Fragment$SceneEdit$groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final int? scene_index;

  final Fragment$SceneEdit$groups$group group;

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
    if (other is! Fragment$SceneEdit$groups ||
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

extension UtilityExtension$Fragment$SceneEdit$groups
    on Fragment$SceneEdit$groups {
  CopyWith$Fragment$SceneEdit$groups<Fragment$SceneEdit$groups> get copyWith =>
      CopyWith$Fragment$SceneEdit$groups(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneEdit$groups<TRes> {
  factory CopyWith$Fragment$SceneEdit$groups(
    Fragment$SceneEdit$groups instance,
    TRes Function(Fragment$SceneEdit$groups) then,
  ) = _CopyWithImpl$Fragment$SceneEdit$groups;

  factory CopyWith$Fragment$SceneEdit$groups.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneEdit$groups;

  TRes call({
    int? scene_index,
    Fragment$SceneEdit$groups$group? group,
    String? $__typename,
  });
  CopyWith$Fragment$SceneEdit$groups$group<TRes> get group;
}

class _CopyWithImpl$Fragment$SceneEdit$groups<TRes>
    implements CopyWith$Fragment$SceneEdit$groups<TRes> {
  _CopyWithImpl$Fragment$SceneEdit$groups(this._instance, this._then);

  final Fragment$SceneEdit$groups _instance;

  final TRes Function(Fragment$SceneEdit$groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scene_index = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneEdit$groups(
      scene_index: scene_index == _undefined
          ? _instance.scene_index
          : (scene_index as int?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Fragment$SceneEdit$groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SceneEdit$groups$group<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Fragment$SceneEdit$groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$SceneEdit$groups<TRes>
    implements CopyWith$Fragment$SceneEdit$groups<TRes> {
  _CopyWithStubImpl$Fragment$SceneEdit$groups(this._res);

  TRes _res;

  call({
    int? scene_index,
    Fragment$SceneEdit$groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$SceneEdit$groups$group<TRes> get group =>
      CopyWith$Fragment$SceneEdit$groups$group.stub(_res);
}

class Fragment$SceneEdit$groups$group {
  Fragment$SceneEdit$groups$group({
    required this.id,
    required this.name,
    this.$__typename = 'Group',
  });

  factory Fragment$SceneEdit$groups$group.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneEdit$groups$group(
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
    if (other is! Fragment$SceneEdit$groups$group ||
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

extension UtilityExtension$Fragment$SceneEdit$groups$group
    on Fragment$SceneEdit$groups$group {
  CopyWith$Fragment$SceneEdit$groups$group<Fragment$SceneEdit$groups$group>
  get copyWith => CopyWith$Fragment$SceneEdit$groups$group(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneEdit$groups$group<TRes> {
  factory CopyWith$Fragment$SceneEdit$groups$group(
    Fragment$SceneEdit$groups$group instance,
    TRes Function(Fragment$SceneEdit$groups$group) then,
  ) = _CopyWithImpl$Fragment$SceneEdit$groups$group;

  factory CopyWith$Fragment$SceneEdit$groups$group.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneEdit$groups$group;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneEdit$groups$group<TRes>
    implements CopyWith$Fragment$SceneEdit$groups$group<TRes> {
  _CopyWithImpl$Fragment$SceneEdit$groups$group(this._instance, this._then);

  final Fragment$SceneEdit$groups$group _instance;

  final TRes Function(Fragment$SceneEdit$groups$group) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneEdit$groups$group(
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

class _CopyWithStubImpl$Fragment$SceneEdit$groups$group<TRes>
    implements CopyWith$Fragment$SceneEdit$groups$group<TRes> {
  _CopyWithStubImpl$Fragment$SceneEdit$groups$group(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$SceneEdit$galleries {
  Fragment$SceneEdit$galleries({
    required this.id,
    this.title,
    required this.files,
    this.folder,
    this.$__typename = 'Gallery',
  });

  factory Fragment$SceneEdit$galleries.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$files = json['files'];
    final l$folder = json['folder'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneEdit$galleries(
      id: (l$id as String),
      title: (l$title as String?),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$SceneEdit$galleries$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      folder: l$folder == null
          ? null
          : Fragment$SceneEdit$galleries$folder.fromJson(
              (l$folder as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final List<Fragment$SceneEdit$galleries$files> files;

  final Fragment$SceneEdit$galleries$folder? folder;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$folder = folder;
    _resultData['folder'] = l$folder?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$files = files;
    final l$folder = folder;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      Object.hashAll(l$files.map((v) => v)),
      l$folder,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneEdit$galleries ||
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
    final l$folder = folder;
    final lOther$folder = other.folder;
    if (l$folder != lOther$folder) {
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

extension UtilityExtension$Fragment$SceneEdit$galleries
    on Fragment$SceneEdit$galleries {
  CopyWith$Fragment$SceneEdit$galleries<Fragment$SceneEdit$galleries>
  get copyWith => CopyWith$Fragment$SceneEdit$galleries(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneEdit$galleries<TRes> {
  factory CopyWith$Fragment$SceneEdit$galleries(
    Fragment$SceneEdit$galleries instance,
    TRes Function(Fragment$SceneEdit$galleries) then,
  ) = _CopyWithImpl$Fragment$SceneEdit$galleries;

  factory CopyWith$Fragment$SceneEdit$galleries.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneEdit$galleries;

  TRes call({
    String? id,
    String? title,
    List<Fragment$SceneEdit$galleries$files>? files,
    Fragment$SceneEdit$galleries$folder? folder,
    String? $__typename,
  });
  TRes files(
    Iterable<Fragment$SceneEdit$galleries$files> Function(
      Iterable<
        CopyWith$Fragment$SceneEdit$galleries$files<
          Fragment$SceneEdit$galleries$files
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$SceneEdit$galleries$folder<TRes> get folder;
}

class _CopyWithImpl$Fragment$SceneEdit$galleries<TRes>
    implements CopyWith$Fragment$SceneEdit$galleries<TRes> {
  _CopyWithImpl$Fragment$SceneEdit$galleries(this._instance, this._then);

  final Fragment$SceneEdit$galleries _instance;

  final TRes Function(Fragment$SceneEdit$galleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? files = _undefined,
    Object? folder = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneEdit$galleries(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$SceneEdit$galleries$files>),
      folder: folder == _undefined
          ? _instance.folder
          : (folder as Fragment$SceneEdit$galleries$folder?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes files(
    Iterable<Fragment$SceneEdit$galleries$files> Function(
      Iterable<
        CopyWith$Fragment$SceneEdit$galleries$files<
          Fragment$SceneEdit$galleries$files
        >
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$SceneEdit$galleries$files(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$SceneEdit$galleries$folder<TRes> get folder {
    final local$folder = _instance.folder;
    return local$folder == null
        ? CopyWith$Fragment$SceneEdit$galleries$folder.stub(_then(_instance))
        : CopyWith$Fragment$SceneEdit$galleries$folder(
            local$folder,
            (e) => call(folder: e),
          );
  }
}

class _CopyWithStubImpl$Fragment$SceneEdit$galleries<TRes>
    implements CopyWith$Fragment$SceneEdit$galleries<TRes> {
  _CopyWithStubImpl$Fragment$SceneEdit$galleries(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    List<Fragment$SceneEdit$galleries$files>? files,
    Fragment$SceneEdit$galleries$folder? folder,
    String? $__typename,
  }) => _res;

  files(_fn) => _res;

  CopyWith$Fragment$SceneEdit$galleries$folder<TRes> get folder =>
      CopyWith$Fragment$SceneEdit$galleries$folder.stub(_res);
}

class Fragment$SceneEdit$galleries$files {
  Fragment$SceneEdit$galleries$files({
    required this.basename,
    this.$__typename = 'GalleryFile',
  });

  factory Fragment$SceneEdit$galleries$files.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$basename = json['basename'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneEdit$galleries$files(
      basename: (l$basename as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String basename;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$basename = basename;
    final l$$__typename = $__typename;
    return Object.hashAll([l$basename, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneEdit$galleries$files ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$basename = basename;
    final lOther$basename = other.basename;
    if (l$basename != lOther$basename) {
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

extension UtilityExtension$Fragment$SceneEdit$galleries$files
    on Fragment$SceneEdit$galleries$files {
  CopyWith$Fragment$SceneEdit$galleries$files<
    Fragment$SceneEdit$galleries$files
  >
  get copyWith => CopyWith$Fragment$SceneEdit$galleries$files(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneEdit$galleries$files<TRes> {
  factory CopyWith$Fragment$SceneEdit$galleries$files(
    Fragment$SceneEdit$galleries$files instance,
    TRes Function(Fragment$SceneEdit$galleries$files) then,
  ) = _CopyWithImpl$Fragment$SceneEdit$galleries$files;

  factory CopyWith$Fragment$SceneEdit$galleries$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneEdit$galleries$files;

  TRes call({String? basename, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneEdit$galleries$files<TRes>
    implements CopyWith$Fragment$SceneEdit$galleries$files<TRes> {
  _CopyWithImpl$Fragment$SceneEdit$galleries$files(this._instance, this._then);

  final Fragment$SceneEdit$galleries$files _instance;

  final TRes Function(Fragment$SceneEdit$galleries$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? basename = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneEdit$galleries$files(
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SceneEdit$galleries$files<TRes>
    implements CopyWith$Fragment$SceneEdit$galleries$files<TRes> {
  _CopyWithStubImpl$Fragment$SceneEdit$galleries$files(this._res);

  TRes _res;

  call({String? basename, String? $__typename}) => _res;
}

class Fragment$SceneEdit$galleries$folder {
  Fragment$SceneEdit$galleries$folder({
    required this.path,
    this.$__typename = 'Folder',
  });

  factory Fragment$SceneEdit$galleries$folder.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneEdit$galleries$folder(
      path: (l$path as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$path = path;
    _resultData['path'] = l$path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$path = path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneEdit$galleries$folder ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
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

extension UtilityExtension$Fragment$SceneEdit$galleries$folder
    on Fragment$SceneEdit$galleries$folder {
  CopyWith$Fragment$SceneEdit$galleries$folder<
    Fragment$SceneEdit$galleries$folder
  >
  get copyWith => CopyWith$Fragment$SceneEdit$galleries$folder(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneEdit$galleries$folder<TRes> {
  factory CopyWith$Fragment$SceneEdit$galleries$folder(
    Fragment$SceneEdit$galleries$folder instance,
    TRes Function(Fragment$SceneEdit$galleries$folder) then,
  ) = _CopyWithImpl$Fragment$SceneEdit$galleries$folder;

  factory CopyWith$Fragment$SceneEdit$galleries$folder.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneEdit$galleries$folder;

  TRes call({String? path, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneEdit$galleries$folder<TRes>
    implements CopyWith$Fragment$SceneEdit$galleries$folder<TRes> {
  _CopyWithImpl$Fragment$SceneEdit$galleries$folder(this._instance, this._then);

  final Fragment$SceneEdit$galleries$folder _instance;

  final TRes Function(Fragment$SceneEdit$galleries$folder) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$SceneEdit$galleries$folder(
          path: path == _undefined || path == null
              ? _instance.path
              : (path as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$SceneEdit$galleries$folder<TRes>
    implements CopyWith$Fragment$SceneEdit$galleries$folder<TRes> {
  _CopyWithStubImpl$Fragment$SceneEdit$galleries$folder(this._res);

  TRes _res;

  call({String? path, String? $__typename}) => _res;
}

class Fragment$SceneEdit$files {
  Fragment$SceneEdit$files({
    required this.path,
    this.$__typename = 'VideoFile',
  });

  factory Fragment$SceneEdit$files.fromJson(Map<String, dynamic> json) {
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneEdit$files(
      path: (l$path as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$path = path;
    _resultData['path'] = l$path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$path = path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneEdit$files ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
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

extension UtilityExtension$Fragment$SceneEdit$files
    on Fragment$SceneEdit$files {
  CopyWith$Fragment$SceneEdit$files<Fragment$SceneEdit$files> get copyWith =>
      CopyWith$Fragment$SceneEdit$files(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneEdit$files<TRes> {
  factory CopyWith$Fragment$SceneEdit$files(
    Fragment$SceneEdit$files instance,
    TRes Function(Fragment$SceneEdit$files) then,
  ) = _CopyWithImpl$Fragment$SceneEdit$files;

  factory CopyWith$Fragment$SceneEdit$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneEdit$files;

  TRes call({String? path, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneEdit$files<TRes>
    implements CopyWith$Fragment$SceneEdit$files<TRes> {
  _CopyWithImpl$Fragment$SceneEdit$files(this._instance, this._then);

  final Fragment$SceneEdit$files _instance;

  final TRes Function(Fragment$SceneEdit$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$SceneEdit$files(
          path: path == _undefined || path == null
              ? _instance.path
              : (path as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$SceneEdit$files<TRes>
    implements CopyWith$Fragment$SceneEdit$files<TRes> {
  _CopyWithStubImpl$Fragment$SceneEdit$files(this._res);

  TRes _res;

  call({String? path, String? $__typename}) => _res;
}

class Fragment$PerformerEdit {
  Fragment$PerformerEdit({
    required this.id,
    required this.name,
    this.disambiguation,
    required this.alias_list,
    this.gender,
    this.birthdate,
    this.death_date,
    this.country,
    this.ethnicity,
    this.hair_color,
    this.eye_color,
    this.height_cm,
    this.weight,
    this.measurements,
    this.fake_tits,
    this.penis_length,
    this.circumcised,
    this.career_start,
    this.career_end,
    this.tattoos,
    this.piercings,
    this.urls,
    required this.favorite,
    this.rating100,
    required this.ignore_auto_tag,
    this.details,
    required this.tags,
    required this.stash_ids,
    required this.custom_fields,
    this.$__typename = 'Performer',
  });

  factory Fragment$PerformerEdit.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$disambiguation = json['disambiguation'];
    final l$alias_list = json['alias_list'];
    final l$gender = json['gender'];
    final l$birthdate = json['birthdate'];
    final l$death_date = json['death_date'];
    final l$country = json['country'];
    final l$ethnicity = json['ethnicity'];
    final l$hair_color = json['hair_color'];
    final l$eye_color = json['eye_color'];
    final l$height_cm = json['height_cm'];
    final l$weight = json['weight'];
    final l$measurements = json['measurements'];
    final l$fake_tits = json['fake_tits'];
    final l$penis_length = json['penis_length'];
    final l$circumcised = json['circumcised'];
    final l$career_start = json['career_start'];
    final l$career_end = json['career_end'];
    final l$tattoos = json['tattoos'];
    final l$piercings = json['piercings'];
    final l$urls = json['urls'];
    final l$favorite = json['favorite'];
    final l$rating100 = json['rating100'];
    final l$ignore_auto_tag = json['ignore_auto_tag'];
    final l$details = json['details'];
    final l$tags = json['tags'];
    final l$stash_ids = json['stash_ids'];
    final l$custom_fields = json['custom_fields'];
    final l$$__typename = json['__typename'];
    return Fragment$PerformerEdit(
      id: (l$id as String),
      name: (l$name as String),
      disambiguation: (l$disambiguation as String?),
      alias_list: (l$alias_list as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      gender: l$gender == null
          ? null
          : fromJson$Enum$GenderEnum((l$gender as String)),
      birthdate: (l$birthdate as String?),
      death_date: (l$death_date as String?),
      country: (l$country as String?),
      ethnicity: (l$ethnicity as String?),
      hair_color: (l$hair_color as String?),
      eye_color: (l$eye_color as String?),
      height_cm: (l$height_cm as int?),
      weight: (l$weight as int?),
      measurements: (l$measurements as String?),
      fake_tits: (l$fake_tits as String?),
      penis_length: (l$penis_length as num?)?.toDouble(),
      circumcised: l$circumcised == null
          ? null
          : fromJson$Enum$CircumcisedEnum((l$circumcised as String)),
      career_start: (l$career_start as String?),
      career_end: (l$career_end as String?),
      tattoos: (l$tattoos as String?),
      piercings: (l$piercings as String?),
      urls: (l$urls as List<dynamic>?)?.map((e) => (e as String)).toList(),
      favorite: (l$favorite as bool),
      rating100: (l$rating100 as int?),
      ignore_auto_tag: (l$ignore_auto_tag as bool),
      details: (l$details as String?),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Fragment$PerformerEdit$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      stash_ids: (l$stash_ids as List<dynamic>)
          .map(
            (e) => Fragment$EditStashId.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      custom_fields: mapFromJson(l$custom_fields),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? disambiguation;

  final List<String> alias_list;

  final Enum$GenderEnum? gender;

  final String? birthdate;

  final String? death_date;

  final String? country;

  final String? ethnicity;

  final String? hair_color;

  final String? eye_color;

  final int? height_cm;

  final int? weight;

  final String? measurements;

  final String? fake_tits;

  final double? penis_length;

  final Enum$CircumcisedEnum? circumcised;

  final String? career_start;

  final String? career_end;

  final String? tattoos;

  final String? piercings;

  final List<String>? urls;

  final bool favorite;

  final int? rating100;

  final bool ignore_auto_tag;

  final String? details;

  final List<Fragment$PerformerEdit$tags> tags;

  final List<Fragment$EditStashId> stash_ids;

  final Map<String, dynamic> custom_fields;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$disambiguation = disambiguation;
    _resultData['disambiguation'] = l$disambiguation;
    final l$alias_list = alias_list;
    _resultData['alias_list'] = l$alias_list.map((e) => e).toList();
    final l$gender = gender;
    _resultData['gender'] = l$gender == null
        ? null
        : toJson$Enum$GenderEnum(l$gender);
    final l$birthdate = birthdate;
    _resultData['birthdate'] = l$birthdate;
    final l$death_date = death_date;
    _resultData['death_date'] = l$death_date;
    final l$country = country;
    _resultData['country'] = l$country;
    final l$ethnicity = ethnicity;
    _resultData['ethnicity'] = l$ethnicity;
    final l$hair_color = hair_color;
    _resultData['hair_color'] = l$hair_color;
    final l$eye_color = eye_color;
    _resultData['eye_color'] = l$eye_color;
    final l$height_cm = height_cm;
    _resultData['height_cm'] = l$height_cm;
    final l$weight = weight;
    _resultData['weight'] = l$weight;
    final l$measurements = measurements;
    _resultData['measurements'] = l$measurements;
    final l$fake_tits = fake_tits;
    _resultData['fake_tits'] = l$fake_tits;
    final l$penis_length = penis_length;
    _resultData['penis_length'] = l$penis_length;
    final l$circumcised = circumcised;
    _resultData['circumcised'] = l$circumcised == null
        ? null
        : toJson$Enum$CircumcisedEnum(l$circumcised);
    final l$career_start = career_start;
    _resultData['career_start'] = l$career_start;
    final l$career_end = career_end;
    _resultData['career_end'] = l$career_end;
    final l$tattoos = tattoos;
    _resultData['tattoos'] = l$tattoos;
    final l$piercings = piercings;
    _resultData['piercings'] = l$piercings;
    final l$urls = urls;
    _resultData['urls'] = l$urls?.map((e) => e).toList();
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$ignore_auto_tag = ignore_auto_tag;
    _resultData['ignore_auto_tag'] = l$ignore_auto_tag;
    final l$details = details;
    _resultData['details'] = l$details;
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$stash_ids = stash_ids;
    _resultData['stash_ids'] = l$stash_ids.map((e) => e.toJson()).toList();
    final l$custom_fields = custom_fields;
    _resultData['custom_fields'] = mapToJson(l$custom_fields);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$disambiguation = disambiguation;
    final l$alias_list = alias_list;
    final l$gender = gender;
    final l$birthdate = birthdate;
    final l$death_date = death_date;
    final l$country = country;
    final l$ethnicity = ethnicity;
    final l$hair_color = hair_color;
    final l$eye_color = eye_color;
    final l$height_cm = height_cm;
    final l$weight = weight;
    final l$measurements = measurements;
    final l$fake_tits = fake_tits;
    final l$penis_length = penis_length;
    final l$circumcised = circumcised;
    final l$career_start = career_start;
    final l$career_end = career_end;
    final l$tattoos = tattoos;
    final l$piercings = piercings;
    final l$urls = urls;
    final l$favorite = favorite;
    final l$rating100 = rating100;
    final l$ignore_auto_tag = ignore_auto_tag;
    final l$details = details;
    final l$tags = tags;
    final l$stash_ids = stash_ids;
    final l$custom_fields = custom_fields;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$disambiguation,
      Object.hashAll(l$alias_list.map((v) => v)),
      l$gender,
      l$birthdate,
      l$death_date,
      l$country,
      l$ethnicity,
      l$hair_color,
      l$eye_color,
      l$height_cm,
      l$weight,
      l$measurements,
      l$fake_tits,
      l$penis_length,
      l$circumcised,
      l$career_start,
      l$career_end,
      l$tattoos,
      l$piercings,
      l$urls == null ? null : Object.hashAll(l$urls.map((v) => v)),
      l$favorite,
      l$rating100,
      l$ignore_auto_tag,
      l$details,
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$stash_ids.map((v) => v)),
      l$custom_fields,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$PerformerEdit || runtimeType != other.runtimeType) {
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
    final l$disambiguation = disambiguation;
    final lOther$disambiguation = other.disambiguation;
    if (l$disambiguation != lOther$disambiguation) {
      return false;
    }
    final l$alias_list = alias_list;
    final lOther$alias_list = other.alias_list;
    if (l$alias_list.length != lOther$alias_list.length) {
      return false;
    }
    for (int i = 0; i < l$alias_list.length; i++) {
      final l$alias_list$entry = l$alias_list[i];
      final lOther$alias_list$entry = lOther$alias_list[i];
      if (l$alias_list$entry != lOther$alias_list$entry) {
        return false;
      }
    }
    final l$gender = gender;
    final lOther$gender = other.gender;
    if (l$gender != lOther$gender) {
      return false;
    }
    final l$birthdate = birthdate;
    final lOther$birthdate = other.birthdate;
    if (l$birthdate != lOther$birthdate) {
      return false;
    }
    final l$death_date = death_date;
    final lOther$death_date = other.death_date;
    if (l$death_date != lOther$death_date) {
      return false;
    }
    final l$country = country;
    final lOther$country = other.country;
    if (l$country != lOther$country) {
      return false;
    }
    final l$ethnicity = ethnicity;
    final lOther$ethnicity = other.ethnicity;
    if (l$ethnicity != lOther$ethnicity) {
      return false;
    }
    final l$hair_color = hair_color;
    final lOther$hair_color = other.hair_color;
    if (l$hair_color != lOther$hair_color) {
      return false;
    }
    final l$eye_color = eye_color;
    final lOther$eye_color = other.eye_color;
    if (l$eye_color != lOther$eye_color) {
      return false;
    }
    final l$height_cm = height_cm;
    final lOther$height_cm = other.height_cm;
    if (l$height_cm != lOther$height_cm) {
      return false;
    }
    final l$weight = weight;
    final lOther$weight = other.weight;
    if (l$weight != lOther$weight) {
      return false;
    }
    final l$measurements = measurements;
    final lOther$measurements = other.measurements;
    if (l$measurements != lOther$measurements) {
      return false;
    }
    final l$fake_tits = fake_tits;
    final lOther$fake_tits = other.fake_tits;
    if (l$fake_tits != lOther$fake_tits) {
      return false;
    }
    final l$penis_length = penis_length;
    final lOther$penis_length = other.penis_length;
    if (l$penis_length != lOther$penis_length) {
      return false;
    }
    final l$circumcised = circumcised;
    final lOther$circumcised = other.circumcised;
    if (l$circumcised != lOther$circumcised) {
      return false;
    }
    final l$career_start = career_start;
    final lOther$career_start = other.career_start;
    if (l$career_start != lOther$career_start) {
      return false;
    }
    final l$career_end = career_end;
    final lOther$career_end = other.career_end;
    if (l$career_end != lOther$career_end) {
      return false;
    }
    final l$tattoos = tattoos;
    final lOther$tattoos = other.tattoos;
    if (l$tattoos != lOther$tattoos) {
      return false;
    }
    final l$piercings = piercings;
    final lOther$piercings = other.piercings;
    if (l$piercings != lOther$piercings) {
      return false;
    }
    final l$urls = urls;
    final lOther$urls = other.urls;
    if (l$urls != null && lOther$urls != null) {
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
    } else if (l$urls != lOther$urls) {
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
    final l$ignore_auto_tag = ignore_auto_tag;
    final lOther$ignore_auto_tag = other.ignore_auto_tag;
    if (l$ignore_auto_tag != lOther$ignore_auto_tag) {
      return false;
    }
    final l$details = details;
    final lOther$details = other.details;
    if (l$details != lOther$details) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$PerformerEdit on Fragment$PerformerEdit {
  CopyWith$Fragment$PerformerEdit<Fragment$PerformerEdit> get copyWith =>
      CopyWith$Fragment$PerformerEdit(this, (i) => i);
}

abstract class CopyWith$Fragment$PerformerEdit<TRes> {
  factory CopyWith$Fragment$PerformerEdit(
    Fragment$PerformerEdit instance,
    TRes Function(Fragment$PerformerEdit) then,
  ) = _CopyWithImpl$Fragment$PerformerEdit;

  factory CopyWith$Fragment$PerformerEdit.stub(TRes res) =
      _CopyWithStubImpl$Fragment$PerformerEdit;

  TRes call({
    String? id,
    String? name,
    String? disambiguation,
    List<String>? alias_list,
    Enum$GenderEnum? gender,
    String? birthdate,
    String? death_date,
    String? country,
    String? ethnicity,
    String? hair_color,
    String? eye_color,
    int? height_cm,
    int? weight,
    String? measurements,
    String? fake_tits,
    double? penis_length,
    Enum$CircumcisedEnum? circumcised,
    String? career_start,
    String? career_end,
    String? tattoos,
    String? piercings,
    List<String>? urls,
    bool? favorite,
    int? rating100,
    bool? ignore_auto_tag,
    String? details,
    List<Fragment$PerformerEdit$tags>? tags,
    List<Fragment$EditStashId>? stash_ids,
    Map<String, dynamic>? custom_fields,
    String? $__typename,
  });
  TRes tags(
    Iterable<Fragment$PerformerEdit$tags> Function(
      Iterable<
        CopyWith$Fragment$PerformerEdit$tags<Fragment$PerformerEdit$tags>
      >,
    )
    _fn,
  );
  TRes stash_ids(
    Iterable<Fragment$EditStashId> Function(
      Iterable<CopyWith$Fragment$EditStashId<Fragment$EditStashId>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$PerformerEdit<TRes>
    implements CopyWith$Fragment$PerformerEdit<TRes> {
  _CopyWithImpl$Fragment$PerformerEdit(this._instance, this._then);

  final Fragment$PerformerEdit _instance;

  final TRes Function(Fragment$PerformerEdit) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? disambiguation = _undefined,
    Object? alias_list = _undefined,
    Object? gender = _undefined,
    Object? birthdate = _undefined,
    Object? death_date = _undefined,
    Object? country = _undefined,
    Object? ethnicity = _undefined,
    Object? hair_color = _undefined,
    Object? eye_color = _undefined,
    Object? height_cm = _undefined,
    Object? weight = _undefined,
    Object? measurements = _undefined,
    Object? fake_tits = _undefined,
    Object? penis_length = _undefined,
    Object? circumcised = _undefined,
    Object? career_start = _undefined,
    Object? career_end = _undefined,
    Object? tattoos = _undefined,
    Object? piercings = _undefined,
    Object? urls = _undefined,
    Object? favorite = _undefined,
    Object? rating100 = _undefined,
    Object? ignore_auto_tag = _undefined,
    Object? details = _undefined,
    Object? tags = _undefined,
    Object? stash_ids = _undefined,
    Object? custom_fields = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$PerformerEdit(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      disambiguation: disambiguation == _undefined
          ? _instance.disambiguation
          : (disambiguation as String?),
      alias_list: alias_list == _undefined || alias_list == null
          ? _instance.alias_list
          : (alias_list as List<String>),
      gender: gender == _undefined
          ? _instance.gender
          : (gender as Enum$GenderEnum?),
      birthdate: birthdate == _undefined
          ? _instance.birthdate
          : (birthdate as String?),
      death_date: death_date == _undefined
          ? _instance.death_date
          : (death_date as String?),
      country: country == _undefined ? _instance.country : (country as String?),
      ethnicity: ethnicity == _undefined
          ? _instance.ethnicity
          : (ethnicity as String?),
      hair_color: hair_color == _undefined
          ? _instance.hair_color
          : (hair_color as String?),
      eye_color: eye_color == _undefined
          ? _instance.eye_color
          : (eye_color as String?),
      height_cm: height_cm == _undefined
          ? _instance.height_cm
          : (height_cm as int?),
      weight: weight == _undefined ? _instance.weight : (weight as int?),
      measurements: measurements == _undefined
          ? _instance.measurements
          : (measurements as String?),
      fake_tits: fake_tits == _undefined
          ? _instance.fake_tits
          : (fake_tits as String?),
      penis_length: penis_length == _undefined
          ? _instance.penis_length
          : (penis_length as double?),
      circumcised: circumcised == _undefined
          ? _instance.circumcised
          : (circumcised as Enum$CircumcisedEnum?),
      career_start: career_start == _undefined
          ? _instance.career_start
          : (career_start as String?),
      career_end: career_end == _undefined
          ? _instance.career_end
          : (career_end as String?),
      tattoos: tattoos == _undefined ? _instance.tattoos : (tattoos as String?),
      piercings: piercings == _undefined
          ? _instance.piercings
          : (piercings as String?),
      urls: urls == _undefined ? _instance.urls : (urls as List<String>?),
      favorite: favorite == _undefined || favorite == null
          ? _instance.favorite
          : (favorite as bool),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      ignore_auto_tag: ignore_auto_tag == _undefined || ignore_auto_tag == null
          ? _instance.ignore_auto_tag
          : (ignore_auto_tag as bool),
      details: details == _undefined ? _instance.details : (details as String?),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$PerformerEdit$tags>),
      stash_ids: stash_ids == _undefined || stash_ids == null
          ? _instance.stash_ids
          : (stash_ids as List<Fragment$EditStashId>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes tags(
    Iterable<Fragment$PerformerEdit$tags> Function(
      Iterable<
        CopyWith$Fragment$PerformerEdit$tags<Fragment$PerformerEdit$tags>
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$PerformerEdit$tags(e, (i) => i),
      ),
    ).toList(),
  );

  TRes stash_ids(
    Iterable<Fragment$EditStashId> Function(
      Iterable<CopyWith$Fragment$EditStashId<Fragment$EditStashId>>,
    )
    _fn,
  ) => call(
    stash_ids: _fn(
      _instance.stash_ids.map(
        (e) => CopyWith$Fragment$EditStashId(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$PerformerEdit<TRes>
    implements CopyWith$Fragment$PerformerEdit<TRes> {
  _CopyWithStubImpl$Fragment$PerformerEdit(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? disambiguation,
    List<String>? alias_list,
    Enum$GenderEnum? gender,
    String? birthdate,
    String? death_date,
    String? country,
    String? ethnicity,
    String? hair_color,
    String? eye_color,
    int? height_cm,
    int? weight,
    String? measurements,
    String? fake_tits,
    double? penis_length,
    Enum$CircumcisedEnum? circumcised,
    String? career_start,
    String? career_end,
    String? tattoos,
    String? piercings,
    List<String>? urls,
    bool? favorite,
    int? rating100,
    bool? ignore_auto_tag,
    String? details,
    List<Fragment$PerformerEdit$tags>? tags,
    List<Fragment$EditStashId>? stash_ids,
    Map<String, dynamic>? custom_fields,
    String? $__typename,
  }) => _res;

  tags(_fn) => _res;

  stash_ids(_fn) => _res;
}

const fragmentDefinitionPerformerEdit = FragmentDefinitionNode(
  name: NameNode(value: 'PerformerEdit'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Performer'), isNonNull: false),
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
        name: NameNode(value: 'disambiguation'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'alias_list'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'gender'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'birthdate'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'death_date'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'country'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'ethnicity'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'hair_color'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'eye_color'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'height_cm'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'weight'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'measurements'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'fake_tits'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'penis_length'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'circumcised'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'career_start'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'career_end'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'tattoos'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'piercings'),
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
        name: NameNode(value: 'ignore_auto_tag'),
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
        name: NameNode(value: 'stash_ids'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'EditStashId'),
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
const documentNodeFragmentPerformerEdit = DocumentNode(
  definitions: [fragmentDefinitionPerformerEdit, fragmentDefinitionEditStashId],
);

extension ClientExtension$Fragment$PerformerEdit on graphql.GraphQLClient {
  void writeFragment$PerformerEdit({
    required Fragment$PerformerEdit data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'PerformerEdit',
        document: documentNodeFragmentPerformerEdit,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$PerformerEdit? readFragment$PerformerEdit({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'PerformerEdit',
          document: documentNodeFragmentPerformerEdit,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$PerformerEdit.fromJson(result);
  }
}

class Fragment$PerformerEdit$tags {
  Fragment$PerformerEdit$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$PerformerEdit$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$PerformerEdit$tags(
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
    if (other is! Fragment$PerformerEdit$tags ||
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

extension UtilityExtension$Fragment$PerformerEdit$tags
    on Fragment$PerformerEdit$tags {
  CopyWith$Fragment$PerformerEdit$tags<Fragment$PerformerEdit$tags>
  get copyWith => CopyWith$Fragment$PerformerEdit$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$PerformerEdit$tags<TRes> {
  factory CopyWith$Fragment$PerformerEdit$tags(
    Fragment$PerformerEdit$tags instance,
    TRes Function(Fragment$PerformerEdit$tags) then,
  ) = _CopyWithImpl$Fragment$PerformerEdit$tags;

  factory CopyWith$Fragment$PerformerEdit$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$PerformerEdit$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$PerformerEdit$tags<TRes>
    implements CopyWith$Fragment$PerformerEdit$tags<TRes> {
  _CopyWithImpl$Fragment$PerformerEdit$tags(this._instance, this._then);

  final Fragment$PerformerEdit$tags _instance;

  final TRes Function(Fragment$PerformerEdit$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$PerformerEdit$tags(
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

class _CopyWithStubImpl$Fragment$PerformerEdit$tags<TRes>
    implements CopyWith$Fragment$PerformerEdit$tags<TRes> {
  _CopyWithStubImpl$Fragment$PerformerEdit$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$StudioEdit {
  Fragment$StudioEdit({
    required this.id,
    required this.name,
    required this.aliases,
    required this.urls,
    this.rating100,
    required this.favorite,
    required this.organized,
    required this.ignore_auto_tag,
    this.details,
    this.parent_studio,
    required this.tags,
    required this.stash_ids,
    required this.custom_fields,
    this.$__typename = 'Studio',
  });

  factory Fragment$StudioEdit.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$aliases = json['aliases'];
    final l$urls = json['urls'];
    final l$rating100 = json['rating100'];
    final l$favorite = json['favorite'];
    final l$organized = json['organized'];
    final l$ignore_auto_tag = json['ignore_auto_tag'];
    final l$details = json['details'];
    final l$parent_studio = json['parent_studio'];
    final l$tags = json['tags'];
    final l$stash_ids = json['stash_ids'];
    final l$custom_fields = json['custom_fields'];
    final l$$__typename = json['__typename'];
    return Fragment$StudioEdit(
      id: (l$id as String),
      name: (l$name as String),
      aliases: (l$aliases as List<dynamic>).map((e) => (e as String)).toList(),
      urls: (l$urls as List<dynamic>).map((e) => (e as String)).toList(),
      rating100: (l$rating100 as int?),
      favorite: (l$favorite as bool),
      organized: (l$organized as bool),
      ignore_auto_tag: (l$ignore_auto_tag as bool),
      details: (l$details as String?),
      parent_studio: l$parent_studio == null
          ? null
          : Fragment$StudioEdit$parent_studio.fromJson(
              (l$parent_studio as Map<String, dynamic>),
            ),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) =>
                Fragment$StudioEdit$tags.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      stash_ids: (l$stash_ids as List<dynamic>)
          .map(
            (e) => Fragment$EditStashId.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      custom_fields: mapFromJson(l$custom_fields),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final List<String> aliases;

  final List<String> urls;

  final int? rating100;

  final bool favorite;

  final bool organized;

  final bool ignore_auto_tag;

  final String? details;

  final Fragment$StudioEdit$parent_studio? parent_studio;

  final List<Fragment$StudioEdit$tags> tags;

  final List<Fragment$EditStashId> stash_ids;

  final Map<String, dynamic> custom_fields;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$aliases = aliases;
    _resultData['aliases'] = l$aliases.map((e) => e).toList();
    final l$urls = urls;
    _resultData['urls'] = l$urls.map((e) => e).toList();
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    final l$organized = organized;
    _resultData['organized'] = l$organized;
    final l$ignore_auto_tag = ignore_auto_tag;
    _resultData['ignore_auto_tag'] = l$ignore_auto_tag;
    final l$details = details;
    _resultData['details'] = l$details;
    final l$parent_studio = parent_studio;
    _resultData['parent_studio'] = l$parent_studio?.toJson();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$stash_ids = stash_ids;
    _resultData['stash_ids'] = l$stash_ids.map((e) => e.toJson()).toList();
    final l$custom_fields = custom_fields;
    _resultData['custom_fields'] = mapToJson(l$custom_fields);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$aliases = aliases;
    final l$urls = urls;
    final l$rating100 = rating100;
    final l$favorite = favorite;
    final l$organized = organized;
    final l$ignore_auto_tag = ignore_auto_tag;
    final l$details = details;
    final l$parent_studio = parent_studio;
    final l$tags = tags;
    final l$stash_ids = stash_ids;
    final l$custom_fields = custom_fields;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      Object.hashAll(l$aliases.map((v) => v)),
      Object.hashAll(l$urls.map((v) => v)),
      l$rating100,
      l$favorite,
      l$organized,
      l$ignore_auto_tag,
      l$details,
      l$parent_studio,
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$stash_ids.map((v) => v)),
      l$custom_fields,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$StudioEdit || runtimeType != other.runtimeType) {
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
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    final l$organized = organized;
    final lOther$organized = other.organized;
    if (l$organized != lOther$organized) {
      return false;
    }
    final l$ignore_auto_tag = ignore_auto_tag;
    final lOther$ignore_auto_tag = other.ignore_auto_tag;
    if (l$ignore_auto_tag != lOther$ignore_auto_tag) {
      return false;
    }
    final l$details = details;
    final lOther$details = other.details;
    if (l$details != lOther$details) {
      return false;
    }
    final l$parent_studio = parent_studio;
    final lOther$parent_studio = other.parent_studio;
    if (l$parent_studio != lOther$parent_studio) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$StudioEdit on Fragment$StudioEdit {
  CopyWith$Fragment$StudioEdit<Fragment$StudioEdit> get copyWith =>
      CopyWith$Fragment$StudioEdit(this, (i) => i);
}

abstract class CopyWith$Fragment$StudioEdit<TRes> {
  factory CopyWith$Fragment$StudioEdit(
    Fragment$StudioEdit instance,
    TRes Function(Fragment$StudioEdit) then,
  ) = _CopyWithImpl$Fragment$StudioEdit;

  factory CopyWith$Fragment$StudioEdit.stub(TRes res) =
      _CopyWithStubImpl$Fragment$StudioEdit;

  TRes call({
    String? id,
    String? name,
    List<String>? aliases,
    List<String>? urls,
    int? rating100,
    bool? favorite,
    bool? organized,
    bool? ignore_auto_tag,
    String? details,
    Fragment$StudioEdit$parent_studio? parent_studio,
    List<Fragment$StudioEdit$tags>? tags,
    List<Fragment$EditStashId>? stash_ids,
    Map<String, dynamic>? custom_fields,
    String? $__typename,
  });
  CopyWith$Fragment$StudioEdit$parent_studio<TRes> get parent_studio;
  TRes tags(
    Iterable<Fragment$StudioEdit$tags> Function(
      Iterable<CopyWith$Fragment$StudioEdit$tags<Fragment$StudioEdit$tags>>,
    )
    _fn,
  );
  TRes stash_ids(
    Iterable<Fragment$EditStashId> Function(
      Iterable<CopyWith$Fragment$EditStashId<Fragment$EditStashId>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$StudioEdit<TRes>
    implements CopyWith$Fragment$StudioEdit<TRes> {
  _CopyWithImpl$Fragment$StudioEdit(this._instance, this._then);

  final Fragment$StudioEdit _instance;

  final TRes Function(Fragment$StudioEdit) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? aliases = _undefined,
    Object? urls = _undefined,
    Object? rating100 = _undefined,
    Object? favorite = _undefined,
    Object? organized = _undefined,
    Object? ignore_auto_tag = _undefined,
    Object? details = _undefined,
    Object? parent_studio = _undefined,
    Object? tags = _undefined,
    Object? stash_ids = _undefined,
    Object? custom_fields = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$StudioEdit(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      aliases: aliases == _undefined || aliases == null
          ? _instance.aliases
          : (aliases as List<String>),
      urls: urls == _undefined || urls == null
          ? _instance.urls
          : (urls as List<String>),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      favorite: favorite == _undefined || favorite == null
          ? _instance.favorite
          : (favorite as bool),
      organized: organized == _undefined || organized == null
          ? _instance.organized
          : (organized as bool),
      ignore_auto_tag: ignore_auto_tag == _undefined || ignore_auto_tag == null
          ? _instance.ignore_auto_tag
          : (ignore_auto_tag as bool),
      details: details == _undefined ? _instance.details : (details as String?),
      parent_studio: parent_studio == _undefined
          ? _instance.parent_studio
          : (parent_studio as Fragment$StudioEdit$parent_studio?),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$StudioEdit$tags>),
      stash_ids: stash_ids == _undefined || stash_ids == null
          ? _instance.stash_ids
          : (stash_ids as List<Fragment$EditStashId>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$StudioEdit$parent_studio<TRes> get parent_studio {
    final local$parent_studio = _instance.parent_studio;
    return local$parent_studio == null
        ? CopyWith$Fragment$StudioEdit$parent_studio.stub(_then(_instance))
        : CopyWith$Fragment$StudioEdit$parent_studio(
            local$parent_studio,
            (e) => call(parent_studio: e),
          );
  }

  TRes tags(
    Iterable<Fragment$StudioEdit$tags> Function(
      Iterable<CopyWith$Fragment$StudioEdit$tags<Fragment$StudioEdit$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map((e) => CopyWith$Fragment$StudioEdit$tags(e, (i) => i)),
    ).toList(),
  );

  TRes stash_ids(
    Iterable<Fragment$EditStashId> Function(
      Iterable<CopyWith$Fragment$EditStashId<Fragment$EditStashId>>,
    )
    _fn,
  ) => call(
    stash_ids: _fn(
      _instance.stash_ids.map(
        (e) => CopyWith$Fragment$EditStashId(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$StudioEdit<TRes>
    implements CopyWith$Fragment$StudioEdit<TRes> {
  _CopyWithStubImpl$Fragment$StudioEdit(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    List<String>? aliases,
    List<String>? urls,
    int? rating100,
    bool? favorite,
    bool? organized,
    bool? ignore_auto_tag,
    String? details,
    Fragment$StudioEdit$parent_studio? parent_studio,
    List<Fragment$StudioEdit$tags>? tags,
    List<Fragment$EditStashId>? stash_ids,
    Map<String, dynamic>? custom_fields,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$StudioEdit$parent_studio<TRes> get parent_studio =>
      CopyWith$Fragment$StudioEdit$parent_studio.stub(_res);

  tags(_fn) => _res;

  stash_ids(_fn) => _res;
}

const fragmentDefinitionStudioEdit = FragmentDefinitionNode(
  name: NameNode(value: 'StudioEdit'),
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
        name: NameNode(value: 'aliases'),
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
        name: NameNode(value: 'rating100'),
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
        name: NameNode(value: 'organized'),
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
        name: NameNode(value: 'details'),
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
        name: NameNode(value: 'stash_ids'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'EditStashId'),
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
const documentNodeFragmentStudioEdit = DocumentNode(
  definitions: [fragmentDefinitionStudioEdit, fragmentDefinitionEditStashId],
);

extension ClientExtension$Fragment$StudioEdit on graphql.GraphQLClient {
  void writeFragment$StudioEdit({
    required Fragment$StudioEdit data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'StudioEdit',
        document: documentNodeFragmentStudioEdit,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$StudioEdit? readFragment$StudioEdit({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'StudioEdit',
          document: documentNodeFragmentStudioEdit,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$StudioEdit.fromJson(result);
  }
}

class Fragment$StudioEdit$parent_studio {
  Fragment$StudioEdit$parent_studio({
    required this.id,
    required this.name,
    this.$__typename = 'Studio',
  });

  factory Fragment$StudioEdit$parent_studio.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$StudioEdit$parent_studio(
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
    if (other is! Fragment$StudioEdit$parent_studio ||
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

extension UtilityExtension$Fragment$StudioEdit$parent_studio
    on Fragment$StudioEdit$parent_studio {
  CopyWith$Fragment$StudioEdit$parent_studio<Fragment$StudioEdit$parent_studio>
  get copyWith => CopyWith$Fragment$StudioEdit$parent_studio(this, (i) => i);
}

abstract class CopyWith$Fragment$StudioEdit$parent_studio<TRes> {
  factory CopyWith$Fragment$StudioEdit$parent_studio(
    Fragment$StudioEdit$parent_studio instance,
    TRes Function(Fragment$StudioEdit$parent_studio) then,
  ) = _CopyWithImpl$Fragment$StudioEdit$parent_studio;

  factory CopyWith$Fragment$StudioEdit$parent_studio.stub(TRes res) =
      _CopyWithStubImpl$Fragment$StudioEdit$parent_studio;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$StudioEdit$parent_studio<TRes>
    implements CopyWith$Fragment$StudioEdit$parent_studio<TRes> {
  _CopyWithImpl$Fragment$StudioEdit$parent_studio(this._instance, this._then);

  final Fragment$StudioEdit$parent_studio _instance;

  final TRes Function(Fragment$StudioEdit$parent_studio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$StudioEdit$parent_studio(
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

class _CopyWithStubImpl$Fragment$StudioEdit$parent_studio<TRes>
    implements CopyWith$Fragment$StudioEdit$parent_studio<TRes> {
  _CopyWithStubImpl$Fragment$StudioEdit$parent_studio(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$StudioEdit$tags {
  Fragment$StudioEdit$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$StudioEdit$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$StudioEdit$tags(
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
    if (other is! Fragment$StudioEdit$tags ||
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

extension UtilityExtension$Fragment$StudioEdit$tags
    on Fragment$StudioEdit$tags {
  CopyWith$Fragment$StudioEdit$tags<Fragment$StudioEdit$tags> get copyWith =>
      CopyWith$Fragment$StudioEdit$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$StudioEdit$tags<TRes> {
  factory CopyWith$Fragment$StudioEdit$tags(
    Fragment$StudioEdit$tags instance,
    TRes Function(Fragment$StudioEdit$tags) then,
  ) = _CopyWithImpl$Fragment$StudioEdit$tags;

  factory CopyWith$Fragment$StudioEdit$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$StudioEdit$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$StudioEdit$tags<TRes>
    implements CopyWith$Fragment$StudioEdit$tags<TRes> {
  _CopyWithImpl$Fragment$StudioEdit$tags(this._instance, this._then);

  final Fragment$StudioEdit$tags _instance;

  final TRes Function(Fragment$StudioEdit$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$StudioEdit$tags(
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

class _CopyWithStubImpl$Fragment$StudioEdit$tags<TRes>
    implements CopyWith$Fragment$StudioEdit$tags<TRes> {
  _CopyWithStubImpl$Fragment$StudioEdit$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$TagEdit {
  Fragment$TagEdit({
    required this.id,
    required this.name,
    this.sort_name,
    required this.aliases,
    this.description,
    required this.favorite,
    required this.ignore_auto_tag,
    required this.parents,
    required this.children,
    required this.stash_ids,
    required this.custom_fields,
    this.$__typename = 'Tag',
  });

  factory Fragment$TagEdit.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$sort_name = json['sort_name'];
    final l$aliases = json['aliases'];
    final l$description = json['description'];
    final l$favorite = json['favorite'];
    final l$ignore_auto_tag = json['ignore_auto_tag'];
    final l$parents = json['parents'];
    final l$children = json['children'];
    final l$stash_ids = json['stash_ids'];
    final l$custom_fields = json['custom_fields'];
    final l$$__typename = json['__typename'];
    return Fragment$TagEdit(
      id: (l$id as String),
      name: (l$name as String),
      sort_name: (l$sort_name as String?),
      aliases: (l$aliases as List<dynamic>).map((e) => (e as String)).toList(),
      description: (l$description as String?),
      favorite: (l$favorite as bool),
      ignore_auto_tag: (l$ignore_auto_tag as bool),
      parents: (l$parents as List<dynamic>)
          .map(
            (e) =>
                Fragment$TagEdit$parents.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      children: (l$children as List<dynamic>)
          .map(
            (e) =>
                Fragment$TagEdit$children.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      stash_ids: (l$stash_ids as List<dynamic>)
          .map(
            (e) => Fragment$EditStashId.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      custom_fields: mapFromJson(l$custom_fields),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? sort_name;

  final List<String> aliases;

  final String? description;

  final bool favorite;

  final bool ignore_auto_tag;

  final List<Fragment$TagEdit$parents> parents;

  final List<Fragment$TagEdit$children> children;

  final List<Fragment$EditStashId> stash_ids;

  final Map<String, dynamic> custom_fields;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$sort_name = sort_name;
    _resultData['sort_name'] = l$sort_name;
    final l$aliases = aliases;
    _resultData['aliases'] = l$aliases.map((e) => e).toList();
    final l$description = description;
    _resultData['description'] = l$description;
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    final l$ignore_auto_tag = ignore_auto_tag;
    _resultData['ignore_auto_tag'] = l$ignore_auto_tag;
    final l$parents = parents;
    _resultData['parents'] = l$parents.map((e) => e.toJson()).toList();
    final l$children = children;
    _resultData['children'] = l$children.map((e) => e.toJson()).toList();
    final l$stash_ids = stash_ids;
    _resultData['stash_ids'] = l$stash_ids.map((e) => e.toJson()).toList();
    final l$custom_fields = custom_fields;
    _resultData['custom_fields'] = mapToJson(l$custom_fields);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$sort_name = sort_name;
    final l$aliases = aliases;
    final l$description = description;
    final l$favorite = favorite;
    final l$ignore_auto_tag = ignore_auto_tag;
    final l$parents = parents;
    final l$children = children;
    final l$stash_ids = stash_ids;
    final l$custom_fields = custom_fields;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$sort_name,
      Object.hashAll(l$aliases.map((v) => v)),
      l$description,
      l$favorite,
      l$ignore_auto_tag,
      Object.hashAll(l$parents.map((v) => v)),
      Object.hashAll(l$children.map((v) => v)),
      Object.hashAll(l$stash_ids.map((v) => v)),
      l$custom_fields,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$TagEdit || runtimeType != other.runtimeType) {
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
    final l$ignore_auto_tag = ignore_auto_tag;
    final lOther$ignore_auto_tag = other.ignore_auto_tag;
    if (l$ignore_auto_tag != lOther$ignore_auto_tag) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$TagEdit on Fragment$TagEdit {
  CopyWith$Fragment$TagEdit<Fragment$TagEdit> get copyWith =>
      CopyWith$Fragment$TagEdit(this, (i) => i);
}

abstract class CopyWith$Fragment$TagEdit<TRes> {
  factory CopyWith$Fragment$TagEdit(
    Fragment$TagEdit instance,
    TRes Function(Fragment$TagEdit) then,
  ) = _CopyWithImpl$Fragment$TagEdit;

  factory CopyWith$Fragment$TagEdit.stub(TRes res) =
      _CopyWithStubImpl$Fragment$TagEdit;

  TRes call({
    String? id,
    String? name,
    String? sort_name,
    List<String>? aliases,
    String? description,
    bool? favorite,
    bool? ignore_auto_tag,
    List<Fragment$TagEdit$parents>? parents,
    List<Fragment$TagEdit$children>? children,
    List<Fragment$EditStashId>? stash_ids,
    Map<String, dynamic>? custom_fields,
    String? $__typename,
  });
  TRes parents(
    Iterable<Fragment$TagEdit$parents> Function(
      Iterable<CopyWith$Fragment$TagEdit$parents<Fragment$TagEdit$parents>>,
    )
    _fn,
  );
  TRes children(
    Iterable<Fragment$TagEdit$children> Function(
      Iterable<CopyWith$Fragment$TagEdit$children<Fragment$TagEdit$children>>,
    )
    _fn,
  );
  TRes stash_ids(
    Iterable<Fragment$EditStashId> Function(
      Iterable<CopyWith$Fragment$EditStashId<Fragment$EditStashId>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$TagEdit<TRes>
    implements CopyWith$Fragment$TagEdit<TRes> {
  _CopyWithImpl$Fragment$TagEdit(this._instance, this._then);

  final Fragment$TagEdit _instance;

  final TRes Function(Fragment$TagEdit) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? sort_name = _undefined,
    Object? aliases = _undefined,
    Object? description = _undefined,
    Object? favorite = _undefined,
    Object? ignore_auto_tag = _undefined,
    Object? parents = _undefined,
    Object? children = _undefined,
    Object? stash_ids = _undefined,
    Object? custom_fields = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$TagEdit(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      sort_name: sort_name == _undefined
          ? _instance.sort_name
          : (sort_name as String?),
      aliases: aliases == _undefined || aliases == null
          ? _instance.aliases
          : (aliases as List<String>),
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      favorite: favorite == _undefined || favorite == null
          ? _instance.favorite
          : (favorite as bool),
      ignore_auto_tag: ignore_auto_tag == _undefined || ignore_auto_tag == null
          ? _instance.ignore_auto_tag
          : (ignore_auto_tag as bool),
      parents: parents == _undefined || parents == null
          ? _instance.parents
          : (parents as List<Fragment$TagEdit$parents>),
      children: children == _undefined || children == null
          ? _instance.children
          : (children as List<Fragment$TagEdit$children>),
      stash_ids: stash_ids == _undefined || stash_ids == null
          ? _instance.stash_ids
          : (stash_ids as List<Fragment$EditStashId>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes parents(
    Iterable<Fragment$TagEdit$parents> Function(
      Iterable<CopyWith$Fragment$TagEdit$parents<Fragment$TagEdit$parents>>,
    )
    _fn,
  ) => call(
    parents: _fn(
      _instance.parents.map(
        (e) => CopyWith$Fragment$TagEdit$parents(e, (i) => i),
      ),
    ).toList(),
  );

  TRes children(
    Iterable<Fragment$TagEdit$children> Function(
      Iterable<CopyWith$Fragment$TagEdit$children<Fragment$TagEdit$children>>,
    )
    _fn,
  ) => call(
    children: _fn(
      _instance.children.map(
        (e) => CopyWith$Fragment$TagEdit$children(e, (i) => i),
      ),
    ).toList(),
  );

  TRes stash_ids(
    Iterable<Fragment$EditStashId> Function(
      Iterable<CopyWith$Fragment$EditStashId<Fragment$EditStashId>>,
    )
    _fn,
  ) => call(
    stash_ids: _fn(
      _instance.stash_ids.map(
        (e) => CopyWith$Fragment$EditStashId(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$TagEdit<TRes>
    implements CopyWith$Fragment$TagEdit<TRes> {
  _CopyWithStubImpl$Fragment$TagEdit(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? sort_name,
    List<String>? aliases,
    String? description,
    bool? favorite,
    bool? ignore_auto_tag,
    List<Fragment$TagEdit$parents>? parents,
    List<Fragment$TagEdit$children>? children,
    List<Fragment$EditStashId>? stash_ids,
    Map<String, dynamic>? custom_fields,
    String? $__typename,
  }) => _res;

  parents(_fn) => _res;

  children(_fn) => _res;

  stash_ids(_fn) => _res;
}

const fragmentDefinitionTagEdit = FragmentDefinitionNode(
  name: NameNode(value: 'TagEdit'),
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
        name: NameNode(value: 'aliases'),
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
        name: NameNode(value: 'ignore_auto_tag'),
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
        name: NameNode(value: 'children'),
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
        name: NameNode(value: 'stash_ids'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'EditStashId'),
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
const documentNodeFragmentTagEdit = DocumentNode(
  definitions: [fragmentDefinitionTagEdit, fragmentDefinitionEditStashId],
);

extension ClientExtension$Fragment$TagEdit on graphql.GraphQLClient {
  void writeFragment$TagEdit({
    required Fragment$TagEdit data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'TagEdit',
        document: documentNodeFragmentTagEdit,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$TagEdit? readFragment$TagEdit({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'TagEdit',
          document: documentNodeFragmentTagEdit,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$TagEdit.fromJson(result);
  }
}

class Fragment$TagEdit$parents {
  Fragment$TagEdit$parents({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$TagEdit$parents.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$TagEdit$parents(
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
    if (other is! Fragment$TagEdit$parents ||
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

extension UtilityExtension$Fragment$TagEdit$parents
    on Fragment$TagEdit$parents {
  CopyWith$Fragment$TagEdit$parents<Fragment$TagEdit$parents> get copyWith =>
      CopyWith$Fragment$TagEdit$parents(this, (i) => i);
}

abstract class CopyWith$Fragment$TagEdit$parents<TRes> {
  factory CopyWith$Fragment$TagEdit$parents(
    Fragment$TagEdit$parents instance,
    TRes Function(Fragment$TagEdit$parents) then,
  ) = _CopyWithImpl$Fragment$TagEdit$parents;

  factory CopyWith$Fragment$TagEdit$parents.stub(TRes res) =
      _CopyWithStubImpl$Fragment$TagEdit$parents;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$TagEdit$parents<TRes>
    implements CopyWith$Fragment$TagEdit$parents<TRes> {
  _CopyWithImpl$Fragment$TagEdit$parents(this._instance, this._then);

  final Fragment$TagEdit$parents _instance;

  final TRes Function(Fragment$TagEdit$parents) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$TagEdit$parents(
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

class _CopyWithStubImpl$Fragment$TagEdit$parents<TRes>
    implements CopyWith$Fragment$TagEdit$parents<TRes> {
  _CopyWithStubImpl$Fragment$TagEdit$parents(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$TagEdit$children {
  Fragment$TagEdit$children({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$TagEdit$children.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$TagEdit$children(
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
    if (other is! Fragment$TagEdit$children ||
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

extension UtilityExtension$Fragment$TagEdit$children
    on Fragment$TagEdit$children {
  CopyWith$Fragment$TagEdit$children<Fragment$TagEdit$children> get copyWith =>
      CopyWith$Fragment$TagEdit$children(this, (i) => i);
}

abstract class CopyWith$Fragment$TagEdit$children<TRes> {
  factory CopyWith$Fragment$TagEdit$children(
    Fragment$TagEdit$children instance,
    TRes Function(Fragment$TagEdit$children) then,
  ) = _CopyWithImpl$Fragment$TagEdit$children;

  factory CopyWith$Fragment$TagEdit$children.stub(TRes res) =
      _CopyWithStubImpl$Fragment$TagEdit$children;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$TagEdit$children<TRes>
    implements CopyWith$Fragment$TagEdit$children<TRes> {
  _CopyWithImpl$Fragment$TagEdit$children(this._instance, this._then);

  final Fragment$TagEdit$children _instance;

  final TRes Function(Fragment$TagEdit$children) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$TagEdit$children(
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

class _CopyWithStubImpl$Fragment$TagEdit$children<TRes>
    implements CopyWith$Fragment$TagEdit$children<TRes> {
  _CopyWithStubImpl$Fragment$TagEdit$children(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$GroupEdit {
  Fragment$GroupEdit({
    required this.id,
    required this.name,
    this.aliases,
    this.duration,
    this.date,
    this.rating100,
    this.director,
    this.synopsis,
    required this.urls,
    this.studio,
    required this.tags,
    required this.containing_groups,
    required this.sub_groups,
    required this.custom_fields,
    this.$__typename = 'Group',
  });

  factory Fragment$GroupEdit.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$aliases = json['aliases'];
    final l$duration = json['duration'];
    final l$date = json['date'];
    final l$rating100 = json['rating100'];
    final l$director = json['director'];
    final l$synopsis = json['synopsis'];
    final l$urls = json['urls'];
    final l$studio = json['studio'];
    final l$tags = json['tags'];
    final l$containing_groups = json['containing_groups'];
    final l$sub_groups = json['sub_groups'];
    final l$custom_fields = json['custom_fields'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupEdit(
      id: (l$id as String),
      name: (l$name as String),
      aliases: (l$aliases as String?),
      duration: (l$duration as int?),
      date: (l$date as String?),
      rating100: (l$rating100 as int?),
      director: (l$director as String?),
      synopsis: (l$synopsis as String?),
      urls: (l$urls as List<dynamic>).map((e) => (e as String)).toList(),
      studio: l$studio == null
          ? null
          : Fragment$GroupEdit$studio.fromJson(
              (l$studio as Map<String, dynamic>),
            ),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) =>
                Fragment$GroupEdit$tags.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      containing_groups: (l$containing_groups as List<dynamic>)
          .map(
            (e) => Fragment$GroupEdit$containing_groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      sub_groups: (l$sub_groups as List<dynamic>)
          .map(
            (e) => Fragment$GroupEdit$sub_groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      custom_fields: mapFromJson(l$custom_fields),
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

  final String? synopsis;

  final List<String> urls;

  final Fragment$GroupEdit$studio? studio;

  final List<Fragment$GroupEdit$tags> tags;

  final List<Fragment$GroupEdit$containing_groups> containing_groups;

  final List<Fragment$GroupEdit$sub_groups> sub_groups;

  final Map<String, dynamic> custom_fields;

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
    final l$synopsis = synopsis;
    _resultData['synopsis'] = l$synopsis;
    final l$urls = urls;
    _resultData['urls'] = l$urls.map((e) => e).toList();
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$containing_groups = containing_groups;
    _resultData['containing_groups'] = l$containing_groups
        .map((e) => e.toJson())
        .toList();
    final l$sub_groups = sub_groups;
    _resultData['sub_groups'] = l$sub_groups.map((e) => e.toJson()).toList();
    final l$custom_fields = custom_fields;
    _resultData['custom_fields'] = mapToJson(l$custom_fields);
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
    final l$synopsis = synopsis;
    final l$urls = urls;
    final l$studio = studio;
    final l$tags = tags;
    final l$containing_groups = containing_groups;
    final l$sub_groups = sub_groups;
    final l$custom_fields = custom_fields;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$aliases,
      l$duration,
      l$date,
      l$rating100,
      l$director,
      l$synopsis,
      Object.hashAll(l$urls.map((v) => v)),
      l$studio,
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$containing_groups.map((v) => v)),
      Object.hashAll(l$sub_groups.map((v) => v)),
      l$custom_fields,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GroupEdit || runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GroupEdit on Fragment$GroupEdit {
  CopyWith$Fragment$GroupEdit<Fragment$GroupEdit> get copyWith =>
      CopyWith$Fragment$GroupEdit(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupEdit<TRes> {
  factory CopyWith$Fragment$GroupEdit(
    Fragment$GroupEdit instance,
    TRes Function(Fragment$GroupEdit) then,
  ) = _CopyWithImpl$Fragment$GroupEdit;

  factory CopyWith$Fragment$GroupEdit.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupEdit;

  TRes call({
    String? id,
    String? name,
    String? aliases,
    int? duration,
    String? date,
    int? rating100,
    String? director,
    String? synopsis,
    List<String>? urls,
    Fragment$GroupEdit$studio? studio,
    List<Fragment$GroupEdit$tags>? tags,
    List<Fragment$GroupEdit$containing_groups>? containing_groups,
    List<Fragment$GroupEdit$sub_groups>? sub_groups,
    Map<String, dynamic>? custom_fields,
    String? $__typename,
  });
  CopyWith$Fragment$GroupEdit$studio<TRes> get studio;
  TRes tags(
    Iterable<Fragment$GroupEdit$tags> Function(
      Iterable<CopyWith$Fragment$GroupEdit$tags<Fragment$GroupEdit$tags>>,
    )
    _fn,
  );
  TRes containing_groups(
    Iterable<Fragment$GroupEdit$containing_groups> Function(
      Iterable<
        CopyWith$Fragment$GroupEdit$containing_groups<
          Fragment$GroupEdit$containing_groups
        >
      >,
    )
    _fn,
  );
  TRes sub_groups(
    Iterable<Fragment$GroupEdit$sub_groups> Function(
      Iterable<
        CopyWith$Fragment$GroupEdit$sub_groups<Fragment$GroupEdit$sub_groups>
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$GroupEdit<TRes>
    implements CopyWith$Fragment$GroupEdit<TRes> {
  _CopyWithImpl$Fragment$GroupEdit(this._instance, this._then);

  final Fragment$GroupEdit _instance;

  final TRes Function(Fragment$GroupEdit) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? aliases = _undefined,
    Object? duration = _undefined,
    Object? date = _undefined,
    Object? rating100 = _undefined,
    Object? director = _undefined,
    Object? synopsis = _undefined,
    Object? urls = _undefined,
    Object? studio = _undefined,
    Object? tags = _undefined,
    Object? containing_groups = _undefined,
    Object? sub_groups = _undefined,
    Object? custom_fields = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupEdit(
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
      synopsis: synopsis == _undefined
          ? _instance.synopsis
          : (synopsis as String?),
      urls: urls == _undefined || urls == null
          ? _instance.urls
          : (urls as List<String>),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$GroupEdit$studio?),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$GroupEdit$tags>),
      containing_groups:
          containing_groups == _undefined || containing_groups == null
          ? _instance.containing_groups
          : (containing_groups as List<Fragment$GroupEdit$containing_groups>),
      sub_groups: sub_groups == _undefined || sub_groups == null
          ? _instance.sub_groups
          : (sub_groups as List<Fragment$GroupEdit$sub_groups>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GroupEdit$studio<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Fragment$GroupEdit$studio.stub(_then(_instance))
        : CopyWith$Fragment$GroupEdit$studio(
            local$studio,
            (e) => call(studio: e),
          );
  }

  TRes tags(
    Iterable<Fragment$GroupEdit$tags> Function(
      Iterable<CopyWith$Fragment$GroupEdit$tags<Fragment$GroupEdit$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map((e) => CopyWith$Fragment$GroupEdit$tags(e, (i) => i)),
    ).toList(),
  );

  TRes containing_groups(
    Iterable<Fragment$GroupEdit$containing_groups> Function(
      Iterable<
        CopyWith$Fragment$GroupEdit$containing_groups<
          Fragment$GroupEdit$containing_groups
        >
      >,
    )
    _fn,
  ) => call(
    containing_groups: _fn(
      _instance.containing_groups.map(
        (e) => CopyWith$Fragment$GroupEdit$containing_groups(e, (i) => i),
      ),
    ).toList(),
  );

  TRes sub_groups(
    Iterable<Fragment$GroupEdit$sub_groups> Function(
      Iterable<
        CopyWith$Fragment$GroupEdit$sub_groups<Fragment$GroupEdit$sub_groups>
      >,
    )
    _fn,
  ) => call(
    sub_groups: _fn(
      _instance.sub_groups.map(
        (e) => CopyWith$Fragment$GroupEdit$sub_groups(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$GroupEdit<TRes>
    implements CopyWith$Fragment$GroupEdit<TRes> {
  _CopyWithStubImpl$Fragment$GroupEdit(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? aliases,
    int? duration,
    String? date,
    int? rating100,
    String? director,
    String? synopsis,
    List<String>? urls,
    Fragment$GroupEdit$studio? studio,
    List<Fragment$GroupEdit$tags>? tags,
    List<Fragment$GroupEdit$containing_groups>? containing_groups,
    List<Fragment$GroupEdit$sub_groups>? sub_groups,
    Map<String, dynamic>? custom_fields,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$GroupEdit$studio<TRes> get studio =>
      CopyWith$Fragment$GroupEdit$studio.stub(_res);

  tags(_fn) => _res;

  containing_groups(_fn) => _res;

  sub_groups(_fn) => _res;
}

const fragmentDefinitionGroupEdit = FragmentDefinitionNode(
  name: NameNode(value: 'GroupEdit'),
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
        name: NameNode(value: 'studio'),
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
const documentNodeFragmentGroupEdit = DocumentNode(
  definitions: [fragmentDefinitionGroupEdit],
);

extension ClientExtension$Fragment$GroupEdit on graphql.GraphQLClient {
  void writeFragment$GroupEdit({
    required Fragment$GroupEdit data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'GroupEdit',
        document: documentNodeFragmentGroupEdit,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$GroupEdit? readFragment$GroupEdit({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'GroupEdit',
          document: documentNodeFragmentGroupEdit,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$GroupEdit.fromJson(result);
  }
}

class Fragment$GroupEdit$studio {
  Fragment$GroupEdit$studio({
    required this.id,
    required this.name,
    this.$__typename = 'Studio',
  });

  factory Fragment$GroupEdit$studio.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupEdit$studio(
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
    if (other is! Fragment$GroupEdit$studio ||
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

extension UtilityExtension$Fragment$GroupEdit$studio
    on Fragment$GroupEdit$studio {
  CopyWith$Fragment$GroupEdit$studio<Fragment$GroupEdit$studio> get copyWith =>
      CopyWith$Fragment$GroupEdit$studio(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupEdit$studio<TRes> {
  factory CopyWith$Fragment$GroupEdit$studio(
    Fragment$GroupEdit$studio instance,
    TRes Function(Fragment$GroupEdit$studio) then,
  ) = _CopyWithImpl$Fragment$GroupEdit$studio;

  factory CopyWith$Fragment$GroupEdit$studio.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupEdit$studio;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$GroupEdit$studio<TRes>
    implements CopyWith$Fragment$GroupEdit$studio<TRes> {
  _CopyWithImpl$Fragment$GroupEdit$studio(this._instance, this._then);

  final Fragment$GroupEdit$studio _instance;

  final TRes Function(Fragment$GroupEdit$studio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupEdit$studio(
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

class _CopyWithStubImpl$Fragment$GroupEdit$studio<TRes>
    implements CopyWith$Fragment$GroupEdit$studio<TRes> {
  _CopyWithStubImpl$Fragment$GroupEdit$studio(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$GroupEdit$tags {
  Fragment$GroupEdit$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$GroupEdit$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupEdit$tags(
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
    if (other is! Fragment$GroupEdit$tags || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$GroupEdit$tags on Fragment$GroupEdit$tags {
  CopyWith$Fragment$GroupEdit$tags<Fragment$GroupEdit$tags> get copyWith =>
      CopyWith$Fragment$GroupEdit$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupEdit$tags<TRes> {
  factory CopyWith$Fragment$GroupEdit$tags(
    Fragment$GroupEdit$tags instance,
    TRes Function(Fragment$GroupEdit$tags) then,
  ) = _CopyWithImpl$Fragment$GroupEdit$tags;

  factory CopyWith$Fragment$GroupEdit$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupEdit$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$GroupEdit$tags<TRes>
    implements CopyWith$Fragment$GroupEdit$tags<TRes> {
  _CopyWithImpl$Fragment$GroupEdit$tags(this._instance, this._then);

  final Fragment$GroupEdit$tags _instance;

  final TRes Function(Fragment$GroupEdit$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupEdit$tags(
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

class _CopyWithStubImpl$Fragment$GroupEdit$tags<TRes>
    implements CopyWith$Fragment$GroupEdit$tags<TRes> {
  _CopyWithStubImpl$Fragment$GroupEdit$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$GroupEdit$containing_groups {
  Fragment$GroupEdit$containing_groups({
    this.description,
    required this.group,
    this.$__typename = 'GroupDescription',
  });

  factory Fragment$GroupEdit$containing_groups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$description = json['description'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupEdit$containing_groups(
      description: (l$description as String?),
      group: Fragment$GroupEdit$containing_groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String? description;

  final Fragment$GroupEdit$containing_groups$group group;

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
    if (other is! Fragment$GroupEdit$containing_groups ||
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

extension UtilityExtension$Fragment$GroupEdit$containing_groups
    on Fragment$GroupEdit$containing_groups {
  CopyWith$Fragment$GroupEdit$containing_groups<
    Fragment$GroupEdit$containing_groups
  >
  get copyWith => CopyWith$Fragment$GroupEdit$containing_groups(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupEdit$containing_groups<TRes> {
  factory CopyWith$Fragment$GroupEdit$containing_groups(
    Fragment$GroupEdit$containing_groups instance,
    TRes Function(Fragment$GroupEdit$containing_groups) then,
  ) = _CopyWithImpl$Fragment$GroupEdit$containing_groups;

  factory CopyWith$Fragment$GroupEdit$containing_groups.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupEdit$containing_groups;

  TRes call({
    String? description,
    Fragment$GroupEdit$containing_groups$group? group,
    String? $__typename,
  });
  CopyWith$Fragment$GroupEdit$containing_groups$group<TRes> get group;
}

class _CopyWithImpl$Fragment$GroupEdit$containing_groups<TRes>
    implements CopyWith$Fragment$GroupEdit$containing_groups<TRes> {
  _CopyWithImpl$Fragment$GroupEdit$containing_groups(
    this._instance,
    this._then,
  );

  final Fragment$GroupEdit$containing_groups _instance;

  final TRes Function(Fragment$GroupEdit$containing_groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? description = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupEdit$containing_groups(
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Fragment$GroupEdit$containing_groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GroupEdit$containing_groups$group<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Fragment$GroupEdit$containing_groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$GroupEdit$containing_groups<TRes>
    implements CopyWith$Fragment$GroupEdit$containing_groups<TRes> {
  _CopyWithStubImpl$Fragment$GroupEdit$containing_groups(this._res);

  TRes _res;

  call({
    String? description,
    Fragment$GroupEdit$containing_groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$GroupEdit$containing_groups$group<TRes> get group =>
      CopyWith$Fragment$GroupEdit$containing_groups$group.stub(_res);
}

class Fragment$GroupEdit$containing_groups$group {
  Fragment$GroupEdit$containing_groups$group({
    required this.id,
    required this.name,
    this.$__typename = 'Group',
  });

  factory Fragment$GroupEdit$containing_groups$group.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupEdit$containing_groups$group(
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
    if (other is! Fragment$GroupEdit$containing_groups$group ||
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

extension UtilityExtension$Fragment$GroupEdit$containing_groups$group
    on Fragment$GroupEdit$containing_groups$group {
  CopyWith$Fragment$GroupEdit$containing_groups$group<
    Fragment$GroupEdit$containing_groups$group
  >
  get copyWith =>
      CopyWith$Fragment$GroupEdit$containing_groups$group(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupEdit$containing_groups$group<TRes> {
  factory CopyWith$Fragment$GroupEdit$containing_groups$group(
    Fragment$GroupEdit$containing_groups$group instance,
    TRes Function(Fragment$GroupEdit$containing_groups$group) then,
  ) = _CopyWithImpl$Fragment$GroupEdit$containing_groups$group;

  factory CopyWith$Fragment$GroupEdit$containing_groups$group.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupEdit$containing_groups$group;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$GroupEdit$containing_groups$group<TRes>
    implements CopyWith$Fragment$GroupEdit$containing_groups$group<TRes> {
  _CopyWithImpl$Fragment$GroupEdit$containing_groups$group(
    this._instance,
    this._then,
  );

  final Fragment$GroupEdit$containing_groups$group _instance;

  final TRes Function(Fragment$GroupEdit$containing_groups$group) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupEdit$containing_groups$group(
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

class _CopyWithStubImpl$Fragment$GroupEdit$containing_groups$group<TRes>
    implements CopyWith$Fragment$GroupEdit$containing_groups$group<TRes> {
  _CopyWithStubImpl$Fragment$GroupEdit$containing_groups$group(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$GroupEdit$sub_groups {
  Fragment$GroupEdit$sub_groups({
    this.description,
    required this.group,
    this.$__typename = 'GroupDescription',
  });

  factory Fragment$GroupEdit$sub_groups.fromJson(Map<String, dynamic> json) {
    final l$description = json['description'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupEdit$sub_groups(
      description: (l$description as String?),
      group: Fragment$GroupEdit$sub_groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String? description;

  final Fragment$GroupEdit$sub_groups$group group;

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
    if (other is! Fragment$GroupEdit$sub_groups ||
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

extension UtilityExtension$Fragment$GroupEdit$sub_groups
    on Fragment$GroupEdit$sub_groups {
  CopyWith$Fragment$GroupEdit$sub_groups<Fragment$GroupEdit$sub_groups>
  get copyWith => CopyWith$Fragment$GroupEdit$sub_groups(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupEdit$sub_groups<TRes> {
  factory CopyWith$Fragment$GroupEdit$sub_groups(
    Fragment$GroupEdit$sub_groups instance,
    TRes Function(Fragment$GroupEdit$sub_groups) then,
  ) = _CopyWithImpl$Fragment$GroupEdit$sub_groups;

  factory CopyWith$Fragment$GroupEdit$sub_groups.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupEdit$sub_groups;

  TRes call({
    String? description,
    Fragment$GroupEdit$sub_groups$group? group,
    String? $__typename,
  });
  CopyWith$Fragment$GroupEdit$sub_groups$group<TRes> get group;
}

class _CopyWithImpl$Fragment$GroupEdit$sub_groups<TRes>
    implements CopyWith$Fragment$GroupEdit$sub_groups<TRes> {
  _CopyWithImpl$Fragment$GroupEdit$sub_groups(this._instance, this._then);

  final Fragment$GroupEdit$sub_groups _instance;

  final TRes Function(Fragment$GroupEdit$sub_groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? description = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupEdit$sub_groups(
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Fragment$GroupEdit$sub_groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GroupEdit$sub_groups$group<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Fragment$GroupEdit$sub_groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$GroupEdit$sub_groups<TRes>
    implements CopyWith$Fragment$GroupEdit$sub_groups<TRes> {
  _CopyWithStubImpl$Fragment$GroupEdit$sub_groups(this._res);

  TRes _res;

  call({
    String? description,
    Fragment$GroupEdit$sub_groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$GroupEdit$sub_groups$group<TRes> get group =>
      CopyWith$Fragment$GroupEdit$sub_groups$group.stub(_res);
}

class Fragment$GroupEdit$sub_groups$group {
  Fragment$GroupEdit$sub_groups$group({
    required this.id,
    required this.name,
    this.$__typename = 'Group',
  });

  factory Fragment$GroupEdit$sub_groups$group.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupEdit$sub_groups$group(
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
    if (other is! Fragment$GroupEdit$sub_groups$group ||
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

extension UtilityExtension$Fragment$GroupEdit$sub_groups$group
    on Fragment$GroupEdit$sub_groups$group {
  CopyWith$Fragment$GroupEdit$sub_groups$group<
    Fragment$GroupEdit$sub_groups$group
  >
  get copyWith => CopyWith$Fragment$GroupEdit$sub_groups$group(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupEdit$sub_groups$group<TRes> {
  factory CopyWith$Fragment$GroupEdit$sub_groups$group(
    Fragment$GroupEdit$sub_groups$group instance,
    TRes Function(Fragment$GroupEdit$sub_groups$group) then,
  ) = _CopyWithImpl$Fragment$GroupEdit$sub_groups$group;

  factory CopyWith$Fragment$GroupEdit$sub_groups$group.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupEdit$sub_groups$group;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$GroupEdit$sub_groups$group<TRes>
    implements CopyWith$Fragment$GroupEdit$sub_groups$group<TRes> {
  _CopyWithImpl$Fragment$GroupEdit$sub_groups$group(this._instance, this._then);

  final Fragment$GroupEdit$sub_groups$group _instance;

  final TRes Function(Fragment$GroupEdit$sub_groups$group) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupEdit$sub_groups$group(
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

class _CopyWithStubImpl$Fragment$GroupEdit$sub_groups$group<TRes>
    implements CopyWith$Fragment$GroupEdit$sub_groups$group<TRes> {
  _CopyWithStubImpl$Fragment$GroupEdit$sub_groups$group(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$GalleryEdit {
  Fragment$GalleryEdit({
    required this.id,
    this.title,
    this.code,
    this.date,
    this.photographer,
    required this.urls,
    this.rating100,
    required this.organized,
    this.details,
    this.studio,
    required this.performers,
    required this.tags,
    required this.scenes,
    required this.custom_fields,
    required this.files,
    this.folder,
    this.$__typename = 'Gallery',
  });

  factory Fragment$GalleryEdit.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$code = json['code'];
    final l$date = json['date'];
    final l$photographer = json['photographer'];
    final l$urls = json['urls'];
    final l$rating100 = json['rating100'];
    final l$organized = json['organized'];
    final l$details = json['details'];
    final l$studio = json['studio'];
    final l$performers = json['performers'];
    final l$tags = json['tags'];
    final l$scenes = json['scenes'];
    final l$custom_fields = json['custom_fields'];
    final l$files = json['files'];
    final l$folder = json['folder'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryEdit(
      id: (l$id as String),
      title: (l$title as String?),
      code: (l$code as String?),
      date: (l$date as String?),
      photographer: (l$photographer as String?),
      urls: (l$urls as List<dynamic>).map((e) => (e as String)).toList(),
      rating100: (l$rating100 as int?),
      organized: (l$organized as bool),
      details: (l$details as String?),
      studio: l$studio == null
          ? null
          : Fragment$GalleryEdit$studio.fromJson(
              (l$studio as Map<String, dynamic>),
            ),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Fragment$GalleryEdit$performers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) =>
                Fragment$GalleryEdit$tags.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      scenes: (l$scenes as List<dynamic>)
          .map(
            (e) => Fragment$GalleryEdit$scenes.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      custom_fields: mapFromJson(l$custom_fields),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$GalleryEdit$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      folder: l$folder == null
          ? null
          : Fragment$GalleryEdit$folder.fromJson(
              (l$folder as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final String? code;

  final String? date;

  final String? photographer;

  final List<String> urls;

  final int? rating100;

  final bool organized;

  final String? details;

  final Fragment$GalleryEdit$studio? studio;

  final List<Fragment$GalleryEdit$performers> performers;

  final List<Fragment$GalleryEdit$tags> tags;

  final List<Fragment$GalleryEdit$scenes> scenes;

  final Map<String, dynamic> custom_fields;

  final List<Fragment$GalleryEdit$files> files;

  final Fragment$GalleryEdit$folder? folder;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$code = code;
    _resultData['code'] = l$code;
    final l$date = date;
    _resultData['date'] = l$date;
    final l$photographer = photographer;
    _resultData['photographer'] = l$photographer;
    final l$urls = urls;
    _resultData['urls'] = l$urls.map((e) => e).toList();
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$organized = organized;
    _resultData['organized'] = l$organized;
    final l$details = details;
    _resultData['details'] = l$details;
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$scenes = scenes;
    _resultData['scenes'] = l$scenes.map((e) => e.toJson()).toList();
    final l$custom_fields = custom_fields;
    _resultData['custom_fields'] = mapToJson(l$custom_fields);
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$folder = folder;
    _resultData['folder'] = l$folder?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$code = code;
    final l$date = date;
    final l$photographer = photographer;
    final l$urls = urls;
    final l$rating100 = rating100;
    final l$organized = organized;
    final l$details = details;
    final l$studio = studio;
    final l$performers = performers;
    final l$tags = tags;
    final l$scenes = scenes;
    final l$custom_fields = custom_fields;
    final l$files = files;
    final l$folder = folder;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$code,
      l$date,
      l$photographer,
      Object.hashAll(l$urls.map((v) => v)),
      l$rating100,
      l$organized,
      l$details,
      l$studio,
      Object.hashAll(l$performers.map((v) => v)),
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$scenes.map((v) => v)),
      l$custom_fields,
      Object.hashAll(l$files.map((v) => v)),
      l$folder,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryEdit || runtimeType != other.runtimeType) {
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
    final l$photographer = photographer;
    final lOther$photographer = other.photographer;
    if (l$photographer != lOther$photographer) {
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
    final l$details = details;
    final lOther$details = other.details;
    if (l$details != lOther$details) {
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
    final l$custom_fields = custom_fields;
    final lOther$custom_fields = other.custom_fields;
    if (l$custom_fields != lOther$custom_fields) {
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
    final l$folder = folder;
    final lOther$folder = other.folder;
    if (l$folder != lOther$folder) {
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

extension UtilityExtension$Fragment$GalleryEdit on Fragment$GalleryEdit {
  CopyWith$Fragment$GalleryEdit<Fragment$GalleryEdit> get copyWith =>
      CopyWith$Fragment$GalleryEdit(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryEdit<TRes> {
  factory CopyWith$Fragment$GalleryEdit(
    Fragment$GalleryEdit instance,
    TRes Function(Fragment$GalleryEdit) then,
  ) = _CopyWithImpl$Fragment$GalleryEdit;

  factory CopyWith$Fragment$GalleryEdit.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryEdit;

  TRes call({
    String? id,
    String? title,
    String? code,
    String? date,
    String? photographer,
    List<String>? urls,
    int? rating100,
    bool? organized,
    String? details,
    Fragment$GalleryEdit$studio? studio,
    List<Fragment$GalleryEdit$performers>? performers,
    List<Fragment$GalleryEdit$tags>? tags,
    List<Fragment$GalleryEdit$scenes>? scenes,
    Map<String, dynamic>? custom_fields,
    List<Fragment$GalleryEdit$files>? files,
    Fragment$GalleryEdit$folder? folder,
    String? $__typename,
  });
  CopyWith$Fragment$GalleryEdit$studio<TRes> get studio;
  TRes performers(
    Iterable<Fragment$GalleryEdit$performers> Function(
      Iterable<
        CopyWith$Fragment$GalleryEdit$performers<
          Fragment$GalleryEdit$performers
        >
      >,
    )
    _fn,
  );
  TRes tags(
    Iterable<Fragment$GalleryEdit$tags> Function(
      Iterable<CopyWith$Fragment$GalleryEdit$tags<Fragment$GalleryEdit$tags>>,
    )
    _fn,
  );
  TRes scenes(
    Iterable<Fragment$GalleryEdit$scenes> Function(
      Iterable<
        CopyWith$Fragment$GalleryEdit$scenes<Fragment$GalleryEdit$scenes>
      >,
    )
    _fn,
  );
  TRes files(
    Iterable<Fragment$GalleryEdit$files> Function(
      Iterable<CopyWith$Fragment$GalleryEdit$files<Fragment$GalleryEdit$files>>,
    )
    _fn,
  );
  CopyWith$Fragment$GalleryEdit$folder<TRes> get folder;
}

class _CopyWithImpl$Fragment$GalleryEdit<TRes>
    implements CopyWith$Fragment$GalleryEdit<TRes> {
  _CopyWithImpl$Fragment$GalleryEdit(this._instance, this._then);

  final Fragment$GalleryEdit _instance;

  final TRes Function(Fragment$GalleryEdit) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? code = _undefined,
    Object? date = _undefined,
    Object? photographer = _undefined,
    Object? urls = _undefined,
    Object? rating100 = _undefined,
    Object? organized = _undefined,
    Object? details = _undefined,
    Object? studio = _undefined,
    Object? performers = _undefined,
    Object? tags = _undefined,
    Object? scenes = _undefined,
    Object? custom_fields = _undefined,
    Object? files = _undefined,
    Object? folder = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryEdit(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      code: code == _undefined ? _instance.code : (code as String?),
      date: date == _undefined ? _instance.date : (date as String?),
      photographer: photographer == _undefined
          ? _instance.photographer
          : (photographer as String?),
      urls: urls == _undefined || urls == null
          ? _instance.urls
          : (urls as List<String>),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      organized: organized == _undefined || organized == null
          ? _instance.organized
          : (organized as bool),
      details: details == _undefined ? _instance.details : (details as String?),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$GalleryEdit$studio?),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers as List<Fragment$GalleryEdit$performers>),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$GalleryEdit$tags>),
      scenes: scenes == _undefined || scenes == null
          ? _instance.scenes
          : (scenes as List<Fragment$GalleryEdit$scenes>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$GalleryEdit$files>),
      folder: folder == _undefined
          ? _instance.folder
          : (folder as Fragment$GalleryEdit$folder?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GalleryEdit$studio<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Fragment$GalleryEdit$studio.stub(_then(_instance))
        : CopyWith$Fragment$GalleryEdit$studio(
            local$studio,
            (e) => call(studio: e),
          );
  }

  TRes performers(
    Iterable<Fragment$GalleryEdit$performers> Function(
      Iterable<
        CopyWith$Fragment$GalleryEdit$performers<
          Fragment$GalleryEdit$performers
        >
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Fragment$GalleryEdit$performers(e, (i) => i),
      ),
    ).toList(),
  );

  TRes tags(
    Iterable<Fragment$GalleryEdit$tags> Function(
      Iterable<CopyWith$Fragment$GalleryEdit$tags<Fragment$GalleryEdit$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$GalleryEdit$tags(e, (i) => i),
      ),
    ).toList(),
  );

  TRes scenes(
    Iterable<Fragment$GalleryEdit$scenes> Function(
      Iterable<
        CopyWith$Fragment$GalleryEdit$scenes<Fragment$GalleryEdit$scenes>
      >,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map(
        (e) => CopyWith$Fragment$GalleryEdit$scenes(e, (i) => i),
      ),
    ).toList(),
  );

  TRes files(
    Iterable<Fragment$GalleryEdit$files> Function(
      Iterable<CopyWith$Fragment$GalleryEdit$files<Fragment$GalleryEdit$files>>,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$GalleryEdit$files(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$GalleryEdit$folder<TRes> get folder {
    final local$folder = _instance.folder;
    return local$folder == null
        ? CopyWith$Fragment$GalleryEdit$folder.stub(_then(_instance))
        : CopyWith$Fragment$GalleryEdit$folder(
            local$folder,
            (e) => call(folder: e),
          );
  }
}

class _CopyWithStubImpl$Fragment$GalleryEdit<TRes>
    implements CopyWith$Fragment$GalleryEdit<TRes> {
  _CopyWithStubImpl$Fragment$GalleryEdit(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    String? code,
    String? date,
    String? photographer,
    List<String>? urls,
    int? rating100,
    bool? organized,
    String? details,
    Fragment$GalleryEdit$studio? studio,
    List<Fragment$GalleryEdit$performers>? performers,
    List<Fragment$GalleryEdit$tags>? tags,
    List<Fragment$GalleryEdit$scenes>? scenes,
    Map<String, dynamic>? custom_fields,
    List<Fragment$GalleryEdit$files>? files,
    Fragment$GalleryEdit$folder? folder,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$GalleryEdit$studio<TRes> get studio =>
      CopyWith$Fragment$GalleryEdit$studio.stub(_res);

  performers(_fn) => _res;

  tags(_fn) => _res;

  scenes(_fn) => _res;

  files(_fn) => _res;

  CopyWith$Fragment$GalleryEdit$folder<TRes> get folder =>
      CopyWith$Fragment$GalleryEdit$folder.stub(_res);
}

const fragmentDefinitionGalleryEdit = FragmentDefinitionNode(
  name: NameNode(value: 'GalleryEdit'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Gallery'), isNonNull: false),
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
        name: NameNode(value: 'code'),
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
        name: NameNode(value: 'photographer'),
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
        name: NameNode(value: 'details'),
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
        name: NameNode(value: 'performers'),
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
              name: NameNode(value: 'disambiguation'),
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
        name: NameNode(value: 'scenes'),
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
        name: NameNode(value: 'custom_fields'),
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
              name: NameNode(value: 'path'),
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
        name: NameNode(value: 'folder'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: 'path'),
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
const documentNodeFragmentGalleryEdit = DocumentNode(
  definitions: [fragmentDefinitionGalleryEdit],
);

extension ClientExtension$Fragment$GalleryEdit on graphql.GraphQLClient {
  void writeFragment$GalleryEdit({
    required Fragment$GalleryEdit data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'GalleryEdit',
        document: documentNodeFragmentGalleryEdit,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$GalleryEdit? readFragment$GalleryEdit({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'GalleryEdit',
          document: documentNodeFragmentGalleryEdit,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$GalleryEdit.fromJson(result);
  }
}

class Fragment$GalleryEdit$studio {
  Fragment$GalleryEdit$studio({
    required this.id,
    required this.name,
    this.$__typename = 'Studio',
  });

  factory Fragment$GalleryEdit$studio.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryEdit$studio(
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
    if (other is! Fragment$GalleryEdit$studio ||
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

extension UtilityExtension$Fragment$GalleryEdit$studio
    on Fragment$GalleryEdit$studio {
  CopyWith$Fragment$GalleryEdit$studio<Fragment$GalleryEdit$studio>
  get copyWith => CopyWith$Fragment$GalleryEdit$studio(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryEdit$studio<TRes> {
  factory CopyWith$Fragment$GalleryEdit$studio(
    Fragment$GalleryEdit$studio instance,
    TRes Function(Fragment$GalleryEdit$studio) then,
  ) = _CopyWithImpl$Fragment$GalleryEdit$studio;

  factory CopyWith$Fragment$GalleryEdit$studio.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryEdit$studio;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryEdit$studio<TRes>
    implements CopyWith$Fragment$GalleryEdit$studio<TRes> {
  _CopyWithImpl$Fragment$GalleryEdit$studio(this._instance, this._then);

  final Fragment$GalleryEdit$studio _instance;

  final TRes Function(Fragment$GalleryEdit$studio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryEdit$studio(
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

class _CopyWithStubImpl$Fragment$GalleryEdit$studio<TRes>
    implements CopyWith$Fragment$GalleryEdit$studio<TRes> {
  _CopyWithStubImpl$Fragment$GalleryEdit$studio(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$GalleryEdit$performers {
  Fragment$GalleryEdit$performers({
    required this.id,
    required this.name,
    this.disambiguation,
    this.$__typename = 'Performer',
  });

  factory Fragment$GalleryEdit$performers.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$disambiguation = json['disambiguation'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryEdit$performers(
      id: (l$id as String),
      name: (l$name as String),
      disambiguation: (l$disambiguation as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? disambiguation;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$disambiguation = disambiguation;
    _resultData['disambiguation'] = l$disambiguation;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$disambiguation = disambiguation;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$disambiguation, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryEdit$performers ||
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
    final l$disambiguation = disambiguation;
    final lOther$disambiguation = other.disambiguation;
    if (l$disambiguation != lOther$disambiguation) {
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

extension UtilityExtension$Fragment$GalleryEdit$performers
    on Fragment$GalleryEdit$performers {
  CopyWith$Fragment$GalleryEdit$performers<Fragment$GalleryEdit$performers>
  get copyWith => CopyWith$Fragment$GalleryEdit$performers(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryEdit$performers<TRes> {
  factory CopyWith$Fragment$GalleryEdit$performers(
    Fragment$GalleryEdit$performers instance,
    TRes Function(Fragment$GalleryEdit$performers) then,
  ) = _CopyWithImpl$Fragment$GalleryEdit$performers;

  factory CopyWith$Fragment$GalleryEdit$performers.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryEdit$performers;

  TRes call({
    String? id,
    String? name,
    String? disambiguation,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$GalleryEdit$performers<TRes>
    implements CopyWith$Fragment$GalleryEdit$performers<TRes> {
  _CopyWithImpl$Fragment$GalleryEdit$performers(this._instance, this._then);

  final Fragment$GalleryEdit$performers _instance;

  final TRes Function(Fragment$GalleryEdit$performers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? disambiguation = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryEdit$performers(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      disambiguation: disambiguation == _undefined
          ? _instance.disambiguation
          : (disambiguation as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryEdit$performers<TRes>
    implements CopyWith$Fragment$GalleryEdit$performers<TRes> {
  _CopyWithStubImpl$Fragment$GalleryEdit$performers(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? disambiguation,
    String? $__typename,
  }) => _res;
}

class Fragment$GalleryEdit$tags {
  Fragment$GalleryEdit$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$GalleryEdit$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryEdit$tags(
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
    if (other is! Fragment$GalleryEdit$tags ||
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

extension UtilityExtension$Fragment$GalleryEdit$tags
    on Fragment$GalleryEdit$tags {
  CopyWith$Fragment$GalleryEdit$tags<Fragment$GalleryEdit$tags> get copyWith =>
      CopyWith$Fragment$GalleryEdit$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryEdit$tags<TRes> {
  factory CopyWith$Fragment$GalleryEdit$tags(
    Fragment$GalleryEdit$tags instance,
    TRes Function(Fragment$GalleryEdit$tags) then,
  ) = _CopyWithImpl$Fragment$GalleryEdit$tags;

  factory CopyWith$Fragment$GalleryEdit$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryEdit$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryEdit$tags<TRes>
    implements CopyWith$Fragment$GalleryEdit$tags<TRes> {
  _CopyWithImpl$Fragment$GalleryEdit$tags(this._instance, this._then);

  final Fragment$GalleryEdit$tags _instance;

  final TRes Function(Fragment$GalleryEdit$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryEdit$tags(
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

class _CopyWithStubImpl$Fragment$GalleryEdit$tags<TRes>
    implements CopyWith$Fragment$GalleryEdit$tags<TRes> {
  _CopyWithStubImpl$Fragment$GalleryEdit$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$GalleryEdit$scenes {
  Fragment$GalleryEdit$scenes({
    required this.id,
    this.title,
    required this.files,
    this.$__typename = 'Scene',
  });

  factory Fragment$GalleryEdit$scenes.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$files = json['files'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryEdit$scenes(
      id: (l$id as String),
      title: (l$title as String?),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$GalleryEdit$scenes$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final List<Fragment$GalleryEdit$scenes$files> files;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$files = files;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      Object.hashAll(l$files.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryEdit$scenes ||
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GalleryEdit$scenes
    on Fragment$GalleryEdit$scenes {
  CopyWith$Fragment$GalleryEdit$scenes<Fragment$GalleryEdit$scenes>
  get copyWith => CopyWith$Fragment$GalleryEdit$scenes(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryEdit$scenes<TRes> {
  factory CopyWith$Fragment$GalleryEdit$scenes(
    Fragment$GalleryEdit$scenes instance,
    TRes Function(Fragment$GalleryEdit$scenes) then,
  ) = _CopyWithImpl$Fragment$GalleryEdit$scenes;

  factory CopyWith$Fragment$GalleryEdit$scenes.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryEdit$scenes;

  TRes call({
    String? id,
    String? title,
    List<Fragment$GalleryEdit$scenes$files>? files,
    String? $__typename,
  });
  TRes files(
    Iterable<Fragment$GalleryEdit$scenes$files> Function(
      Iterable<
        CopyWith$Fragment$GalleryEdit$scenes$files<
          Fragment$GalleryEdit$scenes$files
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$GalleryEdit$scenes<TRes>
    implements CopyWith$Fragment$GalleryEdit$scenes<TRes> {
  _CopyWithImpl$Fragment$GalleryEdit$scenes(this._instance, this._then);

  final Fragment$GalleryEdit$scenes _instance;

  final TRes Function(Fragment$GalleryEdit$scenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? files = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryEdit$scenes(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$GalleryEdit$scenes$files>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes files(
    Iterable<Fragment$GalleryEdit$scenes$files> Function(
      Iterable<
        CopyWith$Fragment$GalleryEdit$scenes$files<
          Fragment$GalleryEdit$scenes$files
        >
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$GalleryEdit$scenes$files(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$GalleryEdit$scenes<TRes>
    implements CopyWith$Fragment$GalleryEdit$scenes<TRes> {
  _CopyWithStubImpl$Fragment$GalleryEdit$scenes(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    List<Fragment$GalleryEdit$scenes$files>? files,
    String? $__typename,
  }) => _res;

  files(_fn) => _res;
}

class Fragment$GalleryEdit$scenes$files {
  Fragment$GalleryEdit$scenes$files({
    required this.basename,
    this.$__typename = 'VideoFile',
  });

  factory Fragment$GalleryEdit$scenes$files.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$basename = json['basename'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryEdit$scenes$files(
      basename: (l$basename as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String basename;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$basename = basename;
    final l$$__typename = $__typename;
    return Object.hashAll([l$basename, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryEdit$scenes$files ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$basename = basename;
    final lOther$basename = other.basename;
    if (l$basename != lOther$basename) {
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

extension UtilityExtension$Fragment$GalleryEdit$scenes$files
    on Fragment$GalleryEdit$scenes$files {
  CopyWith$Fragment$GalleryEdit$scenes$files<Fragment$GalleryEdit$scenes$files>
  get copyWith => CopyWith$Fragment$GalleryEdit$scenes$files(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryEdit$scenes$files<TRes> {
  factory CopyWith$Fragment$GalleryEdit$scenes$files(
    Fragment$GalleryEdit$scenes$files instance,
    TRes Function(Fragment$GalleryEdit$scenes$files) then,
  ) = _CopyWithImpl$Fragment$GalleryEdit$scenes$files;

  factory CopyWith$Fragment$GalleryEdit$scenes$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryEdit$scenes$files;

  TRes call({String? basename, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryEdit$scenes$files<TRes>
    implements CopyWith$Fragment$GalleryEdit$scenes$files<TRes> {
  _CopyWithImpl$Fragment$GalleryEdit$scenes$files(this._instance, this._then);

  final Fragment$GalleryEdit$scenes$files _instance;

  final TRes Function(Fragment$GalleryEdit$scenes$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? basename = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryEdit$scenes$files(
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryEdit$scenes$files<TRes>
    implements CopyWith$Fragment$GalleryEdit$scenes$files<TRes> {
  _CopyWithStubImpl$Fragment$GalleryEdit$scenes$files(this._res);

  TRes _res;

  call({String? basename, String? $__typename}) => _res;
}

class Fragment$GalleryEdit$files {
  Fragment$GalleryEdit$files({
    required this.path,
    this.$__typename = 'GalleryFile',
  });

  factory Fragment$GalleryEdit$files.fromJson(Map<String, dynamic> json) {
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryEdit$files(
      path: (l$path as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$path = path;
    _resultData['path'] = l$path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$path = path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryEdit$files ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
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

extension UtilityExtension$Fragment$GalleryEdit$files
    on Fragment$GalleryEdit$files {
  CopyWith$Fragment$GalleryEdit$files<Fragment$GalleryEdit$files>
  get copyWith => CopyWith$Fragment$GalleryEdit$files(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryEdit$files<TRes> {
  factory CopyWith$Fragment$GalleryEdit$files(
    Fragment$GalleryEdit$files instance,
    TRes Function(Fragment$GalleryEdit$files) then,
  ) = _CopyWithImpl$Fragment$GalleryEdit$files;

  factory CopyWith$Fragment$GalleryEdit$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryEdit$files;

  TRes call({String? path, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryEdit$files<TRes>
    implements CopyWith$Fragment$GalleryEdit$files<TRes> {
  _CopyWithImpl$Fragment$GalleryEdit$files(this._instance, this._then);

  final Fragment$GalleryEdit$files _instance;

  final TRes Function(Fragment$GalleryEdit$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$GalleryEdit$files(
          path: path == _undefined || path == null
              ? _instance.path
              : (path as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$GalleryEdit$files<TRes>
    implements CopyWith$Fragment$GalleryEdit$files<TRes> {
  _CopyWithStubImpl$Fragment$GalleryEdit$files(this._res);

  TRes _res;

  call({String? path, String? $__typename}) => _res;
}

class Fragment$GalleryEdit$folder {
  Fragment$GalleryEdit$folder({
    required this.path,
    this.$__typename = 'Folder',
  });

  factory Fragment$GalleryEdit$folder.fromJson(Map<String, dynamic> json) {
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryEdit$folder(
      path: (l$path as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$path = path;
    _resultData['path'] = l$path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$path = path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryEdit$folder ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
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

extension UtilityExtension$Fragment$GalleryEdit$folder
    on Fragment$GalleryEdit$folder {
  CopyWith$Fragment$GalleryEdit$folder<Fragment$GalleryEdit$folder>
  get copyWith => CopyWith$Fragment$GalleryEdit$folder(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryEdit$folder<TRes> {
  factory CopyWith$Fragment$GalleryEdit$folder(
    Fragment$GalleryEdit$folder instance,
    TRes Function(Fragment$GalleryEdit$folder) then,
  ) = _CopyWithImpl$Fragment$GalleryEdit$folder;

  factory CopyWith$Fragment$GalleryEdit$folder.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryEdit$folder;

  TRes call({String? path, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryEdit$folder<TRes>
    implements CopyWith$Fragment$GalleryEdit$folder<TRes> {
  _CopyWithImpl$Fragment$GalleryEdit$folder(this._instance, this._then);

  final Fragment$GalleryEdit$folder _instance;

  final TRes Function(Fragment$GalleryEdit$folder) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$GalleryEdit$folder(
          path: path == _undefined || path == null
              ? _instance.path
              : (path as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$GalleryEdit$folder<TRes>
    implements CopyWith$Fragment$GalleryEdit$folder<TRes> {
  _CopyWithStubImpl$Fragment$GalleryEdit$folder(this._res);

  TRes _res;

  call({String? path, String? $__typename}) => _res;
}

class Fragment$ImageEdit {
  Fragment$ImageEdit({
    required this.id,
    this.title,
    this.code,
    this.date,
    this.photographer,
    required this.urls,
    this.rating100,
    required this.organized,
    this.details,
    this.studio,
    required this.performers,
    required this.tags,
    required this.galleries,
    required this.custom_fields,
    required this.visual_files,
    this.$__typename = 'Image',
  });

  factory Fragment$ImageEdit.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$code = json['code'];
    final l$date = json['date'];
    final l$photographer = json['photographer'];
    final l$urls = json['urls'];
    final l$rating100 = json['rating100'];
    final l$organized = json['organized'];
    final l$details = json['details'];
    final l$studio = json['studio'];
    final l$performers = json['performers'];
    final l$tags = json['tags'];
    final l$galleries = json['galleries'];
    final l$custom_fields = json['custom_fields'];
    final l$visual_files = json['visual_files'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageEdit(
      id: (l$id as String),
      title: (l$title as String?),
      code: (l$code as String?),
      date: (l$date as String?),
      photographer: (l$photographer as String?),
      urls: (l$urls as List<dynamic>).map((e) => (e as String)).toList(),
      rating100: (l$rating100 as int?),
      organized: (l$organized as bool),
      details: (l$details as String?),
      studio: l$studio == null
          ? null
          : Fragment$ImageEdit$studio.fromJson(
              (l$studio as Map<String, dynamic>),
            ),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Fragment$ImageEdit$performers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) =>
                Fragment$ImageEdit$tags.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Fragment$ImageEdit$galleries.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      custom_fields: mapFromJson(l$custom_fields),
      visual_files: (l$visual_files as List<dynamic>)
          .map(
            (e) => Fragment$ImageEdit$visual_files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final String? code;

  final String? date;

  final String? photographer;

  final List<String> urls;

  final int? rating100;

  final bool organized;

  final String? details;

  final Fragment$ImageEdit$studio? studio;

  final List<Fragment$ImageEdit$performers> performers;

  final List<Fragment$ImageEdit$tags> tags;

  final List<Fragment$ImageEdit$galleries> galleries;

  final Map<String, dynamic> custom_fields;

  final List<Fragment$ImageEdit$visual_files> visual_files;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$code = code;
    _resultData['code'] = l$code;
    final l$date = date;
    _resultData['date'] = l$date;
    final l$photographer = photographer;
    _resultData['photographer'] = l$photographer;
    final l$urls = urls;
    _resultData['urls'] = l$urls.map((e) => e).toList();
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$organized = organized;
    _resultData['organized'] = l$organized;
    final l$details = details;
    _resultData['details'] = l$details;
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.map((e) => e.toJson()).toList();
    final l$custom_fields = custom_fields;
    _resultData['custom_fields'] = mapToJson(l$custom_fields);
    final l$visual_files = visual_files;
    _resultData['visual_files'] = l$visual_files
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$code = code;
    final l$date = date;
    final l$photographer = photographer;
    final l$urls = urls;
    final l$rating100 = rating100;
    final l$organized = organized;
    final l$details = details;
    final l$studio = studio;
    final l$performers = performers;
    final l$tags = tags;
    final l$galleries = galleries;
    final l$custom_fields = custom_fields;
    final l$visual_files = visual_files;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$code,
      l$date,
      l$photographer,
      Object.hashAll(l$urls.map((v) => v)),
      l$rating100,
      l$organized,
      l$details,
      l$studio,
      Object.hashAll(l$performers.map((v) => v)),
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$galleries.map((v) => v)),
      l$custom_fields,
      Object.hashAll(l$visual_files.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageEdit || runtimeType != other.runtimeType) {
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
    final l$photographer = photographer;
    final lOther$photographer = other.photographer;
    if (l$photographer != lOther$photographer) {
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
    final l$details = details;
    final lOther$details = other.details;
    if (l$details != lOther$details) {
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
    final l$custom_fields = custom_fields;
    final lOther$custom_fields = other.custom_fields;
    if (l$custom_fields != lOther$custom_fields) {
      return false;
    }
    final l$visual_files = visual_files;
    final lOther$visual_files = other.visual_files;
    if (l$visual_files.length != lOther$visual_files.length) {
      return false;
    }
    for (int i = 0; i < l$visual_files.length; i++) {
      final l$visual_files$entry = l$visual_files[i];
      final lOther$visual_files$entry = lOther$visual_files[i];
      if (l$visual_files$entry != lOther$visual_files$entry) {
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

extension UtilityExtension$Fragment$ImageEdit on Fragment$ImageEdit {
  CopyWith$Fragment$ImageEdit<Fragment$ImageEdit> get copyWith =>
      CopyWith$Fragment$ImageEdit(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageEdit<TRes> {
  factory CopyWith$Fragment$ImageEdit(
    Fragment$ImageEdit instance,
    TRes Function(Fragment$ImageEdit) then,
  ) = _CopyWithImpl$Fragment$ImageEdit;

  factory CopyWith$Fragment$ImageEdit.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageEdit;

  TRes call({
    String? id,
    String? title,
    String? code,
    String? date,
    String? photographer,
    List<String>? urls,
    int? rating100,
    bool? organized,
    String? details,
    Fragment$ImageEdit$studio? studio,
    List<Fragment$ImageEdit$performers>? performers,
    List<Fragment$ImageEdit$tags>? tags,
    List<Fragment$ImageEdit$galleries>? galleries,
    Map<String, dynamic>? custom_fields,
    List<Fragment$ImageEdit$visual_files>? visual_files,
    String? $__typename,
  });
  CopyWith$Fragment$ImageEdit$studio<TRes> get studio;
  TRes performers(
    Iterable<Fragment$ImageEdit$performers> Function(
      Iterable<
        CopyWith$Fragment$ImageEdit$performers<Fragment$ImageEdit$performers>
      >,
    )
    _fn,
  );
  TRes tags(
    Iterable<Fragment$ImageEdit$tags> Function(
      Iterable<CopyWith$Fragment$ImageEdit$tags<Fragment$ImageEdit$tags>>,
    )
    _fn,
  );
  TRes galleries(
    Iterable<Fragment$ImageEdit$galleries> Function(
      Iterable<
        CopyWith$Fragment$ImageEdit$galleries<Fragment$ImageEdit$galleries>
      >,
    )
    _fn,
  );
  TRes visual_files(
    Iterable<Fragment$ImageEdit$visual_files> Function(
      Iterable<
        CopyWith$Fragment$ImageEdit$visual_files<
          Fragment$ImageEdit$visual_files
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$ImageEdit<TRes>
    implements CopyWith$Fragment$ImageEdit<TRes> {
  _CopyWithImpl$Fragment$ImageEdit(this._instance, this._then);

  final Fragment$ImageEdit _instance;

  final TRes Function(Fragment$ImageEdit) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? code = _undefined,
    Object? date = _undefined,
    Object? photographer = _undefined,
    Object? urls = _undefined,
    Object? rating100 = _undefined,
    Object? organized = _undefined,
    Object? details = _undefined,
    Object? studio = _undefined,
    Object? performers = _undefined,
    Object? tags = _undefined,
    Object? galleries = _undefined,
    Object? custom_fields = _undefined,
    Object? visual_files = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageEdit(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      code: code == _undefined ? _instance.code : (code as String?),
      date: date == _undefined ? _instance.date : (date as String?),
      photographer: photographer == _undefined
          ? _instance.photographer
          : (photographer as String?),
      urls: urls == _undefined || urls == null
          ? _instance.urls
          : (urls as List<String>),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      organized: organized == _undefined || organized == null
          ? _instance.organized
          : (organized as bool),
      details: details == _undefined ? _instance.details : (details as String?),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$ImageEdit$studio?),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers as List<Fragment$ImageEdit$performers>),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$ImageEdit$tags>),
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Fragment$ImageEdit$galleries>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
      visual_files: visual_files == _undefined || visual_files == null
          ? _instance.visual_files
          : (visual_files as List<Fragment$ImageEdit$visual_files>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ImageEdit$studio<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Fragment$ImageEdit$studio.stub(_then(_instance))
        : CopyWith$Fragment$ImageEdit$studio(
            local$studio,
            (e) => call(studio: e),
          );
  }

  TRes performers(
    Iterable<Fragment$ImageEdit$performers> Function(
      Iterable<
        CopyWith$Fragment$ImageEdit$performers<Fragment$ImageEdit$performers>
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Fragment$ImageEdit$performers(e, (i) => i),
      ),
    ).toList(),
  );

  TRes tags(
    Iterable<Fragment$ImageEdit$tags> Function(
      Iterable<CopyWith$Fragment$ImageEdit$tags<Fragment$ImageEdit$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map((e) => CopyWith$Fragment$ImageEdit$tags(e, (i) => i)),
    ).toList(),
  );

  TRes galleries(
    Iterable<Fragment$ImageEdit$galleries> Function(
      Iterable<
        CopyWith$Fragment$ImageEdit$galleries<Fragment$ImageEdit$galleries>
      >,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) => CopyWith$Fragment$ImageEdit$galleries(e, (i) => i),
      ),
    ).toList(),
  );

  TRes visual_files(
    Iterable<Fragment$ImageEdit$visual_files> Function(
      Iterable<
        CopyWith$Fragment$ImageEdit$visual_files<
          Fragment$ImageEdit$visual_files
        >
      >,
    )
    _fn,
  ) => call(
    visual_files: _fn(
      _instance.visual_files.map(
        (e) => CopyWith$Fragment$ImageEdit$visual_files(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$ImageEdit<TRes>
    implements CopyWith$Fragment$ImageEdit<TRes> {
  _CopyWithStubImpl$Fragment$ImageEdit(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    String? code,
    String? date,
    String? photographer,
    List<String>? urls,
    int? rating100,
    bool? organized,
    String? details,
    Fragment$ImageEdit$studio? studio,
    List<Fragment$ImageEdit$performers>? performers,
    List<Fragment$ImageEdit$tags>? tags,
    List<Fragment$ImageEdit$galleries>? galleries,
    Map<String, dynamic>? custom_fields,
    List<Fragment$ImageEdit$visual_files>? visual_files,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$ImageEdit$studio<TRes> get studio =>
      CopyWith$Fragment$ImageEdit$studio.stub(_res);

  performers(_fn) => _res;

  tags(_fn) => _res;

  galleries(_fn) => _res;

  visual_files(_fn) => _res;
}

const fragmentDefinitionImageEdit = FragmentDefinitionNode(
  name: NameNode(value: 'ImageEdit'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Image'), isNonNull: false),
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
        name: NameNode(value: 'code'),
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
        name: NameNode(value: 'photographer'),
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
        name: NameNode(value: 'details'),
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
        name: NameNode(value: 'performers'),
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
              name: NameNode(value: 'disambiguation'),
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
        name: NameNode(value: 'galleries'),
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
              name: NameNode(value: 'folder'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: SelectionSetNode(
                selections: [
                  FieldNode(
                    name: NameNode(value: 'path'),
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
        name: NameNode(value: 'custom_fields'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'visual_files'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: '__typename'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            InlineFragmentNode(
              typeCondition: TypeConditionNode(
                on: NamedTypeNode(
                  name: NameNode(value: 'ImageFile'),
                  isNonNull: false,
                ),
              ),
              directives: [],
              selectionSet: SelectionSetNode(
                selections: [
                  FieldNode(
                    name: NameNode(value: 'path'),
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
            InlineFragmentNode(
              typeCondition: TypeConditionNode(
                on: NamedTypeNode(
                  name: NameNode(value: 'VideoFile'),
                  isNonNull: false,
                ),
              ),
              directives: [],
              selectionSet: SelectionSetNode(
                selections: [
                  FieldNode(
                    name: NameNode(value: 'path'),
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
const documentNodeFragmentImageEdit = DocumentNode(
  definitions: [fragmentDefinitionImageEdit],
);

extension ClientExtension$Fragment$ImageEdit on graphql.GraphQLClient {
  void writeFragment$ImageEdit({
    required Fragment$ImageEdit data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ImageEdit',
        document: documentNodeFragmentImageEdit,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ImageEdit? readFragment$ImageEdit({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ImageEdit',
          document: documentNodeFragmentImageEdit,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ImageEdit.fromJson(result);
  }
}

class Fragment$ImageEdit$studio {
  Fragment$ImageEdit$studio({
    required this.id,
    required this.name,
    this.$__typename = 'Studio',
  });

  factory Fragment$ImageEdit$studio.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageEdit$studio(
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
    if (other is! Fragment$ImageEdit$studio ||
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

extension UtilityExtension$Fragment$ImageEdit$studio
    on Fragment$ImageEdit$studio {
  CopyWith$Fragment$ImageEdit$studio<Fragment$ImageEdit$studio> get copyWith =>
      CopyWith$Fragment$ImageEdit$studio(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageEdit$studio<TRes> {
  factory CopyWith$Fragment$ImageEdit$studio(
    Fragment$ImageEdit$studio instance,
    TRes Function(Fragment$ImageEdit$studio) then,
  ) = _CopyWithImpl$Fragment$ImageEdit$studio;

  factory CopyWith$Fragment$ImageEdit$studio.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageEdit$studio;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageEdit$studio<TRes>
    implements CopyWith$Fragment$ImageEdit$studio<TRes> {
  _CopyWithImpl$Fragment$ImageEdit$studio(this._instance, this._then);

  final Fragment$ImageEdit$studio _instance;

  final TRes Function(Fragment$ImageEdit$studio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageEdit$studio(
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

class _CopyWithStubImpl$Fragment$ImageEdit$studio<TRes>
    implements CopyWith$Fragment$ImageEdit$studio<TRes> {
  _CopyWithStubImpl$Fragment$ImageEdit$studio(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$ImageEdit$performers {
  Fragment$ImageEdit$performers({
    required this.id,
    required this.name,
    this.disambiguation,
    this.$__typename = 'Performer',
  });

  factory Fragment$ImageEdit$performers.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$disambiguation = json['disambiguation'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageEdit$performers(
      id: (l$id as String),
      name: (l$name as String),
      disambiguation: (l$disambiguation as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? disambiguation;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$disambiguation = disambiguation;
    _resultData['disambiguation'] = l$disambiguation;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$disambiguation = disambiguation;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$disambiguation, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageEdit$performers ||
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
    final l$disambiguation = disambiguation;
    final lOther$disambiguation = other.disambiguation;
    if (l$disambiguation != lOther$disambiguation) {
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

extension UtilityExtension$Fragment$ImageEdit$performers
    on Fragment$ImageEdit$performers {
  CopyWith$Fragment$ImageEdit$performers<Fragment$ImageEdit$performers>
  get copyWith => CopyWith$Fragment$ImageEdit$performers(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageEdit$performers<TRes> {
  factory CopyWith$Fragment$ImageEdit$performers(
    Fragment$ImageEdit$performers instance,
    TRes Function(Fragment$ImageEdit$performers) then,
  ) = _CopyWithImpl$Fragment$ImageEdit$performers;

  factory CopyWith$Fragment$ImageEdit$performers.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageEdit$performers;

  TRes call({
    String? id,
    String? name,
    String? disambiguation,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$ImageEdit$performers<TRes>
    implements CopyWith$Fragment$ImageEdit$performers<TRes> {
  _CopyWithImpl$Fragment$ImageEdit$performers(this._instance, this._then);

  final Fragment$ImageEdit$performers _instance;

  final TRes Function(Fragment$ImageEdit$performers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? disambiguation = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageEdit$performers(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      disambiguation: disambiguation == _undefined
          ? _instance.disambiguation
          : (disambiguation as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ImageEdit$performers<TRes>
    implements CopyWith$Fragment$ImageEdit$performers<TRes> {
  _CopyWithStubImpl$Fragment$ImageEdit$performers(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? disambiguation,
    String? $__typename,
  }) => _res;
}

class Fragment$ImageEdit$tags {
  Fragment$ImageEdit$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$ImageEdit$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageEdit$tags(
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
    if (other is! Fragment$ImageEdit$tags || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$ImageEdit$tags on Fragment$ImageEdit$tags {
  CopyWith$Fragment$ImageEdit$tags<Fragment$ImageEdit$tags> get copyWith =>
      CopyWith$Fragment$ImageEdit$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageEdit$tags<TRes> {
  factory CopyWith$Fragment$ImageEdit$tags(
    Fragment$ImageEdit$tags instance,
    TRes Function(Fragment$ImageEdit$tags) then,
  ) = _CopyWithImpl$Fragment$ImageEdit$tags;

  factory CopyWith$Fragment$ImageEdit$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageEdit$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageEdit$tags<TRes>
    implements CopyWith$Fragment$ImageEdit$tags<TRes> {
  _CopyWithImpl$Fragment$ImageEdit$tags(this._instance, this._then);

  final Fragment$ImageEdit$tags _instance;

  final TRes Function(Fragment$ImageEdit$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageEdit$tags(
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

class _CopyWithStubImpl$Fragment$ImageEdit$tags<TRes>
    implements CopyWith$Fragment$ImageEdit$tags<TRes> {
  _CopyWithStubImpl$Fragment$ImageEdit$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$ImageEdit$galleries {
  Fragment$ImageEdit$galleries({
    required this.id,
    this.title,
    required this.files,
    this.folder,
    this.$__typename = 'Gallery',
  });

  factory Fragment$ImageEdit$galleries.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$files = json['files'];
    final l$folder = json['folder'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageEdit$galleries(
      id: (l$id as String),
      title: (l$title as String?),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$ImageEdit$galleries$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      folder: l$folder == null
          ? null
          : Fragment$ImageEdit$galleries$folder.fromJson(
              (l$folder as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final List<Fragment$ImageEdit$galleries$files> files;

  final Fragment$ImageEdit$galleries$folder? folder;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$folder = folder;
    _resultData['folder'] = l$folder?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$files = files;
    final l$folder = folder;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      Object.hashAll(l$files.map((v) => v)),
      l$folder,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageEdit$galleries ||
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
    final l$folder = folder;
    final lOther$folder = other.folder;
    if (l$folder != lOther$folder) {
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

extension UtilityExtension$Fragment$ImageEdit$galleries
    on Fragment$ImageEdit$galleries {
  CopyWith$Fragment$ImageEdit$galleries<Fragment$ImageEdit$galleries>
  get copyWith => CopyWith$Fragment$ImageEdit$galleries(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageEdit$galleries<TRes> {
  factory CopyWith$Fragment$ImageEdit$galleries(
    Fragment$ImageEdit$galleries instance,
    TRes Function(Fragment$ImageEdit$galleries) then,
  ) = _CopyWithImpl$Fragment$ImageEdit$galleries;

  factory CopyWith$Fragment$ImageEdit$galleries.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageEdit$galleries;

  TRes call({
    String? id,
    String? title,
    List<Fragment$ImageEdit$galleries$files>? files,
    Fragment$ImageEdit$galleries$folder? folder,
    String? $__typename,
  });
  TRes files(
    Iterable<Fragment$ImageEdit$galleries$files> Function(
      Iterable<
        CopyWith$Fragment$ImageEdit$galleries$files<
          Fragment$ImageEdit$galleries$files
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$ImageEdit$galleries$folder<TRes> get folder;
}

class _CopyWithImpl$Fragment$ImageEdit$galleries<TRes>
    implements CopyWith$Fragment$ImageEdit$galleries<TRes> {
  _CopyWithImpl$Fragment$ImageEdit$galleries(this._instance, this._then);

  final Fragment$ImageEdit$galleries _instance;

  final TRes Function(Fragment$ImageEdit$galleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? files = _undefined,
    Object? folder = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageEdit$galleries(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$ImageEdit$galleries$files>),
      folder: folder == _undefined
          ? _instance.folder
          : (folder as Fragment$ImageEdit$galleries$folder?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes files(
    Iterable<Fragment$ImageEdit$galleries$files> Function(
      Iterable<
        CopyWith$Fragment$ImageEdit$galleries$files<
          Fragment$ImageEdit$galleries$files
        >
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$ImageEdit$galleries$files(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$ImageEdit$galleries$folder<TRes> get folder {
    final local$folder = _instance.folder;
    return local$folder == null
        ? CopyWith$Fragment$ImageEdit$galleries$folder.stub(_then(_instance))
        : CopyWith$Fragment$ImageEdit$galleries$folder(
            local$folder,
            (e) => call(folder: e),
          );
  }
}

class _CopyWithStubImpl$Fragment$ImageEdit$galleries<TRes>
    implements CopyWith$Fragment$ImageEdit$galleries<TRes> {
  _CopyWithStubImpl$Fragment$ImageEdit$galleries(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    List<Fragment$ImageEdit$galleries$files>? files,
    Fragment$ImageEdit$galleries$folder? folder,
    String? $__typename,
  }) => _res;

  files(_fn) => _res;

  CopyWith$Fragment$ImageEdit$galleries$folder<TRes> get folder =>
      CopyWith$Fragment$ImageEdit$galleries$folder.stub(_res);
}

class Fragment$ImageEdit$galleries$files {
  Fragment$ImageEdit$galleries$files({
    required this.basename,
    this.$__typename = 'GalleryFile',
  });

  factory Fragment$ImageEdit$galleries$files.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$basename = json['basename'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageEdit$galleries$files(
      basename: (l$basename as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String basename;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$basename = basename;
    final l$$__typename = $__typename;
    return Object.hashAll([l$basename, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageEdit$galleries$files ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$basename = basename;
    final lOther$basename = other.basename;
    if (l$basename != lOther$basename) {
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

extension UtilityExtension$Fragment$ImageEdit$galleries$files
    on Fragment$ImageEdit$galleries$files {
  CopyWith$Fragment$ImageEdit$galleries$files<
    Fragment$ImageEdit$galleries$files
  >
  get copyWith => CopyWith$Fragment$ImageEdit$galleries$files(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageEdit$galleries$files<TRes> {
  factory CopyWith$Fragment$ImageEdit$galleries$files(
    Fragment$ImageEdit$galleries$files instance,
    TRes Function(Fragment$ImageEdit$galleries$files) then,
  ) = _CopyWithImpl$Fragment$ImageEdit$galleries$files;

  factory CopyWith$Fragment$ImageEdit$galleries$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageEdit$galleries$files;

  TRes call({String? basename, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageEdit$galleries$files<TRes>
    implements CopyWith$Fragment$ImageEdit$galleries$files<TRes> {
  _CopyWithImpl$Fragment$ImageEdit$galleries$files(this._instance, this._then);

  final Fragment$ImageEdit$galleries$files _instance;

  final TRes Function(Fragment$ImageEdit$galleries$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? basename = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageEdit$galleries$files(
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ImageEdit$galleries$files<TRes>
    implements CopyWith$Fragment$ImageEdit$galleries$files<TRes> {
  _CopyWithStubImpl$Fragment$ImageEdit$galleries$files(this._res);

  TRes _res;

  call({String? basename, String? $__typename}) => _res;
}

class Fragment$ImageEdit$galleries$folder {
  Fragment$ImageEdit$galleries$folder({
    required this.path,
    this.$__typename = 'Folder',
  });

  factory Fragment$ImageEdit$galleries$folder.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageEdit$galleries$folder(
      path: (l$path as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$path = path;
    _resultData['path'] = l$path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$path = path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageEdit$galleries$folder ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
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

extension UtilityExtension$Fragment$ImageEdit$galleries$folder
    on Fragment$ImageEdit$galleries$folder {
  CopyWith$Fragment$ImageEdit$galleries$folder<
    Fragment$ImageEdit$galleries$folder
  >
  get copyWith => CopyWith$Fragment$ImageEdit$galleries$folder(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageEdit$galleries$folder<TRes> {
  factory CopyWith$Fragment$ImageEdit$galleries$folder(
    Fragment$ImageEdit$galleries$folder instance,
    TRes Function(Fragment$ImageEdit$galleries$folder) then,
  ) = _CopyWithImpl$Fragment$ImageEdit$galleries$folder;

  factory CopyWith$Fragment$ImageEdit$galleries$folder.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageEdit$galleries$folder;

  TRes call({String? path, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageEdit$galleries$folder<TRes>
    implements CopyWith$Fragment$ImageEdit$galleries$folder<TRes> {
  _CopyWithImpl$Fragment$ImageEdit$galleries$folder(this._instance, this._then);

  final Fragment$ImageEdit$galleries$folder _instance;

  final TRes Function(Fragment$ImageEdit$galleries$folder) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$ImageEdit$galleries$folder(
          path: path == _undefined || path == null
              ? _instance.path
              : (path as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$ImageEdit$galleries$folder<TRes>
    implements CopyWith$Fragment$ImageEdit$galleries$folder<TRes> {
  _CopyWithStubImpl$Fragment$ImageEdit$galleries$folder(this._res);

  TRes _res;

  call({String? path, String? $__typename}) => _res;
}

class Fragment$ImageEdit$visual_files {
  Fragment$ImageEdit$visual_files({required this.$__typename});

  factory Fragment$ImageEdit$visual_files.fromJson(Map<String, dynamic> json) {
    switch (json["__typename"] as String) {
      case "ImageFile":
        return Fragment$ImageEdit$visual_files$$ImageFile.fromJson(json);

      case "VideoFile":
        return Fragment$ImageEdit$visual_files$$VideoFile.fromJson(json);

      default:
        final l$$__typename = json['__typename'];
        return Fragment$ImageEdit$visual_files(
          $__typename: (l$$__typename as String),
        );
    }
  }

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$$__typename = $__typename;
    return Object.hashAll([l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageEdit$visual_files ||
        runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$ImageEdit$visual_files
    on Fragment$ImageEdit$visual_files {
  CopyWith$Fragment$ImageEdit$visual_files<Fragment$ImageEdit$visual_files>
  get copyWith => CopyWith$Fragment$ImageEdit$visual_files(this, (i) => i);

  _T when<_T>({
    required _T Function(Fragment$ImageEdit$visual_files$$ImageFile) imageFile,
    required _T Function(Fragment$ImageEdit$visual_files$$VideoFile) videoFile,
    required _T Function() orElse,
  }) {
    switch ($__typename) {
      case "ImageFile":
        return imageFile(this as Fragment$ImageEdit$visual_files$$ImageFile);

      case "VideoFile":
        return videoFile(this as Fragment$ImageEdit$visual_files$$VideoFile);

      default:
        return orElse();
    }
  }

  _T maybeWhen<_T>({
    _T Function(Fragment$ImageEdit$visual_files$$ImageFile)? imageFile,
    _T Function(Fragment$ImageEdit$visual_files$$VideoFile)? videoFile,
    required _T Function() orElse,
  }) {
    switch ($__typename) {
      case "ImageFile":
        if (imageFile != null) {
          return imageFile(this as Fragment$ImageEdit$visual_files$$ImageFile);
        } else {
          return orElse();
        }

      case "VideoFile":
        if (videoFile != null) {
          return videoFile(this as Fragment$ImageEdit$visual_files$$VideoFile);
        } else {
          return orElse();
        }

      default:
        return orElse();
    }
  }
}

abstract class CopyWith$Fragment$ImageEdit$visual_files<TRes> {
  factory CopyWith$Fragment$ImageEdit$visual_files(
    Fragment$ImageEdit$visual_files instance,
    TRes Function(Fragment$ImageEdit$visual_files) then,
  ) = _CopyWithImpl$Fragment$ImageEdit$visual_files;

  factory CopyWith$Fragment$ImageEdit$visual_files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageEdit$visual_files;

  TRes call({String? $__typename});
}

class _CopyWithImpl$Fragment$ImageEdit$visual_files<TRes>
    implements CopyWith$Fragment$ImageEdit$visual_files<TRes> {
  _CopyWithImpl$Fragment$ImageEdit$visual_files(this._instance, this._then);

  final Fragment$ImageEdit$visual_files _instance;

  final TRes Function(Fragment$ImageEdit$visual_files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? $__typename = _undefined}) => _then(
    Fragment$ImageEdit$visual_files(
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ImageEdit$visual_files<TRes>
    implements CopyWith$Fragment$ImageEdit$visual_files<TRes> {
  _CopyWithStubImpl$Fragment$ImageEdit$visual_files(this._res);

  TRes _res;

  call({String? $__typename}) => _res;
}

class Fragment$ImageEdit$visual_files$$ImageFile
    implements Fragment$ImageEdit$visual_files {
  Fragment$ImageEdit$visual_files$$ImageFile({
    required this.path,
    this.$__typename = 'ImageFile',
  });

  factory Fragment$ImageEdit$visual_files$$ImageFile.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageEdit$visual_files$$ImageFile(
      path: (l$path as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$path = path;
    _resultData['path'] = l$path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$path = path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageEdit$visual_files$$ImageFile ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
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

extension UtilityExtension$Fragment$ImageEdit$visual_files$$ImageFile
    on Fragment$ImageEdit$visual_files$$ImageFile {
  CopyWith$Fragment$ImageEdit$visual_files$$ImageFile<
    Fragment$ImageEdit$visual_files$$ImageFile
  >
  get copyWith =>
      CopyWith$Fragment$ImageEdit$visual_files$$ImageFile(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageEdit$visual_files$$ImageFile<TRes> {
  factory CopyWith$Fragment$ImageEdit$visual_files$$ImageFile(
    Fragment$ImageEdit$visual_files$$ImageFile instance,
    TRes Function(Fragment$ImageEdit$visual_files$$ImageFile) then,
  ) = _CopyWithImpl$Fragment$ImageEdit$visual_files$$ImageFile;

  factory CopyWith$Fragment$ImageEdit$visual_files$$ImageFile.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageEdit$visual_files$$ImageFile;

  TRes call({String? path, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageEdit$visual_files$$ImageFile<TRes>
    implements CopyWith$Fragment$ImageEdit$visual_files$$ImageFile<TRes> {
  _CopyWithImpl$Fragment$ImageEdit$visual_files$$ImageFile(
    this._instance,
    this._then,
  );

  final Fragment$ImageEdit$visual_files$$ImageFile _instance;

  final TRes Function(Fragment$ImageEdit$visual_files$$ImageFile) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$ImageEdit$visual_files$$ImageFile(
          path: path == _undefined || path == null
              ? _instance.path
              : (path as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$ImageEdit$visual_files$$ImageFile<TRes>
    implements CopyWith$Fragment$ImageEdit$visual_files$$ImageFile<TRes> {
  _CopyWithStubImpl$Fragment$ImageEdit$visual_files$$ImageFile(this._res);

  TRes _res;

  call({String? path, String? $__typename}) => _res;
}

class Fragment$ImageEdit$visual_files$$VideoFile
    implements Fragment$ImageEdit$visual_files {
  Fragment$ImageEdit$visual_files$$VideoFile({
    required this.path,
    this.$__typename = 'VideoFile',
  });

  factory Fragment$ImageEdit$visual_files$$VideoFile.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageEdit$visual_files$$VideoFile(
      path: (l$path as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$path = path;
    _resultData['path'] = l$path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$path = path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageEdit$visual_files$$VideoFile ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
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

extension UtilityExtension$Fragment$ImageEdit$visual_files$$VideoFile
    on Fragment$ImageEdit$visual_files$$VideoFile {
  CopyWith$Fragment$ImageEdit$visual_files$$VideoFile<
    Fragment$ImageEdit$visual_files$$VideoFile
  >
  get copyWith =>
      CopyWith$Fragment$ImageEdit$visual_files$$VideoFile(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageEdit$visual_files$$VideoFile<TRes> {
  factory CopyWith$Fragment$ImageEdit$visual_files$$VideoFile(
    Fragment$ImageEdit$visual_files$$VideoFile instance,
    TRes Function(Fragment$ImageEdit$visual_files$$VideoFile) then,
  ) = _CopyWithImpl$Fragment$ImageEdit$visual_files$$VideoFile;

  factory CopyWith$Fragment$ImageEdit$visual_files$$VideoFile.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageEdit$visual_files$$VideoFile;

  TRes call({String? path, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageEdit$visual_files$$VideoFile<TRes>
    implements CopyWith$Fragment$ImageEdit$visual_files$$VideoFile<TRes> {
  _CopyWithImpl$Fragment$ImageEdit$visual_files$$VideoFile(
    this._instance,
    this._then,
  );

  final Fragment$ImageEdit$visual_files$$VideoFile _instance;

  final TRes Function(Fragment$ImageEdit$visual_files$$VideoFile) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$ImageEdit$visual_files$$VideoFile(
          path: path == _undefined || path == null
              ? _instance.path
              : (path as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$ImageEdit$visual_files$$VideoFile<TRes>
    implements CopyWith$Fragment$ImageEdit$visual_files$$VideoFile<TRes> {
  _CopyWithStubImpl$Fragment$ImageEdit$visual_files$$VideoFile(this._res);

  TRes _res;

  call({String? path, String? $__typename}) => _res;
}

class Fragment$MarkerEdit {
  Fragment$MarkerEdit({
    required this.id,
    required this.title,
    required this.seconds,
    this.end_seconds,
    required this.primary_tag,
    required this.tags,
    required this.scene,
    this.$__typename = 'SceneMarker',
  });

  factory Fragment$MarkerEdit.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$seconds = json['seconds'];
    final l$end_seconds = json['end_seconds'];
    final l$primary_tag = json['primary_tag'];
    final l$tags = json['tags'];
    final l$scene = json['scene'];
    final l$$__typename = json['__typename'];
    return Fragment$MarkerEdit(
      id: (l$id as String),
      title: (l$title as String),
      seconds: (l$seconds as num).toDouble(),
      end_seconds: (l$end_seconds as num?)?.toDouble(),
      primary_tag: Fragment$MarkerEdit$primary_tag.fromJson(
        (l$primary_tag as Map<String, dynamic>),
      ),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) =>
                Fragment$MarkerEdit$tags.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      scene: Fragment$MarkerEdit$scene.fromJson(
        (l$scene as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String title;

  final double seconds;

  final double? end_seconds;

  final Fragment$MarkerEdit$primary_tag primary_tag;

  final List<Fragment$MarkerEdit$tags> tags;

  final Fragment$MarkerEdit$scene scene;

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
    final l$primary_tag = primary_tag;
    final l$tags = tags;
    final l$scene = scene;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$seconds,
      l$end_seconds,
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
    if (other is! Fragment$MarkerEdit || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$MarkerEdit on Fragment$MarkerEdit {
  CopyWith$Fragment$MarkerEdit<Fragment$MarkerEdit> get copyWith =>
      CopyWith$Fragment$MarkerEdit(this, (i) => i);
}

abstract class CopyWith$Fragment$MarkerEdit<TRes> {
  factory CopyWith$Fragment$MarkerEdit(
    Fragment$MarkerEdit instance,
    TRes Function(Fragment$MarkerEdit) then,
  ) = _CopyWithImpl$Fragment$MarkerEdit;

  factory CopyWith$Fragment$MarkerEdit.stub(TRes res) =
      _CopyWithStubImpl$Fragment$MarkerEdit;

  TRes call({
    String? id,
    String? title,
    double? seconds,
    double? end_seconds,
    Fragment$MarkerEdit$primary_tag? primary_tag,
    List<Fragment$MarkerEdit$tags>? tags,
    Fragment$MarkerEdit$scene? scene,
    String? $__typename,
  });
  CopyWith$Fragment$MarkerEdit$primary_tag<TRes> get primary_tag;
  TRes tags(
    Iterable<Fragment$MarkerEdit$tags> Function(
      Iterable<CopyWith$Fragment$MarkerEdit$tags<Fragment$MarkerEdit$tags>>,
    )
    _fn,
  );
  CopyWith$Fragment$MarkerEdit$scene<TRes> get scene;
}

class _CopyWithImpl$Fragment$MarkerEdit<TRes>
    implements CopyWith$Fragment$MarkerEdit<TRes> {
  _CopyWithImpl$Fragment$MarkerEdit(this._instance, this._then);

  final Fragment$MarkerEdit _instance;

  final TRes Function(Fragment$MarkerEdit) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? seconds = _undefined,
    Object? end_seconds = _undefined,
    Object? primary_tag = _undefined,
    Object? tags = _undefined,
    Object? scene = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$MarkerEdit(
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
      primary_tag: primary_tag == _undefined || primary_tag == null
          ? _instance.primary_tag
          : (primary_tag as Fragment$MarkerEdit$primary_tag),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$MarkerEdit$tags>),
      scene: scene == _undefined || scene == null
          ? _instance.scene
          : (scene as Fragment$MarkerEdit$scene),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$MarkerEdit$primary_tag<TRes> get primary_tag {
    final local$primary_tag = _instance.primary_tag;
    return CopyWith$Fragment$MarkerEdit$primary_tag(
      local$primary_tag,
      (e) => call(primary_tag: e),
    );
  }

  TRes tags(
    Iterable<Fragment$MarkerEdit$tags> Function(
      Iterable<CopyWith$Fragment$MarkerEdit$tags<Fragment$MarkerEdit$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map((e) => CopyWith$Fragment$MarkerEdit$tags(e, (i) => i)),
    ).toList(),
  );

  CopyWith$Fragment$MarkerEdit$scene<TRes> get scene {
    final local$scene = _instance.scene;
    return CopyWith$Fragment$MarkerEdit$scene(
      local$scene,
      (e) => call(scene: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$MarkerEdit<TRes>
    implements CopyWith$Fragment$MarkerEdit<TRes> {
  _CopyWithStubImpl$Fragment$MarkerEdit(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    double? seconds,
    double? end_seconds,
    Fragment$MarkerEdit$primary_tag? primary_tag,
    List<Fragment$MarkerEdit$tags>? tags,
    Fragment$MarkerEdit$scene? scene,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$MarkerEdit$primary_tag<TRes> get primary_tag =>
      CopyWith$Fragment$MarkerEdit$primary_tag.stub(_res);

  tags(_fn) => _res;

  CopyWith$Fragment$MarkerEdit$scene<TRes> get scene =>
      CopyWith$Fragment$MarkerEdit$scene.stub(_res);
}

const fragmentDefinitionMarkerEdit = FragmentDefinitionNode(
  name: NameNode(value: 'MarkerEdit'),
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
const documentNodeFragmentMarkerEdit = DocumentNode(
  definitions: [fragmentDefinitionMarkerEdit],
);

extension ClientExtension$Fragment$MarkerEdit on graphql.GraphQLClient {
  void writeFragment$MarkerEdit({
    required Fragment$MarkerEdit data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'MarkerEdit',
        document: documentNodeFragmentMarkerEdit,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$MarkerEdit? readFragment$MarkerEdit({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'MarkerEdit',
          document: documentNodeFragmentMarkerEdit,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$MarkerEdit.fromJson(result);
  }
}

class Fragment$MarkerEdit$primary_tag {
  Fragment$MarkerEdit$primary_tag({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$MarkerEdit$primary_tag.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$MarkerEdit$primary_tag(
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
    if (other is! Fragment$MarkerEdit$primary_tag ||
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

extension UtilityExtension$Fragment$MarkerEdit$primary_tag
    on Fragment$MarkerEdit$primary_tag {
  CopyWith$Fragment$MarkerEdit$primary_tag<Fragment$MarkerEdit$primary_tag>
  get copyWith => CopyWith$Fragment$MarkerEdit$primary_tag(this, (i) => i);
}

abstract class CopyWith$Fragment$MarkerEdit$primary_tag<TRes> {
  factory CopyWith$Fragment$MarkerEdit$primary_tag(
    Fragment$MarkerEdit$primary_tag instance,
    TRes Function(Fragment$MarkerEdit$primary_tag) then,
  ) = _CopyWithImpl$Fragment$MarkerEdit$primary_tag;

  factory CopyWith$Fragment$MarkerEdit$primary_tag.stub(TRes res) =
      _CopyWithStubImpl$Fragment$MarkerEdit$primary_tag;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$MarkerEdit$primary_tag<TRes>
    implements CopyWith$Fragment$MarkerEdit$primary_tag<TRes> {
  _CopyWithImpl$Fragment$MarkerEdit$primary_tag(this._instance, this._then);

  final Fragment$MarkerEdit$primary_tag _instance;

  final TRes Function(Fragment$MarkerEdit$primary_tag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$MarkerEdit$primary_tag(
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

class _CopyWithStubImpl$Fragment$MarkerEdit$primary_tag<TRes>
    implements CopyWith$Fragment$MarkerEdit$primary_tag<TRes> {
  _CopyWithStubImpl$Fragment$MarkerEdit$primary_tag(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$MarkerEdit$tags {
  Fragment$MarkerEdit$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$MarkerEdit$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$MarkerEdit$tags(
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
    if (other is! Fragment$MarkerEdit$tags ||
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

extension UtilityExtension$Fragment$MarkerEdit$tags
    on Fragment$MarkerEdit$tags {
  CopyWith$Fragment$MarkerEdit$tags<Fragment$MarkerEdit$tags> get copyWith =>
      CopyWith$Fragment$MarkerEdit$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$MarkerEdit$tags<TRes> {
  factory CopyWith$Fragment$MarkerEdit$tags(
    Fragment$MarkerEdit$tags instance,
    TRes Function(Fragment$MarkerEdit$tags) then,
  ) = _CopyWithImpl$Fragment$MarkerEdit$tags;

  factory CopyWith$Fragment$MarkerEdit$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$MarkerEdit$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$MarkerEdit$tags<TRes>
    implements CopyWith$Fragment$MarkerEdit$tags<TRes> {
  _CopyWithImpl$Fragment$MarkerEdit$tags(this._instance, this._then);

  final Fragment$MarkerEdit$tags _instance;

  final TRes Function(Fragment$MarkerEdit$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$MarkerEdit$tags(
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

class _CopyWithStubImpl$Fragment$MarkerEdit$tags<TRes>
    implements CopyWith$Fragment$MarkerEdit$tags<TRes> {
  _CopyWithStubImpl$Fragment$MarkerEdit$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$MarkerEdit$scene {
  Fragment$MarkerEdit$scene({
    required this.id,
    this.title,
    required this.files,
    this.$__typename = 'Scene',
  });

  factory Fragment$MarkerEdit$scene.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$files = json['files'];
    final l$$__typename = json['__typename'];
    return Fragment$MarkerEdit$scene(
      id: (l$id as String),
      title: (l$title as String?),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$MarkerEdit$scene$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final List<Fragment$MarkerEdit$scene$files> files;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$files = files;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      Object.hashAll(l$files.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$MarkerEdit$scene ||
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$MarkerEdit$scene
    on Fragment$MarkerEdit$scene {
  CopyWith$Fragment$MarkerEdit$scene<Fragment$MarkerEdit$scene> get copyWith =>
      CopyWith$Fragment$MarkerEdit$scene(this, (i) => i);
}

abstract class CopyWith$Fragment$MarkerEdit$scene<TRes> {
  factory CopyWith$Fragment$MarkerEdit$scene(
    Fragment$MarkerEdit$scene instance,
    TRes Function(Fragment$MarkerEdit$scene) then,
  ) = _CopyWithImpl$Fragment$MarkerEdit$scene;

  factory CopyWith$Fragment$MarkerEdit$scene.stub(TRes res) =
      _CopyWithStubImpl$Fragment$MarkerEdit$scene;

  TRes call({
    String? id,
    String? title,
    List<Fragment$MarkerEdit$scene$files>? files,
    String? $__typename,
  });
  TRes files(
    Iterable<Fragment$MarkerEdit$scene$files> Function(
      Iterable<
        CopyWith$Fragment$MarkerEdit$scene$files<
          Fragment$MarkerEdit$scene$files
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$MarkerEdit$scene<TRes>
    implements CopyWith$Fragment$MarkerEdit$scene<TRes> {
  _CopyWithImpl$Fragment$MarkerEdit$scene(this._instance, this._then);

  final Fragment$MarkerEdit$scene _instance;

  final TRes Function(Fragment$MarkerEdit$scene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? files = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$MarkerEdit$scene(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$MarkerEdit$scene$files>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes files(
    Iterable<Fragment$MarkerEdit$scene$files> Function(
      Iterable<
        CopyWith$Fragment$MarkerEdit$scene$files<
          Fragment$MarkerEdit$scene$files
        >
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$MarkerEdit$scene$files(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$MarkerEdit$scene<TRes>
    implements CopyWith$Fragment$MarkerEdit$scene<TRes> {
  _CopyWithStubImpl$Fragment$MarkerEdit$scene(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    List<Fragment$MarkerEdit$scene$files>? files,
    String? $__typename,
  }) => _res;

  files(_fn) => _res;
}

class Fragment$MarkerEdit$scene$files {
  Fragment$MarkerEdit$scene$files({
    required this.basename,
    required this.duration,
    this.$__typename = 'VideoFile',
  });

  factory Fragment$MarkerEdit$scene$files.fromJson(Map<String, dynamic> json) {
    final l$basename = json['basename'];
    final l$duration = json['duration'];
    final l$$__typename = json['__typename'];
    return Fragment$MarkerEdit$scene$files(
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
    if (other is! Fragment$MarkerEdit$scene$files ||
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

extension UtilityExtension$Fragment$MarkerEdit$scene$files
    on Fragment$MarkerEdit$scene$files {
  CopyWith$Fragment$MarkerEdit$scene$files<Fragment$MarkerEdit$scene$files>
  get copyWith => CopyWith$Fragment$MarkerEdit$scene$files(this, (i) => i);
}

abstract class CopyWith$Fragment$MarkerEdit$scene$files<TRes> {
  factory CopyWith$Fragment$MarkerEdit$scene$files(
    Fragment$MarkerEdit$scene$files instance,
    TRes Function(Fragment$MarkerEdit$scene$files) then,
  ) = _CopyWithImpl$Fragment$MarkerEdit$scene$files;

  factory CopyWith$Fragment$MarkerEdit$scene$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$MarkerEdit$scene$files;

  TRes call({String? basename, double? duration, String? $__typename});
}

class _CopyWithImpl$Fragment$MarkerEdit$scene$files<TRes>
    implements CopyWith$Fragment$MarkerEdit$scene$files<TRes> {
  _CopyWithImpl$Fragment$MarkerEdit$scene$files(this._instance, this._then);

  final Fragment$MarkerEdit$scene$files _instance;

  final TRes Function(Fragment$MarkerEdit$scene$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? basename = _undefined,
    Object? duration = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$MarkerEdit$scene$files(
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

class _CopyWithStubImpl$Fragment$MarkerEdit$scene$files<TRes>
    implements CopyWith$Fragment$MarkerEdit$scene$files<TRes> {
  _CopyWithStubImpl$Fragment$MarkerEdit$scene$files(this._res);

  TRes _res;

  call({String? basename, double? duration, String? $__typename}) => _res;
}

class Variables$Query$EditFindScene {
  factory Variables$Query$EditFindScene({required String id}) =>
      Variables$Query$EditFindScene._({r'id': id});

  Variables$Query$EditFindScene._(this._$data);

  factory Variables$Query$EditFindScene.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$EditFindScene._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$EditFindScene<Variables$Query$EditFindScene>
  get copyWith => CopyWith$Variables$Query$EditFindScene(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$EditFindScene ||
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

abstract class CopyWith$Variables$Query$EditFindScene<TRes> {
  factory CopyWith$Variables$Query$EditFindScene(
    Variables$Query$EditFindScene instance,
    TRes Function(Variables$Query$EditFindScene) then,
  ) = _CopyWithImpl$Variables$Query$EditFindScene;

  factory CopyWith$Variables$Query$EditFindScene.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$EditFindScene;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$EditFindScene<TRes>
    implements CopyWith$Variables$Query$EditFindScene<TRes> {
  _CopyWithImpl$Variables$Query$EditFindScene(this._instance, this._then);

  final Variables$Query$EditFindScene _instance;

  final TRes Function(Variables$Query$EditFindScene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$EditFindScene._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$EditFindScene<TRes>
    implements CopyWith$Variables$Query$EditFindScene<TRes> {
  _CopyWithStubImpl$Variables$Query$EditFindScene(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$EditFindScene {
  Query$EditFindScene({this.findScene, this.$__typename = 'Query'});

  factory Query$EditFindScene.fromJson(Map<String, dynamic> json) {
    final l$findScene = json['findScene'];
    final l$$__typename = json['__typename'];
    return Query$EditFindScene(
      findScene: l$findScene == null
          ? null
          : Fragment$SceneEdit.fromJson((l$findScene as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$SceneEdit? findScene;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findScene = findScene;
    _resultData['findScene'] = l$findScene?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findScene = findScene;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findScene, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$EditFindScene || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findScene = findScene;
    final lOther$findScene = other.findScene;
    if (l$findScene != lOther$findScene) {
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

extension UtilityExtension$Query$EditFindScene on Query$EditFindScene {
  CopyWith$Query$EditFindScene<Query$EditFindScene> get copyWith =>
      CopyWith$Query$EditFindScene(this, (i) => i);
}

abstract class CopyWith$Query$EditFindScene<TRes> {
  factory CopyWith$Query$EditFindScene(
    Query$EditFindScene instance,
    TRes Function(Query$EditFindScene) then,
  ) = _CopyWithImpl$Query$EditFindScene;

  factory CopyWith$Query$EditFindScene.stub(TRes res) =
      _CopyWithStubImpl$Query$EditFindScene;

  TRes call({Fragment$SceneEdit? findScene, String? $__typename});
  CopyWith$Fragment$SceneEdit<TRes> get findScene;
}

class _CopyWithImpl$Query$EditFindScene<TRes>
    implements CopyWith$Query$EditFindScene<TRes> {
  _CopyWithImpl$Query$EditFindScene(this._instance, this._then);

  final Query$EditFindScene _instance;

  final TRes Function(Query$EditFindScene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScene = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditFindScene(
      findScene: findScene == _undefined
          ? _instance.findScene
          : (findScene as Fragment$SceneEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SceneEdit<TRes> get findScene {
    final local$findScene = _instance.findScene;
    return local$findScene == null
        ? CopyWith$Fragment$SceneEdit.stub(_then(_instance))
        : CopyWith$Fragment$SceneEdit(
            local$findScene,
            (e) => call(findScene: e),
          );
  }
}

class _CopyWithStubImpl$Query$EditFindScene<TRes>
    implements CopyWith$Query$EditFindScene<TRes> {
  _CopyWithStubImpl$Query$EditFindScene(this._res);

  TRes _res;

  call({Fragment$SceneEdit? findScene, String? $__typename}) => _res;

  CopyWith$Fragment$SceneEdit<TRes> get findScene =>
      CopyWith$Fragment$SceneEdit.stub(_res);
}

const documentNodeQueryEditFindScene = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'EditFindScene'),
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
            name: NameNode(value: 'findScene'),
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
                  name: NameNode(value: 'SceneEdit'),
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
    fragmentDefinitionSceneEdit,
    fragmentDefinitionEditStashId,
  ],
);
Query$EditFindScene _parserFn$Query$EditFindScene(Map<String, dynamic> data) =>
    Query$EditFindScene.fromJson(data);
typedef OnQueryComplete$Query$EditFindScene = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$EditFindScene?,
);

class Options$Query$EditFindScene
    extends graphql.QueryOptions<Query$EditFindScene> {
  Options$Query$EditFindScene({
    String? operationName,
    required Variables$Query$EditFindScene variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindScene? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$EditFindScene? onComplete,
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
                 data == null ? null : _parserFn$Query$EditFindScene(data),
               ),
         onError: onError,
         document: documentNodeQueryEditFindScene,
         parserFn: _parserFn$Query$EditFindScene,
       );

  final OnQueryComplete$Query$EditFindScene? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$EditFindScene
    extends graphql.WatchQueryOptions<Query$EditFindScene> {
  WatchOptions$Query$EditFindScene({
    String? operationName,
    required Variables$Query$EditFindScene variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindScene? typedOptimisticResult,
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
         document: documentNodeQueryEditFindScene,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$EditFindScene,
       );
}

class FetchMoreOptions$Query$EditFindScene extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$EditFindScene({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$EditFindScene variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryEditFindScene,
       );
}

extension ClientExtension$Query$EditFindScene on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$EditFindScene>> query$EditFindScene(
    Options$Query$EditFindScene options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$EditFindScene> watchQuery$EditFindScene(
    WatchOptions$Query$EditFindScene options,
  ) => this.watchQuery(options);

  void writeQuery$EditFindScene({
    required Query$EditFindScene data,
    required Variables$Query$EditFindScene variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryEditFindScene),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$EditFindScene? readQuery$EditFindScene({
    required Variables$Query$EditFindScene variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryEditFindScene),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$EditFindScene.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$EditFindScene> useQuery$EditFindScene(
  Options$Query$EditFindScene options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$EditFindScene> useWatchQuery$EditFindScene(
  WatchOptions$Query$EditFindScene options,
) => graphql_flutter.useWatchQuery(options);

class Query$EditFindScene$Widget
    extends graphql_flutter.Query<Query$EditFindScene> {
  Query$EditFindScene$Widget({
    widgets.Key? key,
    required Options$Query$EditFindScene options,
    required graphql_flutter.QueryBuilder<Query$EditFindScene> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$EditFindPerformer {
  factory Variables$Query$EditFindPerformer({required String id}) =>
      Variables$Query$EditFindPerformer._({r'id': id});

  Variables$Query$EditFindPerformer._(this._$data);

  factory Variables$Query$EditFindPerformer.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$EditFindPerformer._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$EditFindPerformer<Variables$Query$EditFindPerformer>
  get copyWith => CopyWith$Variables$Query$EditFindPerformer(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$EditFindPerformer ||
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

abstract class CopyWith$Variables$Query$EditFindPerformer<TRes> {
  factory CopyWith$Variables$Query$EditFindPerformer(
    Variables$Query$EditFindPerformer instance,
    TRes Function(Variables$Query$EditFindPerformer) then,
  ) = _CopyWithImpl$Variables$Query$EditFindPerformer;

  factory CopyWith$Variables$Query$EditFindPerformer.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$EditFindPerformer;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$EditFindPerformer<TRes>
    implements CopyWith$Variables$Query$EditFindPerformer<TRes> {
  _CopyWithImpl$Variables$Query$EditFindPerformer(this._instance, this._then);

  final Variables$Query$EditFindPerformer _instance;

  final TRes Function(Variables$Query$EditFindPerformer) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$EditFindPerformer._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$EditFindPerformer<TRes>
    implements CopyWith$Variables$Query$EditFindPerformer<TRes> {
  _CopyWithStubImpl$Variables$Query$EditFindPerformer(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$EditFindPerformer {
  Query$EditFindPerformer({this.findPerformer, this.$__typename = 'Query'});

  factory Query$EditFindPerformer.fromJson(Map<String, dynamic> json) {
    final l$findPerformer = json['findPerformer'];
    final l$$__typename = json['__typename'];
    return Query$EditFindPerformer(
      findPerformer: l$findPerformer == null
          ? null
          : Fragment$PerformerEdit.fromJson(
              (l$findPerformer as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$PerformerEdit? findPerformer;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findPerformer = findPerformer;
    _resultData['findPerformer'] = l$findPerformer?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findPerformer = findPerformer;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findPerformer, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$EditFindPerformer || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findPerformer = findPerformer;
    final lOther$findPerformer = other.findPerformer;
    if (l$findPerformer != lOther$findPerformer) {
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

extension UtilityExtension$Query$EditFindPerformer on Query$EditFindPerformer {
  CopyWith$Query$EditFindPerformer<Query$EditFindPerformer> get copyWith =>
      CopyWith$Query$EditFindPerformer(this, (i) => i);
}

abstract class CopyWith$Query$EditFindPerformer<TRes> {
  factory CopyWith$Query$EditFindPerformer(
    Query$EditFindPerformer instance,
    TRes Function(Query$EditFindPerformer) then,
  ) = _CopyWithImpl$Query$EditFindPerformer;

  factory CopyWith$Query$EditFindPerformer.stub(TRes res) =
      _CopyWithStubImpl$Query$EditFindPerformer;

  TRes call({Fragment$PerformerEdit? findPerformer, String? $__typename});
  CopyWith$Fragment$PerformerEdit<TRes> get findPerformer;
}

class _CopyWithImpl$Query$EditFindPerformer<TRes>
    implements CopyWith$Query$EditFindPerformer<TRes> {
  _CopyWithImpl$Query$EditFindPerformer(this._instance, this._then);

  final Query$EditFindPerformer _instance;

  final TRes Function(Query$EditFindPerformer) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findPerformer = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditFindPerformer(
      findPerformer: findPerformer == _undefined
          ? _instance.findPerformer
          : (findPerformer as Fragment$PerformerEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$PerformerEdit<TRes> get findPerformer {
    final local$findPerformer = _instance.findPerformer;
    return local$findPerformer == null
        ? CopyWith$Fragment$PerformerEdit.stub(_then(_instance))
        : CopyWith$Fragment$PerformerEdit(
            local$findPerformer,
            (e) => call(findPerformer: e),
          );
  }
}

class _CopyWithStubImpl$Query$EditFindPerformer<TRes>
    implements CopyWith$Query$EditFindPerformer<TRes> {
  _CopyWithStubImpl$Query$EditFindPerformer(this._res);

  TRes _res;

  call({Fragment$PerformerEdit? findPerformer, String? $__typename}) => _res;

  CopyWith$Fragment$PerformerEdit<TRes> get findPerformer =>
      CopyWith$Fragment$PerformerEdit.stub(_res);
}

const documentNodeQueryEditFindPerformer = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'EditFindPerformer'),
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
            name: NameNode(value: 'findPerformer'),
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
                  name: NameNode(value: 'PerformerEdit'),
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
    fragmentDefinitionPerformerEdit,
    fragmentDefinitionEditStashId,
  ],
);
Query$EditFindPerformer _parserFn$Query$EditFindPerformer(
  Map<String, dynamic> data,
) => Query$EditFindPerformer.fromJson(data);
typedef OnQueryComplete$Query$EditFindPerformer = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$EditFindPerformer?,
);

class Options$Query$EditFindPerformer
    extends graphql.QueryOptions<Query$EditFindPerformer> {
  Options$Query$EditFindPerformer({
    String? operationName,
    required Variables$Query$EditFindPerformer variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindPerformer? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$EditFindPerformer? onComplete,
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
                 data == null ? null : _parserFn$Query$EditFindPerformer(data),
               ),
         onError: onError,
         document: documentNodeQueryEditFindPerformer,
         parserFn: _parserFn$Query$EditFindPerformer,
       );

  final OnQueryComplete$Query$EditFindPerformer? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$EditFindPerformer
    extends graphql.WatchQueryOptions<Query$EditFindPerformer> {
  WatchOptions$Query$EditFindPerformer({
    String? operationName,
    required Variables$Query$EditFindPerformer variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindPerformer? typedOptimisticResult,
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
         document: documentNodeQueryEditFindPerformer,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$EditFindPerformer,
       );
}

class FetchMoreOptions$Query$EditFindPerformer
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$EditFindPerformer({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$EditFindPerformer variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryEditFindPerformer,
       );
}

extension ClientExtension$Query$EditFindPerformer on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$EditFindPerformer>> query$EditFindPerformer(
    Options$Query$EditFindPerformer options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$EditFindPerformer> watchQuery$EditFindPerformer(
    WatchOptions$Query$EditFindPerformer options,
  ) => this.watchQuery(options);

  void writeQuery$EditFindPerformer({
    required Query$EditFindPerformer data,
    required Variables$Query$EditFindPerformer variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryEditFindPerformer,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$EditFindPerformer? readQuery$EditFindPerformer({
    required Variables$Query$EditFindPerformer variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryEditFindPerformer,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$EditFindPerformer.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$EditFindPerformer>
useQuery$EditFindPerformer(Options$Query$EditFindPerformer options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$EditFindPerformer>
useWatchQuery$EditFindPerformer(WatchOptions$Query$EditFindPerformer options) =>
    graphql_flutter.useWatchQuery(options);

class Query$EditFindPerformer$Widget
    extends graphql_flutter.Query<Query$EditFindPerformer> {
  Query$EditFindPerformer$Widget({
    widgets.Key? key,
    required Options$Query$EditFindPerformer options,
    required graphql_flutter.QueryBuilder<Query$EditFindPerformer> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$EditFindStudio {
  factory Variables$Query$EditFindStudio({required String id}) =>
      Variables$Query$EditFindStudio._({r'id': id});

  Variables$Query$EditFindStudio._(this._$data);

  factory Variables$Query$EditFindStudio.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$EditFindStudio._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$EditFindStudio<Variables$Query$EditFindStudio>
  get copyWith => CopyWith$Variables$Query$EditFindStudio(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$EditFindStudio ||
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

abstract class CopyWith$Variables$Query$EditFindStudio<TRes> {
  factory CopyWith$Variables$Query$EditFindStudio(
    Variables$Query$EditFindStudio instance,
    TRes Function(Variables$Query$EditFindStudio) then,
  ) = _CopyWithImpl$Variables$Query$EditFindStudio;

  factory CopyWith$Variables$Query$EditFindStudio.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$EditFindStudio;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$EditFindStudio<TRes>
    implements CopyWith$Variables$Query$EditFindStudio<TRes> {
  _CopyWithImpl$Variables$Query$EditFindStudio(this._instance, this._then);

  final Variables$Query$EditFindStudio _instance;

  final TRes Function(Variables$Query$EditFindStudio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$EditFindStudio._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$EditFindStudio<TRes>
    implements CopyWith$Variables$Query$EditFindStudio<TRes> {
  _CopyWithStubImpl$Variables$Query$EditFindStudio(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$EditFindStudio {
  Query$EditFindStudio({this.findStudio, this.$__typename = 'Query'});

  factory Query$EditFindStudio.fromJson(Map<String, dynamic> json) {
    final l$findStudio = json['findStudio'];
    final l$$__typename = json['__typename'];
    return Query$EditFindStudio(
      findStudio: l$findStudio == null
          ? null
          : Fragment$StudioEdit.fromJson(
              (l$findStudio as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$StudioEdit? findStudio;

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
    if (other is! Query$EditFindStudio || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$EditFindStudio on Query$EditFindStudio {
  CopyWith$Query$EditFindStudio<Query$EditFindStudio> get copyWith =>
      CopyWith$Query$EditFindStudio(this, (i) => i);
}

abstract class CopyWith$Query$EditFindStudio<TRes> {
  factory CopyWith$Query$EditFindStudio(
    Query$EditFindStudio instance,
    TRes Function(Query$EditFindStudio) then,
  ) = _CopyWithImpl$Query$EditFindStudio;

  factory CopyWith$Query$EditFindStudio.stub(TRes res) =
      _CopyWithStubImpl$Query$EditFindStudio;

  TRes call({Fragment$StudioEdit? findStudio, String? $__typename});
  CopyWith$Fragment$StudioEdit<TRes> get findStudio;
}

class _CopyWithImpl$Query$EditFindStudio<TRes>
    implements CopyWith$Query$EditFindStudio<TRes> {
  _CopyWithImpl$Query$EditFindStudio(this._instance, this._then);

  final Query$EditFindStudio _instance;

  final TRes Function(Query$EditFindStudio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findStudio = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditFindStudio(
      findStudio: findStudio == _undefined
          ? _instance.findStudio
          : (findStudio as Fragment$StudioEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$StudioEdit<TRes> get findStudio {
    final local$findStudio = _instance.findStudio;
    return local$findStudio == null
        ? CopyWith$Fragment$StudioEdit.stub(_then(_instance))
        : CopyWith$Fragment$StudioEdit(
            local$findStudio,
            (e) => call(findStudio: e),
          );
  }
}

class _CopyWithStubImpl$Query$EditFindStudio<TRes>
    implements CopyWith$Query$EditFindStudio<TRes> {
  _CopyWithStubImpl$Query$EditFindStudio(this._res);

  TRes _res;

  call({Fragment$StudioEdit? findStudio, String? $__typename}) => _res;

  CopyWith$Fragment$StudioEdit<TRes> get findStudio =>
      CopyWith$Fragment$StudioEdit.stub(_res);
}

const documentNodeQueryEditFindStudio = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'EditFindStudio'),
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
                  name: NameNode(value: 'StudioEdit'),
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
    fragmentDefinitionStudioEdit,
    fragmentDefinitionEditStashId,
  ],
);
Query$EditFindStudio _parserFn$Query$EditFindStudio(
  Map<String, dynamic> data,
) => Query$EditFindStudio.fromJson(data);
typedef OnQueryComplete$Query$EditFindStudio = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$EditFindStudio?,
);

class Options$Query$EditFindStudio
    extends graphql.QueryOptions<Query$EditFindStudio> {
  Options$Query$EditFindStudio({
    String? operationName,
    required Variables$Query$EditFindStudio variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindStudio? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$EditFindStudio? onComplete,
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
                 data == null ? null : _parserFn$Query$EditFindStudio(data),
               ),
         onError: onError,
         document: documentNodeQueryEditFindStudio,
         parserFn: _parserFn$Query$EditFindStudio,
       );

  final OnQueryComplete$Query$EditFindStudio? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$EditFindStudio
    extends graphql.WatchQueryOptions<Query$EditFindStudio> {
  WatchOptions$Query$EditFindStudio({
    String? operationName,
    required Variables$Query$EditFindStudio variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindStudio? typedOptimisticResult,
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
         document: documentNodeQueryEditFindStudio,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$EditFindStudio,
       );
}

class FetchMoreOptions$Query$EditFindStudio extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$EditFindStudio({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$EditFindStudio variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryEditFindStudio,
       );
}

extension ClientExtension$Query$EditFindStudio on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$EditFindStudio>> query$EditFindStudio(
    Options$Query$EditFindStudio options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$EditFindStudio> watchQuery$EditFindStudio(
    WatchOptions$Query$EditFindStudio options,
  ) => this.watchQuery(options);

  void writeQuery$EditFindStudio({
    required Query$EditFindStudio data,
    required Variables$Query$EditFindStudio variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryEditFindStudio),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$EditFindStudio? readQuery$EditFindStudio({
    required Variables$Query$EditFindStudio variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryEditFindStudio),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$EditFindStudio.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$EditFindStudio> useQuery$EditFindStudio(
  Options$Query$EditFindStudio options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$EditFindStudio> useWatchQuery$EditFindStudio(
  WatchOptions$Query$EditFindStudio options,
) => graphql_flutter.useWatchQuery(options);

class Query$EditFindStudio$Widget
    extends graphql_flutter.Query<Query$EditFindStudio> {
  Query$EditFindStudio$Widget({
    widgets.Key? key,
    required Options$Query$EditFindStudio options,
    required graphql_flutter.QueryBuilder<Query$EditFindStudio> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$EditFindTag {
  factory Variables$Query$EditFindTag({required String id}) =>
      Variables$Query$EditFindTag._({r'id': id});

  Variables$Query$EditFindTag._(this._$data);

  factory Variables$Query$EditFindTag.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$EditFindTag._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$EditFindTag<Variables$Query$EditFindTag>
  get copyWith => CopyWith$Variables$Query$EditFindTag(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$EditFindTag ||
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

abstract class CopyWith$Variables$Query$EditFindTag<TRes> {
  factory CopyWith$Variables$Query$EditFindTag(
    Variables$Query$EditFindTag instance,
    TRes Function(Variables$Query$EditFindTag) then,
  ) = _CopyWithImpl$Variables$Query$EditFindTag;

  factory CopyWith$Variables$Query$EditFindTag.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$EditFindTag;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$EditFindTag<TRes>
    implements CopyWith$Variables$Query$EditFindTag<TRes> {
  _CopyWithImpl$Variables$Query$EditFindTag(this._instance, this._then);

  final Variables$Query$EditFindTag _instance;

  final TRes Function(Variables$Query$EditFindTag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$EditFindTag._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$EditFindTag<TRes>
    implements CopyWith$Variables$Query$EditFindTag<TRes> {
  _CopyWithStubImpl$Variables$Query$EditFindTag(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$EditFindTag {
  Query$EditFindTag({this.findTag, this.$__typename = 'Query'});

  factory Query$EditFindTag.fromJson(Map<String, dynamic> json) {
    final l$findTag = json['findTag'];
    final l$$__typename = json['__typename'];
    return Query$EditFindTag(
      findTag: l$findTag == null
          ? null
          : Fragment$TagEdit.fromJson((l$findTag as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$TagEdit? findTag;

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
    if (other is! Query$EditFindTag || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$EditFindTag on Query$EditFindTag {
  CopyWith$Query$EditFindTag<Query$EditFindTag> get copyWith =>
      CopyWith$Query$EditFindTag(this, (i) => i);
}

abstract class CopyWith$Query$EditFindTag<TRes> {
  factory CopyWith$Query$EditFindTag(
    Query$EditFindTag instance,
    TRes Function(Query$EditFindTag) then,
  ) = _CopyWithImpl$Query$EditFindTag;

  factory CopyWith$Query$EditFindTag.stub(TRes res) =
      _CopyWithStubImpl$Query$EditFindTag;

  TRes call({Fragment$TagEdit? findTag, String? $__typename});
  CopyWith$Fragment$TagEdit<TRes> get findTag;
}

class _CopyWithImpl$Query$EditFindTag<TRes>
    implements CopyWith$Query$EditFindTag<TRes> {
  _CopyWithImpl$Query$EditFindTag(this._instance, this._then);

  final Query$EditFindTag _instance;

  final TRes Function(Query$EditFindTag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? findTag = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$EditFindTag(
          findTag: findTag == _undefined
              ? _instance.findTag
              : (findTag as Fragment$TagEdit?),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Fragment$TagEdit<TRes> get findTag {
    final local$findTag = _instance.findTag;
    return local$findTag == null
        ? CopyWith$Fragment$TagEdit.stub(_then(_instance))
        : CopyWith$Fragment$TagEdit(local$findTag, (e) => call(findTag: e));
  }
}

class _CopyWithStubImpl$Query$EditFindTag<TRes>
    implements CopyWith$Query$EditFindTag<TRes> {
  _CopyWithStubImpl$Query$EditFindTag(this._res);

  TRes _res;

  call({Fragment$TagEdit? findTag, String? $__typename}) => _res;

  CopyWith$Fragment$TagEdit<TRes> get findTag =>
      CopyWith$Fragment$TagEdit.stub(_res);
}

const documentNodeQueryEditFindTag = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'EditFindTag'),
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
                  name: NameNode(value: 'TagEdit'),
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
    fragmentDefinitionTagEdit,
    fragmentDefinitionEditStashId,
  ],
);
Query$EditFindTag _parserFn$Query$EditFindTag(Map<String, dynamic> data) =>
    Query$EditFindTag.fromJson(data);
typedef OnQueryComplete$Query$EditFindTag = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$EditFindTag?,
);

class Options$Query$EditFindTag
    extends graphql.QueryOptions<Query$EditFindTag> {
  Options$Query$EditFindTag({
    String? operationName,
    required Variables$Query$EditFindTag variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindTag? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$EditFindTag? onComplete,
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
                 data == null ? null : _parserFn$Query$EditFindTag(data),
               ),
         onError: onError,
         document: documentNodeQueryEditFindTag,
         parserFn: _parserFn$Query$EditFindTag,
       );

  final OnQueryComplete$Query$EditFindTag? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$EditFindTag
    extends graphql.WatchQueryOptions<Query$EditFindTag> {
  WatchOptions$Query$EditFindTag({
    String? operationName,
    required Variables$Query$EditFindTag variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindTag? typedOptimisticResult,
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
         document: documentNodeQueryEditFindTag,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$EditFindTag,
       );
}

class FetchMoreOptions$Query$EditFindTag extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$EditFindTag({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$EditFindTag variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryEditFindTag,
       );
}

extension ClientExtension$Query$EditFindTag on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$EditFindTag>> query$EditFindTag(
    Options$Query$EditFindTag options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$EditFindTag> watchQuery$EditFindTag(
    WatchOptions$Query$EditFindTag options,
  ) => this.watchQuery(options);

  void writeQuery$EditFindTag({
    required Query$EditFindTag data,
    required Variables$Query$EditFindTag variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryEditFindTag),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$EditFindTag? readQuery$EditFindTag({
    required Variables$Query$EditFindTag variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryEditFindTag),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$EditFindTag.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$EditFindTag> useQuery$EditFindTag(
  Options$Query$EditFindTag options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$EditFindTag> useWatchQuery$EditFindTag(
  WatchOptions$Query$EditFindTag options,
) => graphql_flutter.useWatchQuery(options);

class Query$EditFindTag$Widget
    extends graphql_flutter.Query<Query$EditFindTag> {
  Query$EditFindTag$Widget({
    widgets.Key? key,
    required Options$Query$EditFindTag options,
    required graphql_flutter.QueryBuilder<Query$EditFindTag> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$EditFindGroup {
  factory Variables$Query$EditFindGroup({required String id}) =>
      Variables$Query$EditFindGroup._({r'id': id});

  Variables$Query$EditFindGroup._(this._$data);

  factory Variables$Query$EditFindGroup.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$EditFindGroup._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$EditFindGroup<Variables$Query$EditFindGroup>
  get copyWith => CopyWith$Variables$Query$EditFindGroup(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$EditFindGroup ||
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

abstract class CopyWith$Variables$Query$EditFindGroup<TRes> {
  factory CopyWith$Variables$Query$EditFindGroup(
    Variables$Query$EditFindGroup instance,
    TRes Function(Variables$Query$EditFindGroup) then,
  ) = _CopyWithImpl$Variables$Query$EditFindGroup;

  factory CopyWith$Variables$Query$EditFindGroup.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$EditFindGroup;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$EditFindGroup<TRes>
    implements CopyWith$Variables$Query$EditFindGroup<TRes> {
  _CopyWithImpl$Variables$Query$EditFindGroup(this._instance, this._then);

  final Variables$Query$EditFindGroup _instance;

  final TRes Function(Variables$Query$EditFindGroup) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$EditFindGroup._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$EditFindGroup<TRes>
    implements CopyWith$Variables$Query$EditFindGroup<TRes> {
  _CopyWithStubImpl$Variables$Query$EditFindGroup(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$EditFindGroup {
  Query$EditFindGroup({this.findGroup, this.$__typename = 'Query'});

  factory Query$EditFindGroup.fromJson(Map<String, dynamic> json) {
    final l$findGroup = json['findGroup'];
    final l$$__typename = json['__typename'];
    return Query$EditFindGroup(
      findGroup: l$findGroup == null
          ? null
          : Fragment$GroupEdit.fromJson((l$findGroup as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$GroupEdit? findGroup;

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
    if (other is! Query$EditFindGroup || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$EditFindGroup on Query$EditFindGroup {
  CopyWith$Query$EditFindGroup<Query$EditFindGroup> get copyWith =>
      CopyWith$Query$EditFindGroup(this, (i) => i);
}

abstract class CopyWith$Query$EditFindGroup<TRes> {
  factory CopyWith$Query$EditFindGroup(
    Query$EditFindGroup instance,
    TRes Function(Query$EditFindGroup) then,
  ) = _CopyWithImpl$Query$EditFindGroup;

  factory CopyWith$Query$EditFindGroup.stub(TRes res) =
      _CopyWithStubImpl$Query$EditFindGroup;

  TRes call({Fragment$GroupEdit? findGroup, String? $__typename});
  CopyWith$Fragment$GroupEdit<TRes> get findGroup;
}

class _CopyWithImpl$Query$EditFindGroup<TRes>
    implements CopyWith$Query$EditFindGroup<TRes> {
  _CopyWithImpl$Query$EditFindGroup(this._instance, this._then);

  final Query$EditFindGroup _instance;

  final TRes Function(Query$EditFindGroup) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGroup = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditFindGroup(
      findGroup: findGroup == _undefined
          ? _instance.findGroup
          : (findGroup as Fragment$GroupEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GroupEdit<TRes> get findGroup {
    final local$findGroup = _instance.findGroup;
    return local$findGroup == null
        ? CopyWith$Fragment$GroupEdit.stub(_then(_instance))
        : CopyWith$Fragment$GroupEdit(
            local$findGroup,
            (e) => call(findGroup: e),
          );
  }
}

class _CopyWithStubImpl$Query$EditFindGroup<TRes>
    implements CopyWith$Query$EditFindGroup<TRes> {
  _CopyWithStubImpl$Query$EditFindGroup(this._res);

  TRes _res;

  call({Fragment$GroupEdit? findGroup, String? $__typename}) => _res;

  CopyWith$Fragment$GroupEdit<TRes> get findGroup =>
      CopyWith$Fragment$GroupEdit.stub(_res);
}

const documentNodeQueryEditFindGroup = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'EditFindGroup'),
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
                  name: NameNode(value: 'GroupEdit'),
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
    fragmentDefinitionGroupEdit,
  ],
);
Query$EditFindGroup _parserFn$Query$EditFindGroup(Map<String, dynamic> data) =>
    Query$EditFindGroup.fromJson(data);
typedef OnQueryComplete$Query$EditFindGroup = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$EditFindGroup?,
);

class Options$Query$EditFindGroup
    extends graphql.QueryOptions<Query$EditFindGroup> {
  Options$Query$EditFindGroup({
    String? operationName,
    required Variables$Query$EditFindGroup variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindGroup? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$EditFindGroup? onComplete,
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
                 data == null ? null : _parserFn$Query$EditFindGroup(data),
               ),
         onError: onError,
         document: documentNodeQueryEditFindGroup,
         parserFn: _parserFn$Query$EditFindGroup,
       );

  final OnQueryComplete$Query$EditFindGroup? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$EditFindGroup
    extends graphql.WatchQueryOptions<Query$EditFindGroup> {
  WatchOptions$Query$EditFindGroup({
    String? operationName,
    required Variables$Query$EditFindGroup variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindGroup? typedOptimisticResult,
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
         document: documentNodeQueryEditFindGroup,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$EditFindGroup,
       );
}

class FetchMoreOptions$Query$EditFindGroup extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$EditFindGroup({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$EditFindGroup variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryEditFindGroup,
       );
}

extension ClientExtension$Query$EditFindGroup on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$EditFindGroup>> query$EditFindGroup(
    Options$Query$EditFindGroup options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$EditFindGroup> watchQuery$EditFindGroup(
    WatchOptions$Query$EditFindGroup options,
  ) => this.watchQuery(options);

  void writeQuery$EditFindGroup({
    required Query$EditFindGroup data,
    required Variables$Query$EditFindGroup variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryEditFindGroup),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$EditFindGroup? readQuery$EditFindGroup({
    required Variables$Query$EditFindGroup variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryEditFindGroup),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$EditFindGroup.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$EditFindGroup> useQuery$EditFindGroup(
  Options$Query$EditFindGroup options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$EditFindGroup> useWatchQuery$EditFindGroup(
  WatchOptions$Query$EditFindGroup options,
) => graphql_flutter.useWatchQuery(options);

class Query$EditFindGroup$Widget
    extends graphql_flutter.Query<Query$EditFindGroup> {
  Query$EditFindGroup$Widget({
    widgets.Key? key,
    required Options$Query$EditFindGroup options,
    required graphql_flutter.QueryBuilder<Query$EditFindGroup> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$EditFindGallery {
  factory Variables$Query$EditFindGallery({required String id}) =>
      Variables$Query$EditFindGallery._({r'id': id});

  Variables$Query$EditFindGallery._(this._$data);

  factory Variables$Query$EditFindGallery.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$EditFindGallery._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$EditFindGallery<Variables$Query$EditFindGallery>
  get copyWith => CopyWith$Variables$Query$EditFindGallery(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$EditFindGallery ||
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

abstract class CopyWith$Variables$Query$EditFindGallery<TRes> {
  factory CopyWith$Variables$Query$EditFindGallery(
    Variables$Query$EditFindGallery instance,
    TRes Function(Variables$Query$EditFindGallery) then,
  ) = _CopyWithImpl$Variables$Query$EditFindGallery;

  factory CopyWith$Variables$Query$EditFindGallery.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$EditFindGallery;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$EditFindGallery<TRes>
    implements CopyWith$Variables$Query$EditFindGallery<TRes> {
  _CopyWithImpl$Variables$Query$EditFindGallery(this._instance, this._then);

  final Variables$Query$EditFindGallery _instance;

  final TRes Function(Variables$Query$EditFindGallery) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$EditFindGallery._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$EditFindGallery<TRes>
    implements CopyWith$Variables$Query$EditFindGallery<TRes> {
  _CopyWithStubImpl$Variables$Query$EditFindGallery(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$EditFindGallery {
  Query$EditFindGallery({this.findGallery, this.$__typename = 'Query'});

  factory Query$EditFindGallery.fromJson(Map<String, dynamic> json) {
    final l$findGallery = json['findGallery'];
    final l$$__typename = json['__typename'];
    return Query$EditFindGallery(
      findGallery: l$findGallery == null
          ? null
          : Fragment$GalleryEdit.fromJson(
              (l$findGallery as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$GalleryEdit? findGallery;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGallery = findGallery;
    _resultData['findGallery'] = l$findGallery?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGallery = findGallery;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGallery, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$EditFindGallery || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGallery = findGallery;
    final lOther$findGallery = other.findGallery;
    if (l$findGallery != lOther$findGallery) {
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

extension UtilityExtension$Query$EditFindGallery on Query$EditFindGallery {
  CopyWith$Query$EditFindGallery<Query$EditFindGallery> get copyWith =>
      CopyWith$Query$EditFindGallery(this, (i) => i);
}

abstract class CopyWith$Query$EditFindGallery<TRes> {
  factory CopyWith$Query$EditFindGallery(
    Query$EditFindGallery instance,
    TRes Function(Query$EditFindGallery) then,
  ) = _CopyWithImpl$Query$EditFindGallery;

  factory CopyWith$Query$EditFindGallery.stub(TRes res) =
      _CopyWithStubImpl$Query$EditFindGallery;

  TRes call({Fragment$GalleryEdit? findGallery, String? $__typename});
  CopyWith$Fragment$GalleryEdit<TRes> get findGallery;
}

class _CopyWithImpl$Query$EditFindGallery<TRes>
    implements CopyWith$Query$EditFindGallery<TRes> {
  _CopyWithImpl$Query$EditFindGallery(this._instance, this._then);

  final Query$EditFindGallery _instance;

  final TRes Function(Query$EditFindGallery) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGallery = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditFindGallery(
      findGallery: findGallery == _undefined
          ? _instance.findGallery
          : (findGallery as Fragment$GalleryEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GalleryEdit<TRes> get findGallery {
    final local$findGallery = _instance.findGallery;
    return local$findGallery == null
        ? CopyWith$Fragment$GalleryEdit.stub(_then(_instance))
        : CopyWith$Fragment$GalleryEdit(
            local$findGallery,
            (e) => call(findGallery: e),
          );
  }
}

class _CopyWithStubImpl$Query$EditFindGallery<TRes>
    implements CopyWith$Query$EditFindGallery<TRes> {
  _CopyWithStubImpl$Query$EditFindGallery(this._res);

  TRes _res;

  call({Fragment$GalleryEdit? findGallery, String? $__typename}) => _res;

  CopyWith$Fragment$GalleryEdit<TRes> get findGallery =>
      CopyWith$Fragment$GalleryEdit.stub(_res);
}

const documentNodeQueryEditFindGallery = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'EditFindGallery'),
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
            name: NameNode(value: 'findGallery'),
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
                  name: NameNode(value: 'GalleryEdit'),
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
    fragmentDefinitionGalleryEdit,
  ],
);
Query$EditFindGallery _parserFn$Query$EditFindGallery(
  Map<String, dynamic> data,
) => Query$EditFindGallery.fromJson(data);
typedef OnQueryComplete$Query$EditFindGallery = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$EditFindGallery?,
);

class Options$Query$EditFindGallery
    extends graphql.QueryOptions<Query$EditFindGallery> {
  Options$Query$EditFindGallery({
    String? operationName,
    required Variables$Query$EditFindGallery variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindGallery? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$EditFindGallery? onComplete,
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
                 data == null ? null : _parserFn$Query$EditFindGallery(data),
               ),
         onError: onError,
         document: documentNodeQueryEditFindGallery,
         parserFn: _parserFn$Query$EditFindGallery,
       );

  final OnQueryComplete$Query$EditFindGallery? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$EditFindGallery
    extends graphql.WatchQueryOptions<Query$EditFindGallery> {
  WatchOptions$Query$EditFindGallery({
    String? operationName,
    required Variables$Query$EditFindGallery variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindGallery? typedOptimisticResult,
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
         document: documentNodeQueryEditFindGallery,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$EditFindGallery,
       );
}

class FetchMoreOptions$Query$EditFindGallery extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$EditFindGallery({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$EditFindGallery variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryEditFindGallery,
       );
}

extension ClientExtension$Query$EditFindGallery on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$EditFindGallery>> query$EditFindGallery(
    Options$Query$EditFindGallery options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$EditFindGallery> watchQuery$EditFindGallery(
    WatchOptions$Query$EditFindGallery options,
  ) => this.watchQuery(options);

  void writeQuery$EditFindGallery({
    required Query$EditFindGallery data,
    required Variables$Query$EditFindGallery variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryEditFindGallery),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$EditFindGallery? readQuery$EditFindGallery({
    required Variables$Query$EditFindGallery variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryEditFindGallery,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$EditFindGallery.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$EditFindGallery> useQuery$EditFindGallery(
  Options$Query$EditFindGallery options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$EditFindGallery> useWatchQuery$EditFindGallery(
  WatchOptions$Query$EditFindGallery options,
) => graphql_flutter.useWatchQuery(options);

class Query$EditFindGallery$Widget
    extends graphql_flutter.Query<Query$EditFindGallery> {
  Query$EditFindGallery$Widget({
    widgets.Key? key,
    required Options$Query$EditFindGallery options,
    required graphql_flutter.QueryBuilder<Query$EditFindGallery> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$EditFindImage {
  factory Variables$Query$EditFindImage({required String id}) =>
      Variables$Query$EditFindImage._({r'id': id});

  Variables$Query$EditFindImage._(this._$data);

  factory Variables$Query$EditFindImage.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$EditFindImage._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$EditFindImage<Variables$Query$EditFindImage>
  get copyWith => CopyWith$Variables$Query$EditFindImage(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$EditFindImage ||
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

abstract class CopyWith$Variables$Query$EditFindImage<TRes> {
  factory CopyWith$Variables$Query$EditFindImage(
    Variables$Query$EditFindImage instance,
    TRes Function(Variables$Query$EditFindImage) then,
  ) = _CopyWithImpl$Variables$Query$EditFindImage;

  factory CopyWith$Variables$Query$EditFindImage.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$EditFindImage;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$EditFindImage<TRes>
    implements CopyWith$Variables$Query$EditFindImage<TRes> {
  _CopyWithImpl$Variables$Query$EditFindImage(this._instance, this._then);

  final Variables$Query$EditFindImage _instance;

  final TRes Function(Variables$Query$EditFindImage) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$EditFindImage._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$EditFindImage<TRes>
    implements CopyWith$Variables$Query$EditFindImage<TRes> {
  _CopyWithStubImpl$Variables$Query$EditFindImage(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$EditFindImage {
  Query$EditFindImage({this.findImage, this.$__typename = 'Query'});

  factory Query$EditFindImage.fromJson(Map<String, dynamic> json) {
    final l$findImage = json['findImage'];
    final l$$__typename = json['__typename'];
    return Query$EditFindImage(
      findImage: l$findImage == null
          ? null
          : Fragment$ImageEdit.fromJson((l$findImage as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$ImageEdit? findImage;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findImage = findImage;
    _resultData['findImage'] = l$findImage?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findImage = findImage;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findImage, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$EditFindImage || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findImage = findImage;
    final lOther$findImage = other.findImage;
    if (l$findImage != lOther$findImage) {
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

extension UtilityExtension$Query$EditFindImage on Query$EditFindImage {
  CopyWith$Query$EditFindImage<Query$EditFindImage> get copyWith =>
      CopyWith$Query$EditFindImage(this, (i) => i);
}

abstract class CopyWith$Query$EditFindImage<TRes> {
  factory CopyWith$Query$EditFindImage(
    Query$EditFindImage instance,
    TRes Function(Query$EditFindImage) then,
  ) = _CopyWithImpl$Query$EditFindImage;

  factory CopyWith$Query$EditFindImage.stub(TRes res) =
      _CopyWithStubImpl$Query$EditFindImage;

  TRes call({Fragment$ImageEdit? findImage, String? $__typename});
  CopyWith$Fragment$ImageEdit<TRes> get findImage;
}

class _CopyWithImpl$Query$EditFindImage<TRes>
    implements CopyWith$Query$EditFindImage<TRes> {
  _CopyWithImpl$Query$EditFindImage(this._instance, this._then);

  final Query$EditFindImage _instance;

  final TRes Function(Query$EditFindImage) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findImage = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditFindImage(
      findImage: findImage == _undefined
          ? _instance.findImage
          : (findImage as Fragment$ImageEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ImageEdit<TRes> get findImage {
    final local$findImage = _instance.findImage;
    return local$findImage == null
        ? CopyWith$Fragment$ImageEdit.stub(_then(_instance))
        : CopyWith$Fragment$ImageEdit(
            local$findImage,
            (e) => call(findImage: e),
          );
  }
}

class _CopyWithStubImpl$Query$EditFindImage<TRes>
    implements CopyWith$Query$EditFindImage<TRes> {
  _CopyWithStubImpl$Query$EditFindImage(this._res);

  TRes _res;

  call({Fragment$ImageEdit? findImage, String? $__typename}) => _res;

  CopyWith$Fragment$ImageEdit<TRes> get findImage =>
      CopyWith$Fragment$ImageEdit.stub(_res);
}

const documentNodeQueryEditFindImage = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'EditFindImage'),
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
            name: NameNode(value: 'findImage'),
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
                  name: NameNode(value: 'ImageEdit'),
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
    fragmentDefinitionImageEdit,
  ],
);
Query$EditFindImage _parserFn$Query$EditFindImage(Map<String, dynamic> data) =>
    Query$EditFindImage.fromJson(data);
typedef OnQueryComplete$Query$EditFindImage = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$EditFindImage?,
);

class Options$Query$EditFindImage
    extends graphql.QueryOptions<Query$EditFindImage> {
  Options$Query$EditFindImage({
    String? operationName,
    required Variables$Query$EditFindImage variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindImage? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$EditFindImage? onComplete,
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
                 data == null ? null : _parserFn$Query$EditFindImage(data),
               ),
         onError: onError,
         document: documentNodeQueryEditFindImage,
         parserFn: _parserFn$Query$EditFindImage,
       );

  final OnQueryComplete$Query$EditFindImage? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$EditFindImage
    extends graphql.WatchQueryOptions<Query$EditFindImage> {
  WatchOptions$Query$EditFindImage({
    String? operationName,
    required Variables$Query$EditFindImage variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindImage? typedOptimisticResult,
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
         document: documentNodeQueryEditFindImage,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$EditFindImage,
       );
}

class FetchMoreOptions$Query$EditFindImage extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$EditFindImage({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$EditFindImage variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryEditFindImage,
       );
}

extension ClientExtension$Query$EditFindImage on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$EditFindImage>> query$EditFindImage(
    Options$Query$EditFindImage options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$EditFindImage> watchQuery$EditFindImage(
    WatchOptions$Query$EditFindImage options,
  ) => this.watchQuery(options);

  void writeQuery$EditFindImage({
    required Query$EditFindImage data,
    required Variables$Query$EditFindImage variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryEditFindImage),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$EditFindImage? readQuery$EditFindImage({
    required Variables$Query$EditFindImage variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryEditFindImage),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$EditFindImage.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$EditFindImage> useQuery$EditFindImage(
  Options$Query$EditFindImage options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$EditFindImage> useWatchQuery$EditFindImage(
  WatchOptions$Query$EditFindImage options,
) => graphql_flutter.useWatchQuery(options);

class Query$EditFindImage$Widget
    extends graphql_flutter.Query<Query$EditFindImage> {
  Query$EditFindImage$Widget({
    widgets.Key? key,
    required Options$Query$EditFindImage options,
    required graphql_flutter.QueryBuilder<Query$EditFindImage> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$EditFindMarker {
  factory Variables$Query$EditFindMarker({List<String>? ids}) =>
      Variables$Query$EditFindMarker._({if (ids != null) r'ids': ids});

  Variables$Query$EditFindMarker._(this._$data);

  factory Variables$Query$EditFindMarker.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$EditFindMarker._(result$data);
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

  CopyWith$Variables$Query$EditFindMarker<Variables$Query$EditFindMarker>
  get copyWith => CopyWith$Variables$Query$EditFindMarker(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$EditFindMarker ||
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

abstract class CopyWith$Variables$Query$EditFindMarker<TRes> {
  factory CopyWith$Variables$Query$EditFindMarker(
    Variables$Query$EditFindMarker instance,
    TRes Function(Variables$Query$EditFindMarker) then,
  ) = _CopyWithImpl$Variables$Query$EditFindMarker;

  factory CopyWith$Variables$Query$EditFindMarker.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$EditFindMarker;

  TRes call({List<String>? ids});
}

class _CopyWithImpl$Variables$Query$EditFindMarker<TRes>
    implements CopyWith$Variables$Query$EditFindMarker<TRes> {
  _CopyWithImpl$Variables$Query$EditFindMarker(this._instance, this._then);

  final Variables$Query$EditFindMarker _instance;

  final TRes Function(Variables$Query$EditFindMarker) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? ids = _undefined}) => _then(
    Variables$Query$EditFindMarker._({
      ..._instance._$data,
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$EditFindMarker<TRes>
    implements CopyWith$Variables$Query$EditFindMarker<TRes> {
  _CopyWithStubImpl$Variables$Query$EditFindMarker(this._res);

  TRes _res;

  call({List<String>? ids}) => _res;
}

class Query$EditFindMarker {
  Query$EditFindMarker({
    required this.findSceneMarkers,
    this.$__typename = 'Query',
  });

  factory Query$EditFindMarker.fromJson(Map<String, dynamic> json) {
    final l$findSceneMarkers = json['findSceneMarkers'];
    final l$$__typename = json['__typename'];
    return Query$EditFindMarker(
      findSceneMarkers: Query$EditFindMarker$findSceneMarkers.fromJson(
        (l$findSceneMarkers as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$EditFindMarker$findSceneMarkers findSceneMarkers;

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
    if (other is! Query$EditFindMarker || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$EditFindMarker on Query$EditFindMarker {
  CopyWith$Query$EditFindMarker<Query$EditFindMarker> get copyWith =>
      CopyWith$Query$EditFindMarker(this, (i) => i);
}

abstract class CopyWith$Query$EditFindMarker<TRes> {
  factory CopyWith$Query$EditFindMarker(
    Query$EditFindMarker instance,
    TRes Function(Query$EditFindMarker) then,
  ) = _CopyWithImpl$Query$EditFindMarker;

  factory CopyWith$Query$EditFindMarker.stub(TRes res) =
      _CopyWithStubImpl$Query$EditFindMarker;

  TRes call({
    Query$EditFindMarker$findSceneMarkers? findSceneMarkers,
    String? $__typename,
  });
  CopyWith$Query$EditFindMarker$findSceneMarkers<TRes> get findSceneMarkers;
}

class _CopyWithImpl$Query$EditFindMarker<TRes>
    implements CopyWith$Query$EditFindMarker<TRes> {
  _CopyWithImpl$Query$EditFindMarker(this._instance, this._then);

  final Query$EditFindMarker _instance;

  final TRes Function(Query$EditFindMarker) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findSceneMarkers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditFindMarker(
      findSceneMarkers:
          findSceneMarkers == _undefined || findSceneMarkers == null
          ? _instance.findSceneMarkers
          : (findSceneMarkers as Query$EditFindMarker$findSceneMarkers),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$EditFindMarker$findSceneMarkers<TRes> get findSceneMarkers {
    final local$findSceneMarkers = _instance.findSceneMarkers;
    return CopyWith$Query$EditFindMarker$findSceneMarkers(
      local$findSceneMarkers,
      (e) => call(findSceneMarkers: e),
    );
  }
}

class _CopyWithStubImpl$Query$EditFindMarker<TRes>
    implements CopyWith$Query$EditFindMarker<TRes> {
  _CopyWithStubImpl$Query$EditFindMarker(this._res);

  TRes _res;

  call({
    Query$EditFindMarker$findSceneMarkers? findSceneMarkers,
    String? $__typename,
  }) => _res;

  CopyWith$Query$EditFindMarker$findSceneMarkers<TRes> get findSceneMarkers =>
      CopyWith$Query$EditFindMarker$findSceneMarkers.stub(_res);
}

const documentNodeQueryEditFindMarker = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'EditFindMarker'),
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
                        name: NameNode(value: 'MarkerEdit'),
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
    fragmentDefinitionMarkerEdit,
  ],
);
Query$EditFindMarker _parserFn$Query$EditFindMarker(
  Map<String, dynamic> data,
) => Query$EditFindMarker.fromJson(data);
typedef OnQueryComplete$Query$EditFindMarker = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$EditFindMarker?,
);

class Options$Query$EditFindMarker
    extends graphql.QueryOptions<Query$EditFindMarker> {
  Options$Query$EditFindMarker({
    String? operationName,
    Variables$Query$EditFindMarker? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindMarker? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$EditFindMarker? onComplete,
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
                 data == null ? null : _parserFn$Query$EditFindMarker(data),
               ),
         onError: onError,
         document: documentNodeQueryEditFindMarker,
         parserFn: _parserFn$Query$EditFindMarker,
       );

  final OnQueryComplete$Query$EditFindMarker? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$EditFindMarker
    extends graphql.WatchQueryOptions<Query$EditFindMarker> {
  WatchOptions$Query$EditFindMarker({
    String? operationName,
    Variables$Query$EditFindMarker? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditFindMarker? typedOptimisticResult,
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
         document: documentNodeQueryEditFindMarker,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$EditFindMarker,
       );
}

class FetchMoreOptions$Query$EditFindMarker extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$EditFindMarker({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$EditFindMarker? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryEditFindMarker,
       );
}

extension ClientExtension$Query$EditFindMarker on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$EditFindMarker>> query$EditFindMarker([
    Options$Query$EditFindMarker? options,
  ]) async => await this.query(options ?? Options$Query$EditFindMarker());

  graphql.ObservableQuery<Query$EditFindMarker> watchQuery$EditFindMarker([
    WatchOptions$Query$EditFindMarker? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$EditFindMarker());

  void writeQuery$EditFindMarker({
    required Query$EditFindMarker data,
    Variables$Query$EditFindMarker? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryEditFindMarker),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$EditFindMarker? readQuery$EditFindMarker({
    Variables$Query$EditFindMarker? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryEditFindMarker),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$EditFindMarker.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$EditFindMarker> useQuery$EditFindMarker([
  Options$Query$EditFindMarker? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$EditFindMarker());
graphql.ObservableQuery<Query$EditFindMarker> useWatchQuery$EditFindMarker([
  WatchOptions$Query$EditFindMarker? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$EditFindMarker(),
);

class Query$EditFindMarker$Widget
    extends graphql_flutter.Query<Query$EditFindMarker> {
  Query$EditFindMarker$Widget({
    widgets.Key? key,
    Options$Query$EditFindMarker? options,
    required graphql_flutter.QueryBuilder<Query$EditFindMarker> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$EditFindMarker(),
         builder: builder,
       );
}

class Query$EditFindMarker$findSceneMarkers {
  Query$EditFindMarker$findSceneMarkers({
    required this.scene_markers,
    this.$__typename = 'FindSceneMarkersResultType',
  });

  factory Query$EditFindMarker$findSceneMarkers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$scene_markers = json['scene_markers'];
    final l$$__typename = json['__typename'];
    return Query$EditFindMarker$findSceneMarkers(
      scene_markers: (l$scene_markers as List<dynamic>)
          .map((e) => Fragment$MarkerEdit.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$MarkerEdit> scene_markers;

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
    if (other is! Query$EditFindMarker$findSceneMarkers ||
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

extension UtilityExtension$Query$EditFindMarker$findSceneMarkers
    on Query$EditFindMarker$findSceneMarkers {
  CopyWith$Query$EditFindMarker$findSceneMarkers<
    Query$EditFindMarker$findSceneMarkers
  >
  get copyWith =>
      CopyWith$Query$EditFindMarker$findSceneMarkers(this, (i) => i);
}

abstract class CopyWith$Query$EditFindMarker$findSceneMarkers<TRes> {
  factory CopyWith$Query$EditFindMarker$findSceneMarkers(
    Query$EditFindMarker$findSceneMarkers instance,
    TRes Function(Query$EditFindMarker$findSceneMarkers) then,
  ) = _CopyWithImpl$Query$EditFindMarker$findSceneMarkers;

  factory CopyWith$Query$EditFindMarker$findSceneMarkers.stub(TRes res) =
      _CopyWithStubImpl$Query$EditFindMarker$findSceneMarkers;

  TRes call({List<Fragment$MarkerEdit>? scene_markers, String? $__typename});
  TRes scene_markers(
    Iterable<Fragment$MarkerEdit> Function(
      Iterable<CopyWith$Fragment$MarkerEdit<Fragment$MarkerEdit>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$EditFindMarker$findSceneMarkers<TRes>
    implements CopyWith$Query$EditFindMarker$findSceneMarkers<TRes> {
  _CopyWithImpl$Query$EditFindMarker$findSceneMarkers(
    this._instance,
    this._then,
  );

  final Query$EditFindMarker$findSceneMarkers _instance;

  final TRes Function(Query$EditFindMarker$findSceneMarkers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scene_markers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditFindMarker$findSceneMarkers(
      scene_markers: scene_markers == _undefined || scene_markers == null
          ? _instance.scene_markers
          : (scene_markers as List<Fragment$MarkerEdit>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scene_markers(
    Iterable<Fragment$MarkerEdit> Function(
      Iterable<CopyWith$Fragment$MarkerEdit<Fragment$MarkerEdit>>,
    )
    _fn,
  ) => call(
    scene_markers: _fn(
      _instance.scene_markers.map(
        (e) => CopyWith$Fragment$MarkerEdit(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$EditFindMarker$findSceneMarkers<TRes>
    implements CopyWith$Query$EditFindMarker$findSceneMarkers<TRes> {
  _CopyWithStubImpl$Query$EditFindMarker$findSceneMarkers(this._res);

  TRes _res;

  call({List<Fragment$MarkerEdit>? scene_markers, String? $__typename}) => _res;

  scene_markers(_fn) => _res;
}

class Variables$Query$EditMarkerScene {
  factory Variables$Query$EditMarkerScene({required String id}) =>
      Variables$Query$EditMarkerScene._({r'id': id});

  Variables$Query$EditMarkerScene._(this._$data);

  factory Variables$Query$EditMarkerScene.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$EditMarkerScene._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$EditMarkerScene<Variables$Query$EditMarkerScene>
  get copyWith => CopyWith$Variables$Query$EditMarkerScene(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$EditMarkerScene ||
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

abstract class CopyWith$Variables$Query$EditMarkerScene<TRes> {
  factory CopyWith$Variables$Query$EditMarkerScene(
    Variables$Query$EditMarkerScene instance,
    TRes Function(Variables$Query$EditMarkerScene) then,
  ) = _CopyWithImpl$Variables$Query$EditMarkerScene;

  factory CopyWith$Variables$Query$EditMarkerScene.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$EditMarkerScene;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$EditMarkerScene<TRes>
    implements CopyWith$Variables$Query$EditMarkerScene<TRes> {
  _CopyWithImpl$Variables$Query$EditMarkerScene(this._instance, this._then);

  final Variables$Query$EditMarkerScene _instance;

  final TRes Function(Variables$Query$EditMarkerScene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$EditMarkerScene._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$EditMarkerScene<TRes>
    implements CopyWith$Variables$Query$EditMarkerScene<TRes> {
  _CopyWithStubImpl$Variables$Query$EditMarkerScene(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$EditMarkerScene {
  Query$EditMarkerScene({this.findScene, this.$__typename = 'Query'});

  factory Query$EditMarkerScene.fromJson(Map<String, dynamic> json) {
    final l$findScene = json['findScene'];
    final l$$__typename = json['__typename'];
    return Query$EditMarkerScene(
      findScene: l$findScene == null
          ? null
          : Query$EditMarkerScene$findScene.fromJson(
              (l$findScene as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$EditMarkerScene$findScene? findScene;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findScene = findScene;
    _resultData['findScene'] = l$findScene?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findScene = findScene;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findScene, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$EditMarkerScene || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findScene = findScene;
    final lOther$findScene = other.findScene;
    if (l$findScene != lOther$findScene) {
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

extension UtilityExtension$Query$EditMarkerScene on Query$EditMarkerScene {
  CopyWith$Query$EditMarkerScene<Query$EditMarkerScene> get copyWith =>
      CopyWith$Query$EditMarkerScene(this, (i) => i);
}

abstract class CopyWith$Query$EditMarkerScene<TRes> {
  factory CopyWith$Query$EditMarkerScene(
    Query$EditMarkerScene instance,
    TRes Function(Query$EditMarkerScene) then,
  ) = _CopyWithImpl$Query$EditMarkerScene;

  factory CopyWith$Query$EditMarkerScene.stub(TRes res) =
      _CopyWithStubImpl$Query$EditMarkerScene;

  TRes call({Query$EditMarkerScene$findScene? findScene, String? $__typename});
  CopyWith$Query$EditMarkerScene$findScene<TRes> get findScene;
}

class _CopyWithImpl$Query$EditMarkerScene<TRes>
    implements CopyWith$Query$EditMarkerScene<TRes> {
  _CopyWithImpl$Query$EditMarkerScene(this._instance, this._then);

  final Query$EditMarkerScene _instance;

  final TRes Function(Query$EditMarkerScene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScene = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditMarkerScene(
      findScene: findScene == _undefined
          ? _instance.findScene
          : (findScene as Query$EditMarkerScene$findScene?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$EditMarkerScene$findScene<TRes> get findScene {
    final local$findScene = _instance.findScene;
    return local$findScene == null
        ? CopyWith$Query$EditMarkerScene$findScene.stub(_then(_instance))
        : CopyWith$Query$EditMarkerScene$findScene(
            local$findScene,
            (e) => call(findScene: e),
          );
  }
}

class _CopyWithStubImpl$Query$EditMarkerScene<TRes>
    implements CopyWith$Query$EditMarkerScene<TRes> {
  _CopyWithStubImpl$Query$EditMarkerScene(this._res);

  TRes _res;

  call({Query$EditMarkerScene$findScene? findScene, String? $__typename}) =>
      _res;

  CopyWith$Query$EditMarkerScene$findScene<TRes> get findScene =>
      CopyWith$Query$EditMarkerScene$findScene.stub(_res);
}

const documentNodeQueryEditMarkerScene = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'EditMarkerScene'),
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
            name: NameNode(value: 'findScene'),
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
Query$EditMarkerScene _parserFn$Query$EditMarkerScene(
  Map<String, dynamic> data,
) => Query$EditMarkerScene.fromJson(data);
typedef OnQueryComplete$Query$EditMarkerScene = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$EditMarkerScene?,
);

class Options$Query$EditMarkerScene
    extends graphql.QueryOptions<Query$EditMarkerScene> {
  Options$Query$EditMarkerScene({
    String? operationName,
    required Variables$Query$EditMarkerScene variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditMarkerScene? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$EditMarkerScene? onComplete,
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
                 data == null ? null : _parserFn$Query$EditMarkerScene(data),
               ),
         onError: onError,
         document: documentNodeQueryEditMarkerScene,
         parserFn: _parserFn$Query$EditMarkerScene,
       );

  final OnQueryComplete$Query$EditMarkerScene? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$EditMarkerScene
    extends graphql.WatchQueryOptions<Query$EditMarkerScene> {
  WatchOptions$Query$EditMarkerScene({
    String? operationName,
    required Variables$Query$EditMarkerScene variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditMarkerScene? typedOptimisticResult,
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
         document: documentNodeQueryEditMarkerScene,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$EditMarkerScene,
       );
}

class FetchMoreOptions$Query$EditMarkerScene extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$EditMarkerScene({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$EditMarkerScene variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryEditMarkerScene,
       );
}

extension ClientExtension$Query$EditMarkerScene on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$EditMarkerScene>> query$EditMarkerScene(
    Options$Query$EditMarkerScene options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$EditMarkerScene> watchQuery$EditMarkerScene(
    WatchOptions$Query$EditMarkerScene options,
  ) => this.watchQuery(options);

  void writeQuery$EditMarkerScene({
    required Query$EditMarkerScene data,
    required Variables$Query$EditMarkerScene variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryEditMarkerScene),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$EditMarkerScene? readQuery$EditMarkerScene({
    required Variables$Query$EditMarkerScene variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryEditMarkerScene,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$EditMarkerScene.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$EditMarkerScene> useQuery$EditMarkerScene(
  Options$Query$EditMarkerScene options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$EditMarkerScene> useWatchQuery$EditMarkerScene(
  WatchOptions$Query$EditMarkerScene options,
) => graphql_flutter.useWatchQuery(options);

class Query$EditMarkerScene$Widget
    extends graphql_flutter.Query<Query$EditMarkerScene> {
  Query$EditMarkerScene$Widget({
    widgets.Key? key,
    required Options$Query$EditMarkerScene options,
    required graphql_flutter.QueryBuilder<Query$EditMarkerScene> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Query$EditMarkerScene$findScene {
  Query$EditMarkerScene$findScene({
    required this.id,
    this.title,
    required this.files,
    this.$__typename = 'Scene',
  });

  factory Query$EditMarkerScene$findScene.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$files = json['files'];
    final l$$__typename = json['__typename'];
    return Query$EditMarkerScene$findScene(
      id: (l$id as String),
      title: (l$title as String?),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Query$EditMarkerScene$findScene$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final List<Query$EditMarkerScene$findScene$files> files;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$files = files;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      Object.hashAll(l$files.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$EditMarkerScene$findScene ||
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$EditMarkerScene$findScene
    on Query$EditMarkerScene$findScene {
  CopyWith$Query$EditMarkerScene$findScene<Query$EditMarkerScene$findScene>
  get copyWith => CopyWith$Query$EditMarkerScene$findScene(this, (i) => i);
}

abstract class CopyWith$Query$EditMarkerScene$findScene<TRes> {
  factory CopyWith$Query$EditMarkerScene$findScene(
    Query$EditMarkerScene$findScene instance,
    TRes Function(Query$EditMarkerScene$findScene) then,
  ) = _CopyWithImpl$Query$EditMarkerScene$findScene;

  factory CopyWith$Query$EditMarkerScene$findScene.stub(TRes res) =
      _CopyWithStubImpl$Query$EditMarkerScene$findScene;

  TRes call({
    String? id,
    String? title,
    List<Query$EditMarkerScene$findScene$files>? files,
    String? $__typename,
  });
  TRes files(
    Iterable<Query$EditMarkerScene$findScene$files> Function(
      Iterable<
        CopyWith$Query$EditMarkerScene$findScene$files<
          Query$EditMarkerScene$findScene$files
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$EditMarkerScene$findScene<TRes>
    implements CopyWith$Query$EditMarkerScene$findScene<TRes> {
  _CopyWithImpl$Query$EditMarkerScene$findScene(this._instance, this._then);

  final Query$EditMarkerScene$findScene _instance;

  final TRes Function(Query$EditMarkerScene$findScene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? files = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditMarkerScene$findScene(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Query$EditMarkerScene$findScene$files>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes files(
    Iterable<Query$EditMarkerScene$findScene$files> Function(
      Iterable<
        CopyWith$Query$EditMarkerScene$findScene$files<
          Query$EditMarkerScene$findScene$files
        >
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Query$EditMarkerScene$findScene$files(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$EditMarkerScene$findScene<TRes>
    implements CopyWith$Query$EditMarkerScene$findScene<TRes> {
  _CopyWithStubImpl$Query$EditMarkerScene$findScene(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    List<Query$EditMarkerScene$findScene$files>? files,
    String? $__typename,
  }) => _res;

  files(_fn) => _res;
}

class Query$EditMarkerScene$findScene$files {
  Query$EditMarkerScene$findScene$files({
    required this.basename,
    required this.duration,
    this.$__typename = 'VideoFile',
  });

  factory Query$EditMarkerScene$findScene$files.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$basename = json['basename'];
    final l$duration = json['duration'];
    final l$$__typename = json['__typename'];
    return Query$EditMarkerScene$findScene$files(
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
    if (other is! Query$EditMarkerScene$findScene$files ||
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

extension UtilityExtension$Query$EditMarkerScene$findScene$files
    on Query$EditMarkerScene$findScene$files {
  CopyWith$Query$EditMarkerScene$findScene$files<
    Query$EditMarkerScene$findScene$files
  >
  get copyWith =>
      CopyWith$Query$EditMarkerScene$findScene$files(this, (i) => i);
}

abstract class CopyWith$Query$EditMarkerScene$findScene$files<TRes> {
  factory CopyWith$Query$EditMarkerScene$findScene$files(
    Query$EditMarkerScene$findScene$files instance,
    TRes Function(Query$EditMarkerScene$findScene$files) then,
  ) = _CopyWithImpl$Query$EditMarkerScene$findScene$files;

  factory CopyWith$Query$EditMarkerScene$findScene$files.stub(TRes res) =
      _CopyWithStubImpl$Query$EditMarkerScene$findScene$files;

  TRes call({String? basename, double? duration, String? $__typename});
}

class _CopyWithImpl$Query$EditMarkerScene$findScene$files<TRes>
    implements CopyWith$Query$EditMarkerScene$findScene$files<TRes> {
  _CopyWithImpl$Query$EditMarkerScene$findScene$files(
    this._instance,
    this._then,
  );

  final Query$EditMarkerScene$findScene$files _instance;

  final TRes Function(Query$EditMarkerScene$findScene$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? basename = _undefined,
    Object? duration = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditMarkerScene$findScene$files(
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

class _CopyWithStubImpl$Query$EditMarkerScene$findScene$files<TRes>
    implements CopyWith$Query$EditMarkerScene$findScene$files<TRes> {
  _CopyWithStubImpl$Query$EditMarkerScene$findScene$files(this._res);

  TRes _res;

  call({String? basename, double? duration, String? $__typename}) => _res;
}

class Query$EditServerSettings {
  Query$EditServerSettings({
    required this.configuration,
    this.$__typename = 'Query',
  });

  factory Query$EditServerSettings.fromJson(Map<String, dynamic> json) {
    final l$configuration = json['configuration'];
    final l$$__typename = json['__typename'];
    return Query$EditServerSettings(
      configuration: Query$EditServerSettings$configuration.fromJson(
        (l$configuration as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$EditServerSettings$configuration configuration;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$configuration = configuration;
    _resultData['configuration'] = l$configuration.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$configuration = configuration;
    final l$$__typename = $__typename;
    return Object.hashAll([l$configuration, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$EditServerSettings ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$configuration = configuration;
    final lOther$configuration = other.configuration;
    if (l$configuration != lOther$configuration) {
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

extension UtilityExtension$Query$EditServerSettings
    on Query$EditServerSettings {
  CopyWith$Query$EditServerSettings<Query$EditServerSettings> get copyWith =>
      CopyWith$Query$EditServerSettings(this, (i) => i);
}

abstract class CopyWith$Query$EditServerSettings<TRes> {
  factory CopyWith$Query$EditServerSettings(
    Query$EditServerSettings instance,
    TRes Function(Query$EditServerSettings) then,
  ) = _CopyWithImpl$Query$EditServerSettings;

  factory CopyWith$Query$EditServerSettings.stub(TRes res) =
      _CopyWithStubImpl$Query$EditServerSettings;

  TRes call({
    Query$EditServerSettings$configuration? configuration,
    String? $__typename,
  });
  CopyWith$Query$EditServerSettings$configuration<TRes> get configuration;
}

class _CopyWithImpl$Query$EditServerSettings<TRes>
    implements CopyWith$Query$EditServerSettings<TRes> {
  _CopyWithImpl$Query$EditServerSettings(this._instance, this._then);

  final Query$EditServerSettings _instance;

  final TRes Function(Query$EditServerSettings) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configuration = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditServerSettings(
      configuration: configuration == _undefined || configuration == null
          ? _instance.configuration
          : (configuration as Query$EditServerSettings$configuration),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$EditServerSettings$configuration<TRes> get configuration {
    final local$configuration = _instance.configuration;
    return CopyWith$Query$EditServerSettings$configuration(
      local$configuration,
      (e) => call(configuration: e),
    );
  }
}

class _CopyWithStubImpl$Query$EditServerSettings<TRes>
    implements CopyWith$Query$EditServerSettings<TRes> {
  _CopyWithStubImpl$Query$EditServerSettings(this._res);

  TRes _res;

  call({
    Query$EditServerSettings$configuration? configuration,
    String? $__typename,
  }) => _res;

  CopyWith$Query$EditServerSettings$configuration<TRes> get configuration =>
      CopyWith$Query$EditServerSettings$configuration.stub(_res);
}

const documentNodeQueryEditServerSettings = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'EditServerSettings'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'configuration'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'general'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'deleteTrashPath'),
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
                  name: NameNode(value: 'defaults'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'deleteFile'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'deleteGenerated'),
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
                  name: NameNode(value: 'interface'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'disableDropdownCreate'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'performer'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'tag'),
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
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'movie'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'gallery'),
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
Query$EditServerSettings _parserFn$Query$EditServerSettings(
  Map<String, dynamic> data,
) => Query$EditServerSettings.fromJson(data);
typedef OnQueryComplete$Query$EditServerSettings = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$EditServerSettings?,
);

class Options$Query$EditServerSettings
    extends graphql.QueryOptions<Query$EditServerSettings> {
  Options$Query$EditServerSettings({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditServerSettings? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$EditServerSettings? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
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
                 data == null ? null : _parserFn$Query$EditServerSettings(data),
               ),
         onError: onError,
         document: documentNodeQueryEditServerSettings,
         parserFn: _parserFn$Query$EditServerSettings,
       );

  final OnQueryComplete$Query$EditServerSettings? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$EditServerSettings
    extends graphql.WatchQueryOptions<Query$EditServerSettings> {
  WatchOptions$Query$EditServerSettings({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$EditServerSettings? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryEditServerSettings,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$EditServerSettings,
       );
}

class FetchMoreOptions$Query$EditServerSettings
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$EditServerSettings({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQueryEditServerSettings,
       );
}

extension ClientExtension$Query$EditServerSettings on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$EditServerSettings>>
  query$EditServerSettings([Options$Query$EditServerSettings? options]) async =>
      await this.query(options ?? Options$Query$EditServerSettings());

  graphql.ObservableQuery<Query$EditServerSettings>
  watchQuery$EditServerSettings([
    WatchOptions$Query$EditServerSettings? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$EditServerSettings());

  void writeQuery$EditServerSettings({
    required Query$EditServerSettings data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryEditServerSettings,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$EditServerSettings? readQuery$EditServerSettings({
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryEditServerSettings,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$EditServerSettings.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$EditServerSettings>
useQuery$EditServerSettings([Options$Query$EditServerSettings? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$EditServerSettings());
graphql.ObservableQuery<Query$EditServerSettings>
useWatchQuery$EditServerSettings([
  WatchOptions$Query$EditServerSettings? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$EditServerSettings(),
);

class Query$EditServerSettings$Widget
    extends graphql_flutter.Query<Query$EditServerSettings> {
  Query$EditServerSettings$Widget({
    widgets.Key? key,
    Options$Query$EditServerSettings? options,
    required graphql_flutter.QueryBuilder<Query$EditServerSettings> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$EditServerSettings(),
         builder: builder,
       );
}

class Query$EditServerSettings$configuration {
  Query$EditServerSettings$configuration({
    required this.general,
    required this.defaults,
    required this.$interface,
    this.$__typename = 'ConfigResult',
  });

  factory Query$EditServerSettings$configuration.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$general = json['general'];
    final l$defaults = json['defaults'];
    final l$$interface = json['interface'];
    final l$$__typename = json['__typename'];
    return Query$EditServerSettings$configuration(
      general: Query$EditServerSettings$configuration$general.fromJson(
        (l$general as Map<String, dynamic>),
      ),
      defaults: Query$EditServerSettings$configuration$defaults.fromJson(
        (l$defaults as Map<String, dynamic>),
      ),
      $interface: Query$EditServerSettings$configuration$interface.fromJson(
        (l$$interface as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$EditServerSettings$configuration$general general;

  final Query$EditServerSettings$configuration$defaults defaults;

  final Query$EditServerSettings$configuration$interface $interface;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$general = general;
    _resultData['general'] = l$general.toJson();
    final l$defaults = defaults;
    _resultData['defaults'] = l$defaults.toJson();
    final l$$interface = $interface;
    _resultData['interface'] = l$$interface.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$general = general;
    final l$defaults = defaults;
    final l$$interface = $interface;
    final l$$__typename = $__typename;
    return Object.hashAll([l$general, l$defaults, l$$interface, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$EditServerSettings$configuration ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$general = general;
    final lOther$general = other.general;
    if (l$general != lOther$general) {
      return false;
    }
    final l$defaults = defaults;
    final lOther$defaults = other.defaults;
    if (l$defaults != lOther$defaults) {
      return false;
    }
    final l$$interface = $interface;
    final lOther$$interface = other.$interface;
    if (l$$interface != lOther$$interface) {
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

extension UtilityExtension$Query$EditServerSettings$configuration
    on Query$EditServerSettings$configuration {
  CopyWith$Query$EditServerSettings$configuration<
    Query$EditServerSettings$configuration
  >
  get copyWith =>
      CopyWith$Query$EditServerSettings$configuration(this, (i) => i);
}

abstract class CopyWith$Query$EditServerSettings$configuration<TRes> {
  factory CopyWith$Query$EditServerSettings$configuration(
    Query$EditServerSettings$configuration instance,
    TRes Function(Query$EditServerSettings$configuration) then,
  ) = _CopyWithImpl$Query$EditServerSettings$configuration;

  factory CopyWith$Query$EditServerSettings$configuration.stub(TRes res) =
      _CopyWithStubImpl$Query$EditServerSettings$configuration;

  TRes call({
    Query$EditServerSettings$configuration$general? general,
    Query$EditServerSettings$configuration$defaults? defaults,
    Query$EditServerSettings$configuration$interface? $interface,
    String? $__typename,
  });
  CopyWith$Query$EditServerSettings$configuration$general<TRes> get general;
  CopyWith$Query$EditServerSettings$configuration$defaults<TRes> get defaults;
  CopyWith$Query$EditServerSettings$configuration$interface<TRes>
  get $interface;
}

class _CopyWithImpl$Query$EditServerSettings$configuration<TRes>
    implements CopyWith$Query$EditServerSettings$configuration<TRes> {
  _CopyWithImpl$Query$EditServerSettings$configuration(
    this._instance,
    this._then,
  );

  final Query$EditServerSettings$configuration _instance;

  final TRes Function(Query$EditServerSettings$configuration) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? general = _undefined,
    Object? defaults = _undefined,
    Object? $interface = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditServerSettings$configuration(
      general: general == _undefined || general == null
          ? _instance.general
          : (general as Query$EditServerSettings$configuration$general),
      defaults: defaults == _undefined || defaults == null
          ? _instance.defaults
          : (defaults as Query$EditServerSettings$configuration$defaults),
      $interface: $interface == _undefined || $interface == null
          ? _instance.$interface
          : ($interface as Query$EditServerSettings$configuration$interface),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$EditServerSettings$configuration$general<TRes> get general {
    final local$general = _instance.general;
    return CopyWith$Query$EditServerSettings$configuration$general(
      local$general,
      (e) => call(general: e),
    );
  }

  CopyWith$Query$EditServerSettings$configuration$defaults<TRes> get defaults {
    final local$defaults = _instance.defaults;
    return CopyWith$Query$EditServerSettings$configuration$defaults(
      local$defaults,
      (e) => call(defaults: e),
    );
  }

  CopyWith$Query$EditServerSettings$configuration$interface<TRes>
  get $interface {
    final local$$interface = _instance.$interface;
    return CopyWith$Query$EditServerSettings$configuration$interface(
      local$$interface,
      (e) => call($interface: e),
    );
  }
}

class _CopyWithStubImpl$Query$EditServerSettings$configuration<TRes>
    implements CopyWith$Query$EditServerSettings$configuration<TRes> {
  _CopyWithStubImpl$Query$EditServerSettings$configuration(this._res);

  TRes _res;

  call({
    Query$EditServerSettings$configuration$general? general,
    Query$EditServerSettings$configuration$defaults? defaults,
    Query$EditServerSettings$configuration$interface? $interface,
    String? $__typename,
  }) => _res;

  CopyWith$Query$EditServerSettings$configuration$general<TRes> get general =>
      CopyWith$Query$EditServerSettings$configuration$general.stub(_res);

  CopyWith$Query$EditServerSettings$configuration$defaults<TRes> get defaults =>
      CopyWith$Query$EditServerSettings$configuration$defaults.stub(_res);

  CopyWith$Query$EditServerSettings$configuration$interface<TRes>
  get $interface =>
      CopyWith$Query$EditServerSettings$configuration$interface.stub(_res);
}

class Query$EditServerSettings$configuration$general {
  Query$EditServerSettings$configuration$general({
    required this.deleteTrashPath,
    this.$__typename = 'ConfigGeneralResult',
  });

  factory Query$EditServerSettings$configuration$general.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$deleteTrashPath = json['deleteTrashPath'];
    final l$$__typename = json['__typename'];
    return Query$EditServerSettings$configuration$general(
      deleteTrashPath: (l$deleteTrashPath as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String deleteTrashPath;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$deleteTrashPath = deleteTrashPath;
    _resultData['deleteTrashPath'] = l$deleteTrashPath;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$deleteTrashPath = deleteTrashPath;
    final l$$__typename = $__typename;
    return Object.hashAll([l$deleteTrashPath, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$EditServerSettings$configuration$general ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$deleteTrashPath = deleteTrashPath;
    final lOther$deleteTrashPath = other.deleteTrashPath;
    if (l$deleteTrashPath != lOther$deleteTrashPath) {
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

extension UtilityExtension$Query$EditServerSettings$configuration$general
    on Query$EditServerSettings$configuration$general {
  CopyWith$Query$EditServerSettings$configuration$general<
    Query$EditServerSettings$configuration$general
  >
  get copyWith =>
      CopyWith$Query$EditServerSettings$configuration$general(this, (i) => i);
}

abstract class CopyWith$Query$EditServerSettings$configuration$general<TRes> {
  factory CopyWith$Query$EditServerSettings$configuration$general(
    Query$EditServerSettings$configuration$general instance,
    TRes Function(Query$EditServerSettings$configuration$general) then,
  ) = _CopyWithImpl$Query$EditServerSettings$configuration$general;

  factory CopyWith$Query$EditServerSettings$configuration$general.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$EditServerSettings$configuration$general;

  TRes call({String? deleteTrashPath, String? $__typename});
}

class _CopyWithImpl$Query$EditServerSettings$configuration$general<TRes>
    implements CopyWith$Query$EditServerSettings$configuration$general<TRes> {
  _CopyWithImpl$Query$EditServerSettings$configuration$general(
    this._instance,
    this._then,
  );

  final Query$EditServerSettings$configuration$general _instance;

  final TRes Function(Query$EditServerSettings$configuration$general) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? deleteTrashPath = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditServerSettings$configuration$general(
      deleteTrashPath: deleteTrashPath == _undefined || deleteTrashPath == null
          ? _instance.deleteTrashPath
          : (deleteTrashPath as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$EditServerSettings$configuration$general<TRes>
    implements CopyWith$Query$EditServerSettings$configuration$general<TRes> {
  _CopyWithStubImpl$Query$EditServerSettings$configuration$general(this._res);

  TRes _res;

  call({String? deleteTrashPath, String? $__typename}) => _res;
}

class Query$EditServerSettings$configuration$defaults {
  Query$EditServerSettings$configuration$defaults({
    this.deleteFile,
    this.deleteGenerated,
    this.$__typename = 'ConfigDefaultSettingsResult',
  });

  factory Query$EditServerSettings$configuration$defaults.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$deleteFile = json['deleteFile'];
    final l$deleteGenerated = json['deleteGenerated'];
    final l$$__typename = json['__typename'];
    return Query$EditServerSettings$configuration$defaults(
      deleteFile: (l$deleteFile as bool?),
      deleteGenerated: (l$deleteGenerated as bool?),
      $__typename: (l$$__typename as String),
    );
  }

  final bool? deleteFile;

  final bool? deleteGenerated;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$deleteFile = deleteFile;
    _resultData['deleteFile'] = l$deleteFile;
    final l$deleteGenerated = deleteGenerated;
    _resultData['deleteGenerated'] = l$deleteGenerated;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$deleteFile = deleteFile;
    final l$deleteGenerated = deleteGenerated;
    final l$$__typename = $__typename;
    return Object.hashAll([l$deleteFile, l$deleteGenerated, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$EditServerSettings$configuration$defaults ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$deleteFile = deleteFile;
    final lOther$deleteFile = other.deleteFile;
    if (l$deleteFile != lOther$deleteFile) {
      return false;
    }
    final l$deleteGenerated = deleteGenerated;
    final lOther$deleteGenerated = other.deleteGenerated;
    if (l$deleteGenerated != lOther$deleteGenerated) {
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

extension UtilityExtension$Query$EditServerSettings$configuration$defaults
    on Query$EditServerSettings$configuration$defaults {
  CopyWith$Query$EditServerSettings$configuration$defaults<
    Query$EditServerSettings$configuration$defaults
  >
  get copyWith =>
      CopyWith$Query$EditServerSettings$configuration$defaults(this, (i) => i);
}

abstract class CopyWith$Query$EditServerSettings$configuration$defaults<TRes> {
  factory CopyWith$Query$EditServerSettings$configuration$defaults(
    Query$EditServerSettings$configuration$defaults instance,
    TRes Function(Query$EditServerSettings$configuration$defaults) then,
  ) = _CopyWithImpl$Query$EditServerSettings$configuration$defaults;

  factory CopyWith$Query$EditServerSettings$configuration$defaults.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$EditServerSettings$configuration$defaults;

  TRes call({bool? deleteFile, bool? deleteGenerated, String? $__typename});
}

class _CopyWithImpl$Query$EditServerSettings$configuration$defaults<TRes>
    implements CopyWith$Query$EditServerSettings$configuration$defaults<TRes> {
  _CopyWithImpl$Query$EditServerSettings$configuration$defaults(
    this._instance,
    this._then,
  );

  final Query$EditServerSettings$configuration$defaults _instance;

  final TRes Function(Query$EditServerSettings$configuration$defaults) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? deleteFile = _undefined,
    Object? deleteGenerated = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditServerSettings$configuration$defaults(
      deleteFile: deleteFile == _undefined
          ? _instance.deleteFile
          : (deleteFile as bool?),
      deleteGenerated: deleteGenerated == _undefined
          ? _instance.deleteGenerated
          : (deleteGenerated as bool?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$EditServerSettings$configuration$defaults<TRes>
    implements CopyWith$Query$EditServerSettings$configuration$defaults<TRes> {
  _CopyWithStubImpl$Query$EditServerSettings$configuration$defaults(this._res);

  TRes _res;

  call({bool? deleteFile, bool? deleteGenerated, String? $__typename}) => _res;
}

class Query$EditServerSettings$configuration$interface {
  Query$EditServerSettings$configuration$interface({
    required this.disableDropdownCreate,
    this.$__typename = 'ConfigInterfaceResult',
  });

  factory Query$EditServerSettings$configuration$interface.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$disableDropdownCreate = json['disableDropdownCreate'];
    final l$$__typename = json['__typename'];
    return Query$EditServerSettings$configuration$interface(
      disableDropdownCreate:
          Query$EditServerSettings$configuration$interface$disableDropdownCreate.fromJson(
            (l$disableDropdownCreate as Map<String, dynamic>),
          ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$EditServerSettings$configuration$interface$disableDropdownCreate
  disableDropdownCreate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$disableDropdownCreate = disableDropdownCreate;
    _resultData['disableDropdownCreate'] = l$disableDropdownCreate.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$disableDropdownCreate = disableDropdownCreate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$disableDropdownCreate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$EditServerSettings$configuration$interface ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$disableDropdownCreate = disableDropdownCreate;
    final lOther$disableDropdownCreate = other.disableDropdownCreate;
    if (l$disableDropdownCreate != lOther$disableDropdownCreate) {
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

extension UtilityExtension$Query$EditServerSettings$configuration$interface
    on Query$EditServerSettings$configuration$interface {
  CopyWith$Query$EditServerSettings$configuration$interface<
    Query$EditServerSettings$configuration$interface
  >
  get copyWith =>
      CopyWith$Query$EditServerSettings$configuration$interface(this, (i) => i);
}

abstract class CopyWith$Query$EditServerSettings$configuration$interface<TRes> {
  factory CopyWith$Query$EditServerSettings$configuration$interface(
    Query$EditServerSettings$configuration$interface instance,
    TRes Function(Query$EditServerSettings$configuration$interface) then,
  ) = _CopyWithImpl$Query$EditServerSettings$configuration$interface;

  factory CopyWith$Query$EditServerSettings$configuration$interface.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$EditServerSettings$configuration$interface;

  TRes call({
    Query$EditServerSettings$configuration$interface$disableDropdownCreate?
    disableDropdownCreate,
    String? $__typename,
  });
  CopyWith$Query$EditServerSettings$configuration$interface$disableDropdownCreate<
    TRes
  >
  get disableDropdownCreate;
}

class _CopyWithImpl$Query$EditServerSettings$configuration$interface<TRes>
    implements CopyWith$Query$EditServerSettings$configuration$interface<TRes> {
  _CopyWithImpl$Query$EditServerSettings$configuration$interface(
    this._instance,
    this._then,
  );

  final Query$EditServerSettings$configuration$interface _instance;

  final TRes Function(Query$EditServerSettings$configuration$interface) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? disableDropdownCreate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditServerSettings$configuration$interface(
      disableDropdownCreate:
          disableDropdownCreate == _undefined || disableDropdownCreate == null
          ? _instance.disableDropdownCreate
          : (disableDropdownCreate
                as Query$EditServerSettings$configuration$interface$disableDropdownCreate),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$EditServerSettings$configuration$interface$disableDropdownCreate<
    TRes
  >
  get disableDropdownCreate {
    final local$disableDropdownCreate = _instance.disableDropdownCreate;
    return CopyWith$Query$EditServerSettings$configuration$interface$disableDropdownCreate(
      local$disableDropdownCreate,
      (e) => call(disableDropdownCreate: e),
    );
  }
}

class _CopyWithStubImpl$Query$EditServerSettings$configuration$interface<TRes>
    implements CopyWith$Query$EditServerSettings$configuration$interface<TRes> {
  _CopyWithStubImpl$Query$EditServerSettings$configuration$interface(this._res);

  TRes _res;

  call({
    Query$EditServerSettings$configuration$interface$disableDropdownCreate?
    disableDropdownCreate,
    String? $__typename,
  }) => _res;

  CopyWith$Query$EditServerSettings$configuration$interface$disableDropdownCreate<
    TRes
  >
  get disableDropdownCreate =>
      CopyWith$Query$EditServerSettings$configuration$interface$disableDropdownCreate.stub(
        _res,
      );
}

class Query$EditServerSettings$configuration$interface$disableDropdownCreate {
  Query$EditServerSettings$configuration$interface$disableDropdownCreate({
    required this.performer,
    required this.tag,
    required this.studio,
    required this.movie,
    required this.gallery,
    this.$__typename = 'ConfigDisableDropdownCreate',
  });

  factory Query$EditServerSettings$configuration$interface$disableDropdownCreate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$performer = json['performer'];
    final l$tag = json['tag'];
    final l$studio = json['studio'];
    final l$movie = json['movie'];
    final l$gallery = json['gallery'];
    final l$$__typename = json['__typename'];
    return Query$EditServerSettings$configuration$interface$disableDropdownCreate(
      performer: (l$performer as bool),
      tag: (l$tag as bool),
      studio: (l$studio as bool),
      movie: (l$movie as bool),
      gallery: (l$gallery as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool performer;

  final bool tag;

  final bool studio;

  final bool movie;

  final bool gallery;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performer = performer;
    _resultData['performer'] = l$performer;
    final l$tag = tag;
    _resultData['tag'] = l$tag;
    final l$studio = studio;
    _resultData['studio'] = l$studio;
    final l$movie = movie;
    _resultData['movie'] = l$movie;
    final l$gallery = gallery;
    _resultData['gallery'] = l$gallery;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performer = performer;
    final l$tag = tag;
    final l$studio = studio;
    final l$movie = movie;
    final l$gallery = gallery;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$performer,
      l$tag,
      l$studio,
      l$movie,
      l$gallery,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other
            is! Query$EditServerSettings$configuration$interface$disableDropdownCreate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$performer = performer;
    final lOther$performer = other.performer;
    if (l$performer != lOther$performer) {
      return false;
    }
    final l$tag = tag;
    final lOther$tag = other.tag;
    if (l$tag != lOther$tag) {
      return false;
    }
    final l$studio = studio;
    final lOther$studio = other.studio;
    if (l$studio != lOther$studio) {
      return false;
    }
    final l$movie = movie;
    final lOther$movie = other.movie;
    if (l$movie != lOther$movie) {
      return false;
    }
    final l$gallery = gallery;
    final lOther$gallery = other.gallery;
    if (l$gallery != lOther$gallery) {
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

extension UtilityExtension$Query$EditServerSettings$configuration$interface$disableDropdownCreate
    on Query$EditServerSettings$configuration$interface$disableDropdownCreate {
  CopyWith$Query$EditServerSettings$configuration$interface$disableDropdownCreate<
    Query$EditServerSettings$configuration$interface$disableDropdownCreate
  >
  get copyWith =>
      CopyWith$Query$EditServerSettings$configuration$interface$disableDropdownCreate(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$EditServerSettings$configuration$interface$disableDropdownCreate<
  TRes
> {
  factory CopyWith$Query$EditServerSettings$configuration$interface$disableDropdownCreate(
    Query$EditServerSettings$configuration$interface$disableDropdownCreate
    instance,
    TRes Function(
      Query$EditServerSettings$configuration$interface$disableDropdownCreate,
    )
    then,
  ) = _CopyWithImpl$Query$EditServerSettings$configuration$interface$disableDropdownCreate;

  factory CopyWith$Query$EditServerSettings$configuration$interface$disableDropdownCreate.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$EditServerSettings$configuration$interface$disableDropdownCreate;

  TRes call({
    bool? performer,
    bool? tag,
    bool? studio,
    bool? movie,
    bool? gallery,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$EditServerSettings$configuration$interface$disableDropdownCreate<
  TRes
>
    implements
        CopyWith$Query$EditServerSettings$configuration$interface$disableDropdownCreate<
          TRes
        > {
  _CopyWithImpl$Query$EditServerSettings$configuration$interface$disableDropdownCreate(
    this._instance,
    this._then,
  );

  final Query$EditServerSettings$configuration$interface$disableDropdownCreate
  _instance;

  final TRes Function(
    Query$EditServerSettings$configuration$interface$disableDropdownCreate,
  )
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performer = _undefined,
    Object? tag = _undefined,
    Object? studio = _undefined,
    Object? movie = _undefined,
    Object? gallery = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$EditServerSettings$configuration$interface$disableDropdownCreate(
      performer: performer == _undefined || performer == null
          ? _instance.performer
          : (performer as bool),
      tag: tag == _undefined || tag == null ? _instance.tag : (tag as bool),
      studio: studio == _undefined || studio == null
          ? _instance.studio
          : (studio as bool),
      movie: movie == _undefined || movie == null
          ? _instance.movie
          : (movie as bool),
      gallery: gallery == _undefined || gallery == null
          ? _instance.gallery
          : (gallery as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$EditServerSettings$configuration$interface$disableDropdownCreate<
  TRes
>
    implements
        CopyWith$Query$EditServerSettings$configuration$interface$disableDropdownCreate<
          TRes
        > {
  _CopyWithStubImpl$Query$EditServerSettings$configuration$interface$disableDropdownCreate(
    this._res,
  );

  TRes _res;

  call({
    bool? performer,
    bool? tag,
    bool? studio,
    bool? movie,
    bool? gallery,
    String? $__typename,
  }) => _res;
}

class Variables$Mutation$EditUpdateScene {
  factory Variables$Mutation$EditUpdateScene({
    required Input$SceneUpdateInput input,
  }) => Variables$Mutation$EditUpdateScene._({r'input': input});

  Variables$Mutation$EditUpdateScene._(this._$data);

  factory Variables$Mutation$EditUpdateScene.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$SceneUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditUpdateScene._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$SceneUpdateInput get input =>
      (_$data['input'] as Input$SceneUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditUpdateScene<
    Variables$Mutation$EditUpdateScene
  >
  get copyWith => CopyWith$Variables$Mutation$EditUpdateScene(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditUpdateScene ||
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

abstract class CopyWith$Variables$Mutation$EditUpdateScene<TRes> {
  factory CopyWith$Variables$Mutation$EditUpdateScene(
    Variables$Mutation$EditUpdateScene instance,
    TRes Function(Variables$Mutation$EditUpdateScene) then,
  ) = _CopyWithImpl$Variables$Mutation$EditUpdateScene;

  factory CopyWith$Variables$Mutation$EditUpdateScene.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditUpdateScene;

  TRes call({Input$SceneUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditUpdateScene<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateScene<TRes> {
  _CopyWithImpl$Variables$Mutation$EditUpdateScene(this._instance, this._then);

  final Variables$Mutation$EditUpdateScene _instance;

  final TRes Function(Variables$Mutation$EditUpdateScene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditUpdateScene._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$SceneUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditUpdateScene<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateScene<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditUpdateScene(this._res);

  TRes _res;

  call({Input$SceneUpdateInput? input}) => _res;
}

class Mutation$EditUpdateScene {
  Mutation$EditUpdateScene({this.sceneUpdate, this.$__typename = 'Mutation'});

  factory Mutation$EditUpdateScene.fromJson(Map<String, dynamic> json) {
    final l$sceneUpdate = json['sceneUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditUpdateScene(
      sceneUpdate: l$sceneUpdate == null
          ? null
          : Fragment$SceneEdit.fromJson(
              (l$sceneUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$SceneEdit? sceneUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneUpdate = sceneUpdate;
    _resultData['sceneUpdate'] = l$sceneUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneUpdate = sceneUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditUpdateScene ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneUpdate = sceneUpdate;
    final lOther$sceneUpdate = other.sceneUpdate;
    if (l$sceneUpdate != lOther$sceneUpdate) {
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

extension UtilityExtension$Mutation$EditUpdateScene
    on Mutation$EditUpdateScene {
  CopyWith$Mutation$EditUpdateScene<Mutation$EditUpdateScene> get copyWith =>
      CopyWith$Mutation$EditUpdateScene(this, (i) => i);
}

abstract class CopyWith$Mutation$EditUpdateScene<TRes> {
  factory CopyWith$Mutation$EditUpdateScene(
    Mutation$EditUpdateScene instance,
    TRes Function(Mutation$EditUpdateScene) then,
  ) = _CopyWithImpl$Mutation$EditUpdateScene;

  factory CopyWith$Mutation$EditUpdateScene.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditUpdateScene;

  TRes call({Fragment$SceneEdit? sceneUpdate, String? $__typename});
  CopyWith$Fragment$SceneEdit<TRes> get sceneUpdate;
}

class _CopyWithImpl$Mutation$EditUpdateScene<TRes>
    implements CopyWith$Mutation$EditUpdateScene<TRes> {
  _CopyWithImpl$Mutation$EditUpdateScene(this._instance, this._then);

  final Mutation$EditUpdateScene _instance;

  final TRes Function(Mutation$EditUpdateScene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditUpdateScene(
      sceneUpdate: sceneUpdate == _undefined
          ? _instance.sceneUpdate
          : (sceneUpdate as Fragment$SceneEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SceneEdit<TRes> get sceneUpdate {
    final local$sceneUpdate = _instance.sceneUpdate;
    return local$sceneUpdate == null
        ? CopyWith$Fragment$SceneEdit.stub(_then(_instance))
        : CopyWith$Fragment$SceneEdit(
            local$sceneUpdate,
            (e) => call(sceneUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$EditUpdateScene<TRes>
    implements CopyWith$Mutation$EditUpdateScene<TRes> {
  _CopyWithStubImpl$Mutation$EditUpdateScene(this._res);

  TRes _res;

  call({Fragment$SceneEdit? sceneUpdate, String? $__typename}) => _res;

  CopyWith$Fragment$SceneEdit<TRes> get sceneUpdate =>
      CopyWith$Fragment$SceneEdit.stub(_res);
}

const documentNodeMutationEditUpdateScene = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditUpdateScene'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneUpdateInput'),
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
            name: NameNode(value: 'sceneUpdate'),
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
                  name: NameNode(value: 'SceneEdit'),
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
    fragmentDefinitionSceneEdit,
    fragmentDefinitionEditStashId,
  ],
);
Mutation$EditUpdateScene _parserFn$Mutation$EditUpdateScene(
  Map<String, dynamic> data,
) => Mutation$EditUpdateScene.fromJson(data);
typedef OnMutationCompleted$Mutation$EditUpdateScene = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditUpdateScene?,
);

class Options$Mutation$EditUpdateScene
    extends graphql.MutationOptions<Mutation$EditUpdateScene> {
  Options$Mutation$EditUpdateScene({
    String? operationName,
    required Variables$Mutation$EditUpdateScene variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateScene? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateScene? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateScene>? update,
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
                 data == null ? null : _parserFn$Mutation$EditUpdateScene(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateScene,
         parserFn: _parserFn$Mutation$EditUpdateScene,
       );

  final OnMutationCompleted$Mutation$EditUpdateScene? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditUpdateScene
    extends graphql.WatchQueryOptions<Mutation$EditUpdateScene> {
  WatchOptions$Mutation$EditUpdateScene({
    String? operationName,
    required Variables$Mutation$EditUpdateScene variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateScene? typedOptimisticResult,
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
         document: documentNodeMutationEditUpdateScene,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditUpdateScene,
       );
}

extension ClientExtension$Mutation$EditUpdateScene on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditUpdateScene>> mutate$EditUpdateScene(
    Options$Mutation$EditUpdateScene options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditUpdateScene>
  watchMutation$EditUpdateScene(
    WatchOptions$Mutation$EditUpdateScene options,
  ) => this.watchMutation(options);
}

class Mutation$EditUpdateScene$HookResult {
  Mutation$EditUpdateScene$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditUpdateScene runMutation;

  final graphql.QueryResult<Mutation$EditUpdateScene> result;
}

Mutation$EditUpdateScene$HookResult useMutation$EditUpdateScene([
  WidgetOptions$Mutation$EditUpdateScene? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditUpdateScene(),
  );
  return Mutation$EditUpdateScene$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditUpdateScene>
useWatchMutation$EditUpdateScene(
  WatchOptions$Mutation$EditUpdateScene options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditUpdateScene
    extends graphql.MutationOptions<Mutation$EditUpdateScene> {
  WidgetOptions$Mutation$EditUpdateScene({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateScene? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateScene? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateScene>? update,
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
                 data == null ? null : _parserFn$Mutation$EditUpdateScene(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateScene,
         parserFn: _parserFn$Mutation$EditUpdateScene,
       );

  final OnMutationCompleted$Mutation$EditUpdateScene? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditUpdateScene =
    graphql.MultiSourceResult<Mutation$EditUpdateScene> Function(
      Variables$Mutation$EditUpdateScene, {
      Object? optimisticResult,
      Mutation$EditUpdateScene? typedOptimisticResult,
    });
typedef Builder$Mutation$EditUpdateScene = widgets.Widget Function(
  RunMutation$Mutation$EditUpdateScene,
  graphql.QueryResult<Mutation$EditUpdateScene>?,
);

class Mutation$EditUpdateScene$Widget
    extends graphql_flutter.Mutation<Mutation$EditUpdateScene> {
  Mutation$EditUpdateScene$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditUpdateScene? options,
    required Builder$Mutation$EditUpdateScene builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditUpdateScene(),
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

class Variables$Mutation$EditUpdatePerformer {
  factory Variables$Mutation$EditUpdatePerformer({
    required Input$PerformerUpdateInput input,
  }) => Variables$Mutation$EditUpdatePerformer._({r'input': input});

  Variables$Mutation$EditUpdatePerformer._(this._$data);

  factory Variables$Mutation$EditUpdatePerformer.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$PerformerUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditUpdatePerformer._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$PerformerUpdateInput get input =>
      (_$data['input'] as Input$PerformerUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditUpdatePerformer<
    Variables$Mutation$EditUpdatePerformer
  >
  get copyWith =>
      CopyWith$Variables$Mutation$EditUpdatePerformer(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditUpdatePerformer ||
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

abstract class CopyWith$Variables$Mutation$EditUpdatePerformer<TRes> {
  factory CopyWith$Variables$Mutation$EditUpdatePerformer(
    Variables$Mutation$EditUpdatePerformer instance,
    TRes Function(Variables$Mutation$EditUpdatePerformer) then,
  ) = _CopyWithImpl$Variables$Mutation$EditUpdatePerformer;

  factory CopyWith$Variables$Mutation$EditUpdatePerformer.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditUpdatePerformer;

  TRes call({Input$PerformerUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditUpdatePerformer<TRes>
    implements CopyWith$Variables$Mutation$EditUpdatePerformer<TRes> {
  _CopyWithImpl$Variables$Mutation$EditUpdatePerformer(
    this._instance,
    this._then,
  );

  final Variables$Mutation$EditUpdatePerformer _instance;

  final TRes Function(Variables$Mutation$EditUpdatePerformer) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditUpdatePerformer._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$PerformerUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditUpdatePerformer<TRes>
    implements CopyWith$Variables$Mutation$EditUpdatePerformer<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditUpdatePerformer(this._res);

  TRes _res;

  call({Input$PerformerUpdateInput? input}) => _res;
}

class Mutation$EditUpdatePerformer {
  Mutation$EditUpdatePerformer({
    this.performerUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditUpdatePerformer.fromJson(Map<String, dynamic> json) {
    final l$performerUpdate = json['performerUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditUpdatePerformer(
      performerUpdate: l$performerUpdate == null
          ? null
          : Fragment$PerformerEdit.fromJson(
              (l$performerUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$PerformerEdit? performerUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performerUpdate = performerUpdate;
    _resultData['performerUpdate'] = l$performerUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performerUpdate = performerUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$performerUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditUpdatePerformer ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$performerUpdate = performerUpdate;
    final lOther$performerUpdate = other.performerUpdate;
    if (l$performerUpdate != lOther$performerUpdate) {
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

extension UtilityExtension$Mutation$EditUpdatePerformer
    on Mutation$EditUpdatePerformer {
  CopyWith$Mutation$EditUpdatePerformer<Mutation$EditUpdatePerformer>
  get copyWith => CopyWith$Mutation$EditUpdatePerformer(this, (i) => i);
}

abstract class CopyWith$Mutation$EditUpdatePerformer<TRes> {
  factory CopyWith$Mutation$EditUpdatePerformer(
    Mutation$EditUpdatePerformer instance,
    TRes Function(Mutation$EditUpdatePerformer) then,
  ) = _CopyWithImpl$Mutation$EditUpdatePerformer;

  factory CopyWith$Mutation$EditUpdatePerformer.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditUpdatePerformer;

  TRes call({Fragment$PerformerEdit? performerUpdate, String? $__typename});
  CopyWith$Fragment$PerformerEdit<TRes> get performerUpdate;
}

class _CopyWithImpl$Mutation$EditUpdatePerformer<TRes>
    implements CopyWith$Mutation$EditUpdatePerformer<TRes> {
  _CopyWithImpl$Mutation$EditUpdatePerformer(this._instance, this._then);

  final Mutation$EditUpdatePerformer _instance;

  final TRes Function(Mutation$EditUpdatePerformer) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performerUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditUpdatePerformer(
      performerUpdate: performerUpdate == _undefined
          ? _instance.performerUpdate
          : (performerUpdate as Fragment$PerformerEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$PerformerEdit<TRes> get performerUpdate {
    final local$performerUpdate = _instance.performerUpdate;
    return local$performerUpdate == null
        ? CopyWith$Fragment$PerformerEdit.stub(_then(_instance))
        : CopyWith$Fragment$PerformerEdit(
            local$performerUpdate,
            (e) => call(performerUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$EditUpdatePerformer<TRes>
    implements CopyWith$Mutation$EditUpdatePerformer<TRes> {
  _CopyWithStubImpl$Mutation$EditUpdatePerformer(this._res);

  TRes _res;

  call({Fragment$PerformerEdit? performerUpdate, String? $__typename}) => _res;

  CopyWith$Fragment$PerformerEdit<TRes> get performerUpdate =>
      CopyWith$Fragment$PerformerEdit.stub(_res);
}

const documentNodeMutationEditUpdatePerformer = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditUpdatePerformer'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'PerformerUpdateInput'),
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
            name: NameNode(value: 'performerUpdate'),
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
                  name: NameNode(value: 'PerformerEdit'),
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
    fragmentDefinitionPerformerEdit,
    fragmentDefinitionEditStashId,
  ],
);
Mutation$EditUpdatePerformer _parserFn$Mutation$EditUpdatePerformer(
  Map<String, dynamic> data,
) => Mutation$EditUpdatePerformer.fromJson(data);
typedef OnMutationCompleted$Mutation$EditUpdatePerformer =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$EditUpdatePerformer?,
    );

class Options$Mutation$EditUpdatePerformer
    extends graphql.MutationOptions<Mutation$EditUpdatePerformer> {
  Options$Mutation$EditUpdatePerformer({
    String? operationName,
    required Variables$Mutation$EditUpdatePerformer variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdatePerformer? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdatePerformer? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdatePerformer>? update,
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
                     : _parserFn$Mutation$EditUpdatePerformer(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdatePerformer,
         parserFn: _parserFn$Mutation$EditUpdatePerformer,
       );

  final OnMutationCompleted$Mutation$EditUpdatePerformer? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditUpdatePerformer
    extends graphql.WatchQueryOptions<Mutation$EditUpdatePerformer> {
  WatchOptions$Mutation$EditUpdatePerformer({
    String? operationName,
    required Variables$Mutation$EditUpdatePerformer variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdatePerformer? typedOptimisticResult,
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
         document: documentNodeMutationEditUpdatePerformer,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditUpdatePerformer,
       );
}

extension ClientExtension$Mutation$EditUpdatePerformer
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditUpdatePerformer>>
  mutate$EditUpdatePerformer(
    Options$Mutation$EditUpdatePerformer options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditUpdatePerformer>
  watchMutation$EditUpdatePerformer(
    WatchOptions$Mutation$EditUpdatePerformer options,
  ) => this.watchMutation(options);
}

class Mutation$EditUpdatePerformer$HookResult {
  Mutation$EditUpdatePerformer$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditUpdatePerformer runMutation;

  final graphql.QueryResult<Mutation$EditUpdatePerformer> result;
}

Mutation$EditUpdatePerformer$HookResult useMutation$EditUpdatePerformer([
  WidgetOptions$Mutation$EditUpdatePerformer? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditUpdatePerformer(),
  );
  return Mutation$EditUpdatePerformer$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditUpdatePerformer>
useWatchMutation$EditUpdatePerformer(
  WatchOptions$Mutation$EditUpdatePerformer options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditUpdatePerformer
    extends graphql.MutationOptions<Mutation$EditUpdatePerformer> {
  WidgetOptions$Mutation$EditUpdatePerformer({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdatePerformer? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdatePerformer? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdatePerformer>? update,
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
                     : _parserFn$Mutation$EditUpdatePerformer(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdatePerformer,
         parserFn: _parserFn$Mutation$EditUpdatePerformer,
       );

  final OnMutationCompleted$Mutation$EditUpdatePerformer? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditUpdatePerformer =
    graphql.MultiSourceResult<Mutation$EditUpdatePerformer> Function(
      Variables$Mutation$EditUpdatePerformer, {
      Object? optimisticResult,
      Mutation$EditUpdatePerformer? typedOptimisticResult,
    });
typedef Builder$Mutation$EditUpdatePerformer = widgets.Widget Function(
  RunMutation$Mutation$EditUpdatePerformer,
  graphql.QueryResult<Mutation$EditUpdatePerformer>?,
);

class Mutation$EditUpdatePerformer$Widget
    extends graphql_flutter.Mutation<Mutation$EditUpdatePerformer> {
  Mutation$EditUpdatePerformer$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditUpdatePerformer? options,
    required Builder$Mutation$EditUpdatePerformer builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditUpdatePerformer(),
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

class Variables$Mutation$EditUpdateStudio {
  factory Variables$Mutation$EditUpdateStudio({
    required Input$StudioUpdateInput input,
  }) => Variables$Mutation$EditUpdateStudio._({r'input': input});

  Variables$Mutation$EditUpdateStudio._(this._$data);

  factory Variables$Mutation$EditUpdateStudio.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$StudioUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditUpdateStudio._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$StudioUpdateInput get input =>
      (_$data['input'] as Input$StudioUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditUpdateStudio<
    Variables$Mutation$EditUpdateStudio
  >
  get copyWith => CopyWith$Variables$Mutation$EditUpdateStudio(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditUpdateStudio ||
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

abstract class CopyWith$Variables$Mutation$EditUpdateStudio<TRes> {
  factory CopyWith$Variables$Mutation$EditUpdateStudio(
    Variables$Mutation$EditUpdateStudio instance,
    TRes Function(Variables$Mutation$EditUpdateStudio) then,
  ) = _CopyWithImpl$Variables$Mutation$EditUpdateStudio;

  factory CopyWith$Variables$Mutation$EditUpdateStudio.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditUpdateStudio;

  TRes call({Input$StudioUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditUpdateStudio<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateStudio<TRes> {
  _CopyWithImpl$Variables$Mutation$EditUpdateStudio(this._instance, this._then);

  final Variables$Mutation$EditUpdateStudio _instance;

  final TRes Function(Variables$Mutation$EditUpdateStudio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditUpdateStudio._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$StudioUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditUpdateStudio<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateStudio<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditUpdateStudio(this._res);

  TRes _res;

  call({Input$StudioUpdateInput? input}) => _res;
}

class Mutation$EditUpdateStudio {
  Mutation$EditUpdateStudio({this.studioUpdate, this.$__typename = 'Mutation'});

  factory Mutation$EditUpdateStudio.fromJson(Map<String, dynamic> json) {
    final l$studioUpdate = json['studioUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditUpdateStudio(
      studioUpdate: l$studioUpdate == null
          ? null
          : Fragment$StudioEdit.fromJson(
              (l$studioUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$StudioEdit? studioUpdate;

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
    if (other is! Mutation$EditUpdateStudio ||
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

extension UtilityExtension$Mutation$EditUpdateStudio
    on Mutation$EditUpdateStudio {
  CopyWith$Mutation$EditUpdateStudio<Mutation$EditUpdateStudio> get copyWith =>
      CopyWith$Mutation$EditUpdateStudio(this, (i) => i);
}

abstract class CopyWith$Mutation$EditUpdateStudio<TRes> {
  factory CopyWith$Mutation$EditUpdateStudio(
    Mutation$EditUpdateStudio instance,
    TRes Function(Mutation$EditUpdateStudio) then,
  ) = _CopyWithImpl$Mutation$EditUpdateStudio;

  factory CopyWith$Mutation$EditUpdateStudio.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditUpdateStudio;

  TRes call({Fragment$StudioEdit? studioUpdate, String? $__typename});
  CopyWith$Fragment$StudioEdit<TRes> get studioUpdate;
}

class _CopyWithImpl$Mutation$EditUpdateStudio<TRes>
    implements CopyWith$Mutation$EditUpdateStudio<TRes> {
  _CopyWithImpl$Mutation$EditUpdateStudio(this._instance, this._then);

  final Mutation$EditUpdateStudio _instance;

  final TRes Function(Mutation$EditUpdateStudio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? studioUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditUpdateStudio(
      studioUpdate: studioUpdate == _undefined
          ? _instance.studioUpdate
          : (studioUpdate as Fragment$StudioEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$StudioEdit<TRes> get studioUpdate {
    final local$studioUpdate = _instance.studioUpdate;
    return local$studioUpdate == null
        ? CopyWith$Fragment$StudioEdit.stub(_then(_instance))
        : CopyWith$Fragment$StudioEdit(
            local$studioUpdate,
            (e) => call(studioUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$EditUpdateStudio<TRes>
    implements CopyWith$Mutation$EditUpdateStudio<TRes> {
  _CopyWithStubImpl$Mutation$EditUpdateStudio(this._res);

  TRes _res;

  call({Fragment$StudioEdit? studioUpdate, String? $__typename}) => _res;

  CopyWith$Fragment$StudioEdit<TRes> get studioUpdate =>
      CopyWith$Fragment$StudioEdit.stub(_res);
}

const documentNodeMutationEditUpdateStudio = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditUpdateStudio'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'StudioUpdateInput'),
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
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'StudioEdit'),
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
    fragmentDefinitionStudioEdit,
    fragmentDefinitionEditStashId,
  ],
);
Mutation$EditUpdateStudio _parserFn$Mutation$EditUpdateStudio(
  Map<String, dynamic> data,
) => Mutation$EditUpdateStudio.fromJson(data);
typedef OnMutationCompleted$Mutation$EditUpdateStudio = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditUpdateStudio?,
);

class Options$Mutation$EditUpdateStudio
    extends graphql.MutationOptions<Mutation$EditUpdateStudio> {
  Options$Mutation$EditUpdateStudio({
    String? operationName,
    required Variables$Mutation$EditUpdateStudio variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateStudio? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateStudio? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateStudio>? update,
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
                     : _parserFn$Mutation$EditUpdateStudio(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateStudio,
         parserFn: _parserFn$Mutation$EditUpdateStudio,
       );

  final OnMutationCompleted$Mutation$EditUpdateStudio? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditUpdateStudio
    extends graphql.WatchQueryOptions<Mutation$EditUpdateStudio> {
  WatchOptions$Mutation$EditUpdateStudio({
    String? operationName,
    required Variables$Mutation$EditUpdateStudio variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateStudio? typedOptimisticResult,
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
         document: documentNodeMutationEditUpdateStudio,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditUpdateStudio,
       );
}

extension ClientExtension$Mutation$EditUpdateStudio on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditUpdateStudio>>
  mutate$EditUpdateStudio(Options$Mutation$EditUpdateStudio options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditUpdateStudio>
  watchMutation$EditUpdateStudio(
    WatchOptions$Mutation$EditUpdateStudio options,
  ) => this.watchMutation(options);
}

class Mutation$EditUpdateStudio$HookResult {
  Mutation$EditUpdateStudio$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditUpdateStudio runMutation;

  final graphql.QueryResult<Mutation$EditUpdateStudio> result;
}

Mutation$EditUpdateStudio$HookResult useMutation$EditUpdateStudio([
  WidgetOptions$Mutation$EditUpdateStudio? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditUpdateStudio(),
  );
  return Mutation$EditUpdateStudio$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditUpdateStudio>
useWatchMutation$EditUpdateStudio(
  WatchOptions$Mutation$EditUpdateStudio options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditUpdateStudio
    extends graphql.MutationOptions<Mutation$EditUpdateStudio> {
  WidgetOptions$Mutation$EditUpdateStudio({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateStudio? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateStudio? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateStudio>? update,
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
                     : _parserFn$Mutation$EditUpdateStudio(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateStudio,
         parserFn: _parserFn$Mutation$EditUpdateStudio,
       );

  final OnMutationCompleted$Mutation$EditUpdateStudio? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditUpdateStudio =
    graphql.MultiSourceResult<Mutation$EditUpdateStudio> Function(
      Variables$Mutation$EditUpdateStudio, {
      Object? optimisticResult,
      Mutation$EditUpdateStudio? typedOptimisticResult,
    });
typedef Builder$Mutation$EditUpdateStudio = widgets.Widget Function(
  RunMutation$Mutation$EditUpdateStudio,
  graphql.QueryResult<Mutation$EditUpdateStudio>?,
);

class Mutation$EditUpdateStudio$Widget
    extends graphql_flutter.Mutation<Mutation$EditUpdateStudio> {
  Mutation$EditUpdateStudio$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditUpdateStudio? options,
    required Builder$Mutation$EditUpdateStudio builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditUpdateStudio(),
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

class Variables$Mutation$EditUpdateTag {
  factory Variables$Mutation$EditUpdateTag({
    required Input$TagUpdateInput input,
  }) => Variables$Mutation$EditUpdateTag._({r'input': input});

  Variables$Mutation$EditUpdateTag._(this._$data);

  factory Variables$Mutation$EditUpdateTag.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$TagUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditUpdateTag._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$TagUpdateInput get input => (_$data['input'] as Input$TagUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditUpdateTag<Variables$Mutation$EditUpdateTag>
  get copyWith => CopyWith$Variables$Mutation$EditUpdateTag(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditUpdateTag ||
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

abstract class CopyWith$Variables$Mutation$EditUpdateTag<TRes> {
  factory CopyWith$Variables$Mutation$EditUpdateTag(
    Variables$Mutation$EditUpdateTag instance,
    TRes Function(Variables$Mutation$EditUpdateTag) then,
  ) = _CopyWithImpl$Variables$Mutation$EditUpdateTag;

  factory CopyWith$Variables$Mutation$EditUpdateTag.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditUpdateTag;

  TRes call({Input$TagUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditUpdateTag<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateTag<TRes> {
  _CopyWithImpl$Variables$Mutation$EditUpdateTag(this._instance, this._then);

  final Variables$Mutation$EditUpdateTag _instance;

  final TRes Function(Variables$Mutation$EditUpdateTag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditUpdateTag._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$TagUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditUpdateTag<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateTag<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditUpdateTag(this._res);

  TRes _res;

  call({Input$TagUpdateInput? input}) => _res;
}

class Mutation$EditUpdateTag {
  Mutation$EditUpdateTag({this.tagUpdate, this.$__typename = 'Mutation'});

  factory Mutation$EditUpdateTag.fromJson(Map<String, dynamic> json) {
    final l$tagUpdate = json['tagUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditUpdateTag(
      tagUpdate: l$tagUpdate == null
          ? null
          : Fragment$TagEdit.fromJson((l$tagUpdate as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$TagEdit? tagUpdate;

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
    if (other is! Mutation$EditUpdateTag || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Mutation$EditUpdateTag on Mutation$EditUpdateTag {
  CopyWith$Mutation$EditUpdateTag<Mutation$EditUpdateTag> get copyWith =>
      CopyWith$Mutation$EditUpdateTag(this, (i) => i);
}

abstract class CopyWith$Mutation$EditUpdateTag<TRes> {
  factory CopyWith$Mutation$EditUpdateTag(
    Mutation$EditUpdateTag instance,
    TRes Function(Mutation$EditUpdateTag) then,
  ) = _CopyWithImpl$Mutation$EditUpdateTag;

  factory CopyWith$Mutation$EditUpdateTag.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditUpdateTag;

  TRes call({Fragment$TagEdit? tagUpdate, String? $__typename});
  CopyWith$Fragment$TagEdit<TRes> get tagUpdate;
}

class _CopyWithImpl$Mutation$EditUpdateTag<TRes>
    implements CopyWith$Mutation$EditUpdateTag<TRes> {
  _CopyWithImpl$Mutation$EditUpdateTag(this._instance, this._then);

  final Mutation$EditUpdateTag _instance;

  final TRes Function(Mutation$EditUpdateTag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? tagUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditUpdateTag(
      tagUpdate: tagUpdate == _undefined
          ? _instance.tagUpdate
          : (tagUpdate as Fragment$TagEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$TagEdit<TRes> get tagUpdate {
    final local$tagUpdate = _instance.tagUpdate;
    return local$tagUpdate == null
        ? CopyWith$Fragment$TagEdit.stub(_then(_instance))
        : CopyWith$Fragment$TagEdit(local$tagUpdate, (e) => call(tagUpdate: e));
  }
}

class _CopyWithStubImpl$Mutation$EditUpdateTag<TRes>
    implements CopyWith$Mutation$EditUpdateTag<TRes> {
  _CopyWithStubImpl$Mutation$EditUpdateTag(this._res);

  TRes _res;

  call({Fragment$TagEdit? tagUpdate, String? $__typename}) => _res;

  CopyWith$Fragment$TagEdit<TRes> get tagUpdate =>
      CopyWith$Fragment$TagEdit.stub(_res);
}

const documentNodeMutationEditUpdateTag = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditUpdateTag'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'TagUpdateInput'),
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
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'TagEdit'),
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
    fragmentDefinitionTagEdit,
    fragmentDefinitionEditStashId,
  ],
);
Mutation$EditUpdateTag _parserFn$Mutation$EditUpdateTag(
  Map<String, dynamic> data,
) => Mutation$EditUpdateTag.fromJson(data);
typedef OnMutationCompleted$Mutation$EditUpdateTag = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditUpdateTag?,
);

class Options$Mutation$EditUpdateTag
    extends graphql.MutationOptions<Mutation$EditUpdateTag> {
  Options$Mutation$EditUpdateTag({
    String? operationName,
    required Variables$Mutation$EditUpdateTag variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateTag? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateTag? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateTag>? update,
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
                 data == null ? null : _parserFn$Mutation$EditUpdateTag(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateTag,
         parserFn: _parserFn$Mutation$EditUpdateTag,
       );

  final OnMutationCompleted$Mutation$EditUpdateTag? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditUpdateTag
    extends graphql.WatchQueryOptions<Mutation$EditUpdateTag> {
  WatchOptions$Mutation$EditUpdateTag({
    String? operationName,
    required Variables$Mutation$EditUpdateTag variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateTag? typedOptimisticResult,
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
         document: documentNodeMutationEditUpdateTag,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditUpdateTag,
       );
}

extension ClientExtension$Mutation$EditUpdateTag on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditUpdateTag>> mutate$EditUpdateTag(
    Options$Mutation$EditUpdateTag options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditUpdateTag> watchMutation$EditUpdateTag(
    WatchOptions$Mutation$EditUpdateTag options,
  ) => this.watchMutation(options);
}

class Mutation$EditUpdateTag$HookResult {
  Mutation$EditUpdateTag$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditUpdateTag runMutation;

  final graphql.QueryResult<Mutation$EditUpdateTag> result;
}

Mutation$EditUpdateTag$HookResult useMutation$EditUpdateTag([
  WidgetOptions$Mutation$EditUpdateTag? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditUpdateTag(),
  );
  return Mutation$EditUpdateTag$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditUpdateTag> useWatchMutation$EditUpdateTag(
  WatchOptions$Mutation$EditUpdateTag options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditUpdateTag
    extends graphql.MutationOptions<Mutation$EditUpdateTag> {
  WidgetOptions$Mutation$EditUpdateTag({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateTag? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateTag? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateTag>? update,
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
                 data == null ? null : _parserFn$Mutation$EditUpdateTag(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateTag,
         parserFn: _parserFn$Mutation$EditUpdateTag,
       );

  final OnMutationCompleted$Mutation$EditUpdateTag? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditUpdateTag =
    graphql.MultiSourceResult<Mutation$EditUpdateTag> Function(
      Variables$Mutation$EditUpdateTag, {
      Object? optimisticResult,
      Mutation$EditUpdateTag? typedOptimisticResult,
    });
typedef Builder$Mutation$EditUpdateTag = widgets.Widget Function(
  RunMutation$Mutation$EditUpdateTag,
  graphql.QueryResult<Mutation$EditUpdateTag>?,
);

class Mutation$EditUpdateTag$Widget
    extends graphql_flutter.Mutation<Mutation$EditUpdateTag> {
  Mutation$EditUpdateTag$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditUpdateTag? options,
    required Builder$Mutation$EditUpdateTag builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditUpdateTag(),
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

class Variables$Mutation$EditUpdateGroup {
  factory Variables$Mutation$EditUpdateGroup({
    required Input$GroupUpdateInput input,
  }) => Variables$Mutation$EditUpdateGroup._({r'input': input});

  Variables$Mutation$EditUpdateGroup._(this._$data);

  factory Variables$Mutation$EditUpdateGroup.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GroupUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditUpdateGroup._(result$data);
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

  CopyWith$Variables$Mutation$EditUpdateGroup<
    Variables$Mutation$EditUpdateGroup
  >
  get copyWith => CopyWith$Variables$Mutation$EditUpdateGroup(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditUpdateGroup ||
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

abstract class CopyWith$Variables$Mutation$EditUpdateGroup<TRes> {
  factory CopyWith$Variables$Mutation$EditUpdateGroup(
    Variables$Mutation$EditUpdateGroup instance,
    TRes Function(Variables$Mutation$EditUpdateGroup) then,
  ) = _CopyWithImpl$Variables$Mutation$EditUpdateGroup;

  factory CopyWith$Variables$Mutation$EditUpdateGroup.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditUpdateGroup;

  TRes call({Input$GroupUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditUpdateGroup<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateGroup<TRes> {
  _CopyWithImpl$Variables$Mutation$EditUpdateGroup(this._instance, this._then);

  final Variables$Mutation$EditUpdateGroup _instance;

  final TRes Function(Variables$Mutation$EditUpdateGroup) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditUpdateGroup._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GroupUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditUpdateGroup<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateGroup<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditUpdateGroup(this._res);

  TRes _res;

  call({Input$GroupUpdateInput? input}) => _res;
}

class Mutation$EditUpdateGroup {
  Mutation$EditUpdateGroup({this.groupUpdate, this.$__typename = 'Mutation'});

  factory Mutation$EditUpdateGroup.fromJson(Map<String, dynamic> json) {
    final l$groupUpdate = json['groupUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditUpdateGroup(
      groupUpdate: l$groupUpdate == null
          ? null
          : Fragment$GroupEdit.fromJson(
              (l$groupUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$GroupEdit? groupUpdate;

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
    if (other is! Mutation$EditUpdateGroup ||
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

extension UtilityExtension$Mutation$EditUpdateGroup
    on Mutation$EditUpdateGroup {
  CopyWith$Mutation$EditUpdateGroup<Mutation$EditUpdateGroup> get copyWith =>
      CopyWith$Mutation$EditUpdateGroup(this, (i) => i);
}

abstract class CopyWith$Mutation$EditUpdateGroup<TRes> {
  factory CopyWith$Mutation$EditUpdateGroup(
    Mutation$EditUpdateGroup instance,
    TRes Function(Mutation$EditUpdateGroup) then,
  ) = _CopyWithImpl$Mutation$EditUpdateGroup;

  factory CopyWith$Mutation$EditUpdateGroup.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditUpdateGroup;

  TRes call({Fragment$GroupEdit? groupUpdate, String? $__typename});
  CopyWith$Fragment$GroupEdit<TRes> get groupUpdate;
}

class _CopyWithImpl$Mutation$EditUpdateGroup<TRes>
    implements CopyWith$Mutation$EditUpdateGroup<TRes> {
  _CopyWithImpl$Mutation$EditUpdateGroup(this._instance, this._then);

  final Mutation$EditUpdateGroup _instance;

  final TRes Function(Mutation$EditUpdateGroup) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? groupUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditUpdateGroup(
      groupUpdate: groupUpdate == _undefined
          ? _instance.groupUpdate
          : (groupUpdate as Fragment$GroupEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GroupEdit<TRes> get groupUpdate {
    final local$groupUpdate = _instance.groupUpdate;
    return local$groupUpdate == null
        ? CopyWith$Fragment$GroupEdit.stub(_then(_instance))
        : CopyWith$Fragment$GroupEdit(
            local$groupUpdate,
            (e) => call(groupUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$EditUpdateGroup<TRes>
    implements CopyWith$Mutation$EditUpdateGroup<TRes> {
  _CopyWithStubImpl$Mutation$EditUpdateGroup(this._res);

  TRes _res;

  call({Fragment$GroupEdit? groupUpdate, String? $__typename}) => _res;

  CopyWith$Fragment$GroupEdit<TRes> get groupUpdate =>
      CopyWith$Fragment$GroupEdit.stub(_res);
}

const documentNodeMutationEditUpdateGroup = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditUpdateGroup'),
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
                FragmentSpreadNode(
                  name: NameNode(value: 'GroupEdit'),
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
    fragmentDefinitionGroupEdit,
  ],
);
Mutation$EditUpdateGroup _parserFn$Mutation$EditUpdateGroup(
  Map<String, dynamic> data,
) => Mutation$EditUpdateGroup.fromJson(data);
typedef OnMutationCompleted$Mutation$EditUpdateGroup = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditUpdateGroup?,
);

class Options$Mutation$EditUpdateGroup
    extends graphql.MutationOptions<Mutation$EditUpdateGroup> {
  Options$Mutation$EditUpdateGroup({
    String? operationName,
    required Variables$Mutation$EditUpdateGroup variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateGroup? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateGroup? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateGroup>? update,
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
                 data == null ? null : _parserFn$Mutation$EditUpdateGroup(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateGroup,
         parserFn: _parserFn$Mutation$EditUpdateGroup,
       );

  final OnMutationCompleted$Mutation$EditUpdateGroup? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditUpdateGroup
    extends graphql.WatchQueryOptions<Mutation$EditUpdateGroup> {
  WatchOptions$Mutation$EditUpdateGroup({
    String? operationName,
    required Variables$Mutation$EditUpdateGroup variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateGroup? typedOptimisticResult,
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
         document: documentNodeMutationEditUpdateGroup,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditUpdateGroup,
       );
}

extension ClientExtension$Mutation$EditUpdateGroup on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditUpdateGroup>> mutate$EditUpdateGroup(
    Options$Mutation$EditUpdateGroup options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditUpdateGroup>
  watchMutation$EditUpdateGroup(
    WatchOptions$Mutation$EditUpdateGroup options,
  ) => this.watchMutation(options);
}

class Mutation$EditUpdateGroup$HookResult {
  Mutation$EditUpdateGroup$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditUpdateGroup runMutation;

  final graphql.QueryResult<Mutation$EditUpdateGroup> result;
}

Mutation$EditUpdateGroup$HookResult useMutation$EditUpdateGroup([
  WidgetOptions$Mutation$EditUpdateGroup? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditUpdateGroup(),
  );
  return Mutation$EditUpdateGroup$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditUpdateGroup>
useWatchMutation$EditUpdateGroup(
  WatchOptions$Mutation$EditUpdateGroup options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditUpdateGroup
    extends graphql.MutationOptions<Mutation$EditUpdateGroup> {
  WidgetOptions$Mutation$EditUpdateGroup({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateGroup? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateGroup? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateGroup>? update,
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
                 data == null ? null : _parserFn$Mutation$EditUpdateGroup(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateGroup,
         parserFn: _parserFn$Mutation$EditUpdateGroup,
       );

  final OnMutationCompleted$Mutation$EditUpdateGroup? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditUpdateGroup =
    graphql.MultiSourceResult<Mutation$EditUpdateGroup> Function(
      Variables$Mutation$EditUpdateGroup, {
      Object? optimisticResult,
      Mutation$EditUpdateGroup? typedOptimisticResult,
    });
typedef Builder$Mutation$EditUpdateGroup = widgets.Widget Function(
  RunMutation$Mutation$EditUpdateGroup,
  graphql.QueryResult<Mutation$EditUpdateGroup>?,
);

class Mutation$EditUpdateGroup$Widget
    extends graphql_flutter.Mutation<Mutation$EditUpdateGroup> {
  Mutation$EditUpdateGroup$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditUpdateGroup? options,
    required Builder$Mutation$EditUpdateGroup builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditUpdateGroup(),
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

class Variables$Mutation$EditUpdateGallery {
  factory Variables$Mutation$EditUpdateGallery({
    required Input$GalleryUpdateInput input,
  }) => Variables$Mutation$EditUpdateGallery._({r'input': input});

  Variables$Mutation$EditUpdateGallery._(this._$data);

  factory Variables$Mutation$EditUpdateGallery.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditUpdateGallery._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryUpdateInput get input =>
      (_$data['input'] as Input$GalleryUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditUpdateGallery<
    Variables$Mutation$EditUpdateGallery
  >
  get copyWith => CopyWith$Variables$Mutation$EditUpdateGallery(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditUpdateGallery ||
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

abstract class CopyWith$Variables$Mutation$EditUpdateGallery<TRes> {
  factory CopyWith$Variables$Mutation$EditUpdateGallery(
    Variables$Mutation$EditUpdateGallery instance,
    TRes Function(Variables$Mutation$EditUpdateGallery) then,
  ) = _CopyWithImpl$Variables$Mutation$EditUpdateGallery;

  factory CopyWith$Variables$Mutation$EditUpdateGallery.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditUpdateGallery;

  TRes call({Input$GalleryUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditUpdateGallery<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateGallery<TRes> {
  _CopyWithImpl$Variables$Mutation$EditUpdateGallery(
    this._instance,
    this._then,
  );

  final Variables$Mutation$EditUpdateGallery _instance;

  final TRes Function(Variables$Mutation$EditUpdateGallery) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditUpdateGallery._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GalleryUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditUpdateGallery<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateGallery<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditUpdateGallery(this._res);

  TRes _res;

  call({Input$GalleryUpdateInput? input}) => _res;
}

class Mutation$EditUpdateGallery {
  Mutation$EditUpdateGallery({
    this.galleryUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditUpdateGallery.fromJson(Map<String, dynamic> json) {
    final l$galleryUpdate = json['galleryUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditUpdateGallery(
      galleryUpdate: l$galleryUpdate == null
          ? null
          : Fragment$GalleryEdit.fromJson(
              (l$galleryUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$GalleryEdit? galleryUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleryUpdate = galleryUpdate;
    _resultData['galleryUpdate'] = l$galleryUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleryUpdate = galleryUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$galleryUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditUpdateGallery ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleryUpdate = galleryUpdate;
    final lOther$galleryUpdate = other.galleryUpdate;
    if (l$galleryUpdate != lOther$galleryUpdate) {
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

extension UtilityExtension$Mutation$EditUpdateGallery
    on Mutation$EditUpdateGallery {
  CopyWith$Mutation$EditUpdateGallery<Mutation$EditUpdateGallery>
  get copyWith => CopyWith$Mutation$EditUpdateGallery(this, (i) => i);
}

abstract class CopyWith$Mutation$EditUpdateGallery<TRes> {
  factory CopyWith$Mutation$EditUpdateGallery(
    Mutation$EditUpdateGallery instance,
    TRes Function(Mutation$EditUpdateGallery) then,
  ) = _CopyWithImpl$Mutation$EditUpdateGallery;

  factory CopyWith$Mutation$EditUpdateGallery.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditUpdateGallery;

  TRes call({Fragment$GalleryEdit? galleryUpdate, String? $__typename});
  CopyWith$Fragment$GalleryEdit<TRes> get galleryUpdate;
}

class _CopyWithImpl$Mutation$EditUpdateGallery<TRes>
    implements CopyWith$Mutation$EditUpdateGallery<TRes> {
  _CopyWithImpl$Mutation$EditUpdateGallery(this._instance, this._then);

  final Mutation$EditUpdateGallery _instance;

  final TRes Function(Mutation$EditUpdateGallery) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleryUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditUpdateGallery(
      galleryUpdate: galleryUpdate == _undefined
          ? _instance.galleryUpdate
          : (galleryUpdate as Fragment$GalleryEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GalleryEdit<TRes> get galleryUpdate {
    final local$galleryUpdate = _instance.galleryUpdate;
    return local$galleryUpdate == null
        ? CopyWith$Fragment$GalleryEdit.stub(_then(_instance))
        : CopyWith$Fragment$GalleryEdit(
            local$galleryUpdate,
            (e) => call(galleryUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$EditUpdateGallery<TRes>
    implements CopyWith$Mutation$EditUpdateGallery<TRes> {
  _CopyWithStubImpl$Mutation$EditUpdateGallery(this._res);

  TRes _res;

  call({Fragment$GalleryEdit? galleryUpdate, String? $__typename}) => _res;

  CopyWith$Fragment$GalleryEdit<TRes> get galleryUpdate =>
      CopyWith$Fragment$GalleryEdit.stub(_res);
}

const documentNodeMutationEditUpdateGallery = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditUpdateGallery'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryUpdateInput'),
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
            name: NameNode(value: 'galleryUpdate'),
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
                  name: NameNode(value: 'GalleryEdit'),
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
    fragmentDefinitionGalleryEdit,
  ],
);
Mutation$EditUpdateGallery _parserFn$Mutation$EditUpdateGallery(
  Map<String, dynamic> data,
) => Mutation$EditUpdateGallery.fromJson(data);
typedef OnMutationCompleted$Mutation$EditUpdateGallery =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$EditUpdateGallery?);

class Options$Mutation$EditUpdateGallery
    extends graphql.MutationOptions<Mutation$EditUpdateGallery> {
  Options$Mutation$EditUpdateGallery({
    String? operationName,
    required Variables$Mutation$EditUpdateGallery variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateGallery? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateGallery? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateGallery>? update,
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
                     : _parserFn$Mutation$EditUpdateGallery(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateGallery,
         parserFn: _parserFn$Mutation$EditUpdateGallery,
       );

  final OnMutationCompleted$Mutation$EditUpdateGallery? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditUpdateGallery
    extends graphql.WatchQueryOptions<Mutation$EditUpdateGallery> {
  WatchOptions$Mutation$EditUpdateGallery({
    String? operationName,
    required Variables$Mutation$EditUpdateGallery variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateGallery? typedOptimisticResult,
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
         document: documentNodeMutationEditUpdateGallery,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditUpdateGallery,
       );
}

extension ClientExtension$Mutation$EditUpdateGallery on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditUpdateGallery>>
  mutate$EditUpdateGallery(Options$Mutation$EditUpdateGallery options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditUpdateGallery>
  watchMutation$EditUpdateGallery(
    WatchOptions$Mutation$EditUpdateGallery options,
  ) => this.watchMutation(options);
}

class Mutation$EditUpdateGallery$HookResult {
  Mutation$EditUpdateGallery$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditUpdateGallery runMutation;

  final graphql.QueryResult<Mutation$EditUpdateGallery> result;
}

Mutation$EditUpdateGallery$HookResult useMutation$EditUpdateGallery([
  WidgetOptions$Mutation$EditUpdateGallery? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditUpdateGallery(),
  );
  return Mutation$EditUpdateGallery$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditUpdateGallery>
useWatchMutation$EditUpdateGallery(
  WatchOptions$Mutation$EditUpdateGallery options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditUpdateGallery
    extends graphql.MutationOptions<Mutation$EditUpdateGallery> {
  WidgetOptions$Mutation$EditUpdateGallery({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateGallery? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateGallery? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateGallery>? update,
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
                     : _parserFn$Mutation$EditUpdateGallery(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateGallery,
         parserFn: _parserFn$Mutation$EditUpdateGallery,
       );

  final OnMutationCompleted$Mutation$EditUpdateGallery? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditUpdateGallery =
    graphql.MultiSourceResult<Mutation$EditUpdateGallery> Function(
      Variables$Mutation$EditUpdateGallery, {
      Object? optimisticResult,
      Mutation$EditUpdateGallery? typedOptimisticResult,
    });
typedef Builder$Mutation$EditUpdateGallery = widgets.Widget Function(
  RunMutation$Mutation$EditUpdateGallery,
  graphql.QueryResult<Mutation$EditUpdateGallery>?,
);

class Mutation$EditUpdateGallery$Widget
    extends graphql_flutter.Mutation<Mutation$EditUpdateGallery> {
  Mutation$EditUpdateGallery$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditUpdateGallery? options,
    required Builder$Mutation$EditUpdateGallery builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditUpdateGallery(),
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

class Variables$Mutation$EditUpdateImage {
  factory Variables$Mutation$EditUpdateImage({
    required Input$ImageUpdateInput input,
  }) => Variables$Mutation$EditUpdateImage._({r'input': input});

  Variables$Mutation$EditUpdateImage._(this._$data);

  factory Variables$Mutation$EditUpdateImage.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$ImageUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditUpdateImage._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ImageUpdateInput get input =>
      (_$data['input'] as Input$ImageUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditUpdateImage<
    Variables$Mutation$EditUpdateImage
  >
  get copyWith => CopyWith$Variables$Mutation$EditUpdateImage(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditUpdateImage ||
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

abstract class CopyWith$Variables$Mutation$EditUpdateImage<TRes> {
  factory CopyWith$Variables$Mutation$EditUpdateImage(
    Variables$Mutation$EditUpdateImage instance,
    TRes Function(Variables$Mutation$EditUpdateImage) then,
  ) = _CopyWithImpl$Variables$Mutation$EditUpdateImage;

  factory CopyWith$Variables$Mutation$EditUpdateImage.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditUpdateImage;

  TRes call({Input$ImageUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditUpdateImage<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateImage<TRes> {
  _CopyWithImpl$Variables$Mutation$EditUpdateImage(this._instance, this._then);

  final Variables$Mutation$EditUpdateImage _instance;

  final TRes Function(Variables$Mutation$EditUpdateImage) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditUpdateImage._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$ImageUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditUpdateImage<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateImage<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditUpdateImage(this._res);

  TRes _res;

  call({Input$ImageUpdateInput? input}) => _res;
}

class Mutation$EditUpdateImage {
  Mutation$EditUpdateImage({this.imageUpdate, this.$__typename = 'Mutation'});

  factory Mutation$EditUpdateImage.fromJson(Map<String, dynamic> json) {
    final l$imageUpdate = json['imageUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditUpdateImage(
      imageUpdate: l$imageUpdate == null
          ? null
          : Fragment$ImageEdit.fromJson(
              (l$imageUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$ImageEdit? imageUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$imageUpdate = imageUpdate;
    _resultData['imageUpdate'] = l$imageUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$imageUpdate = imageUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$imageUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditUpdateImage ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$imageUpdate = imageUpdate;
    final lOther$imageUpdate = other.imageUpdate;
    if (l$imageUpdate != lOther$imageUpdate) {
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

extension UtilityExtension$Mutation$EditUpdateImage
    on Mutation$EditUpdateImage {
  CopyWith$Mutation$EditUpdateImage<Mutation$EditUpdateImage> get copyWith =>
      CopyWith$Mutation$EditUpdateImage(this, (i) => i);
}

abstract class CopyWith$Mutation$EditUpdateImage<TRes> {
  factory CopyWith$Mutation$EditUpdateImage(
    Mutation$EditUpdateImage instance,
    TRes Function(Mutation$EditUpdateImage) then,
  ) = _CopyWithImpl$Mutation$EditUpdateImage;

  factory CopyWith$Mutation$EditUpdateImage.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditUpdateImage;

  TRes call({Fragment$ImageEdit? imageUpdate, String? $__typename});
  CopyWith$Fragment$ImageEdit<TRes> get imageUpdate;
}

class _CopyWithImpl$Mutation$EditUpdateImage<TRes>
    implements CopyWith$Mutation$EditUpdateImage<TRes> {
  _CopyWithImpl$Mutation$EditUpdateImage(this._instance, this._then);

  final Mutation$EditUpdateImage _instance;

  final TRes Function(Mutation$EditUpdateImage) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? imageUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditUpdateImage(
      imageUpdate: imageUpdate == _undefined
          ? _instance.imageUpdate
          : (imageUpdate as Fragment$ImageEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ImageEdit<TRes> get imageUpdate {
    final local$imageUpdate = _instance.imageUpdate;
    return local$imageUpdate == null
        ? CopyWith$Fragment$ImageEdit.stub(_then(_instance))
        : CopyWith$Fragment$ImageEdit(
            local$imageUpdate,
            (e) => call(imageUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$EditUpdateImage<TRes>
    implements CopyWith$Mutation$EditUpdateImage<TRes> {
  _CopyWithStubImpl$Mutation$EditUpdateImage(this._res);

  TRes _res;

  call({Fragment$ImageEdit? imageUpdate, String? $__typename}) => _res;

  CopyWith$Fragment$ImageEdit<TRes> get imageUpdate =>
      CopyWith$Fragment$ImageEdit.stub(_res);
}

const documentNodeMutationEditUpdateImage = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditUpdateImage'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ImageUpdateInput'),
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
            name: NameNode(value: 'imageUpdate'),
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
                  name: NameNode(value: 'ImageEdit'),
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
    fragmentDefinitionImageEdit,
  ],
);
Mutation$EditUpdateImage _parserFn$Mutation$EditUpdateImage(
  Map<String, dynamic> data,
) => Mutation$EditUpdateImage.fromJson(data);
typedef OnMutationCompleted$Mutation$EditUpdateImage = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditUpdateImage?,
);

class Options$Mutation$EditUpdateImage
    extends graphql.MutationOptions<Mutation$EditUpdateImage> {
  Options$Mutation$EditUpdateImage({
    String? operationName,
    required Variables$Mutation$EditUpdateImage variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateImage? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateImage? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateImage>? update,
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
                 data == null ? null : _parserFn$Mutation$EditUpdateImage(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateImage,
         parserFn: _parserFn$Mutation$EditUpdateImage,
       );

  final OnMutationCompleted$Mutation$EditUpdateImage? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditUpdateImage
    extends graphql.WatchQueryOptions<Mutation$EditUpdateImage> {
  WatchOptions$Mutation$EditUpdateImage({
    String? operationName,
    required Variables$Mutation$EditUpdateImage variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateImage? typedOptimisticResult,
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
         document: documentNodeMutationEditUpdateImage,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditUpdateImage,
       );
}

extension ClientExtension$Mutation$EditUpdateImage on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditUpdateImage>> mutate$EditUpdateImage(
    Options$Mutation$EditUpdateImage options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditUpdateImage>
  watchMutation$EditUpdateImage(
    WatchOptions$Mutation$EditUpdateImage options,
  ) => this.watchMutation(options);
}

class Mutation$EditUpdateImage$HookResult {
  Mutation$EditUpdateImage$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditUpdateImage runMutation;

  final graphql.QueryResult<Mutation$EditUpdateImage> result;
}

Mutation$EditUpdateImage$HookResult useMutation$EditUpdateImage([
  WidgetOptions$Mutation$EditUpdateImage? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditUpdateImage(),
  );
  return Mutation$EditUpdateImage$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditUpdateImage>
useWatchMutation$EditUpdateImage(
  WatchOptions$Mutation$EditUpdateImage options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditUpdateImage
    extends graphql.MutationOptions<Mutation$EditUpdateImage> {
  WidgetOptions$Mutation$EditUpdateImage({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateImage? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateImage? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateImage>? update,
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
                 data == null ? null : _parserFn$Mutation$EditUpdateImage(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateImage,
         parserFn: _parserFn$Mutation$EditUpdateImage,
       );

  final OnMutationCompleted$Mutation$EditUpdateImage? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditUpdateImage =
    graphql.MultiSourceResult<Mutation$EditUpdateImage> Function(
      Variables$Mutation$EditUpdateImage, {
      Object? optimisticResult,
      Mutation$EditUpdateImage? typedOptimisticResult,
    });
typedef Builder$Mutation$EditUpdateImage = widgets.Widget Function(
  RunMutation$Mutation$EditUpdateImage,
  graphql.QueryResult<Mutation$EditUpdateImage>?,
);

class Mutation$EditUpdateImage$Widget
    extends graphql_flutter.Mutation<Mutation$EditUpdateImage> {
  Mutation$EditUpdateImage$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditUpdateImage? options,
    required Builder$Mutation$EditUpdateImage builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditUpdateImage(),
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

class Variables$Mutation$EditUpdateMarker {
  factory Variables$Mutation$EditUpdateMarker({
    required Input$SceneMarkerUpdateInput input,
  }) => Variables$Mutation$EditUpdateMarker._({r'input': input});

  Variables$Mutation$EditUpdateMarker._(this._$data);

  factory Variables$Mutation$EditUpdateMarker.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$SceneMarkerUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditUpdateMarker._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$SceneMarkerUpdateInput get input =>
      (_$data['input'] as Input$SceneMarkerUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditUpdateMarker<
    Variables$Mutation$EditUpdateMarker
  >
  get copyWith => CopyWith$Variables$Mutation$EditUpdateMarker(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditUpdateMarker ||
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

abstract class CopyWith$Variables$Mutation$EditUpdateMarker<TRes> {
  factory CopyWith$Variables$Mutation$EditUpdateMarker(
    Variables$Mutation$EditUpdateMarker instance,
    TRes Function(Variables$Mutation$EditUpdateMarker) then,
  ) = _CopyWithImpl$Variables$Mutation$EditUpdateMarker;

  factory CopyWith$Variables$Mutation$EditUpdateMarker.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditUpdateMarker;

  TRes call({Input$SceneMarkerUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditUpdateMarker<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateMarker<TRes> {
  _CopyWithImpl$Variables$Mutation$EditUpdateMarker(this._instance, this._then);

  final Variables$Mutation$EditUpdateMarker _instance;

  final TRes Function(Variables$Mutation$EditUpdateMarker) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditUpdateMarker._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$SceneMarkerUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditUpdateMarker<TRes>
    implements CopyWith$Variables$Mutation$EditUpdateMarker<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditUpdateMarker(this._res);

  TRes _res;

  call({Input$SceneMarkerUpdateInput? input}) => _res;
}

class Mutation$EditUpdateMarker {
  Mutation$EditUpdateMarker({
    this.sceneMarkerUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditUpdateMarker.fromJson(Map<String, dynamic> json) {
    final l$sceneMarkerUpdate = json['sceneMarkerUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditUpdateMarker(
      sceneMarkerUpdate: l$sceneMarkerUpdate == null
          ? null
          : Fragment$MarkerEdit.fromJson(
              (l$sceneMarkerUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$MarkerEdit? sceneMarkerUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneMarkerUpdate = sceneMarkerUpdate;
    _resultData['sceneMarkerUpdate'] = l$sceneMarkerUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneMarkerUpdate = sceneMarkerUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneMarkerUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditUpdateMarker ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneMarkerUpdate = sceneMarkerUpdate;
    final lOther$sceneMarkerUpdate = other.sceneMarkerUpdate;
    if (l$sceneMarkerUpdate != lOther$sceneMarkerUpdate) {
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

extension UtilityExtension$Mutation$EditUpdateMarker
    on Mutation$EditUpdateMarker {
  CopyWith$Mutation$EditUpdateMarker<Mutation$EditUpdateMarker> get copyWith =>
      CopyWith$Mutation$EditUpdateMarker(this, (i) => i);
}

abstract class CopyWith$Mutation$EditUpdateMarker<TRes> {
  factory CopyWith$Mutation$EditUpdateMarker(
    Mutation$EditUpdateMarker instance,
    TRes Function(Mutation$EditUpdateMarker) then,
  ) = _CopyWithImpl$Mutation$EditUpdateMarker;

  factory CopyWith$Mutation$EditUpdateMarker.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditUpdateMarker;

  TRes call({Fragment$MarkerEdit? sceneMarkerUpdate, String? $__typename});
  CopyWith$Fragment$MarkerEdit<TRes> get sceneMarkerUpdate;
}

class _CopyWithImpl$Mutation$EditUpdateMarker<TRes>
    implements CopyWith$Mutation$EditUpdateMarker<TRes> {
  _CopyWithImpl$Mutation$EditUpdateMarker(this._instance, this._then);

  final Mutation$EditUpdateMarker _instance;

  final TRes Function(Mutation$EditUpdateMarker) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneMarkerUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditUpdateMarker(
      sceneMarkerUpdate: sceneMarkerUpdate == _undefined
          ? _instance.sceneMarkerUpdate
          : (sceneMarkerUpdate as Fragment$MarkerEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$MarkerEdit<TRes> get sceneMarkerUpdate {
    final local$sceneMarkerUpdate = _instance.sceneMarkerUpdate;
    return local$sceneMarkerUpdate == null
        ? CopyWith$Fragment$MarkerEdit.stub(_then(_instance))
        : CopyWith$Fragment$MarkerEdit(
            local$sceneMarkerUpdate,
            (e) => call(sceneMarkerUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$EditUpdateMarker<TRes>
    implements CopyWith$Mutation$EditUpdateMarker<TRes> {
  _CopyWithStubImpl$Mutation$EditUpdateMarker(this._res);

  TRes _res;

  call({Fragment$MarkerEdit? sceneMarkerUpdate, String? $__typename}) => _res;

  CopyWith$Fragment$MarkerEdit<TRes> get sceneMarkerUpdate =>
      CopyWith$Fragment$MarkerEdit.stub(_res);
}

const documentNodeMutationEditUpdateMarker = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditUpdateMarker'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneMarkerUpdateInput'),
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
            name: NameNode(value: 'sceneMarkerUpdate'),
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
                  name: NameNode(value: 'MarkerEdit'),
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
    fragmentDefinitionMarkerEdit,
  ],
);
Mutation$EditUpdateMarker _parserFn$Mutation$EditUpdateMarker(
  Map<String, dynamic> data,
) => Mutation$EditUpdateMarker.fromJson(data);
typedef OnMutationCompleted$Mutation$EditUpdateMarker = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditUpdateMarker?,
);

class Options$Mutation$EditUpdateMarker
    extends graphql.MutationOptions<Mutation$EditUpdateMarker> {
  Options$Mutation$EditUpdateMarker({
    String? operationName,
    required Variables$Mutation$EditUpdateMarker variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateMarker? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateMarker? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateMarker>? update,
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
                     : _parserFn$Mutation$EditUpdateMarker(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateMarker,
         parserFn: _parserFn$Mutation$EditUpdateMarker,
       );

  final OnMutationCompleted$Mutation$EditUpdateMarker? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditUpdateMarker
    extends graphql.WatchQueryOptions<Mutation$EditUpdateMarker> {
  WatchOptions$Mutation$EditUpdateMarker({
    String? operationName,
    required Variables$Mutation$EditUpdateMarker variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateMarker? typedOptimisticResult,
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
         document: documentNodeMutationEditUpdateMarker,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditUpdateMarker,
       );
}

extension ClientExtension$Mutation$EditUpdateMarker on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditUpdateMarker>>
  mutate$EditUpdateMarker(Options$Mutation$EditUpdateMarker options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditUpdateMarker>
  watchMutation$EditUpdateMarker(
    WatchOptions$Mutation$EditUpdateMarker options,
  ) => this.watchMutation(options);
}

class Mutation$EditUpdateMarker$HookResult {
  Mutation$EditUpdateMarker$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditUpdateMarker runMutation;

  final graphql.QueryResult<Mutation$EditUpdateMarker> result;
}

Mutation$EditUpdateMarker$HookResult useMutation$EditUpdateMarker([
  WidgetOptions$Mutation$EditUpdateMarker? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditUpdateMarker(),
  );
  return Mutation$EditUpdateMarker$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditUpdateMarker>
useWatchMutation$EditUpdateMarker(
  WatchOptions$Mutation$EditUpdateMarker options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditUpdateMarker
    extends graphql.MutationOptions<Mutation$EditUpdateMarker> {
  WidgetOptions$Mutation$EditUpdateMarker({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditUpdateMarker? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditUpdateMarker? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditUpdateMarker>? update,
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
                     : _parserFn$Mutation$EditUpdateMarker(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditUpdateMarker,
         parserFn: _parserFn$Mutation$EditUpdateMarker,
       );

  final OnMutationCompleted$Mutation$EditUpdateMarker? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditUpdateMarker =
    graphql.MultiSourceResult<Mutation$EditUpdateMarker> Function(
      Variables$Mutation$EditUpdateMarker, {
      Object? optimisticResult,
      Mutation$EditUpdateMarker? typedOptimisticResult,
    });
typedef Builder$Mutation$EditUpdateMarker = widgets.Widget Function(
  RunMutation$Mutation$EditUpdateMarker,
  graphql.QueryResult<Mutation$EditUpdateMarker>?,
);

class Mutation$EditUpdateMarker$Widget
    extends graphql_flutter.Mutation<Mutation$EditUpdateMarker> {
  Mutation$EditUpdateMarker$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditUpdateMarker? options,
    required Builder$Mutation$EditUpdateMarker builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditUpdateMarker(),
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

class Variables$Mutation$EditCreatePerformer {
  factory Variables$Mutation$EditCreatePerformer({
    required Input$PerformerCreateInput input,
  }) => Variables$Mutation$EditCreatePerformer._({r'input': input});

  Variables$Mutation$EditCreatePerformer._(this._$data);

  factory Variables$Mutation$EditCreatePerformer.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$PerformerCreateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditCreatePerformer._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$PerformerCreateInput get input =>
      (_$data['input'] as Input$PerformerCreateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditCreatePerformer<
    Variables$Mutation$EditCreatePerformer
  >
  get copyWith =>
      CopyWith$Variables$Mutation$EditCreatePerformer(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditCreatePerformer ||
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

abstract class CopyWith$Variables$Mutation$EditCreatePerformer<TRes> {
  factory CopyWith$Variables$Mutation$EditCreatePerformer(
    Variables$Mutation$EditCreatePerformer instance,
    TRes Function(Variables$Mutation$EditCreatePerformer) then,
  ) = _CopyWithImpl$Variables$Mutation$EditCreatePerformer;

  factory CopyWith$Variables$Mutation$EditCreatePerformer.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditCreatePerformer;

  TRes call({Input$PerformerCreateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditCreatePerformer<TRes>
    implements CopyWith$Variables$Mutation$EditCreatePerformer<TRes> {
  _CopyWithImpl$Variables$Mutation$EditCreatePerformer(
    this._instance,
    this._then,
  );

  final Variables$Mutation$EditCreatePerformer _instance;

  final TRes Function(Variables$Mutation$EditCreatePerformer) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditCreatePerformer._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$PerformerCreateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditCreatePerformer<TRes>
    implements CopyWith$Variables$Mutation$EditCreatePerformer<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditCreatePerformer(this._res);

  TRes _res;

  call({Input$PerformerCreateInput? input}) => _res;
}

class Mutation$EditCreatePerformer {
  Mutation$EditCreatePerformer({
    this.performerCreate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditCreatePerformer.fromJson(Map<String, dynamic> json) {
    final l$performerCreate = json['performerCreate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditCreatePerformer(
      performerCreate: l$performerCreate == null
          ? null
          : Fragment$PerformerEdit.fromJson(
              (l$performerCreate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$PerformerEdit? performerCreate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performerCreate = performerCreate;
    _resultData['performerCreate'] = l$performerCreate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performerCreate = performerCreate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$performerCreate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditCreatePerformer ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$performerCreate = performerCreate;
    final lOther$performerCreate = other.performerCreate;
    if (l$performerCreate != lOther$performerCreate) {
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

extension UtilityExtension$Mutation$EditCreatePerformer
    on Mutation$EditCreatePerformer {
  CopyWith$Mutation$EditCreatePerformer<Mutation$EditCreatePerformer>
  get copyWith => CopyWith$Mutation$EditCreatePerformer(this, (i) => i);
}

abstract class CopyWith$Mutation$EditCreatePerformer<TRes> {
  factory CopyWith$Mutation$EditCreatePerformer(
    Mutation$EditCreatePerformer instance,
    TRes Function(Mutation$EditCreatePerformer) then,
  ) = _CopyWithImpl$Mutation$EditCreatePerformer;

  factory CopyWith$Mutation$EditCreatePerformer.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditCreatePerformer;

  TRes call({Fragment$PerformerEdit? performerCreate, String? $__typename});
  CopyWith$Fragment$PerformerEdit<TRes> get performerCreate;
}

class _CopyWithImpl$Mutation$EditCreatePerformer<TRes>
    implements CopyWith$Mutation$EditCreatePerformer<TRes> {
  _CopyWithImpl$Mutation$EditCreatePerformer(this._instance, this._then);

  final Mutation$EditCreatePerformer _instance;

  final TRes Function(Mutation$EditCreatePerformer) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performerCreate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditCreatePerformer(
      performerCreate: performerCreate == _undefined
          ? _instance.performerCreate
          : (performerCreate as Fragment$PerformerEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$PerformerEdit<TRes> get performerCreate {
    final local$performerCreate = _instance.performerCreate;
    return local$performerCreate == null
        ? CopyWith$Fragment$PerformerEdit.stub(_then(_instance))
        : CopyWith$Fragment$PerformerEdit(
            local$performerCreate,
            (e) => call(performerCreate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$EditCreatePerformer<TRes>
    implements CopyWith$Mutation$EditCreatePerformer<TRes> {
  _CopyWithStubImpl$Mutation$EditCreatePerformer(this._res);

  TRes _res;

  call({Fragment$PerformerEdit? performerCreate, String? $__typename}) => _res;

  CopyWith$Fragment$PerformerEdit<TRes> get performerCreate =>
      CopyWith$Fragment$PerformerEdit.stub(_res);
}

const documentNodeMutationEditCreatePerformer = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditCreatePerformer'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'PerformerCreateInput'),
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
            name: NameNode(value: 'performerCreate'),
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
                  name: NameNode(value: 'PerformerEdit'),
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
    fragmentDefinitionPerformerEdit,
    fragmentDefinitionEditStashId,
  ],
);
Mutation$EditCreatePerformer _parserFn$Mutation$EditCreatePerformer(
  Map<String, dynamic> data,
) => Mutation$EditCreatePerformer.fromJson(data);
typedef OnMutationCompleted$Mutation$EditCreatePerformer =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$EditCreatePerformer?,
    );

class Options$Mutation$EditCreatePerformer
    extends graphql.MutationOptions<Mutation$EditCreatePerformer> {
  Options$Mutation$EditCreatePerformer({
    String? operationName,
    required Variables$Mutation$EditCreatePerformer variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreatePerformer? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditCreatePerformer? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditCreatePerformer>? update,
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
                     : _parserFn$Mutation$EditCreatePerformer(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditCreatePerformer,
         parserFn: _parserFn$Mutation$EditCreatePerformer,
       );

  final OnMutationCompleted$Mutation$EditCreatePerformer? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditCreatePerformer
    extends graphql.WatchQueryOptions<Mutation$EditCreatePerformer> {
  WatchOptions$Mutation$EditCreatePerformer({
    String? operationName,
    required Variables$Mutation$EditCreatePerformer variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreatePerformer? typedOptimisticResult,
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
         document: documentNodeMutationEditCreatePerformer,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditCreatePerformer,
       );
}

extension ClientExtension$Mutation$EditCreatePerformer
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditCreatePerformer>>
  mutate$EditCreatePerformer(
    Options$Mutation$EditCreatePerformer options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditCreatePerformer>
  watchMutation$EditCreatePerformer(
    WatchOptions$Mutation$EditCreatePerformer options,
  ) => this.watchMutation(options);
}

class Mutation$EditCreatePerformer$HookResult {
  Mutation$EditCreatePerformer$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditCreatePerformer runMutation;

  final graphql.QueryResult<Mutation$EditCreatePerformer> result;
}

Mutation$EditCreatePerformer$HookResult useMutation$EditCreatePerformer([
  WidgetOptions$Mutation$EditCreatePerformer? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditCreatePerformer(),
  );
  return Mutation$EditCreatePerformer$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditCreatePerformer>
useWatchMutation$EditCreatePerformer(
  WatchOptions$Mutation$EditCreatePerformer options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditCreatePerformer
    extends graphql.MutationOptions<Mutation$EditCreatePerformer> {
  WidgetOptions$Mutation$EditCreatePerformer({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreatePerformer? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditCreatePerformer? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditCreatePerformer>? update,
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
                     : _parserFn$Mutation$EditCreatePerformer(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditCreatePerformer,
         parserFn: _parserFn$Mutation$EditCreatePerformer,
       );

  final OnMutationCompleted$Mutation$EditCreatePerformer? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditCreatePerformer =
    graphql.MultiSourceResult<Mutation$EditCreatePerformer> Function(
      Variables$Mutation$EditCreatePerformer, {
      Object? optimisticResult,
      Mutation$EditCreatePerformer? typedOptimisticResult,
    });
typedef Builder$Mutation$EditCreatePerformer = widgets.Widget Function(
  RunMutation$Mutation$EditCreatePerformer,
  graphql.QueryResult<Mutation$EditCreatePerformer>?,
);

class Mutation$EditCreatePerformer$Widget
    extends graphql_flutter.Mutation<Mutation$EditCreatePerformer> {
  Mutation$EditCreatePerformer$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditCreatePerformer? options,
    required Builder$Mutation$EditCreatePerformer builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditCreatePerformer(),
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

class Variables$Mutation$EditCreateStudio {
  factory Variables$Mutation$EditCreateStudio({
    required Input$StudioCreateInput input,
  }) => Variables$Mutation$EditCreateStudio._({r'input': input});

  Variables$Mutation$EditCreateStudio._(this._$data);

  factory Variables$Mutation$EditCreateStudio.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$StudioCreateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditCreateStudio._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$StudioCreateInput get input =>
      (_$data['input'] as Input$StudioCreateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditCreateStudio<
    Variables$Mutation$EditCreateStudio
  >
  get copyWith => CopyWith$Variables$Mutation$EditCreateStudio(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditCreateStudio ||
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

abstract class CopyWith$Variables$Mutation$EditCreateStudio<TRes> {
  factory CopyWith$Variables$Mutation$EditCreateStudio(
    Variables$Mutation$EditCreateStudio instance,
    TRes Function(Variables$Mutation$EditCreateStudio) then,
  ) = _CopyWithImpl$Variables$Mutation$EditCreateStudio;

  factory CopyWith$Variables$Mutation$EditCreateStudio.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditCreateStudio;

  TRes call({Input$StudioCreateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditCreateStudio<TRes>
    implements CopyWith$Variables$Mutation$EditCreateStudio<TRes> {
  _CopyWithImpl$Variables$Mutation$EditCreateStudio(this._instance, this._then);

  final Variables$Mutation$EditCreateStudio _instance;

  final TRes Function(Variables$Mutation$EditCreateStudio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditCreateStudio._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$StudioCreateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditCreateStudio<TRes>
    implements CopyWith$Variables$Mutation$EditCreateStudio<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditCreateStudio(this._res);

  TRes _res;

  call({Input$StudioCreateInput? input}) => _res;
}

class Mutation$EditCreateStudio {
  Mutation$EditCreateStudio({this.studioCreate, this.$__typename = 'Mutation'});

  factory Mutation$EditCreateStudio.fromJson(Map<String, dynamic> json) {
    final l$studioCreate = json['studioCreate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditCreateStudio(
      studioCreate: l$studioCreate == null
          ? null
          : Fragment$StudioEdit.fromJson(
              (l$studioCreate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$StudioEdit? studioCreate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$studioCreate = studioCreate;
    _resultData['studioCreate'] = l$studioCreate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$studioCreate = studioCreate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$studioCreate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditCreateStudio ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$studioCreate = studioCreate;
    final lOther$studioCreate = other.studioCreate;
    if (l$studioCreate != lOther$studioCreate) {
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

extension UtilityExtension$Mutation$EditCreateStudio
    on Mutation$EditCreateStudio {
  CopyWith$Mutation$EditCreateStudio<Mutation$EditCreateStudio> get copyWith =>
      CopyWith$Mutation$EditCreateStudio(this, (i) => i);
}

abstract class CopyWith$Mutation$EditCreateStudio<TRes> {
  factory CopyWith$Mutation$EditCreateStudio(
    Mutation$EditCreateStudio instance,
    TRes Function(Mutation$EditCreateStudio) then,
  ) = _CopyWithImpl$Mutation$EditCreateStudio;

  factory CopyWith$Mutation$EditCreateStudio.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditCreateStudio;

  TRes call({Fragment$StudioEdit? studioCreate, String? $__typename});
  CopyWith$Fragment$StudioEdit<TRes> get studioCreate;
}

class _CopyWithImpl$Mutation$EditCreateStudio<TRes>
    implements CopyWith$Mutation$EditCreateStudio<TRes> {
  _CopyWithImpl$Mutation$EditCreateStudio(this._instance, this._then);

  final Mutation$EditCreateStudio _instance;

  final TRes Function(Mutation$EditCreateStudio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? studioCreate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditCreateStudio(
      studioCreate: studioCreate == _undefined
          ? _instance.studioCreate
          : (studioCreate as Fragment$StudioEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$StudioEdit<TRes> get studioCreate {
    final local$studioCreate = _instance.studioCreate;
    return local$studioCreate == null
        ? CopyWith$Fragment$StudioEdit.stub(_then(_instance))
        : CopyWith$Fragment$StudioEdit(
            local$studioCreate,
            (e) => call(studioCreate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$EditCreateStudio<TRes>
    implements CopyWith$Mutation$EditCreateStudio<TRes> {
  _CopyWithStubImpl$Mutation$EditCreateStudio(this._res);

  TRes _res;

  call({Fragment$StudioEdit? studioCreate, String? $__typename}) => _res;

  CopyWith$Fragment$StudioEdit<TRes> get studioCreate =>
      CopyWith$Fragment$StudioEdit.stub(_res);
}

const documentNodeMutationEditCreateStudio = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditCreateStudio'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'StudioCreateInput'),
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
            name: NameNode(value: 'studioCreate'),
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
                  name: NameNode(value: 'StudioEdit'),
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
    fragmentDefinitionStudioEdit,
    fragmentDefinitionEditStashId,
  ],
);
Mutation$EditCreateStudio _parserFn$Mutation$EditCreateStudio(
  Map<String, dynamic> data,
) => Mutation$EditCreateStudio.fromJson(data);
typedef OnMutationCompleted$Mutation$EditCreateStudio = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditCreateStudio?,
);

class Options$Mutation$EditCreateStudio
    extends graphql.MutationOptions<Mutation$EditCreateStudio> {
  Options$Mutation$EditCreateStudio({
    String? operationName,
    required Variables$Mutation$EditCreateStudio variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateStudio? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditCreateStudio? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditCreateStudio>? update,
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
                     : _parserFn$Mutation$EditCreateStudio(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditCreateStudio,
         parserFn: _parserFn$Mutation$EditCreateStudio,
       );

  final OnMutationCompleted$Mutation$EditCreateStudio? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditCreateStudio
    extends graphql.WatchQueryOptions<Mutation$EditCreateStudio> {
  WatchOptions$Mutation$EditCreateStudio({
    String? operationName,
    required Variables$Mutation$EditCreateStudio variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateStudio? typedOptimisticResult,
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
         document: documentNodeMutationEditCreateStudio,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditCreateStudio,
       );
}

extension ClientExtension$Mutation$EditCreateStudio on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditCreateStudio>>
  mutate$EditCreateStudio(Options$Mutation$EditCreateStudio options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditCreateStudio>
  watchMutation$EditCreateStudio(
    WatchOptions$Mutation$EditCreateStudio options,
  ) => this.watchMutation(options);
}

class Mutation$EditCreateStudio$HookResult {
  Mutation$EditCreateStudio$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditCreateStudio runMutation;

  final graphql.QueryResult<Mutation$EditCreateStudio> result;
}

Mutation$EditCreateStudio$HookResult useMutation$EditCreateStudio([
  WidgetOptions$Mutation$EditCreateStudio? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditCreateStudio(),
  );
  return Mutation$EditCreateStudio$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditCreateStudio>
useWatchMutation$EditCreateStudio(
  WatchOptions$Mutation$EditCreateStudio options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditCreateStudio
    extends graphql.MutationOptions<Mutation$EditCreateStudio> {
  WidgetOptions$Mutation$EditCreateStudio({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateStudio? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditCreateStudio? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditCreateStudio>? update,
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
                     : _parserFn$Mutation$EditCreateStudio(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditCreateStudio,
         parserFn: _parserFn$Mutation$EditCreateStudio,
       );

  final OnMutationCompleted$Mutation$EditCreateStudio? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditCreateStudio =
    graphql.MultiSourceResult<Mutation$EditCreateStudio> Function(
      Variables$Mutation$EditCreateStudio, {
      Object? optimisticResult,
      Mutation$EditCreateStudio? typedOptimisticResult,
    });
typedef Builder$Mutation$EditCreateStudio = widgets.Widget Function(
  RunMutation$Mutation$EditCreateStudio,
  graphql.QueryResult<Mutation$EditCreateStudio>?,
);

class Mutation$EditCreateStudio$Widget
    extends graphql_flutter.Mutation<Mutation$EditCreateStudio> {
  Mutation$EditCreateStudio$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditCreateStudio? options,
    required Builder$Mutation$EditCreateStudio builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditCreateStudio(),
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

class Variables$Mutation$EditCreateTag {
  factory Variables$Mutation$EditCreateTag({
    required Input$TagCreateInput input,
  }) => Variables$Mutation$EditCreateTag._({r'input': input});

  Variables$Mutation$EditCreateTag._(this._$data);

  factory Variables$Mutation$EditCreateTag.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$TagCreateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditCreateTag._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$TagCreateInput get input => (_$data['input'] as Input$TagCreateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditCreateTag<Variables$Mutation$EditCreateTag>
  get copyWith => CopyWith$Variables$Mutation$EditCreateTag(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditCreateTag ||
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

abstract class CopyWith$Variables$Mutation$EditCreateTag<TRes> {
  factory CopyWith$Variables$Mutation$EditCreateTag(
    Variables$Mutation$EditCreateTag instance,
    TRes Function(Variables$Mutation$EditCreateTag) then,
  ) = _CopyWithImpl$Variables$Mutation$EditCreateTag;

  factory CopyWith$Variables$Mutation$EditCreateTag.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditCreateTag;

  TRes call({Input$TagCreateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditCreateTag<TRes>
    implements CopyWith$Variables$Mutation$EditCreateTag<TRes> {
  _CopyWithImpl$Variables$Mutation$EditCreateTag(this._instance, this._then);

  final Variables$Mutation$EditCreateTag _instance;

  final TRes Function(Variables$Mutation$EditCreateTag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditCreateTag._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$TagCreateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditCreateTag<TRes>
    implements CopyWith$Variables$Mutation$EditCreateTag<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditCreateTag(this._res);

  TRes _res;

  call({Input$TagCreateInput? input}) => _res;
}

class Mutation$EditCreateTag {
  Mutation$EditCreateTag({this.tagCreate, this.$__typename = 'Mutation'});

  factory Mutation$EditCreateTag.fromJson(Map<String, dynamic> json) {
    final l$tagCreate = json['tagCreate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditCreateTag(
      tagCreate: l$tagCreate == null
          ? null
          : Fragment$TagEdit.fromJson((l$tagCreate as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$TagEdit? tagCreate;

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
    if (other is! Mutation$EditCreateTag || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Mutation$EditCreateTag on Mutation$EditCreateTag {
  CopyWith$Mutation$EditCreateTag<Mutation$EditCreateTag> get copyWith =>
      CopyWith$Mutation$EditCreateTag(this, (i) => i);
}

abstract class CopyWith$Mutation$EditCreateTag<TRes> {
  factory CopyWith$Mutation$EditCreateTag(
    Mutation$EditCreateTag instance,
    TRes Function(Mutation$EditCreateTag) then,
  ) = _CopyWithImpl$Mutation$EditCreateTag;

  factory CopyWith$Mutation$EditCreateTag.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditCreateTag;

  TRes call({Fragment$TagEdit? tagCreate, String? $__typename});
  CopyWith$Fragment$TagEdit<TRes> get tagCreate;
}

class _CopyWithImpl$Mutation$EditCreateTag<TRes>
    implements CopyWith$Mutation$EditCreateTag<TRes> {
  _CopyWithImpl$Mutation$EditCreateTag(this._instance, this._then);

  final Mutation$EditCreateTag _instance;

  final TRes Function(Mutation$EditCreateTag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? tagCreate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditCreateTag(
      tagCreate: tagCreate == _undefined
          ? _instance.tagCreate
          : (tagCreate as Fragment$TagEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$TagEdit<TRes> get tagCreate {
    final local$tagCreate = _instance.tagCreate;
    return local$tagCreate == null
        ? CopyWith$Fragment$TagEdit.stub(_then(_instance))
        : CopyWith$Fragment$TagEdit(local$tagCreate, (e) => call(tagCreate: e));
  }
}

class _CopyWithStubImpl$Mutation$EditCreateTag<TRes>
    implements CopyWith$Mutation$EditCreateTag<TRes> {
  _CopyWithStubImpl$Mutation$EditCreateTag(this._res);

  TRes _res;

  call({Fragment$TagEdit? tagCreate, String? $__typename}) => _res;

  CopyWith$Fragment$TagEdit<TRes> get tagCreate =>
      CopyWith$Fragment$TagEdit.stub(_res);
}

const documentNodeMutationEditCreateTag = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditCreateTag'),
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
                FragmentSpreadNode(
                  name: NameNode(value: 'TagEdit'),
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
    fragmentDefinitionTagEdit,
    fragmentDefinitionEditStashId,
  ],
);
Mutation$EditCreateTag _parserFn$Mutation$EditCreateTag(
  Map<String, dynamic> data,
) => Mutation$EditCreateTag.fromJson(data);
typedef OnMutationCompleted$Mutation$EditCreateTag = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditCreateTag?,
);

class Options$Mutation$EditCreateTag
    extends graphql.MutationOptions<Mutation$EditCreateTag> {
  Options$Mutation$EditCreateTag({
    String? operationName,
    required Variables$Mutation$EditCreateTag variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateTag? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditCreateTag? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditCreateTag>? update,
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
                 data == null ? null : _parserFn$Mutation$EditCreateTag(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditCreateTag,
         parserFn: _parserFn$Mutation$EditCreateTag,
       );

  final OnMutationCompleted$Mutation$EditCreateTag? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditCreateTag
    extends graphql.WatchQueryOptions<Mutation$EditCreateTag> {
  WatchOptions$Mutation$EditCreateTag({
    String? operationName,
    required Variables$Mutation$EditCreateTag variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateTag? typedOptimisticResult,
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
         document: documentNodeMutationEditCreateTag,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditCreateTag,
       );
}

extension ClientExtension$Mutation$EditCreateTag on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditCreateTag>> mutate$EditCreateTag(
    Options$Mutation$EditCreateTag options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditCreateTag> watchMutation$EditCreateTag(
    WatchOptions$Mutation$EditCreateTag options,
  ) => this.watchMutation(options);
}

class Mutation$EditCreateTag$HookResult {
  Mutation$EditCreateTag$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditCreateTag runMutation;

  final graphql.QueryResult<Mutation$EditCreateTag> result;
}

Mutation$EditCreateTag$HookResult useMutation$EditCreateTag([
  WidgetOptions$Mutation$EditCreateTag? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditCreateTag(),
  );
  return Mutation$EditCreateTag$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditCreateTag> useWatchMutation$EditCreateTag(
  WatchOptions$Mutation$EditCreateTag options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditCreateTag
    extends graphql.MutationOptions<Mutation$EditCreateTag> {
  WidgetOptions$Mutation$EditCreateTag({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateTag? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditCreateTag? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditCreateTag>? update,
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
                 data == null ? null : _parserFn$Mutation$EditCreateTag(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditCreateTag,
         parserFn: _parserFn$Mutation$EditCreateTag,
       );

  final OnMutationCompleted$Mutation$EditCreateTag? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditCreateTag =
    graphql.MultiSourceResult<Mutation$EditCreateTag> Function(
      Variables$Mutation$EditCreateTag, {
      Object? optimisticResult,
      Mutation$EditCreateTag? typedOptimisticResult,
    });
typedef Builder$Mutation$EditCreateTag = widgets.Widget Function(
  RunMutation$Mutation$EditCreateTag,
  graphql.QueryResult<Mutation$EditCreateTag>?,
);

class Mutation$EditCreateTag$Widget
    extends graphql_flutter.Mutation<Mutation$EditCreateTag> {
  Mutation$EditCreateTag$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditCreateTag? options,
    required Builder$Mutation$EditCreateTag builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditCreateTag(),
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

class Variables$Mutation$EditCreateGroup {
  factory Variables$Mutation$EditCreateGroup({
    required Input$GroupCreateInput input,
  }) => Variables$Mutation$EditCreateGroup._({r'input': input});

  Variables$Mutation$EditCreateGroup._(this._$data);

  factory Variables$Mutation$EditCreateGroup.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GroupCreateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditCreateGroup._(result$data);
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

  CopyWith$Variables$Mutation$EditCreateGroup<
    Variables$Mutation$EditCreateGroup
  >
  get copyWith => CopyWith$Variables$Mutation$EditCreateGroup(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditCreateGroup ||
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

abstract class CopyWith$Variables$Mutation$EditCreateGroup<TRes> {
  factory CopyWith$Variables$Mutation$EditCreateGroup(
    Variables$Mutation$EditCreateGroup instance,
    TRes Function(Variables$Mutation$EditCreateGroup) then,
  ) = _CopyWithImpl$Variables$Mutation$EditCreateGroup;

  factory CopyWith$Variables$Mutation$EditCreateGroup.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditCreateGroup;

  TRes call({Input$GroupCreateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditCreateGroup<TRes>
    implements CopyWith$Variables$Mutation$EditCreateGroup<TRes> {
  _CopyWithImpl$Variables$Mutation$EditCreateGroup(this._instance, this._then);

  final Variables$Mutation$EditCreateGroup _instance;

  final TRes Function(Variables$Mutation$EditCreateGroup) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditCreateGroup._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GroupCreateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditCreateGroup<TRes>
    implements CopyWith$Variables$Mutation$EditCreateGroup<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditCreateGroup(this._res);

  TRes _res;

  call({Input$GroupCreateInput? input}) => _res;
}

class Mutation$EditCreateGroup {
  Mutation$EditCreateGroup({this.groupCreate, this.$__typename = 'Mutation'});

  factory Mutation$EditCreateGroup.fromJson(Map<String, dynamic> json) {
    final l$groupCreate = json['groupCreate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditCreateGroup(
      groupCreate: l$groupCreate == null
          ? null
          : Fragment$GroupEdit.fromJson(
              (l$groupCreate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$GroupEdit? groupCreate;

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
    if (other is! Mutation$EditCreateGroup ||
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

extension UtilityExtension$Mutation$EditCreateGroup
    on Mutation$EditCreateGroup {
  CopyWith$Mutation$EditCreateGroup<Mutation$EditCreateGroup> get copyWith =>
      CopyWith$Mutation$EditCreateGroup(this, (i) => i);
}

abstract class CopyWith$Mutation$EditCreateGroup<TRes> {
  factory CopyWith$Mutation$EditCreateGroup(
    Mutation$EditCreateGroup instance,
    TRes Function(Mutation$EditCreateGroup) then,
  ) = _CopyWithImpl$Mutation$EditCreateGroup;

  factory CopyWith$Mutation$EditCreateGroup.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditCreateGroup;

  TRes call({Fragment$GroupEdit? groupCreate, String? $__typename});
  CopyWith$Fragment$GroupEdit<TRes> get groupCreate;
}

class _CopyWithImpl$Mutation$EditCreateGroup<TRes>
    implements CopyWith$Mutation$EditCreateGroup<TRes> {
  _CopyWithImpl$Mutation$EditCreateGroup(this._instance, this._then);

  final Mutation$EditCreateGroup _instance;

  final TRes Function(Mutation$EditCreateGroup) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? groupCreate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditCreateGroup(
      groupCreate: groupCreate == _undefined
          ? _instance.groupCreate
          : (groupCreate as Fragment$GroupEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GroupEdit<TRes> get groupCreate {
    final local$groupCreate = _instance.groupCreate;
    return local$groupCreate == null
        ? CopyWith$Fragment$GroupEdit.stub(_then(_instance))
        : CopyWith$Fragment$GroupEdit(
            local$groupCreate,
            (e) => call(groupCreate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$EditCreateGroup<TRes>
    implements CopyWith$Mutation$EditCreateGroup<TRes> {
  _CopyWithStubImpl$Mutation$EditCreateGroup(this._res);

  TRes _res;

  call({Fragment$GroupEdit? groupCreate, String? $__typename}) => _res;

  CopyWith$Fragment$GroupEdit<TRes> get groupCreate =>
      CopyWith$Fragment$GroupEdit.stub(_res);
}

const documentNodeMutationEditCreateGroup = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditCreateGroup'),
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
                  name: NameNode(value: 'GroupEdit'),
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
    fragmentDefinitionGroupEdit,
  ],
);
Mutation$EditCreateGroup _parserFn$Mutation$EditCreateGroup(
  Map<String, dynamic> data,
) => Mutation$EditCreateGroup.fromJson(data);
typedef OnMutationCompleted$Mutation$EditCreateGroup = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditCreateGroup?,
);

class Options$Mutation$EditCreateGroup
    extends graphql.MutationOptions<Mutation$EditCreateGroup> {
  Options$Mutation$EditCreateGroup({
    String? operationName,
    required Variables$Mutation$EditCreateGroup variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateGroup? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditCreateGroup? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditCreateGroup>? update,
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
                 data == null ? null : _parserFn$Mutation$EditCreateGroup(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditCreateGroup,
         parserFn: _parserFn$Mutation$EditCreateGroup,
       );

  final OnMutationCompleted$Mutation$EditCreateGroup? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditCreateGroup
    extends graphql.WatchQueryOptions<Mutation$EditCreateGroup> {
  WatchOptions$Mutation$EditCreateGroup({
    String? operationName,
    required Variables$Mutation$EditCreateGroup variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateGroup? typedOptimisticResult,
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
         document: documentNodeMutationEditCreateGroup,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditCreateGroup,
       );
}

extension ClientExtension$Mutation$EditCreateGroup on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditCreateGroup>> mutate$EditCreateGroup(
    Options$Mutation$EditCreateGroup options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditCreateGroup>
  watchMutation$EditCreateGroup(
    WatchOptions$Mutation$EditCreateGroup options,
  ) => this.watchMutation(options);
}

class Mutation$EditCreateGroup$HookResult {
  Mutation$EditCreateGroup$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditCreateGroup runMutation;

  final graphql.QueryResult<Mutation$EditCreateGroup> result;
}

Mutation$EditCreateGroup$HookResult useMutation$EditCreateGroup([
  WidgetOptions$Mutation$EditCreateGroup? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditCreateGroup(),
  );
  return Mutation$EditCreateGroup$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditCreateGroup>
useWatchMutation$EditCreateGroup(
  WatchOptions$Mutation$EditCreateGroup options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditCreateGroup
    extends graphql.MutationOptions<Mutation$EditCreateGroup> {
  WidgetOptions$Mutation$EditCreateGroup({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateGroup? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditCreateGroup? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditCreateGroup>? update,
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
                 data == null ? null : _parserFn$Mutation$EditCreateGroup(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditCreateGroup,
         parserFn: _parserFn$Mutation$EditCreateGroup,
       );

  final OnMutationCompleted$Mutation$EditCreateGroup? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditCreateGroup =
    graphql.MultiSourceResult<Mutation$EditCreateGroup> Function(
      Variables$Mutation$EditCreateGroup, {
      Object? optimisticResult,
      Mutation$EditCreateGroup? typedOptimisticResult,
    });
typedef Builder$Mutation$EditCreateGroup = widgets.Widget Function(
  RunMutation$Mutation$EditCreateGroup,
  graphql.QueryResult<Mutation$EditCreateGroup>?,
);

class Mutation$EditCreateGroup$Widget
    extends graphql_flutter.Mutation<Mutation$EditCreateGroup> {
  Mutation$EditCreateGroup$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditCreateGroup? options,
    required Builder$Mutation$EditCreateGroup builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditCreateGroup(),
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

class Variables$Mutation$EditCreateGallery {
  factory Variables$Mutation$EditCreateGallery({
    required Input$GalleryCreateInput input,
  }) => Variables$Mutation$EditCreateGallery._({r'input': input});

  Variables$Mutation$EditCreateGallery._(this._$data);

  factory Variables$Mutation$EditCreateGallery.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryCreateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditCreateGallery._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryCreateInput get input =>
      (_$data['input'] as Input$GalleryCreateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditCreateGallery<
    Variables$Mutation$EditCreateGallery
  >
  get copyWith => CopyWith$Variables$Mutation$EditCreateGallery(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditCreateGallery ||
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

abstract class CopyWith$Variables$Mutation$EditCreateGallery<TRes> {
  factory CopyWith$Variables$Mutation$EditCreateGallery(
    Variables$Mutation$EditCreateGallery instance,
    TRes Function(Variables$Mutation$EditCreateGallery) then,
  ) = _CopyWithImpl$Variables$Mutation$EditCreateGallery;

  factory CopyWith$Variables$Mutation$EditCreateGallery.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditCreateGallery;

  TRes call({Input$GalleryCreateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditCreateGallery<TRes>
    implements CopyWith$Variables$Mutation$EditCreateGallery<TRes> {
  _CopyWithImpl$Variables$Mutation$EditCreateGallery(
    this._instance,
    this._then,
  );

  final Variables$Mutation$EditCreateGallery _instance;

  final TRes Function(Variables$Mutation$EditCreateGallery) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditCreateGallery._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GalleryCreateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditCreateGallery<TRes>
    implements CopyWith$Variables$Mutation$EditCreateGallery<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditCreateGallery(this._res);

  TRes _res;

  call({Input$GalleryCreateInput? input}) => _res;
}

class Mutation$EditCreateGallery {
  Mutation$EditCreateGallery({
    this.galleryCreate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditCreateGallery.fromJson(Map<String, dynamic> json) {
    final l$galleryCreate = json['galleryCreate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditCreateGallery(
      galleryCreate: l$galleryCreate == null
          ? null
          : Fragment$GalleryEdit.fromJson(
              (l$galleryCreate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$GalleryEdit? galleryCreate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleryCreate = galleryCreate;
    _resultData['galleryCreate'] = l$galleryCreate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleryCreate = galleryCreate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$galleryCreate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditCreateGallery ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleryCreate = galleryCreate;
    final lOther$galleryCreate = other.galleryCreate;
    if (l$galleryCreate != lOther$galleryCreate) {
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

extension UtilityExtension$Mutation$EditCreateGallery
    on Mutation$EditCreateGallery {
  CopyWith$Mutation$EditCreateGallery<Mutation$EditCreateGallery>
  get copyWith => CopyWith$Mutation$EditCreateGallery(this, (i) => i);
}

abstract class CopyWith$Mutation$EditCreateGallery<TRes> {
  factory CopyWith$Mutation$EditCreateGallery(
    Mutation$EditCreateGallery instance,
    TRes Function(Mutation$EditCreateGallery) then,
  ) = _CopyWithImpl$Mutation$EditCreateGallery;

  factory CopyWith$Mutation$EditCreateGallery.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditCreateGallery;

  TRes call({Fragment$GalleryEdit? galleryCreate, String? $__typename});
  CopyWith$Fragment$GalleryEdit<TRes> get galleryCreate;
}

class _CopyWithImpl$Mutation$EditCreateGallery<TRes>
    implements CopyWith$Mutation$EditCreateGallery<TRes> {
  _CopyWithImpl$Mutation$EditCreateGallery(this._instance, this._then);

  final Mutation$EditCreateGallery _instance;

  final TRes Function(Mutation$EditCreateGallery) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleryCreate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditCreateGallery(
      galleryCreate: galleryCreate == _undefined
          ? _instance.galleryCreate
          : (galleryCreate as Fragment$GalleryEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GalleryEdit<TRes> get galleryCreate {
    final local$galleryCreate = _instance.galleryCreate;
    return local$galleryCreate == null
        ? CopyWith$Fragment$GalleryEdit.stub(_then(_instance))
        : CopyWith$Fragment$GalleryEdit(
            local$galleryCreate,
            (e) => call(galleryCreate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$EditCreateGallery<TRes>
    implements CopyWith$Mutation$EditCreateGallery<TRes> {
  _CopyWithStubImpl$Mutation$EditCreateGallery(this._res);

  TRes _res;

  call({Fragment$GalleryEdit? galleryCreate, String? $__typename}) => _res;

  CopyWith$Fragment$GalleryEdit<TRes> get galleryCreate =>
      CopyWith$Fragment$GalleryEdit.stub(_res);
}

const documentNodeMutationEditCreateGallery = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditCreateGallery'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryCreateInput'),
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
            name: NameNode(value: 'galleryCreate'),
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
                  name: NameNode(value: 'GalleryEdit'),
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
    fragmentDefinitionGalleryEdit,
  ],
);
Mutation$EditCreateGallery _parserFn$Mutation$EditCreateGallery(
  Map<String, dynamic> data,
) => Mutation$EditCreateGallery.fromJson(data);
typedef OnMutationCompleted$Mutation$EditCreateGallery =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$EditCreateGallery?);

class Options$Mutation$EditCreateGallery
    extends graphql.MutationOptions<Mutation$EditCreateGallery> {
  Options$Mutation$EditCreateGallery({
    String? operationName,
    required Variables$Mutation$EditCreateGallery variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateGallery? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditCreateGallery? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditCreateGallery>? update,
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
                     : _parserFn$Mutation$EditCreateGallery(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditCreateGallery,
         parserFn: _parserFn$Mutation$EditCreateGallery,
       );

  final OnMutationCompleted$Mutation$EditCreateGallery? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditCreateGallery
    extends graphql.WatchQueryOptions<Mutation$EditCreateGallery> {
  WatchOptions$Mutation$EditCreateGallery({
    String? operationName,
    required Variables$Mutation$EditCreateGallery variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateGallery? typedOptimisticResult,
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
         document: documentNodeMutationEditCreateGallery,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditCreateGallery,
       );
}

extension ClientExtension$Mutation$EditCreateGallery on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditCreateGallery>>
  mutate$EditCreateGallery(Options$Mutation$EditCreateGallery options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditCreateGallery>
  watchMutation$EditCreateGallery(
    WatchOptions$Mutation$EditCreateGallery options,
  ) => this.watchMutation(options);
}

class Mutation$EditCreateGallery$HookResult {
  Mutation$EditCreateGallery$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditCreateGallery runMutation;

  final graphql.QueryResult<Mutation$EditCreateGallery> result;
}

Mutation$EditCreateGallery$HookResult useMutation$EditCreateGallery([
  WidgetOptions$Mutation$EditCreateGallery? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditCreateGallery(),
  );
  return Mutation$EditCreateGallery$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditCreateGallery>
useWatchMutation$EditCreateGallery(
  WatchOptions$Mutation$EditCreateGallery options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditCreateGallery
    extends graphql.MutationOptions<Mutation$EditCreateGallery> {
  WidgetOptions$Mutation$EditCreateGallery({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateGallery? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditCreateGallery? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditCreateGallery>? update,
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
                     : _parserFn$Mutation$EditCreateGallery(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditCreateGallery,
         parserFn: _parserFn$Mutation$EditCreateGallery,
       );

  final OnMutationCompleted$Mutation$EditCreateGallery? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditCreateGallery =
    graphql.MultiSourceResult<Mutation$EditCreateGallery> Function(
      Variables$Mutation$EditCreateGallery, {
      Object? optimisticResult,
      Mutation$EditCreateGallery? typedOptimisticResult,
    });
typedef Builder$Mutation$EditCreateGallery = widgets.Widget Function(
  RunMutation$Mutation$EditCreateGallery,
  graphql.QueryResult<Mutation$EditCreateGallery>?,
);

class Mutation$EditCreateGallery$Widget
    extends graphql_flutter.Mutation<Mutation$EditCreateGallery> {
  Mutation$EditCreateGallery$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditCreateGallery? options,
    required Builder$Mutation$EditCreateGallery builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditCreateGallery(),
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

class Variables$Mutation$EditCreateMarker {
  factory Variables$Mutation$EditCreateMarker({
    required Input$SceneMarkerCreateInput input,
  }) => Variables$Mutation$EditCreateMarker._({r'input': input});

  Variables$Mutation$EditCreateMarker._(this._$data);

  factory Variables$Mutation$EditCreateMarker.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$SceneMarkerCreateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditCreateMarker._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$SceneMarkerCreateInput get input =>
      (_$data['input'] as Input$SceneMarkerCreateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditCreateMarker<
    Variables$Mutation$EditCreateMarker
  >
  get copyWith => CopyWith$Variables$Mutation$EditCreateMarker(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditCreateMarker ||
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

abstract class CopyWith$Variables$Mutation$EditCreateMarker<TRes> {
  factory CopyWith$Variables$Mutation$EditCreateMarker(
    Variables$Mutation$EditCreateMarker instance,
    TRes Function(Variables$Mutation$EditCreateMarker) then,
  ) = _CopyWithImpl$Variables$Mutation$EditCreateMarker;

  factory CopyWith$Variables$Mutation$EditCreateMarker.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditCreateMarker;

  TRes call({Input$SceneMarkerCreateInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditCreateMarker<TRes>
    implements CopyWith$Variables$Mutation$EditCreateMarker<TRes> {
  _CopyWithImpl$Variables$Mutation$EditCreateMarker(this._instance, this._then);

  final Variables$Mutation$EditCreateMarker _instance;

  final TRes Function(Variables$Mutation$EditCreateMarker) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditCreateMarker._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$SceneMarkerCreateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditCreateMarker<TRes>
    implements CopyWith$Variables$Mutation$EditCreateMarker<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditCreateMarker(this._res);

  TRes _res;

  call({Input$SceneMarkerCreateInput? input}) => _res;
}

class Mutation$EditCreateMarker {
  Mutation$EditCreateMarker({
    this.sceneMarkerCreate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditCreateMarker.fromJson(Map<String, dynamic> json) {
    final l$sceneMarkerCreate = json['sceneMarkerCreate'];
    final l$$__typename = json['__typename'];
    return Mutation$EditCreateMarker(
      sceneMarkerCreate: l$sceneMarkerCreate == null
          ? null
          : Fragment$MarkerEdit.fromJson(
              (l$sceneMarkerCreate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$MarkerEdit? sceneMarkerCreate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneMarkerCreate = sceneMarkerCreate;
    _resultData['sceneMarkerCreate'] = l$sceneMarkerCreate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneMarkerCreate = sceneMarkerCreate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneMarkerCreate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditCreateMarker ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneMarkerCreate = sceneMarkerCreate;
    final lOther$sceneMarkerCreate = other.sceneMarkerCreate;
    if (l$sceneMarkerCreate != lOther$sceneMarkerCreate) {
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

extension UtilityExtension$Mutation$EditCreateMarker
    on Mutation$EditCreateMarker {
  CopyWith$Mutation$EditCreateMarker<Mutation$EditCreateMarker> get copyWith =>
      CopyWith$Mutation$EditCreateMarker(this, (i) => i);
}

abstract class CopyWith$Mutation$EditCreateMarker<TRes> {
  factory CopyWith$Mutation$EditCreateMarker(
    Mutation$EditCreateMarker instance,
    TRes Function(Mutation$EditCreateMarker) then,
  ) = _CopyWithImpl$Mutation$EditCreateMarker;

  factory CopyWith$Mutation$EditCreateMarker.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditCreateMarker;

  TRes call({Fragment$MarkerEdit? sceneMarkerCreate, String? $__typename});
  CopyWith$Fragment$MarkerEdit<TRes> get sceneMarkerCreate;
}

class _CopyWithImpl$Mutation$EditCreateMarker<TRes>
    implements CopyWith$Mutation$EditCreateMarker<TRes> {
  _CopyWithImpl$Mutation$EditCreateMarker(this._instance, this._then);

  final Mutation$EditCreateMarker _instance;

  final TRes Function(Mutation$EditCreateMarker) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneMarkerCreate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditCreateMarker(
      sceneMarkerCreate: sceneMarkerCreate == _undefined
          ? _instance.sceneMarkerCreate
          : (sceneMarkerCreate as Fragment$MarkerEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$MarkerEdit<TRes> get sceneMarkerCreate {
    final local$sceneMarkerCreate = _instance.sceneMarkerCreate;
    return local$sceneMarkerCreate == null
        ? CopyWith$Fragment$MarkerEdit.stub(_then(_instance))
        : CopyWith$Fragment$MarkerEdit(
            local$sceneMarkerCreate,
            (e) => call(sceneMarkerCreate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$EditCreateMarker<TRes>
    implements CopyWith$Mutation$EditCreateMarker<TRes> {
  _CopyWithStubImpl$Mutation$EditCreateMarker(this._res);

  TRes _res;

  call({Fragment$MarkerEdit? sceneMarkerCreate, String? $__typename}) => _res;

  CopyWith$Fragment$MarkerEdit<TRes> get sceneMarkerCreate =>
      CopyWith$Fragment$MarkerEdit.stub(_res);
}

const documentNodeMutationEditCreateMarker = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditCreateMarker'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneMarkerCreateInput'),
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
            name: NameNode(value: 'sceneMarkerCreate'),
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
                  name: NameNode(value: 'MarkerEdit'),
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
    fragmentDefinitionMarkerEdit,
  ],
);
Mutation$EditCreateMarker _parserFn$Mutation$EditCreateMarker(
  Map<String, dynamic> data,
) => Mutation$EditCreateMarker.fromJson(data);
typedef OnMutationCompleted$Mutation$EditCreateMarker = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditCreateMarker?,
);

class Options$Mutation$EditCreateMarker
    extends graphql.MutationOptions<Mutation$EditCreateMarker> {
  Options$Mutation$EditCreateMarker({
    String? operationName,
    required Variables$Mutation$EditCreateMarker variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateMarker? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditCreateMarker? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditCreateMarker>? update,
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
                     : _parserFn$Mutation$EditCreateMarker(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditCreateMarker,
         parserFn: _parserFn$Mutation$EditCreateMarker,
       );

  final OnMutationCompleted$Mutation$EditCreateMarker? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditCreateMarker
    extends graphql.WatchQueryOptions<Mutation$EditCreateMarker> {
  WatchOptions$Mutation$EditCreateMarker({
    String? operationName,
    required Variables$Mutation$EditCreateMarker variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateMarker? typedOptimisticResult,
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
         document: documentNodeMutationEditCreateMarker,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditCreateMarker,
       );
}

extension ClientExtension$Mutation$EditCreateMarker on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditCreateMarker>>
  mutate$EditCreateMarker(Options$Mutation$EditCreateMarker options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditCreateMarker>
  watchMutation$EditCreateMarker(
    WatchOptions$Mutation$EditCreateMarker options,
  ) => this.watchMutation(options);
}

class Mutation$EditCreateMarker$HookResult {
  Mutation$EditCreateMarker$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditCreateMarker runMutation;

  final graphql.QueryResult<Mutation$EditCreateMarker> result;
}

Mutation$EditCreateMarker$HookResult useMutation$EditCreateMarker([
  WidgetOptions$Mutation$EditCreateMarker? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditCreateMarker(),
  );
  return Mutation$EditCreateMarker$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditCreateMarker>
useWatchMutation$EditCreateMarker(
  WatchOptions$Mutation$EditCreateMarker options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditCreateMarker
    extends graphql.MutationOptions<Mutation$EditCreateMarker> {
  WidgetOptions$Mutation$EditCreateMarker({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditCreateMarker? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditCreateMarker? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditCreateMarker>? update,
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
                     : _parserFn$Mutation$EditCreateMarker(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditCreateMarker,
         parserFn: _parserFn$Mutation$EditCreateMarker,
       );

  final OnMutationCompleted$Mutation$EditCreateMarker? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditCreateMarker =
    graphql.MultiSourceResult<Mutation$EditCreateMarker> Function(
      Variables$Mutation$EditCreateMarker, {
      Object? optimisticResult,
      Mutation$EditCreateMarker? typedOptimisticResult,
    });
typedef Builder$Mutation$EditCreateMarker = widgets.Widget Function(
  RunMutation$Mutation$EditCreateMarker,
  graphql.QueryResult<Mutation$EditCreateMarker>?,
);

class Mutation$EditCreateMarker$Widget
    extends graphql_flutter.Mutation<Mutation$EditCreateMarker> {
  Mutation$EditCreateMarker$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditCreateMarker? options,
    required Builder$Mutation$EditCreateMarker builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditCreateMarker(),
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

class Variables$Mutation$EditDestroyScene {
  factory Variables$Mutation$EditDestroyScene({
    required Input$SceneDestroyInput input,
  }) => Variables$Mutation$EditDestroyScene._({r'input': input});

  Variables$Mutation$EditDestroyScene._(this._$data);

  factory Variables$Mutation$EditDestroyScene.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$SceneDestroyInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditDestroyScene._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$SceneDestroyInput get input =>
      (_$data['input'] as Input$SceneDestroyInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditDestroyScene<
    Variables$Mutation$EditDestroyScene
  >
  get copyWith => CopyWith$Variables$Mutation$EditDestroyScene(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditDestroyScene ||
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

abstract class CopyWith$Variables$Mutation$EditDestroyScene<TRes> {
  factory CopyWith$Variables$Mutation$EditDestroyScene(
    Variables$Mutation$EditDestroyScene instance,
    TRes Function(Variables$Mutation$EditDestroyScene) then,
  ) = _CopyWithImpl$Variables$Mutation$EditDestroyScene;

  factory CopyWith$Variables$Mutation$EditDestroyScene.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditDestroyScene;

  TRes call({Input$SceneDestroyInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditDestroyScene<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyScene<TRes> {
  _CopyWithImpl$Variables$Mutation$EditDestroyScene(this._instance, this._then);

  final Variables$Mutation$EditDestroyScene _instance;

  final TRes Function(Variables$Mutation$EditDestroyScene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditDestroyScene._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$SceneDestroyInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditDestroyScene<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyScene<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditDestroyScene(this._res);

  TRes _res;

  call({Input$SceneDestroyInput? input}) => _res;
}

class Mutation$EditDestroyScene {
  Mutation$EditDestroyScene({
    required this.sceneDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditDestroyScene.fromJson(Map<String, dynamic> json) {
    final l$sceneDestroy = json['sceneDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$EditDestroyScene(
      sceneDestroy: (l$sceneDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool sceneDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneDestroy = sceneDestroy;
    _resultData['sceneDestroy'] = l$sceneDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneDestroy = sceneDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditDestroyScene ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneDestroy = sceneDestroy;
    final lOther$sceneDestroy = other.sceneDestroy;
    if (l$sceneDestroy != lOther$sceneDestroy) {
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

extension UtilityExtension$Mutation$EditDestroyScene
    on Mutation$EditDestroyScene {
  CopyWith$Mutation$EditDestroyScene<Mutation$EditDestroyScene> get copyWith =>
      CopyWith$Mutation$EditDestroyScene(this, (i) => i);
}

abstract class CopyWith$Mutation$EditDestroyScene<TRes> {
  factory CopyWith$Mutation$EditDestroyScene(
    Mutation$EditDestroyScene instance,
    TRes Function(Mutation$EditDestroyScene) then,
  ) = _CopyWithImpl$Mutation$EditDestroyScene;

  factory CopyWith$Mutation$EditDestroyScene.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditDestroyScene;

  TRes call({bool? sceneDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$EditDestroyScene<TRes>
    implements CopyWith$Mutation$EditDestroyScene<TRes> {
  _CopyWithImpl$Mutation$EditDestroyScene(this._instance, this._then);

  final Mutation$EditDestroyScene _instance;

  final TRes Function(Mutation$EditDestroyScene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditDestroyScene(
      sceneDestroy: sceneDestroy == _undefined || sceneDestroy == null
          ? _instance.sceneDestroy
          : (sceneDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$EditDestroyScene<TRes>
    implements CopyWith$Mutation$EditDestroyScene<TRes> {
  _CopyWithStubImpl$Mutation$EditDestroyScene(this._res);

  TRes _res;

  call({bool? sceneDestroy, String? $__typename}) => _res;
}

const documentNodeMutationEditDestroyScene = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditDestroyScene'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneDestroyInput'),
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
            name: NameNode(value: 'sceneDestroy'),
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
Mutation$EditDestroyScene _parserFn$Mutation$EditDestroyScene(
  Map<String, dynamic> data,
) => Mutation$EditDestroyScene.fromJson(data);
typedef OnMutationCompleted$Mutation$EditDestroyScene = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditDestroyScene?,
);

class Options$Mutation$EditDestroyScene
    extends graphql.MutationOptions<Mutation$EditDestroyScene> {
  Options$Mutation$EditDestroyScene({
    String? operationName,
    required Variables$Mutation$EditDestroyScene variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyScene? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyScene? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyScene>? update,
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
                     : _parserFn$Mutation$EditDestroyScene(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyScene,
         parserFn: _parserFn$Mutation$EditDestroyScene,
       );

  final OnMutationCompleted$Mutation$EditDestroyScene? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditDestroyScene
    extends graphql.WatchQueryOptions<Mutation$EditDestroyScene> {
  WatchOptions$Mutation$EditDestroyScene({
    String? operationName,
    required Variables$Mutation$EditDestroyScene variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyScene? typedOptimisticResult,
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
         document: documentNodeMutationEditDestroyScene,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditDestroyScene,
       );
}

extension ClientExtension$Mutation$EditDestroyScene on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditDestroyScene>>
  mutate$EditDestroyScene(Options$Mutation$EditDestroyScene options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditDestroyScene>
  watchMutation$EditDestroyScene(
    WatchOptions$Mutation$EditDestroyScene options,
  ) => this.watchMutation(options);
}

class Mutation$EditDestroyScene$HookResult {
  Mutation$EditDestroyScene$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditDestroyScene runMutation;

  final graphql.QueryResult<Mutation$EditDestroyScene> result;
}

Mutation$EditDestroyScene$HookResult useMutation$EditDestroyScene([
  WidgetOptions$Mutation$EditDestroyScene? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditDestroyScene(),
  );
  return Mutation$EditDestroyScene$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditDestroyScene>
useWatchMutation$EditDestroyScene(
  WatchOptions$Mutation$EditDestroyScene options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditDestroyScene
    extends graphql.MutationOptions<Mutation$EditDestroyScene> {
  WidgetOptions$Mutation$EditDestroyScene({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyScene? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyScene? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyScene>? update,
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
                     : _parserFn$Mutation$EditDestroyScene(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyScene,
         parserFn: _parserFn$Mutation$EditDestroyScene,
       );

  final OnMutationCompleted$Mutation$EditDestroyScene? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditDestroyScene =
    graphql.MultiSourceResult<Mutation$EditDestroyScene> Function(
      Variables$Mutation$EditDestroyScene, {
      Object? optimisticResult,
      Mutation$EditDestroyScene? typedOptimisticResult,
    });
typedef Builder$Mutation$EditDestroyScene = widgets.Widget Function(
  RunMutation$Mutation$EditDestroyScene,
  graphql.QueryResult<Mutation$EditDestroyScene>?,
);

class Mutation$EditDestroyScene$Widget
    extends graphql_flutter.Mutation<Mutation$EditDestroyScene> {
  Mutation$EditDestroyScene$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditDestroyScene? options,
    required Builder$Mutation$EditDestroyScene builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditDestroyScene(),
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

class Variables$Mutation$EditDestroyImage {
  factory Variables$Mutation$EditDestroyImage({
    required Input$ImageDestroyInput input,
  }) => Variables$Mutation$EditDestroyImage._({r'input': input});

  Variables$Mutation$EditDestroyImage._(this._$data);

  factory Variables$Mutation$EditDestroyImage.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$ImageDestroyInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditDestroyImage._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ImageDestroyInput get input =>
      (_$data['input'] as Input$ImageDestroyInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditDestroyImage<
    Variables$Mutation$EditDestroyImage
  >
  get copyWith => CopyWith$Variables$Mutation$EditDestroyImage(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditDestroyImage ||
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

abstract class CopyWith$Variables$Mutation$EditDestroyImage<TRes> {
  factory CopyWith$Variables$Mutation$EditDestroyImage(
    Variables$Mutation$EditDestroyImage instance,
    TRes Function(Variables$Mutation$EditDestroyImage) then,
  ) = _CopyWithImpl$Variables$Mutation$EditDestroyImage;

  factory CopyWith$Variables$Mutation$EditDestroyImage.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditDestroyImage;

  TRes call({Input$ImageDestroyInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditDestroyImage<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyImage<TRes> {
  _CopyWithImpl$Variables$Mutation$EditDestroyImage(this._instance, this._then);

  final Variables$Mutation$EditDestroyImage _instance;

  final TRes Function(Variables$Mutation$EditDestroyImage) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditDestroyImage._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$ImageDestroyInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditDestroyImage<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyImage<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditDestroyImage(this._res);

  TRes _res;

  call({Input$ImageDestroyInput? input}) => _res;
}

class Mutation$EditDestroyImage {
  Mutation$EditDestroyImage({
    required this.imageDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditDestroyImage.fromJson(Map<String, dynamic> json) {
    final l$imageDestroy = json['imageDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$EditDestroyImage(
      imageDestroy: (l$imageDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool imageDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$imageDestroy = imageDestroy;
    _resultData['imageDestroy'] = l$imageDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$imageDestroy = imageDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$imageDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditDestroyImage ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$imageDestroy = imageDestroy;
    final lOther$imageDestroy = other.imageDestroy;
    if (l$imageDestroy != lOther$imageDestroy) {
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

extension UtilityExtension$Mutation$EditDestroyImage
    on Mutation$EditDestroyImage {
  CopyWith$Mutation$EditDestroyImage<Mutation$EditDestroyImage> get copyWith =>
      CopyWith$Mutation$EditDestroyImage(this, (i) => i);
}

abstract class CopyWith$Mutation$EditDestroyImage<TRes> {
  factory CopyWith$Mutation$EditDestroyImage(
    Mutation$EditDestroyImage instance,
    TRes Function(Mutation$EditDestroyImage) then,
  ) = _CopyWithImpl$Mutation$EditDestroyImage;

  factory CopyWith$Mutation$EditDestroyImage.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditDestroyImage;

  TRes call({bool? imageDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$EditDestroyImage<TRes>
    implements CopyWith$Mutation$EditDestroyImage<TRes> {
  _CopyWithImpl$Mutation$EditDestroyImage(this._instance, this._then);

  final Mutation$EditDestroyImage _instance;

  final TRes Function(Mutation$EditDestroyImage) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? imageDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditDestroyImage(
      imageDestroy: imageDestroy == _undefined || imageDestroy == null
          ? _instance.imageDestroy
          : (imageDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$EditDestroyImage<TRes>
    implements CopyWith$Mutation$EditDestroyImage<TRes> {
  _CopyWithStubImpl$Mutation$EditDestroyImage(this._res);

  TRes _res;

  call({bool? imageDestroy, String? $__typename}) => _res;
}

const documentNodeMutationEditDestroyImage = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditDestroyImage'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ImageDestroyInput'),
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
            name: NameNode(value: 'imageDestroy'),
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
Mutation$EditDestroyImage _parserFn$Mutation$EditDestroyImage(
  Map<String, dynamic> data,
) => Mutation$EditDestroyImage.fromJson(data);
typedef OnMutationCompleted$Mutation$EditDestroyImage = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditDestroyImage?,
);

class Options$Mutation$EditDestroyImage
    extends graphql.MutationOptions<Mutation$EditDestroyImage> {
  Options$Mutation$EditDestroyImage({
    String? operationName,
    required Variables$Mutation$EditDestroyImage variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyImage? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyImage? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyImage>? update,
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
                     : _parserFn$Mutation$EditDestroyImage(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyImage,
         parserFn: _parserFn$Mutation$EditDestroyImage,
       );

  final OnMutationCompleted$Mutation$EditDestroyImage? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditDestroyImage
    extends graphql.WatchQueryOptions<Mutation$EditDestroyImage> {
  WatchOptions$Mutation$EditDestroyImage({
    String? operationName,
    required Variables$Mutation$EditDestroyImage variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyImage? typedOptimisticResult,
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
         document: documentNodeMutationEditDestroyImage,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditDestroyImage,
       );
}

extension ClientExtension$Mutation$EditDestroyImage on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditDestroyImage>>
  mutate$EditDestroyImage(Options$Mutation$EditDestroyImage options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditDestroyImage>
  watchMutation$EditDestroyImage(
    WatchOptions$Mutation$EditDestroyImage options,
  ) => this.watchMutation(options);
}

class Mutation$EditDestroyImage$HookResult {
  Mutation$EditDestroyImage$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditDestroyImage runMutation;

  final graphql.QueryResult<Mutation$EditDestroyImage> result;
}

Mutation$EditDestroyImage$HookResult useMutation$EditDestroyImage([
  WidgetOptions$Mutation$EditDestroyImage? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditDestroyImage(),
  );
  return Mutation$EditDestroyImage$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditDestroyImage>
useWatchMutation$EditDestroyImage(
  WatchOptions$Mutation$EditDestroyImage options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditDestroyImage
    extends graphql.MutationOptions<Mutation$EditDestroyImage> {
  WidgetOptions$Mutation$EditDestroyImage({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyImage? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyImage? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyImage>? update,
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
                     : _parserFn$Mutation$EditDestroyImage(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyImage,
         parserFn: _parserFn$Mutation$EditDestroyImage,
       );

  final OnMutationCompleted$Mutation$EditDestroyImage? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditDestroyImage =
    graphql.MultiSourceResult<Mutation$EditDestroyImage> Function(
      Variables$Mutation$EditDestroyImage, {
      Object? optimisticResult,
      Mutation$EditDestroyImage? typedOptimisticResult,
    });
typedef Builder$Mutation$EditDestroyImage = widgets.Widget Function(
  RunMutation$Mutation$EditDestroyImage,
  graphql.QueryResult<Mutation$EditDestroyImage>?,
);

class Mutation$EditDestroyImage$Widget
    extends graphql_flutter.Mutation<Mutation$EditDestroyImage> {
  Mutation$EditDestroyImage$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditDestroyImage? options,
    required Builder$Mutation$EditDestroyImage builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditDestroyImage(),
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

class Variables$Mutation$EditDestroyGallery {
  factory Variables$Mutation$EditDestroyGallery({
    required Input$GalleryDestroyInput input,
  }) => Variables$Mutation$EditDestroyGallery._({r'input': input});

  Variables$Mutation$EditDestroyGallery._(this._$data);

  factory Variables$Mutation$EditDestroyGallery.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryDestroyInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditDestroyGallery._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryDestroyInput get input =>
      (_$data['input'] as Input$GalleryDestroyInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditDestroyGallery<
    Variables$Mutation$EditDestroyGallery
  >
  get copyWith =>
      CopyWith$Variables$Mutation$EditDestroyGallery(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditDestroyGallery ||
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

abstract class CopyWith$Variables$Mutation$EditDestroyGallery<TRes> {
  factory CopyWith$Variables$Mutation$EditDestroyGallery(
    Variables$Mutation$EditDestroyGallery instance,
    TRes Function(Variables$Mutation$EditDestroyGallery) then,
  ) = _CopyWithImpl$Variables$Mutation$EditDestroyGallery;

  factory CopyWith$Variables$Mutation$EditDestroyGallery.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditDestroyGallery;

  TRes call({Input$GalleryDestroyInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditDestroyGallery<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyGallery<TRes> {
  _CopyWithImpl$Variables$Mutation$EditDestroyGallery(
    this._instance,
    this._then,
  );

  final Variables$Mutation$EditDestroyGallery _instance;

  final TRes Function(Variables$Mutation$EditDestroyGallery) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditDestroyGallery._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GalleryDestroyInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditDestroyGallery<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyGallery<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditDestroyGallery(this._res);

  TRes _res;

  call({Input$GalleryDestroyInput? input}) => _res;
}

class Mutation$EditDestroyGallery {
  Mutation$EditDestroyGallery({
    required this.galleryDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditDestroyGallery.fromJson(Map<String, dynamic> json) {
    final l$galleryDestroy = json['galleryDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$EditDestroyGallery(
      galleryDestroy: (l$galleryDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool galleryDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleryDestroy = galleryDestroy;
    _resultData['galleryDestroy'] = l$galleryDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleryDestroy = galleryDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$galleryDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditDestroyGallery ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleryDestroy = galleryDestroy;
    final lOther$galleryDestroy = other.galleryDestroy;
    if (l$galleryDestroy != lOther$galleryDestroy) {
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

extension UtilityExtension$Mutation$EditDestroyGallery
    on Mutation$EditDestroyGallery {
  CopyWith$Mutation$EditDestroyGallery<Mutation$EditDestroyGallery>
  get copyWith => CopyWith$Mutation$EditDestroyGallery(this, (i) => i);
}

abstract class CopyWith$Mutation$EditDestroyGallery<TRes> {
  factory CopyWith$Mutation$EditDestroyGallery(
    Mutation$EditDestroyGallery instance,
    TRes Function(Mutation$EditDestroyGallery) then,
  ) = _CopyWithImpl$Mutation$EditDestroyGallery;

  factory CopyWith$Mutation$EditDestroyGallery.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditDestroyGallery;

  TRes call({bool? galleryDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$EditDestroyGallery<TRes>
    implements CopyWith$Mutation$EditDestroyGallery<TRes> {
  _CopyWithImpl$Mutation$EditDestroyGallery(this._instance, this._then);

  final Mutation$EditDestroyGallery _instance;

  final TRes Function(Mutation$EditDestroyGallery) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleryDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditDestroyGallery(
      galleryDestroy: galleryDestroy == _undefined || galleryDestroy == null
          ? _instance.galleryDestroy
          : (galleryDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$EditDestroyGallery<TRes>
    implements CopyWith$Mutation$EditDestroyGallery<TRes> {
  _CopyWithStubImpl$Mutation$EditDestroyGallery(this._res);

  TRes _res;

  call({bool? galleryDestroy, String? $__typename}) => _res;
}

const documentNodeMutationEditDestroyGallery = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditDestroyGallery'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryDestroyInput'),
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
            name: NameNode(value: 'galleryDestroy'),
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
Mutation$EditDestroyGallery _parserFn$Mutation$EditDestroyGallery(
  Map<String, dynamic> data,
) => Mutation$EditDestroyGallery.fromJson(data);
typedef OnMutationCompleted$Mutation$EditDestroyGallery =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$EditDestroyGallery?,
    );

class Options$Mutation$EditDestroyGallery
    extends graphql.MutationOptions<Mutation$EditDestroyGallery> {
  Options$Mutation$EditDestroyGallery({
    String? operationName,
    required Variables$Mutation$EditDestroyGallery variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyGallery? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyGallery? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyGallery>? update,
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
                     : _parserFn$Mutation$EditDestroyGallery(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyGallery,
         parserFn: _parserFn$Mutation$EditDestroyGallery,
       );

  final OnMutationCompleted$Mutation$EditDestroyGallery? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditDestroyGallery
    extends graphql.WatchQueryOptions<Mutation$EditDestroyGallery> {
  WatchOptions$Mutation$EditDestroyGallery({
    String? operationName,
    required Variables$Mutation$EditDestroyGallery variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyGallery? typedOptimisticResult,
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
         document: documentNodeMutationEditDestroyGallery,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditDestroyGallery,
       );
}

extension ClientExtension$Mutation$EditDestroyGallery on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditDestroyGallery>>
  mutate$EditDestroyGallery(
    Options$Mutation$EditDestroyGallery options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditDestroyGallery>
  watchMutation$EditDestroyGallery(
    WatchOptions$Mutation$EditDestroyGallery options,
  ) => this.watchMutation(options);
}

class Mutation$EditDestroyGallery$HookResult {
  Mutation$EditDestroyGallery$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditDestroyGallery runMutation;

  final graphql.QueryResult<Mutation$EditDestroyGallery> result;
}

Mutation$EditDestroyGallery$HookResult useMutation$EditDestroyGallery([
  WidgetOptions$Mutation$EditDestroyGallery? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditDestroyGallery(),
  );
  return Mutation$EditDestroyGallery$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditDestroyGallery>
useWatchMutation$EditDestroyGallery(
  WatchOptions$Mutation$EditDestroyGallery options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditDestroyGallery
    extends graphql.MutationOptions<Mutation$EditDestroyGallery> {
  WidgetOptions$Mutation$EditDestroyGallery({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyGallery? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyGallery? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyGallery>? update,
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
                     : _parserFn$Mutation$EditDestroyGallery(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyGallery,
         parserFn: _parserFn$Mutation$EditDestroyGallery,
       );

  final OnMutationCompleted$Mutation$EditDestroyGallery? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditDestroyGallery =
    graphql.MultiSourceResult<Mutation$EditDestroyGallery> Function(
      Variables$Mutation$EditDestroyGallery, {
      Object? optimisticResult,
      Mutation$EditDestroyGallery? typedOptimisticResult,
    });
typedef Builder$Mutation$EditDestroyGallery = widgets.Widget Function(
  RunMutation$Mutation$EditDestroyGallery,
  graphql.QueryResult<Mutation$EditDestroyGallery>?,
);

class Mutation$EditDestroyGallery$Widget
    extends graphql_flutter.Mutation<Mutation$EditDestroyGallery> {
  Mutation$EditDestroyGallery$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditDestroyGallery? options,
    required Builder$Mutation$EditDestroyGallery builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditDestroyGallery(),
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

class Variables$Mutation$EditDestroyPerformer {
  factory Variables$Mutation$EditDestroyPerformer({
    required Input$PerformerDestroyInput input,
  }) => Variables$Mutation$EditDestroyPerformer._({r'input': input});

  Variables$Mutation$EditDestroyPerformer._(this._$data);

  factory Variables$Mutation$EditDestroyPerformer.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$PerformerDestroyInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditDestroyPerformer._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$PerformerDestroyInput get input =>
      (_$data['input'] as Input$PerformerDestroyInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditDestroyPerformer<
    Variables$Mutation$EditDestroyPerformer
  >
  get copyWith =>
      CopyWith$Variables$Mutation$EditDestroyPerformer(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditDestroyPerformer ||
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

abstract class CopyWith$Variables$Mutation$EditDestroyPerformer<TRes> {
  factory CopyWith$Variables$Mutation$EditDestroyPerformer(
    Variables$Mutation$EditDestroyPerformer instance,
    TRes Function(Variables$Mutation$EditDestroyPerformer) then,
  ) = _CopyWithImpl$Variables$Mutation$EditDestroyPerformer;

  factory CopyWith$Variables$Mutation$EditDestroyPerformer.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditDestroyPerformer;

  TRes call({Input$PerformerDestroyInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditDestroyPerformer<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyPerformer<TRes> {
  _CopyWithImpl$Variables$Mutation$EditDestroyPerformer(
    this._instance,
    this._then,
  );

  final Variables$Mutation$EditDestroyPerformer _instance;

  final TRes Function(Variables$Mutation$EditDestroyPerformer) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditDestroyPerformer._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$PerformerDestroyInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditDestroyPerformer<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyPerformer<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditDestroyPerformer(this._res);

  TRes _res;

  call({Input$PerformerDestroyInput? input}) => _res;
}

class Mutation$EditDestroyPerformer {
  Mutation$EditDestroyPerformer({
    required this.performerDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditDestroyPerformer.fromJson(Map<String, dynamic> json) {
    final l$performerDestroy = json['performerDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$EditDestroyPerformer(
      performerDestroy: (l$performerDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool performerDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performerDestroy = performerDestroy;
    _resultData['performerDestroy'] = l$performerDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performerDestroy = performerDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$performerDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditDestroyPerformer ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$performerDestroy = performerDestroy;
    final lOther$performerDestroy = other.performerDestroy;
    if (l$performerDestroy != lOther$performerDestroy) {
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

extension UtilityExtension$Mutation$EditDestroyPerformer
    on Mutation$EditDestroyPerformer {
  CopyWith$Mutation$EditDestroyPerformer<Mutation$EditDestroyPerformer>
  get copyWith => CopyWith$Mutation$EditDestroyPerformer(this, (i) => i);
}

abstract class CopyWith$Mutation$EditDestroyPerformer<TRes> {
  factory CopyWith$Mutation$EditDestroyPerformer(
    Mutation$EditDestroyPerformer instance,
    TRes Function(Mutation$EditDestroyPerformer) then,
  ) = _CopyWithImpl$Mutation$EditDestroyPerformer;

  factory CopyWith$Mutation$EditDestroyPerformer.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditDestroyPerformer;

  TRes call({bool? performerDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$EditDestroyPerformer<TRes>
    implements CopyWith$Mutation$EditDestroyPerformer<TRes> {
  _CopyWithImpl$Mutation$EditDestroyPerformer(this._instance, this._then);

  final Mutation$EditDestroyPerformer _instance;

  final TRes Function(Mutation$EditDestroyPerformer) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performerDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditDestroyPerformer(
      performerDestroy:
          performerDestroy == _undefined || performerDestroy == null
          ? _instance.performerDestroy
          : (performerDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$EditDestroyPerformer<TRes>
    implements CopyWith$Mutation$EditDestroyPerformer<TRes> {
  _CopyWithStubImpl$Mutation$EditDestroyPerformer(this._res);

  TRes _res;

  call({bool? performerDestroy, String? $__typename}) => _res;
}

const documentNodeMutationEditDestroyPerformer = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditDestroyPerformer'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'PerformerDestroyInput'),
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
            name: NameNode(value: 'performerDestroy'),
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
Mutation$EditDestroyPerformer _parserFn$Mutation$EditDestroyPerformer(
  Map<String, dynamic> data,
) => Mutation$EditDestroyPerformer.fromJson(data);
typedef OnMutationCompleted$Mutation$EditDestroyPerformer =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$EditDestroyPerformer?,
    );

class Options$Mutation$EditDestroyPerformer
    extends graphql.MutationOptions<Mutation$EditDestroyPerformer> {
  Options$Mutation$EditDestroyPerformer({
    String? operationName,
    required Variables$Mutation$EditDestroyPerformer variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyPerformer? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyPerformer? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyPerformer>? update,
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
                     : _parserFn$Mutation$EditDestroyPerformer(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyPerformer,
         parserFn: _parserFn$Mutation$EditDestroyPerformer,
       );

  final OnMutationCompleted$Mutation$EditDestroyPerformer?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditDestroyPerformer
    extends graphql.WatchQueryOptions<Mutation$EditDestroyPerformer> {
  WatchOptions$Mutation$EditDestroyPerformer({
    String? operationName,
    required Variables$Mutation$EditDestroyPerformer variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyPerformer? typedOptimisticResult,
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
         document: documentNodeMutationEditDestroyPerformer,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditDestroyPerformer,
       );
}

extension ClientExtension$Mutation$EditDestroyPerformer
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditDestroyPerformer>>
  mutate$EditDestroyPerformer(
    Options$Mutation$EditDestroyPerformer options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditDestroyPerformer>
  watchMutation$EditDestroyPerformer(
    WatchOptions$Mutation$EditDestroyPerformer options,
  ) => this.watchMutation(options);
}

class Mutation$EditDestroyPerformer$HookResult {
  Mutation$EditDestroyPerformer$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditDestroyPerformer runMutation;

  final graphql.QueryResult<Mutation$EditDestroyPerformer> result;
}

Mutation$EditDestroyPerformer$HookResult useMutation$EditDestroyPerformer([
  WidgetOptions$Mutation$EditDestroyPerformer? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditDestroyPerformer(),
  );
  return Mutation$EditDestroyPerformer$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditDestroyPerformer>
useWatchMutation$EditDestroyPerformer(
  WatchOptions$Mutation$EditDestroyPerformer options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditDestroyPerformer
    extends graphql.MutationOptions<Mutation$EditDestroyPerformer> {
  WidgetOptions$Mutation$EditDestroyPerformer({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyPerformer? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyPerformer? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyPerformer>? update,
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
                     : _parserFn$Mutation$EditDestroyPerformer(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyPerformer,
         parserFn: _parserFn$Mutation$EditDestroyPerformer,
       );

  final OnMutationCompleted$Mutation$EditDestroyPerformer?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditDestroyPerformer =
    graphql.MultiSourceResult<Mutation$EditDestroyPerformer> Function(
      Variables$Mutation$EditDestroyPerformer, {
      Object? optimisticResult,
      Mutation$EditDestroyPerformer? typedOptimisticResult,
    });
typedef Builder$Mutation$EditDestroyPerformer = widgets.Widget Function(
  RunMutation$Mutation$EditDestroyPerformer,
  graphql.QueryResult<Mutation$EditDestroyPerformer>?,
);

class Mutation$EditDestroyPerformer$Widget
    extends graphql_flutter.Mutation<Mutation$EditDestroyPerformer> {
  Mutation$EditDestroyPerformer$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditDestroyPerformer? options,
    required Builder$Mutation$EditDestroyPerformer builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditDestroyPerformer(),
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

class Variables$Mutation$EditDestroyStudio {
  factory Variables$Mutation$EditDestroyStudio({
    required Input$StudioDestroyInput input,
  }) => Variables$Mutation$EditDestroyStudio._({r'input': input});

  Variables$Mutation$EditDestroyStudio._(this._$data);

  factory Variables$Mutation$EditDestroyStudio.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$StudioDestroyInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditDestroyStudio._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$StudioDestroyInput get input =>
      (_$data['input'] as Input$StudioDestroyInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditDestroyStudio<
    Variables$Mutation$EditDestroyStudio
  >
  get copyWith => CopyWith$Variables$Mutation$EditDestroyStudio(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditDestroyStudio ||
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

abstract class CopyWith$Variables$Mutation$EditDestroyStudio<TRes> {
  factory CopyWith$Variables$Mutation$EditDestroyStudio(
    Variables$Mutation$EditDestroyStudio instance,
    TRes Function(Variables$Mutation$EditDestroyStudio) then,
  ) = _CopyWithImpl$Variables$Mutation$EditDestroyStudio;

  factory CopyWith$Variables$Mutation$EditDestroyStudio.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditDestroyStudio;

  TRes call({Input$StudioDestroyInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditDestroyStudio<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyStudio<TRes> {
  _CopyWithImpl$Variables$Mutation$EditDestroyStudio(
    this._instance,
    this._then,
  );

  final Variables$Mutation$EditDestroyStudio _instance;

  final TRes Function(Variables$Mutation$EditDestroyStudio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditDestroyStudio._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$StudioDestroyInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditDestroyStudio<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyStudio<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditDestroyStudio(this._res);

  TRes _res;

  call({Input$StudioDestroyInput? input}) => _res;
}

class Mutation$EditDestroyStudio {
  Mutation$EditDestroyStudio({
    required this.studioDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditDestroyStudio.fromJson(Map<String, dynamic> json) {
    final l$studioDestroy = json['studioDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$EditDestroyStudio(
      studioDestroy: (l$studioDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool studioDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$studioDestroy = studioDestroy;
    _resultData['studioDestroy'] = l$studioDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$studioDestroy = studioDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$studioDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditDestroyStudio ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$studioDestroy = studioDestroy;
    final lOther$studioDestroy = other.studioDestroy;
    if (l$studioDestroy != lOther$studioDestroy) {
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

extension UtilityExtension$Mutation$EditDestroyStudio
    on Mutation$EditDestroyStudio {
  CopyWith$Mutation$EditDestroyStudio<Mutation$EditDestroyStudio>
  get copyWith => CopyWith$Mutation$EditDestroyStudio(this, (i) => i);
}

abstract class CopyWith$Mutation$EditDestroyStudio<TRes> {
  factory CopyWith$Mutation$EditDestroyStudio(
    Mutation$EditDestroyStudio instance,
    TRes Function(Mutation$EditDestroyStudio) then,
  ) = _CopyWithImpl$Mutation$EditDestroyStudio;

  factory CopyWith$Mutation$EditDestroyStudio.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditDestroyStudio;

  TRes call({bool? studioDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$EditDestroyStudio<TRes>
    implements CopyWith$Mutation$EditDestroyStudio<TRes> {
  _CopyWithImpl$Mutation$EditDestroyStudio(this._instance, this._then);

  final Mutation$EditDestroyStudio _instance;

  final TRes Function(Mutation$EditDestroyStudio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? studioDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditDestroyStudio(
      studioDestroy: studioDestroy == _undefined || studioDestroy == null
          ? _instance.studioDestroy
          : (studioDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$EditDestroyStudio<TRes>
    implements CopyWith$Mutation$EditDestroyStudio<TRes> {
  _CopyWithStubImpl$Mutation$EditDestroyStudio(this._res);

  TRes _res;

  call({bool? studioDestroy, String? $__typename}) => _res;
}

const documentNodeMutationEditDestroyStudio = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditDestroyStudio'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'StudioDestroyInput'),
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
            name: NameNode(value: 'studioDestroy'),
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
Mutation$EditDestroyStudio _parserFn$Mutation$EditDestroyStudio(
  Map<String, dynamic> data,
) => Mutation$EditDestroyStudio.fromJson(data);
typedef OnMutationCompleted$Mutation$EditDestroyStudio =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$EditDestroyStudio?);

class Options$Mutation$EditDestroyStudio
    extends graphql.MutationOptions<Mutation$EditDestroyStudio> {
  Options$Mutation$EditDestroyStudio({
    String? operationName,
    required Variables$Mutation$EditDestroyStudio variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyStudio? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyStudio? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyStudio>? update,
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
                     : _parserFn$Mutation$EditDestroyStudio(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyStudio,
         parserFn: _parserFn$Mutation$EditDestroyStudio,
       );

  final OnMutationCompleted$Mutation$EditDestroyStudio? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditDestroyStudio
    extends graphql.WatchQueryOptions<Mutation$EditDestroyStudio> {
  WatchOptions$Mutation$EditDestroyStudio({
    String? operationName,
    required Variables$Mutation$EditDestroyStudio variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyStudio? typedOptimisticResult,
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
         document: documentNodeMutationEditDestroyStudio,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditDestroyStudio,
       );
}

extension ClientExtension$Mutation$EditDestroyStudio on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditDestroyStudio>>
  mutate$EditDestroyStudio(Options$Mutation$EditDestroyStudio options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditDestroyStudio>
  watchMutation$EditDestroyStudio(
    WatchOptions$Mutation$EditDestroyStudio options,
  ) => this.watchMutation(options);
}

class Mutation$EditDestroyStudio$HookResult {
  Mutation$EditDestroyStudio$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditDestroyStudio runMutation;

  final graphql.QueryResult<Mutation$EditDestroyStudio> result;
}

Mutation$EditDestroyStudio$HookResult useMutation$EditDestroyStudio([
  WidgetOptions$Mutation$EditDestroyStudio? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditDestroyStudio(),
  );
  return Mutation$EditDestroyStudio$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditDestroyStudio>
useWatchMutation$EditDestroyStudio(
  WatchOptions$Mutation$EditDestroyStudio options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditDestroyStudio
    extends graphql.MutationOptions<Mutation$EditDestroyStudio> {
  WidgetOptions$Mutation$EditDestroyStudio({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyStudio? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyStudio? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyStudio>? update,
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
                     : _parserFn$Mutation$EditDestroyStudio(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyStudio,
         parserFn: _parserFn$Mutation$EditDestroyStudio,
       );

  final OnMutationCompleted$Mutation$EditDestroyStudio? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditDestroyStudio =
    graphql.MultiSourceResult<Mutation$EditDestroyStudio> Function(
      Variables$Mutation$EditDestroyStudio, {
      Object? optimisticResult,
      Mutation$EditDestroyStudio? typedOptimisticResult,
    });
typedef Builder$Mutation$EditDestroyStudio = widgets.Widget Function(
  RunMutation$Mutation$EditDestroyStudio,
  graphql.QueryResult<Mutation$EditDestroyStudio>?,
);

class Mutation$EditDestroyStudio$Widget
    extends graphql_flutter.Mutation<Mutation$EditDestroyStudio> {
  Mutation$EditDestroyStudio$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditDestroyStudio? options,
    required Builder$Mutation$EditDestroyStudio builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditDestroyStudio(),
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

class Variables$Mutation$EditDestroyTag {
  factory Variables$Mutation$EditDestroyTag({
    required Input$TagDestroyInput input,
  }) => Variables$Mutation$EditDestroyTag._({r'input': input});

  Variables$Mutation$EditDestroyTag._(this._$data);

  factory Variables$Mutation$EditDestroyTag.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$TagDestroyInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditDestroyTag._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$TagDestroyInput get input => (_$data['input'] as Input$TagDestroyInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditDestroyTag<Variables$Mutation$EditDestroyTag>
  get copyWith => CopyWith$Variables$Mutation$EditDestroyTag(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditDestroyTag ||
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

abstract class CopyWith$Variables$Mutation$EditDestroyTag<TRes> {
  factory CopyWith$Variables$Mutation$EditDestroyTag(
    Variables$Mutation$EditDestroyTag instance,
    TRes Function(Variables$Mutation$EditDestroyTag) then,
  ) = _CopyWithImpl$Variables$Mutation$EditDestroyTag;

  factory CopyWith$Variables$Mutation$EditDestroyTag.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditDestroyTag;

  TRes call({Input$TagDestroyInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditDestroyTag<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyTag<TRes> {
  _CopyWithImpl$Variables$Mutation$EditDestroyTag(this._instance, this._then);

  final Variables$Mutation$EditDestroyTag _instance;

  final TRes Function(Variables$Mutation$EditDestroyTag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditDestroyTag._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$TagDestroyInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditDestroyTag<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyTag<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditDestroyTag(this._res);

  TRes _res;

  call({Input$TagDestroyInput? input}) => _res;
}

class Mutation$EditDestroyTag {
  Mutation$EditDestroyTag({
    required this.tagDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditDestroyTag.fromJson(Map<String, dynamic> json) {
    final l$tagDestroy = json['tagDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$EditDestroyTag(
      tagDestroy: (l$tagDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool tagDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$tagDestroy = tagDestroy;
    _resultData['tagDestroy'] = l$tagDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$tagDestroy = tagDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$tagDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditDestroyTag || runtimeType != other.runtimeType) {
      return false;
    }
    final l$tagDestroy = tagDestroy;
    final lOther$tagDestroy = other.tagDestroy;
    if (l$tagDestroy != lOther$tagDestroy) {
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

extension UtilityExtension$Mutation$EditDestroyTag on Mutation$EditDestroyTag {
  CopyWith$Mutation$EditDestroyTag<Mutation$EditDestroyTag> get copyWith =>
      CopyWith$Mutation$EditDestroyTag(this, (i) => i);
}

abstract class CopyWith$Mutation$EditDestroyTag<TRes> {
  factory CopyWith$Mutation$EditDestroyTag(
    Mutation$EditDestroyTag instance,
    TRes Function(Mutation$EditDestroyTag) then,
  ) = _CopyWithImpl$Mutation$EditDestroyTag;

  factory CopyWith$Mutation$EditDestroyTag.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditDestroyTag;

  TRes call({bool? tagDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$EditDestroyTag<TRes>
    implements CopyWith$Mutation$EditDestroyTag<TRes> {
  _CopyWithImpl$Mutation$EditDestroyTag(this._instance, this._then);

  final Mutation$EditDestroyTag _instance;

  final TRes Function(Mutation$EditDestroyTag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? tagDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditDestroyTag(
      tagDestroy: tagDestroy == _undefined || tagDestroy == null
          ? _instance.tagDestroy
          : (tagDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$EditDestroyTag<TRes>
    implements CopyWith$Mutation$EditDestroyTag<TRes> {
  _CopyWithStubImpl$Mutation$EditDestroyTag(this._res);

  TRes _res;

  call({bool? tagDestroy, String? $__typename}) => _res;
}

const documentNodeMutationEditDestroyTag = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditDestroyTag'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'TagDestroyInput'),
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
            name: NameNode(value: 'tagDestroy'),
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
Mutation$EditDestroyTag _parserFn$Mutation$EditDestroyTag(
  Map<String, dynamic> data,
) => Mutation$EditDestroyTag.fromJson(data);
typedef OnMutationCompleted$Mutation$EditDestroyTag = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditDestroyTag?,
);

class Options$Mutation$EditDestroyTag
    extends graphql.MutationOptions<Mutation$EditDestroyTag> {
  Options$Mutation$EditDestroyTag({
    String? operationName,
    required Variables$Mutation$EditDestroyTag variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyTag? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyTag? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyTag>? update,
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
                 data == null ? null : _parserFn$Mutation$EditDestroyTag(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyTag,
         parserFn: _parserFn$Mutation$EditDestroyTag,
       );

  final OnMutationCompleted$Mutation$EditDestroyTag? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditDestroyTag
    extends graphql.WatchQueryOptions<Mutation$EditDestroyTag> {
  WatchOptions$Mutation$EditDestroyTag({
    String? operationName,
    required Variables$Mutation$EditDestroyTag variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyTag? typedOptimisticResult,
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
         document: documentNodeMutationEditDestroyTag,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditDestroyTag,
       );
}

extension ClientExtension$Mutation$EditDestroyTag on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditDestroyTag>> mutate$EditDestroyTag(
    Options$Mutation$EditDestroyTag options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditDestroyTag> watchMutation$EditDestroyTag(
    WatchOptions$Mutation$EditDestroyTag options,
  ) => this.watchMutation(options);
}

class Mutation$EditDestroyTag$HookResult {
  Mutation$EditDestroyTag$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditDestroyTag runMutation;

  final graphql.QueryResult<Mutation$EditDestroyTag> result;
}

Mutation$EditDestroyTag$HookResult useMutation$EditDestroyTag([
  WidgetOptions$Mutation$EditDestroyTag? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditDestroyTag(),
  );
  return Mutation$EditDestroyTag$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditDestroyTag>
useWatchMutation$EditDestroyTag(WatchOptions$Mutation$EditDestroyTag options) =>
    graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditDestroyTag
    extends graphql.MutationOptions<Mutation$EditDestroyTag> {
  WidgetOptions$Mutation$EditDestroyTag({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyTag? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyTag? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyTag>? update,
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
                 data == null ? null : _parserFn$Mutation$EditDestroyTag(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyTag,
         parserFn: _parserFn$Mutation$EditDestroyTag,
       );

  final OnMutationCompleted$Mutation$EditDestroyTag? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditDestroyTag =
    graphql.MultiSourceResult<Mutation$EditDestroyTag> Function(
      Variables$Mutation$EditDestroyTag, {
      Object? optimisticResult,
      Mutation$EditDestroyTag? typedOptimisticResult,
    });
typedef Builder$Mutation$EditDestroyTag = widgets.Widget Function(
  RunMutation$Mutation$EditDestroyTag,
  graphql.QueryResult<Mutation$EditDestroyTag>?,
);

class Mutation$EditDestroyTag$Widget
    extends graphql_flutter.Mutation<Mutation$EditDestroyTag> {
  Mutation$EditDestroyTag$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditDestroyTag? options,
    required Builder$Mutation$EditDestroyTag builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditDestroyTag(),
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

class Variables$Mutation$EditDestroyGroup {
  factory Variables$Mutation$EditDestroyGroup({
    required Input$GroupDestroyInput input,
  }) => Variables$Mutation$EditDestroyGroup._({r'input': input});

  Variables$Mutation$EditDestroyGroup._(this._$data);

  factory Variables$Mutation$EditDestroyGroup.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GroupDestroyInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$EditDestroyGroup._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GroupDestroyInput get input =>
      (_$data['input'] as Input$GroupDestroyInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$EditDestroyGroup<
    Variables$Mutation$EditDestroyGroup
  >
  get copyWith => CopyWith$Variables$Mutation$EditDestroyGroup(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditDestroyGroup ||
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

abstract class CopyWith$Variables$Mutation$EditDestroyGroup<TRes> {
  factory CopyWith$Variables$Mutation$EditDestroyGroup(
    Variables$Mutation$EditDestroyGroup instance,
    TRes Function(Variables$Mutation$EditDestroyGroup) then,
  ) = _CopyWithImpl$Variables$Mutation$EditDestroyGroup;

  factory CopyWith$Variables$Mutation$EditDestroyGroup.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditDestroyGroup;

  TRes call({Input$GroupDestroyInput? input});
}

class _CopyWithImpl$Variables$Mutation$EditDestroyGroup<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyGroup<TRes> {
  _CopyWithImpl$Variables$Mutation$EditDestroyGroup(this._instance, this._then);

  final Variables$Mutation$EditDestroyGroup _instance;

  final TRes Function(Variables$Mutation$EditDestroyGroup) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$EditDestroyGroup._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GroupDestroyInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditDestroyGroup<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyGroup<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditDestroyGroup(this._res);

  TRes _res;

  call({Input$GroupDestroyInput? input}) => _res;
}

class Mutation$EditDestroyGroup {
  Mutation$EditDestroyGroup({
    required this.groupDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditDestroyGroup.fromJson(Map<String, dynamic> json) {
    final l$groupDestroy = json['groupDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$EditDestroyGroup(
      groupDestroy: (l$groupDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool groupDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$groupDestroy = groupDestroy;
    _resultData['groupDestroy'] = l$groupDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$groupDestroy = groupDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$groupDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditDestroyGroup ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$groupDestroy = groupDestroy;
    final lOther$groupDestroy = other.groupDestroy;
    if (l$groupDestroy != lOther$groupDestroy) {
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

extension UtilityExtension$Mutation$EditDestroyGroup
    on Mutation$EditDestroyGroup {
  CopyWith$Mutation$EditDestroyGroup<Mutation$EditDestroyGroup> get copyWith =>
      CopyWith$Mutation$EditDestroyGroup(this, (i) => i);
}

abstract class CopyWith$Mutation$EditDestroyGroup<TRes> {
  factory CopyWith$Mutation$EditDestroyGroup(
    Mutation$EditDestroyGroup instance,
    TRes Function(Mutation$EditDestroyGroup) then,
  ) = _CopyWithImpl$Mutation$EditDestroyGroup;

  factory CopyWith$Mutation$EditDestroyGroup.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditDestroyGroup;

  TRes call({bool? groupDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$EditDestroyGroup<TRes>
    implements CopyWith$Mutation$EditDestroyGroup<TRes> {
  _CopyWithImpl$Mutation$EditDestroyGroup(this._instance, this._then);

  final Mutation$EditDestroyGroup _instance;

  final TRes Function(Mutation$EditDestroyGroup) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? groupDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditDestroyGroup(
      groupDestroy: groupDestroy == _undefined || groupDestroy == null
          ? _instance.groupDestroy
          : (groupDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$EditDestroyGroup<TRes>
    implements CopyWith$Mutation$EditDestroyGroup<TRes> {
  _CopyWithStubImpl$Mutation$EditDestroyGroup(this._res);

  TRes _res;

  call({bool? groupDestroy, String? $__typename}) => _res;
}

const documentNodeMutationEditDestroyGroup = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditDestroyGroup'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GroupDestroyInput'),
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
            name: NameNode(value: 'groupDestroy'),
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
Mutation$EditDestroyGroup _parserFn$Mutation$EditDestroyGroup(
  Map<String, dynamic> data,
) => Mutation$EditDestroyGroup.fromJson(data);
typedef OnMutationCompleted$Mutation$EditDestroyGroup = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$EditDestroyGroup?,
);

class Options$Mutation$EditDestroyGroup
    extends graphql.MutationOptions<Mutation$EditDestroyGroup> {
  Options$Mutation$EditDestroyGroup({
    String? operationName,
    required Variables$Mutation$EditDestroyGroup variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyGroup? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyGroup? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyGroup>? update,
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
                     : _parserFn$Mutation$EditDestroyGroup(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyGroup,
         parserFn: _parserFn$Mutation$EditDestroyGroup,
       );

  final OnMutationCompleted$Mutation$EditDestroyGroup? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditDestroyGroup
    extends graphql.WatchQueryOptions<Mutation$EditDestroyGroup> {
  WatchOptions$Mutation$EditDestroyGroup({
    String? operationName,
    required Variables$Mutation$EditDestroyGroup variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyGroup? typedOptimisticResult,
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
         document: documentNodeMutationEditDestroyGroup,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditDestroyGroup,
       );
}

extension ClientExtension$Mutation$EditDestroyGroup on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditDestroyGroup>>
  mutate$EditDestroyGroup(Options$Mutation$EditDestroyGroup options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditDestroyGroup>
  watchMutation$EditDestroyGroup(
    WatchOptions$Mutation$EditDestroyGroup options,
  ) => this.watchMutation(options);
}

class Mutation$EditDestroyGroup$HookResult {
  Mutation$EditDestroyGroup$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditDestroyGroup runMutation;

  final graphql.QueryResult<Mutation$EditDestroyGroup> result;
}

Mutation$EditDestroyGroup$HookResult useMutation$EditDestroyGroup([
  WidgetOptions$Mutation$EditDestroyGroup? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditDestroyGroup(),
  );
  return Mutation$EditDestroyGroup$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditDestroyGroup>
useWatchMutation$EditDestroyGroup(
  WatchOptions$Mutation$EditDestroyGroup options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditDestroyGroup
    extends graphql.MutationOptions<Mutation$EditDestroyGroup> {
  WidgetOptions$Mutation$EditDestroyGroup({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyGroup? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyGroup? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyGroup>? update,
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
                     : _parserFn$Mutation$EditDestroyGroup(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyGroup,
         parserFn: _parserFn$Mutation$EditDestroyGroup,
       );

  final OnMutationCompleted$Mutation$EditDestroyGroup? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditDestroyGroup =
    graphql.MultiSourceResult<Mutation$EditDestroyGroup> Function(
      Variables$Mutation$EditDestroyGroup, {
      Object? optimisticResult,
      Mutation$EditDestroyGroup? typedOptimisticResult,
    });
typedef Builder$Mutation$EditDestroyGroup = widgets.Widget Function(
  RunMutation$Mutation$EditDestroyGroup,
  graphql.QueryResult<Mutation$EditDestroyGroup>?,
);

class Mutation$EditDestroyGroup$Widget
    extends graphql_flutter.Mutation<Mutation$EditDestroyGroup> {
  Mutation$EditDestroyGroup$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditDestroyGroup? options,
    required Builder$Mutation$EditDestroyGroup builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditDestroyGroup(),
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

class Variables$Mutation$EditDestroyMarker {
  factory Variables$Mutation$EditDestroyMarker({required String id}) =>
      Variables$Mutation$EditDestroyMarker._({r'id': id});

  Variables$Mutation$EditDestroyMarker._(this._$data);

  factory Variables$Mutation$EditDestroyMarker.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Mutation$EditDestroyMarker._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Mutation$EditDestroyMarker<
    Variables$Mutation$EditDestroyMarker
  >
  get copyWith => CopyWith$Variables$Mutation$EditDestroyMarker(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$EditDestroyMarker ||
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

abstract class CopyWith$Variables$Mutation$EditDestroyMarker<TRes> {
  factory CopyWith$Variables$Mutation$EditDestroyMarker(
    Variables$Mutation$EditDestroyMarker instance,
    TRes Function(Variables$Mutation$EditDestroyMarker) then,
  ) = _CopyWithImpl$Variables$Mutation$EditDestroyMarker;

  factory CopyWith$Variables$Mutation$EditDestroyMarker.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$EditDestroyMarker;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Mutation$EditDestroyMarker<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyMarker<TRes> {
  _CopyWithImpl$Variables$Mutation$EditDestroyMarker(
    this._instance,
    this._then,
  );

  final Variables$Mutation$EditDestroyMarker _instance;

  final TRes Function(Variables$Mutation$EditDestroyMarker) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Mutation$EditDestroyMarker._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$EditDestroyMarker<TRes>
    implements CopyWith$Variables$Mutation$EditDestroyMarker<TRes> {
  _CopyWithStubImpl$Variables$Mutation$EditDestroyMarker(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Mutation$EditDestroyMarker {
  Mutation$EditDestroyMarker({
    required this.sceneMarkerDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$EditDestroyMarker.fromJson(Map<String, dynamic> json) {
    final l$sceneMarkerDestroy = json['sceneMarkerDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$EditDestroyMarker(
      sceneMarkerDestroy: (l$sceneMarkerDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool sceneMarkerDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneMarkerDestroy = sceneMarkerDestroy;
    _resultData['sceneMarkerDestroy'] = l$sceneMarkerDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneMarkerDestroy = sceneMarkerDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneMarkerDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$EditDestroyMarker ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneMarkerDestroy = sceneMarkerDestroy;
    final lOther$sceneMarkerDestroy = other.sceneMarkerDestroy;
    if (l$sceneMarkerDestroy != lOther$sceneMarkerDestroy) {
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

extension UtilityExtension$Mutation$EditDestroyMarker
    on Mutation$EditDestroyMarker {
  CopyWith$Mutation$EditDestroyMarker<Mutation$EditDestroyMarker>
  get copyWith => CopyWith$Mutation$EditDestroyMarker(this, (i) => i);
}

abstract class CopyWith$Mutation$EditDestroyMarker<TRes> {
  factory CopyWith$Mutation$EditDestroyMarker(
    Mutation$EditDestroyMarker instance,
    TRes Function(Mutation$EditDestroyMarker) then,
  ) = _CopyWithImpl$Mutation$EditDestroyMarker;

  factory CopyWith$Mutation$EditDestroyMarker.stub(TRes res) =
      _CopyWithStubImpl$Mutation$EditDestroyMarker;

  TRes call({bool? sceneMarkerDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$EditDestroyMarker<TRes>
    implements CopyWith$Mutation$EditDestroyMarker<TRes> {
  _CopyWithImpl$Mutation$EditDestroyMarker(this._instance, this._then);

  final Mutation$EditDestroyMarker _instance;

  final TRes Function(Mutation$EditDestroyMarker) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneMarkerDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$EditDestroyMarker(
      sceneMarkerDestroy:
          sceneMarkerDestroy == _undefined || sceneMarkerDestroy == null
          ? _instance.sceneMarkerDestroy
          : (sceneMarkerDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$EditDestroyMarker<TRes>
    implements CopyWith$Mutation$EditDestroyMarker<TRes> {
  _CopyWithStubImpl$Mutation$EditDestroyMarker(this._res);

  TRes _res;

  call({bool? sceneMarkerDestroy, String? $__typename}) => _res;
}

const documentNodeMutationEditDestroyMarker = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'EditDestroyMarker'),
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
            name: NameNode(value: 'sceneMarkerDestroy'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'id'),
                value: VariableNode(name: NameNode(value: 'id')),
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
Mutation$EditDestroyMarker _parserFn$Mutation$EditDestroyMarker(
  Map<String, dynamic> data,
) => Mutation$EditDestroyMarker.fromJson(data);
typedef OnMutationCompleted$Mutation$EditDestroyMarker =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$EditDestroyMarker?);

class Options$Mutation$EditDestroyMarker
    extends graphql.MutationOptions<Mutation$EditDestroyMarker> {
  Options$Mutation$EditDestroyMarker({
    String? operationName,
    required Variables$Mutation$EditDestroyMarker variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyMarker? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyMarker? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyMarker>? update,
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
                     : _parserFn$Mutation$EditDestroyMarker(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyMarker,
         parserFn: _parserFn$Mutation$EditDestroyMarker,
       );

  final OnMutationCompleted$Mutation$EditDestroyMarker? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$EditDestroyMarker
    extends graphql.WatchQueryOptions<Mutation$EditDestroyMarker> {
  WatchOptions$Mutation$EditDestroyMarker({
    String? operationName,
    required Variables$Mutation$EditDestroyMarker variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyMarker? typedOptimisticResult,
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
         document: documentNodeMutationEditDestroyMarker,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$EditDestroyMarker,
       );
}

extension ClientExtension$Mutation$EditDestroyMarker on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$EditDestroyMarker>>
  mutate$EditDestroyMarker(Options$Mutation$EditDestroyMarker options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$EditDestroyMarker>
  watchMutation$EditDestroyMarker(
    WatchOptions$Mutation$EditDestroyMarker options,
  ) => this.watchMutation(options);
}

class Mutation$EditDestroyMarker$HookResult {
  Mutation$EditDestroyMarker$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$EditDestroyMarker runMutation;

  final graphql.QueryResult<Mutation$EditDestroyMarker> result;
}

Mutation$EditDestroyMarker$HookResult useMutation$EditDestroyMarker([
  WidgetOptions$Mutation$EditDestroyMarker? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$EditDestroyMarker(),
  );
  return Mutation$EditDestroyMarker$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$EditDestroyMarker>
useWatchMutation$EditDestroyMarker(
  WatchOptions$Mutation$EditDestroyMarker options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$EditDestroyMarker
    extends graphql.MutationOptions<Mutation$EditDestroyMarker> {
  WidgetOptions$Mutation$EditDestroyMarker({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$EditDestroyMarker? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$EditDestroyMarker? onCompleted,
    graphql.OnMutationUpdate<Mutation$EditDestroyMarker>? update,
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
                     : _parserFn$Mutation$EditDestroyMarker(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationEditDestroyMarker,
         parserFn: _parserFn$Mutation$EditDestroyMarker,
       );

  final OnMutationCompleted$Mutation$EditDestroyMarker? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$EditDestroyMarker =
    graphql.MultiSourceResult<Mutation$EditDestroyMarker> Function(
      Variables$Mutation$EditDestroyMarker, {
      Object? optimisticResult,
      Mutation$EditDestroyMarker? typedOptimisticResult,
    });
typedef Builder$Mutation$EditDestroyMarker = widgets.Widget Function(
  RunMutation$Mutation$EditDestroyMarker,
  graphql.QueryResult<Mutation$EditDestroyMarker>?,
);

class Mutation$EditDestroyMarker$Widget
    extends graphql_flutter.Mutation<Mutation$EditDestroyMarker> {
  Mutation$EditDestroyMarker$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$EditDestroyMarker? options,
    required Builder$Mutation$EditDestroyMarker builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$EditDestroyMarker(),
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
