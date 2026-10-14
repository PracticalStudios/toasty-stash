import '../../schema/types/filters.graphql.dart';
import '../../schema/types/metadata.graphql.dart';
import '../../schema/types/scraper.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

import 'scrape.graphql.dart';

class Fragment$DuplicateSceneFile {
  Fragment$DuplicateSceneFile({
    required this.id,
    required this.path,
    required this.size,
    required this.mod_time,
    required this.width,
    required this.height,
    required this.duration,
    required this.video_codec,
    required this.bit_rate,
    this.$__typename = 'VideoFile',
  });

  factory Fragment$DuplicateSceneFile.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$path = json['path'];
    final l$size = json['size'];
    final l$mod_time = json['mod_time'];
    final l$width = json['width'];
    final l$height = json['height'];
    final l$duration = json['duration'];
    final l$video_codec = json['video_codec'];
    final l$bit_rate = json['bit_rate'];
    final l$$__typename = json['__typename'];
    return Fragment$DuplicateSceneFile(
      id: (l$id as String),
      path: (l$path as String),
      size: int64FromJson(l$size),
      mod_time: timeFromJson(l$mod_time),
      width: (l$width as int),
      height: (l$height as int),
      duration: (l$duration as num).toDouble(),
      video_codec: (l$video_codec as String),
      bit_rate: (l$bit_rate as int),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String path;

  final int size;

  final DateTime mod_time;

  final int width;

  final int height;

  final double duration;

  final String video_codec;

  final int bit_rate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$path = path;
    _resultData['path'] = l$path;
    final l$size = size;
    _resultData['size'] = int64ToJson(l$size);
    final l$mod_time = mod_time;
    _resultData['mod_time'] = timeToJson(l$mod_time);
    final l$width = width;
    _resultData['width'] = l$width;
    final l$height = height;
    _resultData['height'] = l$height;
    final l$duration = duration;
    _resultData['duration'] = l$duration;
    final l$video_codec = video_codec;
    _resultData['video_codec'] = l$video_codec;
    final l$bit_rate = bit_rate;
    _resultData['bit_rate'] = l$bit_rate;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$path = path;
    final l$size = size;
    final l$mod_time = mod_time;
    final l$width = width;
    final l$height = height;
    final l$duration = duration;
    final l$video_codec = video_codec;
    final l$bit_rate = bit_rate;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$path,
      l$size,
      l$mod_time,
      l$width,
      l$height,
      l$duration,
      l$video_codec,
      l$bit_rate,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$DuplicateSceneFile ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
      return false;
    }
    final l$size = size;
    final lOther$size = other.size;
    if (l$size != lOther$size) {
      return false;
    }
    final l$mod_time = mod_time;
    final lOther$mod_time = other.mod_time;
    if (l$mod_time != lOther$mod_time) {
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
    final l$duration = duration;
    final lOther$duration = other.duration;
    if (l$duration != lOther$duration) {
      return false;
    }
    final l$video_codec = video_codec;
    final lOther$video_codec = other.video_codec;
    if (l$video_codec != lOther$video_codec) {
      return false;
    }
    final l$bit_rate = bit_rate;
    final lOther$bit_rate = other.bit_rate;
    if (l$bit_rate != lOther$bit_rate) {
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

extension UtilityExtension$Fragment$DuplicateSceneFile
    on Fragment$DuplicateSceneFile {
  CopyWith$Fragment$DuplicateSceneFile<Fragment$DuplicateSceneFile>
  get copyWith => CopyWith$Fragment$DuplicateSceneFile(this, (i) => i);
}

abstract class CopyWith$Fragment$DuplicateSceneFile<TRes> {
  factory CopyWith$Fragment$DuplicateSceneFile(
    Fragment$DuplicateSceneFile instance,
    TRes Function(Fragment$DuplicateSceneFile) then,
  ) = _CopyWithImpl$Fragment$DuplicateSceneFile;

  factory CopyWith$Fragment$DuplicateSceneFile.stub(TRes res) =
      _CopyWithStubImpl$Fragment$DuplicateSceneFile;

  TRes call({
    String? id,
    String? path,
    int? size,
    DateTime? mod_time,
    int? width,
    int? height,
    double? duration,
    String? video_codec,
    int? bit_rate,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$DuplicateSceneFile<TRes>
    implements CopyWith$Fragment$DuplicateSceneFile<TRes> {
  _CopyWithImpl$Fragment$DuplicateSceneFile(this._instance, this._then);

  final Fragment$DuplicateSceneFile _instance;

  final TRes Function(Fragment$DuplicateSceneFile) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? path = _undefined,
    Object? size = _undefined,
    Object? mod_time = _undefined,
    Object? width = _undefined,
    Object? height = _undefined,
    Object? duration = _undefined,
    Object? video_codec = _undefined,
    Object? bit_rate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$DuplicateSceneFile(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      size: size == _undefined || size == null ? _instance.size : (size as int),
      mod_time: mod_time == _undefined || mod_time == null
          ? _instance.mod_time
          : (mod_time as DateTime),
      width: width == _undefined || width == null
          ? _instance.width
          : (width as int),
      height: height == _undefined || height == null
          ? _instance.height
          : (height as int),
      duration: duration == _undefined || duration == null
          ? _instance.duration
          : (duration as double),
      video_codec: video_codec == _undefined || video_codec == null
          ? _instance.video_codec
          : (video_codec as String),
      bit_rate: bit_rate == _undefined || bit_rate == null
          ? _instance.bit_rate
          : (bit_rate as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$DuplicateSceneFile<TRes>
    implements CopyWith$Fragment$DuplicateSceneFile<TRes> {
  _CopyWithStubImpl$Fragment$DuplicateSceneFile(this._res);

  TRes _res;

  call({
    String? id,
    String? path,
    int? size,
    DateTime? mod_time,
    int? width,
    int? height,
    double? duration,
    String? video_codec,
    int? bit_rate,
    String? $__typename,
  }) => _res;
}

const fragmentDefinitionDuplicateSceneFile = FragmentDefinitionNode(
  name: NameNode(value: 'DuplicateSceneFile'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'VideoFile'), isNonNull: false),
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
        name: NameNode(value: 'path'),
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
        name: NameNode(value: 'mod_time'),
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
        name: NameNode(value: 'duration'),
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
        name: NameNode(value: 'bit_rate'),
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
const documentNodeFragmentDuplicateSceneFile = DocumentNode(
  definitions: [fragmentDefinitionDuplicateSceneFile],
);

extension ClientExtension$Fragment$DuplicateSceneFile on graphql.GraphQLClient {
  void writeFragment$DuplicateSceneFile({
    required Fragment$DuplicateSceneFile data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'DuplicateSceneFile',
        document: documentNodeFragmentDuplicateSceneFile,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$DuplicateSceneFile? readFragment$DuplicateSceneFile({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'DuplicateSceneFile',
          document: documentNodeFragmentDuplicateSceneFile,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$DuplicateSceneFile.fromJson(result);
  }
}

class Fragment$DuplicateSceneData {
  Fragment$DuplicateSceneData({
    required this.id,
    this.title,
    required this.organized,
    this.o_counter,
    required this.paths,
    required this.files,
    required this.tags,
    required this.performers,
    required this.galleries,
    required this.scene_markers,
    required this.groups,
    this.$__typename = 'Scene',
  });

  factory Fragment$DuplicateSceneData.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$organized = json['organized'];
    final l$o_counter = json['o_counter'];
    final l$paths = json['paths'];
    final l$files = json['files'];
    final l$tags = json['tags'];
    final l$performers = json['performers'];
    final l$galleries = json['galleries'];
    final l$scene_markers = json['scene_markers'];
    final l$groups = json['groups'];
    final l$$__typename = json['__typename'];
    return Fragment$DuplicateSceneData(
      id: (l$id as String),
      title: (l$title as String?),
      organized: (l$organized as bool),
      o_counter: (l$o_counter as int?),
      paths: Fragment$DuplicateSceneData$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$DuplicateSceneFile.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Fragment$DuplicateSceneData$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Fragment$DuplicateSceneData$performers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Fragment$DuplicateSceneData$galleries.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      scene_markers: (l$scene_markers as List<dynamic>)
          .map(
            (e) => Fragment$DuplicateSceneData$scene_markers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      groups: (l$groups as List<dynamic>)
          .map(
            (e) => Fragment$DuplicateSceneData$groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final bool organized;

  final int? o_counter;

  final Fragment$DuplicateSceneData$paths paths;

  final List<Fragment$DuplicateSceneFile> files;

  final List<Fragment$DuplicateSceneData$tags> tags;

  final List<Fragment$DuplicateSceneData$performers> performers;

  final List<Fragment$DuplicateSceneData$galleries> galleries;

  final List<Fragment$DuplicateSceneData$scene_markers> scene_markers;

  final List<Fragment$DuplicateSceneData$groups> groups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$organized = organized;
    _resultData['organized'] = l$organized;
    final l$o_counter = o_counter;
    _resultData['o_counter'] = l$o_counter;
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.map((e) => e.toJson()).toList();
    final l$scene_markers = scene_markers;
    _resultData['scene_markers'] = l$scene_markers
        .map((e) => e.toJson())
        .toList();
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
    final l$organized = organized;
    final l$o_counter = o_counter;
    final l$paths = paths;
    final l$files = files;
    final l$tags = tags;
    final l$performers = performers;
    final l$galleries = galleries;
    final l$scene_markers = scene_markers;
    final l$groups = groups;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$organized,
      l$o_counter,
      l$paths,
      Object.hashAll(l$files.map((v) => v)),
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$performers.map((v) => v)),
      Object.hashAll(l$galleries.map((v) => v)),
      Object.hashAll(l$scene_markers.map((v) => v)),
      Object.hashAll(l$groups.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$DuplicateSceneData ||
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

extension UtilityExtension$Fragment$DuplicateSceneData
    on Fragment$DuplicateSceneData {
  CopyWith$Fragment$DuplicateSceneData<Fragment$DuplicateSceneData>
  get copyWith => CopyWith$Fragment$DuplicateSceneData(this, (i) => i);
}

abstract class CopyWith$Fragment$DuplicateSceneData<TRes> {
  factory CopyWith$Fragment$DuplicateSceneData(
    Fragment$DuplicateSceneData instance,
    TRes Function(Fragment$DuplicateSceneData) then,
  ) = _CopyWithImpl$Fragment$DuplicateSceneData;

  factory CopyWith$Fragment$DuplicateSceneData.stub(TRes res) =
      _CopyWithStubImpl$Fragment$DuplicateSceneData;

  TRes call({
    String? id,
    String? title,
    bool? organized,
    int? o_counter,
    Fragment$DuplicateSceneData$paths? paths,
    List<Fragment$DuplicateSceneFile>? files,
    List<Fragment$DuplicateSceneData$tags>? tags,
    List<Fragment$DuplicateSceneData$performers>? performers,
    List<Fragment$DuplicateSceneData$galleries>? galleries,
    List<Fragment$DuplicateSceneData$scene_markers>? scene_markers,
    List<Fragment$DuplicateSceneData$groups>? groups,
    String? $__typename,
  });
  CopyWith$Fragment$DuplicateSceneData$paths<TRes> get paths;
  TRes files(
    Iterable<Fragment$DuplicateSceneFile> Function(
      Iterable<
        CopyWith$Fragment$DuplicateSceneFile<Fragment$DuplicateSceneFile>
      >,
    )
    _fn,
  );
  TRes tags(
    Iterable<Fragment$DuplicateSceneData$tags> Function(
      Iterable<
        CopyWith$Fragment$DuplicateSceneData$tags<
          Fragment$DuplicateSceneData$tags
        >
      >,
    )
    _fn,
  );
  TRes performers(
    Iterable<Fragment$DuplicateSceneData$performers> Function(
      Iterable<
        CopyWith$Fragment$DuplicateSceneData$performers<
          Fragment$DuplicateSceneData$performers
        >
      >,
    )
    _fn,
  );
  TRes galleries(
    Iterable<Fragment$DuplicateSceneData$galleries> Function(
      Iterable<
        CopyWith$Fragment$DuplicateSceneData$galleries<
          Fragment$DuplicateSceneData$galleries
        >
      >,
    )
    _fn,
  );
  TRes scene_markers(
    Iterable<Fragment$DuplicateSceneData$scene_markers> Function(
      Iterable<
        CopyWith$Fragment$DuplicateSceneData$scene_markers<
          Fragment$DuplicateSceneData$scene_markers
        >
      >,
    )
    _fn,
  );
  TRes groups(
    Iterable<Fragment$DuplicateSceneData$groups> Function(
      Iterable<
        CopyWith$Fragment$DuplicateSceneData$groups<
          Fragment$DuplicateSceneData$groups
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$DuplicateSceneData<TRes>
    implements CopyWith$Fragment$DuplicateSceneData<TRes> {
  _CopyWithImpl$Fragment$DuplicateSceneData(this._instance, this._then);

  final Fragment$DuplicateSceneData _instance;

  final TRes Function(Fragment$DuplicateSceneData) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? organized = _undefined,
    Object? o_counter = _undefined,
    Object? paths = _undefined,
    Object? files = _undefined,
    Object? tags = _undefined,
    Object? performers = _undefined,
    Object? galleries = _undefined,
    Object? scene_markers = _undefined,
    Object? groups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$DuplicateSceneData(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      organized: organized == _undefined || organized == null
          ? _instance.organized
          : (organized as bool),
      o_counter: o_counter == _undefined
          ? _instance.o_counter
          : (o_counter as int?),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$DuplicateSceneData$paths),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$DuplicateSceneFile>),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$DuplicateSceneData$tags>),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers as List<Fragment$DuplicateSceneData$performers>),
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Fragment$DuplicateSceneData$galleries>),
      scene_markers: scene_markers == _undefined || scene_markers == null
          ? _instance.scene_markers
          : (scene_markers as List<Fragment$DuplicateSceneData$scene_markers>),
      groups: groups == _undefined || groups == null
          ? _instance.groups
          : (groups as List<Fragment$DuplicateSceneData$groups>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$DuplicateSceneData$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$DuplicateSceneData$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  TRes files(
    Iterable<Fragment$DuplicateSceneFile> Function(
      Iterable<
        CopyWith$Fragment$DuplicateSceneFile<Fragment$DuplicateSceneFile>
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$DuplicateSceneFile(e, (i) => i),
      ),
    ).toList(),
  );

  TRes tags(
    Iterable<Fragment$DuplicateSceneData$tags> Function(
      Iterable<
        CopyWith$Fragment$DuplicateSceneData$tags<
          Fragment$DuplicateSceneData$tags
        >
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$DuplicateSceneData$tags(e, (i) => i),
      ),
    ).toList(),
  );

  TRes performers(
    Iterable<Fragment$DuplicateSceneData$performers> Function(
      Iterable<
        CopyWith$Fragment$DuplicateSceneData$performers<
          Fragment$DuplicateSceneData$performers
        >
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Fragment$DuplicateSceneData$performers(e, (i) => i),
      ),
    ).toList(),
  );

  TRes galleries(
    Iterable<Fragment$DuplicateSceneData$galleries> Function(
      Iterable<
        CopyWith$Fragment$DuplicateSceneData$galleries<
          Fragment$DuplicateSceneData$galleries
        >
      >,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) => CopyWith$Fragment$DuplicateSceneData$galleries(e, (i) => i),
      ),
    ).toList(),
  );

  TRes scene_markers(
    Iterable<Fragment$DuplicateSceneData$scene_markers> Function(
      Iterable<
        CopyWith$Fragment$DuplicateSceneData$scene_markers<
          Fragment$DuplicateSceneData$scene_markers
        >
      >,
    )
    _fn,
  ) => call(
    scene_markers: _fn(
      _instance.scene_markers.map(
        (e) => CopyWith$Fragment$DuplicateSceneData$scene_markers(e, (i) => i),
      ),
    ).toList(),
  );

  TRes groups(
    Iterable<Fragment$DuplicateSceneData$groups> Function(
      Iterable<
        CopyWith$Fragment$DuplicateSceneData$groups<
          Fragment$DuplicateSceneData$groups
        >
      >,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map(
        (e) => CopyWith$Fragment$DuplicateSceneData$groups(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$DuplicateSceneData<TRes>
    implements CopyWith$Fragment$DuplicateSceneData<TRes> {
  _CopyWithStubImpl$Fragment$DuplicateSceneData(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    bool? organized,
    int? o_counter,
    Fragment$DuplicateSceneData$paths? paths,
    List<Fragment$DuplicateSceneFile>? files,
    List<Fragment$DuplicateSceneData$tags>? tags,
    List<Fragment$DuplicateSceneData$performers>? performers,
    List<Fragment$DuplicateSceneData$galleries>? galleries,
    List<Fragment$DuplicateSceneData$scene_markers>? scene_markers,
    List<Fragment$DuplicateSceneData$groups>? groups,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$DuplicateSceneData$paths<TRes> get paths =>
      CopyWith$Fragment$DuplicateSceneData$paths.stub(_res);

  files(_fn) => _res;

  tags(_fn) => _res;

  performers(_fn) => _res;

  galleries(_fn) => _res;

  scene_markers(_fn) => _res;

  groups(_fn) => _res;
}

const fragmentDefinitionDuplicateSceneData = FragmentDefinitionNode(
  name: NameNode(value: 'DuplicateSceneData'),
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
        name: NameNode(value: 'files'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'DuplicateSceneFile'),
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
        name: NameNode(value: 'groups'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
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
const documentNodeFragmentDuplicateSceneData = DocumentNode(
  definitions: [
    fragmentDefinitionDuplicateSceneData,
    fragmentDefinitionDuplicateSceneFile,
  ],
);

extension ClientExtension$Fragment$DuplicateSceneData on graphql.GraphQLClient {
  void writeFragment$DuplicateSceneData({
    required Fragment$DuplicateSceneData data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'DuplicateSceneData',
        document: documentNodeFragmentDuplicateSceneData,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$DuplicateSceneData? readFragment$DuplicateSceneData({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'DuplicateSceneData',
          document: documentNodeFragmentDuplicateSceneData,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$DuplicateSceneData.fromJson(result);
  }
}

class Fragment$DuplicateSceneData$paths {
  Fragment$DuplicateSceneData$paths({
    this.screenshot,
    this.$__typename = 'ScenePathsType',
  });

  factory Fragment$DuplicateSceneData$paths.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$screenshot = json['screenshot'];
    final l$$__typename = json['__typename'];
    return Fragment$DuplicateSceneData$paths(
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
    if (other is! Fragment$DuplicateSceneData$paths ||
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

extension UtilityExtension$Fragment$DuplicateSceneData$paths
    on Fragment$DuplicateSceneData$paths {
  CopyWith$Fragment$DuplicateSceneData$paths<Fragment$DuplicateSceneData$paths>
  get copyWith => CopyWith$Fragment$DuplicateSceneData$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$DuplicateSceneData$paths<TRes> {
  factory CopyWith$Fragment$DuplicateSceneData$paths(
    Fragment$DuplicateSceneData$paths instance,
    TRes Function(Fragment$DuplicateSceneData$paths) then,
  ) = _CopyWithImpl$Fragment$DuplicateSceneData$paths;

  factory CopyWith$Fragment$DuplicateSceneData$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$DuplicateSceneData$paths;

  TRes call({String? screenshot, String? $__typename});
}

class _CopyWithImpl$Fragment$DuplicateSceneData$paths<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$paths<TRes> {
  _CopyWithImpl$Fragment$DuplicateSceneData$paths(this._instance, this._then);

  final Fragment$DuplicateSceneData$paths _instance;

  final TRes Function(Fragment$DuplicateSceneData$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? screenshot = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$DuplicateSceneData$paths(
      screenshot: screenshot == _undefined
          ? _instance.screenshot
          : (screenshot as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$DuplicateSceneData$paths<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$paths<TRes> {
  _CopyWithStubImpl$Fragment$DuplicateSceneData$paths(this._res);

  TRes _res;

  call({String? screenshot, String? $__typename}) => _res;
}

class Fragment$DuplicateSceneData$tags {
  Fragment$DuplicateSceneData$tags({
    required this.id,
    this.$__typename = 'Tag',
  });

  factory Fragment$DuplicateSceneData$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$DuplicateSceneData$tags(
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
    if (other is! Fragment$DuplicateSceneData$tags ||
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

extension UtilityExtension$Fragment$DuplicateSceneData$tags
    on Fragment$DuplicateSceneData$tags {
  CopyWith$Fragment$DuplicateSceneData$tags<Fragment$DuplicateSceneData$tags>
  get copyWith => CopyWith$Fragment$DuplicateSceneData$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$DuplicateSceneData$tags<TRes> {
  factory CopyWith$Fragment$DuplicateSceneData$tags(
    Fragment$DuplicateSceneData$tags instance,
    TRes Function(Fragment$DuplicateSceneData$tags) then,
  ) = _CopyWithImpl$Fragment$DuplicateSceneData$tags;

  factory CopyWith$Fragment$DuplicateSceneData$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$DuplicateSceneData$tags;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$DuplicateSceneData$tags<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$tags<TRes> {
  _CopyWithImpl$Fragment$DuplicateSceneData$tags(this._instance, this._then);

  final Fragment$DuplicateSceneData$tags _instance;

  final TRes Function(Fragment$DuplicateSceneData$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$DuplicateSceneData$tags(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$DuplicateSceneData$tags<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$tags<TRes> {
  _CopyWithStubImpl$Fragment$DuplicateSceneData$tags(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Fragment$DuplicateSceneData$performers {
  Fragment$DuplicateSceneData$performers({
    required this.id,
    this.$__typename = 'Performer',
  });

  factory Fragment$DuplicateSceneData$performers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$DuplicateSceneData$performers(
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
    if (other is! Fragment$DuplicateSceneData$performers ||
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

extension UtilityExtension$Fragment$DuplicateSceneData$performers
    on Fragment$DuplicateSceneData$performers {
  CopyWith$Fragment$DuplicateSceneData$performers<
    Fragment$DuplicateSceneData$performers
  >
  get copyWith =>
      CopyWith$Fragment$DuplicateSceneData$performers(this, (i) => i);
}

abstract class CopyWith$Fragment$DuplicateSceneData$performers<TRes> {
  factory CopyWith$Fragment$DuplicateSceneData$performers(
    Fragment$DuplicateSceneData$performers instance,
    TRes Function(Fragment$DuplicateSceneData$performers) then,
  ) = _CopyWithImpl$Fragment$DuplicateSceneData$performers;

  factory CopyWith$Fragment$DuplicateSceneData$performers.stub(TRes res) =
      _CopyWithStubImpl$Fragment$DuplicateSceneData$performers;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$DuplicateSceneData$performers<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$performers<TRes> {
  _CopyWithImpl$Fragment$DuplicateSceneData$performers(
    this._instance,
    this._then,
  );

  final Fragment$DuplicateSceneData$performers _instance;

  final TRes Function(Fragment$DuplicateSceneData$performers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$DuplicateSceneData$performers(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$DuplicateSceneData$performers<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$performers<TRes> {
  _CopyWithStubImpl$Fragment$DuplicateSceneData$performers(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Fragment$DuplicateSceneData$galleries {
  Fragment$DuplicateSceneData$galleries({
    required this.id,
    this.$__typename = 'Gallery',
  });

  factory Fragment$DuplicateSceneData$galleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$DuplicateSceneData$galleries(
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
    if (other is! Fragment$DuplicateSceneData$galleries ||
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

extension UtilityExtension$Fragment$DuplicateSceneData$galleries
    on Fragment$DuplicateSceneData$galleries {
  CopyWith$Fragment$DuplicateSceneData$galleries<
    Fragment$DuplicateSceneData$galleries
  >
  get copyWith =>
      CopyWith$Fragment$DuplicateSceneData$galleries(this, (i) => i);
}

abstract class CopyWith$Fragment$DuplicateSceneData$galleries<TRes> {
  factory CopyWith$Fragment$DuplicateSceneData$galleries(
    Fragment$DuplicateSceneData$galleries instance,
    TRes Function(Fragment$DuplicateSceneData$galleries) then,
  ) = _CopyWithImpl$Fragment$DuplicateSceneData$galleries;

  factory CopyWith$Fragment$DuplicateSceneData$galleries.stub(TRes res) =
      _CopyWithStubImpl$Fragment$DuplicateSceneData$galleries;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$DuplicateSceneData$galleries<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$galleries<TRes> {
  _CopyWithImpl$Fragment$DuplicateSceneData$galleries(
    this._instance,
    this._then,
  );

  final Fragment$DuplicateSceneData$galleries _instance;

  final TRes Function(Fragment$DuplicateSceneData$galleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$DuplicateSceneData$galleries(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$DuplicateSceneData$galleries<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$galleries<TRes> {
  _CopyWithStubImpl$Fragment$DuplicateSceneData$galleries(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Fragment$DuplicateSceneData$scene_markers {
  Fragment$DuplicateSceneData$scene_markers({
    required this.id,
    this.$__typename = 'SceneMarker',
  });

  factory Fragment$DuplicateSceneData$scene_markers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$DuplicateSceneData$scene_markers(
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
    if (other is! Fragment$DuplicateSceneData$scene_markers ||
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

extension UtilityExtension$Fragment$DuplicateSceneData$scene_markers
    on Fragment$DuplicateSceneData$scene_markers {
  CopyWith$Fragment$DuplicateSceneData$scene_markers<
    Fragment$DuplicateSceneData$scene_markers
  >
  get copyWith =>
      CopyWith$Fragment$DuplicateSceneData$scene_markers(this, (i) => i);
}

abstract class CopyWith$Fragment$DuplicateSceneData$scene_markers<TRes> {
  factory CopyWith$Fragment$DuplicateSceneData$scene_markers(
    Fragment$DuplicateSceneData$scene_markers instance,
    TRes Function(Fragment$DuplicateSceneData$scene_markers) then,
  ) = _CopyWithImpl$Fragment$DuplicateSceneData$scene_markers;

  factory CopyWith$Fragment$DuplicateSceneData$scene_markers.stub(TRes res) =
      _CopyWithStubImpl$Fragment$DuplicateSceneData$scene_markers;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$DuplicateSceneData$scene_markers<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$scene_markers<TRes> {
  _CopyWithImpl$Fragment$DuplicateSceneData$scene_markers(
    this._instance,
    this._then,
  );

  final Fragment$DuplicateSceneData$scene_markers _instance;

  final TRes Function(Fragment$DuplicateSceneData$scene_markers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$DuplicateSceneData$scene_markers(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$DuplicateSceneData$scene_markers<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$scene_markers<TRes> {
  _CopyWithStubImpl$Fragment$DuplicateSceneData$scene_markers(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Fragment$DuplicateSceneData$groups {
  Fragment$DuplicateSceneData$groups({
    required this.group,
    this.$__typename = 'SceneGroup',
  });

  factory Fragment$DuplicateSceneData$groups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Fragment$DuplicateSceneData$groups(
      group: Fragment$DuplicateSceneData$groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$DuplicateSceneData$groups$group group;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$group = group;
    _resultData['group'] = l$group.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$group = group;
    final l$$__typename = $__typename;
    return Object.hashAll([l$group, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$DuplicateSceneData$groups ||
        runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$DuplicateSceneData$groups
    on Fragment$DuplicateSceneData$groups {
  CopyWith$Fragment$DuplicateSceneData$groups<
    Fragment$DuplicateSceneData$groups
  >
  get copyWith => CopyWith$Fragment$DuplicateSceneData$groups(this, (i) => i);
}

abstract class CopyWith$Fragment$DuplicateSceneData$groups<TRes> {
  factory CopyWith$Fragment$DuplicateSceneData$groups(
    Fragment$DuplicateSceneData$groups instance,
    TRes Function(Fragment$DuplicateSceneData$groups) then,
  ) = _CopyWithImpl$Fragment$DuplicateSceneData$groups;

  factory CopyWith$Fragment$DuplicateSceneData$groups.stub(TRes res) =
      _CopyWithStubImpl$Fragment$DuplicateSceneData$groups;

  TRes call({
    Fragment$DuplicateSceneData$groups$group? group,
    String? $__typename,
  });
  CopyWith$Fragment$DuplicateSceneData$groups$group<TRes> get group;
}

class _CopyWithImpl$Fragment$DuplicateSceneData$groups<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$groups<TRes> {
  _CopyWithImpl$Fragment$DuplicateSceneData$groups(this._instance, this._then);

  final Fragment$DuplicateSceneData$groups _instance;

  final TRes Function(Fragment$DuplicateSceneData$groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? group = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$DuplicateSceneData$groups(
          group: group == _undefined || group == null
              ? _instance.group
              : (group as Fragment$DuplicateSceneData$groups$group),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Fragment$DuplicateSceneData$groups$group<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Fragment$DuplicateSceneData$groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$DuplicateSceneData$groups<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$groups<TRes> {
  _CopyWithStubImpl$Fragment$DuplicateSceneData$groups(this._res);

  TRes _res;

  call({
    Fragment$DuplicateSceneData$groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$DuplicateSceneData$groups$group<TRes> get group =>
      CopyWith$Fragment$DuplicateSceneData$groups$group.stub(_res);
}

class Fragment$DuplicateSceneData$groups$group {
  Fragment$DuplicateSceneData$groups$group({
    required this.id,
    this.$__typename = 'Group',
  });

  factory Fragment$DuplicateSceneData$groups$group.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$DuplicateSceneData$groups$group(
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
    if (other is! Fragment$DuplicateSceneData$groups$group ||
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

extension UtilityExtension$Fragment$DuplicateSceneData$groups$group
    on Fragment$DuplicateSceneData$groups$group {
  CopyWith$Fragment$DuplicateSceneData$groups$group<
    Fragment$DuplicateSceneData$groups$group
  >
  get copyWith =>
      CopyWith$Fragment$DuplicateSceneData$groups$group(this, (i) => i);
}

abstract class CopyWith$Fragment$DuplicateSceneData$groups$group<TRes> {
  factory CopyWith$Fragment$DuplicateSceneData$groups$group(
    Fragment$DuplicateSceneData$groups$group instance,
    TRes Function(Fragment$DuplicateSceneData$groups$group) then,
  ) = _CopyWithImpl$Fragment$DuplicateSceneData$groups$group;

  factory CopyWith$Fragment$DuplicateSceneData$groups$group.stub(TRes res) =
      _CopyWithStubImpl$Fragment$DuplicateSceneData$groups$group;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$DuplicateSceneData$groups$group<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$groups$group<TRes> {
  _CopyWithImpl$Fragment$DuplicateSceneData$groups$group(
    this._instance,
    this._then,
  );

  final Fragment$DuplicateSceneData$groups$group _instance;

  final TRes Function(Fragment$DuplicateSceneData$groups$group) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$DuplicateSceneData$groups$group(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$DuplicateSceneData$groups$group<TRes>
    implements CopyWith$Fragment$DuplicateSceneData$groups$group<TRes> {
  _CopyWithStubImpl$Fragment$DuplicateSceneData$groups$group(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Fragment$ScrapedTagData {
  Fragment$ScrapedTagData({
    this.stored_id,
    required this.name,
    this.description,
    this.alias_list,
    this.remote_site_id,
    this.parent,
    this.$__typename = 'ScrapedTag',
  });

  factory Fragment$ScrapedTagData.fromJson(Map<String, dynamic> json) {
    final l$stored_id = json['stored_id'];
    final l$name = json['name'];
    final l$description = json['description'];
    final l$alias_list = json['alias_list'];
    final l$remote_site_id = json['remote_site_id'];
    final l$parent = json['parent'];
    final l$$__typename = json['__typename'];
    return Fragment$ScrapedTagData(
      stored_id: (l$stored_id as String?),
      name: (l$name as String),
      description: (l$description as String?),
      alias_list: (l$alias_list as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList(),
      remote_site_id: (l$remote_site_id as String?),
      parent: l$parent == null
          ? null
          : Fragment$ScrapedTagData$parent.fromJson(
              (l$parent as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final String? stored_id;

  final String name;

  final String? description;

  final List<String>? alias_list;

  final String? remote_site_id;

  final Fragment$ScrapedTagData$parent? parent;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stored_id = stored_id;
    _resultData['stored_id'] = l$stored_id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$description = description;
    _resultData['description'] = l$description;
    final l$alias_list = alias_list;
    _resultData['alias_list'] = l$alias_list?.map((e) => e).toList();
    final l$remote_site_id = remote_site_id;
    _resultData['remote_site_id'] = l$remote_site_id;
    final l$parent = parent;
    _resultData['parent'] = l$parent?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stored_id = stored_id;
    final l$name = name;
    final l$description = description;
    final l$alias_list = alias_list;
    final l$remote_site_id = remote_site_id;
    final l$parent = parent;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$stored_id,
      l$name,
      l$description,
      l$alias_list == null ? null : Object.hashAll(l$alias_list.map((v) => v)),
      l$remote_site_id,
      l$parent,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ScrapedTagData || runtimeType != other.runtimeType) {
      return false;
    }
    final l$stored_id = stored_id;
    final lOther$stored_id = other.stored_id;
    if (l$stored_id != lOther$stored_id) {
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
    final l$alias_list = alias_list;
    final lOther$alias_list = other.alias_list;
    if (l$alias_list != null && lOther$alias_list != null) {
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
    } else if (l$alias_list != lOther$alias_list) {
      return false;
    }
    final l$remote_site_id = remote_site_id;
    final lOther$remote_site_id = other.remote_site_id;
    if (l$remote_site_id != lOther$remote_site_id) {
      return false;
    }
    final l$parent = parent;
    final lOther$parent = other.parent;
    if (l$parent != lOther$parent) {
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

extension UtilityExtension$Fragment$ScrapedTagData on Fragment$ScrapedTagData {
  CopyWith$Fragment$ScrapedTagData<Fragment$ScrapedTagData> get copyWith =>
      CopyWith$Fragment$ScrapedTagData(this, (i) => i);
}

abstract class CopyWith$Fragment$ScrapedTagData<TRes> {
  factory CopyWith$Fragment$ScrapedTagData(
    Fragment$ScrapedTagData instance,
    TRes Function(Fragment$ScrapedTagData) then,
  ) = _CopyWithImpl$Fragment$ScrapedTagData;

  factory CopyWith$Fragment$ScrapedTagData.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ScrapedTagData;

  TRes call({
    String? stored_id,
    String? name,
    String? description,
    List<String>? alias_list,
    String? remote_site_id,
    Fragment$ScrapedTagData$parent? parent,
    String? $__typename,
  });
  CopyWith$Fragment$ScrapedTagData$parent<TRes> get parent;
}

class _CopyWithImpl$Fragment$ScrapedTagData<TRes>
    implements CopyWith$Fragment$ScrapedTagData<TRes> {
  _CopyWithImpl$Fragment$ScrapedTagData(this._instance, this._then);

  final Fragment$ScrapedTagData _instance;

  final TRes Function(Fragment$ScrapedTagData) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? stored_id = _undefined,
    Object? name = _undefined,
    Object? description = _undefined,
    Object? alias_list = _undefined,
    Object? remote_site_id = _undefined,
    Object? parent = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ScrapedTagData(
      stored_id: stored_id == _undefined
          ? _instance.stored_id
          : (stored_id as String?),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      alias_list: alias_list == _undefined
          ? _instance.alias_list
          : (alias_list as List<String>?),
      remote_site_id: remote_site_id == _undefined
          ? _instance.remote_site_id
          : (remote_site_id as String?),
      parent: parent == _undefined
          ? _instance.parent
          : (parent as Fragment$ScrapedTagData$parent?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ScrapedTagData$parent<TRes> get parent {
    final local$parent = _instance.parent;
    return local$parent == null
        ? CopyWith$Fragment$ScrapedTagData$parent.stub(_then(_instance))
        : CopyWith$Fragment$ScrapedTagData$parent(
            local$parent,
            (e) => call(parent: e),
          );
  }
}

class _CopyWithStubImpl$Fragment$ScrapedTagData<TRes>
    implements CopyWith$Fragment$ScrapedTagData<TRes> {
  _CopyWithStubImpl$Fragment$ScrapedTagData(this._res);

  TRes _res;

  call({
    String? stored_id,
    String? name,
    String? description,
    List<String>? alias_list,
    String? remote_site_id,
    Fragment$ScrapedTagData$parent? parent,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$ScrapedTagData$parent<TRes> get parent =>
      CopyWith$Fragment$ScrapedTagData$parent.stub(_res);
}

const fragmentDefinitionScrapedTagData = FragmentDefinitionNode(
  name: NameNode(value: 'ScrapedTagData'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'ScrapedTag'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FieldNode(
        name: NameNode(value: 'stored_id'),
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
        name: NameNode(value: 'alias_list'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'remote_site_id'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'parent'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: 'stored_id'),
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
              name: NameNode(value: 'remote_site_id'),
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
const documentNodeFragmentScrapedTagData = DocumentNode(
  definitions: [fragmentDefinitionScrapedTagData],
);

extension ClientExtension$Fragment$ScrapedTagData on graphql.GraphQLClient {
  void writeFragment$ScrapedTagData({
    required Fragment$ScrapedTagData data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ScrapedTagData',
        document: documentNodeFragmentScrapedTagData,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ScrapedTagData? readFragment$ScrapedTagData({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ScrapedTagData',
          document: documentNodeFragmentScrapedTagData,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ScrapedTagData.fromJson(result);
  }
}

class Fragment$ScrapedTagData$parent {
  Fragment$ScrapedTagData$parent({
    this.stored_id,
    required this.name,
    this.remote_site_id,
    this.$__typename = 'ScrapedTag',
  });

  factory Fragment$ScrapedTagData$parent.fromJson(Map<String, dynamic> json) {
    final l$stored_id = json['stored_id'];
    final l$name = json['name'];
    final l$remote_site_id = json['remote_site_id'];
    final l$$__typename = json['__typename'];
    return Fragment$ScrapedTagData$parent(
      stored_id: (l$stored_id as String?),
      name: (l$name as String),
      remote_site_id: (l$remote_site_id as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String? stored_id;

  final String name;

  final String? remote_site_id;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stored_id = stored_id;
    _resultData['stored_id'] = l$stored_id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$remote_site_id = remote_site_id;
    _resultData['remote_site_id'] = l$remote_site_id;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stored_id = stored_id;
    final l$name = name;
    final l$remote_site_id = remote_site_id;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$stored_id,
      l$name,
      l$remote_site_id,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ScrapedTagData$parent ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$stored_id = stored_id;
    final lOther$stored_id = other.stored_id;
    if (l$stored_id != lOther$stored_id) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    final l$remote_site_id = remote_site_id;
    final lOther$remote_site_id = other.remote_site_id;
    if (l$remote_site_id != lOther$remote_site_id) {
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

extension UtilityExtension$Fragment$ScrapedTagData$parent
    on Fragment$ScrapedTagData$parent {
  CopyWith$Fragment$ScrapedTagData$parent<Fragment$ScrapedTagData$parent>
  get copyWith => CopyWith$Fragment$ScrapedTagData$parent(this, (i) => i);
}

abstract class CopyWith$Fragment$ScrapedTagData$parent<TRes> {
  factory CopyWith$Fragment$ScrapedTagData$parent(
    Fragment$ScrapedTagData$parent instance,
    TRes Function(Fragment$ScrapedTagData$parent) then,
  ) = _CopyWithImpl$Fragment$ScrapedTagData$parent;

  factory CopyWith$Fragment$ScrapedTagData$parent.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ScrapedTagData$parent;

  TRes call({
    String? stored_id,
    String? name,
    String? remote_site_id,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$ScrapedTagData$parent<TRes>
    implements CopyWith$Fragment$ScrapedTagData$parent<TRes> {
  _CopyWithImpl$Fragment$ScrapedTagData$parent(this._instance, this._then);

  final Fragment$ScrapedTagData$parent _instance;

  final TRes Function(Fragment$ScrapedTagData$parent) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? stored_id = _undefined,
    Object? name = _undefined,
    Object? remote_site_id = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ScrapedTagData$parent(
      stored_id: stored_id == _undefined
          ? _instance.stored_id
          : (stored_id as String?),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      remote_site_id: remote_site_id == _undefined
          ? _instance.remote_site_id
          : (remote_site_id as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ScrapedTagData$parent<TRes>
    implements CopyWith$Fragment$ScrapedTagData$parent<TRes> {
  _CopyWithStubImpl$Fragment$ScrapedTagData$parent(this._res);

  TRes _res;

  call({
    String? stored_id,
    String? name,
    String? remote_site_id,
    String? $__typename,
  }) => _res;
}

class Fragment$TaggerStashId {
  Fragment$TaggerStashId({
    required this.endpoint,
    required this.stash_id,
    this.$__typename = 'StashID',
  });

  factory Fragment$TaggerStashId.fromJson(Map<String, dynamic> json) {
    final l$endpoint = json['endpoint'];
    final l$stash_id = json['stash_id'];
    final l$$__typename = json['__typename'];
    return Fragment$TaggerStashId(
      endpoint: (l$endpoint as String),
      stash_id: (l$stash_id as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String endpoint;

  final String stash_id;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$endpoint = endpoint;
    _resultData['endpoint'] = l$endpoint;
    final l$stash_id = stash_id;
    _resultData['stash_id'] = l$stash_id;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$endpoint = endpoint;
    final l$stash_id = stash_id;
    final l$$__typename = $__typename;
    return Object.hashAll([l$endpoint, l$stash_id, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$TaggerStashId || runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$TaggerStashId on Fragment$TaggerStashId {
  CopyWith$Fragment$TaggerStashId<Fragment$TaggerStashId> get copyWith =>
      CopyWith$Fragment$TaggerStashId(this, (i) => i);
}

abstract class CopyWith$Fragment$TaggerStashId<TRes> {
  factory CopyWith$Fragment$TaggerStashId(
    Fragment$TaggerStashId instance,
    TRes Function(Fragment$TaggerStashId) then,
  ) = _CopyWithImpl$Fragment$TaggerStashId;

  factory CopyWith$Fragment$TaggerStashId.stub(TRes res) =
      _CopyWithStubImpl$Fragment$TaggerStashId;

  TRes call({String? endpoint, String? stash_id, String? $__typename});
}

class _CopyWithImpl$Fragment$TaggerStashId<TRes>
    implements CopyWith$Fragment$TaggerStashId<TRes> {
  _CopyWithImpl$Fragment$TaggerStashId(this._instance, this._then);

  final Fragment$TaggerStashId _instance;

  final TRes Function(Fragment$TaggerStashId) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? endpoint = _undefined,
    Object? stash_id = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$TaggerStashId(
      endpoint: endpoint == _undefined || endpoint == null
          ? _instance.endpoint
          : (endpoint as String),
      stash_id: stash_id == _undefined || stash_id == null
          ? _instance.stash_id
          : (stash_id as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$TaggerStashId<TRes>
    implements CopyWith$Fragment$TaggerStashId<TRes> {
  _CopyWithStubImpl$Fragment$TaggerStashId(this._res);

  TRes _res;

  call({String? endpoint, String? stash_id, String? $__typename}) => _res;
}

const fragmentDefinitionTaggerStashId = FragmentDefinitionNode(
  name: NameNode(value: 'TaggerStashId'),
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
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentTaggerStashId = DocumentNode(
  definitions: [fragmentDefinitionTaggerStashId],
);

extension ClientExtension$Fragment$TaggerStashId on graphql.GraphQLClient {
  void writeFragment$TaggerStashId({
    required Fragment$TaggerStashId data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'TaggerStashId',
        document: documentNodeFragmentTaggerStashId,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$TaggerStashId? readFragment$TaggerStashId({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'TaggerStashId',
          document: documentNodeFragmentTaggerStashId,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$TaggerStashId.fromJson(result);
  }
}

class Variables$Query$FindDuplicateScenes {
  factory Variables$Query$FindDuplicateScenes({
    int? distance,
    double? duration_diff,
  }) => Variables$Query$FindDuplicateScenes._({
    if (distance != null) r'distance': distance,
    if (duration_diff != null) r'duration_diff': duration_diff,
  });

  Variables$Query$FindDuplicateScenes._(this._$data);

  factory Variables$Query$FindDuplicateScenes.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('distance')) {
      final l$distance = data['distance'];
      result$data['distance'] = (l$distance as int?);
    }
    if (data.containsKey('duration_diff')) {
      final l$duration_diff = data['duration_diff'];
      result$data['duration_diff'] = (l$duration_diff as num?)?.toDouble();
    }
    return Variables$Query$FindDuplicateScenes._(result$data);
  }

  Map<String, dynamic> _$data;

  int? get distance => (_$data['distance'] as int?);

  double? get duration_diff => (_$data['duration_diff'] as double?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('distance')) {
      final l$distance = distance;
      result$data['distance'] = l$distance;
    }
    if (_$data.containsKey('duration_diff')) {
      final l$duration_diff = duration_diff;
      result$data['duration_diff'] = l$duration_diff;
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindDuplicateScenes<
    Variables$Query$FindDuplicateScenes
  >
  get copyWith => CopyWith$Variables$Query$FindDuplicateScenes(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindDuplicateScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$distance = distance;
    final lOther$distance = other.distance;
    if (_$data.containsKey('distance') !=
        other._$data.containsKey('distance')) {
      return false;
    }
    if (l$distance != lOther$distance) {
      return false;
    }
    final l$duration_diff = duration_diff;
    final lOther$duration_diff = other.duration_diff;
    if (_$data.containsKey('duration_diff') !=
        other._$data.containsKey('duration_diff')) {
      return false;
    }
    if (l$duration_diff != lOther$duration_diff) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$distance = distance;
    final l$duration_diff = duration_diff;
    return Object.hashAll([
      _$data.containsKey('distance') ? l$distance : const {},
      _$data.containsKey('duration_diff') ? l$duration_diff : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindDuplicateScenes<TRes> {
  factory CopyWith$Variables$Query$FindDuplicateScenes(
    Variables$Query$FindDuplicateScenes instance,
    TRes Function(Variables$Query$FindDuplicateScenes) then,
  ) = _CopyWithImpl$Variables$Query$FindDuplicateScenes;

  factory CopyWith$Variables$Query$FindDuplicateScenes.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindDuplicateScenes;

  TRes call({int? distance, double? duration_diff});
}

class _CopyWithImpl$Variables$Query$FindDuplicateScenes<TRes>
    implements CopyWith$Variables$Query$FindDuplicateScenes<TRes> {
  _CopyWithImpl$Variables$Query$FindDuplicateScenes(this._instance, this._then);

  final Variables$Query$FindDuplicateScenes _instance;

  final TRes Function(Variables$Query$FindDuplicateScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? distance = _undefined,
    Object? duration_diff = _undefined,
  }) => _then(
    Variables$Query$FindDuplicateScenes._({
      ..._instance._$data,
      if (distance != _undefined) 'distance': (distance as int?),
      if (duration_diff != _undefined)
        'duration_diff': (duration_diff as double?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindDuplicateScenes<TRes>
    implements CopyWith$Variables$Query$FindDuplicateScenes<TRes> {
  _CopyWithStubImpl$Variables$Query$FindDuplicateScenes(this._res);

  TRes _res;

  call({int? distance, double? duration_diff}) => _res;
}

class Query$FindDuplicateScenes {
  Query$FindDuplicateScenes({
    required this.findDuplicateScenes,
    this.$__typename = 'Query',
  });

  factory Query$FindDuplicateScenes.fromJson(Map<String, dynamic> json) {
    final l$findDuplicateScenes = json['findDuplicateScenes'];
    final l$$__typename = json['__typename'];
    return Query$FindDuplicateScenes(
      findDuplicateScenes: (l$findDuplicateScenes as List<dynamic>)
          .map(
            (e) => (e as List<dynamic>)
                .map(
                  (e) => Fragment$DuplicateSceneData.fromJson(
                    (e as Map<String, dynamic>),
                  ),
                )
                .toList(),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<List<Fragment$DuplicateSceneData>> findDuplicateScenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findDuplicateScenes = findDuplicateScenes;
    _resultData['findDuplicateScenes'] = l$findDuplicateScenes
        .map((e) => e.map((e) => e.toJson()).toList())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findDuplicateScenes = findDuplicateScenes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(
        l$findDuplicateScenes.map((v) => Object.hashAll(v.map((v) => v))),
      ),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindDuplicateScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$findDuplicateScenes = findDuplicateScenes;
    final lOther$findDuplicateScenes = other.findDuplicateScenes;
    if (l$findDuplicateScenes.length != lOther$findDuplicateScenes.length) {
      return false;
    }
    for (int i = 0; i < l$findDuplicateScenes.length; i++) {
      final l$findDuplicateScenes$entry = l$findDuplicateScenes[i];
      final lOther$findDuplicateScenes$entry = lOther$findDuplicateScenes[i];
      if (l$findDuplicateScenes$entry.length !=
          lOther$findDuplicateScenes$entry.length) {
        return false;
      }
      for (int i = 0; i < l$findDuplicateScenes$entry.length; i++) {
        final l$findDuplicateScenes$entry$entry =
            l$findDuplicateScenes$entry[i];
        final lOther$findDuplicateScenes$entry$entry =
            lOther$findDuplicateScenes$entry[i];
        if (l$findDuplicateScenes$entry$entry !=
            lOther$findDuplicateScenes$entry$entry) {
          return false;
        }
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

extension UtilityExtension$Query$FindDuplicateScenes
    on Query$FindDuplicateScenes {
  CopyWith$Query$FindDuplicateScenes<Query$FindDuplicateScenes> get copyWith =>
      CopyWith$Query$FindDuplicateScenes(this, (i) => i);
}

abstract class CopyWith$Query$FindDuplicateScenes<TRes> {
  factory CopyWith$Query$FindDuplicateScenes(
    Query$FindDuplicateScenes instance,
    TRes Function(Query$FindDuplicateScenes) then,
  ) = _CopyWithImpl$Query$FindDuplicateScenes;

  factory CopyWith$Query$FindDuplicateScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$FindDuplicateScenes;

  TRes call({
    List<List<Fragment$DuplicateSceneData>>? findDuplicateScenes,
    String? $__typename,
  });
  TRes findDuplicateScenes(
    Iterable<Iterable<Fragment$DuplicateSceneData>> Function(
      Iterable<
        Iterable<
          CopyWith$Fragment$DuplicateSceneData<Fragment$DuplicateSceneData>
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindDuplicateScenes<TRes>
    implements CopyWith$Query$FindDuplicateScenes<TRes> {
  _CopyWithImpl$Query$FindDuplicateScenes(this._instance, this._then);

  final Query$FindDuplicateScenes _instance;

  final TRes Function(Query$FindDuplicateScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findDuplicateScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindDuplicateScenes(
      findDuplicateScenes:
          findDuplicateScenes == _undefined || findDuplicateScenes == null
          ? _instance.findDuplicateScenes
          : (findDuplicateScenes as List<List<Fragment$DuplicateSceneData>>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes findDuplicateScenes(
    Iterable<Iterable<Fragment$DuplicateSceneData>> Function(
      Iterable<
        Iterable<
          CopyWith$Fragment$DuplicateSceneData<Fragment$DuplicateSceneData>
        >
      >,
    )
    _fn,
  ) => call(
    findDuplicateScenes: _fn(
      _instance.findDuplicateScenes.map(
        (e) => e.map((e) => CopyWith$Fragment$DuplicateSceneData(e, (i) => i)),
      ),
    ).map((e) => e.toList()).toList(),
  );
}

class _CopyWithStubImpl$Query$FindDuplicateScenes<TRes>
    implements CopyWith$Query$FindDuplicateScenes<TRes> {
  _CopyWithStubImpl$Query$FindDuplicateScenes(this._res);

  TRes _res;

  call({
    List<List<Fragment$DuplicateSceneData>>? findDuplicateScenes,
    String? $__typename,
  }) => _res;

  findDuplicateScenes(_fn) => _res;
}

const documentNodeQueryFindDuplicateScenes = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindDuplicateScenes'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'distance')),
          type: NamedTypeNode(name: NameNode(value: 'Int'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'duration_diff')),
          type: NamedTypeNode(name: NameNode(value: 'Float'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findDuplicateScenes'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'distance'),
                value: VariableNode(name: NameNode(value: 'distance')),
              ),
              ArgumentNode(
                name: NameNode(value: 'duration_diff'),
                value: VariableNode(name: NameNode(value: 'duration_diff')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'DuplicateSceneData'),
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
    fragmentDefinitionDuplicateSceneData,
    fragmentDefinitionDuplicateSceneFile,
  ],
);
Query$FindDuplicateScenes _parserFn$Query$FindDuplicateScenes(
  Map<String, dynamic> data,
) => Query$FindDuplicateScenes.fromJson(data);
typedef OnQueryComplete$Query$FindDuplicateScenes = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindDuplicateScenes?,
);

class Options$Query$FindDuplicateScenes
    extends graphql.QueryOptions<Query$FindDuplicateScenes> {
  Options$Query$FindDuplicateScenes({
    String? operationName,
    Variables$Query$FindDuplicateScenes? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindDuplicateScenes? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindDuplicateScenes? onComplete,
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
                     : _parserFn$Query$FindDuplicateScenes(data),
               ),
         onError: onError,
         document: documentNodeQueryFindDuplicateScenes,
         parserFn: _parserFn$Query$FindDuplicateScenes,
       );

  final OnQueryComplete$Query$FindDuplicateScenes? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindDuplicateScenes
    extends graphql.WatchQueryOptions<Query$FindDuplicateScenes> {
  WatchOptions$Query$FindDuplicateScenes({
    String? operationName,
    Variables$Query$FindDuplicateScenes? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindDuplicateScenes? typedOptimisticResult,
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
         document: documentNodeQueryFindDuplicateScenes,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindDuplicateScenes,
       );
}

class FetchMoreOptions$Query$FindDuplicateScenes
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindDuplicateScenes({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindDuplicateScenes? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindDuplicateScenes,
       );
}

extension ClientExtension$Query$FindDuplicateScenes on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindDuplicateScenes>>
  query$FindDuplicateScenes([
    Options$Query$FindDuplicateScenes? options,
  ]) async => await this.query(options ?? Options$Query$FindDuplicateScenes());

  graphql.ObservableQuery<Query$FindDuplicateScenes>
  watchQuery$FindDuplicateScenes([
    WatchOptions$Query$FindDuplicateScenes? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindDuplicateScenes());

  void writeQuery$FindDuplicateScenes({
    required Query$FindDuplicateScenes data,
    Variables$Query$FindDuplicateScenes? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFindDuplicateScenes,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindDuplicateScenes? readQuery$FindDuplicateScenes({
    Variables$Query$FindDuplicateScenes? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindDuplicateScenes,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindDuplicateScenes.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindDuplicateScenes>
useQuery$FindDuplicateScenes([Options$Query$FindDuplicateScenes? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FindDuplicateScenes());
graphql.ObservableQuery<Query$FindDuplicateScenes>
useWatchQuery$FindDuplicateScenes([
  WatchOptions$Query$FindDuplicateScenes? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindDuplicateScenes(),
);

class Query$FindDuplicateScenes$Widget
    extends graphql_flutter.Query<Query$FindDuplicateScenes> {
  Query$FindDuplicateScenes$Widget({
    widgets.Key? key,
    Options$Query$FindDuplicateScenes? options,
    required graphql_flutter.QueryBuilder<Query$FindDuplicateScenes> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindDuplicateScenes(),
         builder: builder,
       );
}

class Query$CountScenesMissingPhash {
  Query$CountScenesMissingPhash({
    required this.findScenes,
    this.$__typename = 'Query',
  });

  factory Query$CountScenesMissingPhash.fromJson(Map<String, dynamic> json) {
    final l$findScenes = json['findScenes'];
    final l$$__typename = json['__typename'];
    return Query$CountScenesMissingPhash(
      findScenes: Query$CountScenesMissingPhash$findScenes.fromJson(
        (l$findScenes as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$CountScenesMissingPhash$findScenes findScenes;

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
    if (other is! Query$CountScenesMissingPhash ||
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

extension UtilityExtension$Query$CountScenesMissingPhash
    on Query$CountScenesMissingPhash {
  CopyWith$Query$CountScenesMissingPhash<Query$CountScenesMissingPhash>
  get copyWith => CopyWith$Query$CountScenesMissingPhash(this, (i) => i);
}

abstract class CopyWith$Query$CountScenesMissingPhash<TRes> {
  factory CopyWith$Query$CountScenesMissingPhash(
    Query$CountScenesMissingPhash instance,
    TRes Function(Query$CountScenesMissingPhash) then,
  ) = _CopyWithImpl$Query$CountScenesMissingPhash;

  factory CopyWith$Query$CountScenesMissingPhash.stub(TRes res) =
      _CopyWithStubImpl$Query$CountScenesMissingPhash;

  TRes call({
    Query$CountScenesMissingPhash$findScenes? findScenes,
    String? $__typename,
  });
  CopyWith$Query$CountScenesMissingPhash$findScenes<TRes> get findScenes;
}

class _CopyWithImpl$Query$CountScenesMissingPhash<TRes>
    implements CopyWith$Query$CountScenesMissingPhash<TRes> {
  _CopyWithImpl$Query$CountScenesMissingPhash(this._instance, this._then);

  final Query$CountScenesMissingPhash _instance;

  final TRes Function(Query$CountScenesMissingPhash) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$CountScenesMissingPhash(
      findScenes: findScenes == _undefined || findScenes == null
          ? _instance.findScenes
          : (findScenes as Query$CountScenesMissingPhash$findScenes),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$CountScenesMissingPhash$findScenes<TRes> get findScenes {
    final local$findScenes = _instance.findScenes;
    return CopyWith$Query$CountScenesMissingPhash$findScenes(
      local$findScenes,
      (e) => call(findScenes: e),
    );
  }
}

class _CopyWithStubImpl$Query$CountScenesMissingPhash<TRes>
    implements CopyWith$Query$CountScenesMissingPhash<TRes> {
  _CopyWithStubImpl$Query$CountScenesMissingPhash(this._res);

  TRes _res;

  call({
    Query$CountScenesMissingPhash$findScenes? findScenes,
    String? $__typename,
  }) => _res;

  CopyWith$Query$CountScenesMissingPhash$findScenes<TRes> get findScenes =>
      CopyWith$Query$CountScenesMissingPhash$findScenes.stub(_res);
}

const documentNodeQueryCountScenesMissingPhash = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'CountScenesMissingPhash'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findScenes'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '0'),
                    ),
                  ],
                ),
              ),
              ArgumentNode(
                name: NameNode(value: 'scene_filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'is_missing'),
                      value: StringValueNode(value: 'phash', isBlock: false),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'file_count'),
                      value: ObjectValueNode(
                        fields: [
                          ObjectFieldNode(
                            name: NameNode(value: 'modifier'),
                            value: EnumValueNode(
                              name: NameNode(value: 'GREATER_THAN'),
                            ),
                          ),
                          ObjectFieldNode(
                            name: NameNode(value: 'value'),
                            value: IntValueNode(value: '0'),
                          ),
                        ],
                      ),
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
Query$CountScenesMissingPhash _parserFn$Query$CountScenesMissingPhash(
  Map<String, dynamic> data,
) => Query$CountScenesMissingPhash.fromJson(data);
typedef OnQueryComplete$Query$CountScenesMissingPhash = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$CountScenesMissingPhash?,
);

class Options$Query$CountScenesMissingPhash
    extends graphql.QueryOptions<Query$CountScenesMissingPhash> {
  Options$Query$CountScenesMissingPhash({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountScenesMissingPhash? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$CountScenesMissingPhash? onComplete,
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
                 data == null
                     ? null
                     : _parserFn$Query$CountScenesMissingPhash(data),
               ),
         onError: onError,
         document: documentNodeQueryCountScenesMissingPhash,
         parserFn: _parserFn$Query$CountScenesMissingPhash,
       );

  final OnQueryComplete$Query$CountScenesMissingPhash? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$CountScenesMissingPhash
    extends graphql.WatchQueryOptions<Query$CountScenesMissingPhash> {
  WatchOptions$Query$CountScenesMissingPhash({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountScenesMissingPhash? typedOptimisticResult,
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
         document: documentNodeQueryCountScenesMissingPhash,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$CountScenesMissingPhash,
       );
}

class FetchMoreOptions$Query$CountScenesMissingPhash
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$CountScenesMissingPhash({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQueryCountScenesMissingPhash,
       );
}

extension ClientExtension$Query$CountScenesMissingPhash
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$CountScenesMissingPhash>>
  query$CountScenesMissingPhash([
    Options$Query$CountScenesMissingPhash? options,
  ]) async =>
      await this.query(options ?? Options$Query$CountScenesMissingPhash());

  graphql.ObservableQuery<Query$CountScenesMissingPhash>
  watchQuery$CountScenesMissingPhash([
    WatchOptions$Query$CountScenesMissingPhash? options,
  ]) =>
      this.watchQuery(options ?? WatchOptions$Query$CountScenesMissingPhash());

  void writeQuery$CountScenesMissingPhash({
    required Query$CountScenesMissingPhash data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryCountScenesMissingPhash,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$CountScenesMissingPhash? readQuery$CountScenesMissingPhash({
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryCountScenesMissingPhash,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null
        ? null
        : Query$CountScenesMissingPhash.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$CountScenesMissingPhash>
useQuery$CountScenesMissingPhash([
  Options$Query$CountScenesMissingPhash? options,
]) => graphql_flutter.useQuery(
  options ?? Options$Query$CountScenesMissingPhash(),
);
graphql.ObservableQuery<Query$CountScenesMissingPhash>
useWatchQuery$CountScenesMissingPhash([
  WatchOptions$Query$CountScenesMissingPhash? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$CountScenesMissingPhash(),
);

class Query$CountScenesMissingPhash$Widget
    extends graphql_flutter.Query<Query$CountScenesMissingPhash> {
  Query$CountScenesMissingPhash$Widget({
    widgets.Key? key,
    Options$Query$CountScenesMissingPhash? options,
    required graphql_flutter.QueryBuilder<Query$CountScenesMissingPhash>
    builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$CountScenesMissingPhash(),
         builder: builder,
       );
}

class Query$CountScenesMissingPhash$findScenes {
  Query$CountScenesMissingPhash$findScenes({
    required this.count,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$CountScenesMissingPhash$findScenes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$CountScenesMissingPhash$findScenes(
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
    if (other is! Query$CountScenesMissingPhash$findScenes ||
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

extension UtilityExtension$Query$CountScenesMissingPhash$findScenes
    on Query$CountScenesMissingPhash$findScenes {
  CopyWith$Query$CountScenesMissingPhash$findScenes<
    Query$CountScenesMissingPhash$findScenes
  >
  get copyWith =>
      CopyWith$Query$CountScenesMissingPhash$findScenes(this, (i) => i);
}

abstract class CopyWith$Query$CountScenesMissingPhash$findScenes<TRes> {
  factory CopyWith$Query$CountScenesMissingPhash$findScenes(
    Query$CountScenesMissingPhash$findScenes instance,
    TRes Function(Query$CountScenesMissingPhash$findScenes) then,
  ) = _CopyWithImpl$Query$CountScenesMissingPhash$findScenes;

  factory CopyWith$Query$CountScenesMissingPhash$findScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$CountScenesMissingPhash$findScenes;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$CountScenesMissingPhash$findScenes<TRes>
    implements CopyWith$Query$CountScenesMissingPhash$findScenes<TRes> {
  _CopyWithImpl$Query$CountScenesMissingPhash$findScenes(
    this._instance,
    this._then,
  );

  final Query$CountScenesMissingPhash$findScenes _instance;

  final TRes Function(Query$CountScenesMissingPhash$findScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$CountScenesMissingPhash$findScenes(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$CountScenesMissingPhash$findScenes<TRes>
    implements CopyWith$Query$CountScenesMissingPhash$findScenes<TRes> {
  _CopyWithStubImpl$Query$CountScenesMissingPhash$findScenes(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Query$ScrapeSingleTag {
  factory Variables$Query$ScrapeSingleTag({
    required Input$ScraperSourceInput source,
    required Input$ScrapeSingleTagInput input,
  }) => Variables$Query$ScrapeSingleTag._({r'source': source, r'input': input});

  Variables$Query$ScrapeSingleTag._(this._$data);

  factory Variables$Query$ScrapeSingleTag.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$source = data['source'];
    result$data['source'] = Input$ScraperSourceInput.fromJson(
      (l$source as Map<String, dynamic>),
    );
    final l$input = data['input'];
    result$data['input'] = Input$ScrapeSingleTagInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Query$ScrapeSingleTag._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ScraperSourceInput get source =>
      (_$data['source'] as Input$ScraperSourceInput);

  Input$ScrapeSingleTagInput get input =>
      (_$data['input'] as Input$ScrapeSingleTagInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$source = source;
    result$data['source'] = l$source.toJson();
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Query$ScrapeSingleTag<Variables$Query$ScrapeSingleTag>
  get copyWith => CopyWith$Variables$Query$ScrapeSingleTag(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ScrapeSingleTag ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$source = source;
    final lOther$source = other.source;
    if (l$source != lOther$source) {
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
    final l$source = source;
    final l$input = input;
    return Object.hashAll([l$source, l$input]);
  }
}

abstract class CopyWith$Variables$Query$ScrapeSingleTag<TRes> {
  factory CopyWith$Variables$Query$ScrapeSingleTag(
    Variables$Query$ScrapeSingleTag instance,
    TRes Function(Variables$Query$ScrapeSingleTag) then,
  ) = _CopyWithImpl$Variables$Query$ScrapeSingleTag;

  factory CopyWith$Variables$Query$ScrapeSingleTag.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ScrapeSingleTag;

  TRes call({
    Input$ScraperSourceInput? source,
    Input$ScrapeSingleTagInput? input,
  });
}

class _CopyWithImpl$Variables$Query$ScrapeSingleTag<TRes>
    implements CopyWith$Variables$Query$ScrapeSingleTag<TRes> {
  _CopyWithImpl$Variables$Query$ScrapeSingleTag(this._instance, this._then);

  final Variables$Query$ScrapeSingleTag _instance;

  final TRes Function(Variables$Query$ScrapeSingleTag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? source = _undefined, Object? input = _undefined}) => _then(
    Variables$Query$ScrapeSingleTag._({
      ..._instance._$data,
      if (source != _undefined && source != null)
        'source': (source as Input$ScraperSourceInput),
      if (input != _undefined && input != null)
        'input': (input as Input$ScrapeSingleTagInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ScrapeSingleTag<TRes>
    implements CopyWith$Variables$Query$ScrapeSingleTag<TRes> {
  _CopyWithStubImpl$Variables$Query$ScrapeSingleTag(this._res);

  TRes _res;

  call({Input$ScraperSourceInput? source, Input$ScrapeSingleTagInput? input}) =>
      _res;
}

class Query$ScrapeSingleTag {
  Query$ScrapeSingleTag({
    required this.scrapeSingleTag,
    this.$__typename = 'Query',
  });

  factory Query$ScrapeSingleTag.fromJson(Map<String, dynamic> json) {
    final l$scrapeSingleTag = json['scrapeSingleTag'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeSingleTag(
      scrapeSingleTag: (l$scrapeSingleTag as List<dynamic>)
          .map(
            (e) =>
                Fragment$ScrapedTagData.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$ScrapedTagData> scrapeSingleTag;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scrapeSingleTag = scrapeSingleTag;
    _resultData['scrapeSingleTag'] = l$scrapeSingleTag
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scrapeSingleTag = scrapeSingleTag;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$scrapeSingleTag.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeSingleTag || runtimeType != other.runtimeType) {
      return false;
    }
    final l$scrapeSingleTag = scrapeSingleTag;
    final lOther$scrapeSingleTag = other.scrapeSingleTag;
    if (l$scrapeSingleTag.length != lOther$scrapeSingleTag.length) {
      return false;
    }
    for (int i = 0; i < l$scrapeSingleTag.length; i++) {
      final l$scrapeSingleTag$entry = l$scrapeSingleTag[i];
      final lOther$scrapeSingleTag$entry = lOther$scrapeSingleTag[i];
      if (l$scrapeSingleTag$entry != lOther$scrapeSingleTag$entry) {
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

extension UtilityExtension$Query$ScrapeSingleTag on Query$ScrapeSingleTag {
  CopyWith$Query$ScrapeSingleTag<Query$ScrapeSingleTag> get copyWith =>
      CopyWith$Query$ScrapeSingleTag(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeSingleTag<TRes> {
  factory CopyWith$Query$ScrapeSingleTag(
    Query$ScrapeSingleTag instance,
    TRes Function(Query$ScrapeSingleTag) then,
  ) = _CopyWithImpl$Query$ScrapeSingleTag;

  factory CopyWith$Query$ScrapeSingleTag.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeSingleTag;

  TRes call({
    List<Fragment$ScrapedTagData>? scrapeSingleTag,
    String? $__typename,
  });
  TRes scrapeSingleTag(
    Iterable<Fragment$ScrapedTagData> Function(
      Iterable<CopyWith$Fragment$ScrapedTagData<Fragment$ScrapedTagData>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$ScrapeSingleTag<TRes>
    implements CopyWith$Query$ScrapeSingleTag<TRes> {
  _CopyWithImpl$Query$ScrapeSingleTag(this._instance, this._then);

  final Query$ScrapeSingleTag _instance;

  final TRes Function(Query$ScrapeSingleTag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scrapeSingleTag = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeSingleTag(
      scrapeSingleTag: scrapeSingleTag == _undefined || scrapeSingleTag == null
          ? _instance.scrapeSingleTag
          : (scrapeSingleTag as List<Fragment$ScrapedTagData>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scrapeSingleTag(
    Iterable<Fragment$ScrapedTagData> Function(
      Iterable<CopyWith$Fragment$ScrapedTagData<Fragment$ScrapedTagData>>,
    )
    _fn,
  ) => call(
    scrapeSingleTag: _fn(
      _instance.scrapeSingleTag.map(
        (e) => CopyWith$Fragment$ScrapedTagData(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$ScrapeSingleTag<TRes>
    implements CopyWith$Query$ScrapeSingleTag<TRes> {
  _CopyWithStubImpl$Query$ScrapeSingleTag(this._res);

  TRes _res;

  call({List<Fragment$ScrapedTagData>? scrapeSingleTag, String? $__typename}) =>
      _res;

  scrapeSingleTag(_fn) => _res;
}

const documentNodeQueryScrapeSingleTag = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ScrapeSingleTag'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'source')),
          type: NamedTypeNode(
            name: NameNode(value: 'ScraperSourceInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ScrapeSingleTagInput'),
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
            name: NameNode(value: 'scrapeSingleTag'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'source'),
                value: VariableNode(name: NameNode(value: 'source')),
              ),
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'ScrapedTagData'),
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
    fragmentDefinitionScrapedTagData,
  ],
);
Query$ScrapeSingleTag _parserFn$Query$ScrapeSingleTag(
  Map<String, dynamic> data,
) => Query$ScrapeSingleTag.fromJson(data);
typedef OnQueryComplete$Query$ScrapeSingleTag = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ScrapeSingleTag?,
);

class Options$Query$ScrapeSingleTag
    extends graphql.QueryOptions<Query$ScrapeSingleTag> {
  Options$Query$ScrapeSingleTag({
    String? operationName,
    required Variables$Query$ScrapeSingleTag variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeSingleTag? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ScrapeSingleTag? onComplete,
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
                 data == null ? null : _parserFn$Query$ScrapeSingleTag(data),
               ),
         onError: onError,
         document: documentNodeQueryScrapeSingleTag,
         parserFn: _parserFn$Query$ScrapeSingleTag,
       );

  final OnQueryComplete$Query$ScrapeSingleTag? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ScrapeSingleTag
    extends graphql.WatchQueryOptions<Query$ScrapeSingleTag> {
  WatchOptions$Query$ScrapeSingleTag({
    String? operationName,
    required Variables$Query$ScrapeSingleTag variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeSingleTag? typedOptimisticResult,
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
         document: documentNodeQueryScrapeSingleTag,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ScrapeSingleTag,
       );
}

class FetchMoreOptions$Query$ScrapeSingleTag extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ScrapeSingleTag({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$ScrapeSingleTag variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryScrapeSingleTag,
       );
}

extension ClientExtension$Query$ScrapeSingleTag on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ScrapeSingleTag>> query$ScrapeSingleTag(
    Options$Query$ScrapeSingleTag options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$ScrapeSingleTag> watchQuery$ScrapeSingleTag(
    WatchOptions$Query$ScrapeSingleTag options,
  ) => this.watchQuery(options);

  void writeQuery$ScrapeSingleTag({
    required Query$ScrapeSingleTag data,
    required Variables$Query$ScrapeSingleTag variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryScrapeSingleTag),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ScrapeSingleTag? readQuery$ScrapeSingleTag({
    required Variables$Query$ScrapeSingleTag variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryScrapeSingleTag,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ScrapeSingleTag.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ScrapeSingleTag> useQuery$ScrapeSingleTag(
  Options$Query$ScrapeSingleTag options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$ScrapeSingleTag> useWatchQuery$ScrapeSingleTag(
  WatchOptions$Query$ScrapeSingleTag options,
) => graphql_flutter.useWatchQuery(options);

class Query$ScrapeSingleTag$Widget
    extends graphql_flutter.Query<Query$ScrapeSingleTag> {
  Query$ScrapeSingleTag$Widget({
    widgets.Key? key,
    required Options$Query$ScrapeSingleTag options,
    required graphql_flutter.QueryBuilder<Query$ScrapeSingleTag> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$ScrapeMultiScenes {
  factory Variables$Query$ScrapeMultiScenes({
    required Input$ScraperSourceInput source,
    required Input$ScrapeMultiScenesInput input,
  }) =>
      Variables$Query$ScrapeMultiScenes._({r'source': source, r'input': input});

  Variables$Query$ScrapeMultiScenes._(this._$data);

  factory Variables$Query$ScrapeMultiScenes.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$source = data['source'];
    result$data['source'] = Input$ScraperSourceInput.fromJson(
      (l$source as Map<String, dynamic>),
    );
    final l$input = data['input'];
    result$data['input'] = Input$ScrapeMultiScenesInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Query$ScrapeMultiScenes._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ScraperSourceInput get source =>
      (_$data['source'] as Input$ScraperSourceInput);

  Input$ScrapeMultiScenesInput get input =>
      (_$data['input'] as Input$ScrapeMultiScenesInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$source = source;
    result$data['source'] = l$source.toJson();
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Query$ScrapeMultiScenes<Variables$Query$ScrapeMultiScenes>
  get copyWith => CopyWith$Variables$Query$ScrapeMultiScenes(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ScrapeMultiScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$source = source;
    final lOther$source = other.source;
    if (l$source != lOther$source) {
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
    final l$source = source;
    final l$input = input;
    return Object.hashAll([l$source, l$input]);
  }
}

abstract class CopyWith$Variables$Query$ScrapeMultiScenes<TRes> {
  factory CopyWith$Variables$Query$ScrapeMultiScenes(
    Variables$Query$ScrapeMultiScenes instance,
    TRes Function(Variables$Query$ScrapeMultiScenes) then,
  ) = _CopyWithImpl$Variables$Query$ScrapeMultiScenes;

  factory CopyWith$Variables$Query$ScrapeMultiScenes.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ScrapeMultiScenes;

  TRes call({
    Input$ScraperSourceInput? source,
    Input$ScrapeMultiScenesInput? input,
  });
}

class _CopyWithImpl$Variables$Query$ScrapeMultiScenes<TRes>
    implements CopyWith$Variables$Query$ScrapeMultiScenes<TRes> {
  _CopyWithImpl$Variables$Query$ScrapeMultiScenes(this._instance, this._then);

  final Variables$Query$ScrapeMultiScenes _instance;

  final TRes Function(Variables$Query$ScrapeMultiScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? source = _undefined, Object? input = _undefined}) => _then(
    Variables$Query$ScrapeMultiScenes._({
      ..._instance._$data,
      if (source != _undefined && source != null)
        'source': (source as Input$ScraperSourceInput),
      if (input != _undefined && input != null)
        'input': (input as Input$ScrapeMultiScenesInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ScrapeMultiScenes<TRes>
    implements CopyWith$Variables$Query$ScrapeMultiScenes<TRes> {
  _CopyWithStubImpl$Variables$Query$ScrapeMultiScenes(this._res);

  TRes _res;

  call({
    Input$ScraperSourceInput? source,
    Input$ScrapeMultiScenesInput? input,
  }) => _res;
}

class Query$ScrapeMultiScenes {
  Query$ScrapeMultiScenes({
    required this.scrapeMultiScenes,
    this.$__typename = 'Query',
  });

  factory Query$ScrapeMultiScenes.fromJson(Map<String, dynamic> json) {
    final l$scrapeMultiScenes = json['scrapeMultiScenes'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeMultiScenes(
      scrapeMultiScenes: (l$scrapeMultiScenes as List<dynamic>)
          .map(
            (e) => (e as List<dynamic>)
                .map(
                  (e) => Fragment$ScrapedSceneData.fromJson(
                    (e as Map<String, dynamic>),
                  ),
                )
                .toList(),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<List<Fragment$ScrapedSceneData>> scrapeMultiScenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scrapeMultiScenes = scrapeMultiScenes;
    _resultData['scrapeMultiScenes'] = l$scrapeMultiScenes
        .map((e) => e.map((e) => e.toJson()).toList())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scrapeMultiScenes = scrapeMultiScenes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(
        l$scrapeMultiScenes.map((v) => Object.hashAll(v.map((v) => v))),
      ),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeMultiScenes || runtimeType != other.runtimeType) {
      return false;
    }
    final l$scrapeMultiScenes = scrapeMultiScenes;
    final lOther$scrapeMultiScenes = other.scrapeMultiScenes;
    if (l$scrapeMultiScenes.length != lOther$scrapeMultiScenes.length) {
      return false;
    }
    for (int i = 0; i < l$scrapeMultiScenes.length; i++) {
      final l$scrapeMultiScenes$entry = l$scrapeMultiScenes[i];
      final lOther$scrapeMultiScenes$entry = lOther$scrapeMultiScenes[i];
      if (l$scrapeMultiScenes$entry.length !=
          lOther$scrapeMultiScenes$entry.length) {
        return false;
      }
      for (int i = 0; i < l$scrapeMultiScenes$entry.length; i++) {
        final l$scrapeMultiScenes$entry$entry = l$scrapeMultiScenes$entry[i];
        final lOther$scrapeMultiScenes$entry$entry =
            lOther$scrapeMultiScenes$entry[i];
        if (l$scrapeMultiScenes$entry$entry !=
            lOther$scrapeMultiScenes$entry$entry) {
          return false;
        }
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

extension UtilityExtension$Query$ScrapeMultiScenes on Query$ScrapeMultiScenes {
  CopyWith$Query$ScrapeMultiScenes<Query$ScrapeMultiScenes> get copyWith =>
      CopyWith$Query$ScrapeMultiScenes(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeMultiScenes<TRes> {
  factory CopyWith$Query$ScrapeMultiScenes(
    Query$ScrapeMultiScenes instance,
    TRes Function(Query$ScrapeMultiScenes) then,
  ) = _CopyWithImpl$Query$ScrapeMultiScenes;

  factory CopyWith$Query$ScrapeMultiScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeMultiScenes;

  TRes call({
    List<List<Fragment$ScrapedSceneData>>? scrapeMultiScenes,
    String? $__typename,
  });
  TRes scrapeMultiScenes(
    Iterable<Iterable<Fragment$ScrapedSceneData>> Function(
      Iterable<
        Iterable<CopyWith$Fragment$ScrapedSceneData<Fragment$ScrapedSceneData>>
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$ScrapeMultiScenes<TRes>
    implements CopyWith$Query$ScrapeMultiScenes<TRes> {
  _CopyWithImpl$Query$ScrapeMultiScenes(this._instance, this._then);

  final Query$ScrapeMultiScenes _instance;

  final TRes Function(Query$ScrapeMultiScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scrapeMultiScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeMultiScenes(
      scrapeMultiScenes:
          scrapeMultiScenes == _undefined || scrapeMultiScenes == null
          ? _instance.scrapeMultiScenes
          : (scrapeMultiScenes as List<List<Fragment$ScrapedSceneData>>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scrapeMultiScenes(
    Iterable<Iterable<Fragment$ScrapedSceneData>> Function(
      Iterable<
        Iterable<CopyWith$Fragment$ScrapedSceneData<Fragment$ScrapedSceneData>>
      >,
    )
    _fn,
  ) => call(
    scrapeMultiScenes: _fn(
      _instance.scrapeMultiScenes.map(
        (e) => e.map((e) => CopyWith$Fragment$ScrapedSceneData(e, (i) => i)),
      ),
    ).map((e) => e.toList()).toList(),
  );
}

class _CopyWithStubImpl$Query$ScrapeMultiScenes<TRes>
    implements CopyWith$Query$ScrapeMultiScenes<TRes> {
  _CopyWithStubImpl$Query$ScrapeMultiScenes(this._res);

  TRes _res;

  call({
    List<List<Fragment$ScrapedSceneData>>? scrapeMultiScenes,
    String? $__typename,
  }) => _res;

  scrapeMultiScenes(_fn) => _res;
}

const documentNodeQueryScrapeMultiScenes = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ScrapeMultiScenes'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'source')),
          type: NamedTypeNode(
            name: NameNode(value: 'ScraperSourceInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ScrapeMultiScenesInput'),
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
            name: NameNode(value: 'scrapeMultiScenes'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'source'),
                value: VariableNode(name: NameNode(value: 'source')),
              ),
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'ScrapedSceneData'),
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
    fragmentDefinitionScrapedSceneData,
    fragmentDefinitionScrapedStudioRef,
    fragmentDefinitionScrapedTagRef,
    fragmentDefinitionScrapedPerformerRef,
    fragmentDefinitionScrapedGroupRef,
  ],
);
Query$ScrapeMultiScenes _parserFn$Query$ScrapeMultiScenes(
  Map<String, dynamic> data,
) => Query$ScrapeMultiScenes.fromJson(data);
typedef OnQueryComplete$Query$ScrapeMultiScenes = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ScrapeMultiScenes?,
);

class Options$Query$ScrapeMultiScenes
    extends graphql.QueryOptions<Query$ScrapeMultiScenes> {
  Options$Query$ScrapeMultiScenes({
    String? operationName,
    required Variables$Query$ScrapeMultiScenes variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeMultiScenes? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ScrapeMultiScenes? onComplete,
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
                 data == null ? null : _parserFn$Query$ScrapeMultiScenes(data),
               ),
         onError: onError,
         document: documentNodeQueryScrapeMultiScenes,
         parserFn: _parserFn$Query$ScrapeMultiScenes,
       );

  final OnQueryComplete$Query$ScrapeMultiScenes? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ScrapeMultiScenes
    extends graphql.WatchQueryOptions<Query$ScrapeMultiScenes> {
  WatchOptions$Query$ScrapeMultiScenes({
    String? operationName,
    required Variables$Query$ScrapeMultiScenes variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeMultiScenes? typedOptimisticResult,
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
         document: documentNodeQueryScrapeMultiScenes,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ScrapeMultiScenes,
       );
}

class FetchMoreOptions$Query$ScrapeMultiScenes
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ScrapeMultiScenes({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$ScrapeMultiScenes variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryScrapeMultiScenes,
       );
}

extension ClientExtension$Query$ScrapeMultiScenes on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ScrapeMultiScenes>> query$ScrapeMultiScenes(
    Options$Query$ScrapeMultiScenes options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$ScrapeMultiScenes> watchQuery$ScrapeMultiScenes(
    WatchOptions$Query$ScrapeMultiScenes options,
  ) => this.watchQuery(options);

  void writeQuery$ScrapeMultiScenes({
    required Query$ScrapeMultiScenes data,
    required Variables$Query$ScrapeMultiScenes variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryScrapeMultiScenes,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ScrapeMultiScenes? readQuery$ScrapeMultiScenes({
    required Variables$Query$ScrapeMultiScenes variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryScrapeMultiScenes,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ScrapeMultiScenes.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ScrapeMultiScenes>
useQuery$ScrapeMultiScenes(Options$Query$ScrapeMultiScenes options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$ScrapeMultiScenes>
useWatchQuery$ScrapeMultiScenes(WatchOptions$Query$ScrapeMultiScenes options) =>
    graphql_flutter.useWatchQuery(options);

class Query$ScrapeMultiScenes$Widget
    extends graphql_flutter.Query<Query$ScrapeMultiScenes> {
  Query$ScrapeMultiScenes$Widget({
    widgets.Key? key,
    required Options$Query$ScrapeMultiScenes options,
    required graphql_flutter.QueryBuilder<Query$ScrapeMultiScenes> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Mutation$ExportObjects {
  factory Variables$Mutation$ExportObjects({
    required Input$ExportObjectsInput input,
  }) => Variables$Mutation$ExportObjects._({r'input': input});

  Variables$Mutation$ExportObjects._(this._$data);

  factory Variables$Mutation$ExportObjects.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$ExportObjectsInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$ExportObjects._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ExportObjectsInput get input =>
      (_$data['input'] as Input$ExportObjectsInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$ExportObjects<Variables$Mutation$ExportObjects>
  get copyWith => CopyWith$Variables$Mutation$ExportObjects(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$ExportObjects ||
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

abstract class CopyWith$Variables$Mutation$ExportObjects<TRes> {
  factory CopyWith$Variables$Mutation$ExportObjects(
    Variables$Mutation$ExportObjects instance,
    TRes Function(Variables$Mutation$ExportObjects) then,
  ) = _CopyWithImpl$Variables$Mutation$ExportObjects;

  factory CopyWith$Variables$Mutation$ExportObjects.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$ExportObjects;

  TRes call({Input$ExportObjectsInput? input});
}

class _CopyWithImpl$Variables$Mutation$ExportObjects<TRes>
    implements CopyWith$Variables$Mutation$ExportObjects<TRes> {
  _CopyWithImpl$Variables$Mutation$ExportObjects(this._instance, this._then);

  final Variables$Mutation$ExportObjects _instance;

  final TRes Function(Variables$Mutation$ExportObjects) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$ExportObjects._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$ExportObjectsInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$ExportObjects<TRes>
    implements CopyWith$Variables$Mutation$ExportObjects<TRes> {
  _CopyWithStubImpl$Variables$Mutation$ExportObjects(this._res);

  TRes _res;

  call({Input$ExportObjectsInput? input}) => _res;
}

class Mutation$ExportObjects {
  Mutation$ExportObjects({this.exportObjects, this.$__typename = 'Mutation'});

  factory Mutation$ExportObjects.fromJson(Map<String, dynamic> json) {
    final l$exportObjects = json['exportObjects'];
    final l$$__typename = json['__typename'];
    return Mutation$ExportObjects(
      exportObjects: (l$exportObjects as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String? exportObjects;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$exportObjects = exportObjects;
    _resultData['exportObjects'] = l$exportObjects;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$exportObjects = exportObjects;
    final l$$__typename = $__typename;
    return Object.hashAll([l$exportObjects, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ExportObjects || runtimeType != other.runtimeType) {
      return false;
    }
    final l$exportObjects = exportObjects;
    final lOther$exportObjects = other.exportObjects;
    if (l$exportObjects != lOther$exportObjects) {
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

extension UtilityExtension$Mutation$ExportObjects on Mutation$ExportObjects {
  CopyWith$Mutation$ExportObjects<Mutation$ExportObjects> get copyWith =>
      CopyWith$Mutation$ExportObjects(this, (i) => i);
}

abstract class CopyWith$Mutation$ExportObjects<TRes> {
  factory CopyWith$Mutation$ExportObjects(
    Mutation$ExportObjects instance,
    TRes Function(Mutation$ExportObjects) then,
  ) = _CopyWithImpl$Mutation$ExportObjects;

  factory CopyWith$Mutation$ExportObjects.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ExportObjects;

  TRes call({String? exportObjects, String? $__typename});
}

class _CopyWithImpl$Mutation$ExportObjects<TRes>
    implements CopyWith$Mutation$ExportObjects<TRes> {
  _CopyWithImpl$Mutation$ExportObjects(this._instance, this._then);

  final Mutation$ExportObjects _instance;

  final TRes Function(Mutation$ExportObjects) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? exportObjects = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ExportObjects(
      exportObjects: exportObjects == _undefined
          ? _instance.exportObjects
          : (exportObjects as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$ExportObjects<TRes>
    implements CopyWith$Mutation$ExportObjects<TRes> {
  _CopyWithStubImpl$Mutation$ExportObjects(this._res);

  TRes _res;

  call({String? exportObjects, String? $__typename}) => _res;
}

const documentNodeMutationExportObjects = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'ExportObjects'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ExportObjectsInput'),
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
            name: NameNode(value: 'exportObjects'),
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
Mutation$ExportObjects _parserFn$Mutation$ExportObjects(
  Map<String, dynamic> data,
) => Mutation$ExportObjects.fromJson(data);
typedef OnMutationCompleted$Mutation$ExportObjects = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$ExportObjects?,
);

class Options$Mutation$ExportObjects
    extends graphql.MutationOptions<Mutation$ExportObjects> {
  Options$Mutation$ExportObjects({
    String? operationName,
    required Variables$Mutation$ExportObjects variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ExportObjects? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ExportObjects? onCompleted,
    graphql.OnMutationUpdate<Mutation$ExportObjects>? update,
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
                 data == null ? null : _parserFn$Mutation$ExportObjects(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationExportObjects,
         parserFn: _parserFn$Mutation$ExportObjects,
       );

  final OnMutationCompleted$Mutation$ExportObjects? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$ExportObjects
    extends graphql.WatchQueryOptions<Mutation$ExportObjects> {
  WatchOptions$Mutation$ExportObjects({
    String? operationName,
    required Variables$Mutation$ExportObjects variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ExportObjects? typedOptimisticResult,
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
         document: documentNodeMutationExportObjects,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$ExportObjects,
       );
}

extension ClientExtension$Mutation$ExportObjects on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$ExportObjects>> mutate$ExportObjects(
    Options$Mutation$ExportObjects options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$ExportObjects> watchMutation$ExportObjects(
    WatchOptions$Mutation$ExportObjects options,
  ) => this.watchMutation(options);
}

class Mutation$ExportObjects$HookResult {
  Mutation$ExportObjects$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$ExportObjects runMutation;

  final graphql.QueryResult<Mutation$ExportObjects> result;
}

Mutation$ExportObjects$HookResult useMutation$ExportObjects([
  WidgetOptions$Mutation$ExportObjects? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$ExportObjects(),
  );
  return Mutation$ExportObjects$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$ExportObjects> useWatchMutation$ExportObjects(
  WatchOptions$Mutation$ExportObjects options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$ExportObjects
    extends graphql.MutationOptions<Mutation$ExportObjects> {
  WidgetOptions$Mutation$ExportObjects({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ExportObjects? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ExportObjects? onCompleted,
    graphql.OnMutationUpdate<Mutation$ExportObjects>? update,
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
                 data == null ? null : _parserFn$Mutation$ExportObjects(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationExportObjects,
         parserFn: _parserFn$Mutation$ExportObjects,
       );

  final OnMutationCompleted$Mutation$ExportObjects? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$ExportObjects =
    graphql.MultiSourceResult<Mutation$ExportObjects> Function(
      Variables$Mutation$ExportObjects, {
      Object? optimisticResult,
      Mutation$ExportObjects? typedOptimisticResult,
    });
typedef Builder$Mutation$ExportObjects = widgets.Widget Function(
  RunMutation$Mutation$ExportObjects,
  graphql.QueryResult<Mutation$ExportObjects>?,
);

class Mutation$ExportObjects$Widget
    extends graphql_flutter.Mutation<Mutation$ExportObjects> {
  Mutation$ExportObjects$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$ExportObjects? options,
    required Builder$Mutation$ExportObjects builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$ExportObjects(),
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

class Variables$Query$FindTaggerScenes {
  factory Variables$Query$FindTaggerScenes({
    List<String>? ids,
    Input$FindFilterType? filter,
  }) => Variables$Query$FindTaggerScenes._({
    if (ids != null) r'ids': ids,
    if (filter != null) r'filter': filter,
  });

  Variables$Query$FindTaggerScenes._(this._$data);

  factory Variables$Query$FindTaggerScenes.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    return Variables$Query$FindTaggerScenes._(result$data);
  }

  Map<String, dynamic> _$data;

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindTaggerScenes<Variables$Query$FindTaggerScenes>
  get copyWith => CopyWith$Variables$Query$FindTaggerScenes(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindTaggerScenes ||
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
    final l$filter = filter;
    final lOther$filter = other.filter;
    if (_$data.containsKey('filter') != other._$data.containsKey('filter')) {
      return false;
    }
    if (l$filter != lOther$filter) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$ids = ids;
    final l$filter = filter;
    return Object.hashAll([
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
      _$data.containsKey('filter') ? l$filter : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindTaggerScenes<TRes> {
  factory CopyWith$Variables$Query$FindTaggerScenes(
    Variables$Query$FindTaggerScenes instance,
    TRes Function(Variables$Query$FindTaggerScenes) then,
  ) = _CopyWithImpl$Variables$Query$FindTaggerScenes;

  factory CopyWith$Variables$Query$FindTaggerScenes.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindTaggerScenes;

  TRes call({List<String>? ids, Input$FindFilterType? filter});
}

class _CopyWithImpl$Variables$Query$FindTaggerScenes<TRes>
    implements CopyWith$Variables$Query$FindTaggerScenes<TRes> {
  _CopyWithImpl$Variables$Query$FindTaggerScenes(this._instance, this._then);

  final Variables$Query$FindTaggerScenes _instance;

  final TRes Function(Variables$Query$FindTaggerScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? ids = _undefined, Object? filter = _undefined}) => _then(
    Variables$Query$FindTaggerScenes._({
      ..._instance._$data,
      if (ids != _undefined) 'ids': (ids as List<String>?),
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindTaggerScenes<TRes>
    implements CopyWith$Variables$Query$FindTaggerScenes<TRes> {
  _CopyWithStubImpl$Variables$Query$FindTaggerScenes(this._res);

  TRes _res;

  call({List<String>? ids, Input$FindFilterType? filter}) => _res;
}

class Query$FindTaggerScenes {
  Query$FindTaggerScenes({
    required this.findScenes,
    this.$__typename = 'Query',
  });

  factory Query$FindTaggerScenes.fromJson(Map<String, dynamic> json) {
    final l$findScenes = json['findScenes'];
    final l$$__typename = json['__typename'];
    return Query$FindTaggerScenes(
      findScenes: Query$FindTaggerScenes$findScenes.fromJson(
        (l$findScenes as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindTaggerScenes$findScenes findScenes;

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
    if (other is! Query$FindTaggerScenes || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$FindTaggerScenes on Query$FindTaggerScenes {
  CopyWith$Query$FindTaggerScenes<Query$FindTaggerScenes> get copyWith =>
      CopyWith$Query$FindTaggerScenes(this, (i) => i);
}

abstract class CopyWith$Query$FindTaggerScenes<TRes> {
  factory CopyWith$Query$FindTaggerScenes(
    Query$FindTaggerScenes instance,
    TRes Function(Query$FindTaggerScenes) then,
  ) = _CopyWithImpl$Query$FindTaggerScenes;

  factory CopyWith$Query$FindTaggerScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$FindTaggerScenes;

  TRes call({
    Query$FindTaggerScenes$findScenes? findScenes,
    String? $__typename,
  });
  CopyWith$Query$FindTaggerScenes$findScenes<TRes> get findScenes;
}

class _CopyWithImpl$Query$FindTaggerScenes<TRes>
    implements CopyWith$Query$FindTaggerScenes<TRes> {
  _CopyWithImpl$Query$FindTaggerScenes(this._instance, this._then);

  final Query$FindTaggerScenes _instance;

  final TRes Function(Query$FindTaggerScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindTaggerScenes(
      findScenes: findScenes == _undefined || findScenes == null
          ? _instance.findScenes
          : (findScenes as Query$FindTaggerScenes$findScenes),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindTaggerScenes$findScenes<TRes> get findScenes {
    final local$findScenes = _instance.findScenes;
    return CopyWith$Query$FindTaggerScenes$findScenes(
      local$findScenes,
      (e) => call(findScenes: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindTaggerScenes<TRes>
    implements CopyWith$Query$FindTaggerScenes<TRes> {
  _CopyWithStubImpl$Query$FindTaggerScenes(this._res);

  TRes _res;

  call({Query$FindTaggerScenes$findScenes? findScenes, String? $__typename}) =>
      _res;

  CopyWith$Query$FindTaggerScenes$findScenes<TRes> get findScenes =>
      CopyWith$Query$FindTaggerScenes$findScenes.stub(_res);
}

const documentNodeQueryFindTaggerScenes = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindTaggerScenes'),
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
          variable: VariableNode(name: NameNode(value: 'filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'FindFilterType'),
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
                        name: NameNode(value: 'stash_ids'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FragmentSpreadNode(
                              name: NameNode(value: 'TaggerStashId'),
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
    fragmentDefinitionTaggerStashId,
  ],
);
Query$FindTaggerScenes _parserFn$Query$FindTaggerScenes(
  Map<String, dynamic> data,
) => Query$FindTaggerScenes.fromJson(data);
typedef OnQueryComplete$Query$FindTaggerScenes = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindTaggerScenes?,
);

class Options$Query$FindTaggerScenes
    extends graphql.QueryOptions<Query$FindTaggerScenes> {
  Options$Query$FindTaggerScenes({
    String? operationName,
    Variables$Query$FindTaggerScenes? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindTaggerScenes? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindTaggerScenes? onComplete,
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
                 data == null ? null : _parserFn$Query$FindTaggerScenes(data),
               ),
         onError: onError,
         document: documentNodeQueryFindTaggerScenes,
         parserFn: _parserFn$Query$FindTaggerScenes,
       );

  final OnQueryComplete$Query$FindTaggerScenes? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindTaggerScenes
    extends graphql.WatchQueryOptions<Query$FindTaggerScenes> {
  WatchOptions$Query$FindTaggerScenes({
    String? operationName,
    Variables$Query$FindTaggerScenes? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindTaggerScenes? typedOptimisticResult,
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
         document: documentNodeQueryFindTaggerScenes,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindTaggerScenes,
       );
}

class FetchMoreOptions$Query$FindTaggerScenes extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindTaggerScenes({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindTaggerScenes? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindTaggerScenes,
       );
}

extension ClientExtension$Query$FindTaggerScenes on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindTaggerScenes>> query$FindTaggerScenes([
    Options$Query$FindTaggerScenes? options,
  ]) async => await this.query(options ?? Options$Query$FindTaggerScenes());

  graphql.ObservableQuery<Query$FindTaggerScenes> watchQuery$FindTaggerScenes([
    WatchOptions$Query$FindTaggerScenes? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindTaggerScenes());

  void writeQuery$FindTaggerScenes({
    required Query$FindTaggerScenes data,
    Variables$Query$FindTaggerScenes? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindTaggerScenes),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindTaggerScenes? readQuery$FindTaggerScenes({
    Variables$Query$FindTaggerScenes? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindTaggerScenes,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindTaggerScenes.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindTaggerScenes>
useQuery$FindTaggerScenes([Options$Query$FindTaggerScenes? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FindTaggerScenes());
graphql.ObservableQuery<Query$FindTaggerScenes> useWatchQuery$FindTaggerScenes([
  WatchOptions$Query$FindTaggerScenes? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindTaggerScenes(),
);

class Query$FindTaggerScenes$Widget
    extends graphql_flutter.Query<Query$FindTaggerScenes> {
  Query$FindTaggerScenes$Widget({
    widgets.Key? key,
    Options$Query$FindTaggerScenes? options,
    required graphql_flutter.QueryBuilder<Query$FindTaggerScenes> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindTaggerScenes(),
         builder: builder,
       );
}

class Query$FindTaggerScenes$findScenes {
  Query$FindTaggerScenes$findScenes({
    required this.scenes,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$FindTaggerScenes$findScenes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$scenes = json['scenes'];
    final l$$__typename = json['__typename'];
    return Query$FindTaggerScenes$findScenes(
      scenes: (l$scenes as List<dynamic>)
          .map(
            (e) => Query$FindTaggerScenes$findScenes$scenes.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$FindTaggerScenes$findScenes$scenes> scenes;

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
    if (other is! Query$FindTaggerScenes$findScenes ||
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

extension UtilityExtension$Query$FindTaggerScenes$findScenes
    on Query$FindTaggerScenes$findScenes {
  CopyWith$Query$FindTaggerScenes$findScenes<Query$FindTaggerScenes$findScenes>
  get copyWith => CopyWith$Query$FindTaggerScenes$findScenes(this, (i) => i);
}

abstract class CopyWith$Query$FindTaggerScenes$findScenes<TRes> {
  factory CopyWith$Query$FindTaggerScenes$findScenes(
    Query$FindTaggerScenes$findScenes instance,
    TRes Function(Query$FindTaggerScenes$findScenes) then,
  ) = _CopyWithImpl$Query$FindTaggerScenes$findScenes;

  factory CopyWith$Query$FindTaggerScenes$findScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$FindTaggerScenes$findScenes;

  TRes call({
    List<Query$FindTaggerScenes$findScenes$scenes>? scenes,
    String? $__typename,
  });
  TRes scenes(
    Iterable<Query$FindTaggerScenes$findScenes$scenes> Function(
      Iterable<
        CopyWith$Query$FindTaggerScenes$findScenes$scenes<
          Query$FindTaggerScenes$findScenes$scenes
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindTaggerScenes$findScenes<TRes>
    implements CopyWith$Query$FindTaggerScenes$findScenes<TRes> {
  _CopyWithImpl$Query$FindTaggerScenes$findScenes(this._instance, this._then);

  final Query$FindTaggerScenes$findScenes _instance;

  final TRes Function(Query$FindTaggerScenes$findScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? scenes = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindTaggerScenes$findScenes(
          scenes: scenes == _undefined || scenes == null
              ? _instance.scenes
              : (scenes as List<Query$FindTaggerScenes$findScenes$scenes>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes scenes(
    Iterable<Query$FindTaggerScenes$findScenes$scenes> Function(
      Iterable<
        CopyWith$Query$FindTaggerScenes$findScenes$scenes<
          Query$FindTaggerScenes$findScenes$scenes
        >
      >,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map(
        (e) => CopyWith$Query$FindTaggerScenes$findScenes$scenes(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindTaggerScenes$findScenes<TRes>
    implements CopyWith$Query$FindTaggerScenes$findScenes<TRes> {
  _CopyWithStubImpl$Query$FindTaggerScenes$findScenes(this._res);

  TRes _res;

  call({
    List<Query$FindTaggerScenes$findScenes$scenes>? scenes,
    String? $__typename,
  }) => _res;

  scenes(_fn) => _res;
}

class Query$FindTaggerScenes$findScenes$scenes {
  Query$FindTaggerScenes$findScenes$scenes({
    required this.id,
    this.title,
    required this.paths,
    required this.files,
    required this.stash_ids,
    this.$__typename = 'Scene',
  });

  factory Query$FindTaggerScenes$findScenes$scenes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$paths = json['paths'];
    final l$files = json['files'];
    final l$stash_ids = json['stash_ids'];
    final l$$__typename = json['__typename'];
    return Query$FindTaggerScenes$findScenes$scenes(
      id: (l$id as String),
      title: (l$title as String?),
      paths: Query$FindTaggerScenes$findScenes$scenes$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Query$FindTaggerScenes$findScenes$scenes$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      stash_ids: (l$stash_ids as List<dynamic>)
          .map(
            (e) => Fragment$TaggerStashId.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final Query$FindTaggerScenes$findScenes$scenes$paths paths;

  final List<Query$FindTaggerScenes$findScenes$scenes$files> files;

  final List<Fragment$TaggerStashId> stash_ids;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$stash_ids = stash_ids;
    _resultData['stash_ids'] = l$stash_ids.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$paths = paths;
    final l$files = files;
    final l$stash_ids = stash_ids;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$paths,
      Object.hashAll(l$files.map((v) => v)),
      Object.hashAll(l$stash_ids.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindTaggerScenes$findScenes$scenes ||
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindTaggerScenes$findScenes$scenes
    on Query$FindTaggerScenes$findScenes$scenes {
  CopyWith$Query$FindTaggerScenes$findScenes$scenes<
    Query$FindTaggerScenes$findScenes$scenes
  >
  get copyWith =>
      CopyWith$Query$FindTaggerScenes$findScenes$scenes(this, (i) => i);
}

abstract class CopyWith$Query$FindTaggerScenes$findScenes$scenes<TRes> {
  factory CopyWith$Query$FindTaggerScenes$findScenes$scenes(
    Query$FindTaggerScenes$findScenes$scenes instance,
    TRes Function(Query$FindTaggerScenes$findScenes$scenes) then,
  ) = _CopyWithImpl$Query$FindTaggerScenes$findScenes$scenes;

  factory CopyWith$Query$FindTaggerScenes$findScenes$scenes.stub(TRes res) =
      _CopyWithStubImpl$Query$FindTaggerScenes$findScenes$scenes;

  TRes call({
    String? id,
    String? title,
    Query$FindTaggerScenes$findScenes$scenes$paths? paths,
    List<Query$FindTaggerScenes$findScenes$scenes$files>? files,
    List<Fragment$TaggerStashId>? stash_ids,
    String? $__typename,
  });
  CopyWith$Query$FindTaggerScenes$findScenes$scenes$paths<TRes> get paths;
  TRes files(
    Iterable<Query$FindTaggerScenes$findScenes$scenes$files> Function(
      Iterable<
        CopyWith$Query$FindTaggerScenes$findScenes$scenes$files<
          Query$FindTaggerScenes$findScenes$scenes$files
        >
      >,
    )
    _fn,
  );
  TRes stash_ids(
    Iterable<Fragment$TaggerStashId> Function(
      Iterable<CopyWith$Fragment$TaggerStashId<Fragment$TaggerStashId>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindTaggerScenes$findScenes$scenes<TRes>
    implements CopyWith$Query$FindTaggerScenes$findScenes$scenes<TRes> {
  _CopyWithImpl$Query$FindTaggerScenes$findScenes$scenes(
    this._instance,
    this._then,
  );

  final Query$FindTaggerScenes$findScenes$scenes _instance;

  final TRes Function(Query$FindTaggerScenes$findScenes$scenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? paths = _undefined,
    Object? files = _undefined,
    Object? stash_ids = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindTaggerScenes$findScenes$scenes(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Query$FindTaggerScenes$findScenes$scenes$paths),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Query$FindTaggerScenes$findScenes$scenes$files>),
      stash_ids: stash_ids == _undefined || stash_ids == null
          ? _instance.stash_ids
          : (stash_ids as List<Fragment$TaggerStashId>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindTaggerScenes$findScenes$scenes$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Query$FindTaggerScenes$findScenes$scenes$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  TRes files(
    Iterable<Query$FindTaggerScenes$findScenes$scenes$files> Function(
      Iterable<
        CopyWith$Query$FindTaggerScenes$findScenes$scenes$files<
          Query$FindTaggerScenes$findScenes$scenes$files
        >
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Query$FindTaggerScenes$findScenes$scenes$files(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );

  TRes stash_ids(
    Iterable<Fragment$TaggerStashId> Function(
      Iterable<CopyWith$Fragment$TaggerStashId<Fragment$TaggerStashId>>,
    )
    _fn,
  ) => call(
    stash_ids: _fn(
      _instance.stash_ids.map(
        (e) => CopyWith$Fragment$TaggerStashId(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindTaggerScenes$findScenes$scenes<TRes>
    implements CopyWith$Query$FindTaggerScenes$findScenes$scenes<TRes> {
  _CopyWithStubImpl$Query$FindTaggerScenes$findScenes$scenes(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    Query$FindTaggerScenes$findScenes$scenes$paths? paths,
    List<Query$FindTaggerScenes$findScenes$scenes$files>? files,
    List<Fragment$TaggerStashId>? stash_ids,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FindTaggerScenes$findScenes$scenes$paths<TRes> get paths =>
      CopyWith$Query$FindTaggerScenes$findScenes$scenes$paths.stub(_res);

  files(_fn) => _res;

  stash_ids(_fn) => _res;
}

class Query$FindTaggerScenes$findScenes$scenes$paths {
  Query$FindTaggerScenes$findScenes$scenes$paths({
    this.screenshot,
    this.$__typename = 'ScenePathsType',
  });

  factory Query$FindTaggerScenes$findScenes$scenes$paths.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$screenshot = json['screenshot'];
    final l$$__typename = json['__typename'];
    return Query$FindTaggerScenes$findScenes$scenes$paths(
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
    if (other is! Query$FindTaggerScenes$findScenes$scenes$paths ||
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

extension UtilityExtension$Query$FindTaggerScenes$findScenes$scenes$paths
    on Query$FindTaggerScenes$findScenes$scenes$paths {
  CopyWith$Query$FindTaggerScenes$findScenes$scenes$paths<
    Query$FindTaggerScenes$findScenes$scenes$paths
  >
  get copyWith =>
      CopyWith$Query$FindTaggerScenes$findScenes$scenes$paths(this, (i) => i);
}

abstract class CopyWith$Query$FindTaggerScenes$findScenes$scenes$paths<TRes> {
  factory CopyWith$Query$FindTaggerScenes$findScenes$scenes$paths(
    Query$FindTaggerScenes$findScenes$scenes$paths instance,
    TRes Function(Query$FindTaggerScenes$findScenes$scenes$paths) then,
  ) = _CopyWithImpl$Query$FindTaggerScenes$findScenes$scenes$paths;

  factory CopyWith$Query$FindTaggerScenes$findScenes$scenes$paths.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FindTaggerScenes$findScenes$scenes$paths;

  TRes call({String? screenshot, String? $__typename});
}

class _CopyWithImpl$Query$FindTaggerScenes$findScenes$scenes$paths<TRes>
    implements CopyWith$Query$FindTaggerScenes$findScenes$scenes$paths<TRes> {
  _CopyWithImpl$Query$FindTaggerScenes$findScenes$scenes$paths(
    this._instance,
    this._then,
  );

  final Query$FindTaggerScenes$findScenes$scenes$paths _instance;

  final TRes Function(Query$FindTaggerScenes$findScenes$scenes$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? screenshot = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindTaggerScenes$findScenes$scenes$paths(
      screenshot: screenshot == _undefined
          ? _instance.screenshot
          : (screenshot as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$FindTaggerScenes$findScenes$scenes$paths<TRes>
    implements CopyWith$Query$FindTaggerScenes$findScenes$scenes$paths<TRes> {
  _CopyWithStubImpl$Query$FindTaggerScenes$findScenes$scenes$paths(this._res);

  TRes _res;

  call({String? screenshot, String? $__typename}) => _res;
}

class Query$FindTaggerScenes$findScenes$scenes$files {
  Query$FindTaggerScenes$findScenes$scenes$files({
    required this.path,
    this.$__typename = 'VideoFile',
  });

  factory Query$FindTaggerScenes$findScenes$scenes$files.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Query$FindTaggerScenes$findScenes$scenes$files(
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
    if (other is! Query$FindTaggerScenes$findScenes$scenes$files ||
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

extension UtilityExtension$Query$FindTaggerScenes$findScenes$scenes$files
    on Query$FindTaggerScenes$findScenes$scenes$files {
  CopyWith$Query$FindTaggerScenes$findScenes$scenes$files<
    Query$FindTaggerScenes$findScenes$scenes$files
  >
  get copyWith =>
      CopyWith$Query$FindTaggerScenes$findScenes$scenes$files(this, (i) => i);
}

abstract class CopyWith$Query$FindTaggerScenes$findScenes$scenes$files<TRes> {
  factory CopyWith$Query$FindTaggerScenes$findScenes$scenes$files(
    Query$FindTaggerScenes$findScenes$scenes$files instance,
    TRes Function(Query$FindTaggerScenes$findScenes$scenes$files) then,
  ) = _CopyWithImpl$Query$FindTaggerScenes$findScenes$scenes$files;

  factory CopyWith$Query$FindTaggerScenes$findScenes$scenes$files.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FindTaggerScenes$findScenes$scenes$files;

  TRes call({String? path, String? $__typename});
}

class _CopyWithImpl$Query$FindTaggerScenes$findScenes$scenes$files<TRes>
    implements CopyWith$Query$FindTaggerScenes$findScenes$scenes$files<TRes> {
  _CopyWithImpl$Query$FindTaggerScenes$findScenes$scenes$files(
    this._instance,
    this._then,
  );

  final Query$FindTaggerScenes$findScenes$scenes$files _instance;

  final TRes Function(Query$FindTaggerScenes$findScenes$scenes$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindTaggerScenes$findScenes$scenes$files(
          path: path == _undefined || path == null
              ? _instance.path
              : (path as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FindTaggerScenes$findScenes$scenes$files<TRes>
    implements CopyWith$Query$FindTaggerScenes$findScenes$scenes$files<TRes> {
  _CopyWithStubImpl$Query$FindTaggerScenes$findScenes$scenes$files(this._res);

  TRes _res;

  call({String? path, String? $__typename}) => _res;
}

class Variables$Query$FindTaggerTags {
  factory Variables$Query$FindTaggerTags({
    List<String>? ids,
    Input$FindFilterType? filter,
  }) => Variables$Query$FindTaggerTags._({
    if (ids != null) r'ids': ids,
    if (filter != null) r'filter': filter,
  });

  Variables$Query$FindTaggerTags._(this._$data);

  factory Variables$Query$FindTaggerTags.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    return Variables$Query$FindTaggerTags._(result$data);
  }

  Map<String, dynamic> _$data;

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindTaggerTags<Variables$Query$FindTaggerTags>
  get copyWith => CopyWith$Variables$Query$FindTaggerTags(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindTaggerTags ||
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
    final l$filter = filter;
    final lOther$filter = other.filter;
    if (_$data.containsKey('filter') != other._$data.containsKey('filter')) {
      return false;
    }
    if (l$filter != lOther$filter) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$ids = ids;
    final l$filter = filter;
    return Object.hashAll([
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
      _$data.containsKey('filter') ? l$filter : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindTaggerTags<TRes> {
  factory CopyWith$Variables$Query$FindTaggerTags(
    Variables$Query$FindTaggerTags instance,
    TRes Function(Variables$Query$FindTaggerTags) then,
  ) = _CopyWithImpl$Variables$Query$FindTaggerTags;

  factory CopyWith$Variables$Query$FindTaggerTags.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindTaggerTags;

  TRes call({List<String>? ids, Input$FindFilterType? filter});
}

class _CopyWithImpl$Variables$Query$FindTaggerTags<TRes>
    implements CopyWith$Variables$Query$FindTaggerTags<TRes> {
  _CopyWithImpl$Variables$Query$FindTaggerTags(this._instance, this._then);

  final Variables$Query$FindTaggerTags _instance;

  final TRes Function(Variables$Query$FindTaggerTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? ids = _undefined, Object? filter = _undefined}) => _then(
    Variables$Query$FindTaggerTags._({
      ..._instance._$data,
      if (ids != _undefined) 'ids': (ids as List<String>?),
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindTaggerTags<TRes>
    implements CopyWith$Variables$Query$FindTaggerTags<TRes> {
  _CopyWithStubImpl$Variables$Query$FindTaggerTags(this._res);

  TRes _res;

  call({List<String>? ids, Input$FindFilterType? filter}) => _res;
}

class Query$FindTaggerTags {
  Query$FindTaggerTags({required this.findTags, this.$__typename = 'Query'});

  factory Query$FindTaggerTags.fromJson(Map<String, dynamic> json) {
    final l$findTags = json['findTags'];
    final l$$__typename = json['__typename'];
    return Query$FindTaggerTags(
      findTags: Query$FindTaggerTags$findTags.fromJson(
        (l$findTags as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindTaggerTags$findTags findTags;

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
    if (other is! Query$FindTaggerTags || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$FindTaggerTags on Query$FindTaggerTags {
  CopyWith$Query$FindTaggerTags<Query$FindTaggerTags> get copyWith =>
      CopyWith$Query$FindTaggerTags(this, (i) => i);
}

abstract class CopyWith$Query$FindTaggerTags<TRes> {
  factory CopyWith$Query$FindTaggerTags(
    Query$FindTaggerTags instance,
    TRes Function(Query$FindTaggerTags) then,
  ) = _CopyWithImpl$Query$FindTaggerTags;

  factory CopyWith$Query$FindTaggerTags.stub(TRes res) =
      _CopyWithStubImpl$Query$FindTaggerTags;

  TRes call({Query$FindTaggerTags$findTags? findTags, String? $__typename});
  CopyWith$Query$FindTaggerTags$findTags<TRes> get findTags;
}

class _CopyWithImpl$Query$FindTaggerTags<TRes>
    implements CopyWith$Query$FindTaggerTags<TRes> {
  _CopyWithImpl$Query$FindTaggerTags(this._instance, this._then);

  final Query$FindTaggerTags _instance;

  final TRes Function(Query$FindTaggerTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findTags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindTaggerTags(
      findTags: findTags == _undefined || findTags == null
          ? _instance.findTags
          : (findTags as Query$FindTaggerTags$findTags),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindTaggerTags$findTags<TRes> get findTags {
    final local$findTags = _instance.findTags;
    return CopyWith$Query$FindTaggerTags$findTags(
      local$findTags,
      (e) => call(findTags: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindTaggerTags<TRes>
    implements CopyWith$Query$FindTaggerTags<TRes> {
  _CopyWithStubImpl$Query$FindTaggerTags(this._res);

  TRes _res;

  call({Query$FindTaggerTags$findTags? findTags, String? $__typename}) => _res;

  CopyWith$Query$FindTaggerTags$findTags<TRes> get findTags =>
      CopyWith$Query$FindTaggerTags$findTags.stub(_res);
}

const documentNodeQueryFindTaggerTags = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindTaggerTags'),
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
          variable: VariableNode(name: NameNode(value: 'filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'FindFilterType'),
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
                        name: NameNode(value: 'aliases'),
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
                              name: NameNode(value: 'TaggerStashId'),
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
    fragmentDefinitionTaggerStashId,
  ],
);
Query$FindTaggerTags _parserFn$Query$FindTaggerTags(
  Map<String, dynamic> data,
) => Query$FindTaggerTags.fromJson(data);
typedef OnQueryComplete$Query$FindTaggerTags = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindTaggerTags?,
);

class Options$Query$FindTaggerTags
    extends graphql.QueryOptions<Query$FindTaggerTags> {
  Options$Query$FindTaggerTags({
    String? operationName,
    Variables$Query$FindTaggerTags? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindTaggerTags? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindTaggerTags? onComplete,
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
                 data == null ? null : _parserFn$Query$FindTaggerTags(data),
               ),
         onError: onError,
         document: documentNodeQueryFindTaggerTags,
         parserFn: _parserFn$Query$FindTaggerTags,
       );

  final OnQueryComplete$Query$FindTaggerTags? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindTaggerTags
    extends graphql.WatchQueryOptions<Query$FindTaggerTags> {
  WatchOptions$Query$FindTaggerTags({
    String? operationName,
    Variables$Query$FindTaggerTags? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindTaggerTags? typedOptimisticResult,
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
         document: documentNodeQueryFindTaggerTags,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindTaggerTags,
       );
}

class FetchMoreOptions$Query$FindTaggerTags extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindTaggerTags({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindTaggerTags? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindTaggerTags,
       );
}

extension ClientExtension$Query$FindTaggerTags on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindTaggerTags>> query$FindTaggerTags([
    Options$Query$FindTaggerTags? options,
  ]) async => await this.query(options ?? Options$Query$FindTaggerTags());

  graphql.ObservableQuery<Query$FindTaggerTags> watchQuery$FindTaggerTags([
    WatchOptions$Query$FindTaggerTags? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindTaggerTags());

  void writeQuery$FindTaggerTags({
    required Query$FindTaggerTags data,
    Variables$Query$FindTaggerTags? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindTaggerTags),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindTaggerTags? readQuery$FindTaggerTags({
    Variables$Query$FindTaggerTags? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFindTaggerTags),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindTaggerTags.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindTaggerTags> useQuery$FindTaggerTags([
  Options$Query$FindTaggerTags? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$FindTaggerTags());
graphql.ObservableQuery<Query$FindTaggerTags> useWatchQuery$FindTaggerTags([
  WatchOptions$Query$FindTaggerTags? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindTaggerTags(),
);

class Query$FindTaggerTags$Widget
    extends graphql_flutter.Query<Query$FindTaggerTags> {
  Query$FindTaggerTags$Widget({
    widgets.Key? key,
    Options$Query$FindTaggerTags? options,
    required graphql_flutter.QueryBuilder<Query$FindTaggerTags> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindTaggerTags(),
         builder: builder,
       );
}

class Query$FindTaggerTags$findTags {
  Query$FindTaggerTags$findTags({
    required this.tags,
    this.$__typename = 'FindTagsResultType',
  });

  factory Query$FindTaggerTags$findTags.fromJson(Map<String, dynamic> json) {
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Query$FindTaggerTags$findTags(
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Query$FindTaggerTags$findTags$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$FindTaggerTags$findTags$tags> tags;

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
    if (other is! Query$FindTaggerTags$findTags ||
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

extension UtilityExtension$Query$FindTaggerTags$findTags
    on Query$FindTaggerTags$findTags {
  CopyWith$Query$FindTaggerTags$findTags<Query$FindTaggerTags$findTags>
  get copyWith => CopyWith$Query$FindTaggerTags$findTags(this, (i) => i);
}

abstract class CopyWith$Query$FindTaggerTags$findTags<TRes> {
  factory CopyWith$Query$FindTaggerTags$findTags(
    Query$FindTaggerTags$findTags instance,
    TRes Function(Query$FindTaggerTags$findTags) then,
  ) = _CopyWithImpl$Query$FindTaggerTags$findTags;

  factory CopyWith$Query$FindTaggerTags$findTags.stub(TRes res) =
      _CopyWithStubImpl$Query$FindTaggerTags$findTags;

  TRes call({
    List<Query$FindTaggerTags$findTags$tags>? tags,
    String? $__typename,
  });
  TRes tags(
    Iterable<Query$FindTaggerTags$findTags$tags> Function(
      Iterable<
        CopyWith$Query$FindTaggerTags$findTags$tags<
          Query$FindTaggerTags$findTags$tags
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindTaggerTags$findTags<TRes>
    implements CopyWith$Query$FindTaggerTags$findTags<TRes> {
  _CopyWithImpl$Query$FindTaggerTags$findTags(this._instance, this._then);

  final Query$FindTaggerTags$findTags _instance;

  final TRes Function(Query$FindTaggerTags$findTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? tags = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindTaggerTags$findTags(
          tags: tags == _undefined || tags == null
              ? _instance.tags
              : (tags as List<Query$FindTaggerTags$findTags$tags>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes tags(
    Iterable<Query$FindTaggerTags$findTags$tags> Function(
      Iterable<
        CopyWith$Query$FindTaggerTags$findTags$tags<
          Query$FindTaggerTags$findTags$tags
        >
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Query$FindTaggerTags$findTags$tags(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindTaggerTags$findTags<TRes>
    implements CopyWith$Query$FindTaggerTags$findTags<TRes> {
  _CopyWithStubImpl$Query$FindTaggerTags$findTags(this._res);

  TRes _res;

  call({List<Query$FindTaggerTags$findTags$tags>? tags, String? $__typename}) =>
      _res;

  tags(_fn) => _res;
}

class Query$FindTaggerTags$findTags$tags {
  Query$FindTaggerTags$findTags$tags({
    required this.id,
    required this.name,
    this.description,
    required this.aliases,
    this.image_path,
    required this.parents,
    required this.stash_ids,
    this.$__typename = 'Tag',
  });

  factory Query$FindTaggerTags$findTags$tags.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$description = json['description'];
    final l$aliases = json['aliases'];
    final l$image_path = json['image_path'];
    final l$parents = json['parents'];
    final l$stash_ids = json['stash_ids'];
    final l$$__typename = json['__typename'];
    return Query$FindTaggerTags$findTags$tags(
      id: (l$id as String),
      name: (l$name as String),
      description: (l$description as String?),
      aliases: (l$aliases as List<dynamic>).map((e) => (e as String)).toList(),
      image_path: (l$image_path as String?),
      parents: (l$parents as List<dynamic>)
          .map(
            (e) => Query$FindTaggerTags$findTags$tags$parents.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      stash_ids: (l$stash_ids as List<dynamic>)
          .map(
            (e) => Fragment$TaggerStashId.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? description;

  final List<String> aliases;

  final String? image_path;

  final List<Query$FindTaggerTags$findTags$tags$parents> parents;

  final List<Fragment$TaggerStashId> stash_ids;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$description = description;
    _resultData['description'] = l$description;
    final l$aliases = aliases;
    _resultData['aliases'] = l$aliases.map((e) => e).toList();
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    final l$parents = parents;
    _resultData['parents'] = l$parents.map((e) => e.toJson()).toList();
    final l$stash_ids = stash_ids;
    _resultData['stash_ids'] = l$stash_ids.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$description = description;
    final l$aliases = aliases;
    final l$image_path = image_path;
    final l$parents = parents;
    final l$stash_ids = stash_ids;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$description,
      Object.hashAll(l$aliases.map((v) => v)),
      l$image_path,
      Object.hashAll(l$parents.map((v) => v)),
      Object.hashAll(l$stash_ids.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindTaggerTags$findTags$tags ||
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
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindTaggerTags$findTags$tags
    on Query$FindTaggerTags$findTags$tags {
  CopyWith$Query$FindTaggerTags$findTags$tags<
    Query$FindTaggerTags$findTags$tags
  >
  get copyWith => CopyWith$Query$FindTaggerTags$findTags$tags(this, (i) => i);
}

abstract class CopyWith$Query$FindTaggerTags$findTags$tags<TRes> {
  factory CopyWith$Query$FindTaggerTags$findTags$tags(
    Query$FindTaggerTags$findTags$tags instance,
    TRes Function(Query$FindTaggerTags$findTags$tags) then,
  ) = _CopyWithImpl$Query$FindTaggerTags$findTags$tags;

  factory CopyWith$Query$FindTaggerTags$findTags$tags.stub(TRes res) =
      _CopyWithStubImpl$Query$FindTaggerTags$findTags$tags;

  TRes call({
    String? id,
    String? name,
    String? description,
    List<String>? aliases,
    String? image_path,
    List<Query$FindTaggerTags$findTags$tags$parents>? parents,
    List<Fragment$TaggerStashId>? stash_ids,
    String? $__typename,
  });
  TRes parents(
    Iterable<Query$FindTaggerTags$findTags$tags$parents> Function(
      Iterable<
        CopyWith$Query$FindTaggerTags$findTags$tags$parents<
          Query$FindTaggerTags$findTags$tags$parents
        >
      >,
    )
    _fn,
  );
  TRes stash_ids(
    Iterable<Fragment$TaggerStashId> Function(
      Iterable<CopyWith$Fragment$TaggerStashId<Fragment$TaggerStashId>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindTaggerTags$findTags$tags<TRes>
    implements CopyWith$Query$FindTaggerTags$findTags$tags<TRes> {
  _CopyWithImpl$Query$FindTaggerTags$findTags$tags(this._instance, this._then);

  final Query$FindTaggerTags$findTags$tags _instance;

  final TRes Function(Query$FindTaggerTags$findTags$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? description = _undefined,
    Object? aliases = _undefined,
    Object? image_path = _undefined,
    Object? parents = _undefined,
    Object? stash_ids = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindTaggerTags$findTags$tags(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      aliases: aliases == _undefined || aliases == null
          ? _instance.aliases
          : (aliases as List<String>),
      image_path: image_path == _undefined
          ? _instance.image_path
          : (image_path as String?),
      parents: parents == _undefined || parents == null
          ? _instance.parents
          : (parents as List<Query$FindTaggerTags$findTags$tags$parents>),
      stash_ids: stash_ids == _undefined || stash_ids == null
          ? _instance.stash_ids
          : (stash_ids as List<Fragment$TaggerStashId>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes parents(
    Iterable<Query$FindTaggerTags$findTags$tags$parents> Function(
      Iterable<
        CopyWith$Query$FindTaggerTags$findTags$tags$parents<
          Query$FindTaggerTags$findTags$tags$parents
        >
      >,
    )
    _fn,
  ) => call(
    parents: _fn(
      _instance.parents.map(
        (e) => CopyWith$Query$FindTaggerTags$findTags$tags$parents(e, (i) => i),
      ),
    ).toList(),
  );

  TRes stash_ids(
    Iterable<Fragment$TaggerStashId> Function(
      Iterable<CopyWith$Fragment$TaggerStashId<Fragment$TaggerStashId>>,
    )
    _fn,
  ) => call(
    stash_ids: _fn(
      _instance.stash_ids.map(
        (e) => CopyWith$Fragment$TaggerStashId(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindTaggerTags$findTags$tags<TRes>
    implements CopyWith$Query$FindTaggerTags$findTags$tags<TRes> {
  _CopyWithStubImpl$Query$FindTaggerTags$findTags$tags(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? description,
    List<String>? aliases,
    String? image_path,
    List<Query$FindTaggerTags$findTags$tags$parents>? parents,
    List<Fragment$TaggerStashId>? stash_ids,
    String? $__typename,
  }) => _res;

  parents(_fn) => _res;

  stash_ids(_fn) => _res;
}

class Query$FindTaggerTags$findTags$tags$parents {
  Query$FindTaggerTags$findTags$tags$parents({
    required this.id,
    this.$__typename = 'Tag',
  });

  factory Query$FindTaggerTags$findTags$tags$parents.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$FindTaggerTags$findTags$tags$parents(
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
    if (other is! Query$FindTaggerTags$findTags$tags$parents ||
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

extension UtilityExtension$Query$FindTaggerTags$findTags$tags$parents
    on Query$FindTaggerTags$findTags$tags$parents {
  CopyWith$Query$FindTaggerTags$findTags$tags$parents<
    Query$FindTaggerTags$findTags$tags$parents
  >
  get copyWith =>
      CopyWith$Query$FindTaggerTags$findTags$tags$parents(this, (i) => i);
}

abstract class CopyWith$Query$FindTaggerTags$findTags$tags$parents<TRes> {
  factory CopyWith$Query$FindTaggerTags$findTags$tags$parents(
    Query$FindTaggerTags$findTags$tags$parents instance,
    TRes Function(Query$FindTaggerTags$findTags$tags$parents) then,
  ) = _CopyWithImpl$Query$FindTaggerTags$findTags$tags$parents;

  factory CopyWith$Query$FindTaggerTags$findTags$tags$parents.stub(TRes res) =
      _CopyWithStubImpl$Query$FindTaggerTags$findTags$tags$parents;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$FindTaggerTags$findTags$tags$parents<TRes>
    implements CopyWith$Query$FindTaggerTags$findTags$tags$parents<TRes> {
  _CopyWithImpl$Query$FindTaggerTags$findTags$tags$parents(
    this._instance,
    this._then,
  );

  final Query$FindTaggerTags$findTags$tags$parents _instance;

  final TRes Function(Query$FindTaggerTags$findTags$tags$parents) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindTaggerTags$findTags$tags$parents(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FindTaggerTags$findTags$tags$parents<TRes>
    implements CopyWith$Query$FindTaggerTags$findTags$tags$parents<TRes> {
  _CopyWithStubImpl$Query$FindTaggerTags$findTags$tags$parents(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}
