import '../../schema/types/filters.graphql.dart';
import 'common.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$SceneCard {
  Fragment$SceneCard({
    required this.id,
    this.title,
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
    required this.paths,
    required this.files,
    this.studio,
    required this.performers,
    required this.tags,
    required this.scene_markers,
    required this.galleries,
    required this.groups,
    this.$__typename = 'Scene',
  });

  factory Fragment$SceneCard.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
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
    final l$paths = json['paths'];
    final l$files = json['files'];
    final l$studio = json['studio'];
    final l$performers = json['performers'];
    final l$tags = json['tags'];
    final l$scene_markers = json['scene_markers'];
    final l$galleries = json['galleries'];
    final l$groups = json['groups'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneCard(
      id: (l$id as String),
      title: (l$title as String?),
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
      paths: Fragment$SceneCard$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      files: (l$files as List<dynamic>)
          .map(
            (e) =>
                Fragment$SceneCard$files.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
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
            (e) =>
                Fragment$SceneCard$tags.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      scene_markers: (l$scene_markers as List<dynamic>)
          .map(
            (e) => Fragment$SceneCard$scene_markers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Fragment$SceneCard$galleries.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      groups: (l$groups as List<dynamic>)
          .map(
            (e) =>
                Fragment$SceneCard$groups.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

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

  final Fragment$SceneCard$paths paths;

  final List<Fragment$SceneCard$files> files;

  final Fragment$StudioRef? studio;

  final List<Fragment$PerformerRef> performers;

  final List<Fragment$SceneCard$tags> tags;

  final List<Fragment$SceneCard$scene_markers> scene_markers;

  final List<Fragment$SceneCard$galleries> galleries;

  final List<Fragment$SceneCard$groups> groups;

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
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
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
    final l$paths = paths;
    final l$files = files;
    final l$studio = studio;
    final l$performers = performers;
    final l$tags = tags;
    final l$scene_markers = scene_markers;
    final l$galleries = galleries;
    final l$groups = groups;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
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
      l$paths,
      Object.hashAll(l$files.map((v) => v)),
      l$studio,
      Object.hashAll(l$performers.map((v) => v)),
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$scene_markers.map((v) => v)),
      Object.hashAll(l$galleries.map((v) => v)),
      Object.hashAll(l$groups.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneCard || runtimeType != other.runtimeType) {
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
    final l$paths = paths;
    final lOther$paths = other.paths;
    if (l$paths != lOther$paths) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$SceneCard on Fragment$SceneCard {
  CopyWith$Fragment$SceneCard<Fragment$SceneCard> get copyWith =>
      CopyWith$Fragment$SceneCard(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneCard<TRes> {
  factory CopyWith$Fragment$SceneCard(
    Fragment$SceneCard instance,
    TRes Function(Fragment$SceneCard) then,
  ) = _CopyWithImpl$Fragment$SceneCard;

  factory CopyWith$Fragment$SceneCard.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneCard;

  TRes call({
    String? id,
    String? title,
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
    Fragment$SceneCard$paths? paths,
    List<Fragment$SceneCard$files>? files,
    Fragment$StudioRef? studio,
    List<Fragment$PerformerRef>? performers,
    List<Fragment$SceneCard$tags>? tags,
    List<Fragment$SceneCard$scene_markers>? scene_markers,
    List<Fragment$SceneCard$galleries>? galleries,
    List<Fragment$SceneCard$groups>? groups,
    String? $__typename,
  });
  CopyWith$Fragment$SceneCard$paths<TRes> get paths;
  TRes files(
    Iterable<Fragment$SceneCard$files> Function(
      Iterable<CopyWith$Fragment$SceneCard$files<Fragment$SceneCard$files>>,
    )
    _fn,
  );
  CopyWith$Fragment$StudioRef<TRes> get studio;
  TRes performers(
    Iterable<Fragment$PerformerRef> Function(
      Iterable<CopyWith$Fragment$PerformerRef<Fragment$PerformerRef>>,
    )
    _fn,
  );
  TRes tags(
    Iterable<Fragment$SceneCard$tags> Function(
      Iterable<CopyWith$Fragment$SceneCard$tags<Fragment$SceneCard$tags>>,
    )
    _fn,
  );
  TRes scene_markers(
    Iterable<Fragment$SceneCard$scene_markers> Function(
      Iterable<
        CopyWith$Fragment$SceneCard$scene_markers<
          Fragment$SceneCard$scene_markers
        >
      >,
    )
    _fn,
  );
  TRes galleries(
    Iterable<Fragment$SceneCard$galleries> Function(
      Iterable<
        CopyWith$Fragment$SceneCard$galleries<Fragment$SceneCard$galleries>
      >,
    )
    _fn,
  );
  TRes groups(
    Iterable<Fragment$SceneCard$groups> Function(
      Iterable<CopyWith$Fragment$SceneCard$groups<Fragment$SceneCard$groups>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$SceneCard<TRes>
    implements CopyWith$Fragment$SceneCard<TRes> {
  _CopyWithImpl$Fragment$SceneCard(this._instance, this._then);

  final Fragment$SceneCard _instance;

  final TRes Function(Fragment$SceneCard) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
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
    Object? paths = _undefined,
    Object? files = _undefined,
    Object? studio = _undefined,
    Object? performers = _undefined,
    Object? tags = _undefined,
    Object? scene_markers = _undefined,
    Object? galleries = _undefined,
    Object? groups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneCard(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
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
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$SceneCard$paths),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$SceneCard$files>),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$StudioRef?),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers as List<Fragment$PerformerRef>),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$SceneCard$tags>),
      scene_markers: scene_markers == _undefined || scene_markers == null
          ? _instance.scene_markers
          : (scene_markers as List<Fragment$SceneCard$scene_markers>),
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Fragment$SceneCard$galleries>),
      groups: groups == _undefined || groups == null
          ? _instance.groups
          : (groups as List<Fragment$SceneCard$groups>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SceneCard$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$SceneCard$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  TRes files(
    Iterable<Fragment$SceneCard$files> Function(
      Iterable<CopyWith$Fragment$SceneCard$files<Fragment$SceneCard$files>>,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$SceneCard$files(e, (i) => i),
      ),
    ).toList(),
  );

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
    Iterable<Fragment$SceneCard$tags> Function(
      Iterable<CopyWith$Fragment$SceneCard$tags<Fragment$SceneCard$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map((e) => CopyWith$Fragment$SceneCard$tags(e, (i) => i)),
    ).toList(),
  );

  TRes scene_markers(
    Iterable<Fragment$SceneCard$scene_markers> Function(
      Iterable<
        CopyWith$Fragment$SceneCard$scene_markers<
          Fragment$SceneCard$scene_markers
        >
      >,
    )
    _fn,
  ) => call(
    scene_markers: _fn(
      _instance.scene_markers.map(
        (e) => CopyWith$Fragment$SceneCard$scene_markers(e, (i) => i),
      ),
    ).toList(),
  );

  TRes galleries(
    Iterable<Fragment$SceneCard$galleries> Function(
      Iterable<
        CopyWith$Fragment$SceneCard$galleries<Fragment$SceneCard$galleries>
      >,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) => CopyWith$Fragment$SceneCard$galleries(e, (i) => i),
      ),
    ).toList(),
  );

  TRes groups(
    Iterable<Fragment$SceneCard$groups> Function(
      Iterable<CopyWith$Fragment$SceneCard$groups<Fragment$SceneCard$groups>>,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map(
        (e) => CopyWith$Fragment$SceneCard$groups(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$SceneCard<TRes>
    implements CopyWith$Fragment$SceneCard<TRes> {
  _CopyWithStubImpl$Fragment$SceneCard(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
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
    Fragment$SceneCard$paths? paths,
    List<Fragment$SceneCard$files>? files,
    Fragment$StudioRef? studio,
    List<Fragment$PerformerRef>? performers,
    List<Fragment$SceneCard$tags>? tags,
    List<Fragment$SceneCard$scene_markers>? scene_markers,
    List<Fragment$SceneCard$galleries>? galleries,
    List<Fragment$SceneCard$groups>? groups,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$SceneCard$paths<TRes> get paths =>
      CopyWith$Fragment$SceneCard$paths.stub(_res);

  files(_fn) => _res;

  CopyWith$Fragment$StudioRef<TRes> get studio =>
      CopyWith$Fragment$StudioRef.stub(_res);

  performers(_fn) => _res;

  tags(_fn) => _res;

  scene_markers(_fn) => _res;

  galleries(_fn) => _res;

  groups(_fn) => _res;
}

const fragmentDefinitionSceneCard = FragmentDefinitionNode(
  name: NameNode(value: 'SceneCard'),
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
        name: NameNode(value: 'interactive'),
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
        name: NameNode(value: 'play_duration'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'play_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'last_played_at'),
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
              name: NameNode(value: 'preview'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'webp'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'vtt'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'sprite'),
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
        name: NameNode(value: 'files'),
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
              name: NameNode(value: 'width'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'height'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'size'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'video_codec'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'frame_rate'),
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
        name: NameNode(value: 'performers'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'PerformerRef'),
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
        name: NameNode(value: 'scene_markers'),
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
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentSceneCard = DocumentNode(
  definitions: [
    fragmentDefinitionSceneCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionPerformerRef,
  ],
);

extension ClientExtension$Fragment$SceneCard on graphql.GraphQLClient {
  void writeFragment$SceneCard({
    required Fragment$SceneCard data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'SceneCard',
        document: documentNodeFragmentSceneCard,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$SceneCard? readFragment$SceneCard({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'SceneCard',
          document: documentNodeFragmentSceneCard,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$SceneCard.fromJson(result);
  }
}

class Fragment$SceneCard$paths {
  Fragment$SceneCard$paths({
    this.screenshot,
    this.preview,
    this.webp,
    this.vtt,
    this.sprite,
    this.$__typename = 'ScenePathsType',
  });

  factory Fragment$SceneCard$paths.fromJson(Map<String, dynamic> json) {
    final l$screenshot = json['screenshot'];
    final l$preview = json['preview'];
    final l$webp = json['webp'];
    final l$vtt = json['vtt'];
    final l$sprite = json['sprite'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneCard$paths(
      screenshot: (l$screenshot as String?),
      preview: (l$preview as String?),
      webp: (l$webp as String?),
      vtt: (l$vtt as String?),
      sprite: (l$sprite as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String? screenshot;

  final String? preview;

  final String? webp;

  final String? vtt;

  final String? sprite;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$screenshot = screenshot;
    _resultData['screenshot'] = l$screenshot;
    final l$preview = preview;
    _resultData['preview'] = l$preview;
    final l$webp = webp;
    _resultData['webp'] = l$webp;
    final l$vtt = vtt;
    _resultData['vtt'] = l$vtt;
    final l$sprite = sprite;
    _resultData['sprite'] = l$sprite;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$screenshot = screenshot;
    final l$preview = preview;
    final l$webp = webp;
    final l$vtt = vtt;
    final l$sprite = sprite;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$screenshot,
      l$preview,
      l$webp,
      l$vtt,
      l$sprite,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneCard$paths ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$screenshot = screenshot;
    final lOther$screenshot = other.screenshot;
    if (l$screenshot != lOther$screenshot) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$SceneCard$paths
    on Fragment$SceneCard$paths {
  CopyWith$Fragment$SceneCard$paths<Fragment$SceneCard$paths> get copyWith =>
      CopyWith$Fragment$SceneCard$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneCard$paths<TRes> {
  factory CopyWith$Fragment$SceneCard$paths(
    Fragment$SceneCard$paths instance,
    TRes Function(Fragment$SceneCard$paths) then,
  ) = _CopyWithImpl$Fragment$SceneCard$paths;

  factory CopyWith$Fragment$SceneCard$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneCard$paths;

  TRes call({
    String? screenshot,
    String? preview,
    String? webp,
    String? vtt,
    String? sprite,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$SceneCard$paths<TRes>
    implements CopyWith$Fragment$SceneCard$paths<TRes> {
  _CopyWithImpl$Fragment$SceneCard$paths(this._instance, this._then);

  final Fragment$SceneCard$paths _instance;

  final TRes Function(Fragment$SceneCard$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? screenshot = _undefined,
    Object? preview = _undefined,
    Object? webp = _undefined,
    Object? vtt = _undefined,
    Object? sprite = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneCard$paths(
      screenshot: screenshot == _undefined
          ? _instance.screenshot
          : (screenshot as String?),
      preview: preview == _undefined ? _instance.preview : (preview as String?),
      webp: webp == _undefined ? _instance.webp : (webp as String?),
      vtt: vtt == _undefined ? _instance.vtt : (vtt as String?),
      sprite: sprite == _undefined ? _instance.sprite : (sprite as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SceneCard$paths<TRes>
    implements CopyWith$Fragment$SceneCard$paths<TRes> {
  _CopyWithStubImpl$Fragment$SceneCard$paths(this._res);

  TRes _res;

  call({
    String? screenshot,
    String? preview,
    String? webp,
    String? vtt,
    String? sprite,
    String? $__typename,
  }) => _res;
}

class Fragment$SceneCard$files {
  Fragment$SceneCard$files({
    required this.id,
    required this.basename,
    required this.duration,
    required this.width,
    required this.height,
    required this.size,
    required this.video_codec,
    required this.frame_rate,
    this.$__typename = 'VideoFile',
  });

  factory Fragment$SceneCard$files.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$basename = json['basename'];
    final l$duration = json['duration'];
    final l$width = json['width'];
    final l$height = json['height'];
    final l$size = json['size'];
    final l$video_codec = json['video_codec'];
    final l$frame_rate = json['frame_rate'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneCard$files(
      id: (l$id as String),
      basename: (l$basename as String),
      duration: (l$duration as num).toDouble(),
      width: (l$width as int),
      height: (l$height as int),
      size: int64FromJson(l$size),
      video_codec: (l$video_codec as String),
      frame_rate: (l$frame_rate as num).toDouble(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String basename;

  final double duration;

  final int width;

  final int height;

  final int size;

  final String video_codec;

  final double frame_rate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$duration = duration;
    _resultData['duration'] = l$duration;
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
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$basename = basename;
    final l$duration = duration;
    final l$width = width;
    final l$height = height;
    final l$size = size;
    final l$video_codec = video_codec;
    final l$frame_rate = frame_rate;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$basename,
      l$duration,
      l$width,
      l$height,
      l$size,
      l$video_codec,
      l$frame_rate,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneCard$files ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$SceneCard$files
    on Fragment$SceneCard$files {
  CopyWith$Fragment$SceneCard$files<Fragment$SceneCard$files> get copyWith =>
      CopyWith$Fragment$SceneCard$files(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneCard$files<TRes> {
  factory CopyWith$Fragment$SceneCard$files(
    Fragment$SceneCard$files instance,
    TRes Function(Fragment$SceneCard$files) then,
  ) = _CopyWithImpl$Fragment$SceneCard$files;

  factory CopyWith$Fragment$SceneCard$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneCard$files;

  TRes call({
    String? id,
    String? basename,
    double? duration,
    int? width,
    int? height,
    int? size,
    String? video_codec,
    double? frame_rate,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$SceneCard$files<TRes>
    implements CopyWith$Fragment$SceneCard$files<TRes> {
  _CopyWithImpl$Fragment$SceneCard$files(this._instance, this._then);

  final Fragment$SceneCard$files _instance;

  final TRes Function(Fragment$SceneCard$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? basename = _undefined,
    Object? duration = _undefined,
    Object? width = _undefined,
    Object? height = _undefined,
    Object? size = _undefined,
    Object? video_codec = _undefined,
    Object? frame_rate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneCard$files(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      duration: duration == _undefined || duration == null
          ? _instance.duration
          : (duration as double),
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
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SceneCard$files<TRes>
    implements CopyWith$Fragment$SceneCard$files<TRes> {
  _CopyWithStubImpl$Fragment$SceneCard$files(this._res);

  TRes _res;

  call({
    String? id,
    String? basename,
    double? duration,
    int? width,
    int? height,
    int? size,
    String? video_codec,
    double? frame_rate,
    String? $__typename,
  }) => _res;
}

class Fragment$SceneCard$tags {
  Fragment$SceneCard$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$SceneCard$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneCard$tags(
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
    if (other is! Fragment$SceneCard$tags || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$SceneCard$tags on Fragment$SceneCard$tags {
  CopyWith$Fragment$SceneCard$tags<Fragment$SceneCard$tags> get copyWith =>
      CopyWith$Fragment$SceneCard$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneCard$tags<TRes> {
  factory CopyWith$Fragment$SceneCard$tags(
    Fragment$SceneCard$tags instance,
    TRes Function(Fragment$SceneCard$tags) then,
  ) = _CopyWithImpl$Fragment$SceneCard$tags;

  factory CopyWith$Fragment$SceneCard$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneCard$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneCard$tags<TRes>
    implements CopyWith$Fragment$SceneCard$tags<TRes> {
  _CopyWithImpl$Fragment$SceneCard$tags(this._instance, this._then);

  final Fragment$SceneCard$tags _instance;

  final TRes Function(Fragment$SceneCard$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneCard$tags(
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

class _CopyWithStubImpl$Fragment$SceneCard$tags<TRes>
    implements CopyWith$Fragment$SceneCard$tags<TRes> {
  _CopyWithStubImpl$Fragment$SceneCard$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$SceneCard$scene_markers {
  Fragment$SceneCard$scene_markers({
    required this.id,
    this.$__typename = 'SceneMarker',
  });

  factory Fragment$SceneCard$scene_markers.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneCard$scene_markers(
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
    if (other is! Fragment$SceneCard$scene_markers ||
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

extension UtilityExtension$Fragment$SceneCard$scene_markers
    on Fragment$SceneCard$scene_markers {
  CopyWith$Fragment$SceneCard$scene_markers<Fragment$SceneCard$scene_markers>
  get copyWith => CopyWith$Fragment$SceneCard$scene_markers(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneCard$scene_markers<TRes> {
  factory CopyWith$Fragment$SceneCard$scene_markers(
    Fragment$SceneCard$scene_markers instance,
    TRes Function(Fragment$SceneCard$scene_markers) then,
  ) = _CopyWithImpl$Fragment$SceneCard$scene_markers;

  factory CopyWith$Fragment$SceneCard$scene_markers.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneCard$scene_markers;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneCard$scene_markers<TRes>
    implements CopyWith$Fragment$SceneCard$scene_markers<TRes> {
  _CopyWithImpl$Fragment$SceneCard$scene_markers(this._instance, this._then);

  final Fragment$SceneCard$scene_markers _instance;

  final TRes Function(Fragment$SceneCard$scene_markers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$SceneCard$scene_markers(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$SceneCard$scene_markers<TRes>
    implements CopyWith$Fragment$SceneCard$scene_markers<TRes> {
  _CopyWithStubImpl$Fragment$SceneCard$scene_markers(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Fragment$SceneCard$galleries {
  Fragment$SceneCard$galleries({
    required this.id,
    this.$__typename = 'Gallery',
  });

  factory Fragment$SceneCard$galleries.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneCard$galleries(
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
    if (other is! Fragment$SceneCard$galleries ||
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

extension UtilityExtension$Fragment$SceneCard$galleries
    on Fragment$SceneCard$galleries {
  CopyWith$Fragment$SceneCard$galleries<Fragment$SceneCard$galleries>
  get copyWith => CopyWith$Fragment$SceneCard$galleries(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneCard$galleries<TRes> {
  factory CopyWith$Fragment$SceneCard$galleries(
    Fragment$SceneCard$galleries instance,
    TRes Function(Fragment$SceneCard$galleries) then,
  ) = _CopyWithImpl$Fragment$SceneCard$galleries;

  factory CopyWith$Fragment$SceneCard$galleries.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneCard$galleries;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneCard$galleries<TRes>
    implements CopyWith$Fragment$SceneCard$galleries<TRes> {
  _CopyWithImpl$Fragment$SceneCard$galleries(this._instance, this._then);

  final Fragment$SceneCard$galleries _instance;

  final TRes Function(Fragment$SceneCard$galleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$SceneCard$galleries(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$SceneCard$galleries<TRes>
    implements CopyWith$Fragment$SceneCard$galleries<TRes> {
  _CopyWithStubImpl$Fragment$SceneCard$galleries(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Fragment$SceneCard$groups {
  Fragment$SceneCard$groups({
    this.scene_index,
    required this.group,
    this.$__typename = 'SceneGroup',
  });

  factory Fragment$SceneCard$groups.fromJson(Map<String, dynamic> json) {
    final l$scene_index = json['scene_index'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneCard$groups(
      scene_index: (l$scene_index as int?),
      group: Fragment$SceneCard$groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final int? scene_index;

  final Fragment$SceneCard$groups$group group;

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
    if (other is! Fragment$SceneCard$groups ||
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

extension UtilityExtension$Fragment$SceneCard$groups
    on Fragment$SceneCard$groups {
  CopyWith$Fragment$SceneCard$groups<Fragment$SceneCard$groups> get copyWith =>
      CopyWith$Fragment$SceneCard$groups(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneCard$groups<TRes> {
  factory CopyWith$Fragment$SceneCard$groups(
    Fragment$SceneCard$groups instance,
    TRes Function(Fragment$SceneCard$groups) then,
  ) = _CopyWithImpl$Fragment$SceneCard$groups;

  factory CopyWith$Fragment$SceneCard$groups.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneCard$groups;

  TRes call({
    int? scene_index,
    Fragment$SceneCard$groups$group? group,
    String? $__typename,
  });
  CopyWith$Fragment$SceneCard$groups$group<TRes> get group;
}

class _CopyWithImpl$Fragment$SceneCard$groups<TRes>
    implements CopyWith$Fragment$SceneCard$groups<TRes> {
  _CopyWithImpl$Fragment$SceneCard$groups(this._instance, this._then);

  final Fragment$SceneCard$groups _instance;

  final TRes Function(Fragment$SceneCard$groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scene_index = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneCard$groups(
      scene_index: scene_index == _undefined
          ? _instance.scene_index
          : (scene_index as int?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Fragment$SceneCard$groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SceneCard$groups$group<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Fragment$SceneCard$groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$SceneCard$groups<TRes>
    implements CopyWith$Fragment$SceneCard$groups<TRes> {
  _CopyWithStubImpl$Fragment$SceneCard$groups(this._res);

  TRes _res;

  call({
    int? scene_index,
    Fragment$SceneCard$groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$SceneCard$groups$group<TRes> get group =>
      CopyWith$Fragment$SceneCard$groups$group.stub(_res);
}

class Fragment$SceneCard$groups$group {
  Fragment$SceneCard$groups$group({
    required this.id,
    required this.name,
    this.$__typename = 'Group',
  });

  factory Fragment$SceneCard$groups$group.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneCard$groups$group(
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
    if (other is! Fragment$SceneCard$groups$group ||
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

extension UtilityExtension$Fragment$SceneCard$groups$group
    on Fragment$SceneCard$groups$group {
  CopyWith$Fragment$SceneCard$groups$group<Fragment$SceneCard$groups$group>
  get copyWith => CopyWith$Fragment$SceneCard$groups$group(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneCard$groups$group<TRes> {
  factory CopyWith$Fragment$SceneCard$groups$group(
    Fragment$SceneCard$groups$group instance,
    TRes Function(Fragment$SceneCard$groups$group) then,
  ) = _CopyWithImpl$Fragment$SceneCard$groups$group;

  factory CopyWith$Fragment$SceneCard$groups$group.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneCard$groups$group;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneCard$groups$group<TRes>
    implements CopyWith$Fragment$SceneCard$groups$group<TRes> {
  _CopyWithImpl$Fragment$SceneCard$groups$group(this._instance, this._then);

  final Fragment$SceneCard$groups$group _instance;

  final TRes Function(Fragment$SceneCard$groups$group) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneCard$groups$group(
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

class _CopyWithStubImpl$Fragment$SceneCard$groups$group<TRes>
    implements CopyWith$Fragment$SceneCard$groups$group<TRes> {
  _CopyWithStubImpl$Fragment$SceneCard$groups$group(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$SceneMarkerFields {
  Fragment$SceneMarkerFields({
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
    this.$__typename = 'SceneMarker',
  });

  factory Fragment$SceneMarkerFields.fromJson(Map<String, dynamic> json) {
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
    final l$$__typename = json['__typename'];
    return Fragment$SceneMarkerFields(
      id: (l$id as String),
      title: (l$title as String),
      seconds: (l$seconds as num).toDouble(),
      end_seconds: (l$end_seconds as num?)?.toDouble(),
      stream: (l$stream as String),
      preview: (l$preview as String),
      screenshot: (l$screenshot as String),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      primary_tag: Fragment$TagRef.fromJson(
        (l$primary_tag as Map<String, dynamic>),
      ),
      tags: (l$tags as List<dynamic>)
          .map((e) => Fragment$TagRef.fromJson((e as Map<String, dynamic>)))
          .toList(),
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

  final Fragment$TagRef primary_tag;

  final List<Fragment$TagRef> tags;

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
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneMarkerFields ||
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$SceneMarkerFields
    on Fragment$SceneMarkerFields {
  CopyWith$Fragment$SceneMarkerFields<Fragment$SceneMarkerFields>
  get copyWith => CopyWith$Fragment$SceneMarkerFields(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneMarkerFields<TRes> {
  factory CopyWith$Fragment$SceneMarkerFields(
    Fragment$SceneMarkerFields instance,
    TRes Function(Fragment$SceneMarkerFields) then,
  ) = _CopyWithImpl$Fragment$SceneMarkerFields;

  factory CopyWith$Fragment$SceneMarkerFields.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneMarkerFields;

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
    Fragment$TagRef? primary_tag,
    List<Fragment$TagRef>? tags,
    String? $__typename,
  });
  CopyWith$Fragment$TagRef<TRes> get primary_tag;
  TRes tags(
    Iterable<Fragment$TagRef> Function(
      Iterable<CopyWith$Fragment$TagRef<Fragment$TagRef>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$SceneMarkerFields<TRes>
    implements CopyWith$Fragment$SceneMarkerFields<TRes> {
  _CopyWithImpl$Fragment$SceneMarkerFields(this._instance, this._then);

  final Fragment$SceneMarkerFields _instance;

  final TRes Function(Fragment$SceneMarkerFields) _then;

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
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneMarkerFields(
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
          : (primary_tag as Fragment$TagRef),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$TagRef>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$TagRef<TRes> get primary_tag {
    final local$primary_tag = _instance.primary_tag;
    return CopyWith$Fragment$TagRef(
      local$primary_tag,
      (e) => call(primary_tag: e),
    );
  }

  TRes tags(
    Iterable<Fragment$TagRef> Function(
      Iterable<CopyWith$Fragment$TagRef<Fragment$TagRef>>,
    )
    _fn,
  ) => call(
    tags: _fn(_instance.tags.map((e) => CopyWith$Fragment$TagRef(e, (i) => i)))
        .toList(),
  );
}

class _CopyWithStubImpl$Fragment$SceneMarkerFields<TRes>
    implements CopyWith$Fragment$SceneMarkerFields<TRes> {
  _CopyWithStubImpl$Fragment$SceneMarkerFields(this._res);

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
    Fragment$TagRef? primary_tag,
    List<Fragment$TagRef>? tags,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$TagRef<TRes> get primary_tag =>
      CopyWith$Fragment$TagRef.stub(_res);

  tags(_fn) => _res;
}

const fragmentDefinitionSceneMarkerFields = FragmentDefinitionNode(
  name: NameNode(value: 'SceneMarkerFields'),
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
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentSceneMarkerFields = DocumentNode(
  definitions: [fragmentDefinitionSceneMarkerFields, fragmentDefinitionTagRef],
);

extension ClientExtension$Fragment$SceneMarkerFields on graphql.GraphQLClient {
  void writeFragment$SceneMarkerFields({
    required Fragment$SceneMarkerFields data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'SceneMarkerFields',
        document: documentNodeFragmentSceneMarkerFields,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$SceneMarkerFields? readFragment$SceneMarkerFields({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'SceneMarkerFields',
          document: documentNodeFragmentSceneMarkerFields,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$SceneMarkerFields.fromJson(result);
  }
}

class Fragment$SceneDetail implements Fragment$SceneCard {
  Fragment$SceneDetail({
    required this.id,
    this.title,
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
    required this.paths,
    required this.files,
    this.studio,
    required this.performers,
    required this.tags,
    required this.scene_markers,
    required this.galleries,
    required this.groups,
    this.$__typename = 'Scene',
    this.details,
    this.director,
    required this.urls,
    this.interactive_speed,
    required this.play_history,
    required this.o_history,
    this.captions,
    required this.sceneStreams,
    required this.stash_ids,
    required this.custom_fields,
  });

  factory Fragment$SceneDetail.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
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
    final l$paths = json['paths'];
    final l$files = json['files'];
    final l$studio = json['studio'];
    final l$performers = json['performers'];
    final l$tags = json['tags'];
    final l$scene_markers = json['scene_markers'];
    final l$galleries = json['galleries'];
    final l$groups = json['groups'];
    final l$$__typename = json['__typename'];
    final l$details = json['details'];
    final l$director = json['director'];
    final l$urls = json['urls'];
    final l$interactive_speed = json['interactive_speed'];
    final l$play_history = json['play_history'];
    final l$o_history = json['o_history'];
    final l$captions = json['captions'];
    final l$sceneStreams = json['sceneStreams'];
    final l$stash_ids = json['stash_ids'];
    final l$custom_fields = json['custom_fields'];
    return Fragment$SceneDetail(
      id: (l$id as String),
      title: (l$title as String?),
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
      paths: Fragment$SceneDetail$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$SceneDetail$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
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
            (e) =>
                Fragment$SceneDetail$tags.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      scene_markers: (l$scene_markers as List<dynamic>)
          .map(
            (e) => Fragment$SceneDetail$scene_markers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Fragment$SceneDetail$galleries.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      groups: (l$groups as List<dynamic>)
          .map(
            (e) => Fragment$SceneDetail$groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
      details: (l$details as String?),
      director: (l$director as String?),
      urls: (l$urls as List<dynamic>).map((e) => (e as String)).toList(),
      interactive_speed: (l$interactive_speed as int?),
      play_history: (l$play_history as List<dynamic>)
          .map((e) => timeFromJson(e))
          .toList(),
      o_history: (l$o_history as List<dynamic>)
          .map((e) => timeFromJson(e))
          .toList(),
      captions: (l$captions as List<dynamic>?)
          ?.map(
            (e) => Fragment$SceneDetail$captions.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      sceneStreams: (l$sceneStreams as List<dynamic>)
          .map(
            (e) => Fragment$SceneDetail$sceneStreams.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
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

  final String? title;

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

  final Fragment$SceneDetail$paths paths;

  final List<Fragment$SceneDetail$files> files;

  final Fragment$StudioRef? studio;

  final List<Fragment$PerformerRef> performers;

  final List<Fragment$SceneDetail$tags> tags;

  final List<Fragment$SceneDetail$scene_markers> scene_markers;

  final List<Fragment$SceneDetail$galleries> galleries;

  final List<Fragment$SceneDetail$groups> groups;

  final String $__typename;

  final String? details;

  final String? director;

  final List<String> urls;

  final int? interactive_speed;

  final List<DateTime> play_history;

  final List<DateTime> o_history;

  final List<Fragment$SceneDetail$captions>? captions;

  final List<Fragment$SceneDetail$sceneStreams> sceneStreams;

  final List<Fragment$StashIdFields> stash_ids;

  final Map<String, dynamic> custom_fields;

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
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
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
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$details = details;
    _resultData['details'] = l$details;
    final l$director = director;
    _resultData['director'] = l$director;
    final l$urls = urls;
    _resultData['urls'] = l$urls.map((e) => e).toList();
    final l$interactive_speed = interactive_speed;
    _resultData['interactive_speed'] = l$interactive_speed;
    final l$play_history = play_history;
    _resultData['play_history'] = l$play_history
        .map((e) => timeToJson(e))
        .toList();
    final l$o_history = o_history;
    _resultData['o_history'] = l$o_history.map((e) => timeToJson(e)).toList();
    final l$captions = captions;
    _resultData['captions'] = l$captions?.map((e) => e.toJson()).toList();
    final l$sceneStreams = sceneStreams;
    _resultData['sceneStreams'] = l$sceneStreams
        .map((e) => e.toJson())
        .toList();
    final l$stash_ids = stash_ids;
    _resultData['stash_ids'] = l$stash_ids.map((e) => e.toJson()).toList();
    final l$custom_fields = custom_fields;
    _resultData['custom_fields'] = mapToJson(l$custom_fields);
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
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
    final l$paths = paths;
    final l$files = files;
    final l$studio = studio;
    final l$performers = performers;
    final l$tags = tags;
    final l$scene_markers = scene_markers;
    final l$galleries = galleries;
    final l$groups = groups;
    final l$$__typename = $__typename;
    final l$details = details;
    final l$director = director;
    final l$urls = urls;
    final l$interactive_speed = interactive_speed;
    final l$play_history = play_history;
    final l$o_history = o_history;
    final l$captions = captions;
    final l$sceneStreams = sceneStreams;
    final l$stash_ids = stash_ids;
    final l$custom_fields = custom_fields;
    return Object.hashAll([
      l$id,
      l$title,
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
      l$paths,
      Object.hashAll(l$files.map((v) => v)),
      l$studio,
      Object.hashAll(l$performers.map((v) => v)),
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$scene_markers.map((v) => v)),
      Object.hashAll(l$galleries.map((v) => v)),
      Object.hashAll(l$groups.map((v) => v)),
      l$$__typename,
      l$details,
      l$director,
      Object.hashAll(l$urls.map((v) => v)),
      l$interactive_speed,
      Object.hashAll(l$play_history.map((v) => v)),
      Object.hashAll(l$o_history.map((v) => v)),
      l$captions == null ? null : Object.hashAll(l$captions.map((v) => v)),
      Object.hashAll(l$sceneStreams.map((v) => v)),
      Object.hashAll(l$stash_ids.map((v) => v)),
      l$custom_fields,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneDetail || runtimeType != other.runtimeType) {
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
    final l$paths = paths;
    final lOther$paths = other.paths;
    if (l$paths != lOther$paths) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$details = details;
    final lOther$details = other.details;
    if (l$details != lOther$details) {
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
    final l$interactive_speed = interactive_speed;
    final lOther$interactive_speed = other.interactive_speed;
    if (l$interactive_speed != lOther$interactive_speed) {
      return false;
    }
    final l$play_history = play_history;
    final lOther$play_history = other.play_history;
    if (l$play_history.length != lOther$play_history.length) {
      return false;
    }
    for (int i = 0; i < l$play_history.length; i++) {
      final l$play_history$entry = l$play_history[i];
      final lOther$play_history$entry = lOther$play_history[i];
      if (l$play_history$entry != lOther$play_history$entry) {
        return false;
      }
    }
    final l$o_history = o_history;
    final lOther$o_history = other.o_history;
    if (l$o_history.length != lOther$o_history.length) {
      return false;
    }
    for (int i = 0; i < l$o_history.length; i++) {
      final l$o_history$entry = l$o_history[i];
      final lOther$o_history$entry = lOther$o_history[i];
      if (l$o_history$entry != lOther$o_history$entry) {
        return false;
      }
    }
    final l$captions = captions;
    final lOther$captions = other.captions;
    if (l$captions != null && lOther$captions != null) {
      if (l$captions.length != lOther$captions.length) {
        return false;
      }
      for (int i = 0; i < l$captions.length; i++) {
        final l$captions$entry = l$captions[i];
        final lOther$captions$entry = lOther$captions[i];
        if (l$captions$entry != lOther$captions$entry) {
          return false;
        }
      }
    } else if (l$captions != lOther$captions) {
      return false;
    }
    final l$sceneStreams = sceneStreams;
    final lOther$sceneStreams = other.sceneStreams;
    if (l$sceneStreams.length != lOther$sceneStreams.length) {
      return false;
    }
    for (int i = 0; i < l$sceneStreams.length; i++) {
      final l$sceneStreams$entry = l$sceneStreams[i];
      final lOther$sceneStreams$entry = lOther$sceneStreams[i];
      if (l$sceneStreams$entry != lOther$sceneStreams$entry) {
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

extension UtilityExtension$Fragment$SceneDetail on Fragment$SceneDetail {
  CopyWith$Fragment$SceneDetail<Fragment$SceneDetail> get copyWith =>
      CopyWith$Fragment$SceneDetail(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail<TRes> {
  factory CopyWith$Fragment$SceneDetail(
    Fragment$SceneDetail instance,
    TRes Function(Fragment$SceneDetail) then,
  ) = _CopyWithImpl$Fragment$SceneDetail;

  factory CopyWith$Fragment$SceneDetail.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail;

  TRes call({
    String? id,
    String? title,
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
    Fragment$SceneDetail$paths? paths,
    List<Fragment$SceneDetail$files>? files,
    Fragment$StudioRef? studio,
    List<Fragment$PerformerRef>? performers,
    List<Fragment$SceneDetail$tags>? tags,
    List<Fragment$SceneDetail$scene_markers>? scene_markers,
    List<Fragment$SceneDetail$galleries>? galleries,
    List<Fragment$SceneDetail$groups>? groups,
    String? $__typename,
    String? details,
    String? director,
    List<String>? urls,
    int? interactive_speed,
    List<DateTime>? play_history,
    List<DateTime>? o_history,
    List<Fragment$SceneDetail$captions>? captions,
    List<Fragment$SceneDetail$sceneStreams>? sceneStreams,
    List<Fragment$StashIdFields>? stash_ids,
    Map<String, dynamic>? custom_fields,
  });
  CopyWith$Fragment$SceneDetail$paths<TRes> get paths;
  TRes files(
    Iterable<Fragment$SceneDetail$files> Function(
      Iterable<CopyWith$Fragment$SceneDetail$files<Fragment$SceneDetail$files>>,
    )
    _fn,
  );
  CopyWith$Fragment$StudioRef<TRes> get studio;
  TRes performers(
    Iterable<Fragment$PerformerRef> Function(
      Iterable<CopyWith$Fragment$PerformerRef<Fragment$PerformerRef>>,
    )
    _fn,
  );
  TRes tags(
    Iterable<Fragment$SceneDetail$tags> Function(
      Iterable<CopyWith$Fragment$SceneDetail$tags<Fragment$SceneDetail$tags>>,
    )
    _fn,
  );
  TRes scene_markers(
    Iterable<Fragment$SceneDetail$scene_markers> Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$scene_markers<
          Fragment$SceneDetail$scene_markers
        >
      >,
    )
    _fn,
  );
  TRes galleries(
    Iterable<Fragment$SceneDetail$galleries> Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$galleries<Fragment$SceneDetail$galleries>
      >,
    )
    _fn,
  );
  TRes groups(
    Iterable<Fragment$SceneDetail$groups> Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$groups<Fragment$SceneDetail$groups>
      >,
    )
    _fn,
  );
  TRes captions(
    Iterable<Fragment$SceneDetail$captions>? Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$captions<Fragment$SceneDetail$captions>
      >?,
    )
    _fn,
  );
  TRes sceneStreams(
    Iterable<Fragment$SceneDetail$sceneStreams> Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$sceneStreams<
          Fragment$SceneDetail$sceneStreams
        >
      >,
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

class _CopyWithImpl$Fragment$SceneDetail<TRes>
    implements CopyWith$Fragment$SceneDetail<TRes> {
  _CopyWithImpl$Fragment$SceneDetail(this._instance, this._then);

  final Fragment$SceneDetail _instance;

  final TRes Function(Fragment$SceneDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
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
    Object? paths = _undefined,
    Object? files = _undefined,
    Object? studio = _undefined,
    Object? performers = _undefined,
    Object? tags = _undefined,
    Object? scene_markers = _undefined,
    Object? galleries = _undefined,
    Object? groups = _undefined,
    Object? $__typename = _undefined,
    Object? details = _undefined,
    Object? director = _undefined,
    Object? urls = _undefined,
    Object? interactive_speed = _undefined,
    Object? play_history = _undefined,
    Object? o_history = _undefined,
    Object? captions = _undefined,
    Object? sceneStreams = _undefined,
    Object? stash_ids = _undefined,
    Object? custom_fields = _undefined,
  }) => _then(
    Fragment$SceneDetail(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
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
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$SceneDetail$paths),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$SceneDetail$files>),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$StudioRef?),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers as List<Fragment$PerformerRef>),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$SceneDetail$tags>),
      scene_markers: scene_markers == _undefined || scene_markers == null
          ? _instance.scene_markers
          : (scene_markers as List<Fragment$SceneDetail$scene_markers>),
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Fragment$SceneDetail$galleries>),
      groups: groups == _undefined || groups == null
          ? _instance.groups
          : (groups as List<Fragment$SceneDetail$groups>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      details: details == _undefined ? _instance.details : (details as String?),
      director: director == _undefined
          ? _instance.director
          : (director as String?),
      urls: urls == _undefined || urls == null
          ? _instance.urls
          : (urls as List<String>),
      interactive_speed: interactive_speed == _undefined
          ? _instance.interactive_speed
          : (interactive_speed as int?),
      play_history: play_history == _undefined || play_history == null
          ? _instance.play_history
          : (play_history as List<DateTime>),
      o_history: o_history == _undefined || o_history == null
          ? _instance.o_history
          : (o_history as List<DateTime>),
      captions: captions == _undefined
          ? _instance.captions
          : (captions as List<Fragment$SceneDetail$captions>?),
      sceneStreams: sceneStreams == _undefined || sceneStreams == null
          ? _instance.sceneStreams
          : (sceneStreams as List<Fragment$SceneDetail$sceneStreams>),
      stash_ids: stash_ids == _undefined || stash_ids == null
          ? _instance.stash_ids
          : (stash_ids as List<Fragment$StashIdFields>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
    ),
  );

  CopyWith$Fragment$SceneDetail$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$SceneDetail$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  TRes files(
    Iterable<Fragment$SceneDetail$files> Function(
      Iterable<CopyWith$Fragment$SceneDetail$files<Fragment$SceneDetail$files>>,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$SceneDetail$files(e, (i) => i),
      ),
    ).toList(),
  );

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
    Iterable<Fragment$SceneDetail$tags> Function(
      Iterable<CopyWith$Fragment$SceneDetail$tags<Fragment$SceneDetail$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$SceneDetail$tags(e, (i) => i),
      ),
    ).toList(),
  );

  TRes scene_markers(
    Iterable<Fragment$SceneDetail$scene_markers> Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$scene_markers<
          Fragment$SceneDetail$scene_markers
        >
      >,
    )
    _fn,
  ) => call(
    scene_markers: _fn(
      _instance.scene_markers.map(
        (e) => CopyWith$Fragment$SceneDetail$scene_markers(e, (i) => i),
      ),
    ).toList(),
  );

  TRes galleries(
    Iterable<Fragment$SceneDetail$galleries> Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$galleries<Fragment$SceneDetail$galleries>
      >,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) => CopyWith$Fragment$SceneDetail$galleries(e, (i) => i),
      ),
    ).toList(),
  );

  TRes groups(
    Iterable<Fragment$SceneDetail$groups> Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$groups<Fragment$SceneDetail$groups>
      >,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map(
        (e) => CopyWith$Fragment$SceneDetail$groups(e, (i) => i),
      ),
    ).toList(),
  );

  TRes captions(
    Iterable<Fragment$SceneDetail$captions>? Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$captions<Fragment$SceneDetail$captions>
      >?,
    )
    _fn,
  ) => call(
    captions: _fn(
      _instance.captions?.map(
        (e) => CopyWith$Fragment$SceneDetail$captions(e, (i) => i),
      ),
    )?.toList(),
  );

  TRes sceneStreams(
    Iterable<Fragment$SceneDetail$sceneStreams> Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$sceneStreams<
          Fragment$SceneDetail$sceneStreams
        >
      >,
    )
    _fn,
  ) => call(
    sceneStreams: _fn(
      _instance.sceneStreams.map(
        (e) => CopyWith$Fragment$SceneDetail$sceneStreams(e, (i) => i),
      ),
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

class _CopyWithStubImpl$Fragment$SceneDetail<TRes>
    implements CopyWith$Fragment$SceneDetail<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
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
    Fragment$SceneDetail$paths? paths,
    List<Fragment$SceneDetail$files>? files,
    Fragment$StudioRef? studio,
    List<Fragment$PerformerRef>? performers,
    List<Fragment$SceneDetail$tags>? tags,
    List<Fragment$SceneDetail$scene_markers>? scene_markers,
    List<Fragment$SceneDetail$galleries>? galleries,
    List<Fragment$SceneDetail$groups>? groups,
    String? $__typename,
    String? details,
    String? director,
    List<String>? urls,
    int? interactive_speed,
    List<DateTime>? play_history,
    List<DateTime>? o_history,
    List<Fragment$SceneDetail$captions>? captions,
    List<Fragment$SceneDetail$sceneStreams>? sceneStreams,
    List<Fragment$StashIdFields>? stash_ids,
    Map<String, dynamic>? custom_fields,
  }) => _res;

  CopyWith$Fragment$SceneDetail$paths<TRes> get paths =>
      CopyWith$Fragment$SceneDetail$paths.stub(_res);

  files(_fn) => _res;

  CopyWith$Fragment$StudioRef<TRes> get studio =>
      CopyWith$Fragment$StudioRef.stub(_res);

  performers(_fn) => _res;

  tags(_fn) => _res;

  scene_markers(_fn) => _res;

  galleries(_fn) => _res;

  groups(_fn) => _res;

  captions(_fn) => _res;

  sceneStreams(_fn) => _res;

  stash_ids(_fn) => _res;
}

const fragmentDefinitionSceneDetail = FragmentDefinitionNode(
  name: NameNode(value: 'SceneDetail'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Scene'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FragmentSpreadNode(
        name: NameNode(value: 'SceneCard'),
        directives: [],
      ),
      FieldNode(
        name: NameNode(value: 'details'),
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
        name: NameNode(value: 'interactive_speed'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'play_history'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'o_history'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'captions'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: 'language_code'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'caption_type'),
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
        name: NameNode(value: 'files'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'VideoFileFields'),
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
              name: NameNode(value: 'preview'),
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
              name: NameNode(value: 'webp'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'vtt'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'sprite'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'funscript'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'interactive_heatmap'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'caption'),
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
        name: NameNode(value: 'sceneStreams'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: 'url'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'mime_type'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'label'),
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
        name: NameNode(value: 'scene_markers'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'SceneMarkerFields'),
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
        name: NameNode(value: 'galleries'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'GalleryRef'),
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
const documentNodeFragmentSceneDetail = DocumentNode(
  definitions: [
    fragmentDefinitionSceneDetail,
    fragmentDefinitionSceneCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionPerformerRef,
    fragmentDefinitionVideoFileFields,
    fragmentDefinitionFolderFields,
    fragmentDefinitionSceneMarkerFields,
    fragmentDefinitionTagRef,
    fragmentDefinitionGalleryRef,
    fragmentDefinitionGroupRef,
    fragmentDefinitionStashIdFields,
  ],
);

extension ClientExtension$Fragment$SceneDetail on graphql.GraphQLClient {
  void writeFragment$SceneDetail({
    required Fragment$SceneDetail data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'SceneDetail',
        document: documentNodeFragmentSceneDetail,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$SceneDetail? readFragment$SceneDetail({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'SceneDetail',
          document: documentNodeFragmentSceneDetail,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$SceneDetail.fromJson(result);
  }
}

class Fragment$SceneDetail$paths implements Fragment$SceneCard$paths {
  Fragment$SceneDetail$paths({
    this.screenshot,
    this.preview,
    this.webp,
    this.vtt,
    this.sprite,
    this.$__typename = 'ScenePathsType',
    this.stream,
    this.funscript,
    this.interactive_heatmap,
    this.caption,
  });

  factory Fragment$SceneDetail$paths.fromJson(Map<String, dynamic> json) {
    final l$screenshot = json['screenshot'];
    final l$preview = json['preview'];
    final l$webp = json['webp'];
    final l$vtt = json['vtt'];
    final l$sprite = json['sprite'];
    final l$$__typename = json['__typename'];
    final l$stream = json['stream'];
    final l$funscript = json['funscript'];
    final l$interactive_heatmap = json['interactive_heatmap'];
    final l$caption = json['caption'];
    return Fragment$SceneDetail$paths(
      screenshot: (l$screenshot as String?),
      preview: (l$preview as String?),
      webp: (l$webp as String?),
      vtt: (l$vtt as String?),
      sprite: (l$sprite as String?),
      $__typename: (l$$__typename as String),
      stream: (l$stream as String?),
      funscript: (l$funscript as String?),
      interactive_heatmap: (l$interactive_heatmap as String?),
      caption: (l$caption as String?),
    );
  }

  final String? screenshot;

  final String? preview;

  final String? webp;

  final String? vtt;

  final String? sprite;

  final String $__typename;

  final String? stream;

  final String? funscript;

  final String? interactive_heatmap;

  final String? caption;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$screenshot = screenshot;
    _resultData['screenshot'] = l$screenshot;
    final l$preview = preview;
    _resultData['preview'] = l$preview;
    final l$webp = webp;
    _resultData['webp'] = l$webp;
    final l$vtt = vtt;
    _resultData['vtt'] = l$vtt;
    final l$sprite = sprite;
    _resultData['sprite'] = l$sprite;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$stream = stream;
    _resultData['stream'] = l$stream;
    final l$funscript = funscript;
    _resultData['funscript'] = l$funscript;
    final l$interactive_heatmap = interactive_heatmap;
    _resultData['interactive_heatmap'] = l$interactive_heatmap;
    final l$caption = caption;
    _resultData['caption'] = l$caption;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$screenshot = screenshot;
    final l$preview = preview;
    final l$webp = webp;
    final l$vtt = vtt;
    final l$sprite = sprite;
    final l$$__typename = $__typename;
    final l$stream = stream;
    final l$funscript = funscript;
    final l$interactive_heatmap = interactive_heatmap;
    final l$caption = caption;
    return Object.hashAll([
      l$screenshot,
      l$preview,
      l$webp,
      l$vtt,
      l$sprite,
      l$$__typename,
      l$stream,
      l$funscript,
      l$interactive_heatmap,
      l$caption,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneDetail$paths ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$screenshot = screenshot;
    final lOther$screenshot = other.screenshot;
    if (l$screenshot != lOther$screenshot) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$stream = stream;
    final lOther$stream = other.stream;
    if (l$stream != lOther$stream) {
      return false;
    }
    final l$funscript = funscript;
    final lOther$funscript = other.funscript;
    if (l$funscript != lOther$funscript) {
      return false;
    }
    final l$interactive_heatmap = interactive_heatmap;
    final lOther$interactive_heatmap = other.interactive_heatmap;
    if (l$interactive_heatmap != lOther$interactive_heatmap) {
      return false;
    }
    final l$caption = caption;
    final lOther$caption = other.caption;
    if (l$caption != lOther$caption) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$SceneDetail$paths
    on Fragment$SceneDetail$paths {
  CopyWith$Fragment$SceneDetail$paths<Fragment$SceneDetail$paths>
  get copyWith => CopyWith$Fragment$SceneDetail$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail$paths<TRes> {
  factory CopyWith$Fragment$SceneDetail$paths(
    Fragment$SceneDetail$paths instance,
    TRes Function(Fragment$SceneDetail$paths) then,
  ) = _CopyWithImpl$Fragment$SceneDetail$paths;

  factory CopyWith$Fragment$SceneDetail$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail$paths;

  TRes call({
    String? screenshot,
    String? preview,
    String? webp,
    String? vtt,
    String? sprite,
    String? $__typename,
    String? stream,
    String? funscript,
    String? interactive_heatmap,
    String? caption,
  });
}

class _CopyWithImpl$Fragment$SceneDetail$paths<TRes>
    implements CopyWith$Fragment$SceneDetail$paths<TRes> {
  _CopyWithImpl$Fragment$SceneDetail$paths(this._instance, this._then);

  final Fragment$SceneDetail$paths _instance;

  final TRes Function(Fragment$SceneDetail$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? screenshot = _undefined,
    Object? preview = _undefined,
    Object? webp = _undefined,
    Object? vtt = _undefined,
    Object? sprite = _undefined,
    Object? $__typename = _undefined,
    Object? stream = _undefined,
    Object? funscript = _undefined,
    Object? interactive_heatmap = _undefined,
    Object? caption = _undefined,
  }) => _then(
    Fragment$SceneDetail$paths(
      screenshot: screenshot == _undefined
          ? _instance.screenshot
          : (screenshot as String?),
      preview: preview == _undefined ? _instance.preview : (preview as String?),
      webp: webp == _undefined ? _instance.webp : (webp as String?),
      vtt: vtt == _undefined ? _instance.vtt : (vtt as String?),
      sprite: sprite == _undefined ? _instance.sprite : (sprite as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      stream: stream == _undefined ? _instance.stream : (stream as String?),
      funscript: funscript == _undefined
          ? _instance.funscript
          : (funscript as String?),
      interactive_heatmap: interactive_heatmap == _undefined
          ? _instance.interactive_heatmap
          : (interactive_heatmap as String?),
      caption: caption == _undefined ? _instance.caption : (caption as String?),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SceneDetail$paths<TRes>
    implements CopyWith$Fragment$SceneDetail$paths<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail$paths(this._res);

  TRes _res;

  call({
    String? screenshot,
    String? preview,
    String? webp,
    String? vtt,
    String? sprite,
    String? $__typename,
    String? stream,
    String? funscript,
    String? interactive_heatmap,
    String? caption,
  }) => _res;
}

class Fragment$SceneDetail$files
    implements Fragment$SceneCard$files, Fragment$VideoFileFields {
  Fragment$SceneDetail$files({
    required this.id,
    required this.basename,
    required this.duration,
    required this.width,
    required this.height,
    required this.size,
    required this.video_codec,
    required this.frame_rate,
    this.$__typename = 'VideoFile',
    required this.path,
    required this.format,
    required this.audio_codec,
    required this.bit_rate,
    required this.mod_time,
    required this.fingerprints,
    required this.parent_folder,
  });

  factory Fragment$SceneDetail$files.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$basename = json['basename'];
    final l$duration = json['duration'];
    final l$width = json['width'];
    final l$height = json['height'];
    final l$size = json['size'];
    final l$video_codec = json['video_codec'];
    final l$frame_rate = json['frame_rate'];
    final l$$__typename = json['__typename'];
    final l$path = json['path'];
    final l$format = json['format'];
    final l$audio_codec = json['audio_codec'];
    final l$bit_rate = json['bit_rate'];
    final l$mod_time = json['mod_time'];
    final l$fingerprints = json['fingerprints'];
    final l$parent_folder = json['parent_folder'];
    return Fragment$SceneDetail$files(
      id: (l$id as String),
      basename: (l$basename as String),
      duration: (l$duration as num).toDouble(),
      width: (l$width as int),
      height: (l$height as int),
      size: int64FromJson(l$size),
      video_codec: (l$video_codec as String),
      frame_rate: (l$frame_rate as num).toDouble(),
      $__typename: (l$$__typename as String),
      path: (l$path as String),
      format: (l$format as String),
      audio_codec: (l$audio_codec as String),
      bit_rate: (l$bit_rate as int),
      mod_time: timeFromJson(l$mod_time),
      fingerprints: (l$fingerprints as List<dynamic>)
          .map(
            (e) => Fragment$SceneDetail$files$fingerprints.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      parent_folder: Fragment$FolderFields.fromJson(
        (l$parent_folder as Map<String, dynamic>),
      ),
    );
  }

  final String id;

  final String basename;

  final double duration;

  final int width;

  final int height;

  final int size;

  final String video_codec;

  final double frame_rate;

  final String $__typename;

  final String path;

  final String format;

  final String audio_codec;

  final int bit_rate;

  final DateTime mod_time;

  final List<Fragment$SceneDetail$files$fingerprints> fingerprints;

  final Fragment$FolderFields parent_folder;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$duration = duration;
    _resultData['duration'] = l$duration;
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
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$path = path;
    _resultData['path'] = l$path;
    final l$format = format;
    _resultData['format'] = l$format;
    final l$audio_codec = audio_codec;
    _resultData['audio_codec'] = l$audio_codec;
    final l$bit_rate = bit_rate;
    _resultData['bit_rate'] = l$bit_rate;
    final l$mod_time = mod_time;
    _resultData['mod_time'] = timeToJson(l$mod_time);
    final l$fingerprints = fingerprints;
    _resultData['fingerprints'] = l$fingerprints
        .map((e) => e.toJson())
        .toList();
    final l$parent_folder = parent_folder;
    _resultData['parent_folder'] = l$parent_folder.toJson();
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$basename = basename;
    final l$duration = duration;
    final l$width = width;
    final l$height = height;
    final l$size = size;
    final l$video_codec = video_codec;
    final l$frame_rate = frame_rate;
    final l$$__typename = $__typename;
    final l$path = path;
    final l$format = format;
    final l$audio_codec = audio_codec;
    final l$bit_rate = bit_rate;
    final l$mod_time = mod_time;
    final l$fingerprints = fingerprints;
    final l$parent_folder = parent_folder;
    return Object.hashAll([
      l$id,
      l$basename,
      l$duration,
      l$width,
      l$height,
      l$size,
      l$video_codec,
      l$frame_rate,
      l$$__typename,
      l$path,
      l$format,
      l$audio_codec,
      l$bit_rate,
      l$mod_time,
      Object.hashAll(l$fingerprints.map((v) => v)),
      l$parent_folder,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneDetail$files ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
      return false;
    }
    final l$format = format;
    final lOther$format = other.format;
    if (l$format != lOther$format) {
      return false;
    }
    final l$audio_codec = audio_codec;
    final lOther$audio_codec = other.audio_codec;
    if (l$audio_codec != lOther$audio_codec) {
      return false;
    }
    final l$bit_rate = bit_rate;
    final lOther$bit_rate = other.bit_rate;
    if (l$bit_rate != lOther$bit_rate) {
      return false;
    }
    final l$mod_time = mod_time;
    final lOther$mod_time = other.mod_time;
    if (l$mod_time != lOther$mod_time) {
      return false;
    }
    final l$fingerprints = fingerprints;
    final lOther$fingerprints = other.fingerprints;
    if (l$fingerprints.length != lOther$fingerprints.length) {
      return false;
    }
    for (int i = 0; i < l$fingerprints.length; i++) {
      final l$fingerprints$entry = l$fingerprints[i];
      final lOther$fingerprints$entry = lOther$fingerprints[i];
      if (l$fingerprints$entry != lOther$fingerprints$entry) {
        return false;
      }
    }
    final l$parent_folder = parent_folder;
    final lOther$parent_folder = other.parent_folder;
    if (l$parent_folder != lOther$parent_folder) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$SceneDetail$files
    on Fragment$SceneDetail$files {
  CopyWith$Fragment$SceneDetail$files<Fragment$SceneDetail$files>
  get copyWith => CopyWith$Fragment$SceneDetail$files(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail$files<TRes> {
  factory CopyWith$Fragment$SceneDetail$files(
    Fragment$SceneDetail$files instance,
    TRes Function(Fragment$SceneDetail$files) then,
  ) = _CopyWithImpl$Fragment$SceneDetail$files;

  factory CopyWith$Fragment$SceneDetail$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail$files;

  TRes call({
    String? id,
    String? basename,
    double? duration,
    int? width,
    int? height,
    int? size,
    String? video_codec,
    double? frame_rate,
    String? $__typename,
    String? path,
    String? format,
    String? audio_codec,
    int? bit_rate,
    DateTime? mod_time,
    List<Fragment$SceneDetail$files$fingerprints>? fingerprints,
    Fragment$FolderFields? parent_folder,
  });
  TRes fingerprints(
    Iterable<Fragment$SceneDetail$files$fingerprints> Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$files$fingerprints<
          Fragment$SceneDetail$files$fingerprints
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$FolderFields<TRes> get parent_folder;
}

class _CopyWithImpl$Fragment$SceneDetail$files<TRes>
    implements CopyWith$Fragment$SceneDetail$files<TRes> {
  _CopyWithImpl$Fragment$SceneDetail$files(this._instance, this._then);

  final Fragment$SceneDetail$files _instance;

  final TRes Function(Fragment$SceneDetail$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? basename = _undefined,
    Object? duration = _undefined,
    Object? width = _undefined,
    Object? height = _undefined,
    Object? size = _undefined,
    Object? video_codec = _undefined,
    Object? frame_rate = _undefined,
    Object? $__typename = _undefined,
    Object? path = _undefined,
    Object? format = _undefined,
    Object? audio_codec = _undefined,
    Object? bit_rate = _undefined,
    Object? mod_time = _undefined,
    Object? fingerprints = _undefined,
    Object? parent_folder = _undefined,
  }) => _then(
    Fragment$SceneDetail$files(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      duration: duration == _undefined || duration == null
          ? _instance.duration
          : (duration as double),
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
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      format: format == _undefined || format == null
          ? _instance.format
          : (format as String),
      audio_codec: audio_codec == _undefined || audio_codec == null
          ? _instance.audio_codec
          : (audio_codec as String),
      bit_rate: bit_rate == _undefined || bit_rate == null
          ? _instance.bit_rate
          : (bit_rate as int),
      mod_time: mod_time == _undefined || mod_time == null
          ? _instance.mod_time
          : (mod_time as DateTime),
      fingerprints: fingerprints == _undefined || fingerprints == null
          ? _instance.fingerprints
          : (fingerprints as List<Fragment$SceneDetail$files$fingerprints>),
      parent_folder: parent_folder == _undefined || parent_folder == null
          ? _instance.parent_folder
          : (parent_folder as Fragment$FolderFields),
    ),
  );

  TRes fingerprints(
    Iterable<Fragment$SceneDetail$files$fingerprints> Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$files$fingerprints<
          Fragment$SceneDetail$files$fingerprints
        >
      >,
    )
    _fn,
  ) => call(
    fingerprints: _fn(
      _instance.fingerprints.map(
        (e) => CopyWith$Fragment$SceneDetail$files$fingerprints(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$FolderFields<TRes> get parent_folder {
    final local$parent_folder = _instance.parent_folder;
    return CopyWith$Fragment$FolderFields(
      local$parent_folder,
      (e) => call(parent_folder: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$SceneDetail$files<TRes>
    implements CopyWith$Fragment$SceneDetail$files<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail$files(this._res);

  TRes _res;

  call({
    String? id,
    String? basename,
    double? duration,
    int? width,
    int? height,
    int? size,
    String? video_codec,
    double? frame_rate,
    String? $__typename,
    String? path,
    String? format,
    String? audio_codec,
    int? bit_rate,
    DateTime? mod_time,
    List<Fragment$SceneDetail$files$fingerprints>? fingerprints,
    Fragment$FolderFields? parent_folder,
  }) => _res;

  fingerprints(_fn) => _res;

  CopyWith$Fragment$FolderFields<TRes> get parent_folder =>
      CopyWith$Fragment$FolderFields.stub(_res);
}

class Fragment$SceneDetail$tags
    implements Fragment$SceneCard$tags, Fragment$TagRef {
  Fragment$SceneDetail$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
    this.image_path,
  });

  factory Fragment$SceneDetail$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    final l$image_path = json['image_path'];
    return Fragment$SceneDetail$tags(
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
    if (other is! Fragment$SceneDetail$tags ||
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

extension UtilityExtension$Fragment$SceneDetail$tags
    on Fragment$SceneDetail$tags {
  CopyWith$Fragment$SceneDetail$tags<Fragment$SceneDetail$tags> get copyWith =>
      CopyWith$Fragment$SceneDetail$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail$tags<TRes> {
  factory CopyWith$Fragment$SceneDetail$tags(
    Fragment$SceneDetail$tags instance,
    TRes Function(Fragment$SceneDetail$tags) then,
  ) = _CopyWithImpl$Fragment$SceneDetail$tags;

  factory CopyWith$Fragment$SceneDetail$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail$tags;

  TRes call({
    String? id,
    String? name,
    String? $__typename,
    String? image_path,
  });
}

class _CopyWithImpl$Fragment$SceneDetail$tags<TRes>
    implements CopyWith$Fragment$SceneDetail$tags<TRes> {
  _CopyWithImpl$Fragment$SceneDetail$tags(this._instance, this._then);

  final Fragment$SceneDetail$tags _instance;

  final TRes Function(Fragment$SceneDetail$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
    Object? image_path = _undefined,
  }) => _then(
    Fragment$SceneDetail$tags(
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

class _CopyWithStubImpl$Fragment$SceneDetail$tags<TRes>
    implements CopyWith$Fragment$SceneDetail$tags<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename, String? image_path}) =>
      _res;
}

class Fragment$SceneDetail$scene_markers
    implements Fragment$SceneCard$scene_markers, Fragment$SceneMarkerFields {
  Fragment$SceneDetail$scene_markers({
    required this.id,
    this.$__typename = 'SceneMarker',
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
  });

  factory Fragment$SceneDetail$scene_markers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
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
    return Fragment$SceneDetail$scene_markers(
      id: (l$id as String),
      $__typename: (l$$__typename as String),
      title: (l$title as String),
      seconds: (l$seconds as num).toDouble(),
      end_seconds: (l$end_seconds as num?)?.toDouble(),
      stream: (l$stream as String),
      preview: (l$preview as String),
      screenshot: (l$screenshot as String),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      primary_tag: Fragment$TagRef.fromJson(
        (l$primary_tag as Map<String, dynamic>),
      ),
      tags: (l$tags as List<dynamic>)
          .map((e) => Fragment$TagRef.fromJson((e as Map<String, dynamic>)))
          .toList(),
    );
  }

  final String id;

  final String $__typename;

  final String title;

  final double seconds;

  final double? end_seconds;

  final String stream;

  final String preview;

  final String screenshot;

  final DateTime created_at;

  final DateTime updated_at;

  final Fragment$TagRef primary_tag;

  final List<Fragment$TagRef> tags;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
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
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$$__typename = $__typename;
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
    return Object.hashAll([
      l$id,
      l$$__typename,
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
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneDetail$scene_markers ||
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
    return true;
  }
}

extension UtilityExtension$Fragment$SceneDetail$scene_markers
    on Fragment$SceneDetail$scene_markers {
  CopyWith$Fragment$SceneDetail$scene_markers<
    Fragment$SceneDetail$scene_markers
  >
  get copyWith => CopyWith$Fragment$SceneDetail$scene_markers(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail$scene_markers<TRes> {
  factory CopyWith$Fragment$SceneDetail$scene_markers(
    Fragment$SceneDetail$scene_markers instance,
    TRes Function(Fragment$SceneDetail$scene_markers) then,
  ) = _CopyWithImpl$Fragment$SceneDetail$scene_markers;

  factory CopyWith$Fragment$SceneDetail$scene_markers.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail$scene_markers;

  TRes call({
    String? id,
    String? $__typename,
    String? title,
    double? seconds,
    double? end_seconds,
    String? stream,
    String? preview,
    String? screenshot,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$TagRef? primary_tag,
    List<Fragment$TagRef>? tags,
  });
  CopyWith$Fragment$TagRef<TRes> get primary_tag;
  TRes tags(
    Iterable<Fragment$TagRef> Function(
      Iterable<CopyWith$Fragment$TagRef<Fragment$TagRef>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$SceneDetail$scene_markers<TRes>
    implements CopyWith$Fragment$SceneDetail$scene_markers<TRes> {
  _CopyWithImpl$Fragment$SceneDetail$scene_markers(this._instance, this._then);

  final Fragment$SceneDetail$scene_markers _instance;

  final TRes Function(Fragment$SceneDetail$scene_markers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? $__typename = _undefined,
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
  }) => _then(
    Fragment$SceneDetail$scene_markers(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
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
          : (primary_tag as Fragment$TagRef),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$TagRef>),
    ),
  );

  CopyWith$Fragment$TagRef<TRes> get primary_tag {
    final local$primary_tag = _instance.primary_tag;
    return CopyWith$Fragment$TagRef(
      local$primary_tag,
      (e) => call(primary_tag: e),
    );
  }

  TRes tags(
    Iterable<Fragment$TagRef> Function(
      Iterable<CopyWith$Fragment$TagRef<Fragment$TagRef>>,
    )
    _fn,
  ) => call(
    tags: _fn(_instance.tags.map((e) => CopyWith$Fragment$TagRef(e, (i) => i)))
        .toList(),
  );
}

class _CopyWithStubImpl$Fragment$SceneDetail$scene_markers<TRes>
    implements CopyWith$Fragment$SceneDetail$scene_markers<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail$scene_markers(this._res);

  TRes _res;

  call({
    String? id,
    String? $__typename,
    String? title,
    double? seconds,
    double? end_seconds,
    String? stream,
    String? preview,
    String? screenshot,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$TagRef? primary_tag,
    List<Fragment$TagRef>? tags,
  }) => _res;

  CopyWith$Fragment$TagRef<TRes> get primary_tag =>
      CopyWith$Fragment$TagRef.stub(_res);

  tags(_fn) => _res;
}

class Fragment$SceneDetail$galleries
    implements Fragment$SceneCard$galleries, Fragment$GalleryRef {
  Fragment$SceneDetail$galleries({
    required this.id,
    this.$__typename = 'Gallery',
    this.title,
    required this.paths,
    required this.files,
    this.folder,
  });

  factory Fragment$SceneDetail$galleries.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    final l$title = json['title'];
    final l$paths = json['paths'];
    final l$files = json['files'];
    final l$folder = json['folder'];
    return Fragment$SceneDetail$galleries(
      id: (l$id as String),
      $__typename: (l$$__typename as String),
      title: (l$title as String?),
      paths: Fragment$SceneDetail$galleries$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$SceneDetail$galleries$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      folder: l$folder == null
          ? null
          : Fragment$SceneDetail$galleries$folder.fromJson(
              (l$folder as Map<String, dynamic>),
            ),
    );
  }

  final String id;

  final String $__typename;

  final String? title;

  final Fragment$SceneDetail$galleries$paths paths;

  final List<Fragment$SceneDetail$galleries$files> files;

  final Fragment$SceneDetail$galleries$folder? folder;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$folder = folder;
    _resultData['folder'] = l$folder?.toJson();
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$$__typename = $__typename;
    final l$title = title;
    final l$paths = paths;
    final l$files = files;
    final l$folder = folder;
    return Object.hashAll([
      l$id,
      l$$__typename,
      l$title,
      l$paths,
      Object.hashAll(l$files.map((v) => v)),
      l$folder,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneDetail$galleries ||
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
    final l$title = title;
    final lOther$title = other.title;
    if (l$title != lOther$title) {
      return false;
    }
    final l$paths = paths;
    final lOther$paths = other.paths;
    if (l$paths != lOther$paths) {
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
    return true;
  }
}

extension UtilityExtension$Fragment$SceneDetail$galleries
    on Fragment$SceneDetail$galleries {
  CopyWith$Fragment$SceneDetail$galleries<Fragment$SceneDetail$galleries>
  get copyWith => CopyWith$Fragment$SceneDetail$galleries(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail$galleries<TRes> {
  factory CopyWith$Fragment$SceneDetail$galleries(
    Fragment$SceneDetail$galleries instance,
    TRes Function(Fragment$SceneDetail$galleries) then,
  ) = _CopyWithImpl$Fragment$SceneDetail$galleries;

  factory CopyWith$Fragment$SceneDetail$galleries.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail$galleries;

  TRes call({
    String? id,
    String? $__typename,
    String? title,
    Fragment$SceneDetail$galleries$paths? paths,
    List<Fragment$SceneDetail$galleries$files>? files,
    Fragment$SceneDetail$galleries$folder? folder,
  });
  CopyWith$Fragment$SceneDetail$galleries$paths<TRes> get paths;
  TRes files(
    Iterable<Fragment$SceneDetail$galleries$files> Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$galleries$files<
          Fragment$SceneDetail$galleries$files
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$SceneDetail$galleries$folder<TRes> get folder;
}

class _CopyWithImpl$Fragment$SceneDetail$galleries<TRes>
    implements CopyWith$Fragment$SceneDetail$galleries<TRes> {
  _CopyWithImpl$Fragment$SceneDetail$galleries(this._instance, this._then);

  final Fragment$SceneDetail$galleries _instance;

  final TRes Function(Fragment$SceneDetail$galleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? $__typename = _undefined,
    Object? title = _undefined,
    Object? paths = _undefined,
    Object? files = _undefined,
    Object? folder = _undefined,
  }) => _then(
    Fragment$SceneDetail$galleries(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      title: title == _undefined ? _instance.title : (title as String?),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$SceneDetail$galleries$paths),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$SceneDetail$galleries$files>),
      folder: folder == _undefined
          ? _instance.folder
          : (folder as Fragment$SceneDetail$galleries$folder?),
    ),
  );

  CopyWith$Fragment$SceneDetail$galleries$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$SceneDetail$galleries$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  TRes files(
    Iterable<Fragment$SceneDetail$galleries$files> Function(
      Iterable<
        CopyWith$Fragment$SceneDetail$galleries$files<
          Fragment$SceneDetail$galleries$files
        >
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$SceneDetail$galleries$files(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$SceneDetail$galleries$folder<TRes> get folder {
    final local$folder = _instance.folder;
    return local$folder == null
        ? CopyWith$Fragment$SceneDetail$galleries$folder.stub(_then(_instance))
        : CopyWith$Fragment$SceneDetail$galleries$folder(
            local$folder,
            (e) => call(folder: e),
          );
  }
}

class _CopyWithStubImpl$Fragment$SceneDetail$galleries<TRes>
    implements CopyWith$Fragment$SceneDetail$galleries<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail$galleries(this._res);

  TRes _res;

  call({
    String? id,
    String? $__typename,
    String? title,
    Fragment$SceneDetail$galleries$paths? paths,
    List<Fragment$SceneDetail$galleries$files>? files,
    Fragment$SceneDetail$galleries$folder? folder,
  }) => _res;

  CopyWith$Fragment$SceneDetail$galleries$paths<TRes> get paths =>
      CopyWith$Fragment$SceneDetail$galleries$paths.stub(_res);

  files(_fn) => _res;

  CopyWith$Fragment$SceneDetail$galleries$folder<TRes> get folder =>
      CopyWith$Fragment$SceneDetail$galleries$folder.stub(_res);
}

class Fragment$SceneDetail$groups implements Fragment$SceneCard$groups {
  Fragment$SceneDetail$groups({
    this.scene_index,
    required this.group,
    this.$__typename = 'SceneGroup',
  });

  factory Fragment$SceneDetail$groups.fromJson(Map<String, dynamic> json) {
    final l$scene_index = json['scene_index'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneDetail$groups(
      scene_index: (l$scene_index as int?),
      group: Fragment$SceneDetail$groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final int? scene_index;

  final Fragment$SceneDetail$groups$group group;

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
    if (other is! Fragment$SceneDetail$groups ||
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

extension UtilityExtension$Fragment$SceneDetail$groups
    on Fragment$SceneDetail$groups {
  CopyWith$Fragment$SceneDetail$groups<Fragment$SceneDetail$groups>
  get copyWith => CopyWith$Fragment$SceneDetail$groups(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail$groups<TRes> {
  factory CopyWith$Fragment$SceneDetail$groups(
    Fragment$SceneDetail$groups instance,
    TRes Function(Fragment$SceneDetail$groups) then,
  ) = _CopyWithImpl$Fragment$SceneDetail$groups;

  factory CopyWith$Fragment$SceneDetail$groups.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail$groups;

  TRes call({
    int? scene_index,
    Fragment$SceneDetail$groups$group? group,
    String? $__typename,
  });
  CopyWith$Fragment$SceneDetail$groups$group<TRes> get group;
}

class _CopyWithImpl$Fragment$SceneDetail$groups<TRes>
    implements CopyWith$Fragment$SceneDetail$groups<TRes> {
  _CopyWithImpl$Fragment$SceneDetail$groups(this._instance, this._then);

  final Fragment$SceneDetail$groups _instance;

  final TRes Function(Fragment$SceneDetail$groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scene_index = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneDetail$groups(
      scene_index: scene_index == _undefined
          ? _instance.scene_index
          : (scene_index as int?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Fragment$SceneDetail$groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SceneDetail$groups$group<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Fragment$SceneDetail$groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$SceneDetail$groups<TRes>
    implements CopyWith$Fragment$SceneDetail$groups<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail$groups(this._res);

  TRes _res;

  call({
    int? scene_index,
    Fragment$SceneDetail$groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$SceneDetail$groups$group<TRes> get group =>
      CopyWith$Fragment$SceneDetail$groups$group.stub(_res);
}

class Fragment$SceneDetail$groups$group
    implements Fragment$SceneCard$groups$group, Fragment$GroupRef {
  Fragment$SceneDetail$groups$group({
    required this.id,
    required this.name,
    this.$__typename = 'Group',
    this.front_image_path,
  });

  factory Fragment$SceneDetail$groups$group.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    final l$front_image_path = json['front_image_path'];
    return Fragment$SceneDetail$groups$group(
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
    if (other is! Fragment$SceneDetail$groups$group ||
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

extension UtilityExtension$Fragment$SceneDetail$groups$group
    on Fragment$SceneDetail$groups$group {
  CopyWith$Fragment$SceneDetail$groups$group<Fragment$SceneDetail$groups$group>
  get copyWith => CopyWith$Fragment$SceneDetail$groups$group(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail$groups$group<TRes> {
  factory CopyWith$Fragment$SceneDetail$groups$group(
    Fragment$SceneDetail$groups$group instance,
    TRes Function(Fragment$SceneDetail$groups$group) then,
  ) = _CopyWithImpl$Fragment$SceneDetail$groups$group;

  factory CopyWith$Fragment$SceneDetail$groups$group.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail$groups$group;

  TRes call({
    String? id,
    String? name,
    String? $__typename,
    String? front_image_path,
  });
}

class _CopyWithImpl$Fragment$SceneDetail$groups$group<TRes>
    implements CopyWith$Fragment$SceneDetail$groups$group<TRes> {
  _CopyWithImpl$Fragment$SceneDetail$groups$group(this._instance, this._then);

  final Fragment$SceneDetail$groups$group _instance;

  final TRes Function(Fragment$SceneDetail$groups$group) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
    Object? front_image_path = _undefined,
  }) => _then(
    Fragment$SceneDetail$groups$group(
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

class _CopyWithStubImpl$Fragment$SceneDetail$groups$group<TRes>
    implements CopyWith$Fragment$SceneDetail$groups$group<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail$groups$group(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? $__typename,
    String? front_image_path,
  }) => _res;
}

class Fragment$SceneDetail$captions {
  Fragment$SceneDetail$captions({
    required this.language_code,
    required this.caption_type,
    this.$__typename = 'VideoCaption',
  });

  factory Fragment$SceneDetail$captions.fromJson(Map<String, dynamic> json) {
    final l$language_code = json['language_code'];
    final l$caption_type = json['caption_type'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneDetail$captions(
      language_code: (l$language_code as String),
      caption_type: (l$caption_type as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String language_code;

  final String caption_type;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$language_code = language_code;
    _resultData['language_code'] = l$language_code;
    final l$caption_type = caption_type;
    _resultData['caption_type'] = l$caption_type;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$language_code = language_code;
    final l$caption_type = caption_type;
    final l$$__typename = $__typename;
    return Object.hashAll([l$language_code, l$caption_type, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneDetail$captions ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$language_code = language_code;
    final lOther$language_code = other.language_code;
    if (l$language_code != lOther$language_code) {
      return false;
    }
    final l$caption_type = caption_type;
    final lOther$caption_type = other.caption_type;
    if (l$caption_type != lOther$caption_type) {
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

extension UtilityExtension$Fragment$SceneDetail$captions
    on Fragment$SceneDetail$captions {
  CopyWith$Fragment$SceneDetail$captions<Fragment$SceneDetail$captions>
  get copyWith => CopyWith$Fragment$SceneDetail$captions(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail$captions<TRes> {
  factory CopyWith$Fragment$SceneDetail$captions(
    Fragment$SceneDetail$captions instance,
    TRes Function(Fragment$SceneDetail$captions) then,
  ) = _CopyWithImpl$Fragment$SceneDetail$captions;

  factory CopyWith$Fragment$SceneDetail$captions.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail$captions;

  TRes call({String? language_code, String? caption_type, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneDetail$captions<TRes>
    implements CopyWith$Fragment$SceneDetail$captions<TRes> {
  _CopyWithImpl$Fragment$SceneDetail$captions(this._instance, this._then);

  final Fragment$SceneDetail$captions _instance;

  final TRes Function(Fragment$SceneDetail$captions) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? language_code = _undefined,
    Object? caption_type = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneDetail$captions(
      language_code: language_code == _undefined || language_code == null
          ? _instance.language_code
          : (language_code as String),
      caption_type: caption_type == _undefined || caption_type == null
          ? _instance.caption_type
          : (caption_type as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SceneDetail$captions<TRes>
    implements CopyWith$Fragment$SceneDetail$captions<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail$captions(this._res);

  TRes _res;

  call({String? language_code, String? caption_type, String? $__typename}) =>
      _res;
}

class Fragment$SceneDetail$files$fingerprints
    implements Fragment$VideoFileFields$fingerprints {
  Fragment$SceneDetail$files$fingerprints({
    required this.type,
    required this.value,
    this.$__typename = 'Fingerprint',
  });

  factory Fragment$SceneDetail$files$fingerprints.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$type = json['type'];
    final l$value = json['value'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneDetail$files$fingerprints(
      type: (l$type as String),
      value: (l$value as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String type;

  final String value;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$type = type;
    _resultData['type'] = l$type;
    final l$value = value;
    _resultData['value'] = l$value;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$type = type;
    final l$value = value;
    final l$$__typename = $__typename;
    return Object.hashAll([l$type, l$value, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneDetail$files$fingerprints ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$type = type;
    final lOther$type = other.type;
    if (l$type != lOther$type) {
      return false;
    }
    final l$value = value;
    final lOther$value = other.value;
    if (l$value != lOther$value) {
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

extension UtilityExtension$Fragment$SceneDetail$files$fingerprints
    on Fragment$SceneDetail$files$fingerprints {
  CopyWith$Fragment$SceneDetail$files$fingerprints<
    Fragment$SceneDetail$files$fingerprints
  >
  get copyWith =>
      CopyWith$Fragment$SceneDetail$files$fingerprints(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail$files$fingerprints<TRes> {
  factory CopyWith$Fragment$SceneDetail$files$fingerprints(
    Fragment$SceneDetail$files$fingerprints instance,
    TRes Function(Fragment$SceneDetail$files$fingerprints) then,
  ) = _CopyWithImpl$Fragment$SceneDetail$files$fingerprints;

  factory CopyWith$Fragment$SceneDetail$files$fingerprints.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail$files$fingerprints;

  TRes call({String? type, String? value, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneDetail$files$fingerprints<TRes>
    implements CopyWith$Fragment$SceneDetail$files$fingerprints<TRes> {
  _CopyWithImpl$Fragment$SceneDetail$files$fingerprints(
    this._instance,
    this._then,
  );

  final Fragment$SceneDetail$files$fingerprints _instance;

  final TRes Function(Fragment$SceneDetail$files$fingerprints) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? type = _undefined,
    Object? value = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneDetail$files$fingerprints(
      type: type == _undefined || type == null
          ? _instance.type
          : (type as String),
      value: value == _undefined || value == null
          ? _instance.value
          : (value as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SceneDetail$files$fingerprints<TRes>
    implements CopyWith$Fragment$SceneDetail$files$fingerprints<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail$files$fingerprints(this._res);

  TRes _res;

  call({String? type, String? value, String? $__typename}) => _res;
}

class Fragment$SceneDetail$sceneStreams {
  Fragment$SceneDetail$sceneStreams({
    required this.url,
    this.mime_type,
    this.label,
    this.$__typename = 'SceneStreamEndpoint',
  });

  factory Fragment$SceneDetail$sceneStreams.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$url = json['url'];
    final l$mime_type = json['mime_type'];
    final l$label = json['label'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneDetail$sceneStreams(
      url: (l$url as String),
      mime_type: (l$mime_type as String?),
      label: (l$label as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String url;

  final String? mime_type;

  final String? label;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$url = url;
    _resultData['url'] = l$url;
    final l$mime_type = mime_type;
    _resultData['mime_type'] = l$mime_type;
    final l$label = label;
    _resultData['label'] = l$label;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$url = url;
    final l$mime_type = mime_type;
    final l$label = label;
    final l$$__typename = $__typename;
    return Object.hashAll([l$url, l$mime_type, l$label, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneDetail$sceneStreams ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$url = url;
    final lOther$url = other.url;
    if (l$url != lOther$url) {
      return false;
    }
    final l$mime_type = mime_type;
    final lOther$mime_type = other.mime_type;
    if (l$mime_type != lOther$mime_type) {
      return false;
    }
    final l$label = label;
    final lOther$label = other.label;
    if (l$label != lOther$label) {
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

extension UtilityExtension$Fragment$SceneDetail$sceneStreams
    on Fragment$SceneDetail$sceneStreams {
  CopyWith$Fragment$SceneDetail$sceneStreams<Fragment$SceneDetail$sceneStreams>
  get copyWith => CopyWith$Fragment$SceneDetail$sceneStreams(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail$sceneStreams<TRes> {
  factory CopyWith$Fragment$SceneDetail$sceneStreams(
    Fragment$SceneDetail$sceneStreams instance,
    TRes Function(Fragment$SceneDetail$sceneStreams) then,
  ) = _CopyWithImpl$Fragment$SceneDetail$sceneStreams;

  factory CopyWith$Fragment$SceneDetail$sceneStreams.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail$sceneStreams;

  TRes call({
    String? url,
    String? mime_type,
    String? label,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$SceneDetail$sceneStreams<TRes>
    implements CopyWith$Fragment$SceneDetail$sceneStreams<TRes> {
  _CopyWithImpl$Fragment$SceneDetail$sceneStreams(this._instance, this._then);

  final Fragment$SceneDetail$sceneStreams _instance;

  final TRes Function(Fragment$SceneDetail$sceneStreams) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? url = _undefined,
    Object? mime_type = _undefined,
    Object? label = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneDetail$sceneStreams(
      url: url == _undefined || url == null ? _instance.url : (url as String),
      mime_type: mime_type == _undefined
          ? _instance.mime_type
          : (mime_type as String?),
      label: label == _undefined ? _instance.label : (label as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SceneDetail$sceneStreams<TRes>
    implements CopyWith$Fragment$SceneDetail$sceneStreams<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail$sceneStreams(this._res);

  TRes _res;

  call({String? url, String? mime_type, String? label, String? $__typename}) =>
      _res;
}

class Fragment$SceneDetail$galleries$paths
    implements Fragment$GalleryRef$paths {
  Fragment$SceneDetail$galleries$paths({
    required this.cover,
    this.$__typename = 'GalleryPathsType',
  });

  factory Fragment$SceneDetail$galleries$paths.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$cover = json['cover'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneDetail$galleries$paths(
      cover: (l$cover as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String cover;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$cover = cover;
    _resultData['cover'] = l$cover;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$cover = cover;
    final l$$__typename = $__typename;
    return Object.hashAll([l$cover, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SceneDetail$galleries$paths ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$cover = cover;
    final lOther$cover = other.cover;
    if (l$cover != lOther$cover) {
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

extension UtilityExtension$Fragment$SceneDetail$galleries$paths
    on Fragment$SceneDetail$galleries$paths {
  CopyWith$Fragment$SceneDetail$galleries$paths<
    Fragment$SceneDetail$galleries$paths
  >
  get copyWith => CopyWith$Fragment$SceneDetail$galleries$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail$galleries$paths<TRes> {
  factory CopyWith$Fragment$SceneDetail$galleries$paths(
    Fragment$SceneDetail$galleries$paths instance,
    TRes Function(Fragment$SceneDetail$galleries$paths) then,
  ) = _CopyWithImpl$Fragment$SceneDetail$galleries$paths;

  factory CopyWith$Fragment$SceneDetail$galleries$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail$galleries$paths;

  TRes call({String? cover, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneDetail$galleries$paths<TRes>
    implements CopyWith$Fragment$SceneDetail$galleries$paths<TRes> {
  _CopyWithImpl$Fragment$SceneDetail$galleries$paths(
    this._instance,
    this._then,
  );

  final Fragment$SceneDetail$galleries$paths _instance;

  final TRes Function(Fragment$SceneDetail$galleries$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? cover = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$SceneDetail$galleries$paths(
          cover: cover == _undefined || cover == null
              ? _instance.cover
              : (cover as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$SceneDetail$galleries$paths<TRes>
    implements CopyWith$Fragment$SceneDetail$galleries$paths<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail$galleries$paths(this._res);

  TRes _res;

  call({String? cover, String? $__typename}) => _res;
}

class Fragment$SceneDetail$galleries$files
    implements Fragment$GalleryRef$files {
  Fragment$SceneDetail$galleries$files({
    required this.basename,
    this.$__typename = 'GalleryFile',
  });

  factory Fragment$SceneDetail$galleries$files.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$basename = json['basename'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneDetail$galleries$files(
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
    if (other is! Fragment$SceneDetail$galleries$files ||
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

extension UtilityExtension$Fragment$SceneDetail$galleries$files
    on Fragment$SceneDetail$galleries$files {
  CopyWith$Fragment$SceneDetail$galleries$files<
    Fragment$SceneDetail$galleries$files
  >
  get copyWith => CopyWith$Fragment$SceneDetail$galleries$files(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail$galleries$files<TRes> {
  factory CopyWith$Fragment$SceneDetail$galleries$files(
    Fragment$SceneDetail$galleries$files instance,
    TRes Function(Fragment$SceneDetail$galleries$files) then,
  ) = _CopyWithImpl$Fragment$SceneDetail$galleries$files;

  factory CopyWith$Fragment$SceneDetail$galleries$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail$galleries$files;

  TRes call({String? basename, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneDetail$galleries$files<TRes>
    implements CopyWith$Fragment$SceneDetail$galleries$files<TRes> {
  _CopyWithImpl$Fragment$SceneDetail$galleries$files(
    this._instance,
    this._then,
  );

  final Fragment$SceneDetail$galleries$files _instance;

  final TRes Function(Fragment$SceneDetail$galleries$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? basename = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SceneDetail$galleries$files(
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SceneDetail$galleries$files<TRes>
    implements CopyWith$Fragment$SceneDetail$galleries$files<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail$galleries$files(this._res);

  TRes _res;

  call({String? basename, String? $__typename}) => _res;
}

class Fragment$SceneDetail$galleries$folder
    implements Fragment$GalleryRef$folder {
  Fragment$SceneDetail$galleries$folder({
    required this.path,
    this.$__typename = 'Folder',
  });

  factory Fragment$SceneDetail$galleries$folder.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$SceneDetail$galleries$folder(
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
    if (other is! Fragment$SceneDetail$galleries$folder ||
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

extension UtilityExtension$Fragment$SceneDetail$galleries$folder
    on Fragment$SceneDetail$galleries$folder {
  CopyWith$Fragment$SceneDetail$galleries$folder<
    Fragment$SceneDetail$galleries$folder
  >
  get copyWith =>
      CopyWith$Fragment$SceneDetail$galleries$folder(this, (i) => i);
}

abstract class CopyWith$Fragment$SceneDetail$galleries$folder<TRes> {
  factory CopyWith$Fragment$SceneDetail$galleries$folder(
    Fragment$SceneDetail$galleries$folder instance,
    TRes Function(Fragment$SceneDetail$galleries$folder) then,
  ) = _CopyWithImpl$Fragment$SceneDetail$galleries$folder;

  factory CopyWith$Fragment$SceneDetail$galleries$folder.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SceneDetail$galleries$folder;

  TRes call({String? path, String? $__typename});
}

class _CopyWithImpl$Fragment$SceneDetail$galleries$folder<TRes>
    implements CopyWith$Fragment$SceneDetail$galleries$folder<TRes> {
  _CopyWithImpl$Fragment$SceneDetail$galleries$folder(
    this._instance,
    this._then,
  );

  final Fragment$SceneDetail$galleries$folder _instance;

  final TRes Function(Fragment$SceneDetail$galleries$folder) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$SceneDetail$galleries$folder(
          path: path == _undefined || path == null
              ? _instance.path
              : (path as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$SceneDetail$galleries$folder<TRes>
    implements CopyWith$Fragment$SceneDetail$galleries$folder<TRes> {
  _CopyWithStubImpl$Fragment$SceneDetail$galleries$folder(this._res);

  TRes _res;

  call({String? path, String? $__typename}) => _res;
}

class Variables$Query$FindScenesCards {
  factory Variables$Query$FindScenesCards({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
    List<String>? ids,
  }) => Variables$Query$FindScenesCards._({
    if (filter != null) r'filter': filter,
    if (scene_filter != null) r'scene_filter': scene_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$FindScenesCards._(this._$data);

  factory Variables$Query$FindScenesCards.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('scene_filter')) {
      final l$scene_filter = data['scene_filter'];
      result$data['scene_filter'] = l$scene_filter == null
          ? null
          : Input$SceneFilterType.fromJson(
              (l$scene_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$FindScenesCards._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$SceneFilterType? get scene_filter =>
      (_$data['scene_filter'] as Input$SceneFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('scene_filter')) {
      final l$scene_filter = scene_filter;
      result$data['scene_filter'] = l$scene_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindScenesCards<Variables$Query$FindScenesCards>
  get copyWith => CopyWith$Variables$Query$FindScenesCards(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindScenesCards ||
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
    final l$scene_filter = scene_filter;
    final lOther$scene_filter = other.scene_filter;
    if (_$data.containsKey('scene_filter') !=
        other._$data.containsKey('scene_filter')) {
      return false;
    }
    if (l$scene_filter != lOther$scene_filter) {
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
    final l$scene_filter = scene_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('scene_filter') ? l$scene_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindScenesCards<TRes> {
  factory CopyWith$Variables$Query$FindScenesCards(
    Variables$Query$FindScenesCards instance,
    TRes Function(Variables$Query$FindScenesCards) then,
  ) = _CopyWithImpl$Variables$Query$FindScenesCards;

  factory CopyWith$Variables$Query$FindScenesCards.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindScenesCards;

  TRes call({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$FindScenesCards<TRes>
    implements CopyWith$Variables$Query$FindScenesCards<TRes> {
  _CopyWithImpl$Variables$Query$FindScenesCards(this._instance, this._then);

  final Variables$Query$FindScenesCards _instance;

  final TRes Function(Variables$Query$FindScenesCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? scene_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$FindScenesCards._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (scene_filter != _undefined)
        'scene_filter': (scene_filter as Input$SceneFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindScenesCards<TRes>
    implements CopyWith$Variables$Query$FindScenesCards<TRes> {
  _CopyWithStubImpl$Variables$Query$FindScenesCards(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
    List<String>? ids,
  }) => _res;
}

class Query$FindScenesCards {
  Query$FindScenesCards({required this.findScenes, this.$__typename = 'Query'});

  factory Query$FindScenesCards.fromJson(Map<String, dynamic> json) {
    final l$findScenes = json['findScenes'];
    final l$$__typename = json['__typename'];
    return Query$FindScenesCards(
      findScenes: Query$FindScenesCards$findScenes.fromJson(
        (l$findScenes as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindScenesCards$findScenes findScenes;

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
    if (other is! Query$FindScenesCards || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$FindScenesCards on Query$FindScenesCards {
  CopyWith$Query$FindScenesCards<Query$FindScenesCards> get copyWith =>
      CopyWith$Query$FindScenesCards(this, (i) => i);
}

abstract class CopyWith$Query$FindScenesCards<TRes> {
  factory CopyWith$Query$FindScenesCards(
    Query$FindScenesCards instance,
    TRes Function(Query$FindScenesCards) then,
  ) = _CopyWithImpl$Query$FindScenesCards;

  factory CopyWith$Query$FindScenesCards.stub(TRes res) =
      _CopyWithStubImpl$Query$FindScenesCards;

  TRes call({
    Query$FindScenesCards$findScenes? findScenes,
    String? $__typename,
  });
  CopyWith$Query$FindScenesCards$findScenes<TRes> get findScenes;
}

class _CopyWithImpl$Query$FindScenesCards<TRes>
    implements CopyWith$Query$FindScenesCards<TRes> {
  _CopyWithImpl$Query$FindScenesCards(this._instance, this._then);

  final Query$FindScenesCards _instance;

  final TRes Function(Query$FindScenesCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindScenesCards(
      findScenes: findScenes == _undefined || findScenes == null
          ? _instance.findScenes
          : (findScenes as Query$FindScenesCards$findScenes),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindScenesCards$findScenes<TRes> get findScenes {
    final local$findScenes = _instance.findScenes;
    return CopyWith$Query$FindScenesCards$findScenes(
      local$findScenes,
      (e) => call(findScenes: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindScenesCards<TRes>
    implements CopyWith$Query$FindScenesCards<TRes> {
  _CopyWithStubImpl$Query$FindScenesCards(this._res);

  TRes _res;

  call({Query$FindScenesCards$findScenes? findScenes, String? $__typename}) =>
      _res;

  CopyWith$Query$FindScenesCards$findScenes<TRes> get findScenes =>
      CopyWith$Query$FindScenesCards$findScenes.stub(_res);
}

const documentNodeQueryFindScenesCards = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindScenesCards'),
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
          variable: VariableNode(name: NameNode(value: 'scene_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneFilterType'),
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
            name: NameNode(value: 'findScenes'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'scene_filter'),
                value: VariableNode(name: NameNode(value: 'scene_filter')),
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
                  name: NameNode(value: 'scenes'),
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
    fragmentDefinitionSceneCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionPerformerRef,
  ],
);
Query$FindScenesCards _parserFn$Query$FindScenesCards(
  Map<String, dynamic> data,
) => Query$FindScenesCards.fromJson(data);
typedef OnQueryComplete$Query$FindScenesCards = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindScenesCards?,
);

class Options$Query$FindScenesCards
    extends graphql.QueryOptions<Query$FindScenesCards> {
  Options$Query$FindScenesCards({
    String? operationName,
    Variables$Query$FindScenesCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindScenesCards? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindScenesCards? onComplete,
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
                 data == null ? null : _parserFn$Query$FindScenesCards(data),
               ),
         onError: onError,
         document: documentNodeQueryFindScenesCards,
         parserFn: _parserFn$Query$FindScenesCards,
       );

  final OnQueryComplete$Query$FindScenesCards? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindScenesCards
    extends graphql.WatchQueryOptions<Query$FindScenesCards> {
  WatchOptions$Query$FindScenesCards({
    String? operationName,
    Variables$Query$FindScenesCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindScenesCards? typedOptimisticResult,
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
         document: documentNodeQueryFindScenesCards,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindScenesCards,
       );
}

class FetchMoreOptions$Query$FindScenesCards extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindScenesCards({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindScenesCards? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindScenesCards,
       );
}

extension ClientExtension$Query$FindScenesCards on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindScenesCards>> query$FindScenesCards([
    Options$Query$FindScenesCards? options,
  ]) async => await this.query(options ?? Options$Query$FindScenesCards());

  graphql.ObservableQuery<Query$FindScenesCards> watchQuery$FindScenesCards([
    WatchOptions$Query$FindScenesCards? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindScenesCards());

  void writeQuery$FindScenesCards({
    required Query$FindScenesCards data,
    Variables$Query$FindScenesCards? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindScenesCards),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindScenesCards? readQuery$FindScenesCards({
    Variables$Query$FindScenesCards? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindScenesCards,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindScenesCards.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindScenesCards>
useQuery$FindScenesCards([Options$Query$FindScenesCards? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FindScenesCards());
graphql.ObservableQuery<Query$FindScenesCards> useWatchQuery$FindScenesCards([
  WatchOptions$Query$FindScenesCards? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindScenesCards(),
);

class Query$FindScenesCards$Widget
    extends graphql_flutter.Query<Query$FindScenesCards> {
  Query$FindScenesCards$Widget({
    widgets.Key? key,
    Options$Query$FindScenesCards? options,
    required graphql_flutter.QueryBuilder<Query$FindScenesCards> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindScenesCards(),
         builder: builder,
       );
}

class Query$FindScenesCards$findScenes {
  Query$FindScenesCards$findScenes({
    required this.scenes,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$FindScenesCards$findScenes.fromJson(Map<String, dynamic> json) {
    final l$scenes = json['scenes'];
    final l$$__typename = json['__typename'];
    return Query$FindScenesCards$findScenes(
      scenes: (l$scenes as List<dynamic>)
          .map((e) => Fragment$SceneCard.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$SceneCard> scenes;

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
    if (other is! Query$FindScenesCards$findScenes ||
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

extension UtilityExtension$Query$FindScenesCards$findScenes
    on Query$FindScenesCards$findScenes {
  CopyWith$Query$FindScenesCards$findScenes<Query$FindScenesCards$findScenes>
  get copyWith => CopyWith$Query$FindScenesCards$findScenes(this, (i) => i);
}

abstract class CopyWith$Query$FindScenesCards$findScenes<TRes> {
  factory CopyWith$Query$FindScenesCards$findScenes(
    Query$FindScenesCards$findScenes instance,
    TRes Function(Query$FindScenesCards$findScenes) then,
  ) = _CopyWithImpl$Query$FindScenesCards$findScenes;

  factory CopyWith$Query$FindScenesCards$findScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$FindScenesCards$findScenes;

  TRes call({List<Fragment$SceneCard>? scenes, String? $__typename});
  TRes scenes(
    Iterable<Fragment$SceneCard> Function(
      Iterable<CopyWith$Fragment$SceneCard<Fragment$SceneCard>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindScenesCards$findScenes<TRes>
    implements CopyWith$Query$FindScenesCards$findScenes<TRes> {
  _CopyWithImpl$Query$FindScenesCards$findScenes(this._instance, this._then);

  final Query$FindScenesCards$findScenes _instance;

  final TRes Function(Query$FindScenesCards$findScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? scenes = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindScenesCards$findScenes(
          scenes: scenes == _undefined || scenes == null
              ? _instance.scenes
              : (scenes as List<Fragment$SceneCard>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes scenes(
    Iterable<Fragment$SceneCard> Function(
      Iterable<CopyWith$Fragment$SceneCard<Fragment$SceneCard>>,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map((e) => CopyWith$Fragment$SceneCard(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindScenesCards$findScenes<TRes>
    implements CopyWith$Query$FindScenesCards$findScenes<TRes> {
  _CopyWithStubImpl$Query$FindScenesCards$findScenes(this._res);

  TRes _res;

  call({List<Fragment$SceneCard>? scenes, String? $__typename}) => _res;

  scenes(_fn) => _res;
}

class Variables$Query$CountScenes {
  factory Variables$Query$CountScenes({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
    List<String>? ids,
  }) => Variables$Query$CountScenes._({
    if (filter != null) r'filter': filter,
    if (scene_filter != null) r'scene_filter': scene_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$CountScenes._(this._$data);

  factory Variables$Query$CountScenes.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('scene_filter')) {
      final l$scene_filter = data['scene_filter'];
      result$data['scene_filter'] = l$scene_filter == null
          ? null
          : Input$SceneFilterType.fromJson(
              (l$scene_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$CountScenes._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$SceneFilterType? get scene_filter =>
      (_$data['scene_filter'] as Input$SceneFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('scene_filter')) {
      final l$scene_filter = scene_filter;
      result$data['scene_filter'] = l$scene_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$CountScenes<Variables$Query$CountScenes>
  get copyWith => CopyWith$Variables$Query$CountScenes(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$CountScenes ||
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
    final l$scene_filter = scene_filter;
    final lOther$scene_filter = other.scene_filter;
    if (_$data.containsKey('scene_filter') !=
        other._$data.containsKey('scene_filter')) {
      return false;
    }
    if (l$scene_filter != lOther$scene_filter) {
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
    final l$scene_filter = scene_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('scene_filter') ? l$scene_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$CountScenes<TRes> {
  factory CopyWith$Variables$Query$CountScenes(
    Variables$Query$CountScenes instance,
    TRes Function(Variables$Query$CountScenes) then,
  ) = _CopyWithImpl$Variables$Query$CountScenes;

  factory CopyWith$Variables$Query$CountScenes.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$CountScenes;

  TRes call({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$CountScenes<TRes>
    implements CopyWith$Variables$Query$CountScenes<TRes> {
  _CopyWithImpl$Variables$Query$CountScenes(this._instance, this._then);

  final Variables$Query$CountScenes _instance;

  final TRes Function(Variables$Query$CountScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? scene_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$CountScenes._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (scene_filter != _undefined)
        'scene_filter': (scene_filter as Input$SceneFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$CountScenes<TRes>
    implements CopyWith$Variables$Query$CountScenes<TRes> {
  _CopyWithStubImpl$Variables$Query$CountScenes(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
    List<String>? ids,
  }) => _res;
}

class Query$CountScenes {
  Query$CountScenes({required this.findScenes, this.$__typename = 'Query'});

  factory Query$CountScenes.fromJson(Map<String, dynamic> json) {
    final l$findScenes = json['findScenes'];
    final l$$__typename = json['__typename'];
    return Query$CountScenes(
      findScenes: Query$CountScenes$findScenes.fromJson(
        (l$findScenes as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$CountScenes$findScenes findScenes;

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
    if (other is! Query$CountScenes || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$CountScenes on Query$CountScenes {
  CopyWith$Query$CountScenes<Query$CountScenes> get copyWith =>
      CopyWith$Query$CountScenes(this, (i) => i);
}

abstract class CopyWith$Query$CountScenes<TRes> {
  factory CopyWith$Query$CountScenes(
    Query$CountScenes instance,
    TRes Function(Query$CountScenes) then,
  ) = _CopyWithImpl$Query$CountScenes;

  factory CopyWith$Query$CountScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$CountScenes;

  TRes call({Query$CountScenes$findScenes? findScenes, String? $__typename});
  CopyWith$Query$CountScenes$findScenes<TRes> get findScenes;
}

class _CopyWithImpl$Query$CountScenes<TRes>
    implements CopyWith$Query$CountScenes<TRes> {
  _CopyWithImpl$Query$CountScenes(this._instance, this._then);

  final Query$CountScenes _instance;

  final TRes Function(Query$CountScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$CountScenes(
      findScenes: findScenes == _undefined || findScenes == null
          ? _instance.findScenes
          : (findScenes as Query$CountScenes$findScenes),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$CountScenes$findScenes<TRes> get findScenes {
    final local$findScenes = _instance.findScenes;
    return CopyWith$Query$CountScenes$findScenes(
      local$findScenes,
      (e) => call(findScenes: e),
    );
  }
}

class _CopyWithStubImpl$Query$CountScenes<TRes>
    implements CopyWith$Query$CountScenes<TRes> {
  _CopyWithStubImpl$Query$CountScenes(this._res);

  TRes _res;

  call({Query$CountScenes$findScenes? findScenes, String? $__typename}) => _res;

  CopyWith$Query$CountScenes$findScenes<TRes> get findScenes =>
      CopyWith$Query$CountScenes$findScenes.stub(_res);
}

const documentNodeQueryCountScenes = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'CountScenes'),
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
          variable: VariableNode(name: NameNode(value: 'scene_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneFilterType'),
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
            name: NameNode(value: 'findScenes'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'scene_filter'),
                value: VariableNode(name: NameNode(value: 'scene_filter')),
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
                  name: NameNode(value: 'duration'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'filesize'),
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
Query$CountScenes _parserFn$Query$CountScenes(Map<String, dynamic> data) =>
    Query$CountScenes.fromJson(data);
typedef OnQueryComplete$Query$CountScenes = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$CountScenes?,
);

class Options$Query$CountScenes
    extends graphql.QueryOptions<Query$CountScenes> {
  Options$Query$CountScenes({
    String? operationName,
    Variables$Query$CountScenes? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountScenes? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$CountScenes? onComplete,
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
                 data == null ? null : _parserFn$Query$CountScenes(data),
               ),
         onError: onError,
         document: documentNodeQueryCountScenes,
         parserFn: _parserFn$Query$CountScenes,
       );

  final OnQueryComplete$Query$CountScenes? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$CountScenes
    extends graphql.WatchQueryOptions<Query$CountScenes> {
  WatchOptions$Query$CountScenes({
    String? operationName,
    Variables$Query$CountScenes? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountScenes? typedOptimisticResult,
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
         document: documentNodeQueryCountScenes,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$CountScenes,
       );
}

class FetchMoreOptions$Query$CountScenes extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$CountScenes({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$CountScenes? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryCountScenes,
       );
}

extension ClientExtension$Query$CountScenes on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$CountScenes>> query$CountScenes([
    Options$Query$CountScenes? options,
  ]) async => await this.query(options ?? Options$Query$CountScenes());

  graphql.ObservableQuery<Query$CountScenes> watchQuery$CountScenes([
    WatchOptions$Query$CountScenes? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$CountScenes());

  void writeQuery$CountScenes({
    required Query$CountScenes data,
    Variables$Query$CountScenes? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryCountScenes),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$CountScenes? readQuery$CountScenes({
    Variables$Query$CountScenes? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryCountScenes),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$CountScenes.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$CountScenes> useQuery$CountScenes([
  Options$Query$CountScenes? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$CountScenes());
graphql.ObservableQuery<Query$CountScenes> useWatchQuery$CountScenes([
  WatchOptions$Query$CountScenes? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$CountScenes());

class Query$CountScenes$Widget
    extends graphql_flutter.Query<Query$CountScenes> {
  Query$CountScenes$Widget({
    widgets.Key? key,
    Options$Query$CountScenes? options,
    required graphql_flutter.QueryBuilder<Query$CountScenes> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$CountScenes(),
         builder: builder,
       );
}

class Query$CountScenes$findScenes {
  Query$CountScenes$findScenes({
    required this.count,
    required this.duration,
    required this.filesize,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$CountScenes$findScenes.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$duration = json['duration'];
    final l$filesize = json['filesize'];
    final l$$__typename = json['__typename'];
    return Query$CountScenes$findScenes(
      count: (l$count as int),
      duration: (l$duration as num).toDouble(),
      filesize: (l$filesize as num).toDouble(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final double duration;

  final double filesize;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$duration = duration;
    _resultData['duration'] = l$duration;
    final l$filesize = filesize;
    _resultData['filesize'] = l$filesize;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$duration = duration;
    final l$filesize = filesize;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$duration, l$filesize, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$CountScenes$findScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
      return false;
    }
    final l$duration = duration;
    final lOther$duration = other.duration;
    if (l$duration != lOther$duration) {
      return false;
    }
    final l$filesize = filesize;
    final lOther$filesize = other.filesize;
    if (l$filesize != lOther$filesize) {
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

extension UtilityExtension$Query$CountScenes$findScenes
    on Query$CountScenes$findScenes {
  CopyWith$Query$CountScenes$findScenes<Query$CountScenes$findScenes>
  get copyWith => CopyWith$Query$CountScenes$findScenes(this, (i) => i);
}

abstract class CopyWith$Query$CountScenes$findScenes<TRes> {
  factory CopyWith$Query$CountScenes$findScenes(
    Query$CountScenes$findScenes instance,
    TRes Function(Query$CountScenes$findScenes) then,
  ) = _CopyWithImpl$Query$CountScenes$findScenes;

  factory CopyWith$Query$CountScenes$findScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$CountScenes$findScenes;

  TRes call({
    int? count,
    double? duration,
    double? filesize,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$CountScenes$findScenes<TRes>
    implements CopyWith$Query$CountScenes$findScenes<TRes> {
  _CopyWithImpl$Query$CountScenes$findScenes(this._instance, this._then);

  final Query$CountScenes$findScenes _instance;

  final TRes Function(Query$CountScenes$findScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? count = _undefined,
    Object? duration = _undefined,
    Object? filesize = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$CountScenes$findScenes(
      count: count == _undefined || count == null
          ? _instance.count
          : (count as int),
      duration: duration == _undefined || duration == null
          ? _instance.duration
          : (duration as double),
      filesize: filesize == _undefined || filesize == null
          ? _instance.filesize
          : (filesize as double),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$CountScenes$findScenes<TRes>
    implements CopyWith$Query$CountScenes$findScenes<TRes> {
  _CopyWithStubImpl$Query$CountScenes$findScenes(this._res);

  TRes _res;

  call({int? count, double? duration, double? filesize, String? $__typename}) =>
      _res;
}

class Variables$Query$FindSceneDetail {
  factory Variables$Query$FindSceneDetail({required String id}) =>
      Variables$Query$FindSceneDetail._({r'id': id});

  Variables$Query$FindSceneDetail._(this._$data);

  factory Variables$Query$FindSceneDetail.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$FindSceneDetail._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$FindSceneDetail<Variables$Query$FindSceneDetail>
  get copyWith => CopyWith$Variables$Query$FindSceneDetail(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindSceneDetail ||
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

abstract class CopyWith$Variables$Query$FindSceneDetail<TRes> {
  factory CopyWith$Variables$Query$FindSceneDetail(
    Variables$Query$FindSceneDetail instance,
    TRes Function(Variables$Query$FindSceneDetail) then,
  ) = _CopyWithImpl$Variables$Query$FindSceneDetail;

  factory CopyWith$Variables$Query$FindSceneDetail.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindSceneDetail;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$FindSceneDetail<TRes>
    implements CopyWith$Variables$Query$FindSceneDetail<TRes> {
  _CopyWithImpl$Variables$Query$FindSceneDetail(this._instance, this._then);

  final Variables$Query$FindSceneDetail _instance;

  final TRes Function(Variables$Query$FindSceneDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$FindSceneDetail._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindSceneDetail<TRes>
    implements CopyWith$Variables$Query$FindSceneDetail<TRes> {
  _CopyWithStubImpl$Variables$Query$FindSceneDetail(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$FindSceneDetail {
  Query$FindSceneDetail({this.findScene, this.$__typename = 'Query'});

  factory Query$FindSceneDetail.fromJson(Map<String, dynamic> json) {
    final l$findScene = json['findScene'];
    final l$$__typename = json['__typename'];
    return Query$FindSceneDetail(
      findScene: l$findScene == null
          ? null
          : Fragment$SceneDetail.fromJson(
              (l$findScene as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$SceneDetail? findScene;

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
    if (other is! Query$FindSceneDetail || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$FindSceneDetail on Query$FindSceneDetail {
  CopyWith$Query$FindSceneDetail<Query$FindSceneDetail> get copyWith =>
      CopyWith$Query$FindSceneDetail(this, (i) => i);
}

abstract class CopyWith$Query$FindSceneDetail<TRes> {
  factory CopyWith$Query$FindSceneDetail(
    Query$FindSceneDetail instance,
    TRes Function(Query$FindSceneDetail) then,
  ) = _CopyWithImpl$Query$FindSceneDetail;

  factory CopyWith$Query$FindSceneDetail.stub(TRes res) =
      _CopyWithStubImpl$Query$FindSceneDetail;

  TRes call({Fragment$SceneDetail? findScene, String? $__typename});
  CopyWith$Fragment$SceneDetail<TRes> get findScene;
}

class _CopyWithImpl$Query$FindSceneDetail<TRes>
    implements CopyWith$Query$FindSceneDetail<TRes> {
  _CopyWithImpl$Query$FindSceneDetail(this._instance, this._then);

  final Query$FindSceneDetail _instance;

  final TRes Function(Query$FindSceneDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScene = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindSceneDetail(
      findScene: findScene == _undefined
          ? _instance.findScene
          : (findScene as Fragment$SceneDetail?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SceneDetail<TRes> get findScene {
    final local$findScene = _instance.findScene;
    return local$findScene == null
        ? CopyWith$Fragment$SceneDetail.stub(_then(_instance))
        : CopyWith$Fragment$SceneDetail(
            local$findScene,
            (e) => call(findScene: e),
          );
  }
}

class _CopyWithStubImpl$Query$FindSceneDetail<TRes>
    implements CopyWith$Query$FindSceneDetail<TRes> {
  _CopyWithStubImpl$Query$FindSceneDetail(this._res);

  TRes _res;

  call({Fragment$SceneDetail? findScene, String? $__typename}) => _res;

  CopyWith$Fragment$SceneDetail<TRes> get findScene =>
      CopyWith$Fragment$SceneDetail.stub(_res);
}

const documentNodeQueryFindSceneDetail = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindSceneDetail'),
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
                  name: NameNode(value: 'SceneDetail'),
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
    fragmentDefinitionSceneDetail,
    fragmentDefinitionSceneCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionPerformerRef,
    fragmentDefinitionVideoFileFields,
    fragmentDefinitionFolderFields,
    fragmentDefinitionSceneMarkerFields,
    fragmentDefinitionTagRef,
    fragmentDefinitionGalleryRef,
    fragmentDefinitionGroupRef,
    fragmentDefinitionStashIdFields,
  ],
);
Query$FindSceneDetail _parserFn$Query$FindSceneDetail(
  Map<String, dynamic> data,
) => Query$FindSceneDetail.fromJson(data);
typedef OnQueryComplete$Query$FindSceneDetail = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindSceneDetail?,
);

class Options$Query$FindSceneDetail
    extends graphql.QueryOptions<Query$FindSceneDetail> {
  Options$Query$FindSceneDetail({
    String? operationName,
    required Variables$Query$FindSceneDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindSceneDetail? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindSceneDetail? onComplete,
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
                 data == null ? null : _parserFn$Query$FindSceneDetail(data),
               ),
         onError: onError,
         document: documentNodeQueryFindSceneDetail,
         parserFn: _parserFn$Query$FindSceneDetail,
       );

  final OnQueryComplete$Query$FindSceneDetail? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindSceneDetail
    extends graphql.WatchQueryOptions<Query$FindSceneDetail> {
  WatchOptions$Query$FindSceneDetail({
    String? operationName,
    required Variables$Query$FindSceneDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindSceneDetail? typedOptimisticResult,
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
         document: documentNodeQueryFindSceneDetail,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindSceneDetail,
       );
}

class FetchMoreOptions$Query$FindSceneDetail extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindSceneDetail({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FindSceneDetail variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFindSceneDetail,
       );
}

extension ClientExtension$Query$FindSceneDetail on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindSceneDetail>> query$FindSceneDetail(
    Options$Query$FindSceneDetail options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$FindSceneDetail> watchQuery$FindSceneDetail(
    WatchOptions$Query$FindSceneDetail options,
  ) => this.watchQuery(options);

  void writeQuery$FindSceneDetail({
    required Query$FindSceneDetail data,
    required Variables$Query$FindSceneDetail variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindSceneDetail),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindSceneDetail? readQuery$FindSceneDetail({
    required Variables$Query$FindSceneDetail variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindSceneDetail,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindSceneDetail.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindSceneDetail> useQuery$FindSceneDetail(
  Options$Query$FindSceneDetail options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$FindSceneDetail> useWatchQuery$FindSceneDetail(
  WatchOptions$Query$FindSceneDetail options,
) => graphql_flutter.useWatchQuery(options);

class Query$FindSceneDetail$Widget
    extends graphql_flutter.Query<Query$FindSceneDetail> {
  Query$FindSceneDetail$Widget({
    widgets.Key? key,
    required Options$Query$FindSceneDetail options,
    required graphql_flutter.QueryBuilder<Query$FindSceneDetail> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$SceneWall {
  factory Variables$Query$SceneWall({String? q}) =>
      Variables$Query$SceneWall._({if (q != null) r'q': q});

  Variables$Query$SceneWall._(this._$data);

  factory Variables$Query$SceneWall.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('q')) {
      final l$q = data['q'];
      result$data['q'] = (l$q as String?);
    }
    return Variables$Query$SceneWall._(result$data);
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

  CopyWith$Variables$Query$SceneWall<Variables$Query$SceneWall> get copyWith =>
      CopyWith$Variables$Query$SceneWall(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$SceneWall ||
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

abstract class CopyWith$Variables$Query$SceneWall<TRes> {
  factory CopyWith$Variables$Query$SceneWall(
    Variables$Query$SceneWall instance,
    TRes Function(Variables$Query$SceneWall) then,
  ) = _CopyWithImpl$Variables$Query$SceneWall;

  factory CopyWith$Variables$Query$SceneWall.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$SceneWall;

  TRes call({String? q});
}

class _CopyWithImpl$Variables$Query$SceneWall<TRes>
    implements CopyWith$Variables$Query$SceneWall<TRes> {
  _CopyWithImpl$Variables$Query$SceneWall(this._instance, this._then);

  final Variables$Query$SceneWall _instance;

  final TRes Function(Variables$Query$SceneWall) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? q = _undefined}) => _then(
    Variables$Query$SceneWall._({
      ..._instance._$data,
      if (q != _undefined) 'q': (q as String?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$SceneWall<TRes>
    implements CopyWith$Variables$Query$SceneWall<TRes> {
  _CopyWithStubImpl$Variables$Query$SceneWall(this._res);

  TRes _res;

  call({String? q}) => _res;
}

class Query$SceneWall {
  Query$SceneWall({required this.sceneWall, this.$__typename = 'Query'});

  factory Query$SceneWall.fromJson(Map<String, dynamic> json) {
    final l$sceneWall = json['sceneWall'];
    final l$$__typename = json['__typename'];
    return Query$SceneWall(
      sceneWall: (l$sceneWall as List<dynamic>)
          .map((e) => Fragment$SceneCard.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$SceneCard> sceneWall;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneWall = sceneWall;
    _resultData['sceneWall'] = l$sceneWall.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneWall = sceneWall;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$sceneWall.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SceneWall || runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneWall = sceneWall;
    final lOther$sceneWall = other.sceneWall;
    if (l$sceneWall.length != lOther$sceneWall.length) {
      return false;
    }
    for (int i = 0; i < l$sceneWall.length; i++) {
      final l$sceneWall$entry = l$sceneWall[i];
      final lOther$sceneWall$entry = lOther$sceneWall[i];
      if (l$sceneWall$entry != lOther$sceneWall$entry) {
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

extension UtilityExtension$Query$SceneWall on Query$SceneWall {
  CopyWith$Query$SceneWall<Query$SceneWall> get copyWith =>
      CopyWith$Query$SceneWall(this, (i) => i);
}

abstract class CopyWith$Query$SceneWall<TRes> {
  factory CopyWith$Query$SceneWall(
    Query$SceneWall instance,
    TRes Function(Query$SceneWall) then,
  ) = _CopyWithImpl$Query$SceneWall;

  factory CopyWith$Query$SceneWall.stub(TRes res) =
      _CopyWithStubImpl$Query$SceneWall;

  TRes call({List<Fragment$SceneCard>? sceneWall, String? $__typename});
  TRes sceneWall(
    Iterable<Fragment$SceneCard> Function(
      Iterable<CopyWith$Fragment$SceneCard<Fragment$SceneCard>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$SceneWall<TRes>
    implements CopyWith$Query$SceneWall<TRes> {
  _CopyWithImpl$Query$SceneWall(this._instance, this._then);

  final Query$SceneWall _instance;

  final TRes Function(Query$SceneWall) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneWall = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SceneWall(
      sceneWall: sceneWall == _undefined || sceneWall == null
          ? _instance.sceneWall
          : (sceneWall as List<Fragment$SceneCard>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes sceneWall(
    Iterable<Fragment$SceneCard> Function(
      Iterable<CopyWith$Fragment$SceneCard<Fragment$SceneCard>>,
    )
    _fn,
  ) => call(
    sceneWall: _fn(
      _instance.sceneWall.map((e) => CopyWith$Fragment$SceneCard(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$SceneWall<TRes>
    implements CopyWith$Query$SceneWall<TRes> {
  _CopyWithStubImpl$Query$SceneWall(this._res);

  TRes _res;

  call({List<Fragment$SceneCard>? sceneWall, String? $__typename}) => _res;

  sceneWall(_fn) => _res;
}

const documentNodeQuerySceneWall = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'SceneWall'),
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
            name: NameNode(value: 'sceneWall'),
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
    ),
    fragmentDefinitionSceneCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionPerformerRef,
  ],
);
Query$SceneWall _parserFn$Query$SceneWall(Map<String, dynamic> data) =>
    Query$SceneWall.fromJson(data);
typedef OnQueryComplete$Query$SceneWall = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$SceneWall?,
);

class Options$Query$SceneWall extends graphql.QueryOptions<Query$SceneWall> {
  Options$Query$SceneWall({
    String? operationName,
    Variables$Query$SceneWall? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SceneWall? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$SceneWall? onComplete,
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
                 data == null ? null : _parserFn$Query$SceneWall(data),
               ),
         onError: onError,
         document: documentNodeQuerySceneWall,
         parserFn: _parserFn$Query$SceneWall,
       );

  final OnQueryComplete$Query$SceneWall? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$SceneWall
    extends graphql.WatchQueryOptions<Query$SceneWall> {
  WatchOptions$Query$SceneWall({
    String? operationName,
    Variables$Query$SceneWall? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SceneWall? typedOptimisticResult,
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
         document: documentNodeQuerySceneWall,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$SceneWall,
       );
}

class FetchMoreOptions$Query$SceneWall extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$SceneWall({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$SceneWall? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQuerySceneWall,
       );
}

extension ClientExtension$Query$SceneWall on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$SceneWall>> query$SceneWall([
    Options$Query$SceneWall? options,
  ]) async => await this.query(options ?? Options$Query$SceneWall());

  graphql.ObservableQuery<Query$SceneWall> watchQuery$SceneWall([
    WatchOptions$Query$SceneWall? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$SceneWall());

  void writeQuery$SceneWall({
    required Query$SceneWall data,
    Variables$Query$SceneWall? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQuerySceneWall),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$SceneWall? readQuery$SceneWall({
    Variables$Query$SceneWall? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQuerySceneWall),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$SceneWall.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$SceneWall> useQuery$SceneWall([
  Options$Query$SceneWall? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$SceneWall());
graphql.ObservableQuery<Query$SceneWall> useWatchQuery$SceneWall([
  WatchOptions$Query$SceneWall? options,
]) => graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$SceneWall());

class Query$SceneWall$Widget extends graphql_flutter.Query<Query$SceneWall> {
  Query$SceneWall$Widget({
    widgets.Key? key,
    Options$Query$SceneWall? options,
    required graphql_flutter.QueryBuilder<Query$SceneWall> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$SceneWall(),
         builder: builder,
       );
}

class Variables$Mutation$SceneUpdateRating {
  factory Variables$Mutation$SceneUpdateRating({
    required String id,
    int? rating100,
  }) => Variables$Mutation$SceneUpdateRating._({
    r'id': id,
    if (rating100 != null) r'rating100': rating100,
  });

  Variables$Mutation$SceneUpdateRating._(this._$data);

  factory Variables$Mutation$SceneUpdateRating.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    if (data.containsKey('rating100')) {
      final l$rating100 = data['rating100'];
      result$data['rating100'] = (l$rating100 as int?);
    }
    return Variables$Mutation$SceneUpdateRating._(result$data);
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

  CopyWith$Variables$Mutation$SceneUpdateRating<
    Variables$Mutation$SceneUpdateRating
  >
  get copyWith => CopyWith$Variables$Mutation$SceneUpdateRating(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SceneUpdateRating ||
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

abstract class CopyWith$Variables$Mutation$SceneUpdateRating<TRes> {
  factory CopyWith$Variables$Mutation$SceneUpdateRating(
    Variables$Mutation$SceneUpdateRating instance,
    TRes Function(Variables$Mutation$SceneUpdateRating) then,
  ) = _CopyWithImpl$Variables$Mutation$SceneUpdateRating;

  factory CopyWith$Variables$Mutation$SceneUpdateRating.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$SceneUpdateRating;

  TRes call({String? id, int? rating100});
}

class _CopyWithImpl$Variables$Mutation$SceneUpdateRating<TRes>
    implements CopyWith$Variables$Mutation$SceneUpdateRating<TRes> {
  _CopyWithImpl$Variables$Mutation$SceneUpdateRating(
    this._instance,
    this._then,
  );

  final Variables$Mutation$SceneUpdateRating _instance;

  final TRes Function(Variables$Mutation$SceneUpdateRating) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? rating100 = _undefined}) => _then(
    Variables$Mutation$SceneUpdateRating._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
      if (rating100 != _undefined) 'rating100': (rating100 as int?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SceneUpdateRating<TRes>
    implements CopyWith$Variables$Mutation$SceneUpdateRating<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SceneUpdateRating(this._res);

  TRes _res;

  call({String? id, int? rating100}) => _res;
}

class Mutation$SceneUpdateRating {
  Mutation$SceneUpdateRating({this.sceneUpdate, this.$__typename = 'Mutation'});

  factory Mutation$SceneUpdateRating.fromJson(Map<String, dynamic> json) {
    final l$sceneUpdate = json['sceneUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$SceneUpdateRating(
      sceneUpdate: l$sceneUpdate == null
          ? null
          : Mutation$SceneUpdateRating$sceneUpdate.fromJson(
              (l$sceneUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$SceneUpdateRating$sceneUpdate? sceneUpdate;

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
    if (other is! Mutation$SceneUpdateRating ||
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

extension UtilityExtension$Mutation$SceneUpdateRating
    on Mutation$SceneUpdateRating {
  CopyWith$Mutation$SceneUpdateRating<Mutation$SceneUpdateRating>
  get copyWith => CopyWith$Mutation$SceneUpdateRating(this, (i) => i);
}

abstract class CopyWith$Mutation$SceneUpdateRating<TRes> {
  factory CopyWith$Mutation$SceneUpdateRating(
    Mutation$SceneUpdateRating instance,
    TRes Function(Mutation$SceneUpdateRating) then,
  ) = _CopyWithImpl$Mutation$SceneUpdateRating;

  factory CopyWith$Mutation$SceneUpdateRating.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SceneUpdateRating;

  TRes call({
    Mutation$SceneUpdateRating$sceneUpdate? sceneUpdate,
    String? $__typename,
  });
  CopyWith$Mutation$SceneUpdateRating$sceneUpdate<TRes> get sceneUpdate;
}

class _CopyWithImpl$Mutation$SceneUpdateRating<TRes>
    implements CopyWith$Mutation$SceneUpdateRating<TRes> {
  _CopyWithImpl$Mutation$SceneUpdateRating(this._instance, this._then);

  final Mutation$SceneUpdateRating _instance;

  final TRes Function(Mutation$SceneUpdateRating) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SceneUpdateRating(
      sceneUpdate: sceneUpdate == _undefined
          ? _instance.sceneUpdate
          : (sceneUpdate as Mutation$SceneUpdateRating$sceneUpdate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$SceneUpdateRating$sceneUpdate<TRes> get sceneUpdate {
    final local$sceneUpdate = _instance.sceneUpdate;
    return local$sceneUpdate == null
        ? CopyWith$Mutation$SceneUpdateRating$sceneUpdate.stub(_then(_instance))
        : CopyWith$Mutation$SceneUpdateRating$sceneUpdate(
            local$sceneUpdate,
            (e) => call(sceneUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$SceneUpdateRating<TRes>
    implements CopyWith$Mutation$SceneUpdateRating<TRes> {
  _CopyWithStubImpl$Mutation$SceneUpdateRating(this._res);

  TRes _res;

  call({
    Mutation$SceneUpdateRating$sceneUpdate? sceneUpdate,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$SceneUpdateRating$sceneUpdate<TRes> get sceneUpdate =>
      CopyWith$Mutation$SceneUpdateRating$sceneUpdate.stub(_res);
}

const documentNodeMutationSceneUpdateRating = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SceneUpdateRating'),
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
            name: NameNode(value: 'sceneUpdate'),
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
Mutation$SceneUpdateRating _parserFn$Mutation$SceneUpdateRating(
  Map<String, dynamic> data,
) => Mutation$SceneUpdateRating.fromJson(data);
typedef OnMutationCompleted$Mutation$SceneUpdateRating =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$SceneUpdateRating?);

class Options$Mutation$SceneUpdateRating
    extends graphql.MutationOptions<Mutation$SceneUpdateRating> {
  Options$Mutation$SceneUpdateRating({
    String? operationName,
    required Variables$Mutation$SceneUpdateRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneUpdateRating? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneUpdateRating? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneUpdateRating>? update,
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
                     : _parserFn$Mutation$SceneUpdateRating(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneUpdateRating,
         parserFn: _parserFn$Mutation$SceneUpdateRating,
       );

  final OnMutationCompleted$Mutation$SceneUpdateRating? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SceneUpdateRating
    extends graphql.WatchQueryOptions<Mutation$SceneUpdateRating> {
  WatchOptions$Mutation$SceneUpdateRating({
    String? operationName,
    required Variables$Mutation$SceneUpdateRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneUpdateRating? typedOptimisticResult,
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
         document: documentNodeMutationSceneUpdateRating,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SceneUpdateRating,
       );
}

extension ClientExtension$Mutation$SceneUpdateRating on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SceneUpdateRating>>
  mutate$SceneUpdateRating(Options$Mutation$SceneUpdateRating options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$SceneUpdateRating>
  watchMutation$SceneUpdateRating(
    WatchOptions$Mutation$SceneUpdateRating options,
  ) => this.watchMutation(options);
}

class Mutation$SceneUpdateRating$HookResult {
  Mutation$SceneUpdateRating$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SceneUpdateRating runMutation;

  final graphql.QueryResult<Mutation$SceneUpdateRating> result;
}

Mutation$SceneUpdateRating$HookResult useMutation$SceneUpdateRating([
  WidgetOptions$Mutation$SceneUpdateRating? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SceneUpdateRating(),
  );
  return Mutation$SceneUpdateRating$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SceneUpdateRating>
useWatchMutation$SceneUpdateRating(
  WatchOptions$Mutation$SceneUpdateRating options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SceneUpdateRating
    extends graphql.MutationOptions<Mutation$SceneUpdateRating> {
  WidgetOptions$Mutation$SceneUpdateRating({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneUpdateRating? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneUpdateRating? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneUpdateRating>? update,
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
                     : _parserFn$Mutation$SceneUpdateRating(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneUpdateRating,
         parserFn: _parserFn$Mutation$SceneUpdateRating,
       );

  final OnMutationCompleted$Mutation$SceneUpdateRating? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SceneUpdateRating =
    graphql.MultiSourceResult<Mutation$SceneUpdateRating> Function(
      Variables$Mutation$SceneUpdateRating, {
      Object? optimisticResult,
      Mutation$SceneUpdateRating? typedOptimisticResult,
    });
typedef Builder$Mutation$SceneUpdateRating = widgets.Widget Function(
  RunMutation$Mutation$SceneUpdateRating,
  graphql.QueryResult<Mutation$SceneUpdateRating>?,
);

class Mutation$SceneUpdateRating$Widget
    extends graphql_flutter.Mutation<Mutation$SceneUpdateRating> {
  Mutation$SceneUpdateRating$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SceneUpdateRating? options,
    required Builder$Mutation$SceneUpdateRating builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$SceneUpdateRating(),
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

class Mutation$SceneUpdateRating$sceneUpdate {
  Mutation$SceneUpdateRating$sceneUpdate({
    required this.id,
    this.rating100,
    this.$__typename = 'Scene',
  });

  factory Mutation$SceneUpdateRating$sceneUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$rating100 = json['rating100'];
    final l$$__typename = json['__typename'];
    return Mutation$SceneUpdateRating$sceneUpdate(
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
    if (other is! Mutation$SceneUpdateRating$sceneUpdate ||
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

extension UtilityExtension$Mutation$SceneUpdateRating$sceneUpdate
    on Mutation$SceneUpdateRating$sceneUpdate {
  CopyWith$Mutation$SceneUpdateRating$sceneUpdate<
    Mutation$SceneUpdateRating$sceneUpdate
  >
  get copyWith =>
      CopyWith$Mutation$SceneUpdateRating$sceneUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$SceneUpdateRating$sceneUpdate<TRes> {
  factory CopyWith$Mutation$SceneUpdateRating$sceneUpdate(
    Mutation$SceneUpdateRating$sceneUpdate instance,
    TRes Function(Mutation$SceneUpdateRating$sceneUpdate) then,
  ) = _CopyWithImpl$Mutation$SceneUpdateRating$sceneUpdate;

  factory CopyWith$Mutation$SceneUpdateRating$sceneUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SceneUpdateRating$sceneUpdate;

  TRes call({String? id, int? rating100, String? $__typename});
}

class _CopyWithImpl$Mutation$SceneUpdateRating$sceneUpdate<TRes>
    implements CopyWith$Mutation$SceneUpdateRating$sceneUpdate<TRes> {
  _CopyWithImpl$Mutation$SceneUpdateRating$sceneUpdate(
    this._instance,
    this._then,
  );

  final Mutation$SceneUpdateRating$sceneUpdate _instance;

  final TRes Function(Mutation$SceneUpdateRating$sceneUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? rating100 = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SceneUpdateRating$sceneUpdate(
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

class _CopyWithStubImpl$Mutation$SceneUpdateRating$sceneUpdate<TRes>
    implements CopyWith$Mutation$SceneUpdateRating$sceneUpdate<TRes> {
  _CopyWithStubImpl$Mutation$SceneUpdateRating$sceneUpdate(this._res);

  TRes _res;

  call({String? id, int? rating100, String? $__typename}) => _res;
}

class Variables$Mutation$SceneSaveActivity {
  factory Variables$Mutation$SceneSaveActivity({
    required String id,
    double? resume_time,
    double? playDuration,
  }) => Variables$Mutation$SceneSaveActivity._({
    r'id': id,
    if (resume_time != null) r'resume_time': resume_time,
    if (playDuration != null) r'playDuration': playDuration,
  });

  Variables$Mutation$SceneSaveActivity._(this._$data);

  factory Variables$Mutation$SceneSaveActivity.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    if (data.containsKey('resume_time')) {
      final l$resume_time = data['resume_time'];
      result$data['resume_time'] = (l$resume_time as num?)?.toDouble();
    }
    if (data.containsKey('playDuration')) {
      final l$playDuration = data['playDuration'];
      result$data['playDuration'] = (l$playDuration as num?)?.toDouble();
    }
    return Variables$Mutation$SceneSaveActivity._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  double? get resume_time => (_$data['resume_time'] as double?);

  double? get playDuration => (_$data['playDuration'] as double?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    if (_$data.containsKey('resume_time')) {
      final l$resume_time = resume_time;
      result$data['resume_time'] = l$resume_time;
    }
    if (_$data.containsKey('playDuration')) {
      final l$playDuration = playDuration;
      result$data['playDuration'] = l$playDuration;
    }
    return result$data;
  }

  CopyWith$Variables$Mutation$SceneSaveActivity<
    Variables$Mutation$SceneSaveActivity
  >
  get copyWith => CopyWith$Variables$Mutation$SceneSaveActivity(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SceneSaveActivity ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$resume_time = resume_time;
    final lOther$resume_time = other.resume_time;
    if (_$data.containsKey('resume_time') !=
        other._$data.containsKey('resume_time')) {
      return false;
    }
    if (l$resume_time != lOther$resume_time) {
      return false;
    }
    final l$playDuration = playDuration;
    final lOther$playDuration = other.playDuration;
    if (_$data.containsKey('playDuration') !=
        other._$data.containsKey('playDuration')) {
      return false;
    }
    if (l$playDuration != lOther$playDuration) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$resume_time = resume_time;
    final l$playDuration = playDuration;
    return Object.hashAll([
      l$id,
      _$data.containsKey('resume_time') ? l$resume_time : const {},
      _$data.containsKey('playDuration') ? l$playDuration : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Mutation$SceneSaveActivity<TRes> {
  factory CopyWith$Variables$Mutation$SceneSaveActivity(
    Variables$Mutation$SceneSaveActivity instance,
    TRes Function(Variables$Mutation$SceneSaveActivity) then,
  ) = _CopyWithImpl$Variables$Mutation$SceneSaveActivity;

  factory CopyWith$Variables$Mutation$SceneSaveActivity.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$SceneSaveActivity;

  TRes call({String? id, double? resume_time, double? playDuration});
}

class _CopyWithImpl$Variables$Mutation$SceneSaveActivity<TRes>
    implements CopyWith$Variables$Mutation$SceneSaveActivity<TRes> {
  _CopyWithImpl$Variables$Mutation$SceneSaveActivity(
    this._instance,
    this._then,
  );

  final Variables$Mutation$SceneSaveActivity _instance;

  final TRes Function(Variables$Mutation$SceneSaveActivity) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? resume_time = _undefined,
    Object? playDuration = _undefined,
  }) => _then(
    Variables$Mutation$SceneSaveActivity._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
      if (resume_time != _undefined) 'resume_time': (resume_time as double?),
      if (playDuration != _undefined) 'playDuration': (playDuration as double?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SceneSaveActivity<TRes>
    implements CopyWith$Variables$Mutation$SceneSaveActivity<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SceneSaveActivity(this._res);

  TRes _res;

  call({String? id, double? resume_time, double? playDuration}) => _res;
}

class Mutation$SceneSaveActivity {
  Mutation$SceneSaveActivity({
    required this.sceneSaveActivity,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SceneSaveActivity.fromJson(Map<String, dynamic> json) {
    final l$sceneSaveActivity = json['sceneSaveActivity'];
    final l$$__typename = json['__typename'];
    return Mutation$SceneSaveActivity(
      sceneSaveActivity: (l$sceneSaveActivity as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool sceneSaveActivity;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneSaveActivity = sceneSaveActivity;
    _resultData['sceneSaveActivity'] = l$sceneSaveActivity;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneSaveActivity = sceneSaveActivity;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneSaveActivity, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SceneSaveActivity ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneSaveActivity = sceneSaveActivity;
    final lOther$sceneSaveActivity = other.sceneSaveActivity;
    if (l$sceneSaveActivity != lOther$sceneSaveActivity) {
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

extension UtilityExtension$Mutation$SceneSaveActivity
    on Mutation$SceneSaveActivity {
  CopyWith$Mutation$SceneSaveActivity<Mutation$SceneSaveActivity>
  get copyWith => CopyWith$Mutation$SceneSaveActivity(this, (i) => i);
}

abstract class CopyWith$Mutation$SceneSaveActivity<TRes> {
  factory CopyWith$Mutation$SceneSaveActivity(
    Mutation$SceneSaveActivity instance,
    TRes Function(Mutation$SceneSaveActivity) then,
  ) = _CopyWithImpl$Mutation$SceneSaveActivity;

  factory CopyWith$Mutation$SceneSaveActivity.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SceneSaveActivity;

  TRes call({bool? sceneSaveActivity, String? $__typename});
}

class _CopyWithImpl$Mutation$SceneSaveActivity<TRes>
    implements CopyWith$Mutation$SceneSaveActivity<TRes> {
  _CopyWithImpl$Mutation$SceneSaveActivity(this._instance, this._then);

  final Mutation$SceneSaveActivity _instance;

  final TRes Function(Mutation$SceneSaveActivity) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneSaveActivity = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SceneSaveActivity(
      sceneSaveActivity:
          sceneSaveActivity == _undefined || sceneSaveActivity == null
          ? _instance.sceneSaveActivity
          : (sceneSaveActivity as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$SceneSaveActivity<TRes>
    implements CopyWith$Mutation$SceneSaveActivity<TRes> {
  _CopyWithStubImpl$Mutation$SceneSaveActivity(this._res);

  TRes _res;

  call({bool? sceneSaveActivity, String? $__typename}) => _res;
}

const documentNodeMutationSceneSaveActivity = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SceneSaveActivity'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'resume_time')),
          type: NamedTypeNode(name: NameNode(value: 'Float'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'playDuration')),
          type: NamedTypeNode(name: NameNode(value: 'Float'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'sceneSaveActivity'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'id'),
                value: VariableNode(name: NameNode(value: 'id')),
              ),
              ArgumentNode(
                name: NameNode(value: 'resume_time'),
                value: VariableNode(name: NameNode(value: 'resume_time')),
              ),
              ArgumentNode(
                name: NameNode(value: 'playDuration'),
                value: VariableNode(name: NameNode(value: 'playDuration')),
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
Mutation$SceneSaveActivity _parserFn$Mutation$SceneSaveActivity(
  Map<String, dynamic> data,
) => Mutation$SceneSaveActivity.fromJson(data);
typedef OnMutationCompleted$Mutation$SceneSaveActivity =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$SceneSaveActivity?);

class Options$Mutation$SceneSaveActivity
    extends graphql.MutationOptions<Mutation$SceneSaveActivity> {
  Options$Mutation$SceneSaveActivity({
    String? operationName,
    required Variables$Mutation$SceneSaveActivity variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneSaveActivity? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneSaveActivity? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneSaveActivity>? update,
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
                     : _parserFn$Mutation$SceneSaveActivity(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneSaveActivity,
         parserFn: _parserFn$Mutation$SceneSaveActivity,
       );

  final OnMutationCompleted$Mutation$SceneSaveActivity? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SceneSaveActivity
    extends graphql.WatchQueryOptions<Mutation$SceneSaveActivity> {
  WatchOptions$Mutation$SceneSaveActivity({
    String? operationName,
    required Variables$Mutation$SceneSaveActivity variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneSaveActivity? typedOptimisticResult,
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
         document: documentNodeMutationSceneSaveActivity,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SceneSaveActivity,
       );
}

extension ClientExtension$Mutation$SceneSaveActivity on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SceneSaveActivity>>
  mutate$SceneSaveActivity(Options$Mutation$SceneSaveActivity options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$SceneSaveActivity>
  watchMutation$SceneSaveActivity(
    WatchOptions$Mutation$SceneSaveActivity options,
  ) => this.watchMutation(options);
}

class Mutation$SceneSaveActivity$HookResult {
  Mutation$SceneSaveActivity$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SceneSaveActivity runMutation;

  final graphql.QueryResult<Mutation$SceneSaveActivity> result;
}

Mutation$SceneSaveActivity$HookResult useMutation$SceneSaveActivity([
  WidgetOptions$Mutation$SceneSaveActivity? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SceneSaveActivity(),
  );
  return Mutation$SceneSaveActivity$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SceneSaveActivity>
useWatchMutation$SceneSaveActivity(
  WatchOptions$Mutation$SceneSaveActivity options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SceneSaveActivity
    extends graphql.MutationOptions<Mutation$SceneSaveActivity> {
  WidgetOptions$Mutation$SceneSaveActivity({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneSaveActivity? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneSaveActivity? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneSaveActivity>? update,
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
                     : _parserFn$Mutation$SceneSaveActivity(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneSaveActivity,
         parserFn: _parserFn$Mutation$SceneSaveActivity,
       );

  final OnMutationCompleted$Mutation$SceneSaveActivity? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SceneSaveActivity =
    graphql.MultiSourceResult<Mutation$SceneSaveActivity> Function(
      Variables$Mutation$SceneSaveActivity, {
      Object? optimisticResult,
      Mutation$SceneSaveActivity? typedOptimisticResult,
    });
typedef Builder$Mutation$SceneSaveActivity = widgets.Widget Function(
  RunMutation$Mutation$SceneSaveActivity,
  graphql.QueryResult<Mutation$SceneSaveActivity>?,
);

class Mutation$SceneSaveActivity$Widget
    extends graphql_flutter.Mutation<Mutation$SceneSaveActivity> {
  Mutation$SceneSaveActivity$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SceneSaveActivity? options,
    required Builder$Mutation$SceneSaveActivity builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$SceneSaveActivity(),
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

class Variables$Mutation$SceneAddPlay {
  factory Variables$Mutation$SceneAddPlay({required String id}) =>
      Variables$Mutation$SceneAddPlay._({r'id': id});

  Variables$Mutation$SceneAddPlay._(this._$data);

  factory Variables$Mutation$SceneAddPlay.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Mutation$SceneAddPlay._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Mutation$SceneAddPlay<Variables$Mutation$SceneAddPlay>
  get copyWith => CopyWith$Variables$Mutation$SceneAddPlay(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SceneAddPlay ||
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

abstract class CopyWith$Variables$Mutation$SceneAddPlay<TRes> {
  factory CopyWith$Variables$Mutation$SceneAddPlay(
    Variables$Mutation$SceneAddPlay instance,
    TRes Function(Variables$Mutation$SceneAddPlay) then,
  ) = _CopyWithImpl$Variables$Mutation$SceneAddPlay;

  factory CopyWith$Variables$Mutation$SceneAddPlay.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$SceneAddPlay;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Mutation$SceneAddPlay<TRes>
    implements CopyWith$Variables$Mutation$SceneAddPlay<TRes> {
  _CopyWithImpl$Variables$Mutation$SceneAddPlay(this._instance, this._then);

  final Variables$Mutation$SceneAddPlay _instance;

  final TRes Function(Variables$Mutation$SceneAddPlay) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Mutation$SceneAddPlay._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SceneAddPlay<TRes>
    implements CopyWith$Variables$Mutation$SceneAddPlay<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SceneAddPlay(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Mutation$SceneAddPlay {
  Mutation$SceneAddPlay({
    required this.sceneAddPlay,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SceneAddPlay.fromJson(Map<String, dynamic> json) {
    final l$sceneAddPlay = json['sceneAddPlay'];
    final l$$__typename = json['__typename'];
    return Mutation$SceneAddPlay(
      sceneAddPlay: Mutation$SceneAddPlay$sceneAddPlay.fromJson(
        (l$sceneAddPlay as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$SceneAddPlay$sceneAddPlay sceneAddPlay;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneAddPlay = sceneAddPlay;
    _resultData['sceneAddPlay'] = l$sceneAddPlay.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneAddPlay = sceneAddPlay;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneAddPlay, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SceneAddPlay || runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneAddPlay = sceneAddPlay;
    final lOther$sceneAddPlay = other.sceneAddPlay;
    if (l$sceneAddPlay != lOther$sceneAddPlay) {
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

extension UtilityExtension$Mutation$SceneAddPlay on Mutation$SceneAddPlay {
  CopyWith$Mutation$SceneAddPlay<Mutation$SceneAddPlay> get copyWith =>
      CopyWith$Mutation$SceneAddPlay(this, (i) => i);
}

abstract class CopyWith$Mutation$SceneAddPlay<TRes> {
  factory CopyWith$Mutation$SceneAddPlay(
    Mutation$SceneAddPlay instance,
    TRes Function(Mutation$SceneAddPlay) then,
  ) = _CopyWithImpl$Mutation$SceneAddPlay;

  factory CopyWith$Mutation$SceneAddPlay.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SceneAddPlay;

  TRes call({
    Mutation$SceneAddPlay$sceneAddPlay? sceneAddPlay,
    String? $__typename,
  });
  CopyWith$Mutation$SceneAddPlay$sceneAddPlay<TRes> get sceneAddPlay;
}

class _CopyWithImpl$Mutation$SceneAddPlay<TRes>
    implements CopyWith$Mutation$SceneAddPlay<TRes> {
  _CopyWithImpl$Mutation$SceneAddPlay(this._instance, this._then);

  final Mutation$SceneAddPlay _instance;

  final TRes Function(Mutation$SceneAddPlay) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneAddPlay = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SceneAddPlay(
      sceneAddPlay: sceneAddPlay == _undefined || sceneAddPlay == null
          ? _instance.sceneAddPlay
          : (sceneAddPlay as Mutation$SceneAddPlay$sceneAddPlay),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$SceneAddPlay$sceneAddPlay<TRes> get sceneAddPlay {
    final local$sceneAddPlay = _instance.sceneAddPlay;
    return CopyWith$Mutation$SceneAddPlay$sceneAddPlay(
      local$sceneAddPlay,
      (e) => call(sceneAddPlay: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$SceneAddPlay<TRes>
    implements CopyWith$Mutation$SceneAddPlay<TRes> {
  _CopyWithStubImpl$Mutation$SceneAddPlay(this._res);

  TRes _res;

  call({
    Mutation$SceneAddPlay$sceneAddPlay? sceneAddPlay,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$SceneAddPlay$sceneAddPlay<TRes> get sceneAddPlay =>
      CopyWith$Mutation$SceneAddPlay$sceneAddPlay.stub(_res);
}

const documentNodeMutationSceneAddPlay = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SceneAddPlay'),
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
            name: NameNode(value: 'sceneAddPlay'),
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
Mutation$SceneAddPlay _parserFn$Mutation$SceneAddPlay(
  Map<String, dynamic> data,
) => Mutation$SceneAddPlay.fromJson(data);
typedef OnMutationCompleted$Mutation$SceneAddPlay = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$SceneAddPlay?,
);

class Options$Mutation$SceneAddPlay
    extends graphql.MutationOptions<Mutation$SceneAddPlay> {
  Options$Mutation$SceneAddPlay({
    String? operationName,
    required Variables$Mutation$SceneAddPlay variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneAddPlay? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneAddPlay? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneAddPlay>? update,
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
                 data == null ? null : _parserFn$Mutation$SceneAddPlay(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneAddPlay,
         parserFn: _parserFn$Mutation$SceneAddPlay,
       );

  final OnMutationCompleted$Mutation$SceneAddPlay? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SceneAddPlay
    extends graphql.WatchQueryOptions<Mutation$SceneAddPlay> {
  WatchOptions$Mutation$SceneAddPlay({
    String? operationName,
    required Variables$Mutation$SceneAddPlay variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneAddPlay? typedOptimisticResult,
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
         document: documentNodeMutationSceneAddPlay,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SceneAddPlay,
       );
}

extension ClientExtension$Mutation$SceneAddPlay on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SceneAddPlay>> mutate$SceneAddPlay(
    Options$Mutation$SceneAddPlay options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SceneAddPlay> watchMutation$SceneAddPlay(
    WatchOptions$Mutation$SceneAddPlay options,
  ) => this.watchMutation(options);
}

class Mutation$SceneAddPlay$HookResult {
  Mutation$SceneAddPlay$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SceneAddPlay runMutation;

  final graphql.QueryResult<Mutation$SceneAddPlay> result;
}

Mutation$SceneAddPlay$HookResult useMutation$SceneAddPlay([
  WidgetOptions$Mutation$SceneAddPlay? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SceneAddPlay(),
  );
  return Mutation$SceneAddPlay$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SceneAddPlay> useWatchMutation$SceneAddPlay(
  WatchOptions$Mutation$SceneAddPlay options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SceneAddPlay
    extends graphql.MutationOptions<Mutation$SceneAddPlay> {
  WidgetOptions$Mutation$SceneAddPlay({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneAddPlay? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneAddPlay? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneAddPlay>? update,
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
                 data == null ? null : _parserFn$Mutation$SceneAddPlay(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneAddPlay,
         parserFn: _parserFn$Mutation$SceneAddPlay,
       );

  final OnMutationCompleted$Mutation$SceneAddPlay? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SceneAddPlay =
    graphql.MultiSourceResult<Mutation$SceneAddPlay> Function(
      Variables$Mutation$SceneAddPlay, {
      Object? optimisticResult,
      Mutation$SceneAddPlay? typedOptimisticResult,
    });
typedef Builder$Mutation$SceneAddPlay = widgets.Widget Function(
  RunMutation$Mutation$SceneAddPlay,
  graphql.QueryResult<Mutation$SceneAddPlay>?,
);

class Mutation$SceneAddPlay$Widget
    extends graphql_flutter.Mutation<Mutation$SceneAddPlay> {
  Mutation$SceneAddPlay$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SceneAddPlay? options,
    required Builder$Mutation$SceneAddPlay builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$SceneAddPlay(),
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

class Mutation$SceneAddPlay$sceneAddPlay {
  Mutation$SceneAddPlay$sceneAddPlay({
    required this.count,
    this.$__typename = 'HistoryMutationResult',
  });

  factory Mutation$SceneAddPlay$sceneAddPlay.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Mutation$SceneAddPlay$sceneAddPlay(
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
    if (other is! Mutation$SceneAddPlay$sceneAddPlay ||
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

extension UtilityExtension$Mutation$SceneAddPlay$sceneAddPlay
    on Mutation$SceneAddPlay$sceneAddPlay {
  CopyWith$Mutation$SceneAddPlay$sceneAddPlay<
    Mutation$SceneAddPlay$sceneAddPlay
  >
  get copyWith => CopyWith$Mutation$SceneAddPlay$sceneAddPlay(this, (i) => i);
}

abstract class CopyWith$Mutation$SceneAddPlay$sceneAddPlay<TRes> {
  factory CopyWith$Mutation$SceneAddPlay$sceneAddPlay(
    Mutation$SceneAddPlay$sceneAddPlay instance,
    TRes Function(Mutation$SceneAddPlay$sceneAddPlay) then,
  ) = _CopyWithImpl$Mutation$SceneAddPlay$sceneAddPlay;

  factory CopyWith$Mutation$SceneAddPlay$sceneAddPlay.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SceneAddPlay$sceneAddPlay;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Mutation$SceneAddPlay$sceneAddPlay<TRes>
    implements CopyWith$Mutation$SceneAddPlay$sceneAddPlay<TRes> {
  _CopyWithImpl$Mutation$SceneAddPlay$sceneAddPlay(this._instance, this._then);

  final Mutation$SceneAddPlay$sceneAddPlay _instance;

  final TRes Function(Mutation$SceneAddPlay$sceneAddPlay) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$SceneAddPlay$sceneAddPlay(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$SceneAddPlay$sceneAddPlay<TRes>
    implements CopyWith$Mutation$SceneAddPlay$sceneAddPlay<TRes> {
  _CopyWithStubImpl$Mutation$SceneAddPlay$sceneAddPlay(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Mutation$SceneAddO {
  factory Variables$Mutation$SceneAddO({required String id}) =>
      Variables$Mutation$SceneAddO._({r'id': id});

  Variables$Mutation$SceneAddO._(this._$data);

  factory Variables$Mutation$SceneAddO.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Mutation$SceneAddO._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Mutation$SceneAddO<Variables$Mutation$SceneAddO>
  get copyWith => CopyWith$Variables$Mutation$SceneAddO(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SceneAddO ||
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

abstract class CopyWith$Variables$Mutation$SceneAddO<TRes> {
  factory CopyWith$Variables$Mutation$SceneAddO(
    Variables$Mutation$SceneAddO instance,
    TRes Function(Variables$Mutation$SceneAddO) then,
  ) = _CopyWithImpl$Variables$Mutation$SceneAddO;

  factory CopyWith$Variables$Mutation$SceneAddO.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$SceneAddO;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Mutation$SceneAddO<TRes>
    implements CopyWith$Variables$Mutation$SceneAddO<TRes> {
  _CopyWithImpl$Variables$Mutation$SceneAddO(this._instance, this._then);

  final Variables$Mutation$SceneAddO _instance;

  final TRes Function(Variables$Mutation$SceneAddO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Mutation$SceneAddO._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SceneAddO<TRes>
    implements CopyWith$Variables$Mutation$SceneAddO<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SceneAddO(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Mutation$SceneAddO {
  Mutation$SceneAddO({required this.sceneAddO, this.$__typename = 'Mutation'});

  factory Mutation$SceneAddO.fromJson(Map<String, dynamic> json) {
    final l$sceneAddO = json['sceneAddO'];
    final l$$__typename = json['__typename'];
    return Mutation$SceneAddO(
      sceneAddO: Mutation$SceneAddO$sceneAddO.fromJson(
        (l$sceneAddO as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$SceneAddO$sceneAddO sceneAddO;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneAddO = sceneAddO;
    _resultData['sceneAddO'] = l$sceneAddO.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneAddO = sceneAddO;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneAddO, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SceneAddO || runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneAddO = sceneAddO;
    final lOther$sceneAddO = other.sceneAddO;
    if (l$sceneAddO != lOther$sceneAddO) {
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

extension UtilityExtension$Mutation$SceneAddO on Mutation$SceneAddO {
  CopyWith$Mutation$SceneAddO<Mutation$SceneAddO> get copyWith =>
      CopyWith$Mutation$SceneAddO(this, (i) => i);
}

abstract class CopyWith$Mutation$SceneAddO<TRes> {
  factory CopyWith$Mutation$SceneAddO(
    Mutation$SceneAddO instance,
    TRes Function(Mutation$SceneAddO) then,
  ) = _CopyWithImpl$Mutation$SceneAddO;

  factory CopyWith$Mutation$SceneAddO.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SceneAddO;

  TRes call({Mutation$SceneAddO$sceneAddO? sceneAddO, String? $__typename});
  CopyWith$Mutation$SceneAddO$sceneAddO<TRes> get sceneAddO;
}

class _CopyWithImpl$Mutation$SceneAddO<TRes>
    implements CopyWith$Mutation$SceneAddO<TRes> {
  _CopyWithImpl$Mutation$SceneAddO(this._instance, this._then);

  final Mutation$SceneAddO _instance;

  final TRes Function(Mutation$SceneAddO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneAddO = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SceneAddO(
      sceneAddO: sceneAddO == _undefined || sceneAddO == null
          ? _instance.sceneAddO
          : (sceneAddO as Mutation$SceneAddO$sceneAddO),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$SceneAddO$sceneAddO<TRes> get sceneAddO {
    final local$sceneAddO = _instance.sceneAddO;
    return CopyWith$Mutation$SceneAddO$sceneAddO(
      local$sceneAddO,
      (e) => call(sceneAddO: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$SceneAddO<TRes>
    implements CopyWith$Mutation$SceneAddO<TRes> {
  _CopyWithStubImpl$Mutation$SceneAddO(this._res);

  TRes _res;

  call({Mutation$SceneAddO$sceneAddO? sceneAddO, String? $__typename}) => _res;

  CopyWith$Mutation$SceneAddO$sceneAddO<TRes> get sceneAddO =>
      CopyWith$Mutation$SceneAddO$sceneAddO.stub(_res);
}

const documentNodeMutationSceneAddO = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SceneAddO'),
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
            name: NameNode(value: 'sceneAddO'),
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
Mutation$SceneAddO _parserFn$Mutation$SceneAddO(Map<String, dynamic> data) =>
    Mutation$SceneAddO.fromJson(data);
typedef OnMutationCompleted$Mutation$SceneAddO = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$SceneAddO?,
);

class Options$Mutation$SceneAddO
    extends graphql.MutationOptions<Mutation$SceneAddO> {
  Options$Mutation$SceneAddO({
    String? operationName,
    required Variables$Mutation$SceneAddO variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneAddO? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneAddO? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneAddO>? update,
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
                 data == null ? null : _parserFn$Mutation$SceneAddO(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneAddO,
         parserFn: _parserFn$Mutation$SceneAddO,
       );

  final OnMutationCompleted$Mutation$SceneAddO? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SceneAddO
    extends graphql.WatchQueryOptions<Mutation$SceneAddO> {
  WatchOptions$Mutation$SceneAddO({
    String? operationName,
    required Variables$Mutation$SceneAddO variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneAddO? typedOptimisticResult,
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
         document: documentNodeMutationSceneAddO,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SceneAddO,
       );
}

extension ClientExtension$Mutation$SceneAddO on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SceneAddO>> mutate$SceneAddO(
    Options$Mutation$SceneAddO options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SceneAddO> watchMutation$SceneAddO(
    WatchOptions$Mutation$SceneAddO options,
  ) => this.watchMutation(options);
}

class Mutation$SceneAddO$HookResult {
  Mutation$SceneAddO$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SceneAddO runMutation;

  final graphql.QueryResult<Mutation$SceneAddO> result;
}

Mutation$SceneAddO$HookResult useMutation$SceneAddO([
  WidgetOptions$Mutation$SceneAddO? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SceneAddO(),
  );
  return Mutation$SceneAddO$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SceneAddO> useWatchMutation$SceneAddO(
  WatchOptions$Mutation$SceneAddO options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SceneAddO
    extends graphql.MutationOptions<Mutation$SceneAddO> {
  WidgetOptions$Mutation$SceneAddO({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneAddO? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneAddO? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneAddO>? update,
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
                 data == null ? null : _parserFn$Mutation$SceneAddO(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneAddO,
         parserFn: _parserFn$Mutation$SceneAddO,
       );

  final OnMutationCompleted$Mutation$SceneAddO? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SceneAddO =
    graphql.MultiSourceResult<Mutation$SceneAddO> Function(
      Variables$Mutation$SceneAddO, {
      Object? optimisticResult,
      Mutation$SceneAddO? typedOptimisticResult,
    });
typedef Builder$Mutation$SceneAddO = widgets.Widget Function(
  RunMutation$Mutation$SceneAddO,
  graphql.QueryResult<Mutation$SceneAddO>?,
);

class Mutation$SceneAddO$Widget
    extends graphql_flutter.Mutation<Mutation$SceneAddO> {
  Mutation$SceneAddO$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SceneAddO? options,
    required Builder$Mutation$SceneAddO builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$SceneAddO(),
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

class Mutation$SceneAddO$sceneAddO {
  Mutation$SceneAddO$sceneAddO({
    required this.count,
    this.$__typename = 'HistoryMutationResult',
  });

  factory Mutation$SceneAddO$sceneAddO.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Mutation$SceneAddO$sceneAddO(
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
    if (other is! Mutation$SceneAddO$sceneAddO ||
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

extension UtilityExtension$Mutation$SceneAddO$sceneAddO
    on Mutation$SceneAddO$sceneAddO {
  CopyWith$Mutation$SceneAddO$sceneAddO<Mutation$SceneAddO$sceneAddO>
  get copyWith => CopyWith$Mutation$SceneAddO$sceneAddO(this, (i) => i);
}

abstract class CopyWith$Mutation$SceneAddO$sceneAddO<TRes> {
  factory CopyWith$Mutation$SceneAddO$sceneAddO(
    Mutation$SceneAddO$sceneAddO instance,
    TRes Function(Mutation$SceneAddO$sceneAddO) then,
  ) = _CopyWithImpl$Mutation$SceneAddO$sceneAddO;

  factory CopyWith$Mutation$SceneAddO$sceneAddO.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SceneAddO$sceneAddO;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Mutation$SceneAddO$sceneAddO<TRes>
    implements CopyWith$Mutation$SceneAddO$sceneAddO<TRes> {
  _CopyWithImpl$Mutation$SceneAddO$sceneAddO(this._instance, this._then);

  final Mutation$SceneAddO$sceneAddO _instance;

  final TRes Function(Mutation$SceneAddO$sceneAddO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$SceneAddO$sceneAddO(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$SceneAddO$sceneAddO<TRes>
    implements CopyWith$Mutation$SceneAddO$sceneAddO<TRes> {
  _CopyWithStubImpl$Mutation$SceneAddO$sceneAddO(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Mutation$SceneDeleteO {
  factory Variables$Mutation$SceneDeleteO({required String id}) =>
      Variables$Mutation$SceneDeleteO._({r'id': id});

  Variables$Mutation$SceneDeleteO._(this._$data);

  factory Variables$Mutation$SceneDeleteO.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Mutation$SceneDeleteO._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Mutation$SceneDeleteO<Variables$Mutation$SceneDeleteO>
  get copyWith => CopyWith$Variables$Mutation$SceneDeleteO(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SceneDeleteO ||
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

abstract class CopyWith$Variables$Mutation$SceneDeleteO<TRes> {
  factory CopyWith$Variables$Mutation$SceneDeleteO(
    Variables$Mutation$SceneDeleteO instance,
    TRes Function(Variables$Mutation$SceneDeleteO) then,
  ) = _CopyWithImpl$Variables$Mutation$SceneDeleteO;

  factory CopyWith$Variables$Mutation$SceneDeleteO.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$SceneDeleteO;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Mutation$SceneDeleteO<TRes>
    implements CopyWith$Variables$Mutation$SceneDeleteO<TRes> {
  _CopyWithImpl$Variables$Mutation$SceneDeleteO(this._instance, this._then);

  final Variables$Mutation$SceneDeleteO _instance;

  final TRes Function(Variables$Mutation$SceneDeleteO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Mutation$SceneDeleteO._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SceneDeleteO<TRes>
    implements CopyWith$Variables$Mutation$SceneDeleteO<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SceneDeleteO(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Mutation$SceneDeleteO {
  Mutation$SceneDeleteO({
    required this.sceneDeleteO,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SceneDeleteO.fromJson(Map<String, dynamic> json) {
    final l$sceneDeleteO = json['sceneDeleteO'];
    final l$$__typename = json['__typename'];
    return Mutation$SceneDeleteO(
      sceneDeleteO: Mutation$SceneDeleteO$sceneDeleteO.fromJson(
        (l$sceneDeleteO as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$SceneDeleteO$sceneDeleteO sceneDeleteO;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneDeleteO = sceneDeleteO;
    _resultData['sceneDeleteO'] = l$sceneDeleteO.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneDeleteO = sceneDeleteO;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneDeleteO, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SceneDeleteO || runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneDeleteO = sceneDeleteO;
    final lOther$sceneDeleteO = other.sceneDeleteO;
    if (l$sceneDeleteO != lOther$sceneDeleteO) {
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

extension UtilityExtension$Mutation$SceneDeleteO on Mutation$SceneDeleteO {
  CopyWith$Mutation$SceneDeleteO<Mutation$SceneDeleteO> get copyWith =>
      CopyWith$Mutation$SceneDeleteO(this, (i) => i);
}

abstract class CopyWith$Mutation$SceneDeleteO<TRes> {
  factory CopyWith$Mutation$SceneDeleteO(
    Mutation$SceneDeleteO instance,
    TRes Function(Mutation$SceneDeleteO) then,
  ) = _CopyWithImpl$Mutation$SceneDeleteO;

  factory CopyWith$Mutation$SceneDeleteO.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SceneDeleteO;

  TRes call({
    Mutation$SceneDeleteO$sceneDeleteO? sceneDeleteO,
    String? $__typename,
  });
  CopyWith$Mutation$SceneDeleteO$sceneDeleteO<TRes> get sceneDeleteO;
}

class _CopyWithImpl$Mutation$SceneDeleteO<TRes>
    implements CopyWith$Mutation$SceneDeleteO<TRes> {
  _CopyWithImpl$Mutation$SceneDeleteO(this._instance, this._then);

  final Mutation$SceneDeleteO _instance;

  final TRes Function(Mutation$SceneDeleteO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneDeleteO = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SceneDeleteO(
      sceneDeleteO: sceneDeleteO == _undefined || sceneDeleteO == null
          ? _instance.sceneDeleteO
          : (sceneDeleteO as Mutation$SceneDeleteO$sceneDeleteO),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$SceneDeleteO$sceneDeleteO<TRes> get sceneDeleteO {
    final local$sceneDeleteO = _instance.sceneDeleteO;
    return CopyWith$Mutation$SceneDeleteO$sceneDeleteO(
      local$sceneDeleteO,
      (e) => call(sceneDeleteO: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$SceneDeleteO<TRes>
    implements CopyWith$Mutation$SceneDeleteO<TRes> {
  _CopyWithStubImpl$Mutation$SceneDeleteO(this._res);

  TRes _res;

  call({
    Mutation$SceneDeleteO$sceneDeleteO? sceneDeleteO,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$SceneDeleteO$sceneDeleteO<TRes> get sceneDeleteO =>
      CopyWith$Mutation$SceneDeleteO$sceneDeleteO.stub(_res);
}

const documentNodeMutationSceneDeleteO = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SceneDeleteO'),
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
            name: NameNode(value: 'sceneDeleteO'),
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
Mutation$SceneDeleteO _parserFn$Mutation$SceneDeleteO(
  Map<String, dynamic> data,
) => Mutation$SceneDeleteO.fromJson(data);
typedef OnMutationCompleted$Mutation$SceneDeleteO = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$SceneDeleteO?,
);

class Options$Mutation$SceneDeleteO
    extends graphql.MutationOptions<Mutation$SceneDeleteO> {
  Options$Mutation$SceneDeleteO({
    String? operationName,
    required Variables$Mutation$SceneDeleteO variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneDeleteO? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneDeleteO? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneDeleteO>? update,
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
                 data == null ? null : _parserFn$Mutation$SceneDeleteO(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneDeleteO,
         parserFn: _parserFn$Mutation$SceneDeleteO,
       );

  final OnMutationCompleted$Mutation$SceneDeleteO? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SceneDeleteO
    extends graphql.WatchQueryOptions<Mutation$SceneDeleteO> {
  WatchOptions$Mutation$SceneDeleteO({
    String? operationName,
    required Variables$Mutation$SceneDeleteO variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneDeleteO? typedOptimisticResult,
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
         document: documentNodeMutationSceneDeleteO,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SceneDeleteO,
       );
}

extension ClientExtension$Mutation$SceneDeleteO on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SceneDeleteO>> mutate$SceneDeleteO(
    Options$Mutation$SceneDeleteO options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SceneDeleteO> watchMutation$SceneDeleteO(
    WatchOptions$Mutation$SceneDeleteO options,
  ) => this.watchMutation(options);
}

class Mutation$SceneDeleteO$HookResult {
  Mutation$SceneDeleteO$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SceneDeleteO runMutation;

  final graphql.QueryResult<Mutation$SceneDeleteO> result;
}

Mutation$SceneDeleteO$HookResult useMutation$SceneDeleteO([
  WidgetOptions$Mutation$SceneDeleteO? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SceneDeleteO(),
  );
  return Mutation$SceneDeleteO$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SceneDeleteO> useWatchMutation$SceneDeleteO(
  WatchOptions$Mutation$SceneDeleteO options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SceneDeleteO
    extends graphql.MutationOptions<Mutation$SceneDeleteO> {
  WidgetOptions$Mutation$SceneDeleteO({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneDeleteO? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneDeleteO? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneDeleteO>? update,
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
                 data == null ? null : _parserFn$Mutation$SceneDeleteO(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneDeleteO,
         parserFn: _parserFn$Mutation$SceneDeleteO,
       );

  final OnMutationCompleted$Mutation$SceneDeleteO? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SceneDeleteO =
    graphql.MultiSourceResult<Mutation$SceneDeleteO> Function(
      Variables$Mutation$SceneDeleteO, {
      Object? optimisticResult,
      Mutation$SceneDeleteO? typedOptimisticResult,
    });
typedef Builder$Mutation$SceneDeleteO = widgets.Widget Function(
  RunMutation$Mutation$SceneDeleteO,
  graphql.QueryResult<Mutation$SceneDeleteO>?,
);

class Mutation$SceneDeleteO$Widget
    extends graphql_flutter.Mutation<Mutation$SceneDeleteO> {
  Mutation$SceneDeleteO$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SceneDeleteO? options,
    required Builder$Mutation$SceneDeleteO builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$SceneDeleteO(),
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

class Mutation$SceneDeleteO$sceneDeleteO {
  Mutation$SceneDeleteO$sceneDeleteO({
    required this.count,
    this.$__typename = 'HistoryMutationResult',
  });

  factory Mutation$SceneDeleteO$sceneDeleteO.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Mutation$SceneDeleteO$sceneDeleteO(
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
    if (other is! Mutation$SceneDeleteO$sceneDeleteO ||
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

extension UtilityExtension$Mutation$SceneDeleteO$sceneDeleteO
    on Mutation$SceneDeleteO$sceneDeleteO {
  CopyWith$Mutation$SceneDeleteO$sceneDeleteO<
    Mutation$SceneDeleteO$sceneDeleteO
  >
  get copyWith => CopyWith$Mutation$SceneDeleteO$sceneDeleteO(this, (i) => i);
}

abstract class CopyWith$Mutation$SceneDeleteO$sceneDeleteO<TRes> {
  factory CopyWith$Mutation$SceneDeleteO$sceneDeleteO(
    Mutation$SceneDeleteO$sceneDeleteO instance,
    TRes Function(Mutation$SceneDeleteO$sceneDeleteO) then,
  ) = _CopyWithImpl$Mutation$SceneDeleteO$sceneDeleteO;

  factory CopyWith$Mutation$SceneDeleteO$sceneDeleteO.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SceneDeleteO$sceneDeleteO;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Mutation$SceneDeleteO$sceneDeleteO<TRes>
    implements CopyWith$Mutation$SceneDeleteO$sceneDeleteO<TRes> {
  _CopyWithImpl$Mutation$SceneDeleteO$sceneDeleteO(this._instance, this._then);

  final Mutation$SceneDeleteO$sceneDeleteO _instance;

  final TRes Function(Mutation$SceneDeleteO$sceneDeleteO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$SceneDeleteO$sceneDeleteO(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$SceneDeleteO$sceneDeleteO<TRes>
    implements CopyWith$Mutation$SceneDeleteO$sceneDeleteO<TRes> {
  _CopyWithStubImpl$Mutation$SceneDeleteO$sceneDeleteO(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Mutation$SceneGenerateScreenshot {
  factory Variables$Mutation$SceneGenerateScreenshot({
    required String id,
    double? at,
  }) => Variables$Mutation$SceneGenerateScreenshot._({
    r'id': id,
    if (at != null) r'at': at,
  });

  Variables$Mutation$SceneGenerateScreenshot._(this._$data);

  factory Variables$Mutation$SceneGenerateScreenshot.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    if (data.containsKey('at')) {
      final l$at = data['at'];
      result$data['at'] = (l$at as num?)?.toDouble();
    }
    return Variables$Mutation$SceneGenerateScreenshot._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  double? get at => (_$data['at'] as double?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    if (_$data.containsKey('at')) {
      final l$at = at;
      result$data['at'] = l$at;
    }
    return result$data;
  }

  CopyWith$Variables$Mutation$SceneGenerateScreenshot<
    Variables$Mutation$SceneGenerateScreenshot
  >
  get copyWith =>
      CopyWith$Variables$Mutation$SceneGenerateScreenshot(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SceneGenerateScreenshot ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$at = at;
    final lOther$at = other.at;
    if (_$data.containsKey('at') != other._$data.containsKey('at')) {
      return false;
    }
    if (l$at != lOther$at) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$at = at;
    return Object.hashAll([l$id, _$data.containsKey('at') ? l$at : const {}]);
  }
}

abstract class CopyWith$Variables$Mutation$SceneGenerateScreenshot<TRes> {
  factory CopyWith$Variables$Mutation$SceneGenerateScreenshot(
    Variables$Mutation$SceneGenerateScreenshot instance,
    TRes Function(Variables$Mutation$SceneGenerateScreenshot) then,
  ) = _CopyWithImpl$Variables$Mutation$SceneGenerateScreenshot;

  factory CopyWith$Variables$Mutation$SceneGenerateScreenshot.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$SceneGenerateScreenshot;

  TRes call({String? id, double? at});
}

class _CopyWithImpl$Variables$Mutation$SceneGenerateScreenshot<TRes>
    implements CopyWith$Variables$Mutation$SceneGenerateScreenshot<TRes> {
  _CopyWithImpl$Variables$Mutation$SceneGenerateScreenshot(
    this._instance,
    this._then,
  );

  final Variables$Mutation$SceneGenerateScreenshot _instance;

  final TRes Function(Variables$Mutation$SceneGenerateScreenshot) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? at = _undefined}) => _then(
    Variables$Mutation$SceneGenerateScreenshot._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
      if (at != _undefined) 'at': (at as double?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SceneGenerateScreenshot<TRes>
    implements CopyWith$Variables$Mutation$SceneGenerateScreenshot<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SceneGenerateScreenshot(this._res);

  TRes _res;

  call({String? id, double? at}) => _res;
}

class Mutation$SceneGenerateScreenshot {
  Mutation$SceneGenerateScreenshot({
    required this.sceneGenerateScreenshot,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SceneGenerateScreenshot.fromJson(Map<String, dynamic> json) {
    final l$sceneGenerateScreenshot = json['sceneGenerateScreenshot'];
    final l$$__typename = json['__typename'];
    return Mutation$SceneGenerateScreenshot(
      sceneGenerateScreenshot: (l$sceneGenerateScreenshot as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String sceneGenerateScreenshot;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneGenerateScreenshot = sceneGenerateScreenshot;
    _resultData['sceneGenerateScreenshot'] = l$sceneGenerateScreenshot;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneGenerateScreenshot = sceneGenerateScreenshot;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneGenerateScreenshot, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SceneGenerateScreenshot ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneGenerateScreenshot = sceneGenerateScreenshot;
    final lOther$sceneGenerateScreenshot = other.sceneGenerateScreenshot;
    if (l$sceneGenerateScreenshot != lOther$sceneGenerateScreenshot) {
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

extension UtilityExtension$Mutation$SceneGenerateScreenshot
    on Mutation$SceneGenerateScreenshot {
  CopyWith$Mutation$SceneGenerateScreenshot<Mutation$SceneGenerateScreenshot>
  get copyWith => CopyWith$Mutation$SceneGenerateScreenshot(this, (i) => i);
}

abstract class CopyWith$Mutation$SceneGenerateScreenshot<TRes> {
  factory CopyWith$Mutation$SceneGenerateScreenshot(
    Mutation$SceneGenerateScreenshot instance,
    TRes Function(Mutation$SceneGenerateScreenshot) then,
  ) = _CopyWithImpl$Mutation$SceneGenerateScreenshot;

  factory CopyWith$Mutation$SceneGenerateScreenshot.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SceneGenerateScreenshot;

  TRes call({String? sceneGenerateScreenshot, String? $__typename});
}

class _CopyWithImpl$Mutation$SceneGenerateScreenshot<TRes>
    implements CopyWith$Mutation$SceneGenerateScreenshot<TRes> {
  _CopyWithImpl$Mutation$SceneGenerateScreenshot(this._instance, this._then);

  final Mutation$SceneGenerateScreenshot _instance;

  final TRes Function(Mutation$SceneGenerateScreenshot) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneGenerateScreenshot = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SceneGenerateScreenshot(
      sceneGenerateScreenshot:
          sceneGenerateScreenshot == _undefined ||
              sceneGenerateScreenshot == null
          ? _instance.sceneGenerateScreenshot
          : (sceneGenerateScreenshot as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$SceneGenerateScreenshot<TRes>
    implements CopyWith$Mutation$SceneGenerateScreenshot<TRes> {
  _CopyWithStubImpl$Mutation$SceneGenerateScreenshot(this._res);

  TRes _res;

  call({String? sceneGenerateScreenshot, String? $__typename}) => _res;
}

const documentNodeMutationSceneGenerateScreenshot = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SceneGenerateScreenshot'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'at')),
          type: NamedTypeNode(name: NameNode(value: 'Float'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'sceneGenerateScreenshot'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'id'),
                value: VariableNode(name: NameNode(value: 'id')),
              ),
              ArgumentNode(
                name: NameNode(value: 'at'),
                value: VariableNode(name: NameNode(value: 'at')),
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
Mutation$SceneGenerateScreenshot _parserFn$Mutation$SceneGenerateScreenshot(
  Map<String, dynamic> data,
) => Mutation$SceneGenerateScreenshot.fromJson(data);
typedef OnMutationCompleted$Mutation$SceneGenerateScreenshot =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$SceneGenerateScreenshot?,
    );

class Options$Mutation$SceneGenerateScreenshot
    extends graphql.MutationOptions<Mutation$SceneGenerateScreenshot> {
  Options$Mutation$SceneGenerateScreenshot({
    String? operationName,
    required Variables$Mutation$SceneGenerateScreenshot variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneGenerateScreenshot? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneGenerateScreenshot? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneGenerateScreenshot>? update,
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
                     : _parserFn$Mutation$SceneGenerateScreenshot(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneGenerateScreenshot,
         parserFn: _parserFn$Mutation$SceneGenerateScreenshot,
       );

  final OnMutationCompleted$Mutation$SceneGenerateScreenshot?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SceneGenerateScreenshot
    extends graphql.WatchQueryOptions<Mutation$SceneGenerateScreenshot> {
  WatchOptions$Mutation$SceneGenerateScreenshot({
    String? operationName,
    required Variables$Mutation$SceneGenerateScreenshot variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneGenerateScreenshot? typedOptimisticResult,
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
         document: documentNodeMutationSceneGenerateScreenshot,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SceneGenerateScreenshot,
       );
}

extension ClientExtension$Mutation$SceneGenerateScreenshot
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SceneGenerateScreenshot>>
  mutate$SceneGenerateScreenshot(
    Options$Mutation$SceneGenerateScreenshot options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SceneGenerateScreenshot>
  watchMutation$SceneGenerateScreenshot(
    WatchOptions$Mutation$SceneGenerateScreenshot options,
  ) => this.watchMutation(options);
}

class Mutation$SceneGenerateScreenshot$HookResult {
  Mutation$SceneGenerateScreenshot$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SceneGenerateScreenshot runMutation;

  final graphql.QueryResult<Mutation$SceneGenerateScreenshot> result;
}

Mutation$SceneGenerateScreenshot$HookResult
useMutation$SceneGenerateScreenshot([
  WidgetOptions$Mutation$SceneGenerateScreenshot? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SceneGenerateScreenshot(),
  );
  return Mutation$SceneGenerateScreenshot$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SceneGenerateScreenshot>
useWatchMutation$SceneGenerateScreenshot(
  WatchOptions$Mutation$SceneGenerateScreenshot options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SceneGenerateScreenshot
    extends graphql.MutationOptions<Mutation$SceneGenerateScreenshot> {
  WidgetOptions$Mutation$SceneGenerateScreenshot({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneGenerateScreenshot? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneGenerateScreenshot? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneGenerateScreenshot>? update,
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
                     : _parserFn$Mutation$SceneGenerateScreenshot(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneGenerateScreenshot,
         parserFn: _parserFn$Mutation$SceneGenerateScreenshot,
       );

  final OnMutationCompleted$Mutation$SceneGenerateScreenshot?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SceneGenerateScreenshot =
    graphql.MultiSourceResult<Mutation$SceneGenerateScreenshot> Function(
      Variables$Mutation$SceneGenerateScreenshot, {
      Object? optimisticResult,
      Mutation$SceneGenerateScreenshot? typedOptimisticResult,
    });
typedef Builder$Mutation$SceneGenerateScreenshot = widgets.Widget Function(
  RunMutation$Mutation$SceneGenerateScreenshot,
  graphql.QueryResult<Mutation$SceneGenerateScreenshot>?,
);

class Mutation$SceneGenerateScreenshot$Widget
    extends graphql_flutter.Mutation<Mutation$SceneGenerateScreenshot> {
  Mutation$SceneGenerateScreenshot$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SceneGenerateScreenshot? options,
    required Builder$Mutation$SceneGenerateScreenshot builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$SceneGenerateScreenshot(),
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

class Variables$Mutation$SceneResetO {
  factory Variables$Mutation$SceneResetO({required String id}) =>
      Variables$Mutation$SceneResetO._({r'id': id});

  Variables$Mutation$SceneResetO._(this._$data);

  factory Variables$Mutation$SceneResetO.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Mutation$SceneResetO._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Mutation$SceneResetO<Variables$Mutation$SceneResetO>
  get copyWith => CopyWith$Variables$Mutation$SceneResetO(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SceneResetO ||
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

abstract class CopyWith$Variables$Mutation$SceneResetO<TRes> {
  factory CopyWith$Variables$Mutation$SceneResetO(
    Variables$Mutation$SceneResetO instance,
    TRes Function(Variables$Mutation$SceneResetO) then,
  ) = _CopyWithImpl$Variables$Mutation$SceneResetO;

  factory CopyWith$Variables$Mutation$SceneResetO.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$SceneResetO;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Mutation$SceneResetO<TRes>
    implements CopyWith$Variables$Mutation$SceneResetO<TRes> {
  _CopyWithImpl$Variables$Mutation$SceneResetO(this._instance, this._then);

  final Variables$Mutation$SceneResetO _instance;

  final TRes Function(Variables$Mutation$SceneResetO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Mutation$SceneResetO._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SceneResetO<TRes>
    implements CopyWith$Variables$Mutation$SceneResetO<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SceneResetO(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Mutation$SceneResetO {
  Mutation$SceneResetO({
    required this.sceneResetO,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SceneResetO.fromJson(Map<String, dynamic> json) {
    final l$sceneResetO = json['sceneResetO'];
    final l$$__typename = json['__typename'];
    return Mutation$SceneResetO(
      sceneResetO: (l$sceneResetO as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int sceneResetO;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneResetO = sceneResetO;
    _resultData['sceneResetO'] = l$sceneResetO;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneResetO = sceneResetO;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneResetO, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SceneResetO || runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneResetO = sceneResetO;
    final lOther$sceneResetO = other.sceneResetO;
    if (l$sceneResetO != lOther$sceneResetO) {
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

extension UtilityExtension$Mutation$SceneResetO on Mutation$SceneResetO {
  CopyWith$Mutation$SceneResetO<Mutation$SceneResetO> get copyWith =>
      CopyWith$Mutation$SceneResetO(this, (i) => i);
}

abstract class CopyWith$Mutation$SceneResetO<TRes> {
  factory CopyWith$Mutation$SceneResetO(
    Mutation$SceneResetO instance,
    TRes Function(Mutation$SceneResetO) then,
  ) = _CopyWithImpl$Mutation$SceneResetO;

  factory CopyWith$Mutation$SceneResetO.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SceneResetO;

  TRes call({int? sceneResetO, String? $__typename});
}

class _CopyWithImpl$Mutation$SceneResetO<TRes>
    implements CopyWith$Mutation$SceneResetO<TRes> {
  _CopyWithImpl$Mutation$SceneResetO(this._instance, this._then);

  final Mutation$SceneResetO _instance;

  final TRes Function(Mutation$SceneResetO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneResetO = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SceneResetO(
      sceneResetO: sceneResetO == _undefined || sceneResetO == null
          ? _instance.sceneResetO
          : (sceneResetO as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$SceneResetO<TRes>
    implements CopyWith$Mutation$SceneResetO<TRes> {
  _CopyWithStubImpl$Mutation$SceneResetO(this._res);

  TRes _res;

  call({int? sceneResetO, String? $__typename}) => _res;
}

const documentNodeMutationSceneResetO = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SceneResetO'),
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
            name: NameNode(value: 'sceneResetO'),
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
Mutation$SceneResetO _parserFn$Mutation$SceneResetO(
  Map<String, dynamic> data,
) => Mutation$SceneResetO.fromJson(data);
typedef OnMutationCompleted$Mutation$SceneResetO = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$SceneResetO?,
);

class Options$Mutation$SceneResetO
    extends graphql.MutationOptions<Mutation$SceneResetO> {
  Options$Mutation$SceneResetO({
    String? operationName,
    required Variables$Mutation$SceneResetO variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneResetO? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneResetO? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneResetO>? update,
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
                 data == null ? null : _parserFn$Mutation$SceneResetO(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneResetO,
         parserFn: _parserFn$Mutation$SceneResetO,
       );

  final OnMutationCompleted$Mutation$SceneResetO? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SceneResetO
    extends graphql.WatchQueryOptions<Mutation$SceneResetO> {
  WatchOptions$Mutation$SceneResetO({
    String? operationName,
    required Variables$Mutation$SceneResetO variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneResetO? typedOptimisticResult,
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
         document: documentNodeMutationSceneResetO,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SceneResetO,
       );
}

extension ClientExtension$Mutation$SceneResetO on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SceneResetO>> mutate$SceneResetO(
    Options$Mutation$SceneResetO options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SceneResetO> watchMutation$SceneResetO(
    WatchOptions$Mutation$SceneResetO options,
  ) => this.watchMutation(options);
}

class Mutation$SceneResetO$HookResult {
  Mutation$SceneResetO$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SceneResetO runMutation;

  final graphql.QueryResult<Mutation$SceneResetO> result;
}

Mutation$SceneResetO$HookResult useMutation$SceneResetO([
  WidgetOptions$Mutation$SceneResetO? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SceneResetO(),
  );
  return Mutation$SceneResetO$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SceneResetO> useWatchMutation$SceneResetO(
  WatchOptions$Mutation$SceneResetO options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SceneResetO
    extends graphql.MutationOptions<Mutation$SceneResetO> {
  WidgetOptions$Mutation$SceneResetO({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneResetO? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneResetO? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneResetO>? update,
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
                 data == null ? null : _parserFn$Mutation$SceneResetO(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneResetO,
         parserFn: _parserFn$Mutation$SceneResetO,
       );

  final OnMutationCompleted$Mutation$SceneResetO? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SceneResetO =
    graphql.MultiSourceResult<Mutation$SceneResetO> Function(
      Variables$Mutation$SceneResetO, {
      Object? optimisticResult,
      Mutation$SceneResetO? typedOptimisticResult,
    });
typedef Builder$Mutation$SceneResetO = widgets.Widget Function(
  RunMutation$Mutation$SceneResetO,
  graphql.QueryResult<Mutation$SceneResetO>?,
);

class Mutation$SceneResetO$Widget
    extends graphql_flutter.Mutation<Mutation$SceneResetO> {
  Mutation$SceneResetO$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SceneResetO? options,
    required Builder$Mutation$SceneResetO builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$SceneResetO(),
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

class Variables$Mutation$SceneAddOAt {
  factory Variables$Mutation$SceneAddOAt({
    required String id,
    List<String>? times,
  }) => Variables$Mutation$SceneAddOAt._({
    r'id': id,
    if (times != null) r'times': times,
  });

  Variables$Mutation$SceneAddOAt._(this._$data);

  factory Variables$Mutation$SceneAddOAt.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    if (data.containsKey('times')) {
      final l$times = data['times'];
      result$data['times'] = (l$times as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Mutation$SceneAddOAt._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  List<String>? get times => (_$data['times'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    if (_$data.containsKey('times')) {
      final l$times = times;
      result$data['times'] = l$times?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Mutation$SceneAddOAt<Variables$Mutation$SceneAddOAt>
  get copyWith => CopyWith$Variables$Mutation$SceneAddOAt(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SceneAddOAt ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$times = times;
    final lOther$times = other.times;
    if (_$data.containsKey('times') != other._$data.containsKey('times')) {
      return false;
    }
    if (l$times != null && lOther$times != null) {
      if (l$times.length != lOther$times.length) {
        return false;
      }
      for (int i = 0; i < l$times.length; i++) {
        final l$times$entry = l$times[i];
        final lOther$times$entry = lOther$times[i];
        if (l$times$entry != lOther$times$entry) {
          return false;
        }
      }
    } else if (l$times != lOther$times) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$times = times;
    return Object.hashAll([
      l$id,
      _$data.containsKey('times')
          ? l$times == null
                ? null
                : Object.hashAll(l$times.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Mutation$SceneAddOAt<TRes> {
  factory CopyWith$Variables$Mutation$SceneAddOAt(
    Variables$Mutation$SceneAddOAt instance,
    TRes Function(Variables$Mutation$SceneAddOAt) then,
  ) = _CopyWithImpl$Variables$Mutation$SceneAddOAt;

  factory CopyWith$Variables$Mutation$SceneAddOAt.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$SceneAddOAt;

  TRes call({String? id, List<String>? times});
}

class _CopyWithImpl$Variables$Mutation$SceneAddOAt<TRes>
    implements CopyWith$Variables$Mutation$SceneAddOAt<TRes> {
  _CopyWithImpl$Variables$Mutation$SceneAddOAt(this._instance, this._then);

  final Variables$Mutation$SceneAddOAt _instance;

  final TRes Function(Variables$Mutation$SceneAddOAt) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? times = _undefined}) => _then(
    Variables$Mutation$SceneAddOAt._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
      if (times != _undefined) 'times': (times as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SceneAddOAt<TRes>
    implements CopyWith$Variables$Mutation$SceneAddOAt<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SceneAddOAt(this._res);

  TRes _res;

  call({String? id, List<String>? times}) => _res;
}

class Mutation$SceneAddOAt {
  Mutation$SceneAddOAt({
    required this.sceneAddO,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SceneAddOAt.fromJson(Map<String, dynamic> json) {
    final l$sceneAddO = json['sceneAddO'];
    final l$$__typename = json['__typename'];
    return Mutation$SceneAddOAt(
      sceneAddO: Mutation$SceneAddOAt$sceneAddO.fromJson(
        (l$sceneAddO as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$SceneAddOAt$sceneAddO sceneAddO;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneAddO = sceneAddO;
    _resultData['sceneAddO'] = l$sceneAddO.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneAddO = sceneAddO;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneAddO, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SceneAddOAt || runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneAddO = sceneAddO;
    final lOther$sceneAddO = other.sceneAddO;
    if (l$sceneAddO != lOther$sceneAddO) {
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

extension UtilityExtension$Mutation$SceneAddOAt on Mutation$SceneAddOAt {
  CopyWith$Mutation$SceneAddOAt<Mutation$SceneAddOAt> get copyWith =>
      CopyWith$Mutation$SceneAddOAt(this, (i) => i);
}

abstract class CopyWith$Mutation$SceneAddOAt<TRes> {
  factory CopyWith$Mutation$SceneAddOAt(
    Mutation$SceneAddOAt instance,
    TRes Function(Mutation$SceneAddOAt) then,
  ) = _CopyWithImpl$Mutation$SceneAddOAt;

  factory CopyWith$Mutation$SceneAddOAt.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SceneAddOAt;

  TRes call({Mutation$SceneAddOAt$sceneAddO? sceneAddO, String? $__typename});
  CopyWith$Mutation$SceneAddOAt$sceneAddO<TRes> get sceneAddO;
}

class _CopyWithImpl$Mutation$SceneAddOAt<TRes>
    implements CopyWith$Mutation$SceneAddOAt<TRes> {
  _CopyWithImpl$Mutation$SceneAddOAt(this._instance, this._then);

  final Mutation$SceneAddOAt _instance;

  final TRes Function(Mutation$SceneAddOAt) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneAddO = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SceneAddOAt(
      sceneAddO: sceneAddO == _undefined || sceneAddO == null
          ? _instance.sceneAddO
          : (sceneAddO as Mutation$SceneAddOAt$sceneAddO),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$SceneAddOAt$sceneAddO<TRes> get sceneAddO {
    final local$sceneAddO = _instance.sceneAddO;
    return CopyWith$Mutation$SceneAddOAt$sceneAddO(
      local$sceneAddO,
      (e) => call(sceneAddO: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$SceneAddOAt<TRes>
    implements CopyWith$Mutation$SceneAddOAt<TRes> {
  _CopyWithStubImpl$Mutation$SceneAddOAt(this._res);

  TRes _res;

  call({Mutation$SceneAddOAt$sceneAddO? sceneAddO, String? $__typename}) =>
      _res;

  CopyWith$Mutation$SceneAddOAt$sceneAddO<TRes> get sceneAddO =>
      CopyWith$Mutation$SceneAddOAt$sceneAddO.stub(_res);
}

const documentNodeMutationSceneAddOAt = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SceneAddOAt'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'times')),
          type: ListTypeNode(
            type: NamedTypeNode(
              name: NameNode(value: 'Timestamp'),
              isNonNull: true,
            ),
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
            name: NameNode(value: 'sceneAddO'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'id'),
                value: VariableNode(name: NameNode(value: 'id')),
              ),
              ArgumentNode(
                name: NameNode(value: 'times'),
                value: VariableNode(name: NameNode(value: 'times')),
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
Mutation$SceneAddOAt _parserFn$Mutation$SceneAddOAt(
  Map<String, dynamic> data,
) => Mutation$SceneAddOAt.fromJson(data);
typedef OnMutationCompleted$Mutation$SceneAddOAt = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$SceneAddOAt?,
);

class Options$Mutation$SceneAddOAt
    extends graphql.MutationOptions<Mutation$SceneAddOAt> {
  Options$Mutation$SceneAddOAt({
    String? operationName,
    required Variables$Mutation$SceneAddOAt variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneAddOAt? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneAddOAt? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneAddOAt>? update,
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
                 data == null ? null : _parserFn$Mutation$SceneAddOAt(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneAddOAt,
         parserFn: _parserFn$Mutation$SceneAddOAt,
       );

  final OnMutationCompleted$Mutation$SceneAddOAt? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SceneAddOAt
    extends graphql.WatchQueryOptions<Mutation$SceneAddOAt> {
  WatchOptions$Mutation$SceneAddOAt({
    String? operationName,
    required Variables$Mutation$SceneAddOAt variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneAddOAt? typedOptimisticResult,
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
         document: documentNodeMutationSceneAddOAt,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SceneAddOAt,
       );
}

extension ClientExtension$Mutation$SceneAddOAt on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SceneAddOAt>> mutate$SceneAddOAt(
    Options$Mutation$SceneAddOAt options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SceneAddOAt> watchMutation$SceneAddOAt(
    WatchOptions$Mutation$SceneAddOAt options,
  ) => this.watchMutation(options);
}

class Mutation$SceneAddOAt$HookResult {
  Mutation$SceneAddOAt$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SceneAddOAt runMutation;

  final graphql.QueryResult<Mutation$SceneAddOAt> result;
}

Mutation$SceneAddOAt$HookResult useMutation$SceneAddOAt([
  WidgetOptions$Mutation$SceneAddOAt? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SceneAddOAt(),
  );
  return Mutation$SceneAddOAt$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SceneAddOAt> useWatchMutation$SceneAddOAt(
  WatchOptions$Mutation$SceneAddOAt options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SceneAddOAt
    extends graphql.MutationOptions<Mutation$SceneAddOAt> {
  WidgetOptions$Mutation$SceneAddOAt({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SceneAddOAt? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SceneAddOAt? onCompleted,
    graphql.OnMutationUpdate<Mutation$SceneAddOAt>? update,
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
                 data == null ? null : _parserFn$Mutation$SceneAddOAt(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSceneAddOAt,
         parserFn: _parserFn$Mutation$SceneAddOAt,
       );

  final OnMutationCompleted$Mutation$SceneAddOAt? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SceneAddOAt =
    graphql.MultiSourceResult<Mutation$SceneAddOAt> Function(
      Variables$Mutation$SceneAddOAt, {
      Object? optimisticResult,
      Mutation$SceneAddOAt? typedOptimisticResult,
    });
typedef Builder$Mutation$SceneAddOAt = widgets.Widget Function(
  RunMutation$Mutation$SceneAddOAt,
  graphql.QueryResult<Mutation$SceneAddOAt>?,
);

class Mutation$SceneAddOAt$Widget
    extends graphql_flutter.Mutation<Mutation$SceneAddOAt> {
  Mutation$SceneAddOAt$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SceneAddOAt? options,
    required Builder$Mutation$SceneAddOAt builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$SceneAddOAt(),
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

class Mutation$SceneAddOAt$sceneAddO {
  Mutation$SceneAddOAt$sceneAddO({
    required this.count,
    this.$__typename = 'HistoryMutationResult',
  });

  factory Mutation$SceneAddOAt$sceneAddO.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Mutation$SceneAddOAt$sceneAddO(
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
    if (other is! Mutation$SceneAddOAt$sceneAddO ||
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

extension UtilityExtension$Mutation$SceneAddOAt$sceneAddO
    on Mutation$SceneAddOAt$sceneAddO {
  CopyWith$Mutation$SceneAddOAt$sceneAddO<Mutation$SceneAddOAt$sceneAddO>
  get copyWith => CopyWith$Mutation$SceneAddOAt$sceneAddO(this, (i) => i);
}

abstract class CopyWith$Mutation$SceneAddOAt$sceneAddO<TRes> {
  factory CopyWith$Mutation$SceneAddOAt$sceneAddO(
    Mutation$SceneAddOAt$sceneAddO instance,
    TRes Function(Mutation$SceneAddOAt$sceneAddO) then,
  ) = _CopyWithImpl$Mutation$SceneAddOAt$sceneAddO;

  factory CopyWith$Mutation$SceneAddOAt$sceneAddO.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SceneAddOAt$sceneAddO;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Mutation$SceneAddOAt$sceneAddO<TRes>
    implements CopyWith$Mutation$SceneAddOAt$sceneAddO<TRes> {
  _CopyWithImpl$Mutation$SceneAddOAt$sceneAddO(this._instance, this._then);

  final Mutation$SceneAddOAt$sceneAddO _instance;

  final TRes Function(Mutation$SceneAddOAt$sceneAddO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$SceneAddOAt$sceneAddO(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$SceneAddOAt$sceneAddO<TRes>
    implements CopyWith$Mutation$SceneAddOAt$sceneAddO<TRes> {
  _CopyWithStubImpl$Mutation$SceneAddOAt$sceneAddO(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Query$FindSceneCardsByIds {
  factory Variables$Query$FindSceneCardsByIds({
    List<String>? ids,
    required int per_page,
  }) => Variables$Query$FindSceneCardsByIds._({
    if (ids != null) r'ids': ids,
    r'per_page': per_page,
  });

  Variables$Query$FindSceneCardsByIds._(this._$data);

  factory Variables$Query$FindSceneCardsByIds.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    final l$per_page = data['per_page'];
    result$data['per_page'] = (l$per_page as int);
    return Variables$Query$FindSceneCardsByIds._(result$data);
  }

  Map<String, dynamic> _$data;

  List<String>? get ids => (_$data['ids'] as List<String>?);

  int get per_page => (_$data['per_page'] as int);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    final l$per_page = per_page;
    result$data['per_page'] = l$per_page;
    return result$data;
  }

  CopyWith$Variables$Query$FindSceneCardsByIds<
    Variables$Query$FindSceneCardsByIds
  >
  get copyWith => CopyWith$Variables$Query$FindSceneCardsByIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindSceneCardsByIds ||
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
      l$per_page,
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindSceneCardsByIds<TRes> {
  factory CopyWith$Variables$Query$FindSceneCardsByIds(
    Variables$Query$FindSceneCardsByIds instance,
    TRes Function(Variables$Query$FindSceneCardsByIds) then,
  ) = _CopyWithImpl$Variables$Query$FindSceneCardsByIds;

  factory CopyWith$Variables$Query$FindSceneCardsByIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindSceneCardsByIds;

  TRes call({List<String>? ids, int? per_page});
}

class _CopyWithImpl$Variables$Query$FindSceneCardsByIds<TRes>
    implements CopyWith$Variables$Query$FindSceneCardsByIds<TRes> {
  _CopyWithImpl$Variables$Query$FindSceneCardsByIds(this._instance, this._then);

  final Variables$Query$FindSceneCardsByIds _instance;

  final TRes Function(Variables$Query$FindSceneCardsByIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? ids = _undefined, Object? per_page = _undefined}) => _then(
    Variables$Query$FindSceneCardsByIds._({
      ..._instance._$data,
      if (ids != _undefined) 'ids': (ids as List<String>?),
      if (per_page != _undefined && per_page != null)
        'per_page': (per_page as int),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindSceneCardsByIds<TRes>
    implements CopyWith$Variables$Query$FindSceneCardsByIds<TRes> {
  _CopyWithStubImpl$Variables$Query$FindSceneCardsByIds(this._res);

  TRes _res;

  call({List<String>? ids, int? per_page}) => _res;
}

class Query$FindSceneCardsByIds {
  Query$FindSceneCardsByIds({
    required this.findScenes,
    this.$__typename = 'Query',
  });

  factory Query$FindSceneCardsByIds.fromJson(Map<String, dynamic> json) {
    final l$findScenes = json['findScenes'];
    final l$$__typename = json['__typename'];
    return Query$FindSceneCardsByIds(
      findScenes: Query$FindSceneCardsByIds$findScenes.fromJson(
        (l$findScenes as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindSceneCardsByIds$findScenes findScenes;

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
    if (other is! Query$FindSceneCardsByIds ||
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

extension UtilityExtension$Query$FindSceneCardsByIds
    on Query$FindSceneCardsByIds {
  CopyWith$Query$FindSceneCardsByIds<Query$FindSceneCardsByIds> get copyWith =>
      CopyWith$Query$FindSceneCardsByIds(this, (i) => i);
}

abstract class CopyWith$Query$FindSceneCardsByIds<TRes> {
  factory CopyWith$Query$FindSceneCardsByIds(
    Query$FindSceneCardsByIds instance,
    TRes Function(Query$FindSceneCardsByIds) then,
  ) = _CopyWithImpl$Query$FindSceneCardsByIds;

  factory CopyWith$Query$FindSceneCardsByIds.stub(TRes res) =
      _CopyWithStubImpl$Query$FindSceneCardsByIds;

  TRes call({
    Query$FindSceneCardsByIds$findScenes? findScenes,
    String? $__typename,
  });
  CopyWith$Query$FindSceneCardsByIds$findScenes<TRes> get findScenes;
}

class _CopyWithImpl$Query$FindSceneCardsByIds<TRes>
    implements CopyWith$Query$FindSceneCardsByIds<TRes> {
  _CopyWithImpl$Query$FindSceneCardsByIds(this._instance, this._then);

  final Query$FindSceneCardsByIds _instance;

  final TRes Function(Query$FindSceneCardsByIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindSceneCardsByIds(
      findScenes: findScenes == _undefined || findScenes == null
          ? _instance.findScenes
          : (findScenes as Query$FindSceneCardsByIds$findScenes),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindSceneCardsByIds$findScenes<TRes> get findScenes {
    final local$findScenes = _instance.findScenes;
    return CopyWith$Query$FindSceneCardsByIds$findScenes(
      local$findScenes,
      (e) => call(findScenes: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindSceneCardsByIds<TRes>
    implements CopyWith$Query$FindSceneCardsByIds<TRes> {
  _CopyWithStubImpl$Query$FindSceneCardsByIds(this._res);

  TRes _res;

  call({
    Query$FindSceneCardsByIds$findScenes? findScenes,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FindSceneCardsByIds$findScenes<TRes> get findScenes =>
      CopyWith$Query$FindSceneCardsByIds$findScenes.stub(_res);
}

const documentNodeQueryFindSceneCardsByIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindSceneCardsByIds'),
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
          type: NamedTypeNode(name: NameNode(value: 'Int'), isNonNull: true),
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
    fragmentDefinitionSceneCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionPerformerRef,
  ],
);
Query$FindSceneCardsByIds _parserFn$Query$FindSceneCardsByIds(
  Map<String, dynamic> data,
) => Query$FindSceneCardsByIds.fromJson(data);
typedef OnQueryComplete$Query$FindSceneCardsByIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindSceneCardsByIds?,
);

class Options$Query$FindSceneCardsByIds
    extends graphql.QueryOptions<Query$FindSceneCardsByIds> {
  Options$Query$FindSceneCardsByIds({
    String? operationName,
    required Variables$Query$FindSceneCardsByIds variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindSceneCardsByIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindSceneCardsByIds? onComplete,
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
                 data == null
                     ? null
                     : _parserFn$Query$FindSceneCardsByIds(data),
               ),
         onError: onError,
         document: documentNodeQueryFindSceneCardsByIds,
         parserFn: _parserFn$Query$FindSceneCardsByIds,
       );

  final OnQueryComplete$Query$FindSceneCardsByIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindSceneCardsByIds
    extends graphql.WatchQueryOptions<Query$FindSceneCardsByIds> {
  WatchOptions$Query$FindSceneCardsByIds({
    String? operationName,
    required Variables$Query$FindSceneCardsByIds variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindSceneCardsByIds? typedOptimisticResult,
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
         document: documentNodeQueryFindSceneCardsByIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindSceneCardsByIds,
       );
}

class FetchMoreOptions$Query$FindSceneCardsByIds
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindSceneCardsByIds({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FindSceneCardsByIds variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFindSceneCardsByIds,
       );
}

extension ClientExtension$Query$FindSceneCardsByIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindSceneCardsByIds>>
  query$FindSceneCardsByIds(Options$Query$FindSceneCardsByIds options) async =>
      await this.query(options);

  graphql.ObservableQuery<Query$FindSceneCardsByIds>
  watchQuery$FindSceneCardsByIds(
    WatchOptions$Query$FindSceneCardsByIds options,
  ) => this.watchQuery(options);

  void writeQuery$FindSceneCardsByIds({
    required Query$FindSceneCardsByIds data,
    required Variables$Query$FindSceneCardsByIds variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFindSceneCardsByIds,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindSceneCardsByIds? readQuery$FindSceneCardsByIds({
    required Variables$Query$FindSceneCardsByIds variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindSceneCardsByIds,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindSceneCardsByIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindSceneCardsByIds>
useQuery$FindSceneCardsByIds(Options$Query$FindSceneCardsByIds options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$FindSceneCardsByIds>
useWatchQuery$FindSceneCardsByIds(
  WatchOptions$Query$FindSceneCardsByIds options,
) => graphql_flutter.useWatchQuery(options);

class Query$FindSceneCardsByIds$Widget
    extends graphql_flutter.Query<Query$FindSceneCardsByIds> {
  Query$FindSceneCardsByIds$Widget({
    widgets.Key? key,
    required Options$Query$FindSceneCardsByIds options,
    required graphql_flutter.QueryBuilder<Query$FindSceneCardsByIds> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Query$FindSceneCardsByIds$findScenes {
  Query$FindSceneCardsByIds$findScenes({
    required this.scenes,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$FindSceneCardsByIds$findScenes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$scenes = json['scenes'];
    final l$$__typename = json['__typename'];
    return Query$FindSceneCardsByIds$findScenes(
      scenes: (l$scenes as List<dynamic>)
          .map((e) => Fragment$SceneCard.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$SceneCard> scenes;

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
    if (other is! Query$FindSceneCardsByIds$findScenes ||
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

extension UtilityExtension$Query$FindSceneCardsByIds$findScenes
    on Query$FindSceneCardsByIds$findScenes {
  CopyWith$Query$FindSceneCardsByIds$findScenes<
    Query$FindSceneCardsByIds$findScenes
  >
  get copyWith => CopyWith$Query$FindSceneCardsByIds$findScenes(this, (i) => i);
}

abstract class CopyWith$Query$FindSceneCardsByIds$findScenes<TRes> {
  factory CopyWith$Query$FindSceneCardsByIds$findScenes(
    Query$FindSceneCardsByIds$findScenes instance,
    TRes Function(Query$FindSceneCardsByIds$findScenes) then,
  ) = _CopyWithImpl$Query$FindSceneCardsByIds$findScenes;

  factory CopyWith$Query$FindSceneCardsByIds$findScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$FindSceneCardsByIds$findScenes;

  TRes call({List<Fragment$SceneCard>? scenes, String? $__typename});
  TRes scenes(
    Iterable<Fragment$SceneCard> Function(
      Iterable<CopyWith$Fragment$SceneCard<Fragment$SceneCard>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindSceneCardsByIds$findScenes<TRes>
    implements CopyWith$Query$FindSceneCardsByIds$findScenes<TRes> {
  _CopyWithImpl$Query$FindSceneCardsByIds$findScenes(
    this._instance,
    this._then,
  );

  final Query$FindSceneCardsByIds$findScenes _instance;

  final TRes Function(Query$FindSceneCardsByIds$findScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? scenes = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindSceneCardsByIds$findScenes(
          scenes: scenes == _undefined || scenes == null
              ? _instance.scenes
              : (scenes as List<Fragment$SceneCard>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes scenes(
    Iterable<Fragment$SceneCard> Function(
      Iterable<CopyWith$Fragment$SceneCard<Fragment$SceneCard>>,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map((e) => CopyWith$Fragment$SceneCard(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindSceneCardsByIds$findScenes<TRes>
    implements CopyWith$Query$FindSceneCardsByIds$findScenes<TRes> {
  _CopyWithStubImpl$Query$FindSceneCardsByIds$findScenes(this._res);

  TRes _res;

  call({List<Fragment$SceneCard>? scenes, String? $__typename}) => _res;

  scenes(_fn) => _res;
}
