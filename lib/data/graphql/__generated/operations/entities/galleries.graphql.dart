import '../../schema/types/filters.graphql.dart';
import '../../schema/types/performer.graphql.dart';
import 'common.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$GalleryCard {
  Fragment$GalleryCard({
    required this.id,
    this.title,
    this.code,
    this.date,
    this.rating100,
    required this.organized,
    this.photographer,
    required this.image_count,
    required this.created_at,
    required this.updated_at,
    required this.paths,
    this.cover,
    required this.files,
    this.folder,
    this.studio,
    required this.performers,
    required this.tags,
    required this.scenes,
    this.$__typename = 'Gallery',
  });

  factory Fragment$GalleryCard.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$code = json['code'];
    final l$date = json['date'];
    final l$rating100 = json['rating100'];
    final l$organized = json['organized'];
    final l$photographer = json['photographer'];
    final l$image_count = json['image_count'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$paths = json['paths'];
    final l$cover = json['cover'];
    final l$files = json['files'];
    final l$folder = json['folder'];
    final l$studio = json['studio'];
    final l$performers = json['performers'];
    final l$tags = json['tags'];
    final l$scenes = json['scenes'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryCard(
      id: (l$id as String),
      title: (l$title as String?),
      code: (l$code as String?),
      date: (l$date as String?),
      rating100: (l$rating100 as int?),
      organized: (l$organized as bool),
      photographer: (l$photographer as String?),
      image_count: (l$image_count as int),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      paths: Fragment$GalleryCard$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      cover: l$cover == null
          ? null
          : Fragment$GalleryCard$cover.fromJson(
              (l$cover as Map<String, dynamic>),
            ),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$GalleryCard$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      folder: l$folder == null
          ? null
          : Fragment$GalleryCard$folder.fromJson(
              (l$folder as Map<String, dynamic>),
            ),
      studio: l$studio == null
          ? null
          : Fragment$StudioRef.fromJson((l$studio as Map<String, dynamic>)),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Fragment$GalleryCard$performers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) =>
                Fragment$GalleryCard$tags.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      scenes: (l$scenes as List<dynamic>)
          .map(
            (e) => Fragment$GalleryCard$scenes.fromJson(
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

  final int? rating100;

  final bool organized;

  final String? photographer;

  final int image_count;

  final DateTime created_at;

  final DateTime updated_at;

  final Fragment$GalleryCard$paths paths;

  final Fragment$GalleryCard$cover? cover;

  final List<Fragment$GalleryCard$files> files;

  final Fragment$GalleryCard$folder? folder;

  final Fragment$StudioRef? studio;

  final List<Fragment$GalleryCard$performers> performers;

  final List<Fragment$GalleryCard$tags> tags;

  final List<Fragment$GalleryCard$scenes> scenes;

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
    final l$photographer = photographer;
    _resultData['photographer'] = l$photographer;
    final l$image_count = image_count;
    _resultData['image_count'] = l$image_count;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    final l$cover = cover;
    _resultData['cover'] = l$cover?.toJson();
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$folder = folder;
    _resultData['folder'] = l$folder?.toJson();
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$scenes = scenes;
    _resultData['scenes'] = l$scenes.map((e) => e.toJson()).toList();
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
    final l$photographer = photographer;
    final l$image_count = image_count;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$paths = paths;
    final l$cover = cover;
    final l$files = files;
    final l$folder = folder;
    final l$studio = studio;
    final l$performers = performers;
    final l$tags = tags;
    final l$scenes = scenes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$code,
      l$date,
      l$rating100,
      l$organized,
      l$photographer,
      l$image_count,
      l$created_at,
      l$updated_at,
      l$paths,
      l$cover,
      Object.hashAll(l$files.map((v) => v)),
      l$folder,
      l$studio,
      Object.hashAll(l$performers.map((v) => v)),
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$scenes.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryCard || runtimeType != other.runtimeType) {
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
    final l$photographer = photographer;
    final lOther$photographer = other.photographer;
    if (l$photographer != lOther$photographer) {
      return false;
    }
    final l$image_count = image_count;
    final lOther$image_count = other.image_count;
    if (l$image_count != lOther$image_count) {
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
    final l$cover = cover;
    final lOther$cover = other.cover;
    if (l$cover != lOther$cover) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GalleryCard on Fragment$GalleryCard {
  CopyWith$Fragment$GalleryCard<Fragment$GalleryCard> get copyWith =>
      CopyWith$Fragment$GalleryCard(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryCard<TRes> {
  factory CopyWith$Fragment$GalleryCard(
    Fragment$GalleryCard instance,
    TRes Function(Fragment$GalleryCard) then,
  ) = _CopyWithImpl$Fragment$GalleryCard;

  factory CopyWith$Fragment$GalleryCard.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryCard;

  TRes call({
    String? id,
    String? title,
    String? code,
    String? date,
    int? rating100,
    bool? organized,
    String? photographer,
    int? image_count,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$GalleryCard$paths? paths,
    Fragment$GalleryCard$cover? cover,
    List<Fragment$GalleryCard$files>? files,
    Fragment$GalleryCard$folder? folder,
    Fragment$StudioRef? studio,
    List<Fragment$GalleryCard$performers>? performers,
    List<Fragment$GalleryCard$tags>? tags,
    List<Fragment$GalleryCard$scenes>? scenes,
    String? $__typename,
  });
  CopyWith$Fragment$GalleryCard$paths<TRes> get paths;
  CopyWith$Fragment$GalleryCard$cover<TRes> get cover;
  TRes files(
    Iterable<Fragment$GalleryCard$files> Function(
      Iterable<CopyWith$Fragment$GalleryCard$files<Fragment$GalleryCard$files>>,
    )
    _fn,
  );
  CopyWith$Fragment$GalleryCard$folder<TRes> get folder;
  CopyWith$Fragment$StudioRef<TRes> get studio;
  TRes performers(
    Iterable<Fragment$GalleryCard$performers> Function(
      Iterable<
        CopyWith$Fragment$GalleryCard$performers<
          Fragment$GalleryCard$performers
        >
      >,
    )
    _fn,
  );
  TRes tags(
    Iterable<Fragment$GalleryCard$tags> Function(
      Iterable<CopyWith$Fragment$GalleryCard$tags<Fragment$GalleryCard$tags>>,
    )
    _fn,
  );
  TRes scenes(
    Iterable<Fragment$GalleryCard$scenes> Function(
      Iterable<
        CopyWith$Fragment$GalleryCard$scenes<Fragment$GalleryCard$scenes>
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$GalleryCard<TRes>
    implements CopyWith$Fragment$GalleryCard<TRes> {
  _CopyWithImpl$Fragment$GalleryCard(this._instance, this._then);

  final Fragment$GalleryCard _instance;

  final TRes Function(Fragment$GalleryCard) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? code = _undefined,
    Object? date = _undefined,
    Object? rating100 = _undefined,
    Object? organized = _undefined,
    Object? photographer = _undefined,
    Object? image_count = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? paths = _undefined,
    Object? cover = _undefined,
    Object? files = _undefined,
    Object? folder = _undefined,
    Object? studio = _undefined,
    Object? performers = _undefined,
    Object? tags = _undefined,
    Object? scenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryCard(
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
      photographer: photographer == _undefined
          ? _instance.photographer
          : (photographer as String?),
      image_count: image_count == _undefined || image_count == null
          ? _instance.image_count
          : (image_count as int),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$GalleryCard$paths),
      cover: cover == _undefined
          ? _instance.cover
          : (cover as Fragment$GalleryCard$cover?),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$GalleryCard$files>),
      folder: folder == _undefined
          ? _instance.folder
          : (folder as Fragment$GalleryCard$folder?),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$StudioRef?),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers as List<Fragment$GalleryCard$performers>),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$GalleryCard$tags>),
      scenes: scenes == _undefined || scenes == null
          ? _instance.scenes
          : (scenes as List<Fragment$GalleryCard$scenes>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GalleryCard$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$GalleryCard$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  CopyWith$Fragment$GalleryCard$cover<TRes> get cover {
    final local$cover = _instance.cover;
    return local$cover == null
        ? CopyWith$Fragment$GalleryCard$cover.stub(_then(_instance))
        : CopyWith$Fragment$GalleryCard$cover(
            local$cover,
            (e) => call(cover: e),
          );
  }

  TRes files(
    Iterable<Fragment$GalleryCard$files> Function(
      Iterable<CopyWith$Fragment$GalleryCard$files<Fragment$GalleryCard$files>>,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$GalleryCard$files(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$GalleryCard$folder<TRes> get folder {
    final local$folder = _instance.folder;
    return local$folder == null
        ? CopyWith$Fragment$GalleryCard$folder.stub(_then(_instance))
        : CopyWith$Fragment$GalleryCard$folder(
            local$folder,
            (e) => call(folder: e),
          );
  }

  CopyWith$Fragment$StudioRef<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Fragment$StudioRef.stub(_then(_instance))
        : CopyWith$Fragment$StudioRef(local$studio, (e) => call(studio: e));
  }

  TRes performers(
    Iterable<Fragment$GalleryCard$performers> Function(
      Iterable<
        CopyWith$Fragment$GalleryCard$performers<
          Fragment$GalleryCard$performers
        >
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Fragment$GalleryCard$performers(e, (i) => i),
      ),
    ).toList(),
  );

  TRes tags(
    Iterable<Fragment$GalleryCard$tags> Function(
      Iterable<CopyWith$Fragment$GalleryCard$tags<Fragment$GalleryCard$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$GalleryCard$tags(e, (i) => i),
      ),
    ).toList(),
  );

  TRes scenes(
    Iterable<Fragment$GalleryCard$scenes> Function(
      Iterable<
        CopyWith$Fragment$GalleryCard$scenes<Fragment$GalleryCard$scenes>
      >,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map(
        (e) => CopyWith$Fragment$GalleryCard$scenes(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$GalleryCard<TRes>
    implements CopyWith$Fragment$GalleryCard<TRes> {
  _CopyWithStubImpl$Fragment$GalleryCard(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    String? code,
    String? date,
    int? rating100,
    bool? organized,
    String? photographer,
    int? image_count,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$GalleryCard$paths? paths,
    Fragment$GalleryCard$cover? cover,
    List<Fragment$GalleryCard$files>? files,
    Fragment$GalleryCard$folder? folder,
    Fragment$StudioRef? studio,
    List<Fragment$GalleryCard$performers>? performers,
    List<Fragment$GalleryCard$tags>? tags,
    List<Fragment$GalleryCard$scenes>? scenes,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$GalleryCard$paths<TRes> get paths =>
      CopyWith$Fragment$GalleryCard$paths.stub(_res);

  CopyWith$Fragment$GalleryCard$cover<TRes> get cover =>
      CopyWith$Fragment$GalleryCard$cover.stub(_res);

  files(_fn) => _res;

  CopyWith$Fragment$GalleryCard$folder<TRes> get folder =>
      CopyWith$Fragment$GalleryCard$folder.stub(_res);

  CopyWith$Fragment$StudioRef<TRes> get studio =>
      CopyWith$Fragment$StudioRef.stub(_res);

  performers(_fn) => _res;

  tags(_fn) => _res;

  scenes(_fn) => _res;
}

const fragmentDefinitionGalleryCard = FragmentDefinitionNode(
  name: NameNode(value: 'GalleryCard'),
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
        name: NameNode(value: 'photographer'),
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
              name: NameNode(value: 'cover'),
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
        name: NameNode(value: 'cover'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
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
const documentNodeFragmentGalleryCard = DocumentNode(
  definitions: [fragmentDefinitionGalleryCard, fragmentDefinitionStudioRef],
);

extension ClientExtension$Fragment$GalleryCard on graphql.GraphQLClient {
  void writeFragment$GalleryCard({
    required Fragment$GalleryCard data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'GalleryCard',
        document: documentNodeFragmentGalleryCard,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$GalleryCard? readFragment$GalleryCard({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'GalleryCard',
          document: documentNodeFragmentGalleryCard,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$GalleryCard.fromJson(result);
  }
}

class Fragment$GalleryCard$paths {
  Fragment$GalleryCard$paths({
    required this.cover,
    required this.preview,
    this.$__typename = 'GalleryPathsType',
  });

  factory Fragment$GalleryCard$paths.fromJson(Map<String, dynamic> json) {
    final l$cover = json['cover'];
    final l$preview = json['preview'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryCard$paths(
      cover: (l$cover as String),
      preview: (l$preview as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String cover;

  final String preview;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$cover = cover;
    _resultData['cover'] = l$cover;
    final l$preview = preview;
    _resultData['preview'] = l$preview;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$cover = cover;
    final l$preview = preview;
    final l$$__typename = $__typename;
    return Object.hashAll([l$cover, l$preview, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryCard$paths ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$cover = cover;
    final lOther$cover = other.cover;
    if (l$cover != lOther$cover) {
      return false;
    }
    final l$preview = preview;
    final lOther$preview = other.preview;
    if (l$preview != lOther$preview) {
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

extension UtilityExtension$Fragment$GalleryCard$paths
    on Fragment$GalleryCard$paths {
  CopyWith$Fragment$GalleryCard$paths<Fragment$GalleryCard$paths>
  get copyWith => CopyWith$Fragment$GalleryCard$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryCard$paths<TRes> {
  factory CopyWith$Fragment$GalleryCard$paths(
    Fragment$GalleryCard$paths instance,
    TRes Function(Fragment$GalleryCard$paths) then,
  ) = _CopyWithImpl$Fragment$GalleryCard$paths;

  factory CopyWith$Fragment$GalleryCard$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryCard$paths;

  TRes call({String? cover, String? preview, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryCard$paths<TRes>
    implements CopyWith$Fragment$GalleryCard$paths<TRes> {
  _CopyWithImpl$Fragment$GalleryCard$paths(this._instance, this._then);

  final Fragment$GalleryCard$paths _instance;

  final TRes Function(Fragment$GalleryCard$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? cover = _undefined,
    Object? preview = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryCard$paths(
      cover: cover == _undefined || cover == null
          ? _instance.cover
          : (cover as String),
      preview: preview == _undefined || preview == null
          ? _instance.preview
          : (preview as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryCard$paths<TRes>
    implements CopyWith$Fragment$GalleryCard$paths<TRes> {
  _CopyWithStubImpl$Fragment$GalleryCard$paths(this._res);

  TRes _res;

  call({String? cover, String? preview, String? $__typename}) => _res;
}

class Fragment$GalleryCard$cover {
  Fragment$GalleryCard$cover({
    required this.visual_files,
    this.$__typename = 'Image',
  });

  factory Fragment$GalleryCard$cover.fromJson(Map<String, dynamic> json) {
    final l$visual_files = json['visual_files'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryCard$cover(
      visual_files: (l$visual_files as List<dynamic>)
          .map(
            (e) => Fragment$GalleryCard$cover$visual_files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$GalleryCard$cover$visual_files> visual_files;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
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
    final l$visual_files = visual_files;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$visual_files.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryCard$cover ||
        runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$GalleryCard$cover
    on Fragment$GalleryCard$cover {
  CopyWith$Fragment$GalleryCard$cover<Fragment$GalleryCard$cover>
  get copyWith => CopyWith$Fragment$GalleryCard$cover(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryCard$cover<TRes> {
  factory CopyWith$Fragment$GalleryCard$cover(
    Fragment$GalleryCard$cover instance,
    TRes Function(Fragment$GalleryCard$cover) then,
  ) = _CopyWithImpl$Fragment$GalleryCard$cover;

  factory CopyWith$Fragment$GalleryCard$cover.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryCard$cover;

  TRes call({
    List<Fragment$GalleryCard$cover$visual_files>? visual_files,
    String? $__typename,
  });
  TRes visual_files(
    Iterable<Fragment$GalleryCard$cover$visual_files> Function(
      Iterable<
        CopyWith$Fragment$GalleryCard$cover$visual_files<
          Fragment$GalleryCard$cover$visual_files
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$GalleryCard$cover<TRes>
    implements CopyWith$Fragment$GalleryCard$cover<TRes> {
  _CopyWithImpl$Fragment$GalleryCard$cover(this._instance, this._then);

  final Fragment$GalleryCard$cover _instance;

  final TRes Function(Fragment$GalleryCard$cover) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? visual_files = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryCard$cover(
      visual_files: visual_files == _undefined || visual_files == null
          ? _instance.visual_files
          : (visual_files as List<Fragment$GalleryCard$cover$visual_files>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes visual_files(
    Iterable<Fragment$GalleryCard$cover$visual_files> Function(
      Iterable<
        CopyWith$Fragment$GalleryCard$cover$visual_files<
          Fragment$GalleryCard$cover$visual_files
        >
      >,
    )
    _fn,
  ) => call(
    visual_files: _fn(
      _instance.visual_files.map(
        (e) => CopyWith$Fragment$GalleryCard$cover$visual_files(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$GalleryCard$cover<TRes>
    implements CopyWith$Fragment$GalleryCard$cover<TRes> {
  _CopyWithStubImpl$Fragment$GalleryCard$cover(this._res);

  TRes _res;

  call({
    List<Fragment$GalleryCard$cover$visual_files>? visual_files,
    String? $__typename,
  }) => _res;

  visual_files(_fn) => _res;
}

class Fragment$GalleryCard$cover$visual_files {
  Fragment$GalleryCard$cover$visual_files({required this.$__typename});

  factory Fragment$GalleryCard$cover$visual_files.fromJson(
    Map<String, dynamic> json,
  ) {
    switch (json["__typename"] as String) {
      case "ImageFile":
        return Fragment$GalleryCard$cover$visual_files$$ImageFile.fromJson(
          json,
        );

      case "VideoFile":
        return Fragment$GalleryCard$cover$visual_files$$VideoFile.fromJson(
          json,
        );

      default:
        final l$$__typename = json['__typename'];
        return Fragment$GalleryCard$cover$visual_files(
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
    if (other is! Fragment$GalleryCard$cover$visual_files ||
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

extension UtilityExtension$Fragment$GalleryCard$cover$visual_files
    on Fragment$GalleryCard$cover$visual_files {
  CopyWith$Fragment$GalleryCard$cover$visual_files<
    Fragment$GalleryCard$cover$visual_files
  >
  get copyWith =>
      CopyWith$Fragment$GalleryCard$cover$visual_files(this, (i) => i);

  _T when<_T>({
    required _T Function(Fragment$GalleryCard$cover$visual_files$$ImageFile)
    imageFile,
    required _T Function(Fragment$GalleryCard$cover$visual_files$$VideoFile)
    videoFile,
    required _T Function() orElse,
  }) {
    switch ($__typename) {
      case "ImageFile":
        return imageFile(
          this as Fragment$GalleryCard$cover$visual_files$$ImageFile,
        );

      case "VideoFile":
        return videoFile(
          this as Fragment$GalleryCard$cover$visual_files$$VideoFile,
        );

      default:
        return orElse();
    }
  }

  _T maybeWhen<_T>({
    _T Function(Fragment$GalleryCard$cover$visual_files$$ImageFile)? imageFile,
    _T Function(Fragment$GalleryCard$cover$visual_files$$VideoFile)? videoFile,
    required _T Function() orElse,
  }) {
    switch ($__typename) {
      case "ImageFile":
        if (imageFile != null) {
          return imageFile(
            this as Fragment$GalleryCard$cover$visual_files$$ImageFile,
          );
        } else {
          return orElse();
        }

      case "VideoFile":
        if (videoFile != null) {
          return videoFile(
            this as Fragment$GalleryCard$cover$visual_files$$VideoFile,
          );
        } else {
          return orElse();
        }

      default:
        return orElse();
    }
  }
}

abstract class CopyWith$Fragment$GalleryCard$cover$visual_files<TRes> {
  factory CopyWith$Fragment$GalleryCard$cover$visual_files(
    Fragment$GalleryCard$cover$visual_files instance,
    TRes Function(Fragment$GalleryCard$cover$visual_files) then,
  ) = _CopyWithImpl$Fragment$GalleryCard$cover$visual_files;

  factory CopyWith$Fragment$GalleryCard$cover$visual_files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryCard$cover$visual_files;

  TRes call({String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryCard$cover$visual_files<TRes>
    implements CopyWith$Fragment$GalleryCard$cover$visual_files<TRes> {
  _CopyWithImpl$Fragment$GalleryCard$cover$visual_files(
    this._instance,
    this._then,
  );

  final Fragment$GalleryCard$cover$visual_files _instance;

  final TRes Function(Fragment$GalleryCard$cover$visual_files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? $__typename = _undefined}) => _then(
    Fragment$GalleryCard$cover$visual_files(
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryCard$cover$visual_files<TRes>
    implements CopyWith$Fragment$GalleryCard$cover$visual_files<TRes> {
  _CopyWithStubImpl$Fragment$GalleryCard$cover$visual_files(this._res);

  TRes _res;

  call({String? $__typename}) => _res;
}

class Fragment$GalleryCard$cover$visual_files$$ImageFile
    implements Fragment$GalleryCard$cover$visual_files {
  Fragment$GalleryCard$cover$visual_files$$ImageFile({
    required this.width,
    required this.height,
    this.$__typename = 'ImageFile',
  });

  factory Fragment$GalleryCard$cover$visual_files$$ImageFile.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$width = json['width'];
    final l$height = json['height'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryCard$cover$visual_files$$ImageFile(
      width: (l$width as int),
      height: (l$height as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int width;

  final int height;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$width = width;
    _resultData['width'] = l$width;
    final l$height = height;
    _resultData['height'] = l$height;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$width = width;
    final l$height = height;
    final l$$__typename = $__typename;
    return Object.hashAll([l$width, l$height, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryCard$cover$visual_files$$ImageFile ||
        runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GalleryCard$cover$visual_files$$ImageFile
    on Fragment$GalleryCard$cover$visual_files$$ImageFile {
  CopyWith$Fragment$GalleryCard$cover$visual_files$$ImageFile<
    Fragment$GalleryCard$cover$visual_files$$ImageFile
  >
  get copyWith => CopyWith$Fragment$GalleryCard$cover$visual_files$$ImageFile(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Fragment$GalleryCard$cover$visual_files$$ImageFile<
  TRes
> {
  factory CopyWith$Fragment$GalleryCard$cover$visual_files$$ImageFile(
    Fragment$GalleryCard$cover$visual_files$$ImageFile instance,
    TRes Function(Fragment$GalleryCard$cover$visual_files$$ImageFile) then,
  ) = _CopyWithImpl$Fragment$GalleryCard$cover$visual_files$$ImageFile;

  factory CopyWith$Fragment$GalleryCard$cover$visual_files$$ImageFile.stub(
    TRes res,
  ) = _CopyWithStubImpl$Fragment$GalleryCard$cover$visual_files$$ImageFile;

  TRes call({int? width, int? height, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryCard$cover$visual_files$$ImageFile<TRes>
    implements
        CopyWith$Fragment$GalleryCard$cover$visual_files$$ImageFile<TRes> {
  _CopyWithImpl$Fragment$GalleryCard$cover$visual_files$$ImageFile(
    this._instance,
    this._then,
  );

  final Fragment$GalleryCard$cover$visual_files$$ImageFile _instance;

  final TRes Function(Fragment$GalleryCard$cover$visual_files$$ImageFile) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? width = _undefined,
    Object? height = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryCard$cover$visual_files$$ImageFile(
      width: width == _undefined || width == null
          ? _instance.width
          : (width as int),
      height: height == _undefined || height == null
          ? _instance.height
          : (height as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryCard$cover$visual_files$$ImageFile<TRes>
    implements
        CopyWith$Fragment$GalleryCard$cover$visual_files$$ImageFile<TRes> {
  _CopyWithStubImpl$Fragment$GalleryCard$cover$visual_files$$ImageFile(
    this._res,
  );

  TRes _res;

  call({int? width, int? height, String? $__typename}) => _res;
}

class Fragment$GalleryCard$cover$visual_files$$VideoFile
    implements Fragment$GalleryCard$cover$visual_files {
  Fragment$GalleryCard$cover$visual_files$$VideoFile({
    required this.width,
    required this.height,
    this.$__typename = 'VideoFile',
  });

  factory Fragment$GalleryCard$cover$visual_files$$VideoFile.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$width = json['width'];
    final l$height = json['height'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryCard$cover$visual_files$$VideoFile(
      width: (l$width as int),
      height: (l$height as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int width;

  final int height;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$width = width;
    _resultData['width'] = l$width;
    final l$height = height;
    _resultData['height'] = l$height;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$width = width;
    final l$height = height;
    final l$$__typename = $__typename;
    return Object.hashAll([l$width, l$height, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryCard$cover$visual_files$$VideoFile ||
        runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GalleryCard$cover$visual_files$$VideoFile
    on Fragment$GalleryCard$cover$visual_files$$VideoFile {
  CopyWith$Fragment$GalleryCard$cover$visual_files$$VideoFile<
    Fragment$GalleryCard$cover$visual_files$$VideoFile
  >
  get copyWith => CopyWith$Fragment$GalleryCard$cover$visual_files$$VideoFile(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Fragment$GalleryCard$cover$visual_files$$VideoFile<
  TRes
> {
  factory CopyWith$Fragment$GalleryCard$cover$visual_files$$VideoFile(
    Fragment$GalleryCard$cover$visual_files$$VideoFile instance,
    TRes Function(Fragment$GalleryCard$cover$visual_files$$VideoFile) then,
  ) = _CopyWithImpl$Fragment$GalleryCard$cover$visual_files$$VideoFile;

  factory CopyWith$Fragment$GalleryCard$cover$visual_files$$VideoFile.stub(
    TRes res,
  ) = _CopyWithStubImpl$Fragment$GalleryCard$cover$visual_files$$VideoFile;

  TRes call({int? width, int? height, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryCard$cover$visual_files$$VideoFile<TRes>
    implements
        CopyWith$Fragment$GalleryCard$cover$visual_files$$VideoFile<TRes> {
  _CopyWithImpl$Fragment$GalleryCard$cover$visual_files$$VideoFile(
    this._instance,
    this._then,
  );

  final Fragment$GalleryCard$cover$visual_files$$VideoFile _instance;

  final TRes Function(Fragment$GalleryCard$cover$visual_files$$VideoFile) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? width = _undefined,
    Object? height = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryCard$cover$visual_files$$VideoFile(
      width: width == _undefined || width == null
          ? _instance.width
          : (width as int),
      height: height == _undefined || height == null
          ? _instance.height
          : (height as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryCard$cover$visual_files$$VideoFile<TRes>
    implements
        CopyWith$Fragment$GalleryCard$cover$visual_files$$VideoFile<TRes> {
  _CopyWithStubImpl$Fragment$GalleryCard$cover$visual_files$$VideoFile(
    this._res,
  );

  TRes _res;

  call({int? width, int? height, String? $__typename}) => _res;
}

class Fragment$GalleryCard$files {
  Fragment$GalleryCard$files({
    required this.id,
    required this.basename,
    this.$__typename = 'GalleryFile',
  });

  factory Fragment$GalleryCard$files.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$basename = json['basename'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryCard$files(
      id: (l$id as String),
      basename: (l$basename as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String basename;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$basename = basename;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$basename, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryCard$files ||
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GalleryCard$files
    on Fragment$GalleryCard$files {
  CopyWith$Fragment$GalleryCard$files<Fragment$GalleryCard$files>
  get copyWith => CopyWith$Fragment$GalleryCard$files(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryCard$files<TRes> {
  factory CopyWith$Fragment$GalleryCard$files(
    Fragment$GalleryCard$files instance,
    TRes Function(Fragment$GalleryCard$files) then,
  ) = _CopyWithImpl$Fragment$GalleryCard$files;

  factory CopyWith$Fragment$GalleryCard$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryCard$files;

  TRes call({String? id, String? basename, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryCard$files<TRes>
    implements CopyWith$Fragment$GalleryCard$files<TRes> {
  _CopyWithImpl$Fragment$GalleryCard$files(this._instance, this._then);

  final Fragment$GalleryCard$files _instance;

  final TRes Function(Fragment$GalleryCard$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? basename = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryCard$files(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryCard$files<TRes>
    implements CopyWith$Fragment$GalleryCard$files<TRes> {
  _CopyWithStubImpl$Fragment$GalleryCard$files(this._res);

  TRes _res;

  call({String? id, String? basename, String? $__typename}) => _res;
}

class Fragment$GalleryCard$folder {
  Fragment$GalleryCard$folder({
    required this.id,
    required this.path,
    this.$__typename = 'Folder',
  });

  factory Fragment$GalleryCard$folder.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryCard$folder(
      id: (l$id as String),
      path: (l$path as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$path = path;
    _resultData['path'] = l$path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$path = path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryCard$folder ||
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GalleryCard$folder
    on Fragment$GalleryCard$folder {
  CopyWith$Fragment$GalleryCard$folder<Fragment$GalleryCard$folder>
  get copyWith => CopyWith$Fragment$GalleryCard$folder(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryCard$folder<TRes> {
  factory CopyWith$Fragment$GalleryCard$folder(
    Fragment$GalleryCard$folder instance,
    TRes Function(Fragment$GalleryCard$folder) then,
  ) = _CopyWithImpl$Fragment$GalleryCard$folder;

  factory CopyWith$Fragment$GalleryCard$folder.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryCard$folder;

  TRes call({String? id, String? path, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryCard$folder<TRes>
    implements CopyWith$Fragment$GalleryCard$folder<TRes> {
  _CopyWithImpl$Fragment$GalleryCard$folder(this._instance, this._then);

  final Fragment$GalleryCard$folder _instance;

  final TRes Function(Fragment$GalleryCard$folder) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? path = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryCard$folder(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryCard$folder<TRes>
    implements CopyWith$Fragment$GalleryCard$folder<TRes> {
  _CopyWithStubImpl$Fragment$GalleryCard$folder(this._res);

  TRes _res;

  call({String? id, String? path, String? $__typename}) => _res;
}

class Fragment$GalleryCard$performers {
  Fragment$GalleryCard$performers({
    required this.id,
    required this.name,
    this.image_path,
    this.$__typename = 'Performer',
  });

  factory Fragment$GalleryCard$performers.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$image_path = json['image_path'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryCard$performers(
      id: (l$id as String),
      name: (l$name as String),
      image_path: (l$image_path as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? image_path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$image_path = image_path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$image_path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryCard$performers ||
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
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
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

extension UtilityExtension$Fragment$GalleryCard$performers
    on Fragment$GalleryCard$performers {
  CopyWith$Fragment$GalleryCard$performers<Fragment$GalleryCard$performers>
  get copyWith => CopyWith$Fragment$GalleryCard$performers(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryCard$performers<TRes> {
  factory CopyWith$Fragment$GalleryCard$performers(
    Fragment$GalleryCard$performers instance,
    TRes Function(Fragment$GalleryCard$performers) then,
  ) = _CopyWithImpl$Fragment$GalleryCard$performers;

  factory CopyWith$Fragment$GalleryCard$performers.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryCard$performers;

  TRes call({
    String? id,
    String? name,
    String? image_path,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$GalleryCard$performers<TRes>
    implements CopyWith$Fragment$GalleryCard$performers<TRes> {
  _CopyWithImpl$Fragment$GalleryCard$performers(this._instance, this._then);

  final Fragment$GalleryCard$performers _instance;

  final TRes Function(Fragment$GalleryCard$performers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? image_path = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryCard$performers(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      image_path: image_path == _undefined
          ? _instance.image_path
          : (image_path as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryCard$performers<TRes>
    implements CopyWith$Fragment$GalleryCard$performers<TRes> {
  _CopyWithStubImpl$Fragment$GalleryCard$performers(this._res);

  TRes _res;

  call({String? id, String? name, String? image_path, String? $__typename}) =>
      _res;
}

class Fragment$GalleryCard$tags {
  Fragment$GalleryCard$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$GalleryCard$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryCard$tags(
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
    if (other is! Fragment$GalleryCard$tags ||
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

extension UtilityExtension$Fragment$GalleryCard$tags
    on Fragment$GalleryCard$tags {
  CopyWith$Fragment$GalleryCard$tags<Fragment$GalleryCard$tags> get copyWith =>
      CopyWith$Fragment$GalleryCard$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryCard$tags<TRes> {
  factory CopyWith$Fragment$GalleryCard$tags(
    Fragment$GalleryCard$tags instance,
    TRes Function(Fragment$GalleryCard$tags) then,
  ) = _CopyWithImpl$Fragment$GalleryCard$tags;

  factory CopyWith$Fragment$GalleryCard$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryCard$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryCard$tags<TRes>
    implements CopyWith$Fragment$GalleryCard$tags<TRes> {
  _CopyWithImpl$Fragment$GalleryCard$tags(this._instance, this._then);

  final Fragment$GalleryCard$tags _instance;

  final TRes Function(Fragment$GalleryCard$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryCard$tags(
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

class _CopyWithStubImpl$Fragment$GalleryCard$tags<TRes>
    implements CopyWith$Fragment$GalleryCard$tags<TRes> {
  _CopyWithStubImpl$Fragment$GalleryCard$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$GalleryCard$scenes {
  Fragment$GalleryCard$scenes({required this.id, this.$__typename = 'Scene'});

  factory Fragment$GalleryCard$scenes.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryCard$scenes(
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
    if (other is! Fragment$GalleryCard$scenes ||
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

extension UtilityExtension$Fragment$GalleryCard$scenes
    on Fragment$GalleryCard$scenes {
  CopyWith$Fragment$GalleryCard$scenes<Fragment$GalleryCard$scenes>
  get copyWith => CopyWith$Fragment$GalleryCard$scenes(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryCard$scenes<TRes> {
  factory CopyWith$Fragment$GalleryCard$scenes(
    Fragment$GalleryCard$scenes instance,
    TRes Function(Fragment$GalleryCard$scenes) then,
  ) = _CopyWithImpl$Fragment$GalleryCard$scenes;

  factory CopyWith$Fragment$GalleryCard$scenes.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryCard$scenes;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryCard$scenes<TRes>
    implements CopyWith$Fragment$GalleryCard$scenes<TRes> {
  _CopyWithImpl$Fragment$GalleryCard$scenes(this._instance, this._then);

  final Fragment$GalleryCard$scenes _instance;

  final TRes Function(Fragment$GalleryCard$scenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$GalleryCard$scenes(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$GalleryCard$scenes<TRes>
    implements CopyWith$Fragment$GalleryCard$scenes<TRes> {
  _CopyWithStubImpl$Fragment$GalleryCard$scenes(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Fragment$GalleryDetail implements Fragment$GalleryCard {
  Fragment$GalleryDetail({
    required this.id,
    this.title,
    this.code,
    this.date,
    this.rating100,
    required this.organized,
    this.photographer,
    required this.image_count,
    required this.created_at,
    required this.updated_at,
    required this.paths,
    this.cover,
    required this.files,
    this.folder,
    this.studio,
    required this.performers,
    required this.tags,
    required this.scenes,
    this.$__typename = 'Gallery',
    this.details,
    required this.urls,
    required this.chapters,
    required this.custom_fields,
  });

  factory Fragment$GalleryDetail.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$code = json['code'];
    final l$date = json['date'];
    final l$rating100 = json['rating100'];
    final l$organized = json['organized'];
    final l$photographer = json['photographer'];
    final l$image_count = json['image_count'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$paths = json['paths'];
    final l$cover = json['cover'];
    final l$files = json['files'];
    final l$folder = json['folder'];
    final l$studio = json['studio'];
    final l$performers = json['performers'];
    final l$tags = json['tags'];
    final l$scenes = json['scenes'];
    final l$$__typename = json['__typename'];
    final l$details = json['details'];
    final l$urls = json['urls'];
    final l$chapters = json['chapters'];
    final l$custom_fields = json['custom_fields'];
    return Fragment$GalleryDetail(
      id: (l$id as String),
      title: (l$title as String?),
      code: (l$code as String?),
      date: (l$date as String?),
      rating100: (l$rating100 as int?),
      organized: (l$organized as bool),
      photographer: (l$photographer as String?),
      image_count: (l$image_count as int),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      paths: Fragment$GalleryDetail$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      cover: l$cover == null
          ? null
          : Fragment$GalleryDetail$cover.fromJson(
              (l$cover as Map<String, dynamic>),
            ),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$GalleryDetail$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      folder: l$folder == null
          ? null
          : Fragment$GalleryDetail$folder.fromJson(
              (l$folder as Map<String, dynamic>),
            ),
      studio: l$studio == null
          ? null
          : Fragment$StudioRef.fromJson((l$studio as Map<String, dynamic>)),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Fragment$GalleryDetail$performers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Fragment$GalleryDetail$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      scenes: (l$scenes as List<dynamic>)
          .map(
            (e) => Fragment$GalleryDetail$scenes.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
      details: (l$details as String?),
      urls: (l$urls as List<dynamic>).map((e) => (e as String)).toList(),
      chapters: (l$chapters as List<dynamic>)
          .map(
            (e) => Fragment$GalleryDetail$chapters.fromJson(
              (e as Map<String, dynamic>),
            ),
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

  final String? photographer;

  final int image_count;

  final DateTime created_at;

  final DateTime updated_at;

  final Fragment$GalleryDetail$paths paths;

  final Fragment$GalleryDetail$cover? cover;

  final List<Fragment$GalleryDetail$files> files;

  final Fragment$GalleryDetail$folder? folder;

  final Fragment$StudioRef? studio;

  final List<Fragment$GalleryDetail$performers> performers;

  final List<Fragment$GalleryDetail$tags> tags;

  final List<Fragment$GalleryDetail$scenes> scenes;

  final String $__typename;

  final String? details;

  final List<String> urls;

  final List<Fragment$GalleryDetail$chapters> chapters;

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
    final l$photographer = photographer;
    _resultData['photographer'] = l$photographer;
    final l$image_count = image_count;
    _resultData['image_count'] = l$image_count;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    final l$cover = cover;
    _resultData['cover'] = l$cover?.toJson();
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$folder = folder;
    _resultData['folder'] = l$folder?.toJson();
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$scenes = scenes;
    _resultData['scenes'] = l$scenes.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$details = details;
    _resultData['details'] = l$details;
    final l$urls = urls;
    _resultData['urls'] = l$urls.map((e) => e).toList();
    final l$chapters = chapters;
    _resultData['chapters'] = l$chapters.map((e) => e.toJson()).toList();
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
    final l$photographer = photographer;
    final l$image_count = image_count;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$paths = paths;
    final l$cover = cover;
    final l$files = files;
    final l$folder = folder;
    final l$studio = studio;
    final l$performers = performers;
    final l$tags = tags;
    final l$scenes = scenes;
    final l$$__typename = $__typename;
    final l$details = details;
    final l$urls = urls;
    final l$chapters = chapters;
    final l$custom_fields = custom_fields;
    return Object.hashAll([
      l$id,
      l$title,
      l$code,
      l$date,
      l$rating100,
      l$organized,
      l$photographer,
      l$image_count,
      l$created_at,
      l$updated_at,
      l$paths,
      l$cover,
      Object.hashAll(l$files.map((v) => v)),
      l$folder,
      l$studio,
      Object.hashAll(l$performers.map((v) => v)),
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$scenes.map((v) => v)),
      l$$__typename,
      l$details,
      Object.hashAll(l$urls.map((v) => v)),
      Object.hashAll(l$chapters.map((v) => v)),
      l$custom_fields,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryDetail || runtimeType != other.runtimeType) {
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
    final l$photographer = photographer;
    final lOther$photographer = other.photographer;
    if (l$photographer != lOther$photographer) {
      return false;
    }
    final l$image_count = image_count;
    final lOther$image_count = other.image_count;
    if (l$image_count != lOther$image_count) {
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
    final l$cover = cover;
    final lOther$cover = other.cover;
    if (l$cover != lOther$cover) {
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
    final l$chapters = chapters;
    final lOther$chapters = other.chapters;
    if (l$chapters.length != lOther$chapters.length) {
      return false;
    }
    for (int i = 0; i < l$chapters.length; i++) {
      final l$chapters$entry = l$chapters[i];
      final lOther$chapters$entry = lOther$chapters[i];
      if (l$chapters$entry != lOther$chapters$entry) {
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

extension UtilityExtension$Fragment$GalleryDetail on Fragment$GalleryDetail {
  CopyWith$Fragment$GalleryDetail<Fragment$GalleryDetail> get copyWith =>
      CopyWith$Fragment$GalleryDetail(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryDetail<TRes> {
  factory CopyWith$Fragment$GalleryDetail(
    Fragment$GalleryDetail instance,
    TRes Function(Fragment$GalleryDetail) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail;

  factory CopyWith$Fragment$GalleryDetail.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail;

  TRes call({
    String? id,
    String? title,
    String? code,
    String? date,
    int? rating100,
    bool? organized,
    String? photographer,
    int? image_count,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$GalleryDetail$paths? paths,
    Fragment$GalleryDetail$cover? cover,
    List<Fragment$GalleryDetail$files>? files,
    Fragment$GalleryDetail$folder? folder,
    Fragment$StudioRef? studio,
    List<Fragment$GalleryDetail$performers>? performers,
    List<Fragment$GalleryDetail$tags>? tags,
    List<Fragment$GalleryDetail$scenes>? scenes,
    String? $__typename,
    String? details,
    List<String>? urls,
    List<Fragment$GalleryDetail$chapters>? chapters,
    Map<String, dynamic>? custom_fields,
  });
  CopyWith$Fragment$GalleryDetail$paths<TRes> get paths;
  CopyWith$Fragment$GalleryDetail$cover<TRes> get cover;
  TRes files(
    Iterable<Fragment$GalleryDetail$files> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$files<Fragment$GalleryDetail$files>
      >,
    )
    _fn,
  );
  CopyWith$Fragment$GalleryDetail$folder<TRes> get folder;
  CopyWith$Fragment$StudioRef<TRes> get studio;
  TRes performers(
    Iterable<Fragment$GalleryDetail$performers> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$performers<
          Fragment$GalleryDetail$performers
        >
      >,
    )
    _fn,
  );
  TRes tags(
    Iterable<Fragment$GalleryDetail$tags> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$tags<Fragment$GalleryDetail$tags>
      >,
    )
    _fn,
  );
  TRes scenes(
    Iterable<Fragment$GalleryDetail$scenes> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$scenes<Fragment$GalleryDetail$scenes>
      >,
    )
    _fn,
  );
  TRes chapters(
    Iterable<Fragment$GalleryDetail$chapters> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$chapters<
          Fragment$GalleryDetail$chapters
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$GalleryDetail<TRes>
    implements CopyWith$Fragment$GalleryDetail<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail(this._instance, this._then);

  final Fragment$GalleryDetail _instance;

  final TRes Function(Fragment$GalleryDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? code = _undefined,
    Object? date = _undefined,
    Object? rating100 = _undefined,
    Object? organized = _undefined,
    Object? photographer = _undefined,
    Object? image_count = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? paths = _undefined,
    Object? cover = _undefined,
    Object? files = _undefined,
    Object? folder = _undefined,
    Object? studio = _undefined,
    Object? performers = _undefined,
    Object? tags = _undefined,
    Object? scenes = _undefined,
    Object? $__typename = _undefined,
    Object? details = _undefined,
    Object? urls = _undefined,
    Object? chapters = _undefined,
    Object? custom_fields = _undefined,
  }) => _then(
    Fragment$GalleryDetail(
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
      photographer: photographer == _undefined
          ? _instance.photographer
          : (photographer as String?),
      image_count: image_count == _undefined || image_count == null
          ? _instance.image_count
          : (image_count as int),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$GalleryDetail$paths),
      cover: cover == _undefined
          ? _instance.cover
          : (cover as Fragment$GalleryDetail$cover?),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$GalleryDetail$files>),
      folder: folder == _undefined
          ? _instance.folder
          : (folder as Fragment$GalleryDetail$folder?),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$StudioRef?),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers as List<Fragment$GalleryDetail$performers>),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$GalleryDetail$tags>),
      scenes: scenes == _undefined || scenes == null
          ? _instance.scenes
          : (scenes as List<Fragment$GalleryDetail$scenes>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      details: details == _undefined ? _instance.details : (details as String?),
      urls: urls == _undefined || urls == null
          ? _instance.urls
          : (urls as List<String>),
      chapters: chapters == _undefined || chapters == null
          ? _instance.chapters
          : (chapters as List<Fragment$GalleryDetail$chapters>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
    ),
  );

  CopyWith$Fragment$GalleryDetail$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$GalleryDetail$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  CopyWith$Fragment$GalleryDetail$cover<TRes> get cover {
    final local$cover = _instance.cover;
    return local$cover == null
        ? CopyWith$Fragment$GalleryDetail$cover.stub(_then(_instance))
        : CopyWith$Fragment$GalleryDetail$cover(
            local$cover,
            (e) => call(cover: e),
          );
  }

  TRes files(
    Iterable<Fragment$GalleryDetail$files> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$files<Fragment$GalleryDetail$files>
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$GalleryDetail$files(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$GalleryDetail$folder<TRes> get folder {
    final local$folder = _instance.folder;
    return local$folder == null
        ? CopyWith$Fragment$GalleryDetail$folder.stub(_then(_instance))
        : CopyWith$Fragment$GalleryDetail$folder(
            local$folder,
            (e) => call(folder: e),
          );
  }

  CopyWith$Fragment$StudioRef<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Fragment$StudioRef.stub(_then(_instance))
        : CopyWith$Fragment$StudioRef(local$studio, (e) => call(studio: e));
  }

  TRes performers(
    Iterable<Fragment$GalleryDetail$performers> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$performers<
          Fragment$GalleryDetail$performers
        >
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Fragment$GalleryDetail$performers(e, (i) => i),
      ),
    ).toList(),
  );

  TRes tags(
    Iterable<Fragment$GalleryDetail$tags> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$tags<Fragment$GalleryDetail$tags>
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$GalleryDetail$tags(e, (i) => i),
      ),
    ).toList(),
  );

  TRes scenes(
    Iterable<Fragment$GalleryDetail$scenes> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$scenes<Fragment$GalleryDetail$scenes>
      >,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map(
        (e) => CopyWith$Fragment$GalleryDetail$scenes(e, (i) => i),
      ),
    ).toList(),
  );

  TRes chapters(
    Iterable<Fragment$GalleryDetail$chapters> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$chapters<
          Fragment$GalleryDetail$chapters
        >
      >,
    )
    _fn,
  ) => call(
    chapters: _fn(
      _instance.chapters.map(
        (e) => CopyWith$Fragment$GalleryDetail$chapters(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$GalleryDetail<TRes>
    implements CopyWith$Fragment$GalleryDetail<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    String? code,
    String? date,
    int? rating100,
    bool? organized,
    String? photographer,
    int? image_count,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$GalleryDetail$paths? paths,
    Fragment$GalleryDetail$cover? cover,
    List<Fragment$GalleryDetail$files>? files,
    Fragment$GalleryDetail$folder? folder,
    Fragment$StudioRef? studio,
    List<Fragment$GalleryDetail$performers>? performers,
    List<Fragment$GalleryDetail$tags>? tags,
    List<Fragment$GalleryDetail$scenes>? scenes,
    String? $__typename,
    String? details,
    List<String>? urls,
    List<Fragment$GalleryDetail$chapters>? chapters,
    Map<String, dynamic>? custom_fields,
  }) => _res;

  CopyWith$Fragment$GalleryDetail$paths<TRes> get paths =>
      CopyWith$Fragment$GalleryDetail$paths.stub(_res);

  CopyWith$Fragment$GalleryDetail$cover<TRes> get cover =>
      CopyWith$Fragment$GalleryDetail$cover.stub(_res);

  files(_fn) => _res;

  CopyWith$Fragment$GalleryDetail$folder<TRes> get folder =>
      CopyWith$Fragment$GalleryDetail$folder.stub(_res);

  CopyWith$Fragment$StudioRef<TRes> get studio =>
      CopyWith$Fragment$StudioRef.stub(_res);

  performers(_fn) => _res;

  tags(_fn) => _res;

  scenes(_fn) => _res;

  chapters(_fn) => _res;
}

const fragmentDefinitionGalleryDetail = FragmentDefinitionNode(
  name: NameNode(value: 'GalleryDetail'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Gallery'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FragmentSpreadNode(
        name: NameNode(value: 'GalleryCard'),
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
        name: NameNode(value: 'urls'),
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
              name: NameNode(value: 'basename'),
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
              name: NameNode(value: 'fingerprints'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: SelectionSetNode(
                selections: [
                  FieldNode(
                    name: NameNode(value: 'type'),
                    alias: null,
                    arguments: [],
                    directives: [],
                    selectionSet: null,
                  ),
                  FieldNode(
                    name: NameNode(value: 'value'),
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
              name: NameNode(value: 'parent_folder'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: SelectionSetNode(
                selections: [
                  FragmentSpreadNode(
                    name: NameNode(value: 'FolderFields'),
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
        name: NameNode(value: 'folder'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'FolderFields'),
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
        name: NameNode(value: 'chapters'),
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
              name: NameNode(value: 'image_index'),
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
        name: NameNode(value: 'cover'),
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
              name: NameNode(value: 'paths'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: SelectionSetNode(
                selections: [
                  FieldNode(
                    name: NameNode(value: 'thumbnail'),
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
                    name: NameNode(value: 'image'),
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
const documentNodeFragmentGalleryDetail = DocumentNode(
  definitions: [
    fragmentDefinitionGalleryDetail,
    fragmentDefinitionGalleryCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionFolderFields,
    fragmentDefinitionPerformerRef,
    fragmentDefinitionTagRef,
  ],
);

extension ClientExtension$Fragment$GalleryDetail on graphql.GraphQLClient {
  void writeFragment$GalleryDetail({
    required Fragment$GalleryDetail data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'GalleryDetail',
        document: documentNodeFragmentGalleryDetail,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$GalleryDetail? readFragment$GalleryDetail({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'GalleryDetail',
          document: documentNodeFragmentGalleryDetail,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$GalleryDetail.fromJson(result);
  }
}

class Fragment$GalleryDetail$paths implements Fragment$GalleryCard$paths {
  Fragment$GalleryDetail$paths({
    required this.cover,
    required this.preview,
    this.$__typename = 'GalleryPathsType',
  });

  factory Fragment$GalleryDetail$paths.fromJson(Map<String, dynamic> json) {
    final l$cover = json['cover'];
    final l$preview = json['preview'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryDetail$paths(
      cover: (l$cover as String),
      preview: (l$preview as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String cover;

  final String preview;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$cover = cover;
    _resultData['cover'] = l$cover;
    final l$preview = preview;
    _resultData['preview'] = l$preview;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$cover = cover;
    final l$preview = preview;
    final l$$__typename = $__typename;
    return Object.hashAll([l$cover, l$preview, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryDetail$paths ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$cover = cover;
    final lOther$cover = other.cover;
    if (l$cover != lOther$cover) {
      return false;
    }
    final l$preview = preview;
    final lOther$preview = other.preview;
    if (l$preview != lOther$preview) {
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

extension UtilityExtension$Fragment$GalleryDetail$paths
    on Fragment$GalleryDetail$paths {
  CopyWith$Fragment$GalleryDetail$paths<Fragment$GalleryDetail$paths>
  get copyWith => CopyWith$Fragment$GalleryDetail$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryDetail$paths<TRes> {
  factory CopyWith$Fragment$GalleryDetail$paths(
    Fragment$GalleryDetail$paths instance,
    TRes Function(Fragment$GalleryDetail$paths) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$paths;

  factory CopyWith$Fragment$GalleryDetail$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail$paths;

  TRes call({String? cover, String? preview, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryDetail$paths<TRes>
    implements CopyWith$Fragment$GalleryDetail$paths<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$paths(this._instance, this._then);

  final Fragment$GalleryDetail$paths _instance;

  final TRes Function(Fragment$GalleryDetail$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? cover = _undefined,
    Object? preview = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryDetail$paths(
      cover: cover == _undefined || cover == null
          ? _instance.cover
          : (cover as String),
      preview: preview == _undefined || preview == null
          ? _instance.preview
          : (preview as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryDetail$paths<TRes>
    implements CopyWith$Fragment$GalleryDetail$paths<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$paths(this._res);

  TRes _res;

  call({String? cover, String? preview, String? $__typename}) => _res;
}

class Fragment$GalleryDetail$cover implements Fragment$GalleryCard$cover {
  Fragment$GalleryDetail$cover({
    required this.visual_files,
    this.$__typename = 'Image',
    required this.id,
    required this.paths,
  });

  factory Fragment$GalleryDetail$cover.fromJson(Map<String, dynamic> json) {
    final l$visual_files = json['visual_files'];
    final l$$__typename = json['__typename'];
    final l$id = json['id'];
    final l$paths = json['paths'];
    return Fragment$GalleryDetail$cover(
      visual_files: (l$visual_files as List<dynamic>)
          .map(
            (e) => Fragment$GalleryDetail$cover$visual_files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
      id: (l$id as String),
      paths: Fragment$GalleryDetail$cover$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
    );
  }

  final List<Fragment$GalleryDetail$cover$visual_files> visual_files;

  final String $__typename;

  final String id;

  final Fragment$GalleryDetail$cover$paths paths;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$visual_files = visual_files;
    _resultData['visual_files'] = l$visual_files
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$id = id;
    _resultData['id'] = l$id;
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    return _resultData;
  }

  @override
  int get hashCode {
    final l$visual_files = visual_files;
    final l$$__typename = $__typename;
    final l$id = id;
    final l$paths = paths;
    return Object.hashAll([
      Object.hashAll(l$visual_files.map((v) => v)),
      l$$__typename,
      l$id,
      l$paths,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryDetail$cover ||
        runtimeType != other.runtimeType) {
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
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$paths = paths;
    final lOther$paths = other.paths;
    if (l$paths != lOther$paths) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GalleryDetail$cover
    on Fragment$GalleryDetail$cover {
  CopyWith$Fragment$GalleryDetail$cover<Fragment$GalleryDetail$cover>
  get copyWith => CopyWith$Fragment$GalleryDetail$cover(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryDetail$cover<TRes> {
  factory CopyWith$Fragment$GalleryDetail$cover(
    Fragment$GalleryDetail$cover instance,
    TRes Function(Fragment$GalleryDetail$cover) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$cover;

  factory CopyWith$Fragment$GalleryDetail$cover.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail$cover;

  TRes call({
    List<Fragment$GalleryDetail$cover$visual_files>? visual_files,
    String? $__typename,
    String? id,
    Fragment$GalleryDetail$cover$paths? paths,
  });
  TRes visual_files(
    Iterable<Fragment$GalleryDetail$cover$visual_files> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$cover$visual_files<
          Fragment$GalleryDetail$cover$visual_files
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$GalleryDetail$cover$paths<TRes> get paths;
}

class _CopyWithImpl$Fragment$GalleryDetail$cover<TRes>
    implements CopyWith$Fragment$GalleryDetail$cover<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$cover(this._instance, this._then);

  final Fragment$GalleryDetail$cover _instance;

  final TRes Function(Fragment$GalleryDetail$cover) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? visual_files = _undefined,
    Object? $__typename = _undefined,
    Object? id = _undefined,
    Object? paths = _undefined,
  }) => _then(
    Fragment$GalleryDetail$cover(
      visual_files: visual_files == _undefined || visual_files == null
          ? _instance.visual_files
          : (visual_files as List<Fragment$GalleryDetail$cover$visual_files>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      id: id == _undefined || id == null ? _instance.id : (id as String),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$GalleryDetail$cover$paths),
    ),
  );

  TRes visual_files(
    Iterable<Fragment$GalleryDetail$cover$visual_files> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$cover$visual_files<
          Fragment$GalleryDetail$cover$visual_files
        >
      >,
    )
    _fn,
  ) => call(
    visual_files: _fn(
      _instance.visual_files.map(
        (e) => CopyWith$Fragment$GalleryDetail$cover$visual_files(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$GalleryDetail$cover$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$GalleryDetail$cover$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }
}

class _CopyWithStubImpl$Fragment$GalleryDetail$cover<TRes>
    implements CopyWith$Fragment$GalleryDetail$cover<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$cover(this._res);

  TRes _res;

  call({
    List<Fragment$GalleryDetail$cover$visual_files>? visual_files,
    String? $__typename,
    String? id,
    Fragment$GalleryDetail$cover$paths? paths,
  }) => _res;

  visual_files(_fn) => _res;

  CopyWith$Fragment$GalleryDetail$cover$paths<TRes> get paths =>
      CopyWith$Fragment$GalleryDetail$cover$paths.stub(_res);
}

class Fragment$GalleryDetail$cover$visual_files
    implements Fragment$GalleryCard$cover$visual_files {
  Fragment$GalleryDetail$cover$visual_files({required this.$__typename});

  factory Fragment$GalleryDetail$cover$visual_files.fromJson(
    Map<String, dynamic> json,
  ) {
    switch (json["__typename"] as String) {
      case "ImageFile":
        return Fragment$GalleryDetail$cover$visual_files$$ImageFile.fromJson(
          json,
        );

      case "VideoFile":
        return Fragment$GalleryDetail$cover$visual_files$$VideoFile.fromJson(
          json,
        );

      default:
        final l$$__typename = json['__typename'];
        return Fragment$GalleryDetail$cover$visual_files(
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
    if (other is! Fragment$GalleryDetail$cover$visual_files ||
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

extension UtilityExtension$Fragment$GalleryDetail$cover$visual_files
    on Fragment$GalleryDetail$cover$visual_files {
  CopyWith$Fragment$GalleryDetail$cover$visual_files<
    Fragment$GalleryDetail$cover$visual_files
  >
  get copyWith =>
      CopyWith$Fragment$GalleryDetail$cover$visual_files(this, (i) => i);

  _T when<_T>({
    required _T Function(Fragment$GalleryDetail$cover$visual_files$$ImageFile)
    imageFile,
    required _T Function(Fragment$GalleryDetail$cover$visual_files$$VideoFile)
    videoFile,
    required _T Function() orElse,
  }) {
    switch ($__typename) {
      case "ImageFile":
        return imageFile(
          this as Fragment$GalleryDetail$cover$visual_files$$ImageFile,
        );

      case "VideoFile":
        return videoFile(
          this as Fragment$GalleryDetail$cover$visual_files$$VideoFile,
        );

      default:
        return orElse();
    }
  }

  _T maybeWhen<_T>({
    _T Function(Fragment$GalleryDetail$cover$visual_files$$ImageFile)?
    imageFile,
    _T Function(Fragment$GalleryDetail$cover$visual_files$$VideoFile)?
    videoFile,
    required _T Function() orElse,
  }) {
    switch ($__typename) {
      case "ImageFile":
        if (imageFile != null) {
          return imageFile(
            this as Fragment$GalleryDetail$cover$visual_files$$ImageFile,
          );
        } else {
          return orElse();
        }

      case "VideoFile":
        if (videoFile != null) {
          return videoFile(
            this as Fragment$GalleryDetail$cover$visual_files$$VideoFile,
          );
        } else {
          return orElse();
        }

      default:
        return orElse();
    }
  }
}

abstract class CopyWith$Fragment$GalleryDetail$cover$visual_files<TRes> {
  factory CopyWith$Fragment$GalleryDetail$cover$visual_files(
    Fragment$GalleryDetail$cover$visual_files instance,
    TRes Function(Fragment$GalleryDetail$cover$visual_files) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$cover$visual_files;

  factory CopyWith$Fragment$GalleryDetail$cover$visual_files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail$cover$visual_files;

  TRes call({String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryDetail$cover$visual_files<TRes>
    implements CopyWith$Fragment$GalleryDetail$cover$visual_files<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$cover$visual_files(
    this._instance,
    this._then,
  );

  final Fragment$GalleryDetail$cover$visual_files _instance;

  final TRes Function(Fragment$GalleryDetail$cover$visual_files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? $__typename = _undefined}) => _then(
    Fragment$GalleryDetail$cover$visual_files(
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryDetail$cover$visual_files<TRes>
    implements CopyWith$Fragment$GalleryDetail$cover$visual_files<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$cover$visual_files(this._res);

  TRes _res;

  call({String? $__typename}) => _res;
}

class Fragment$GalleryDetail$cover$visual_files$$ImageFile
    implements
        Fragment$GalleryCard$cover$visual_files$$ImageFile,
        Fragment$GalleryDetail$cover$visual_files {
  Fragment$GalleryDetail$cover$visual_files$$ImageFile({
    required this.width,
    required this.height,
    this.$__typename = 'ImageFile',
  });

  factory Fragment$GalleryDetail$cover$visual_files$$ImageFile.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$width = json['width'];
    final l$height = json['height'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryDetail$cover$visual_files$$ImageFile(
      width: (l$width as int),
      height: (l$height as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int width;

  final int height;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$width = width;
    _resultData['width'] = l$width;
    final l$height = height;
    _resultData['height'] = l$height;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$width = width;
    final l$height = height;
    final l$$__typename = $__typename;
    return Object.hashAll([l$width, l$height, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryDetail$cover$visual_files$$ImageFile ||
        runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GalleryDetail$cover$visual_files$$ImageFile
    on Fragment$GalleryDetail$cover$visual_files$$ImageFile {
  CopyWith$Fragment$GalleryDetail$cover$visual_files$$ImageFile<
    Fragment$GalleryDetail$cover$visual_files$$ImageFile
  >
  get copyWith => CopyWith$Fragment$GalleryDetail$cover$visual_files$$ImageFile(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Fragment$GalleryDetail$cover$visual_files$$ImageFile<
  TRes
> {
  factory CopyWith$Fragment$GalleryDetail$cover$visual_files$$ImageFile(
    Fragment$GalleryDetail$cover$visual_files$$ImageFile instance,
    TRes Function(Fragment$GalleryDetail$cover$visual_files$$ImageFile) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$cover$visual_files$$ImageFile;

  factory CopyWith$Fragment$GalleryDetail$cover$visual_files$$ImageFile.stub(
    TRes res,
  ) = _CopyWithStubImpl$Fragment$GalleryDetail$cover$visual_files$$ImageFile;

  TRes call({int? width, int? height, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryDetail$cover$visual_files$$ImageFile<TRes>
    implements
        CopyWith$Fragment$GalleryDetail$cover$visual_files$$ImageFile<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$cover$visual_files$$ImageFile(
    this._instance,
    this._then,
  );

  final Fragment$GalleryDetail$cover$visual_files$$ImageFile _instance;

  final TRes Function(Fragment$GalleryDetail$cover$visual_files$$ImageFile)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? width = _undefined,
    Object? height = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryDetail$cover$visual_files$$ImageFile(
      width: width == _undefined || width == null
          ? _instance.width
          : (width as int),
      height: height == _undefined || height == null
          ? _instance.height
          : (height as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryDetail$cover$visual_files$$ImageFile<
  TRes
>
    implements
        CopyWith$Fragment$GalleryDetail$cover$visual_files$$ImageFile<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$cover$visual_files$$ImageFile(
    this._res,
  );

  TRes _res;

  call({int? width, int? height, String? $__typename}) => _res;
}

class Fragment$GalleryDetail$cover$visual_files$$VideoFile
    implements
        Fragment$GalleryCard$cover$visual_files$$VideoFile,
        Fragment$GalleryDetail$cover$visual_files {
  Fragment$GalleryDetail$cover$visual_files$$VideoFile({
    required this.width,
    required this.height,
    this.$__typename = 'VideoFile',
  });

  factory Fragment$GalleryDetail$cover$visual_files$$VideoFile.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$width = json['width'];
    final l$height = json['height'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryDetail$cover$visual_files$$VideoFile(
      width: (l$width as int),
      height: (l$height as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int width;

  final int height;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$width = width;
    _resultData['width'] = l$width;
    final l$height = height;
    _resultData['height'] = l$height;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$width = width;
    final l$height = height;
    final l$$__typename = $__typename;
    return Object.hashAll([l$width, l$height, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryDetail$cover$visual_files$$VideoFile ||
        runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GalleryDetail$cover$visual_files$$VideoFile
    on Fragment$GalleryDetail$cover$visual_files$$VideoFile {
  CopyWith$Fragment$GalleryDetail$cover$visual_files$$VideoFile<
    Fragment$GalleryDetail$cover$visual_files$$VideoFile
  >
  get copyWith => CopyWith$Fragment$GalleryDetail$cover$visual_files$$VideoFile(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Fragment$GalleryDetail$cover$visual_files$$VideoFile<
  TRes
> {
  factory CopyWith$Fragment$GalleryDetail$cover$visual_files$$VideoFile(
    Fragment$GalleryDetail$cover$visual_files$$VideoFile instance,
    TRes Function(Fragment$GalleryDetail$cover$visual_files$$VideoFile) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$cover$visual_files$$VideoFile;

  factory CopyWith$Fragment$GalleryDetail$cover$visual_files$$VideoFile.stub(
    TRes res,
  ) = _CopyWithStubImpl$Fragment$GalleryDetail$cover$visual_files$$VideoFile;

  TRes call({int? width, int? height, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryDetail$cover$visual_files$$VideoFile<TRes>
    implements
        CopyWith$Fragment$GalleryDetail$cover$visual_files$$VideoFile<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$cover$visual_files$$VideoFile(
    this._instance,
    this._then,
  );

  final Fragment$GalleryDetail$cover$visual_files$$VideoFile _instance;

  final TRes Function(Fragment$GalleryDetail$cover$visual_files$$VideoFile)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? width = _undefined,
    Object? height = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryDetail$cover$visual_files$$VideoFile(
      width: width == _undefined || width == null
          ? _instance.width
          : (width as int),
      height: height == _undefined || height == null
          ? _instance.height
          : (height as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryDetail$cover$visual_files$$VideoFile<
  TRes
>
    implements
        CopyWith$Fragment$GalleryDetail$cover$visual_files$$VideoFile<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$cover$visual_files$$VideoFile(
    this._res,
  );

  TRes _res;

  call({int? width, int? height, String? $__typename}) => _res;
}

class Fragment$GalleryDetail$files implements Fragment$GalleryCard$files {
  Fragment$GalleryDetail$files({
    required this.id,
    required this.basename,
    this.$__typename = 'GalleryFile',
    required this.path,
    required this.size,
    required this.mod_time,
    required this.fingerprints,
    required this.parent_folder,
  });

  factory Fragment$GalleryDetail$files.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$basename = json['basename'];
    final l$$__typename = json['__typename'];
    final l$path = json['path'];
    final l$size = json['size'];
    final l$mod_time = json['mod_time'];
    final l$fingerprints = json['fingerprints'];
    final l$parent_folder = json['parent_folder'];
    return Fragment$GalleryDetail$files(
      id: (l$id as String),
      basename: (l$basename as String),
      $__typename: (l$$__typename as String),
      path: (l$path as String),
      size: int64FromJson(l$size),
      mod_time: timeFromJson(l$mod_time),
      fingerprints: (l$fingerprints as List<dynamic>)
          .map(
            (e) => Fragment$GalleryDetail$files$fingerprints.fromJson(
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

  final String $__typename;

  final String path;

  final int size;

  final DateTime mod_time;

  final List<Fragment$GalleryDetail$files$fingerprints> fingerprints;

  final Fragment$FolderFields parent_folder;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$path = path;
    _resultData['path'] = l$path;
    final l$size = size;
    _resultData['size'] = int64ToJson(l$size);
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
    final l$$__typename = $__typename;
    final l$path = path;
    final l$size = size;
    final l$mod_time = mod_time;
    final l$fingerprints = fingerprints;
    final l$parent_folder = parent_folder;
    return Object.hashAll([
      l$id,
      l$basename,
      l$$__typename,
      l$path,
      l$size,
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
    if (other is! Fragment$GalleryDetail$files ||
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

extension UtilityExtension$Fragment$GalleryDetail$files
    on Fragment$GalleryDetail$files {
  CopyWith$Fragment$GalleryDetail$files<Fragment$GalleryDetail$files>
  get copyWith => CopyWith$Fragment$GalleryDetail$files(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryDetail$files<TRes> {
  factory CopyWith$Fragment$GalleryDetail$files(
    Fragment$GalleryDetail$files instance,
    TRes Function(Fragment$GalleryDetail$files) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$files;

  factory CopyWith$Fragment$GalleryDetail$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail$files;

  TRes call({
    String? id,
    String? basename,
    String? $__typename,
    String? path,
    int? size,
    DateTime? mod_time,
    List<Fragment$GalleryDetail$files$fingerprints>? fingerprints,
    Fragment$FolderFields? parent_folder,
  });
  TRes fingerprints(
    Iterable<Fragment$GalleryDetail$files$fingerprints> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$files$fingerprints<
          Fragment$GalleryDetail$files$fingerprints
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$FolderFields<TRes> get parent_folder;
}

class _CopyWithImpl$Fragment$GalleryDetail$files<TRes>
    implements CopyWith$Fragment$GalleryDetail$files<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$files(this._instance, this._then);

  final Fragment$GalleryDetail$files _instance;

  final TRes Function(Fragment$GalleryDetail$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? basename = _undefined,
    Object? $__typename = _undefined,
    Object? path = _undefined,
    Object? size = _undefined,
    Object? mod_time = _undefined,
    Object? fingerprints = _undefined,
    Object? parent_folder = _undefined,
  }) => _then(
    Fragment$GalleryDetail$files(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      size: size == _undefined || size == null ? _instance.size : (size as int),
      mod_time: mod_time == _undefined || mod_time == null
          ? _instance.mod_time
          : (mod_time as DateTime),
      fingerprints: fingerprints == _undefined || fingerprints == null
          ? _instance.fingerprints
          : (fingerprints as List<Fragment$GalleryDetail$files$fingerprints>),
      parent_folder: parent_folder == _undefined || parent_folder == null
          ? _instance.parent_folder
          : (parent_folder as Fragment$FolderFields),
    ),
  );

  TRes fingerprints(
    Iterable<Fragment$GalleryDetail$files$fingerprints> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$files$fingerprints<
          Fragment$GalleryDetail$files$fingerprints
        >
      >,
    )
    _fn,
  ) => call(
    fingerprints: _fn(
      _instance.fingerprints.map(
        (e) => CopyWith$Fragment$GalleryDetail$files$fingerprints(e, (i) => i),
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

class _CopyWithStubImpl$Fragment$GalleryDetail$files<TRes>
    implements CopyWith$Fragment$GalleryDetail$files<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$files(this._res);

  TRes _res;

  call({
    String? id,
    String? basename,
    String? $__typename,
    String? path,
    int? size,
    DateTime? mod_time,
    List<Fragment$GalleryDetail$files$fingerprints>? fingerprints,
    Fragment$FolderFields? parent_folder,
  }) => _res;

  fingerprints(_fn) => _res;

  CopyWith$Fragment$FolderFields<TRes> get parent_folder =>
      CopyWith$Fragment$FolderFields.stub(_res);
}

class Fragment$GalleryDetail$folder
    implements Fragment$GalleryCard$folder, Fragment$FolderFields {
  Fragment$GalleryDetail$folder({
    required this.id,
    required this.path,
    this.$__typename = 'Folder',
  });

  factory Fragment$GalleryDetail$folder.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryDetail$folder(
      id: (l$id as String),
      path: (l$path as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$path = path;
    _resultData['path'] = l$path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$path = path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryDetail$folder ||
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GalleryDetail$folder
    on Fragment$GalleryDetail$folder {
  CopyWith$Fragment$GalleryDetail$folder<Fragment$GalleryDetail$folder>
  get copyWith => CopyWith$Fragment$GalleryDetail$folder(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryDetail$folder<TRes> {
  factory CopyWith$Fragment$GalleryDetail$folder(
    Fragment$GalleryDetail$folder instance,
    TRes Function(Fragment$GalleryDetail$folder) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$folder;

  factory CopyWith$Fragment$GalleryDetail$folder.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail$folder;

  TRes call({String? id, String? path, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryDetail$folder<TRes>
    implements CopyWith$Fragment$GalleryDetail$folder<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$folder(this._instance, this._then);

  final Fragment$GalleryDetail$folder _instance;

  final TRes Function(Fragment$GalleryDetail$folder) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? path = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryDetail$folder(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryDetail$folder<TRes>
    implements CopyWith$Fragment$GalleryDetail$folder<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$folder(this._res);

  TRes _res;

  call({String? id, String? path, String? $__typename}) => _res;
}

class Fragment$GalleryDetail$performers
    implements Fragment$GalleryCard$performers, Fragment$PerformerRef {
  Fragment$GalleryDetail$performers({
    required this.id,
    required this.name,
    this.image_path,
    this.$__typename = 'Performer',
    this.disambiguation,
    this.gender,
    required this.favorite,
  });

  factory Fragment$GalleryDetail$performers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$image_path = json['image_path'];
    final l$$__typename = json['__typename'];
    final l$disambiguation = json['disambiguation'];
    final l$gender = json['gender'];
    final l$favorite = json['favorite'];
    return Fragment$GalleryDetail$performers(
      id: (l$id as String),
      name: (l$name as String),
      image_path: (l$image_path as String?),
      $__typename: (l$$__typename as String),
      disambiguation: (l$disambiguation as String?),
      gender: l$gender == null
          ? null
          : fromJson$Enum$GenderEnum((l$gender as String)),
      favorite: (l$favorite as bool),
    );
  }

  final String id;

  final String name;

  final String? image_path;

  final String $__typename;

  final String? disambiguation;

  final Enum$GenderEnum? gender;

  final bool favorite;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$disambiguation = disambiguation;
    _resultData['disambiguation'] = l$disambiguation;
    final l$gender = gender;
    _resultData['gender'] = l$gender == null
        ? null
        : toJson$Enum$GenderEnum(l$gender);
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$image_path = image_path;
    final l$$__typename = $__typename;
    final l$disambiguation = disambiguation;
    final l$gender = gender;
    final l$favorite = favorite;
    return Object.hashAll([
      l$id,
      l$name,
      l$image_path,
      l$$__typename,
      l$disambiguation,
      l$gender,
      l$favorite,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryDetail$performers ||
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
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$disambiguation = disambiguation;
    final lOther$disambiguation = other.disambiguation;
    if (l$disambiguation != lOther$disambiguation) {
      return false;
    }
    final l$gender = gender;
    final lOther$gender = other.gender;
    if (l$gender != lOther$gender) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GalleryDetail$performers
    on Fragment$GalleryDetail$performers {
  CopyWith$Fragment$GalleryDetail$performers<Fragment$GalleryDetail$performers>
  get copyWith => CopyWith$Fragment$GalleryDetail$performers(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryDetail$performers<TRes> {
  factory CopyWith$Fragment$GalleryDetail$performers(
    Fragment$GalleryDetail$performers instance,
    TRes Function(Fragment$GalleryDetail$performers) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$performers;

  factory CopyWith$Fragment$GalleryDetail$performers.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail$performers;

  TRes call({
    String? id,
    String? name,
    String? image_path,
    String? $__typename,
    String? disambiguation,
    Enum$GenderEnum? gender,
    bool? favorite,
  });
}

class _CopyWithImpl$Fragment$GalleryDetail$performers<TRes>
    implements CopyWith$Fragment$GalleryDetail$performers<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$performers(this._instance, this._then);

  final Fragment$GalleryDetail$performers _instance;

  final TRes Function(Fragment$GalleryDetail$performers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? image_path = _undefined,
    Object? $__typename = _undefined,
    Object? disambiguation = _undefined,
    Object? gender = _undefined,
    Object? favorite = _undefined,
  }) => _then(
    Fragment$GalleryDetail$performers(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      image_path: image_path == _undefined
          ? _instance.image_path
          : (image_path as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      disambiguation: disambiguation == _undefined
          ? _instance.disambiguation
          : (disambiguation as String?),
      gender: gender == _undefined
          ? _instance.gender
          : (gender as Enum$GenderEnum?),
      favorite: favorite == _undefined || favorite == null
          ? _instance.favorite
          : (favorite as bool),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryDetail$performers<TRes>
    implements CopyWith$Fragment$GalleryDetail$performers<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$performers(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? image_path,
    String? $__typename,
    String? disambiguation,
    Enum$GenderEnum? gender,
    bool? favorite,
  }) => _res;
}

class Fragment$GalleryDetail$tags
    implements Fragment$GalleryCard$tags, Fragment$TagRef {
  Fragment$GalleryDetail$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
    this.image_path,
  });

  factory Fragment$GalleryDetail$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    final l$image_path = json['image_path'];
    return Fragment$GalleryDetail$tags(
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
    if (other is! Fragment$GalleryDetail$tags ||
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

extension UtilityExtension$Fragment$GalleryDetail$tags
    on Fragment$GalleryDetail$tags {
  CopyWith$Fragment$GalleryDetail$tags<Fragment$GalleryDetail$tags>
  get copyWith => CopyWith$Fragment$GalleryDetail$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryDetail$tags<TRes> {
  factory CopyWith$Fragment$GalleryDetail$tags(
    Fragment$GalleryDetail$tags instance,
    TRes Function(Fragment$GalleryDetail$tags) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$tags;

  factory CopyWith$Fragment$GalleryDetail$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail$tags;

  TRes call({
    String? id,
    String? name,
    String? $__typename,
    String? image_path,
  });
}

class _CopyWithImpl$Fragment$GalleryDetail$tags<TRes>
    implements CopyWith$Fragment$GalleryDetail$tags<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$tags(this._instance, this._then);

  final Fragment$GalleryDetail$tags _instance;

  final TRes Function(Fragment$GalleryDetail$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
    Object? image_path = _undefined,
  }) => _then(
    Fragment$GalleryDetail$tags(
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

class _CopyWithStubImpl$Fragment$GalleryDetail$tags<TRes>
    implements CopyWith$Fragment$GalleryDetail$tags<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename, String? image_path}) =>
      _res;
}

class Fragment$GalleryDetail$scenes implements Fragment$GalleryCard$scenes {
  Fragment$GalleryDetail$scenes({
    required this.id,
    this.$__typename = 'Scene',
    this.title,
    required this.paths,
    required this.files,
  });

  factory Fragment$GalleryDetail$scenes.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    final l$title = json['title'];
    final l$paths = json['paths'];
    final l$files = json['files'];
    return Fragment$GalleryDetail$scenes(
      id: (l$id as String),
      $__typename: (l$$__typename as String),
      title: (l$title as String?),
      paths: Fragment$GalleryDetail$scenes$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$GalleryDetail$scenes$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
    );
  }

  final String id;

  final String $__typename;

  final String? title;

  final Fragment$GalleryDetail$scenes$paths paths;

  final List<Fragment$GalleryDetail$scenes$files> files;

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
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$$__typename = $__typename;
    final l$title = title;
    final l$paths = paths;
    final l$files = files;
    return Object.hashAll([
      l$id,
      l$$__typename,
      l$title,
      l$paths,
      Object.hashAll(l$files.map((v) => v)),
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryDetail$scenes ||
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
    return true;
  }
}

extension UtilityExtension$Fragment$GalleryDetail$scenes
    on Fragment$GalleryDetail$scenes {
  CopyWith$Fragment$GalleryDetail$scenes<Fragment$GalleryDetail$scenes>
  get copyWith => CopyWith$Fragment$GalleryDetail$scenes(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryDetail$scenes<TRes> {
  factory CopyWith$Fragment$GalleryDetail$scenes(
    Fragment$GalleryDetail$scenes instance,
    TRes Function(Fragment$GalleryDetail$scenes) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$scenes;

  factory CopyWith$Fragment$GalleryDetail$scenes.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail$scenes;

  TRes call({
    String? id,
    String? $__typename,
    String? title,
    Fragment$GalleryDetail$scenes$paths? paths,
    List<Fragment$GalleryDetail$scenes$files>? files,
  });
  CopyWith$Fragment$GalleryDetail$scenes$paths<TRes> get paths;
  TRes files(
    Iterable<Fragment$GalleryDetail$scenes$files> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$scenes$files<
          Fragment$GalleryDetail$scenes$files
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$GalleryDetail$scenes<TRes>
    implements CopyWith$Fragment$GalleryDetail$scenes<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$scenes(this._instance, this._then);

  final Fragment$GalleryDetail$scenes _instance;

  final TRes Function(Fragment$GalleryDetail$scenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? $__typename = _undefined,
    Object? title = _undefined,
    Object? paths = _undefined,
    Object? files = _undefined,
  }) => _then(
    Fragment$GalleryDetail$scenes(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      title: title == _undefined ? _instance.title : (title as String?),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$GalleryDetail$scenes$paths),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$GalleryDetail$scenes$files>),
    ),
  );

  CopyWith$Fragment$GalleryDetail$scenes$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$GalleryDetail$scenes$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  TRes files(
    Iterable<Fragment$GalleryDetail$scenes$files> Function(
      Iterable<
        CopyWith$Fragment$GalleryDetail$scenes$files<
          Fragment$GalleryDetail$scenes$files
        >
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$GalleryDetail$scenes$files(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$GalleryDetail$scenes<TRes>
    implements CopyWith$Fragment$GalleryDetail$scenes<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$scenes(this._res);

  TRes _res;

  call({
    String? id,
    String? $__typename,
    String? title,
    Fragment$GalleryDetail$scenes$paths? paths,
    List<Fragment$GalleryDetail$scenes$files>? files,
  }) => _res;

  CopyWith$Fragment$GalleryDetail$scenes$paths<TRes> get paths =>
      CopyWith$Fragment$GalleryDetail$scenes$paths.stub(_res);

  files(_fn) => _res;
}

class Fragment$GalleryDetail$files$fingerprints {
  Fragment$GalleryDetail$files$fingerprints({
    required this.type,
    required this.value,
    this.$__typename = 'Fingerprint',
  });

  factory Fragment$GalleryDetail$files$fingerprints.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$type = json['type'];
    final l$value = json['value'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryDetail$files$fingerprints(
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
    if (other is! Fragment$GalleryDetail$files$fingerprints ||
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

extension UtilityExtension$Fragment$GalleryDetail$files$fingerprints
    on Fragment$GalleryDetail$files$fingerprints {
  CopyWith$Fragment$GalleryDetail$files$fingerprints<
    Fragment$GalleryDetail$files$fingerprints
  >
  get copyWith =>
      CopyWith$Fragment$GalleryDetail$files$fingerprints(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryDetail$files$fingerprints<TRes> {
  factory CopyWith$Fragment$GalleryDetail$files$fingerprints(
    Fragment$GalleryDetail$files$fingerprints instance,
    TRes Function(Fragment$GalleryDetail$files$fingerprints) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$files$fingerprints;

  factory CopyWith$Fragment$GalleryDetail$files$fingerprints.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail$files$fingerprints;

  TRes call({String? type, String? value, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryDetail$files$fingerprints<TRes>
    implements CopyWith$Fragment$GalleryDetail$files$fingerprints<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$files$fingerprints(
    this._instance,
    this._then,
  );

  final Fragment$GalleryDetail$files$fingerprints _instance;

  final TRes Function(Fragment$GalleryDetail$files$fingerprints) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? type = _undefined,
    Object? value = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryDetail$files$fingerprints(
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

class _CopyWithStubImpl$Fragment$GalleryDetail$files$fingerprints<TRes>
    implements CopyWith$Fragment$GalleryDetail$files$fingerprints<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$files$fingerprints(this._res);

  TRes _res;

  call({String? type, String? value, String? $__typename}) => _res;
}

class Fragment$GalleryDetail$chapters {
  Fragment$GalleryDetail$chapters({
    required this.id,
    required this.title,
    required this.image_index,
    this.$__typename = 'GalleryChapter',
  });

  factory Fragment$GalleryDetail$chapters.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$image_index = json['image_index'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryDetail$chapters(
      id: (l$id as String),
      title: (l$title as String),
      image_index: (l$image_index as int),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String title;

  final int image_index;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$image_index = image_index;
    _resultData['image_index'] = l$image_index;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$image_index = image_index;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$title, l$image_index, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryDetail$chapters ||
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
    final l$image_index = image_index;
    final lOther$image_index = other.image_index;
    if (l$image_index != lOther$image_index) {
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

extension UtilityExtension$Fragment$GalleryDetail$chapters
    on Fragment$GalleryDetail$chapters {
  CopyWith$Fragment$GalleryDetail$chapters<Fragment$GalleryDetail$chapters>
  get copyWith => CopyWith$Fragment$GalleryDetail$chapters(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryDetail$chapters<TRes> {
  factory CopyWith$Fragment$GalleryDetail$chapters(
    Fragment$GalleryDetail$chapters instance,
    TRes Function(Fragment$GalleryDetail$chapters) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$chapters;

  factory CopyWith$Fragment$GalleryDetail$chapters.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail$chapters;

  TRes call({String? id, String? title, int? image_index, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryDetail$chapters<TRes>
    implements CopyWith$Fragment$GalleryDetail$chapters<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$chapters(this._instance, this._then);

  final Fragment$GalleryDetail$chapters _instance;

  final TRes Function(Fragment$GalleryDetail$chapters) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? image_index = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryDetail$chapters(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined || title == null
          ? _instance.title
          : (title as String),
      image_index: image_index == _undefined || image_index == null
          ? _instance.image_index
          : (image_index as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryDetail$chapters<TRes>
    implements CopyWith$Fragment$GalleryDetail$chapters<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$chapters(this._res);

  TRes _res;

  call({String? id, String? title, int? image_index, String? $__typename}) =>
      _res;
}

class Fragment$GalleryDetail$cover$paths {
  Fragment$GalleryDetail$cover$paths({
    this.thumbnail,
    this.preview,
    this.image,
    this.$__typename = 'ImagePathsType',
  });

  factory Fragment$GalleryDetail$cover$paths.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$thumbnail = json['thumbnail'];
    final l$preview = json['preview'];
    final l$image = json['image'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryDetail$cover$paths(
      thumbnail: (l$thumbnail as String?),
      preview: (l$preview as String?),
      image: (l$image as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String? thumbnail;

  final String? preview;

  final String? image;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$thumbnail = thumbnail;
    _resultData['thumbnail'] = l$thumbnail;
    final l$preview = preview;
    _resultData['preview'] = l$preview;
    final l$image = image;
    _resultData['image'] = l$image;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$thumbnail = thumbnail;
    final l$preview = preview;
    final l$image = image;
    final l$$__typename = $__typename;
    return Object.hashAll([l$thumbnail, l$preview, l$image, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryDetail$cover$paths ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$thumbnail = thumbnail;
    final lOther$thumbnail = other.thumbnail;
    if (l$thumbnail != lOther$thumbnail) {
      return false;
    }
    final l$preview = preview;
    final lOther$preview = other.preview;
    if (l$preview != lOther$preview) {
      return false;
    }
    final l$image = image;
    final lOther$image = other.image;
    if (l$image != lOther$image) {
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

extension UtilityExtension$Fragment$GalleryDetail$cover$paths
    on Fragment$GalleryDetail$cover$paths {
  CopyWith$Fragment$GalleryDetail$cover$paths<
    Fragment$GalleryDetail$cover$paths
  >
  get copyWith => CopyWith$Fragment$GalleryDetail$cover$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryDetail$cover$paths<TRes> {
  factory CopyWith$Fragment$GalleryDetail$cover$paths(
    Fragment$GalleryDetail$cover$paths instance,
    TRes Function(Fragment$GalleryDetail$cover$paths) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$cover$paths;

  factory CopyWith$Fragment$GalleryDetail$cover$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail$cover$paths;

  TRes call({
    String? thumbnail,
    String? preview,
    String? image,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$GalleryDetail$cover$paths<TRes>
    implements CopyWith$Fragment$GalleryDetail$cover$paths<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$cover$paths(this._instance, this._then);

  final Fragment$GalleryDetail$cover$paths _instance;

  final TRes Function(Fragment$GalleryDetail$cover$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? thumbnail = _undefined,
    Object? preview = _undefined,
    Object? image = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryDetail$cover$paths(
      thumbnail: thumbnail == _undefined
          ? _instance.thumbnail
          : (thumbnail as String?),
      preview: preview == _undefined ? _instance.preview : (preview as String?),
      image: image == _undefined ? _instance.image : (image as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryDetail$cover$paths<TRes>
    implements CopyWith$Fragment$GalleryDetail$cover$paths<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$cover$paths(this._res);

  TRes _res;

  call({
    String? thumbnail,
    String? preview,
    String? image,
    String? $__typename,
  }) => _res;
}

class Fragment$GalleryDetail$scenes$paths {
  Fragment$GalleryDetail$scenes$paths({
    this.screenshot,
    this.$__typename = 'ScenePathsType',
  });

  factory Fragment$GalleryDetail$scenes$paths.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$screenshot = json['screenshot'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryDetail$scenes$paths(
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
    if (other is! Fragment$GalleryDetail$scenes$paths ||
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

extension UtilityExtension$Fragment$GalleryDetail$scenes$paths
    on Fragment$GalleryDetail$scenes$paths {
  CopyWith$Fragment$GalleryDetail$scenes$paths<
    Fragment$GalleryDetail$scenes$paths
  >
  get copyWith => CopyWith$Fragment$GalleryDetail$scenes$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryDetail$scenes$paths<TRes> {
  factory CopyWith$Fragment$GalleryDetail$scenes$paths(
    Fragment$GalleryDetail$scenes$paths instance,
    TRes Function(Fragment$GalleryDetail$scenes$paths) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$scenes$paths;

  factory CopyWith$Fragment$GalleryDetail$scenes$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail$scenes$paths;

  TRes call({String? screenshot, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryDetail$scenes$paths<TRes>
    implements CopyWith$Fragment$GalleryDetail$scenes$paths<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$scenes$paths(this._instance, this._then);

  final Fragment$GalleryDetail$scenes$paths _instance;

  final TRes Function(Fragment$GalleryDetail$scenes$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? screenshot = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryDetail$scenes$paths(
      screenshot: screenshot == _undefined
          ? _instance.screenshot
          : (screenshot as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryDetail$scenes$paths<TRes>
    implements CopyWith$Fragment$GalleryDetail$scenes$paths<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$scenes$paths(this._res);

  TRes _res;

  call({String? screenshot, String? $__typename}) => _res;
}

class Fragment$GalleryDetail$scenes$files {
  Fragment$GalleryDetail$scenes$files({
    required this.basename,
    this.$__typename = 'VideoFile',
  });

  factory Fragment$GalleryDetail$scenes$files.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$basename = json['basename'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryDetail$scenes$files(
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
    if (other is! Fragment$GalleryDetail$scenes$files ||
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

extension UtilityExtension$Fragment$GalleryDetail$scenes$files
    on Fragment$GalleryDetail$scenes$files {
  CopyWith$Fragment$GalleryDetail$scenes$files<
    Fragment$GalleryDetail$scenes$files
  >
  get copyWith => CopyWith$Fragment$GalleryDetail$scenes$files(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryDetail$scenes$files<TRes> {
  factory CopyWith$Fragment$GalleryDetail$scenes$files(
    Fragment$GalleryDetail$scenes$files instance,
    TRes Function(Fragment$GalleryDetail$scenes$files) then,
  ) = _CopyWithImpl$Fragment$GalleryDetail$scenes$files;

  factory CopyWith$Fragment$GalleryDetail$scenes$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryDetail$scenes$files;

  TRes call({String? basename, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryDetail$scenes$files<TRes>
    implements CopyWith$Fragment$GalleryDetail$scenes$files<TRes> {
  _CopyWithImpl$Fragment$GalleryDetail$scenes$files(this._instance, this._then);

  final Fragment$GalleryDetail$scenes$files _instance;

  final TRes Function(Fragment$GalleryDetail$scenes$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? basename = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryDetail$scenes$files(
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryDetail$scenes$files<TRes>
    implements CopyWith$Fragment$GalleryDetail$scenes$files<TRes> {
  _CopyWithStubImpl$Fragment$GalleryDetail$scenes$files(this._res);

  TRes _res;

  call({String? basename, String? $__typename}) => _res;
}

class Variables$Query$FindGalleriesCards {
  factory Variables$Query$FindGalleriesCards({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
    List<String>? ids,
  }) => Variables$Query$FindGalleriesCards._({
    if (filter != null) r'filter': filter,
    if (gallery_filter != null) r'gallery_filter': gallery_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$FindGalleriesCards._(this._$data);

  factory Variables$Query$FindGalleriesCards.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('gallery_filter')) {
      final l$gallery_filter = data['gallery_filter'];
      result$data['gallery_filter'] = l$gallery_filter == null
          ? null
          : Input$GalleryFilterType.fromJson(
              (l$gallery_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$FindGalleriesCards._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$GalleryFilterType? get gallery_filter =>
      (_$data['gallery_filter'] as Input$GalleryFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('gallery_filter')) {
      final l$gallery_filter = gallery_filter;
      result$data['gallery_filter'] = l$gallery_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindGalleriesCards<
    Variables$Query$FindGalleriesCards
  >
  get copyWith => CopyWith$Variables$Query$FindGalleriesCards(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindGalleriesCards ||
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
    final l$gallery_filter = gallery_filter;
    final lOther$gallery_filter = other.gallery_filter;
    if (_$data.containsKey('gallery_filter') !=
        other._$data.containsKey('gallery_filter')) {
      return false;
    }
    if (l$gallery_filter != lOther$gallery_filter) {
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
    final l$gallery_filter = gallery_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('gallery_filter') ? l$gallery_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindGalleriesCards<TRes> {
  factory CopyWith$Variables$Query$FindGalleriesCards(
    Variables$Query$FindGalleriesCards instance,
    TRes Function(Variables$Query$FindGalleriesCards) then,
  ) = _CopyWithImpl$Variables$Query$FindGalleriesCards;

  factory CopyWith$Variables$Query$FindGalleriesCards.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindGalleriesCards;

  TRes call({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$FindGalleriesCards<TRes>
    implements CopyWith$Variables$Query$FindGalleriesCards<TRes> {
  _CopyWithImpl$Variables$Query$FindGalleriesCards(this._instance, this._then);

  final Variables$Query$FindGalleriesCards _instance;

  final TRes Function(Variables$Query$FindGalleriesCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? gallery_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$FindGalleriesCards._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (gallery_filter != _undefined)
        'gallery_filter': (gallery_filter as Input$GalleryFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindGalleriesCards<TRes>
    implements CopyWith$Variables$Query$FindGalleriesCards<TRes> {
  _CopyWithStubImpl$Variables$Query$FindGalleriesCards(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
    List<String>? ids,
  }) => _res;
}

class Query$FindGalleriesCards {
  Query$FindGalleriesCards({
    required this.findGalleries,
    this.$__typename = 'Query',
  });

  factory Query$FindGalleriesCards.fromJson(Map<String, dynamic> json) {
    final l$findGalleries = json['findGalleries'];
    final l$$__typename = json['__typename'];
    return Query$FindGalleriesCards(
      findGalleries: Query$FindGalleriesCards$findGalleries.fromJson(
        (l$findGalleries as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindGalleriesCards$findGalleries findGalleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGalleries = findGalleries;
    _resultData['findGalleries'] = l$findGalleries.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGalleries = findGalleries;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGalleries, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindGalleriesCards ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGalleries = findGalleries;
    final lOther$findGalleries = other.findGalleries;
    if (l$findGalleries != lOther$findGalleries) {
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

extension UtilityExtension$Query$FindGalleriesCards
    on Query$FindGalleriesCards {
  CopyWith$Query$FindGalleriesCards<Query$FindGalleriesCards> get copyWith =>
      CopyWith$Query$FindGalleriesCards(this, (i) => i);
}

abstract class CopyWith$Query$FindGalleriesCards<TRes> {
  factory CopyWith$Query$FindGalleriesCards(
    Query$FindGalleriesCards instance,
    TRes Function(Query$FindGalleriesCards) then,
  ) = _CopyWithImpl$Query$FindGalleriesCards;

  factory CopyWith$Query$FindGalleriesCards.stub(TRes res) =
      _CopyWithStubImpl$Query$FindGalleriesCards;

  TRes call({
    Query$FindGalleriesCards$findGalleries? findGalleries,
    String? $__typename,
  });
  CopyWith$Query$FindGalleriesCards$findGalleries<TRes> get findGalleries;
}

class _CopyWithImpl$Query$FindGalleriesCards<TRes>
    implements CopyWith$Query$FindGalleriesCards<TRes> {
  _CopyWithImpl$Query$FindGalleriesCards(this._instance, this._then);

  final Query$FindGalleriesCards _instance;

  final TRes Function(Query$FindGalleriesCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGalleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindGalleriesCards(
      findGalleries: findGalleries == _undefined || findGalleries == null
          ? _instance.findGalleries
          : (findGalleries as Query$FindGalleriesCards$findGalleries),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindGalleriesCards$findGalleries<TRes> get findGalleries {
    final local$findGalleries = _instance.findGalleries;
    return CopyWith$Query$FindGalleriesCards$findGalleries(
      local$findGalleries,
      (e) => call(findGalleries: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindGalleriesCards<TRes>
    implements CopyWith$Query$FindGalleriesCards<TRes> {
  _CopyWithStubImpl$Query$FindGalleriesCards(this._res);

  TRes _res;

  call({
    Query$FindGalleriesCards$findGalleries? findGalleries,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FindGalleriesCards$findGalleries<TRes> get findGalleries =>
      CopyWith$Query$FindGalleriesCards$findGalleries.stub(_res);
}

const documentNodeQueryFindGalleriesCards = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindGalleriesCards'),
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
          variable: VariableNode(name: NameNode(value: 'gallery_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryFilterType'),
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
            name: NameNode(value: 'findGalleries'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'gallery_filter'),
                value: VariableNode(name: NameNode(value: 'gallery_filter')),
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
                  name: NameNode(value: 'galleries'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'GalleryCard'),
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
    fragmentDefinitionGalleryCard,
    fragmentDefinitionStudioRef,
  ],
);
Query$FindGalleriesCards _parserFn$Query$FindGalleriesCards(
  Map<String, dynamic> data,
) => Query$FindGalleriesCards.fromJson(data);
typedef OnQueryComplete$Query$FindGalleriesCards = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindGalleriesCards?,
);

class Options$Query$FindGalleriesCards
    extends graphql.QueryOptions<Query$FindGalleriesCards> {
  Options$Query$FindGalleriesCards({
    String? operationName,
    Variables$Query$FindGalleriesCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindGalleriesCards? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindGalleriesCards? onComplete,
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
                 data == null ? null : _parserFn$Query$FindGalleriesCards(data),
               ),
         onError: onError,
         document: documentNodeQueryFindGalleriesCards,
         parserFn: _parserFn$Query$FindGalleriesCards,
       );

  final OnQueryComplete$Query$FindGalleriesCards? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindGalleriesCards
    extends graphql.WatchQueryOptions<Query$FindGalleriesCards> {
  WatchOptions$Query$FindGalleriesCards({
    String? operationName,
    Variables$Query$FindGalleriesCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindGalleriesCards? typedOptimisticResult,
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
         document: documentNodeQueryFindGalleriesCards,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindGalleriesCards,
       );
}

class FetchMoreOptions$Query$FindGalleriesCards
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindGalleriesCards({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindGalleriesCards? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindGalleriesCards,
       );
}

extension ClientExtension$Query$FindGalleriesCards on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindGalleriesCards>>
  query$FindGalleriesCards([Options$Query$FindGalleriesCards? options]) async =>
      await this.query(options ?? Options$Query$FindGalleriesCards());

  graphql.ObservableQuery<Query$FindGalleriesCards>
  watchQuery$FindGalleriesCards([
    WatchOptions$Query$FindGalleriesCards? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindGalleriesCards());

  void writeQuery$FindGalleriesCards({
    required Query$FindGalleriesCards data,
    Variables$Query$FindGalleriesCards? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFindGalleriesCards,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindGalleriesCards? readQuery$FindGalleriesCards({
    Variables$Query$FindGalleriesCards? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindGalleriesCards,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindGalleriesCards.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindGalleriesCards>
useQuery$FindGalleriesCards([Options$Query$FindGalleriesCards? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FindGalleriesCards());
graphql.ObservableQuery<Query$FindGalleriesCards>
useWatchQuery$FindGalleriesCards([
  WatchOptions$Query$FindGalleriesCards? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindGalleriesCards(),
);

class Query$FindGalleriesCards$Widget
    extends graphql_flutter.Query<Query$FindGalleriesCards> {
  Query$FindGalleriesCards$Widget({
    widgets.Key? key,
    Options$Query$FindGalleriesCards? options,
    required graphql_flutter.QueryBuilder<Query$FindGalleriesCards> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindGalleriesCards(),
         builder: builder,
       );
}

class Query$FindGalleriesCards$findGalleries {
  Query$FindGalleriesCards$findGalleries({
    required this.galleries,
    this.$__typename = 'FindGalleriesResultType',
  });

  factory Query$FindGalleriesCards$findGalleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$galleries = json['galleries'];
    final l$$__typename = json['__typename'];
    return Query$FindGalleriesCards$findGalleries(
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Fragment$GalleryCard.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$GalleryCard> galleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleries = galleries;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$galleries.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindGalleriesCards$findGalleries ||
        runtimeType != other.runtimeType) {
      return false;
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindGalleriesCards$findGalleries
    on Query$FindGalleriesCards$findGalleries {
  CopyWith$Query$FindGalleriesCards$findGalleries<
    Query$FindGalleriesCards$findGalleries
  >
  get copyWith =>
      CopyWith$Query$FindGalleriesCards$findGalleries(this, (i) => i);
}

abstract class CopyWith$Query$FindGalleriesCards$findGalleries<TRes> {
  factory CopyWith$Query$FindGalleriesCards$findGalleries(
    Query$FindGalleriesCards$findGalleries instance,
    TRes Function(Query$FindGalleriesCards$findGalleries) then,
  ) = _CopyWithImpl$Query$FindGalleriesCards$findGalleries;

  factory CopyWith$Query$FindGalleriesCards$findGalleries.stub(TRes res) =
      _CopyWithStubImpl$Query$FindGalleriesCards$findGalleries;

  TRes call({List<Fragment$GalleryCard>? galleries, String? $__typename});
  TRes galleries(
    Iterable<Fragment$GalleryCard> Function(
      Iterable<CopyWith$Fragment$GalleryCard<Fragment$GalleryCard>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindGalleriesCards$findGalleries<TRes>
    implements CopyWith$Query$FindGalleriesCards$findGalleries<TRes> {
  _CopyWithImpl$Query$FindGalleriesCards$findGalleries(
    this._instance,
    this._then,
  );

  final Query$FindGalleriesCards$findGalleries _instance;

  final TRes Function(Query$FindGalleriesCards$findGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindGalleriesCards$findGalleries(
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Fragment$GalleryCard>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes galleries(
    Iterable<Fragment$GalleryCard> Function(
      Iterable<CopyWith$Fragment$GalleryCard<Fragment$GalleryCard>>,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) => CopyWith$Fragment$GalleryCard(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindGalleriesCards$findGalleries<TRes>
    implements CopyWith$Query$FindGalleriesCards$findGalleries<TRes> {
  _CopyWithStubImpl$Query$FindGalleriesCards$findGalleries(this._res);

  TRes _res;

  call({List<Fragment$GalleryCard>? galleries, String? $__typename}) => _res;

  galleries(_fn) => _res;
}

class Variables$Query$CountGalleries {
  factory Variables$Query$CountGalleries({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
    List<String>? ids,
  }) => Variables$Query$CountGalleries._({
    if (filter != null) r'filter': filter,
    if (gallery_filter != null) r'gallery_filter': gallery_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$CountGalleries._(this._$data);

  factory Variables$Query$CountGalleries.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('gallery_filter')) {
      final l$gallery_filter = data['gallery_filter'];
      result$data['gallery_filter'] = l$gallery_filter == null
          ? null
          : Input$GalleryFilterType.fromJson(
              (l$gallery_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$CountGalleries._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$GalleryFilterType? get gallery_filter =>
      (_$data['gallery_filter'] as Input$GalleryFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('gallery_filter')) {
      final l$gallery_filter = gallery_filter;
      result$data['gallery_filter'] = l$gallery_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$CountGalleries<Variables$Query$CountGalleries>
  get copyWith => CopyWith$Variables$Query$CountGalleries(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$CountGalleries ||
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
    final l$gallery_filter = gallery_filter;
    final lOther$gallery_filter = other.gallery_filter;
    if (_$data.containsKey('gallery_filter') !=
        other._$data.containsKey('gallery_filter')) {
      return false;
    }
    if (l$gallery_filter != lOther$gallery_filter) {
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
    final l$gallery_filter = gallery_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('gallery_filter') ? l$gallery_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$CountGalleries<TRes> {
  factory CopyWith$Variables$Query$CountGalleries(
    Variables$Query$CountGalleries instance,
    TRes Function(Variables$Query$CountGalleries) then,
  ) = _CopyWithImpl$Variables$Query$CountGalleries;

  factory CopyWith$Variables$Query$CountGalleries.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$CountGalleries;

  TRes call({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$CountGalleries<TRes>
    implements CopyWith$Variables$Query$CountGalleries<TRes> {
  _CopyWithImpl$Variables$Query$CountGalleries(this._instance, this._then);

  final Variables$Query$CountGalleries _instance;

  final TRes Function(Variables$Query$CountGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? gallery_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$CountGalleries._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (gallery_filter != _undefined)
        'gallery_filter': (gallery_filter as Input$GalleryFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$CountGalleries<TRes>
    implements CopyWith$Variables$Query$CountGalleries<TRes> {
  _CopyWithStubImpl$Variables$Query$CountGalleries(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
    List<String>? ids,
  }) => _res;
}

class Query$CountGalleries {
  Query$CountGalleries({
    required this.findGalleries,
    this.$__typename = 'Query',
  });

  factory Query$CountGalleries.fromJson(Map<String, dynamic> json) {
    final l$findGalleries = json['findGalleries'];
    final l$$__typename = json['__typename'];
    return Query$CountGalleries(
      findGalleries: Query$CountGalleries$findGalleries.fromJson(
        (l$findGalleries as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$CountGalleries$findGalleries findGalleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGalleries = findGalleries;
    _resultData['findGalleries'] = l$findGalleries.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGalleries = findGalleries;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGalleries, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$CountGalleries || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGalleries = findGalleries;
    final lOther$findGalleries = other.findGalleries;
    if (l$findGalleries != lOther$findGalleries) {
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

extension UtilityExtension$Query$CountGalleries on Query$CountGalleries {
  CopyWith$Query$CountGalleries<Query$CountGalleries> get copyWith =>
      CopyWith$Query$CountGalleries(this, (i) => i);
}

abstract class CopyWith$Query$CountGalleries<TRes> {
  factory CopyWith$Query$CountGalleries(
    Query$CountGalleries instance,
    TRes Function(Query$CountGalleries) then,
  ) = _CopyWithImpl$Query$CountGalleries;

  factory CopyWith$Query$CountGalleries.stub(TRes res) =
      _CopyWithStubImpl$Query$CountGalleries;

  TRes call({
    Query$CountGalleries$findGalleries? findGalleries,
    String? $__typename,
  });
  CopyWith$Query$CountGalleries$findGalleries<TRes> get findGalleries;
}

class _CopyWithImpl$Query$CountGalleries<TRes>
    implements CopyWith$Query$CountGalleries<TRes> {
  _CopyWithImpl$Query$CountGalleries(this._instance, this._then);

  final Query$CountGalleries _instance;

  final TRes Function(Query$CountGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGalleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$CountGalleries(
      findGalleries: findGalleries == _undefined || findGalleries == null
          ? _instance.findGalleries
          : (findGalleries as Query$CountGalleries$findGalleries),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$CountGalleries$findGalleries<TRes> get findGalleries {
    final local$findGalleries = _instance.findGalleries;
    return CopyWith$Query$CountGalleries$findGalleries(
      local$findGalleries,
      (e) => call(findGalleries: e),
    );
  }
}

class _CopyWithStubImpl$Query$CountGalleries<TRes>
    implements CopyWith$Query$CountGalleries<TRes> {
  _CopyWithStubImpl$Query$CountGalleries(this._res);

  TRes _res;

  call({
    Query$CountGalleries$findGalleries? findGalleries,
    String? $__typename,
  }) => _res;

  CopyWith$Query$CountGalleries$findGalleries<TRes> get findGalleries =>
      CopyWith$Query$CountGalleries$findGalleries.stub(_res);
}

const documentNodeQueryCountGalleries = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'CountGalleries'),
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
          variable: VariableNode(name: NameNode(value: 'gallery_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryFilterType'),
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
            name: NameNode(value: 'findGalleries'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'gallery_filter'),
                value: VariableNode(name: NameNode(value: 'gallery_filter')),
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
Query$CountGalleries _parserFn$Query$CountGalleries(
  Map<String, dynamic> data,
) => Query$CountGalleries.fromJson(data);
typedef OnQueryComplete$Query$CountGalleries = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$CountGalleries?,
);

class Options$Query$CountGalleries
    extends graphql.QueryOptions<Query$CountGalleries> {
  Options$Query$CountGalleries({
    String? operationName,
    Variables$Query$CountGalleries? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountGalleries? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$CountGalleries? onComplete,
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
                 data == null ? null : _parserFn$Query$CountGalleries(data),
               ),
         onError: onError,
         document: documentNodeQueryCountGalleries,
         parserFn: _parserFn$Query$CountGalleries,
       );

  final OnQueryComplete$Query$CountGalleries? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$CountGalleries
    extends graphql.WatchQueryOptions<Query$CountGalleries> {
  WatchOptions$Query$CountGalleries({
    String? operationName,
    Variables$Query$CountGalleries? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountGalleries? typedOptimisticResult,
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
         document: documentNodeQueryCountGalleries,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$CountGalleries,
       );
}

class FetchMoreOptions$Query$CountGalleries extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$CountGalleries({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$CountGalleries? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryCountGalleries,
       );
}

extension ClientExtension$Query$CountGalleries on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$CountGalleries>> query$CountGalleries([
    Options$Query$CountGalleries? options,
  ]) async => await this.query(options ?? Options$Query$CountGalleries());

  graphql.ObservableQuery<Query$CountGalleries> watchQuery$CountGalleries([
    WatchOptions$Query$CountGalleries? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$CountGalleries());

  void writeQuery$CountGalleries({
    required Query$CountGalleries data,
    Variables$Query$CountGalleries? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryCountGalleries),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$CountGalleries? readQuery$CountGalleries({
    Variables$Query$CountGalleries? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryCountGalleries),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$CountGalleries.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$CountGalleries> useQuery$CountGalleries([
  Options$Query$CountGalleries? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$CountGalleries());
graphql.ObservableQuery<Query$CountGalleries> useWatchQuery$CountGalleries([
  WatchOptions$Query$CountGalleries? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$CountGalleries(),
);

class Query$CountGalleries$Widget
    extends graphql_flutter.Query<Query$CountGalleries> {
  Query$CountGalleries$Widget({
    widgets.Key? key,
    Options$Query$CountGalleries? options,
    required graphql_flutter.QueryBuilder<Query$CountGalleries> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$CountGalleries(),
         builder: builder,
       );
}

class Query$CountGalleries$findGalleries {
  Query$CountGalleries$findGalleries({
    required this.count,
    this.$__typename = 'FindGalleriesResultType',
  });

  factory Query$CountGalleries$findGalleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$CountGalleries$findGalleries(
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
    if (other is! Query$CountGalleries$findGalleries ||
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

extension UtilityExtension$Query$CountGalleries$findGalleries
    on Query$CountGalleries$findGalleries {
  CopyWith$Query$CountGalleries$findGalleries<
    Query$CountGalleries$findGalleries
  >
  get copyWith => CopyWith$Query$CountGalleries$findGalleries(this, (i) => i);
}

abstract class CopyWith$Query$CountGalleries$findGalleries<TRes> {
  factory CopyWith$Query$CountGalleries$findGalleries(
    Query$CountGalleries$findGalleries instance,
    TRes Function(Query$CountGalleries$findGalleries) then,
  ) = _CopyWithImpl$Query$CountGalleries$findGalleries;

  factory CopyWith$Query$CountGalleries$findGalleries.stub(TRes res) =
      _CopyWithStubImpl$Query$CountGalleries$findGalleries;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$CountGalleries$findGalleries<TRes>
    implements CopyWith$Query$CountGalleries$findGalleries<TRes> {
  _CopyWithImpl$Query$CountGalleries$findGalleries(this._instance, this._then);

  final Query$CountGalleries$findGalleries _instance;

  final TRes Function(Query$CountGalleries$findGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$CountGalleries$findGalleries(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$CountGalleries$findGalleries<TRes>
    implements CopyWith$Query$CountGalleries$findGalleries<TRes> {
  _CopyWithStubImpl$Query$CountGalleries$findGalleries(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Query$FindGalleryDetail {
  factory Variables$Query$FindGalleryDetail({required String id}) =>
      Variables$Query$FindGalleryDetail._({r'id': id});

  Variables$Query$FindGalleryDetail._(this._$data);

  factory Variables$Query$FindGalleryDetail.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$FindGalleryDetail._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$FindGalleryDetail<Variables$Query$FindGalleryDetail>
  get copyWith => CopyWith$Variables$Query$FindGalleryDetail(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindGalleryDetail ||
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

abstract class CopyWith$Variables$Query$FindGalleryDetail<TRes> {
  factory CopyWith$Variables$Query$FindGalleryDetail(
    Variables$Query$FindGalleryDetail instance,
    TRes Function(Variables$Query$FindGalleryDetail) then,
  ) = _CopyWithImpl$Variables$Query$FindGalleryDetail;

  factory CopyWith$Variables$Query$FindGalleryDetail.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindGalleryDetail;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$FindGalleryDetail<TRes>
    implements CopyWith$Variables$Query$FindGalleryDetail<TRes> {
  _CopyWithImpl$Variables$Query$FindGalleryDetail(this._instance, this._then);

  final Variables$Query$FindGalleryDetail _instance;

  final TRes Function(Variables$Query$FindGalleryDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$FindGalleryDetail._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindGalleryDetail<TRes>
    implements CopyWith$Variables$Query$FindGalleryDetail<TRes> {
  _CopyWithStubImpl$Variables$Query$FindGalleryDetail(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$FindGalleryDetail {
  Query$FindGalleryDetail({this.findGallery, this.$__typename = 'Query'});

  factory Query$FindGalleryDetail.fromJson(Map<String, dynamic> json) {
    final l$findGallery = json['findGallery'];
    final l$$__typename = json['__typename'];
    return Query$FindGalleryDetail(
      findGallery: l$findGallery == null
          ? null
          : Fragment$GalleryDetail.fromJson(
              (l$findGallery as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$GalleryDetail? findGallery;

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
    if (other is! Query$FindGalleryDetail || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$FindGalleryDetail on Query$FindGalleryDetail {
  CopyWith$Query$FindGalleryDetail<Query$FindGalleryDetail> get copyWith =>
      CopyWith$Query$FindGalleryDetail(this, (i) => i);
}

abstract class CopyWith$Query$FindGalleryDetail<TRes> {
  factory CopyWith$Query$FindGalleryDetail(
    Query$FindGalleryDetail instance,
    TRes Function(Query$FindGalleryDetail) then,
  ) = _CopyWithImpl$Query$FindGalleryDetail;

  factory CopyWith$Query$FindGalleryDetail.stub(TRes res) =
      _CopyWithStubImpl$Query$FindGalleryDetail;

  TRes call({Fragment$GalleryDetail? findGallery, String? $__typename});
  CopyWith$Fragment$GalleryDetail<TRes> get findGallery;
}

class _CopyWithImpl$Query$FindGalleryDetail<TRes>
    implements CopyWith$Query$FindGalleryDetail<TRes> {
  _CopyWithImpl$Query$FindGalleryDetail(this._instance, this._then);

  final Query$FindGalleryDetail _instance;

  final TRes Function(Query$FindGalleryDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGallery = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindGalleryDetail(
      findGallery: findGallery == _undefined
          ? _instance.findGallery
          : (findGallery as Fragment$GalleryDetail?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GalleryDetail<TRes> get findGallery {
    final local$findGallery = _instance.findGallery;
    return local$findGallery == null
        ? CopyWith$Fragment$GalleryDetail.stub(_then(_instance))
        : CopyWith$Fragment$GalleryDetail(
            local$findGallery,
            (e) => call(findGallery: e),
          );
  }
}

class _CopyWithStubImpl$Query$FindGalleryDetail<TRes>
    implements CopyWith$Query$FindGalleryDetail<TRes> {
  _CopyWithStubImpl$Query$FindGalleryDetail(this._res);

  TRes _res;

  call({Fragment$GalleryDetail? findGallery, String? $__typename}) => _res;

  CopyWith$Fragment$GalleryDetail<TRes> get findGallery =>
      CopyWith$Fragment$GalleryDetail.stub(_res);
}

const documentNodeQueryFindGalleryDetail = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindGalleryDetail'),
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
                  name: NameNode(value: 'GalleryDetail'),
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
    fragmentDefinitionGalleryDetail,
    fragmentDefinitionGalleryCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionFolderFields,
    fragmentDefinitionPerformerRef,
    fragmentDefinitionTagRef,
  ],
);
Query$FindGalleryDetail _parserFn$Query$FindGalleryDetail(
  Map<String, dynamic> data,
) => Query$FindGalleryDetail.fromJson(data);
typedef OnQueryComplete$Query$FindGalleryDetail = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindGalleryDetail?,
);

class Options$Query$FindGalleryDetail
    extends graphql.QueryOptions<Query$FindGalleryDetail> {
  Options$Query$FindGalleryDetail({
    String? operationName,
    required Variables$Query$FindGalleryDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindGalleryDetail? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindGalleryDetail? onComplete,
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
                 data == null ? null : _parserFn$Query$FindGalleryDetail(data),
               ),
         onError: onError,
         document: documentNodeQueryFindGalleryDetail,
         parserFn: _parserFn$Query$FindGalleryDetail,
       );

  final OnQueryComplete$Query$FindGalleryDetail? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindGalleryDetail
    extends graphql.WatchQueryOptions<Query$FindGalleryDetail> {
  WatchOptions$Query$FindGalleryDetail({
    String? operationName,
    required Variables$Query$FindGalleryDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindGalleryDetail? typedOptimisticResult,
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
         document: documentNodeQueryFindGalleryDetail,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindGalleryDetail,
       );
}

class FetchMoreOptions$Query$FindGalleryDetail
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindGalleryDetail({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FindGalleryDetail variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFindGalleryDetail,
       );
}

extension ClientExtension$Query$FindGalleryDetail on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindGalleryDetail>> query$FindGalleryDetail(
    Options$Query$FindGalleryDetail options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$FindGalleryDetail> watchQuery$FindGalleryDetail(
    WatchOptions$Query$FindGalleryDetail options,
  ) => this.watchQuery(options);

  void writeQuery$FindGalleryDetail({
    required Query$FindGalleryDetail data,
    required Variables$Query$FindGalleryDetail variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFindGalleryDetail,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindGalleryDetail? readQuery$FindGalleryDetail({
    required Variables$Query$FindGalleryDetail variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindGalleryDetail,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindGalleryDetail.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindGalleryDetail>
useQuery$FindGalleryDetail(Options$Query$FindGalleryDetail options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$FindGalleryDetail>
useWatchQuery$FindGalleryDetail(WatchOptions$Query$FindGalleryDetail options) =>
    graphql_flutter.useWatchQuery(options);

class Query$FindGalleryDetail$Widget
    extends graphql_flutter.Query<Query$FindGalleryDetail> {
  Query$FindGalleryDetail$Widget({
    widgets.Key? key,
    required Options$Query$FindGalleryDetail options,
    required graphql_flutter.QueryBuilder<Query$FindGalleryDetail> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$GalleryCoverImages {
  factory Variables$Query$GalleryCoverImages({required String gallery_id}) =>
      Variables$Query$GalleryCoverImages._({r'gallery_id': gallery_id});

  Variables$Query$GalleryCoverImages._(this._$data);

  factory Variables$Query$GalleryCoverImages.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$gallery_id = data['gallery_id'];
    result$data['gallery_id'] = (l$gallery_id as String);
    return Variables$Query$GalleryCoverImages._(result$data);
  }

  Map<String, dynamic> _$data;

  String get gallery_id => (_$data['gallery_id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$gallery_id = gallery_id;
    result$data['gallery_id'] = l$gallery_id;
    return result$data;
  }

  CopyWith$Variables$Query$GalleryCoverImages<
    Variables$Query$GalleryCoverImages
  >
  get copyWith => CopyWith$Variables$Query$GalleryCoverImages(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$GalleryCoverImages ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$gallery_id = gallery_id;
    final lOther$gallery_id = other.gallery_id;
    if (l$gallery_id != lOther$gallery_id) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$gallery_id = gallery_id;
    return Object.hashAll([l$gallery_id]);
  }
}

abstract class CopyWith$Variables$Query$GalleryCoverImages<TRes> {
  factory CopyWith$Variables$Query$GalleryCoverImages(
    Variables$Query$GalleryCoverImages instance,
    TRes Function(Variables$Query$GalleryCoverImages) then,
  ) = _CopyWithImpl$Variables$Query$GalleryCoverImages;

  factory CopyWith$Variables$Query$GalleryCoverImages.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$GalleryCoverImages;

  TRes call({String? gallery_id});
}

class _CopyWithImpl$Variables$Query$GalleryCoverImages<TRes>
    implements CopyWith$Variables$Query$GalleryCoverImages<TRes> {
  _CopyWithImpl$Variables$Query$GalleryCoverImages(this._instance, this._then);

  final Variables$Query$GalleryCoverImages _instance;

  final TRes Function(Variables$Query$GalleryCoverImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? gallery_id = _undefined}) => _then(
    Variables$Query$GalleryCoverImages._({
      ..._instance._$data,
      if (gallery_id != _undefined && gallery_id != null)
        'gallery_id': (gallery_id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$GalleryCoverImages<TRes>
    implements CopyWith$Variables$Query$GalleryCoverImages<TRes> {
  _CopyWithStubImpl$Variables$Query$GalleryCoverImages(this._res);

  TRes _res;

  call({String? gallery_id}) => _res;
}

class Query$GalleryCoverImages {
  Query$GalleryCoverImages({
    required this.findImages,
    this.$__typename = 'Query',
  });

  factory Query$GalleryCoverImages.fromJson(Map<String, dynamic> json) {
    final l$findImages = json['findImages'];
    final l$$__typename = json['__typename'];
    return Query$GalleryCoverImages(
      findImages: Query$GalleryCoverImages$findImages.fromJson(
        (l$findImages as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$GalleryCoverImages$findImages findImages;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findImages = findImages;
    _resultData['findImages'] = l$findImages.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findImages = findImages;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findImages, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GalleryCoverImages ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$findImages = findImages;
    final lOther$findImages = other.findImages;
    if (l$findImages != lOther$findImages) {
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

extension UtilityExtension$Query$GalleryCoverImages
    on Query$GalleryCoverImages {
  CopyWith$Query$GalleryCoverImages<Query$GalleryCoverImages> get copyWith =>
      CopyWith$Query$GalleryCoverImages(this, (i) => i);
}

abstract class CopyWith$Query$GalleryCoverImages<TRes> {
  factory CopyWith$Query$GalleryCoverImages(
    Query$GalleryCoverImages instance,
    TRes Function(Query$GalleryCoverImages) then,
  ) = _CopyWithImpl$Query$GalleryCoverImages;

  factory CopyWith$Query$GalleryCoverImages.stub(TRes res) =
      _CopyWithStubImpl$Query$GalleryCoverImages;

  TRes call({
    Query$GalleryCoverImages$findImages? findImages,
    String? $__typename,
  });
  CopyWith$Query$GalleryCoverImages$findImages<TRes> get findImages;
}

class _CopyWithImpl$Query$GalleryCoverImages<TRes>
    implements CopyWith$Query$GalleryCoverImages<TRes> {
  _CopyWithImpl$Query$GalleryCoverImages(this._instance, this._then);

  final Query$GalleryCoverImages _instance;

  final TRes Function(Query$GalleryCoverImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findImages = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$GalleryCoverImages(
      findImages: findImages == _undefined || findImages == null
          ? _instance.findImages
          : (findImages as Query$GalleryCoverImages$findImages),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$GalleryCoverImages$findImages<TRes> get findImages {
    final local$findImages = _instance.findImages;
    return CopyWith$Query$GalleryCoverImages$findImages(
      local$findImages,
      (e) => call(findImages: e),
    );
  }
}

class _CopyWithStubImpl$Query$GalleryCoverImages<TRes>
    implements CopyWith$Query$GalleryCoverImages<TRes> {
  _CopyWithStubImpl$Query$GalleryCoverImages(this._res);

  TRes _res;

  call({
    Query$GalleryCoverImages$findImages? findImages,
    String? $__typename,
  }) => _res;

  CopyWith$Query$GalleryCoverImages$findImages<TRes> get findImages =>
      CopyWith$Query$GalleryCoverImages$findImages.stub(_res);
}

const documentNodeQueryGalleryCoverImages = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'GalleryCoverImages'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'gallery_id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findImages'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '8'),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'sort'),
                      value: StringValueNode(value: 'path', isBlock: false),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'direction'),
                      value: EnumValueNode(name: NameNode(value: 'ASC')),
                    ),
                  ],
                ),
              ),
              ArgumentNode(
                name: NameNode(value: 'image_filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'galleries'),
                      value: ObjectValueNode(
                        fields: [
                          ObjectFieldNode(
                            name: NameNode(value: 'value'),
                            value: ListValueNode(
                              values: [
                                VariableNode(
                                  name: NameNode(value: 'gallery_id'),
                                ),
                              ],
                            ),
                          ),
                          ObjectFieldNode(
                            name: NameNode(value: 'modifier'),
                            value: EnumValueNode(
                              name: NameNode(value: 'INCLUDES'),
                            ),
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
                  name: NameNode(value: 'images'),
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
                        name: NameNode(value: 'paths'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'thumbnail'),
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
                ),
                FieldNode(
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
Query$GalleryCoverImages _parserFn$Query$GalleryCoverImages(
  Map<String, dynamic> data,
) => Query$GalleryCoverImages.fromJson(data);
typedef OnQueryComplete$Query$GalleryCoverImages = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$GalleryCoverImages?,
);

class Options$Query$GalleryCoverImages
    extends graphql.QueryOptions<Query$GalleryCoverImages> {
  Options$Query$GalleryCoverImages({
    String? operationName,
    required Variables$Query$GalleryCoverImages variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$GalleryCoverImages? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$GalleryCoverImages? onComplete,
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
                 data == null ? null : _parserFn$Query$GalleryCoverImages(data),
               ),
         onError: onError,
         document: documentNodeQueryGalleryCoverImages,
         parserFn: _parserFn$Query$GalleryCoverImages,
       );

  final OnQueryComplete$Query$GalleryCoverImages? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$GalleryCoverImages
    extends graphql.WatchQueryOptions<Query$GalleryCoverImages> {
  WatchOptions$Query$GalleryCoverImages({
    String? operationName,
    required Variables$Query$GalleryCoverImages variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$GalleryCoverImages? typedOptimisticResult,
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
         document: documentNodeQueryGalleryCoverImages,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$GalleryCoverImages,
       );
}

class FetchMoreOptions$Query$GalleryCoverImages
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$GalleryCoverImages({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$GalleryCoverImages variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryGalleryCoverImages,
       );
}

extension ClientExtension$Query$GalleryCoverImages on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$GalleryCoverImages>>
  query$GalleryCoverImages(Options$Query$GalleryCoverImages options) async =>
      await this.query(options);

  graphql.ObservableQuery<Query$GalleryCoverImages>
  watchQuery$GalleryCoverImages(
    WatchOptions$Query$GalleryCoverImages options,
  ) => this.watchQuery(options);

  void writeQuery$GalleryCoverImages({
    required Query$GalleryCoverImages data,
    required Variables$Query$GalleryCoverImages variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryGalleryCoverImages,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$GalleryCoverImages? readQuery$GalleryCoverImages({
    required Variables$Query$GalleryCoverImages variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryGalleryCoverImages,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$GalleryCoverImages.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$GalleryCoverImages>
useQuery$GalleryCoverImages(Options$Query$GalleryCoverImages options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$GalleryCoverImages>
useWatchQuery$GalleryCoverImages(
  WatchOptions$Query$GalleryCoverImages options,
) => graphql_flutter.useWatchQuery(options);

class Query$GalleryCoverImages$Widget
    extends graphql_flutter.Query<Query$GalleryCoverImages> {
  Query$GalleryCoverImages$Widget({
    widgets.Key? key,
    required Options$Query$GalleryCoverImages options,
    required graphql_flutter.QueryBuilder<Query$GalleryCoverImages> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Query$GalleryCoverImages$findImages {
  Query$GalleryCoverImages$findImages({
    required this.images,
    this.$__typename = 'FindImagesResultType',
  });

  factory Query$GalleryCoverImages$findImages.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$images = json['images'];
    final l$$__typename = json['__typename'];
    return Query$GalleryCoverImages$findImages(
      images: (l$images as List<dynamic>)
          .map(
            (e) => Query$GalleryCoverImages$findImages$images.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$GalleryCoverImages$findImages$images> images;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$images = images;
    _resultData['images'] = l$images.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$images = images;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$images.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GalleryCoverImages$findImages ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$images = images;
    final lOther$images = other.images;
    if (l$images.length != lOther$images.length) {
      return false;
    }
    for (int i = 0; i < l$images.length; i++) {
      final l$images$entry = l$images[i];
      final lOther$images$entry = lOther$images[i];
      if (l$images$entry != lOther$images$entry) {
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

extension UtilityExtension$Query$GalleryCoverImages$findImages
    on Query$GalleryCoverImages$findImages {
  CopyWith$Query$GalleryCoverImages$findImages<
    Query$GalleryCoverImages$findImages
  >
  get copyWith => CopyWith$Query$GalleryCoverImages$findImages(this, (i) => i);
}

abstract class CopyWith$Query$GalleryCoverImages$findImages<TRes> {
  factory CopyWith$Query$GalleryCoverImages$findImages(
    Query$GalleryCoverImages$findImages instance,
    TRes Function(Query$GalleryCoverImages$findImages) then,
  ) = _CopyWithImpl$Query$GalleryCoverImages$findImages;

  factory CopyWith$Query$GalleryCoverImages$findImages.stub(TRes res) =
      _CopyWithStubImpl$Query$GalleryCoverImages$findImages;

  TRes call({
    List<Query$GalleryCoverImages$findImages$images>? images,
    String? $__typename,
  });
  TRes images(
    Iterable<Query$GalleryCoverImages$findImages$images> Function(
      Iterable<
        CopyWith$Query$GalleryCoverImages$findImages$images<
          Query$GalleryCoverImages$findImages$images
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$GalleryCoverImages$findImages<TRes>
    implements CopyWith$Query$GalleryCoverImages$findImages<TRes> {
  _CopyWithImpl$Query$GalleryCoverImages$findImages(this._instance, this._then);

  final Query$GalleryCoverImages$findImages _instance;

  final TRes Function(Query$GalleryCoverImages$findImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? images = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$GalleryCoverImages$findImages(
          images: images == _undefined || images == null
              ? _instance.images
              : (images as List<Query$GalleryCoverImages$findImages$images>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes images(
    Iterable<Query$GalleryCoverImages$findImages$images> Function(
      Iterable<
        CopyWith$Query$GalleryCoverImages$findImages$images<
          Query$GalleryCoverImages$findImages$images
        >
      >,
    )
    _fn,
  ) => call(
    images: _fn(
      _instance.images.map(
        (e) => CopyWith$Query$GalleryCoverImages$findImages$images(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$GalleryCoverImages$findImages<TRes>
    implements CopyWith$Query$GalleryCoverImages$findImages<TRes> {
  _CopyWithStubImpl$Query$GalleryCoverImages$findImages(this._res);

  TRes _res;

  call({
    List<Query$GalleryCoverImages$findImages$images>? images,
    String? $__typename,
  }) => _res;

  images(_fn) => _res;
}

class Query$GalleryCoverImages$findImages$images {
  Query$GalleryCoverImages$findImages$images({
    required this.id,
    required this.paths,
    required this.visual_files,
    this.$__typename = 'Image',
  });

  factory Query$GalleryCoverImages$findImages$images.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$paths = json['paths'];
    final l$visual_files = json['visual_files'];
    final l$$__typename = json['__typename'];
    return Query$GalleryCoverImages$findImages$images(
      id: (l$id as String),
      paths: Query$GalleryCoverImages$findImages$images$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      visual_files: (l$visual_files as List<dynamic>)
          .map(
            (e) =>
                Query$GalleryCoverImages$findImages$images$visual_files.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final Query$GalleryCoverImages$findImages$images$paths paths;

  final List<Query$GalleryCoverImages$findImages$images$visual_files>
  visual_files;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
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
    final l$paths = paths;
    final l$visual_files = visual_files;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$paths,
      Object.hashAll(l$visual_files.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GalleryCoverImages$findImages$images ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$paths = paths;
    final lOther$paths = other.paths;
    if (l$paths != lOther$paths) {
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

extension UtilityExtension$Query$GalleryCoverImages$findImages$images
    on Query$GalleryCoverImages$findImages$images {
  CopyWith$Query$GalleryCoverImages$findImages$images<
    Query$GalleryCoverImages$findImages$images
  >
  get copyWith =>
      CopyWith$Query$GalleryCoverImages$findImages$images(this, (i) => i);
}

abstract class CopyWith$Query$GalleryCoverImages$findImages$images<TRes> {
  factory CopyWith$Query$GalleryCoverImages$findImages$images(
    Query$GalleryCoverImages$findImages$images instance,
    TRes Function(Query$GalleryCoverImages$findImages$images) then,
  ) = _CopyWithImpl$Query$GalleryCoverImages$findImages$images;

  factory CopyWith$Query$GalleryCoverImages$findImages$images.stub(TRes res) =
      _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images;

  TRes call({
    String? id,
    Query$GalleryCoverImages$findImages$images$paths? paths,
    List<Query$GalleryCoverImages$findImages$images$visual_files>? visual_files,
    String? $__typename,
  });
  CopyWith$Query$GalleryCoverImages$findImages$images$paths<TRes> get paths;
  TRes visual_files(
    Iterable<Query$GalleryCoverImages$findImages$images$visual_files> Function(
      Iterable<
        CopyWith$Query$GalleryCoverImages$findImages$images$visual_files<
          Query$GalleryCoverImages$findImages$images$visual_files
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$GalleryCoverImages$findImages$images<TRes>
    implements CopyWith$Query$GalleryCoverImages$findImages$images<TRes> {
  _CopyWithImpl$Query$GalleryCoverImages$findImages$images(
    this._instance,
    this._then,
  );

  final Query$GalleryCoverImages$findImages$images _instance;

  final TRes Function(Query$GalleryCoverImages$findImages$images) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? paths = _undefined,
    Object? visual_files = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$GalleryCoverImages$findImages$images(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Query$GalleryCoverImages$findImages$images$paths),
      visual_files: visual_files == _undefined || visual_files == null
          ? _instance.visual_files
          : (visual_files
                as List<
                  Query$GalleryCoverImages$findImages$images$visual_files
                >),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$GalleryCoverImages$findImages$images$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Query$GalleryCoverImages$findImages$images$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  TRes visual_files(
    Iterable<Query$GalleryCoverImages$findImages$images$visual_files> Function(
      Iterable<
        CopyWith$Query$GalleryCoverImages$findImages$images$visual_files<
          Query$GalleryCoverImages$findImages$images$visual_files
        >
      >,
    )
    _fn,
  ) => call(
    visual_files: _fn(
      _instance.visual_files.map(
        (e) => CopyWith$Query$GalleryCoverImages$findImages$images$visual_files(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images<TRes>
    implements CopyWith$Query$GalleryCoverImages$findImages$images<TRes> {
  _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images(this._res);

  TRes _res;

  call({
    String? id,
    Query$GalleryCoverImages$findImages$images$paths? paths,
    List<Query$GalleryCoverImages$findImages$images$visual_files>? visual_files,
    String? $__typename,
  }) => _res;

  CopyWith$Query$GalleryCoverImages$findImages$images$paths<TRes> get paths =>
      CopyWith$Query$GalleryCoverImages$findImages$images$paths.stub(_res);

  visual_files(_fn) => _res;
}

class Query$GalleryCoverImages$findImages$images$paths {
  Query$GalleryCoverImages$findImages$images$paths({
    this.thumbnail,
    this.$__typename = 'ImagePathsType',
  });

  factory Query$GalleryCoverImages$findImages$images$paths.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$thumbnail = json['thumbnail'];
    final l$$__typename = json['__typename'];
    return Query$GalleryCoverImages$findImages$images$paths(
      thumbnail: (l$thumbnail as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String? thumbnail;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$thumbnail = thumbnail;
    _resultData['thumbnail'] = l$thumbnail;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$thumbnail = thumbnail;
    final l$$__typename = $__typename;
    return Object.hashAll([l$thumbnail, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GalleryCoverImages$findImages$images$paths ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$thumbnail = thumbnail;
    final lOther$thumbnail = other.thumbnail;
    if (l$thumbnail != lOther$thumbnail) {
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

extension UtilityExtension$Query$GalleryCoverImages$findImages$images$paths
    on Query$GalleryCoverImages$findImages$images$paths {
  CopyWith$Query$GalleryCoverImages$findImages$images$paths<
    Query$GalleryCoverImages$findImages$images$paths
  >
  get copyWith =>
      CopyWith$Query$GalleryCoverImages$findImages$images$paths(this, (i) => i);
}

abstract class CopyWith$Query$GalleryCoverImages$findImages$images$paths<TRes> {
  factory CopyWith$Query$GalleryCoverImages$findImages$images$paths(
    Query$GalleryCoverImages$findImages$images$paths instance,
    TRes Function(Query$GalleryCoverImages$findImages$images$paths) then,
  ) = _CopyWithImpl$Query$GalleryCoverImages$findImages$images$paths;

  factory CopyWith$Query$GalleryCoverImages$findImages$images$paths.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images$paths;

  TRes call({String? thumbnail, String? $__typename});
}

class _CopyWithImpl$Query$GalleryCoverImages$findImages$images$paths<TRes>
    implements CopyWith$Query$GalleryCoverImages$findImages$images$paths<TRes> {
  _CopyWithImpl$Query$GalleryCoverImages$findImages$images$paths(
    this._instance,
    this._then,
  );

  final Query$GalleryCoverImages$findImages$images$paths _instance;

  final TRes Function(Query$GalleryCoverImages$findImages$images$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? thumbnail = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$GalleryCoverImages$findImages$images$paths(
      thumbnail: thumbnail == _undefined
          ? _instance.thumbnail
          : (thumbnail as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images$paths<TRes>
    implements CopyWith$Query$GalleryCoverImages$findImages$images$paths<TRes> {
  _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images$paths(this._res);

  TRes _res;

  call({String? thumbnail, String? $__typename}) => _res;
}

class Query$GalleryCoverImages$findImages$images$visual_files {
  Query$GalleryCoverImages$findImages$images$visual_files({
    required this.$__typename,
  });

  factory Query$GalleryCoverImages$findImages$images$visual_files.fromJson(
    Map<String, dynamic> json,
  ) {
    switch (json["__typename"] as String) {
      case "ImageFile":
        return Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile.fromJson(
          json,
        );

      case "VideoFile":
        return Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile.fromJson(
          json,
        );

      default:
        final l$$__typename = json['__typename'];
        return Query$GalleryCoverImages$findImages$images$visual_files(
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
    if (other is! Query$GalleryCoverImages$findImages$images$visual_files ||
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

extension UtilityExtension$Query$GalleryCoverImages$findImages$images$visual_files
    on Query$GalleryCoverImages$findImages$images$visual_files {
  CopyWith$Query$GalleryCoverImages$findImages$images$visual_files<
    Query$GalleryCoverImages$findImages$images$visual_files
  >
  get copyWith =>
      CopyWith$Query$GalleryCoverImages$findImages$images$visual_files(
        this,
        (i) => i,
      );

  _T when<_T>({
    required _T Function(
      Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile,
    )
    imageFile,
    required _T Function(
      Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile,
    )
    videoFile,
    required _T Function() orElse,
  }) {
    switch ($__typename) {
      case "ImageFile":
        return imageFile(
          this
              as Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile,
        );

      case "VideoFile":
        return videoFile(
          this
              as Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile,
        );

      default:
        return orElse();
    }
  }

  _T maybeWhen<_T>({
    _T Function(
      Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile,
    )?
    imageFile,
    _T Function(
      Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile,
    )?
    videoFile,
    required _T Function() orElse,
  }) {
    switch ($__typename) {
      case "ImageFile":
        if (imageFile != null) {
          return imageFile(
            this
                as Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile,
          );
        } else {
          return orElse();
        }

      case "VideoFile":
        if (videoFile != null) {
          return videoFile(
            this
                as Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile,
          );
        } else {
          return orElse();
        }

      default:
        return orElse();
    }
  }
}

abstract class CopyWith$Query$GalleryCoverImages$findImages$images$visual_files<
  TRes
> {
  factory CopyWith$Query$GalleryCoverImages$findImages$images$visual_files(
    Query$GalleryCoverImages$findImages$images$visual_files instance,
    TRes Function(Query$GalleryCoverImages$findImages$images$visual_files) then,
  ) = _CopyWithImpl$Query$GalleryCoverImages$findImages$images$visual_files;

  factory CopyWith$Query$GalleryCoverImages$findImages$images$visual_files.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images$visual_files;

  TRes call({String? $__typename});
}

class _CopyWithImpl$Query$GalleryCoverImages$findImages$images$visual_files<
  TRes
>
    implements
        CopyWith$Query$GalleryCoverImages$findImages$images$visual_files<TRes> {
  _CopyWithImpl$Query$GalleryCoverImages$findImages$images$visual_files(
    this._instance,
    this._then,
  );

  final Query$GalleryCoverImages$findImages$images$visual_files _instance;

  final TRes Function(Query$GalleryCoverImages$findImages$images$visual_files)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? $__typename = _undefined}) => _then(
    Query$GalleryCoverImages$findImages$images$visual_files(
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images$visual_files<
  TRes
>
    implements
        CopyWith$Query$GalleryCoverImages$findImages$images$visual_files<TRes> {
  _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images$visual_files(
    this._res,
  );

  TRes _res;

  call({String? $__typename}) => _res;
}

class Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile
    implements Query$GalleryCoverImages$findImages$images$visual_files {
  Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile({
    required this.width,
    required this.height,
    this.$__typename = 'ImageFile',
  });

  factory Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$width = json['width'];
    final l$height = json['height'];
    final l$$__typename = json['__typename'];
    return Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile(
      width: (l$width as int),
      height: (l$height as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int width;

  final int height;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$width = width;
    _resultData['width'] = l$width;
    final l$height = height;
    _resultData['height'] = l$height;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$width = width;
    final l$height = height;
    final l$$__typename = $__typename;
    return Object.hashAll([l$width, l$height, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other
            is! Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile ||
        runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile
    on Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile {
  CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile<
    Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile
  >
  get copyWith =>
      CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile<
  TRes
> {
  factory CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile(
    Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile instance,
    TRes Function(
      Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile,
    )
    then,
  ) = _CopyWithImpl$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile;

  factory CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile;

  TRes call({int? width, int? height, String? $__typename});
}

class _CopyWithImpl$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile<
  TRes
>
    implements
        CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile<
          TRes
        > {
  _CopyWithImpl$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile(
    this._instance,
    this._then,
  );

  final Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile
  _instance;

  final TRes Function(
    Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile,
  )
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? width = _undefined,
    Object? height = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile(
      width: width == _undefined || width == null
          ? _instance.width
          : (width as int),
      height: height == _undefined || height == null
          ? _instance.height
          : (height as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile<
  TRes
>
    implements
        CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile<
          TRes
        > {
  _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images$visual_files$$ImageFile(
    this._res,
  );

  TRes _res;

  call({int? width, int? height, String? $__typename}) => _res;
}

class Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile
    implements Query$GalleryCoverImages$findImages$images$visual_files {
  Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile({
    required this.width,
    required this.height,
    this.$__typename = 'VideoFile',
  });

  factory Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$width = json['width'];
    final l$height = json['height'];
    final l$$__typename = json['__typename'];
    return Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile(
      width: (l$width as int),
      height: (l$height as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int width;

  final int height;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$width = width;
    _resultData['width'] = l$width;
    final l$height = height;
    _resultData['height'] = l$height;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$width = width;
    final l$height = height;
    final l$$__typename = $__typename;
    return Object.hashAll([l$width, l$height, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other
            is! Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile ||
        runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile
    on Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile {
  CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile<
    Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile
  >
  get copyWith =>
      CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile<
  TRes
> {
  factory CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile(
    Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile instance,
    TRes Function(
      Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile,
    )
    then,
  ) = _CopyWithImpl$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile;

  factory CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile;

  TRes call({int? width, int? height, String? $__typename});
}

class _CopyWithImpl$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile<
  TRes
>
    implements
        CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile<
          TRes
        > {
  _CopyWithImpl$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile(
    this._instance,
    this._then,
  );

  final Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile
  _instance;

  final TRes Function(
    Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile,
  )
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? width = _undefined,
    Object? height = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile(
      width: width == _undefined || width == null
          ? _instance.width
          : (width as int),
      height: height == _undefined || height == null
          ? _instance.height
          : (height as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile<
  TRes
>
    implements
        CopyWith$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile<
          TRes
        > {
  _CopyWithStubImpl$Query$GalleryCoverImages$findImages$images$visual_files$$VideoFile(
    this._res,
  );

  TRes _res;

  call({int? width, int? height, String? $__typename}) => _res;
}

class Variables$Mutation$GalleryUpdateRating {
  factory Variables$Mutation$GalleryUpdateRating({
    required String id,
    int? rating100,
  }) => Variables$Mutation$GalleryUpdateRating._({
    r'id': id,
    if (rating100 != null) r'rating100': rating100,
  });

  Variables$Mutation$GalleryUpdateRating._(this._$data);

  factory Variables$Mutation$GalleryUpdateRating.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    if (data.containsKey('rating100')) {
      final l$rating100 = data['rating100'];
      result$data['rating100'] = (l$rating100 as int?);
    }
    return Variables$Mutation$GalleryUpdateRating._(result$data);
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

  CopyWith$Variables$Mutation$GalleryUpdateRating<
    Variables$Mutation$GalleryUpdateRating
  >
  get copyWith =>
      CopyWith$Variables$Mutation$GalleryUpdateRating(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$GalleryUpdateRating ||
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

abstract class CopyWith$Variables$Mutation$GalleryUpdateRating<TRes> {
  factory CopyWith$Variables$Mutation$GalleryUpdateRating(
    Variables$Mutation$GalleryUpdateRating instance,
    TRes Function(Variables$Mutation$GalleryUpdateRating) then,
  ) = _CopyWithImpl$Variables$Mutation$GalleryUpdateRating;

  factory CopyWith$Variables$Mutation$GalleryUpdateRating.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$GalleryUpdateRating;

  TRes call({String? id, int? rating100});
}

class _CopyWithImpl$Variables$Mutation$GalleryUpdateRating<TRes>
    implements CopyWith$Variables$Mutation$GalleryUpdateRating<TRes> {
  _CopyWithImpl$Variables$Mutation$GalleryUpdateRating(
    this._instance,
    this._then,
  );

  final Variables$Mutation$GalleryUpdateRating _instance;

  final TRes Function(Variables$Mutation$GalleryUpdateRating) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? rating100 = _undefined}) => _then(
    Variables$Mutation$GalleryUpdateRating._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
      if (rating100 != _undefined) 'rating100': (rating100 as int?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$GalleryUpdateRating<TRes>
    implements CopyWith$Variables$Mutation$GalleryUpdateRating<TRes> {
  _CopyWithStubImpl$Variables$Mutation$GalleryUpdateRating(this._res);

  TRes _res;

  call({String? id, int? rating100}) => _res;
}

class Mutation$GalleryUpdateRating {
  Mutation$GalleryUpdateRating({
    this.galleryUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GalleryUpdateRating.fromJson(Map<String, dynamic> json) {
    final l$galleryUpdate = json['galleryUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryUpdateRating(
      galleryUpdate: l$galleryUpdate == null
          ? null
          : Mutation$GalleryUpdateRating$galleryUpdate.fromJson(
              (l$galleryUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$GalleryUpdateRating$galleryUpdate? galleryUpdate;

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
    if (other is! Mutation$GalleryUpdateRating ||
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

extension UtilityExtension$Mutation$GalleryUpdateRating
    on Mutation$GalleryUpdateRating {
  CopyWith$Mutation$GalleryUpdateRating<Mutation$GalleryUpdateRating>
  get copyWith => CopyWith$Mutation$GalleryUpdateRating(this, (i) => i);
}

abstract class CopyWith$Mutation$GalleryUpdateRating<TRes> {
  factory CopyWith$Mutation$GalleryUpdateRating(
    Mutation$GalleryUpdateRating instance,
    TRes Function(Mutation$GalleryUpdateRating) then,
  ) = _CopyWithImpl$Mutation$GalleryUpdateRating;

  factory CopyWith$Mutation$GalleryUpdateRating.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GalleryUpdateRating;

  TRes call({
    Mutation$GalleryUpdateRating$galleryUpdate? galleryUpdate,
    String? $__typename,
  });
  CopyWith$Mutation$GalleryUpdateRating$galleryUpdate<TRes> get galleryUpdate;
}

class _CopyWithImpl$Mutation$GalleryUpdateRating<TRes>
    implements CopyWith$Mutation$GalleryUpdateRating<TRes> {
  _CopyWithImpl$Mutation$GalleryUpdateRating(this._instance, this._then);

  final Mutation$GalleryUpdateRating _instance;

  final TRes Function(Mutation$GalleryUpdateRating) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleryUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GalleryUpdateRating(
      galleryUpdate: galleryUpdate == _undefined
          ? _instance.galleryUpdate
          : (galleryUpdate as Mutation$GalleryUpdateRating$galleryUpdate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$GalleryUpdateRating$galleryUpdate<TRes> get galleryUpdate {
    final local$galleryUpdate = _instance.galleryUpdate;
    return local$galleryUpdate == null
        ? CopyWith$Mutation$GalleryUpdateRating$galleryUpdate.stub(
            _then(_instance),
          )
        : CopyWith$Mutation$GalleryUpdateRating$galleryUpdate(
            local$galleryUpdate,
            (e) => call(galleryUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$GalleryUpdateRating<TRes>
    implements CopyWith$Mutation$GalleryUpdateRating<TRes> {
  _CopyWithStubImpl$Mutation$GalleryUpdateRating(this._res);

  TRes _res;

  call({
    Mutation$GalleryUpdateRating$galleryUpdate? galleryUpdate,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$GalleryUpdateRating$galleryUpdate<TRes> get galleryUpdate =>
      CopyWith$Mutation$GalleryUpdateRating$galleryUpdate.stub(_res);
}

const documentNodeMutationGalleryUpdateRating = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GalleryUpdateRating'),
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
            name: NameNode(value: 'galleryUpdate'),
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
Mutation$GalleryUpdateRating _parserFn$Mutation$GalleryUpdateRating(
  Map<String, dynamic> data,
) => Mutation$GalleryUpdateRating.fromJson(data);
typedef OnMutationCompleted$Mutation$GalleryUpdateRating =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$GalleryUpdateRating?,
    );

class Options$Mutation$GalleryUpdateRating
    extends graphql.MutationOptions<Mutation$GalleryUpdateRating> {
  Options$Mutation$GalleryUpdateRating({
    String? operationName,
    required Variables$Mutation$GalleryUpdateRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryUpdateRating? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryUpdateRating? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryUpdateRating>? update,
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
                     : _parserFn$Mutation$GalleryUpdateRating(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryUpdateRating,
         parserFn: _parserFn$Mutation$GalleryUpdateRating,
       );

  final OnMutationCompleted$Mutation$GalleryUpdateRating? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GalleryUpdateRating
    extends graphql.WatchQueryOptions<Mutation$GalleryUpdateRating> {
  WatchOptions$Mutation$GalleryUpdateRating({
    String? operationName,
    required Variables$Mutation$GalleryUpdateRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryUpdateRating? typedOptimisticResult,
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
         document: documentNodeMutationGalleryUpdateRating,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GalleryUpdateRating,
       );
}

extension ClientExtension$Mutation$GalleryUpdateRating
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GalleryUpdateRating>>
  mutate$GalleryUpdateRating(
    Options$Mutation$GalleryUpdateRating options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$GalleryUpdateRating>
  watchMutation$GalleryUpdateRating(
    WatchOptions$Mutation$GalleryUpdateRating options,
  ) => this.watchMutation(options);
}

class Mutation$GalleryUpdateRating$HookResult {
  Mutation$GalleryUpdateRating$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$GalleryUpdateRating runMutation;

  final graphql.QueryResult<Mutation$GalleryUpdateRating> result;
}

Mutation$GalleryUpdateRating$HookResult useMutation$GalleryUpdateRating([
  WidgetOptions$Mutation$GalleryUpdateRating? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$GalleryUpdateRating(),
  );
  return Mutation$GalleryUpdateRating$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$GalleryUpdateRating>
useWatchMutation$GalleryUpdateRating(
  WatchOptions$Mutation$GalleryUpdateRating options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$GalleryUpdateRating
    extends graphql.MutationOptions<Mutation$GalleryUpdateRating> {
  WidgetOptions$Mutation$GalleryUpdateRating({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryUpdateRating? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryUpdateRating? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryUpdateRating>? update,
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
                     : _parserFn$Mutation$GalleryUpdateRating(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryUpdateRating,
         parserFn: _parserFn$Mutation$GalleryUpdateRating,
       );

  final OnMutationCompleted$Mutation$GalleryUpdateRating? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$GalleryUpdateRating =
    graphql.MultiSourceResult<Mutation$GalleryUpdateRating> Function(
      Variables$Mutation$GalleryUpdateRating, {
      Object? optimisticResult,
      Mutation$GalleryUpdateRating? typedOptimisticResult,
    });
typedef Builder$Mutation$GalleryUpdateRating = widgets.Widget Function(
  RunMutation$Mutation$GalleryUpdateRating,
  graphql.QueryResult<Mutation$GalleryUpdateRating>?,
);

class Mutation$GalleryUpdateRating$Widget
    extends graphql_flutter.Mutation<Mutation$GalleryUpdateRating> {
  Mutation$GalleryUpdateRating$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$GalleryUpdateRating? options,
    required Builder$Mutation$GalleryUpdateRating builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$GalleryUpdateRating(),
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

class Mutation$GalleryUpdateRating$galleryUpdate {
  Mutation$GalleryUpdateRating$galleryUpdate({
    required this.id,
    this.rating100,
    this.$__typename = 'Gallery',
  });

  factory Mutation$GalleryUpdateRating$galleryUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$rating100 = json['rating100'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryUpdateRating$galleryUpdate(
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
    if (other is! Mutation$GalleryUpdateRating$galleryUpdate ||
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

extension UtilityExtension$Mutation$GalleryUpdateRating$galleryUpdate
    on Mutation$GalleryUpdateRating$galleryUpdate {
  CopyWith$Mutation$GalleryUpdateRating$galleryUpdate<
    Mutation$GalleryUpdateRating$galleryUpdate
  >
  get copyWith =>
      CopyWith$Mutation$GalleryUpdateRating$galleryUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$GalleryUpdateRating$galleryUpdate<TRes> {
  factory CopyWith$Mutation$GalleryUpdateRating$galleryUpdate(
    Mutation$GalleryUpdateRating$galleryUpdate instance,
    TRes Function(Mutation$GalleryUpdateRating$galleryUpdate) then,
  ) = _CopyWithImpl$Mutation$GalleryUpdateRating$galleryUpdate;

  factory CopyWith$Mutation$GalleryUpdateRating$galleryUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GalleryUpdateRating$galleryUpdate;

  TRes call({String? id, int? rating100, String? $__typename});
}

class _CopyWithImpl$Mutation$GalleryUpdateRating$galleryUpdate<TRes>
    implements CopyWith$Mutation$GalleryUpdateRating$galleryUpdate<TRes> {
  _CopyWithImpl$Mutation$GalleryUpdateRating$galleryUpdate(
    this._instance,
    this._then,
  );

  final Mutation$GalleryUpdateRating$galleryUpdate _instance;

  final TRes Function(Mutation$GalleryUpdateRating$galleryUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? rating100 = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GalleryUpdateRating$galleryUpdate(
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

class _CopyWithStubImpl$Mutation$GalleryUpdateRating$galleryUpdate<TRes>
    implements CopyWith$Mutation$GalleryUpdateRating$galleryUpdate<TRes> {
  _CopyWithStubImpl$Mutation$GalleryUpdateRating$galleryUpdate(this._res);

  TRes _res;

  call({String? id, int? rating100, String? $__typename}) => _res;
}
