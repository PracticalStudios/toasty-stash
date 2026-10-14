import '../../schema/types/filters.graphql.dart';
import '../../schema/types/performer.graphql.dart';
import 'common.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$ImageCard {
  Fragment$ImageCard({
    required this.id,
    this.title,
    this.code,
    this.date,
    this.rating100,
    this.o_counter,
    required this.organized,
    required this.created_at,
    required this.updated_at,
    required this.paths,
    required this.visual_files,
    required this.galleries,
    this.studio,
    required this.performers,
    required this.tags,
    this.$__typename = 'Image',
  });

  factory Fragment$ImageCard.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$code = json['code'];
    final l$date = json['date'];
    final l$rating100 = json['rating100'];
    final l$o_counter = json['o_counter'];
    final l$organized = json['organized'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$paths = json['paths'];
    final l$visual_files = json['visual_files'];
    final l$galleries = json['galleries'];
    final l$studio = json['studio'];
    final l$performers = json['performers'];
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageCard(
      id: (l$id as String),
      title: (l$title as String?),
      code: (l$code as String?),
      date: (l$date as String?),
      rating100: (l$rating100 as int?),
      o_counter: (l$o_counter as int?),
      organized: (l$organized as bool),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      paths: Fragment$ImageCard$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      visual_files: (l$visual_files as List<dynamic>)
          .map(
            (e) => Fragment$ImageCard$visual_files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Fragment$ImageCard$galleries.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      studio: l$studio == null
          ? null
          : Fragment$StudioRef.fromJson((l$studio as Map<String, dynamic>)),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Fragment$ImageCard$performers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) =>
                Fragment$ImageCard$tags.fromJson((e as Map<String, dynamic>)),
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

  final int? o_counter;

  final bool organized;

  final DateTime created_at;

  final DateTime updated_at;

  final Fragment$ImageCard$paths paths;

  final List<Fragment$ImageCard$visual_files> visual_files;

  final List<Fragment$ImageCard$galleries> galleries;

  final Fragment$StudioRef? studio;

  final List<Fragment$ImageCard$performers> performers;

  final List<Fragment$ImageCard$tags> tags;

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
    final l$o_counter = o_counter;
    _resultData['o_counter'] = l$o_counter;
    final l$organized = organized;
    _resultData['organized'] = l$organized;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    final l$visual_files = visual_files;
    _resultData['visual_files'] = l$visual_files
        .map((e) => e.toJson())
        .toList();
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.map((e) => e.toJson()).toList();
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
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
    final l$code = code;
    final l$date = date;
    final l$rating100 = rating100;
    final l$o_counter = o_counter;
    final l$organized = organized;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$paths = paths;
    final l$visual_files = visual_files;
    final l$galleries = galleries;
    final l$studio = studio;
    final l$performers = performers;
    final l$tags = tags;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$code,
      l$date,
      l$rating100,
      l$o_counter,
      l$organized,
      l$created_at,
      l$updated_at,
      l$paths,
      Object.hashAll(l$visual_files.map((v) => v)),
      Object.hashAll(l$galleries.map((v) => v)),
      l$studio,
      Object.hashAll(l$performers.map((v) => v)),
      Object.hashAll(l$tags.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageCard || runtimeType != other.runtimeType) {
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
    final l$o_counter = o_counter;
    final lOther$o_counter = other.o_counter;
    if (l$o_counter != lOther$o_counter) {
      return false;
    }
    final l$organized = organized;
    final lOther$organized = other.organized;
    if (l$organized != lOther$organized) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$ImageCard on Fragment$ImageCard {
  CopyWith$Fragment$ImageCard<Fragment$ImageCard> get copyWith =>
      CopyWith$Fragment$ImageCard(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageCard<TRes> {
  factory CopyWith$Fragment$ImageCard(
    Fragment$ImageCard instance,
    TRes Function(Fragment$ImageCard) then,
  ) = _CopyWithImpl$Fragment$ImageCard;

  factory CopyWith$Fragment$ImageCard.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageCard;

  TRes call({
    String? id,
    String? title,
    String? code,
    String? date,
    int? rating100,
    int? o_counter,
    bool? organized,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$ImageCard$paths? paths,
    List<Fragment$ImageCard$visual_files>? visual_files,
    List<Fragment$ImageCard$galleries>? galleries,
    Fragment$StudioRef? studio,
    List<Fragment$ImageCard$performers>? performers,
    List<Fragment$ImageCard$tags>? tags,
    String? $__typename,
  });
  CopyWith$Fragment$ImageCard$paths<TRes> get paths;
  TRes visual_files(
    Iterable<Fragment$ImageCard$visual_files> Function(
      Iterable<
        CopyWith$Fragment$ImageCard$visual_files<
          Fragment$ImageCard$visual_files
        >
      >,
    )
    _fn,
  );
  TRes galleries(
    Iterable<Fragment$ImageCard$galleries> Function(
      Iterable<
        CopyWith$Fragment$ImageCard$galleries<Fragment$ImageCard$galleries>
      >,
    )
    _fn,
  );
  CopyWith$Fragment$StudioRef<TRes> get studio;
  TRes performers(
    Iterable<Fragment$ImageCard$performers> Function(
      Iterable<
        CopyWith$Fragment$ImageCard$performers<Fragment$ImageCard$performers>
      >,
    )
    _fn,
  );
  TRes tags(
    Iterable<Fragment$ImageCard$tags> Function(
      Iterable<CopyWith$Fragment$ImageCard$tags<Fragment$ImageCard$tags>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$ImageCard<TRes>
    implements CopyWith$Fragment$ImageCard<TRes> {
  _CopyWithImpl$Fragment$ImageCard(this._instance, this._then);

  final Fragment$ImageCard _instance;

  final TRes Function(Fragment$ImageCard) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? code = _undefined,
    Object? date = _undefined,
    Object? rating100 = _undefined,
    Object? o_counter = _undefined,
    Object? organized = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? paths = _undefined,
    Object? visual_files = _undefined,
    Object? galleries = _undefined,
    Object? studio = _undefined,
    Object? performers = _undefined,
    Object? tags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageCard(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      code: code == _undefined ? _instance.code : (code as String?),
      date: date == _undefined ? _instance.date : (date as String?),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      o_counter: o_counter == _undefined
          ? _instance.o_counter
          : (o_counter as int?),
      organized: organized == _undefined || organized == null
          ? _instance.organized
          : (organized as bool),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$ImageCard$paths),
      visual_files: visual_files == _undefined || visual_files == null
          ? _instance.visual_files
          : (visual_files as List<Fragment$ImageCard$visual_files>),
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Fragment$ImageCard$galleries>),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$StudioRef?),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers as List<Fragment$ImageCard$performers>),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$ImageCard$tags>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ImageCard$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$ImageCard$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  TRes visual_files(
    Iterable<Fragment$ImageCard$visual_files> Function(
      Iterable<
        CopyWith$Fragment$ImageCard$visual_files<
          Fragment$ImageCard$visual_files
        >
      >,
    )
    _fn,
  ) => call(
    visual_files: _fn(
      _instance.visual_files.map(
        (e) => CopyWith$Fragment$ImageCard$visual_files(e, (i) => i),
      ),
    ).toList(),
  );

  TRes galleries(
    Iterable<Fragment$ImageCard$galleries> Function(
      Iterable<
        CopyWith$Fragment$ImageCard$galleries<Fragment$ImageCard$galleries>
      >,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) => CopyWith$Fragment$ImageCard$galleries(e, (i) => i),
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
    Iterable<Fragment$ImageCard$performers> Function(
      Iterable<
        CopyWith$Fragment$ImageCard$performers<Fragment$ImageCard$performers>
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Fragment$ImageCard$performers(e, (i) => i),
      ),
    ).toList(),
  );

  TRes tags(
    Iterable<Fragment$ImageCard$tags> Function(
      Iterable<CopyWith$Fragment$ImageCard$tags<Fragment$ImageCard$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map((e) => CopyWith$Fragment$ImageCard$tags(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$ImageCard<TRes>
    implements CopyWith$Fragment$ImageCard<TRes> {
  _CopyWithStubImpl$Fragment$ImageCard(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    String? code,
    String? date,
    int? rating100,
    int? o_counter,
    bool? organized,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$ImageCard$paths? paths,
    List<Fragment$ImageCard$visual_files>? visual_files,
    List<Fragment$ImageCard$galleries>? galleries,
    Fragment$StudioRef? studio,
    List<Fragment$ImageCard$performers>? performers,
    List<Fragment$ImageCard$tags>? tags,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$ImageCard$paths<TRes> get paths =>
      CopyWith$Fragment$ImageCard$paths.stub(_res);

  visual_files(_fn) => _res;

  galleries(_fn) => _res;

  CopyWith$Fragment$StudioRef<TRes> get studio =>
      CopyWith$Fragment$StudioRef.stub(_res);

  performers(_fn) => _res;

  tags(_fn) => _res;
}

const fragmentDefinitionImageCard = FragmentDefinitionNode(
  name: NameNode(value: 'ImageCard'),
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
        name: NameNode(value: 'rating100'),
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
        name: NameNode(value: 'organized'),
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
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentImageCard = DocumentNode(
  definitions: [fragmentDefinitionImageCard, fragmentDefinitionStudioRef],
);

extension ClientExtension$Fragment$ImageCard on graphql.GraphQLClient {
  void writeFragment$ImageCard({
    required Fragment$ImageCard data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ImageCard',
        document: documentNodeFragmentImageCard,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ImageCard? readFragment$ImageCard({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ImageCard',
          document: documentNodeFragmentImageCard,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ImageCard.fromJson(result);
  }
}

class Fragment$ImageCard$paths {
  Fragment$ImageCard$paths({
    this.thumbnail,
    this.preview,
    this.image,
    this.$__typename = 'ImagePathsType',
  });

  factory Fragment$ImageCard$paths.fromJson(Map<String, dynamic> json) {
    final l$thumbnail = json['thumbnail'];
    final l$preview = json['preview'];
    final l$image = json['image'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageCard$paths(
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
    if (other is! Fragment$ImageCard$paths ||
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

extension UtilityExtension$Fragment$ImageCard$paths
    on Fragment$ImageCard$paths {
  CopyWith$Fragment$ImageCard$paths<Fragment$ImageCard$paths> get copyWith =>
      CopyWith$Fragment$ImageCard$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageCard$paths<TRes> {
  factory CopyWith$Fragment$ImageCard$paths(
    Fragment$ImageCard$paths instance,
    TRes Function(Fragment$ImageCard$paths) then,
  ) = _CopyWithImpl$Fragment$ImageCard$paths;

  factory CopyWith$Fragment$ImageCard$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageCard$paths;

  TRes call({
    String? thumbnail,
    String? preview,
    String? image,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$ImageCard$paths<TRes>
    implements CopyWith$Fragment$ImageCard$paths<TRes> {
  _CopyWithImpl$Fragment$ImageCard$paths(this._instance, this._then);

  final Fragment$ImageCard$paths _instance;

  final TRes Function(Fragment$ImageCard$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? thumbnail = _undefined,
    Object? preview = _undefined,
    Object? image = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageCard$paths(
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

class _CopyWithStubImpl$Fragment$ImageCard$paths<TRes>
    implements CopyWith$Fragment$ImageCard$paths<TRes> {
  _CopyWithStubImpl$Fragment$ImageCard$paths(this._res);

  TRes _res;

  call({
    String? thumbnail,
    String? preview,
    String? image,
    String? $__typename,
  }) => _res;
}

class Fragment$ImageCard$visual_files {
  Fragment$ImageCard$visual_files({required this.$__typename});

  factory Fragment$ImageCard$visual_files.fromJson(Map<String, dynamic> json) {
    switch (json["__typename"] as String) {
      case "ImageFile":
        return Fragment$ImageCard$visual_files$$ImageFile.fromJson(json);

      case "VideoFile":
        return Fragment$ImageCard$visual_files$$VideoFile.fromJson(json);

      default:
        final l$$__typename = json['__typename'];
        return Fragment$ImageCard$visual_files(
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
    if (other is! Fragment$ImageCard$visual_files ||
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

extension UtilityExtension$Fragment$ImageCard$visual_files
    on Fragment$ImageCard$visual_files {
  CopyWith$Fragment$ImageCard$visual_files<Fragment$ImageCard$visual_files>
  get copyWith => CopyWith$Fragment$ImageCard$visual_files(this, (i) => i);

  _T when<_T>({
    required _T Function(Fragment$ImageCard$visual_files$$ImageFile) imageFile,
    required _T Function(Fragment$ImageCard$visual_files$$VideoFile) videoFile,
    required _T Function() orElse,
  }) {
    switch ($__typename) {
      case "ImageFile":
        return imageFile(this as Fragment$ImageCard$visual_files$$ImageFile);

      case "VideoFile":
        return videoFile(this as Fragment$ImageCard$visual_files$$VideoFile);

      default:
        return orElse();
    }
  }

  _T maybeWhen<_T>({
    _T Function(Fragment$ImageCard$visual_files$$ImageFile)? imageFile,
    _T Function(Fragment$ImageCard$visual_files$$VideoFile)? videoFile,
    required _T Function() orElse,
  }) {
    switch ($__typename) {
      case "ImageFile":
        if (imageFile != null) {
          return imageFile(this as Fragment$ImageCard$visual_files$$ImageFile);
        } else {
          return orElse();
        }

      case "VideoFile":
        if (videoFile != null) {
          return videoFile(this as Fragment$ImageCard$visual_files$$VideoFile);
        } else {
          return orElse();
        }

      default:
        return orElse();
    }
  }
}

abstract class CopyWith$Fragment$ImageCard$visual_files<TRes> {
  factory CopyWith$Fragment$ImageCard$visual_files(
    Fragment$ImageCard$visual_files instance,
    TRes Function(Fragment$ImageCard$visual_files) then,
  ) = _CopyWithImpl$Fragment$ImageCard$visual_files;

  factory CopyWith$Fragment$ImageCard$visual_files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageCard$visual_files;

  TRes call({String? $__typename});
}

class _CopyWithImpl$Fragment$ImageCard$visual_files<TRes>
    implements CopyWith$Fragment$ImageCard$visual_files<TRes> {
  _CopyWithImpl$Fragment$ImageCard$visual_files(this._instance, this._then);

  final Fragment$ImageCard$visual_files _instance;

  final TRes Function(Fragment$ImageCard$visual_files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? $__typename = _undefined}) => _then(
    Fragment$ImageCard$visual_files(
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ImageCard$visual_files<TRes>
    implements CopyWith$Fragment$ImageCard$visual_files<TRes> {
  _CopyWithStubImpl$Fragment$ImageCard$visual_files(this._res);

  TRes _res;

  call({String? $__typename}) => _res;
}

class Fragment$ImageCard$visual_files$$ImageFile
    implements Fragment$ImageCard$visual_files {
  Fragment$ImageCard$visual_files$$ImageFile({
    required this.id,
    required this.basename,
    required this.width,
    required this.height,
    this.$__typename = 'ImageFile',
  });

  factory Fragment$ImageCard$visual_files$$ImageFile.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$basename = json['basename'];
    final l$width = json['width'];
    final l$height = json['height'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageCard$visual_files$$ImageFile(
      id: (l$id as String),
      basename: (l$basename as String),
      width: (l$width as int),
      height: (l$height as int),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String basename;

  final int width;

  final int height;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$basename = basename;
    _resultData['basename'] = l$basename;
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
    final l$id = id;
    final l$basename = basename;
    final l$width = width;
    final l$height = height;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$basename, l$width, l$height, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageCard$visual_files$$ImageFile ||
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

extension UtilityExtension$Fragment$ImageCard$visual_files$$ImageFile
    on Fragment$ImageCard$visual_files$$ImageFile {
  CopyWith$Fragment$ImageCard$visual_files$$ImageFile<
    Fragment$ImageCard$visual_files$$ImageFile
  >
  get copyWith =>
      CopyWith$Fragment$ImageCard$visual_files$$ImageFile(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageCard$visual_files$$ImageFile<TRes> {
  factory CopyWith$Fragment$ImageCard$visual_files$$ImageFile(
    Fragment$ImageCard$visual_files$$ImageFile instance,
    TRes Function(Fragment$ImageCard$visual_files$$ImageFile) then,
  ) = _CopyWithImpl$Fragment$ImageCard$visual_files$$ImageFile;

  factory CopyWith$Fragment$ImageCard$visual_files$$ImageFile.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageCard$visual_files$$ImageFile;

  TRes call({
    String? id,
    String? basename,
    int? width,
    int? height,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$ImageCard$visual_files$$ImageFile<TRes>
    implements CopyWith$Fragment$ImageCard$visual_files$$ImageFile<TRes> {
  _CopyWithImpl$Fragment$ImageCard$visual_files$$ImageFile(
    this._instance,
    this._then,
  );

  final Fragment$ImageCard$visual_files$$ImageFile _instance;

  final TRes Function(Fragment$ImageCard$visual_files$$ImageFile) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? basename = _undefined,
    Object? width = _undefined,
    Object? height = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageCard$visual_files$$ImageFile(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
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

class _CopyWithStubImpl$Fragment$ImageCard$visual_files$$ImageFile<TRes>
    implements CopyWith$Fragment$ImageCard$visual_files$$ImageFile<TRes> {
  _CopyWithStubImpl$Fragment$ImageCard$visual_files$$ImageFile(this._res);

  TRes _res;

  call({
    String? id,
    String? basename,
    int? width,
    int? height,
    String? $__typename,
  }) => _res;
}

class Fragment$ImageCard$visual_files$$VideoFile
    implements Fragment$ImageCard$visual_files {
  Fragment$ImageCard$visual_files$$VideoFile({
    required this.id,
    required this.basename,
    required this.width,
    required this.height,
    required this.duration,
    this.$__typename = 'VideoFile',
  });

  factory Fragment$ImageCard$visual_files$$VideoFile.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$basename = json['basename'];
    final l$width = json['width'];
    final l$height = json['height'];
    final l$duration = json['duration'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageCard$visual_files$$VideoFile(
      id: (l$id as String),
      basename: (l$basename as String),
      width: (l$width as int),
      height: (l$height as int),
      duration: (l$duration as num).toDouble(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String basename;

  final int width;

  final int height;

  final double duration;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$width = width;
    _resultData['width'] = l$width;
    final l$height = height;
    _resultData['height'] = l$height;
    final l$duration = duration;
    _resultData['duration'] = l$duration;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$basename = basename;
    final l$width = width;
    final l$height = height;
    final l$duration = duration;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$basename,
      l$width,
      l$height,
      l$duration,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageCard$visual_files$$VideoFile ||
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$ImageCard$visual_files$$VideoFile
    on Fragment$ImageCard$visual_files$$VideoFile {
  CopyWith$Fragment$ImageCard$visual_files$$VideoFile<
    Fragment$ImageCard$visual_files$$VideoFile
  >
  get copyWith =>
      CopyWith$Fragment$ImageCard$visual_files$$VideoFile(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageCard$visual_files$$VideoFile<TRes> {
  factory CopyWith$Fragment$ImageCard$visual_files$$VideoFile(
    Fragment$ImageCard$visual_files$$VideoFile instance,
    TRes Function(Fragment$ImageCard$visual_files$$VideoFile) then,
  ) = _CopyWithImpl$Fragment$ImageCard$visual_files$$VideoFile;

  factory CopyWith$Fragment$ImageCard$visual_files$$VideoFile.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageCard$visual_files$$VideoFile;

  TRes call({
    String? id,
    String? basename,
    int? width,
    int? height,
    double? duration,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$ImageCard$visual_files$$VideoFile<TRes>
    implements CopyWith$Fragment$ImageCard$visual_files$$VideoFile<TRes> {
  _CopyWithImpl$Fragment$ImageCard$visual_files$$VideoFile(
    this._instance,
    this._then,
  );

  final Fragment$ImageCard$visual_files$$VideoFile _instance;

  final TRes Function(Fragment$ImageCard$visual_files$$VideoFile) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? basename = _undefined,
    Object? width = _undefined,
    Object? height = _undefined,
    Object? duration = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageCard$visual_files$$VideoFile(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      width: width == _undefined || width == null
          ? _instance.width
          : (width as int),
      height: height == _undefined || height == null
          ? _instance.height
          : (height as int),
      duration: duration == _undefined || duration == null
          ? _instance.duration
          : (duration as double),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ImageCard$visual_files$$VideoFile<TRes>
    implements CopyWith$Fragment$ImageCard$visual_files$$VideoFile<TRes> {
  _CopyWithStubImpl$Fragment$ImageCard$visual_files$$VideoFile(this._res);

  TRes _res;

  call({
    String? id,
    String? basename,
    int? width,
    int? height,
    double? duration,
    String? $__typename,
  }) => _res;
}

class Fragment$ImageCard$galleries {
  Fragment$ImageCard$galleries({
    required this.id,
    this.title,
    this.$__typename = 'Gallery',
  });

  factory Fragment$ImageCard$galleries.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageCard$galleries(
      id: (l$id as String),
      title: (l$title as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$title, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageCard$galleries ||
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$ImageCard$galleries
    on Fragment$ImageCard$galleries {
  CopyWith$Fragment$ImageCard$galleries<Fragment$ImageCard$galleries>
  get copyWith => CopyWith$Fragment$ImageCard$galleries(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageCard$galleries<TRes> {
  factory CopyWith$Fragment$ImageCard$galleries(
    Fragment$ImageCard$galleries instance,
    TRes Function(Fragment$ImageCard$galleries) then,
  ) = _CopyWithImpl$Fragment$ImageCard$galleries;

  factory CopyWith$Fragment$ImageCard$galleries.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageCard$galleries;

  TRes call({String? id, String? title, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageCard$galleries<TRes>
    implements CopyWith$Fragment$ImageCard$galleries<TRes> {
  _CopyWithImpl$Fragment$ImageCard$galleries(this._instance, this._then);

  final Fragment$ImageCard$galleries _instance;

  final TRes Function(Fragment$ImageCard$galleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageCard$galleries(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ImageCard$galleries<TRes>
    implements CopyWith$Fragment$ImageCard$galleries<TRes> {
  _CopyWithStubImpl$Fragment$ImageCard$galleries(this._res);

  TRes _res;

  call({String? id, String? title, String? $__typename}) => _res;
}

class Fragment$ImageCard$performers {
  Fragment$ImageCard$performers({
    required this.id,
    required this.name,
    this.image_path,
    this.$__typename = 'Performer',
  });

  factory Fragment$ImageCard$performers.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$image_path = json['image_path'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageCard$performers(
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
    if (other is! Fragment$ImageCard$performers ||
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

extension UtilityExtension$Fragment$ImageCard$performers
    on Fragment$ImageCard$performers {
  CopyWith$Fragment$ImageCard$performers<Fragment$ImageCard$performers>
  get copyWith => CopyWith$Fragment$ImageCard$performers(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageCard$performers<TRes> {
  factory CopyWith$Fragment$ImageCard$performers(
    Fragment$ImageCard$performers instance,
    TRes Function(Fragment$ImageCard$performers) then,
  ) = _CopyWithImpl$Fragment$ImageCard$performers;

  factory CopyWith$Fragment$ImageCard$performers.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageCard$performers;

  TRes call({
    String? id,
    String? name,
    String? image_path,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$ImageCard$performers<TRes>
    implements CopyWith$Fragment$ImageCard$performers<TRes> {
  _CopyWithImpl$Fragment$ImageCard$performers(this._instance, this._then);

  final Fragment$ImageCard$performers _instance;

  final TRes Function(Fragment$ImageCard$performers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? image_path = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageCard$performers(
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

class _CopyWithStubImpl$Fragment$ImageCard$performers<TRes>
    implements CopyWith$Fragment$ImageCard$performers<TRes> {
  _CopyWithStubImpl$Fragment$ImageCard$performers(this._res);

  TRes _res;

  call({String? id, String? name, String? image_path, String? $__typename}) =>
      _res;
}

class Fragment$ImageCard$tags {
  Fragment$ImageCard$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$ImageCard$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageCard$tags(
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
    if (other is! Fragment$ImageCard$tags || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$ImageCard$tags on Fragment$ImageCard$tags {
  CopyWith$Fragment$ImageCard$tags<Fragment$ImageCard$tags> get copyWith =>
      CopyWith$Fragment$ImageCard$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageCard$tags<TRes> {
  factory CopyWith$Fragment$ImageCard$tags(
    Fragment$ImageCard$tags instance,
    TRes Function(Fragment$ImageCard$tags) then,
  ) = _CopyWithImpl$Fragment$ImageCard$tags;

  factory CopyWith$Fragment$ImageCard$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageCard$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageCard$tags<TRes>
    implements CopyWith$Fragment$ImageCard$tags<TRes> {
  _CopyWithImpl$Fragment$ImageCard$tags(this._instance, this._then);

  final Fragment$ImageCard$tags _instance;

  final TRes Function(Fragment$ImageCard$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageCard$tags(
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

class _CopyWithStubImpl$Fragment$ImageCard$tags<TRes>
    implements CopyWith$Fragment$ImageCard$tags<TRes> {
  _CopyWithStubImpl$Fragment$ImageCard$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$ImageDetail implements Fragment$ImageCard {
  Fragment$ImageDetail({
    required this.id,
    this.title,
    this.code,
    this.date,
    this.rating100,
    this.o_counter,
    required this.organized,
    required this.created_at,
    required this.updated_at,
    required this.paths,
    required this.visual_files,
    required this.galleries,
    this.studio,
    required this.performers,
    required this.tags,
    this.$__typename = 'Image',
    this.details,
    this.photographer,
    required this.urls,
    required this.custom_fields,
  });

  factory Fragment$ImageDetail.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$code = json['code'];
    final l$date = json['date'];
    final l$rating100 = json['rating100'];
    final l$o_counter = json['o_counter'];
    final l$organized = json['organized'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$paths = json['paths'];
    final l$visual_files = json['visual_files'];
    final l$galleries = json['galleries'];
    final l$studio = json['studio'];
    final l$performers = json['performers'];
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    final l$details = json['details'];
    final l$photographer = json['photographer'];
    final l$urls = json['urls'];
    final l$custom_fields = json['custom_fields'];
    return Fragment$ImageDetail(
      id: (l$id as String),
      title: (l$title as String?),
      code: (l$code as String?),
      date: (l$date as String?),
      rating100: (l$rating100 as int?),
      o_counter: (l$o_counter as int?),
      organized: (l$organized as bool),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      paths: Fragment$ImageDetail$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      visual_files: (l$visual_files as List<dynamic>)
          .map(
            (e) => Fragment$ImageDetail$visual_files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Fragment$ImageDetail$galleries.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      studio: l$studio == null
          ? null
          : Fragment$StudioRef.fromJson((l$studio as Map<String, dynamic>)),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Fragment$ImageDetail$performers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) =>
                Fragment$ImageDetail$tags.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
      details: (l$details as String?),
      photographer: (l$photographer as String?),
      urls: (l$urls as List<dynamic>).map((e) => (e as String)).toList(),
      custom_fields: mapFromJson(l$custom_fields),
    );
  }

  final String id;

  final String? title;

  final String? code;

  final String? date;

  final int? rating100;

  final int? o_counter;

  final bool organized;

  final DateTime created_at;

  final DateTime updated_at;

  final Fragment$ImageDetail$paths paths;

  final List<Fragment$ImageDetail$visual_files> visual_files;

  final List<Fragment$ImageDetail$galleries> galleries;

  final Fragment$StudioRef? studio;

  final List<Fragment$ImageDetail$performers> performers;

  final List<Fragment$ImageDetail$tags> tags;

  final String $__typename;

  final String? details;

  final String? photographer;

  final List<String> urls;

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
    final l$o_counter = o_counter;
    _resultData['o_counter'] = l$o_counter;
    final l$organized = organized;
    _resultData['organized'] = l$organized;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    final l$visual_files = visual_files;
    _resultData['visual_files'] = l$visual_files
        .map((e) => e.toJson())
        .toList();
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.map((e) => e.toJson()).toList();
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$details = details;
    _resultData['details'] = l$details;
    final l$photographer = photographer;
    _resultData['photographer'] = l$photographer;
    final l$urls = urls;
    _resultData['urls'] = l$urls.map((e) => e).toList();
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
    final l$o_counter = o_counter;
    final l$organized = organized;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$paths = paths;
    final l$visual_files = visual_files;
    final l$galleries = galleries;
    final l$studio = studio;
    final l$performers = performers;
    final l$tags = tags;
    final l$$__typename = $__typename;
    final l$details = details;
    final l$photographer = photographer;
    final l$urls = urls;
    final l$custom_fields = custom_fields;
    return Object.hashAll([
      l$id,
      l$title,
      l$code,
      l$date,
      l$rating100,
      l$o_counter,
      l$organized,
      l$created_at,
      l$updated_at,
      l$paths,
      Object.hashAll(l$visual_files.map((v) => v)),
      Object.hashAll(l$galleries.map((v) => v)),
      l$studio,
      Object.hashAll(l$performers.map((v) => v)),
      Object.hashAll(l$tags.map((v) => v)),
      l$$__typename,
      l$details,
      l$photographer,
      Object.hashAll(l$urls.map((v) => v)),
      l$custom_fields,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageDetail || runtimeType != other.runtimeType) {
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
    final l$o_counter = o_counter;
    final lOther$o_counter = other.o_counter;
    if (l$o_counter != lOther$o_counter) {
      return false;
    }
    final l$organized = organized;
    final lOther$organized = other.organized;
    if (l$organized != lOther$organized) {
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
    final l$custom_fields = custom_fields;
    final lOther$custom_fields = other.custom_fields;
    if (l$custom_fields != lOther$custom_fields) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$ImageDetail on Fragment$ImageDetail {
  CopyWith$Fragment$ImageDetail<Fragment$ImageDetail> get copyWith =>
      CopyWith$Fragment$ImageDetail(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageDetail<TRes> {
  factory CopyWith$Fragment$ImageDetail(
    Fragment$ImageDetail instance,
    TRes Function(Fragment$ImageDetail) then,
  ) = _CopyWithImpl$Fragment$ImageDetail;

  factory CopyWith$Fragment$ImageDetail.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageDetail;

  TRes call({
    String? id,
    String? title,
    String? code,
    String? date,
    int? rating100,
    int? o_counter,
    bool? organized,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$ImageDetail$paths? paths,
    List<Fragment$ImageDetail$visual_files>? visual_files,
    List<Fragment$ImageDetail$galleries>? galleries,
    Fragment$StudioRef? studio,
    List<Fragment$ImageDetail$performers>? performers,
    List<Fragment$ImageDetail$tags>? tags,
    String? $__typename,
    String? details,
    String? photographer,
    List<String>? urls,
    Map<String, dynamic>? custom_fields,
  });
  CopyWith$Fragment$ImageDetail$paths<TRes> get paths;
  TRes visual_files(
    Iterable<Fragment$ImageDetail$visual_files> Function(
      Iterable<
        CopyWith$Fragment$ImageDetail$visual_files<
          Fragment$ImageDetail$visual_files
        >
      >,
    )
    _fn,
  );
  TRes galleries(
    Iterable<Fragment$ImageDetail$galleries> Function(
      Iterable<
        CopyWith$Fragment$ImageDetail$galleries<Fragment$ImageDetail$galleries>
      >,
    )
    _fn,
  );
  CopyWith$Fragment$StudioRef<TRes> get studio;
  TRes performers(
    Iterable<Fragment$ImageDetail$performers> Function(
      Iterable<
        CopyWith$Fragment$ImageDetail$performers<
          Fragment$ImageDetail$performers
        >
      >,
    )
    _fn,
  );
  TRes tags(
    Iterable<Fragment$ImageDetail$tags> Function(
      Iterable<CopyWith$Fragment$ImageDetail$tags<Fragment$ImageDetail$tags>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$ImageDetail<TRes>
    implements CopyWith$Fragment$ImageDetail<TRes> {
  _CopyWithImpl$Fragment$ImageDetail(this._instance, this._then);

  final Fragment$ImageDetail _instance;

  final TRes Function(Fragment$ImageDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? code = _undefined,
    Object? date = _undefined,
    Object? rating100 = _undefined,
    Object? o_counter = _undefined,
    Object? organized = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? paths = _undefined,
    Object? visual_files = _undefined,
    Object? galleries = _undefined,
    Object? studio = _undefined,
    Object? performers = _undefined,
    Object? tags = _undefined,
    Object? $__typename = _undefined,
    Object? details = _undefined,
    Object? photographer = _undefined,
    Object? urls = _undefined,
    Object? custom_fields = _undefined,
  }) => _then(
    Fragment$ImageDetail(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      code: code == _undefined ? _instance.code : (code as String?),
      date: date == _undefined ? _instance.date : (date as String?),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      o_counter: o_counter == _undefined
          ? _instance.o_counter
          : (o_counter as int?),
      organized: organized == _undefined || organized == null
          ? _instance.organized
          : (organized as bool),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$ImageDetail$paths),
      visual_files: visual_files == _undefined || visual_files == null
          ? _instance.visual_files
          : (visual_files as List<Fragment$ImageDetail$visual_files>),
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Fragment$ImageDetail$galleries>),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$StudioRef?),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers as List<Fragment$ImageDetail$performers>),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$ImageDetail$tags>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      details: details == _undefined ? _instance.details : (details as String?),
      photographer: photographer == _undefined
          ? _instance.photographer
          : (photographer as String?),
      urls: urls == _undefined || urls == null
          ? _instance.urls
          : (urls as List<String>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
    ),
  );

  CopyWith$Fragment$ImageDetail$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$ImageDetail$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  TRes visual_files(
    Iterable<Fragment$ImageDetail$visual_files> Function(
      Iterable<
        CopyWith$Fragment$ImageDetail$visual_files<
          Fragment$ImageDetail$visual_files
        >
      >,
    )
    _fn,
  ) => call(
    visual_files: _fn(
      _instance.visual_files.map(
        (e) => CopyWith$Fragment$ImageDetail$visual_files(e, (i) => i),
      ),
    ).toList(),
  );

  TRes galleries(
    Iterable<Fragment$ImageDetail$galleries> Function(
      Iterable<
        CopyWith$Fragment$ImageDetail$galleries<Fragment$ImageDetail$galleries>
      >,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) => CopyWith$Fragment$ImageDetail$galleries(e, (i) => i),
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
    Iterable<Fragment$ImageDetail$performers> Function(
      Iterable<
        CopyWith$Fragment$ImageDetail$performers<
          Fragment$ImageDetail$performers
        >
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Fragment$ImageDetail$performers(e, (i) => i),
      ),
    ).toList(),
  );

  TRes tags(
    Iterable<Fragment$ImageDetail$tags> Function(
      Iterable<CopyWith$Fragment$ImageDetail$tags<Fragment$ImageDetail$tags>>,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$ImageDetail$tags(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$ImageDetail<TRes>
    implements CopyWith$Fragment$ImageDetail<TRes> {
  _CopyWithStubImpl$Fragment$ImageDetail(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    String? code,
    String? date,
    int? rating100,
    int? o_counter,
    bool? organized,
    DateTime? created_at,
    DateTime? updated_at,
    Fragment$ImageDetail$paths? paths,
    List<Fragment$ImageDetail$visual_files>? visual_files,
    List<Fragment$ImageDetail$galleries>? galleries,
    Fragment$StudioRef? studio,
    List<Fragment$ImageDetail$performers>? performers,
    List<Fragment$ImageDetail$tags>? tags,
    String? $__typename,
    String? details,
    String? photographer,
    List<String>? urls,
    Map<String, dynamic>? custom_fields,
  }) => _res;

  CopyWith$Fragment$ImageDetail$paths<TRes> get paths =>
      CopyWith$Fragment$ImageDetail$paths.stub(_res);

  visual_files(_fn) => _res;

  galleries(_fn) => _res;

  CopyWith$Fragment$StudioRef<TRes> get studio =>
      CopyWith$Fragment$StudioRef.stub(_res);

  performers(_fn) => _res;

  tags(_fn) => _res;
}

const fragmentDefinitionImageDetail = FragmentDefinitionNode(
  name: NameNode(value: 'ImageDetail'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Image'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FragmentSpreadNode(
        name: NameNode(value: 'ImageCard'),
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
                  FragmentSpreadNode(
                    name: NameNode(value: 'ImageFileFields'),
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
const documentNodeFragmentImageDetail = DocumentNode(
  definitions: [
    fragmentDefinitionImageDetail,
    fragmentDefinitionImageCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionImageFileFields,
    fragmentDefinitionFolderFields,
    fragmentDefinitionVideoFileFields,
    fragmentDefinitionGalleryRef,
    fragmentDefinitionPerformerRef,
    fragmentDefinitionTagRef,
  ],
);

extension ClientExtension$Fragment$ImageDetail on graphql.GraphQLClient {
  void writeFragment$ImageDetail({
    required Fragment$ImageDetail data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ImageDetail',
        document: documentNodeFragmentImageDetail,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ImageDetail? readFragment$ImageDetail({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ImageDetail',
          document: documentNodeFragmentImageDetail,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ImageDetail.fromJson(result);
  }
}

class Fragment$ImageDetail$paths implements Fragment$ImageCard$paths {
  Fragment$ImageDetail$paths({
    this.thumbnail,
    this.preview,
    this.image,
    this.$__typename = 'ImagePathsType',
  });

  factory Fragment$ImageDetail$paths.fromJson(Map<String, dynamic> json) {
    final l$thumbnail = json['thumbnail'];
    final l$preview = json['preview'];
    final l$image = json['image'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageDetail$paths(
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
    if (other is! Fragment$ImageDetail$paths ||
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

extension UtilityExtension$Fragment$ImageDetail$paths
    on Fragment$ImageDetail$paths {
  CopyWith$Fragment$ImageDetail$paths<Fragment$ImageDetail$paths>
  get copyWith => CopyWith$Fragment$ImageDetail$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageDetail$paths<TRes> {
  factory CopyWith$Fragment$ImageDetail$paths(
    Fragment$ImageDetail$paths instance,
    TRes Function(Fragment$ImageDetail$paths) then,
  ) = _CopyWithImpl$Fragment$ImageDetail$paths;

  factory CopyWith$Fragment$ImageDetail$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageDetail$paths;

  TRes call({
    String? thumbnail,
    String? preview,
    String? image,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$ImageDetail$paths<TRes>
    implements CopyWith$Fragment$ImageDetail$paths<TRes> {
  _CopyWithImpl$Fragment$ImageDetail$paths(this._instance, this._then);

  final Fragment$ImageDetail$paths _instance;

  final TRes Function(Fragment$ImageDetail$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? thumbnail = _undefined,
    Object? preview = _undefined,
    Object? image = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageDetail$paths(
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

class _CopyWithStubImpl$Fragment$ImageDetail$paths<TRes>
    implements CopyWith$Fragment$ImageDetail$paths<TRes> {
  _CopyWithStubImpl$Fragment$ImageDetail$paths(this._res);

  TRes _res;

  call({
    String? thumbnail,
    String? preview,
    String? image,
    String? $__typename,
  }) => _res;
}

class Fragment$ImageDetail$visual_files
    implements Fragment$ImageCard$visual_files {
  Fragment$ImageDetail$visual_files({required this.$__typename});

  factory Fragment$ImageDetail$visual_files.fromJson(
    Map<String, dynamic> json,
  ) {
    switch (json["__typename"] as String) {
      case "ImageFile":
        return Fragment$ImageDetail$visual_files$$ImageFile.fromJson(json);

      case "VideoFile":
        return Fragment$ImageDetail$visual_files$$VideoFile.fromJson(json);

      default:
        final l$$__typename = json['__typename'];
        return Fragment$ImageDetail$visual_files(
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
    if (other is! Fragment$ImageDetail$visual_files ||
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

extension UtilityExtension$Fragment$ImageDetail$visual_files
    on Fragment$ImageDetail$visual_files {
  CopyWith$Fragment$ImageDetail$visual_files<Fragment$ImageDetail$visual_files>
  get copyWith => CopyWith$Fragment$ImageDetail$visual_files(this, (i) => i);

  _T when<_T>({
    required _T Function(Fragment$ImageDetail$visual_files$$ImageFile)
    imageFile,
    required _T Function(Fragment$ImageDetail$visual_files$$VideoFile)
    videoFile,
    required _T Function() orElse,
  }) {
    switch ($__typename) {
      case "ImageFile":
        return imageFile(this as Fragment$ImageDetail$visual_files$$ImageFile);

      case "VideoFile":
        return videoFile(this as Fragment$ImageDetail$visual_files$$VideoFile);

      default:
        return orElse();
    }
  }

  _T maybeWhen<_T>({
    _T Function(Fragment$ImageDetail$visual_files$$ImageFile)? imageFile,
    _T Function(Fragment$ImageDetail$visual_files$$VideoFile)? videoFile,
    required _T Function() orElse,
  }) {
    switch ($__typename) {
      case "ImageFile":
        if (imageFile != null) {
          return imageFile(
            this as Fragment$ImageDetail$visual_files$$ImageFile,
          );
        } else {
          return orElse();
        }

      case "VideoFile":
        if (videoFile != null) {
          return videoFile(
            this as Fragment$ImageDetail$visual_files$$VideoFile,
          );
        } else {
          return orElse();
        }

      default:
        return orElse();
    }
  }
}

abstract class CopyWith$Fragment$ImageDetail$visual_files<TRes> {
  factory CopyWith$Fragment$ImageDetail$visual_files(
    Fragment$ImageDetail$visual_files instance,
    TRes Function(Fragment$ImageDetail$visual_files) then,
  ) = _CopyWithImpl$Fragment$ImageDetail$visual_files;

  factory CopyWith$Fragment$ImageDetail$visual_files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageDetail$visual_files;

  TRes call({String? $__typename});
}

class _CopyWithImpl$Fragment$ImageDetail$visual_files<TRes>
    implements CopyWith$Fragment$ImageDetail$visual_files<TRes> {
  _CopyWithImpl$Fragment$ImageDetail$visual_files(this._instance, this._then);

  final Fragment$ImageDetail$visual_files _instance;

  final TRes Function(Fragment$ImageDetail$visual_files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? $__typename = _undefined}) => _then(
    Fragment$ImageDetail$visual_files(
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ImageDetail$visual_files<TRes>
    implements CopyWith$Fragment$ImageDetail$visual_files<TRes> {
  _CopyWithStubImpl$Fragment$ImageDetail$visual_files(this._res);

  TRes _res;

  call({String? $__typename}) => _res;
}

class Fragment$ImageDetail$visual_files$$ImageFile
    implements
        Fragment$ImageCard$visual_files$$ImageFile,
        Fragment$ImageFileFields,
        Fragment$ImageDetail$visual_files {
  Fragment$ImageDetail$visual_files$$ImageFile({
    required this.id,
    required this.basename,
    required this.width,
    required this.height,
    this.$__typename = 'ImageFile',
    required this.path,
    required this.format,
    required this.size,
    required this.mod_time,
    required this.fingerprints,
    required this.parent_folder,
  });

  factory Fragment$ImageDetail$visual_files$$ImageFile.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$basename = json['basename'];
    final l$width = json['width'];
    final l$height = json['height'];
    final l$$__typename = json['__typename'];
    final l$path = json['path'];
    final l$format = json['format'];
    final l$size = json['size'];
    final l$mod_time = json['mod_time'];
    final l$fingerprints = json['fingerprints'];
    final l$parent_folder = json['parent_folder'];
    return Fragment$ImageDetail$visual_files$$ImageFile(
      id: (l$id as String),
      basename: (l$basename as String),
      width: (l$width as int),
      height: (l$height as int),
      $__typename: (l$$__typename as String),
      path: (l$path as String),
      format: (l$format as String),
      size: int64FromJson(l$size),
      mod_time: timeFromJson(l$mod_time),
      fingerprints: (l$fingerprints as List<dynamic>)
          .map(
            (e) =>
                Fragment$ImageDetail$visual_files$$ImageFile$fingerprints.fromJson(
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

  final int width;

  final int height;

  final String $__typename;

  final String path;

  final String format;

  final int size;

  final DateTime mod_time;

  final List<Fragment$ImageDetail$visual_files$$ImageFile$fingerprints>
  fingerprints;

  final Fragment$FolderFields parent_folder;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$width = width;
    _resultData['width'] = l$width;
    final l$height = height;
    _resultData['height'] = l$height;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$path = path;
    _resultData['path'] = l$path;
    final l$format = format;
    _resultData['format'] = l$format;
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
    final l$width = width;
    final l$height = height;
    final l$$__typename = $__typename;
    final l$path = path;
    final l$format = format;
    final l$size = size;
    final l$mod_time = mod_time;
    final l$fingerprints = fingerprints;
    final l$parent_folder = parent_folder;
    return Object.hashAll([
      l$id,
      l$basename,
      l$width,
      l$height,
      l$$__typename,
      l$path,
      l$format,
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
    if (other is! Fragment$ImageDetail$visual_files$$ImageFile ||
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

extension UtilityExtension$Fragment$ImageDetail$visual_files$$ImageFile
    on Fragment$ImageDetail$visual_files$$ImageFile {
  CopyWith$Fragment$ImageDetail$visual_files$$ImageFile<
    Fragment$ImageDetail$visual_files$$ImageFile
  >
  get copyWith =>
      CopyWith$Fragment$ImageDetail$visual_files$$ImageFile(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageDetail$visual_files$$ImageFile<TRes> {
  factory CopyWith$Fragment$ImageDetail$visual_files$$ImageFile(
    Fragment$ImageDetail$visual_files$$ImageFile instance,
    TRes Function(Fragment$ImageDetail$visual_files$$ImageFile) then,
  ) = _CopyWithImpl$Fragment$ImageDetail$visual_files$$ImageFile;

  factory CopyWith$Fragment$ImageDetail$visual_files$$ImageFile.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageDetail$visual_files$$ImageFile;

  TRes call({
    String? id,
    String? basename,
    int? width,
    int? height,
    String? $__typename,
    String? path,
    String? format,
    int? size,
    DateTime? mod_time,
    List<Fragment$ImageDetail$visual_files$$ImageFile$fingerprints>?
    fingerprints,
    Fragment$FolderFields? parent_folder,
  });
  TRes fingerprints(
    Iterable<Fragment$ImageDetail$visual_files$$ImageFile$fingerprints>
    Function(
      Iterable<
        CopyWith$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints<
          Fragment$ImageDetail$visual_files$$ImageFile$fingerprints
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$FolderFields<TRes> get parent_folder;
}

class _CopyWithImpl$Fragment$ImageDetail$visual_files$$ImageFile<TRes>
    implements CopyWith$Fragment$ImageDetail$visual_files$$ImageFile<TRes> {
  _CopyWithImpl$Fragment$ImageDetail$visual_files$$ImageFile(
    this._instance,
    this._then,
  );

  final Fragment$ImageDetail$visual_files$$ImageFile _instance;

  final TRes Function(Fragment$ImageDetail$visual_files$$ImageFile) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? basename = _undefined,
    Object? width = _undefined,
    Object? height = _undefined,
    Object? $__typename = _undefined,
    Object? path = _undefined,
    Object? format = _undefined,
    Object? size = _undefined,
    Object? mod_time = _undefined,
    Object? fingerprints = _undefined,
    Object? parent_folder = _undefined,
  }) => _then(
    Fragment$ImageDetail$visual_files$$ImageFile(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      width: width == _undefined || width == null
          ? _instance.width
          : (width as int),
      height: height == _undefined || height == null
          ? _instance.height
          : (height as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      format: format == _undefined || format == null
          ? _instance.format
          : (format as String),
      size: size == _undefined || size == null ? _instance.size : (size as int),
      mod_time: mod_time == _undefined || mod_time == null
          ? _instance.mod_time
          : (mod_time as DateTime),
      fingerprints: fingerprints == _undefined || fingerprints == null
          ? _instance.fingerprints
          : (fingerprints
                as List<
                  Fragment$ImageDetail$visual_files$$ImageFile$fingerprints
                >),
      parent_folder: parent_folder == _undefined || parent_folder == null
          ? _instance.parent_folder
          : (parent_folder as Fragment$FolderFields),
    ),
  );

  TRes fingerprints(
    Iterable<Fragment$ImageDetail$visual_files$$ImageFile$fingerprints>
    Function(
      Iterable<
        CopyWith$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints<
          Fragment$ImageDetail$visual_files$$ImageFile$fingerprints
        >
      >,
    )
    _fn,
  ) => call(
    fingerprints: _fn(
      _instance.fingerprints.map(
        (e) =>
            CopyWith$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints(
              e,
              (i) => i,
            ),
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

class _CopyWithStubImpl$Fragment$ImageDetail$visual_files$$ImageFile<TRes>
    implements CopyWith$Fragment$ImageDetail$visual_files$$ImageFile<TRes> {
  _CopyWithStubImpl$Fragment$ImageDetail$visual_files$$ImageFile(this._res);

  TRes _res;

  call({
    String? id,
    String? basename,
    int? width,
    int? height,
    String? $__typename,
    String? path,
    String? format,
    int? size,
    DateTime? mod_time,
    List<Fragment$ImageDetail$visual_files$$ImageFile$fingerprints>?
    fingerprints,
    Fragment$FolderFields? parent_folder,
  }) => _res;

  fingerprints(_fn) => _res;

  CopyWith$Fragment$FolderFields<TRes> get parent_folder =>
      CopyWith$Fragment$FolderFields.stub(_res);
}

class Fragment$ImageDetail$visual_files$$VideoFile
    implements
        Fragment$ImageCard$visual_files$$VideoFile,
        Fragment$VideoFileFields,
        Fragment$ImageDetail$visual_files {
  Fragment$ImageDetail$visual_files$$VideoFile({
    required this.id,
    required this.basename,
    required this.width,
    required this.height,
    required this.duration,
    this.$__typename = 'VideoFile',
    required this.path,
    required this.format,
    required this.video_codec,
    required this.audio_codec,
    required this.frame_rate,
    required this.bit_rate,
    required this.size,
    required this.mod_time,
    required this.fingerprints,
    required this.parent_folder,
  });

  factory Fragment$ImageDetail$visual_files$$VideoFile.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$basename = json['basename'];
    final l$width = json['width'];
    final l$height = json['height'];
    final l$duration = json['duration'];
    final l$$__typename = json['__typename'];
    final l$path = json['path'];
    final l$format = json['format'];
    final l$video_codec = json['video_codec'];
    final l$audio_codec = json['audio_codec'];
    final l$frame_rate = json['frame_rate'];
    final l$bit_rate = json['bit_rate'];
    final l$size = json['size'];
    final l$mod_time = json['mod_time'];
    final l$fingerprints = json['fingerprints'];
    final l$parent_folder = json['parent_folder'];
    return Fragment$ImageDetail$visual_files$$VideoFile(
      id: (l$id as String),
      basename: (l$basename as String),
      width: (l$width as int),
      height: (l$height as int),
      duration: (l$duration as num).toDouble(),
      $__typename: (l$$__typename as String),
      path: (l$path as String),
      format: (l$format as String),
      video_codec: (l$video_codec as String),
      audio_codec: (l$audio_codec as String),
      frame_rate: (l$frame_rate as num).toDouble(),
      bit_rate: (l$bit_rate as int),
      size: int64FromJson(l$size),
      mod_time: timeFromJson(l$mod_time),
      fingerprints: (l$fingerprints as List<dynamic>)
          .map(
            (e) =>
                Fragment$ImageDetail$visual_files$$VideoFile$fingerprints.fromJson(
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

  final int width;

  final int height;

  final double duration;

  final String $__typename;

  final String path;

  final String format;

  final String video_codec;

  final String audio_codec;

  final double frame_rate;

  final int bit_rate;

  final int size;

  final DateTime mod_time;

  final List<Fragment$ImageDetail$visual_files$$VideoFile$fingerprints>
  fingerprints;

  final Fragment$FolderFields parent_folder;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$width = width;
    _resultData['width'] = l$width;
    final l$height = height;
    _resultData['height'] = l$height;
    final l$duration = duration;
    _resultData['duration'] = l$duration;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$path = path;
    _resultData['path'] = l$path;
    final l$format = format;
    _resultData['format'] = l$format;
    final l$video_codec = video_codec;
    _resultData['video_codec'] = l$video_codec;
    final l$audio_codec = audio_codec;
    _resultData['audio_codec'] = l$audio_codec;
    final l$frame_rate = frame_rate;
    _resultData['frame_rate'] = l$frame_rate;
    final l$bit_rate = bit_rate;
    _resultData['bit_rate'] = l$bit_rate;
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
    final l$width = width;
    final l$height = height;
    final l$duration = duration;
    final l$$__typename = $__typename;
    final l$path = path;
    final l$format = format;
    final l$video_codec = video_codec;
    final l$audio_codec = audio_codec;
    final l$frame_rate = frame_rate;
    final l$bit_rate = bit_rate;
    final l$size = size;
    final l$mod_time = mod_time;
    final l$fingerprints = fingerprints;
    final l$parent_folder = parent_folder;
    return Object.hashAll([
      l$id,
      l$basename,
      l$width,
      l$height,
      l$duration,
      l$$__typename,
      l$path,
      l$format,
      l$video_codec,
      l$audio_codec,
      l$frame_rate,
      l$bit_rate,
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
    if (other is! Fragment$ImageDetail$visual_files$$VideoFile ||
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
    final l$video_codec = video_codec;
    final lOther$video_codec = other.video_codec;
    if (l$video_codec != lOther$video_codec) {
      return false;
    }
    final l$audio_codec = audio_codec;
    final lOther$audio_codec = other.audio_codec;
    if (l$audio_codec != lOther$audio_codec) {
      return false;
    }
    final l$frame_rate = frame_rate;
    final lOther$frame_rate = other.frame_rate;
    if (l$frame_rate != lOther$frame_rate) {
      return false;
    }
    final l$bit_rate = bit_rate;
    final lOther$bit_rate = other.bit_rate;
    if (l$bit_rate != lOther$bit_rate) {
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

extension UtilityExtension$Fragment$ImageDetail$visual_files$$VideoFile
    on Fragment$ImageDetail$visual_files$$VideoFile {
  CopyWith$Fragment$ImageDetail$visual_files$$VideoFile<
    Fragment$ImageDetail$visual_files$$VideoFile
  >
  get copyWith =>
      CopyWith$Fragment$ImageDetail$visual_files$$VideoFile(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageDetail$visual_files$$VideoFile<TRes> {
  factory CopyWith$Fragment$ImageDetail$visual_files$$VideoFile(
    Fragment$ImageDetail$visual_files$$VideoFile instance,
    TRes Function(Fragment$ImageDetail$visual_files$$VideoFile) then,
  ) = _CopyWithImpl$Fragment$ImageDetail$visual_files$$VideoFile;

  factory CopyWith$Fragment$ImageDetail$visual_files$$VideoFile.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageDetail$visual_files$$VideoFile;

  TRes call({
    String? id,
    String? basename,
    int? width,
    int? height,
    double? duration,
    String? $__typename,
    String? path,
    String? format,
    String? video_codec,
    String? audio_codec,
    double? frame_rate,
    int? bit_rate,
    int? size,
    DateTime? mod_time,
    List<Fragment$ImageDetail$visual_files$$VideoFile$fingerprints>?
    fingerprints,
    Fragment$FolderFields? parent_folder,
  });
  TRes fingerprints(
    Iterable<Fragment$ImageDetail$visual_files$$VideoFile$fingerprints>
    Function(
      Iterable<
        CopyWith$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints<
          Fragment$ImageDetail$visual_files$$VideoFile$fingerprints
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$FolderFields<TRes> get parent_folder;
}

class _CopyWithImpl$Fragment$ImageDetail$visual_files$$VideoFile<TRes>
    implements CopyWith$Fragment$ImageDetail$visual_files$$VideoFile<TRes> {
  _CopyWithImpl$Fragment$ImageDetail$visual_files$$VideoFile(
    this._instance,
    this._then,
  );

  final Fragment$ImageDetail$visual_files$$VideoFile _instance;

  final TRes Function(Fragment$ImageDetail$visual_files$$VideoFile) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? basename = _undefined,
    Object? width = _undefined,
    Object? height = _undefined,
    Object? duration = _undefined,
    Object? $__typename = _undefined,
    Object? path = _undefined,
    Object? format = _undefined,
    Object? video_codec = _undefined,
    Object? audio_codec = _undefined,
    Object? frame_rate = _undefined,
    Object? bit_rate = _undefined,
    Object? size = _undefined,
    Object? mod_time = _undefined,
    Object? fingerprints = _undefined,
    Object? parent_folder = _undefined,
  }) => _then(
    Fragment$ImageDetail$visual_files$$VideoFile(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      width: width == _undefined || width == null
          ? _instance.width
          : (width as int),
      height: height == _undefined || height == null
          ? _instance.height
          : (height as int),
      duration: duration == _undefined || duration == null
          ? _instance.duration
          : (duration as double),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      format: format == _undefined || format == null
          ? _instance.format
          : (format as String),
      video_codec: video_codec == _undefined || video_codec == null
          ? _instance.video_codec
          : (video_codec as String),
      audio_codec: audio_codec == _undefined || audio_codec == null
          ? _instance.audio_codec
          : (audio_codec as String),
      frame_rate: frame_rate == _undefined || frame_rate == null
          ? _instance.frame_rate
          : (frame_rate as double),
      bit_rate: bit_rate == _undefined || bit_rate == null
          ? _instance.bit_rate
          : (bit_rate as int),
      size: size == _undefined || size == null ? _instance.size : (size as int),
      mod_time: mod_time == _undefined || mod_time == null
          ? _instance.mod_time
          : (mod_time as DateTime),
      fingerprints: fingerprints == _undefined || fingerprints == null
          ? _instance.fingerprints
          : (fingerprints
                as List<
                  Fragment$ImageDetail$visual_files$$VideoFile$fingerprints
                >),
      parent_folder: parent_folder == _undefined || parent_folder == null
          ? _instance.parent_folder
          : (parent_folder as Fragment$FolderFields),
    ),
  );

  TRes fingerprints(
    Iterable<Fragment$ImageDetail$visual_files$$VideoFile$fingerprints>
    Function(
      Iterable<
        CopyWith$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints<
          Fragment$ImageDetail$visual_files$$VideoFile$fingerprints
        >
      >,
    )
    _fn,
  ) => call(
    fingerprints: _fn(
      _instance.fingerprints.map(
        (e) =>
            CopyWith$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints(
              e,
              (i) => i,
            ),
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

class _CopyWithStubImpl$Fragment$ImageDetail$visual_files$$VideoFile<TRes>
    implements CopyWith$Fragment$ImageDetail$visual_files$$VideoFile<TRes> {
  _CopyWithStubImpl$Fragment$ImageDetail$visual_files$$VideoFile(this._res);

  TRes _res;

  call({
    String? id,
    String? basename,
    int? width,
    int? height,
    double? duration,
    String? $__typename,
    String? path,
    String? format,
    String? video_codec,
    String? audio_codec,
    double? frame_rate,
    int? bit_rate,
    int? size,
    DateTime? mod_time,
    List<Fragment$ImageDetail$visual_files$$VideoFile$fingerprints>?
    fingerprints,
    Fragment$FolderFields? parent_folder,
  }) => _res;

  fingerprints(_fn) => _res;

  CopyWith$Fragment$FolderFields<TRes> get parent_folder =>
      CopyWith$Fragment$FolderFields.stub(_res);
}

class Fragment$ImageDetail$galleries
    implements Fragment$ImageCard$galleries, Fragment$GalleryRef {
  Fragment$ImageDetail$galleries({
    required this.id,
    this.title,
    this.$__typename = 'Gallery',
    required this.paths,
    required this.files,
    this.folder,
  });

  factory Fragment$ImageDetail$galleries.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$$__typename = json['__typename'];
    final l$paths = json['paths'];
    final l$files = json['files'];
    final l$folder = json['folder'];
    return Fragment$ImageDetail$galleries(
      id: (l$id as String),
      title: (l$title as String?),
      $__typename: (l$$__typename as String),
      paths: Fragment$ImageDetail$galleries$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$ImageDetail$galleries$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      folder: l$folder == null
          ? null
          : Fragment$ImageDetail$galleries$folder.fromJson(
              (l$folder as Map<String, dynamic>),
            ),
    );
  }

  final String id;

  final String? title;

  final String $__typename;

  final Fragment$ImageDetail$galleries$paths paths;

  final List<Fragment$ImageDetail$galleries$files> files;

  final Fragment$ImageDetail$galleries$folder? folder;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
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
    final l$title = title;
    final l$$__typename = $__typename;
    final l$paths = paths;
    final l$files = files;
    final l$folder = folder;
    return Object.hashAll([
      l$id,
      l$title,
      l$$__typename,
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
    if (other is! Fragment$ImageDetail$galleries ||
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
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

extension UtilityExtension$Fragment$ImageDetail$galleries
    on Fragment$ImageDetail$galleries {
  CopyWith$Fragment$ImageDetail$galleries<Fragment$ImageDetail$galleries>
  get copyWith => CopyWith$Fragment$ImageDetail$galleries(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageDetail$galleries<TRes> {
  factory CopyWith$Fragment$ImageDetail$galleries(
    Fragment$ImageDetail$galleries instance,
    TRes Function(Fragment$ImageDetail$galleries) then,
  ) = _CopyWithImpl$Fragment$ImageDetail$galleries;

  factory CopyWith$Fragment$ImageDetail$galleries.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageDetail$galleries;

  TRes call({
    String? id,
    String? title,
    String? $__typename,
    Fragment$ImageDetail$galleries$paths? paths,
    List<Fragment$ImageDetail$galleries$files>? files,
    Fragment$ImageDetail$galleries$folder? folder,
  });
  CopyWith$Fragment$ImageDetail$galleries$paths<TRes> get paths;
  TRes files(
    Iterable<Fragment$ImageDetail$galleries$files> Function(
      Iterable<
        CopyWith$Fragment$ImageDetail$galleries$files<
          Fragment$ImageDetail$galleries$files
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$ImageDetail$galleries$folder<TRes> get folder;
}

class _CopyWithImpl$Fragment$ImageDetail$galleries<TRes>
    implements CopyWith$Fragment$ImageDetail$galleries<TRes> {
  _CopyWithImpl$Fragment$ImageDetail$galleries(this._instance, this._then);

  final Fragment$ImageDetail$galleries _instance;

  final TRes Function(Fragment$ImageDetail$galleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? $__typename = _undefined,
    Object? paths = _undefined,
    Object? files = _undefined,
    Object? folder = _undefined,
  }) => _then(
    Fragment$ImageDetail$galleries(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$ImageDetail$galleries$paths),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$ImageDetail$galleries$files>),
      folder: folder == _undefined
          ? _instance.folder
          : (folder as Fragment$ImageDetail$galleries$folder?),
    ),
  );

  CopyWith$Fragment$ImageDetail$galleries$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$ImageDetail$galleries$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  TRes files(
    Iterable<Fragment$ImageDetail$galleries$files> Function(
      Iterable<
        CopyWith$Fragment$ImageDetail$galleries$files<
          Fragment$ImageDetail$galleries$files
        >
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$ImageDetail$galleries$files(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$ImageDetail$galleries$folder<TRes> get folder {
    final local$folder = _instance.folder;
    return local$folder == null
        ? CopyWith$Fragment$ImageDetail$galleries$folder.stub(_then(_instance))
        : CopyWith$Fragment$ImageDetail$galleries$folder(
            local$folder,
            (e) => call(folder: e),
          );
  }
}

class _CopyWithStubImpl$Fragment$ImageDetail$galleries<TRes>
    implements CopyWith$Fragment$ImageDetail$galleries<TRes> {
  _CopyWithStubImpl$Fragment$ImageDetail$galleries(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    String? $__typename,
    Fragment$ImageDetail$galleries$paths? paths,
    List<Fragment$ImageDetail$galleries$files>? files,
    Fragment$ImageDetail$galleries$folder? folder,
  }) => _res;

  CopyWith$Fragment$ImageDetail$galleries$paths<TRes> get paths =>
      CopyWith$Fragment$ImageDetail$galleries$paths.stub(_res);

  files(_fn) => _res;

  CopyWith$Fragment$ImageDetail$galleries$folder<TRes> get folder =>
      CopyWith$Fragment$ImageDetail$galleries$folder.stub(_res);
}

class Fragment$ImageDetail$performers
    implements Fragment$ImageCard$performers, Fragment$PerformerRef {
  Fragment$ImageDetail$performers({
    required this.id,
    required this.name,
    this.image_path,
    this.$__typename = 'Performer',
    this.disambiguation,
    this.gender,
    required this.favorite,
  });

  factory Fragment$ImageDetail$performers.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$image_path = json['image_path'];
    final l$$__typename = json['__typename'];
    final l$disambiguation = json['disambiguation'];
    final l$gender = json['gender'];
    final l$favorite = json['favorite'];
    return Fragment$ImageDetail$performers(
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
    if (other is! Fragment$ImageDetail$performers ||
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

extension UtilityExtension$Fragment$ImageDetail$performers
    on Fragment$ImageDetail$performers {
  CopyWith$Fragment$ImageDetail$performers<Fragment$ImageDetail$performers>
  get copyWith => CopyWith$Fragment$ImageDetail$performers(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageDetail$performers<TRes> {
  factory CopyWith$Fragment$ImageDetail$performers(
    Fragment$ImageDetail$performers instance,
    TRes Function(Fragment$ImageDetail$performers) then,
  ) = _CopyWithImpl$Fragment$ImageDetail$performers;

  factory CopyWith$Fragment$ImageDetail$performers.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageDetail$performers;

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

class _CopyWithImpl$Fragment$ImageDetail$performers<TRes>
    implements CopyWith$Fragment$ImageDetail$performers<TRes> {
  _CopyWithImpl$Fragment$ImageDetail$performers(this._instance, this._then);

  final Fragment$ImageDetail$performers _instance;

  final TRes Function(Fragment$ImageDetail$performers) _then;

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
    Fragment$ImageDetail$performers(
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

class _CopyWithStubImpl$Fragment$ImageDetail$performers<TRes>
    implements CopyWith$Fragment$ImageDetail$performers<TRes> {
  _CopyWithStubImpl$Fragment$ImageDetail$performers(this._res);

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

class Fragment$ImageDetail$tags
    implements Fragment$ImageCard$tags, Fragment$TagRef {
  Fragment$ImageDetail$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
    this.image_path,
  });

  factory Fragment$ImageDetail$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    final l$image_path = json['image_path'];
    return Fragment$ImageDetail$tags(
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
    if (other is! Fragment$ImageDetail$tags ||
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

extension UtilityExtension$Fragment$ImageDetail$tags
    on Fragment$ImageDetail$tags {
  CopyWith$Fragment$ImageDetail$tags<Fragment$ImageDetail$tags> get copyWith =>
      CopyWith$Fragment$ImageDetail$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageDetail$tags<TRes> {
  factory CopyWith$Fragment$ImageDetail$tags(
    Fragment$ImageDetail$tags instance,
    TRes Function(Fragment$ImageDetail$tags) then,
  ) = _CopyWithImpl$Fragment$ImageDetail$tags;

  factory CopyWith$Fragment$ImageDetail$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageDetail$tags;

  TRes call({
    String? id,
    String? name,
    String? $__typename,
    String? image_path,
  });
}

class _CopyWithImpl$Fragment$ImageDetail$tags<TRes>
    implements CopyWith$Fragment$ImageDetail$tags<TRes> {
  _CopyWithImpl$Fragment$ImageDetail$tags(this._instance, this._then);

  final Fragment$ImageDetail$tags _instance;

  final TRes Function(Fragment$ImageDetail$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
    Object? image_path = _undefined,
  }) => _then(
    Fragment$ImageDetail$tags(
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

class _CopyWithStubImpl$Fragment$ImageDetail$tags<TRes>
    implements CopyWith$Fragment$ImageDetail$tags<TRes> {
  _CopyWithStubImpl$Fragment$ImageDetail$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename, String? image_path}) =>
      _res;
}

class Fragment$ImageDetail$visual_files$$ImageFile$fingerprints
    implements Fragment$ImageFileFields$fingerprints {
  Fragment$ImageDetail$visual_files$$ImageFile$fingerprints({
    required this.type,
    required this.value,
    this.$__typename = 'Fingerprint',
  });

  factory Fragment$ImageDetail$visual_files$$ImageFile$fingerprints.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$type = json['type'];
    final l$value = json['value'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageDetail$visual_files$$ImageFile$fingerprints(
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
    if (other is! Fragment$ImageDetail$visual_files$$ImageFile$fingerprints ||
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

extension UtilityExtension$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints
    on Fragment$ImageDetail$visual_files$$ImageFile$fingerprints {
  CopyWith$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints<
    Fragment$ImageDetail$visual_files$$ImageFile$fingerprints
  >
  get copyWith =>
      CopyWith$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints<
  TRes
> {
  factory CopyWith$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints(
    Fragment$ImageDetail$visual_files$$ImageFile$fingerprints instance,
    TRes Function(Fragment$ImageDetail$visual_files$$ImageFile$fingerprints)
    then,
  ) = _CopyWithImpl$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints;

  factory CopyWith$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints.stub(
    TRes res,
  ) = _CopyWithStubImpl$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints;

  TRes call({String? type, String? value, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints<
  TRes
>
    implements
        CopyWith$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints<
          TRes
        > {
  _CopyWithImpl$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints(
    this._instance,
    this._then,
  );

  final Fragment$ImageDetail$visual_files$$ImageFile$fingerprints _instance;

  final TRes Function(Fragment$ImageDetail$visual_files$$ImageFile$fingerprints)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? type = _undefined,
    Object? value = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageDetail$visual_files$$ImageFile$fingerprints(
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

class _CopyWithStubImpl$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints<
  TRes
>
    implements
        CopyWith$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints<
          TRes
        > {
  _CopyWithStubImpl$Fragment$ImageDetail$visual_files$$ImageFile$fingerprints(
    this._res,
  );

  TRes _res;

  call({String? type, String? value, String? $__typename}) => _res;
}

class Fragment$ImageDetail$visual_files$$VideoFile$fingerprints
    implements Fragment$VideoFileFields$fingerprints {
  Fragment$ImageDetail$visual_files$$VideoFile$fingerprints({
    required this.type,
    required this.value,
    this.$__typename = 'Fingerprint',
  });

  factory Fragment$ImageDetail$visual_files$$VideoFile$fingerprints.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$type = json['type'];
    final l$value = json['value'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageDetail$visual_files$$VideoFile$fingerprints(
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
    if (other is! Fragment$ImageDetail$visual_files$$VideoFile$fingerprints ||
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

extension UtilityExtension$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints
    on Fragment$ImageDetail$visual_files$$VideoFile$fingerprints {
  CopyWith$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints<
    Fragment$ImageDetail$visual_files$$VideoFile$fingerprints
  >
  get copyWith =>
      CopyWith$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints<
  TRes
> {
  factory CopyWith$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints(
    Fragment$ImageDetail$visual_files$$VideoFile$fingerprints instance,
    TRes Function(Fragment$ImageDetail$visual_files$$VideoFile$fingerprints)
    then,
  ) = _CopyWithImpl$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints;

  factory CopyWith$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints.stub(
    TRes res,
  ) = _CopyWithStubImpl$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints;

  TRes call({String? type, String? value, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints<
  TRes
>
    implements
        CopyWith$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints<
          TRes
        > {
  _CopyWithImpl$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints(
    this._instance,
    this._then,
  );

  final Fragment$ImageDetail$visual_files$$VideoFile$fingerprints _instance;

  final TRes Function(Fragment$ImageDetail$visual_files$$VideoFile$fingerprints)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? type = _undefined,
    Object? value = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageDetail$visual_files$$VideoFile$fingerprints(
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

class _CopyWithStubImpl$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints<
  TRes
>
    implements
        CopyWith$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints<
          TRes
        > {
  _CopyWithStubImpl$Fragment$ImageDetail$visual_files$$VideoFile$fingerprints(
    this._res,
  );

  TRes _res;

  call({String? type, String? value, String? $__typename}) => _res;
}

class Fragment$ImageDetail$galleries$paths
    implements Fragment$GalleryRef$paths {
  Fragment$ImageDetail$galleries$paths({
    required this.cover,
    this.$__typename = 'GalleryPathsType',
  });

  factory Fragment$ImageDetail$galleries$paths.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$cover = json['cover'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageDetail$galleries$paths(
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
    if (other is! Fragment$ImageDetail$galleries$paths ||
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

extension UtilityExtension$Fragment$ImageDetail$galleries$paths
    on Fragment$ImageDetail$galleries$paths {
  CopyWith$Fragment$ImageDetail$galleries$paths<
    Fragment$ImageDetail$galleries$paths
  >
  get copyWith => CopyWith$Fragment$ImageDetail$galleries$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageDetail$galleries$paths<TRes> {
  factory CopyWith$Fragment$ImageDetail$galleries$paths(
    Fragment$ImageDetail$galleries$paths instance,
    TRes Function(Fragment$ImageDetail$galleries$paths) then,
  ) = _CopyWithImpl$Fragment$ImageDetail$galleries$paths;

  factory CopyWith$Fragment$ImageDetail$galleries$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageDetail$galleries$paths;

  TRes call({String? cover, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageDetail$galleries$paths<TRes>
    implements CopyWith$Fragment$ImageDetail$galleries$paths<TRes> {
  _CopyWithImpl$Fragment$ImageDetail$galleries$paths(
    this._instance,
    this._then,
  );

  final Fragment$ImageDetail$galleries$paths _instance;

  final TRes Function(Fragment$ImageDetail$galleries$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? cover = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$ImageDetail$galleries$paths(
          cover: cover == _undefined || cover == null
              ? _instance.cover
              : (cover as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$ImageDetail$galleries$paths<TRes>
    implements CopyWith$Fragment$ImageDetail$galleries$paths<TRes> {
  _CopyWithStubImpl$Fragment$ImageDetail$galleries$paths(this._res);

  TRes _res;

  call({String? cover, String? $__typename}) => _res;
}

class Fragment$ImageDetail$galleries$files
    implements Fragment$GalleryRef$files {
  Fragment$ImageDetail$galleries$files({
    required this.basename,
    this.$__typename = 'GalleryFile',
  });

  factory Fragment$ImageDetail$galleries$files.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$basename = json['basename'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageDetail$galleries$files(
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
    if (other is! Fragment$ImageDetail$galleries$files ||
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

extension UtilityExtension$Fragment$ImageDetail$galleries$files
    on Fragment$ImageDetail$galleries$files {
  CopyWith$Fragment$ImageDetail$galleries$files<
    Fragment$ImageDetail$galleries$files
  >
  get copyWith => CopyWith$Fragment$ImageDetail$galleries$files(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageDetail$galleries$files<TRes> {
  factory CopyWith$Fragment$ImageDetail$galleries$files(
    Fragment$ImageDetail$galleries$files instance,
    TRes Function(Fragment$ImageDetail$galleries$files) then,
  ) = _CopyWithImpl$Fragment$ImageDetail$galleries$files;

  factory CopyWith$Fragment$ImageDetail$galleries$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageDetail$galleries$files;

  TRes call({String? basename, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageDetail$galleries$files<TRes>
    implements CopyWith$Fragment$ImageDetail$galleries$files<TRes> {
  _CopyWithImpl$Fragment$ImageDetail$galleries$files(
    this._instance,
    this._then,
  );

  final Fragment$ImageDetail$galleries$files _instance;

  final TRes Function(Fragment$ImageDetail$galleries$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? basename = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageDetail$galleries$files(
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ImageDetail$galleries$files<TRes>
    implements CopyWith$Fragment$ImageDetail$galleries$files<TRes> {
  _CopyWithStubImpl$Fragment$ImageDetail$galleries$files(this._res);

  TRes _res;

  call({String? basename, String? $__typename}) => _res;
}

class Fragment$ImageDetail$galleries$folder
    implements Fragment$GalleryRef$folder {
  Fragment$ImageDetail$galleries$folder({
    required this.path,
    this.$__typename = 'Folder',
  });

  factory Fragment$ImageDetail$galleries$folder.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageDetail$galleries$folder(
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
    if (other is! Fragment$ImageDetail$galleries$folder ||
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

extension UtilityExtension$Fragment$ImageDetail$galleries$folder
    on Fragment$ImageDetail$galleries$folder {
  CopyWith$Fragment$ImageDetail$galleries$folder<
    Fragment$ImageDetail$galleries$folder
  >
  get copyWith =>
      CopyWith$Fragment$ImageDetail$galleries$folder(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageDetail$galleries$folder<TRes> {
  factory CopyWith$Fragment$ImageDetail$galleries$folder(
    Fragment$ImageDetail$galleries$folder instance,
    TRes Function(Fragment$ImageDetail$galleries$folder) then,
  ) = _CopyWithImpl$Fragment$ImageDetail$galleries$folder;

  factory CopyWith$Fragment$ImageDetail$galleries$folder.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageDetail$galleries$folder;

  TRes call({String? path, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageDetail$galleries$folder<TRes>
    implements CopyWith$Fragment$ImageDetail$galleries$folder<TRes> {
  _CopyWithImpl$Fragment$ImageDetail$galleries$folder(
    this._instance,
    this._then,
  );

  final Fragment$ImageDetail$galleries$folder _instance;

  final TRes Function(Fragment$ImageDetail$galleries$folder) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$ImageDetail$galleries$folder(
          path: path == _undefined || path == null
              ? _instance.path
              : (path as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$ImageDetail$galleries$folder<TRes>
    implements CopyWith$Fragment$ImageDetail$galleries$folder<TRes> {
  _CopyWithStubImpl$Fragment$ImageDetail$galleries$folder(this._res);

  TRes _res;

  call({String? path, String? $__typename}) => _res;
}

class Variables$Query$FindImagesCards {
  factory Variables$Query$FindImagesCards({
    Input$FindFilterType? filter,
    Input$ImageFilterType? image_filter,
    List<String>? ids,
  }) => Variables$Query$FindImagesCards._({
    if (filter != null) r'filter': filter,
    if (image_filter != null) r'image_filter': image_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$FindImagesCards._(this._$data);

  factory Variables$Query$FindImagesCards.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('image_filter')) {
      final l$image_filter = data['image_filter'];
      result$data['image_filter'] = l$image_filter == null
          ? null
          : Input$ImageFilterType.fromJson(
              (l$image_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$FindImagesCards._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$ImageFilterType? get image_filter =>
      (_$data['image_filter'] as Input$ImageFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('image_filter')) {
      final l$image_filter = image_filter;
      result$data['image_filter'] = l$image_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindImagesCards<Variables$Query$FindImagesCards>
  get copyWith => CopyWith$Variables$Query$FindImagesCards(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindImagesCards ||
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
    final l$image_filter = image_filter;
    final lOther$image_filter = other.image_filter;
    if (_$data.containsKey('image_filter') !=
        other._$data.containsKey('image_filter')) {
      return false;
    }
    if (l$image_filter != lOther$image_filter) {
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
    final l$image_filter = image_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('image_filter') ? l$image_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindImagesCards<TRes> {
  factory CopyWith$Variables$Query$FindImagesCards(
    Variables$Query$FindImagesCards instance,
    TRes Function(Variables$Query$FindImagesCards) then,
  ) = _CopyWithImpl$Variables$Query$FindImagesCards;

  factory CopyWith$Variables$Query$FindImagesCards.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindImagesCards;

  TRes call({
    Input$FindFilterType? filter,
    Input$ImageFilterType? image_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$FindImagesCards<TRes>
    implements CopyWith$Variables$Query$FindImagesCards<TRes> {
  _CopyWithImpl$Variables$Query$FindImagesCards(this._instance, this._then);

  final Variables$Query$FindImagesCards _instance;

  final TRes Function(Variables$Query$FindImagesCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? image_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$FindImagesCards._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (image_filter != _undefined)
        'image_filter': (image_filter as Input$ImageFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindImagesCards<TRes>
    implements CopyWith$Variables$Query$FindImagesCards<TRes> {
  _CopyWithStubImpl$Variables$Query$FindImagesCards(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$ImageFilterType? image_filter,
    List<String>? ids,
  }) => _res;
}

class Query$FindImagesCards {
  Query$FindImagesCards({required this.findImages, this.$__typename = 'Query'});

  factory Query$FindImagesCards.fromJson(Map<String, dynamic> json) {
    final l$findImages = json['findImages'];
    final l$$__typename = json['__typename'];
    return Query$FindImagesCards(
      findImages: Query$FindImagesCards$findImages.fromJson(
        (l$findImages as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindImagesCards$findImages findImages;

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
    if (other is! Query$FindImagesCards || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$FindImagesCards on Query$FindImagesCards {
  CopyWith$Query$FindImagesCards<Query$FindImagesCards> get copyWith =>
      CopyWith$Query$FindImagesCards(this, (i) => i);
}

abstract class CopyWith$Query$FindImagesCards<TRes> {
  factory CopyWith$Query$FindImagesCards(
    Query$FindImagesCards instance,
    TRes Function(Query$FindImagesCards) then,
  ) = _CopyWithImpl$Query$FindImagesCards;

  factory CopyWith$Query$FindImagesCards.stub(TRes res) =
      _CopyWithStubImpl$Query$FindImagesCards;

  TRes call({
    Query$FindImagesCards$findImages? findImages,
    String? $__typename,
  });
  CopyWith$Query$FindImagesCards$findImages<TRes> get findImages;
}

class _CopyWithImpl$Query$FindImagesCards<TRes>
    implements CopyWith$Query$FindImagesCards<TRes> {
  _CopyWithImpl$Query$FindImagesCards(this._instance, this._then);

  final Query$FindImagesCards _instance;

  final TRes Function(Query$FindImagesCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findImages = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindImagesCards(
      findImages: findImages == _undefined || findImages == null
          ? _instance.findImages
          : (findImages as Query$FindImagesCards$findImages),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindImagesCards$findImages<TRes> get findImages {
    final local$findImages = _instance.findImages;
    return CopyWith$Query$FindImagesCards$findImages(
      local$findImages,
      (e) => call(findImages: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindImagesCards<TRes>
    implements CopyWith$Query$FindImagesCards<TRes> {
  _CopyWithStubImpl$Query$FindImagesCards(this._res);

  TRes _res;

  call({Query$FindImagesCards$findImages? findImages, String? $__typename}) =>
      _res;

  CopyWith$Query$FindImagesCards$findImages<TRes> get findImages =>
      CopyWith$Query$FindImagesCards$findImages.stub(_res);
}

const documentNodeQueryFindImagesCards = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindImagesCards'),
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
          variable: VariableNode(name: NameNode(value: 'image_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'ImageFilterType'),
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
            name: NameNode(value: 'findImages'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'image_filter'),
                value: VariableNode(name: NameNode(value: 'image_filter')),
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
                  name: NameNode(value: 'images'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'ImageCard'),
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
    fragmentDefinitionImageCard,
    fragmentDefinitionStudioRef,
  ],
);
Query$FindImagesCards _parserFn$Query$FindImagesCards(
  Map<String, dynamic> data,
) => Query$FindImagesCards.fromJson(data);
typedef OnQueryComplete$Query$FindImagesCards = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindImagesCards?,
);

class Options$Query$FindImagesCards
    extends graphql.QueryOptions<Query$FindImagesCards> {
  Options$Query$FindImagesCards({
    String? operationName,
    Variables$Query$FindImagesCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindImagesCards? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindImagesCards? onComplete,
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
                 data == null ? null : _parserFn$Query$FindImagesCards(data),
               ),
         onError: onError,
         document: documentNodeQueryFindImagesCards,
         parserFn: _parserFn$Query$FindImagesCards,
       );

  final OnQueryComplete$Query$FindImagesCards? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindImagesCards
    extends graphql.WatchQueryOptions<Query$FindImagesCards> {
  WatchOptions$Query$FindImagesCards({
    String? operationName,
    Variables$Query$FindImagesCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindImagesCards? typedOptimisticResult,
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
         document: documentNodeQueryFindImagesCards,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindImagesCards,
       );
}

class FetchMoreOptions$Query$FindImagesCards extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindImagesCards({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindImagesCards? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindImagesCards,
       );
}

extension ClientExtension$Query$FindImagesCards on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindImagesCards>> query$FindImagesCards([
    Options$Query$FindImagesCards? options,
  ]) async => await this.query(options ?? Options$Query$FindImagesCards());

  graphql.ObservableQuery<Query$FindImagesCards> watchQuery$FindImagesCards([
    WatchOptions$Query$FindImagesCards? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindImagesCards());

  void writeQuery$FindImagesCards({
    required Query$FindImagesCards data,
    Variables$Query$FindImagesCards? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindImagesCards),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindImagesCards? readQuery$FindImagesCards({
    Variables$Query$FindImagesCards? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindImagesCards,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindImagesCards.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindImagesCards>
useQuery$FindImagesCards([Options$Query$FindImagesCards? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FindImagesCards());
graphql.ObservableQuery<Query$FindImagesCards> useWatchQuery$FindImagesCards([
  WatchOptions$Query$FindImagesCards? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindImagesCards(),
);

class Query$FindImagesCards$Widget
    extends graphql_flutter.Query<Query$FindImagesCards> {
  Query$FindImagesCards$Widget({
    widgets.Key? key,
    Options$Query$FindImagesCards? options,
    required graphql_flutter.QueryBuilder<Query$FindImagesCards> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindImagesCards(),
         builder: builder,
       );
}

class Query$FindImagesCards$findImages {
  Query$FindImagesCards$findImages({
    required this.images,
    this.$__typename = 'FindImagesResultType',
  });

  factory Query$FindImagesCards$findImages.fromJson(Map<String, dynamic> json) {
    final l$images = json['images'];
    final l$$__typename = json['__typename'];
    return Query$FindImagesCards$findImages(
      images: (l$images as List<dynamic>)
          .map((e) => Fragment$ImageCard.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$ImageCard> images;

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
    if (other is! Query$FindImagesCards$findImages ||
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

extension UtilityExtension$Query$FindImagesCards$findImages
    on Query$FindImagesCards$findImages {
  CopyWith$Query$FindImagesCards$findImages<Query$FindImagesCards$findImages>
  get copyWith => CopyWith$Query$FindImagesCards$findImages(this, (i) => i);
}

abstract class CopyWith$Query$FindImagesCards$findImages<TRes> {
  factory CopyWith$Query$FindImagesCards$findImages(
    Query$FindImagesCards$findImages instance,
    TRes Function(Query$FindImagesCards$findImages) then,
  ) = _CopyWithImpl$Query$FindImagesCards$findImages;

  factory CopyWith$Query$FindImagesCards$findImages.stub(TRes res) =
      _CopyWithStubImpl$Query$FindImagesCards$findImages;

  TRes call({List<Fragment$ImageCard>? images, String? $__typename});
  TRes images(
    Iterable<Fragment$ImageCard> Function(
      Iterable<CopyWith$Fragment$ImageCard<Fragment$ImageCard>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindImagesCards$findImages<TRes>
    implements CopyWith$Query$FindImagesCards$findImages<TRes> {
  _CopyWithImpl$Query$FindImagesCards$findImages(this._instance, this._then);

  final Query$FindImagesCards$findImages _instance;

  final TRes Function(Query$FindImagesCards$findImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? images = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindImagesCards$findImages(
          images: images == _undefined || images == null
              ? _instance.images
              : (images as List<Fragment$ImageCard>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes images(
    Iterable<Fragment$ImageCard> Function(
      Iterable<CopyWith$Fragment$ImageCard<Fragment$ImageCard>>,
    )
    _fn,
  ) => call(
    images: _fn(
      _instance.images.map((e) => CopyWith$Fragment$ImageCard(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindImagesCards$findImages<TRes>
    implements CopyWith$Query$FindImagesCards$findImages<TRes> {
  _CopyWithStubImpl$Query$FindImagesCards$findImages(this._res);

  TRes _res;

  call({List<Fragment$ImageCard>? images, String? $__typename}) => _res;

  images(_fn) => _res;
}

class Variables$Query$CountImages {
  factory Variables$Query$CountImages({
    Input$FindFilterType? filter,
    Input$ImageFilterType? image_filter,
    List<String>? ids,
  }) => Variables$Query$CountImages._({
    if (filter != null) r'filter': filter,
    if (image_filter != null) r'image_filter': image_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$CountImages._(this._$data);

  factory Variables$Query$CountImages.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('image_filter')) {
      final l$image_filter = data['image_filter'];
      result$data['image_filter'] = l$image_filter == null
          ? null
          : Input$ImageFilterType.fromJson(
              (l$image_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$CountImages._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$ImageFilterType? get image_filter =>
      (_$data['image_filter'] as Input$ImageFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('image_filter')) {
      final l$image_filter = image_filter;
      result$data['image_filter'] = l$image_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$CountImages<Variables$Query$CountImages>
  get copyWith => CopyWith$Variables$Query$CountImages(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$CountImages ||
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
    final l$image_filter = image_filter;
    final lOther$image_filter = other.image_filter;
    if (_$data.containsKey('image_filter') !=
        other._$data.containsKey('image_filter')) {
      return false;
    }
    if (l$image_filter != lOther$image_filter) {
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
    final l$image_filter = image_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('image_filter') ? l$image_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$CountImages<TRes> {
  factory CopyWith$Variables$Query$CountImages(
    Variables$Query$CountImages instance,
    TRes Function(Variables$Query$CountImages) then,
  ) = _CopyWithImpl$Variables$Query$CountImages;

  factory CopyWith$Variables$Query$CountImages.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$CountImages;

  TRes call({
    Input$FindFilterType? filter,
    Input$ImageFilterType? image_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$CountImages<TRes>
    implements CopyWith$Variables$Query$CountImages<TRes> {
  _CopyWithImpl$Variables$Query$CountImages(this._instance, this._then);

  final Variables$Query$CountImages _instance;

  final TRes Function(Variables$Query$CountImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? image_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$CountImages._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (image_filter != _undefined)
        'image_filter': (image_filter as Input$ImageFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$CountImages<TRes>
    implements CopyWith$Variables$Query$CountImages<TRes> {
  _CopyWithStubImpl$Variables$Query$CountImages(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$ImageFilterType? image_filter,
    List<String>? ids,
  }) => _res;
}

class Query$CountImages {
  Query$CountImages({required this.findImages, this.$__typename = 'Query'});

  factory Query$CountImages.fromJson(Map<String, dynamic> json) {
    final l$findImages = json['findImages'];
    final l$$__typename = json['__typename'];
    return Query$CountImages(
      findImages: Query$CountImages$findImages.fromJson(
        (l$findImages as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$CountImages$findImages findImages;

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
    if (other is! Query$CountImages || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$CountImages on Query$CountImages {
  CopyWith$Query$CountImages<Query$CountImages> get copyWith =>
      CopyWith$Query$CountImages(this, (i) => i);
}

abstract class CopyWith$Query$CountImages<TRes> {
  factory CopyWith$Query$CountImages(
    Query$CountImages instance,
    TRes Function(Query$CountImages) then,
  ) = _CopyWithImpl$Query$CountImages;

  factory CopyWith$Query$CountImages.stub(TRes res) =
      _CopyWithStubImpl$Query$CountImages;

  TRes call({Query$CountImages$findImages? findImages, String? $__typename});
  CopyWith$Query$CountImages$findImages<TRes> get findImages;
}

class _CopyWithImpl$Query$CountImages<TRes>
    implements CopyWith$Query$CountImages<TRes> {
  _CopyWithImpl$Query$CountImages(this._instance, this._then);

  final Query$CountImages _instance;

  final TRes Function(Query$CountImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findImages = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$CountImages(
      findImages: findImages == _undefined || findImages == null
          ? _instance.findImages
          : (findImages as Query$CountImages$findImages),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$CountImages$findImages<TRes> get findImages {
    final local$findImages = _instance.findImages;
    return CopyWith$Query$CountImages$findImages(
      local$findImages,
      (e) => call(findImages: e),
    );
  }
}

class _CopyWithStubImpl$Query$CountImages<TRes>
    implements CopyWith$Query$CountImages<TRes> {
  _CopyWithStubImpl$Query$CountImages(this._res);

  TRes _res;

  call({Query$CountImages$findImages? findImages, String? $__typename}) => _res;

  CopyWith$Query$CountImages$findImages<TRes> get findImages =>
      CopyWith$Query$CountImages$findImages.stub(_res);
}

const documentNodeQueryCountImages = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'CountImages'),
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
          variable: VariableNode(name: NameNode(value: 'image_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'ImageFilterType'),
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
            name: NameNode(value: 'findImages'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'image_filter'),
                value: VariableNode(name: NameNode(value: 'image_filter')),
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
Query$CountImages _parserFn$Query$CountImages(Map<String, dynamic> data) =>
    Query$CountImages.fromJson(data);
typedef OnQueryComplete$Query$CountImages = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$CountImages?,
);

class Options$Query$CountImages
    extends graphql.QueryOptions<Query$CountImages> {
  Options$Query$CountImages({
    String? operationName,
    Variables$Query$CountImages? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountImages? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$CountImages? onComplete,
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
                 data == null ? null : _parserFn$Query$CountImages(data),
               ),
         onError: onError,
         document: documentNodeQueryCountImages,
         parserFn: _parserFn$Query$CountImages,
       );

  final OnQueryComplete$Query$CountImages? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$CountImages
    extends graphql.WatchQueryOptions<Query$CountImages> {
  WatchOptions$Query$CountImages({
    String? operationName,
    Variables$Query$CountImages? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountImages? typedOptimisticResult,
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
         document: documentNodeQueryCountImages,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$CountImages,
       );
}

class FetchMoreOptions$Query$CountImages extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$CountImages({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$CountImages? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryCountImages,
       );
}

extension ClientExtension$Query$CountImages on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$CountImages>> query$CountImages([
    Options$Query$CountImages? options,
  ]) async => await this.query(options ?? Options$Query$CountImages());

  graphql.ObservableQuery<Query$CountImages> watchQuery$CountImages([
    WatchOptions$Query$CountImages? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$CountImages());

  void writeQuery$CountImages({
    required Query$CountImages data,
    Variables$Query$CountImages? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryCountImages),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$CountImages? readQuery$CountImages({
    Variables$Query$CountImages? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryCountImages),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$CountImages.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$CountImages> useQuery$CountImages([
  Options$Query$CountImages? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$CountImages());
graphql.ObservableQuery<Query$CountImages> useWatchQuery$CountImages([
  WatchOptions$Query$CountImages? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$CountImages());

class Query$CountImages$Widget
    extends graphql_flutter.Query<Query$CountImages> {
  Query$CountImages$Widget({
    widgets.Key? key,
    Options$Query$CountImages? options,
    required graphql_flutter.QueryBuilder<Query$CountImages> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$CountImages(),
         builder: builder,
       );
}

class Query$CountImages$findImages {
  Query$CountImages$findImages({
    required this.count,
    this.$__typename = 'FindImagesResultType',
  });

  factory Query$CountImages$findImages.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$CountImages$findImages(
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
    if (other is! Query$CountImages$findImages ||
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

extension UtilityExtension$Query$CountImages$findImages
    on Query$CountImages$findImages {
  CopyWith$Query$CountImages$findImages<Query$CountImages$findImages>
  get copyWith => CopyWith$Query$CountImages$findImages(this, (i) => i);
}

abstract class CopyWith$Query$CountImages$findImages<TRes> {
  factory CopyWith$Query$CountImages$findImages(
    Query$CountImages$findImages instance,
    TRes Function(Query$CountImages$findImages) then,
  ) = _CopyWithImpl$Query$CountImages$findImages;

  factory CopyWith$Query$CountImages$findImages.stub(TRes res) =
      _CopyWithStubImpl$Query$CountImages$findImages;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$CountImages$findImages<TRes>
    implements CopyWith$Query$CountImages$findImages<TRes> {
  _CopyWithImpl$Query$CountImages$findImages(this._instance, this._then);

  final Query$CountImages$findImages _instance;

  final TRes Function(Query$CountImages$findImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$CountImages$findImages(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$CountImages$findImages<TRes>
    implements CopyWith$Query$CountImages$findImages<TRes> {
  _CopyWithStubImpl$Query$CountImages$findImages(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Query$FindImageDetail {
  factory Variables$Query$FindImageDetail({required String id}) =>
      Variables$Query$FindImageDetail._({r'id': id});

  Variables$Query$FindImageDetail._(this._$data);

  factory Variables$Query$FindImageDetail.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$FindImageDetail._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$FindImageDetail<Variables$Query$FindImageDetail>
  get copyWith => CopyWith$Variables$Query$FindImageDetail(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindImageDetail ||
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

abstract class CopyWith$Variables$Query$FindImageDetail<TRes> {
  factory CopyWith$Variables$Query$FindImageDetail(
    Variables$Query$FindImageDetail instance,
    TRes Function(Variables$Query$FindImageDetail) then,
  ) = _CopyWithImpl$Variables$Query$FindImageDetail;

  factory CopyWith$Variables$Query$FindImageDetail.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindImageDetail;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$FindImageDetail<TRes>
    implements CopyWith$Variables$Query$FindImageDetail<TRes> {
  _CopyWithImpl$Variables$Query$FindImageDetail(this._instance, this._then);

  final Variables$Query$FindImageDetail _instance;

  final TRes Function(Variables$Query$FindImageDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$FindImageDetail._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindImageDetail<TRes>
    implements CopyWith$Variables$Query$FindImageDetail<TRes> {
  _CopyWithStubImpl$Variables$Query$FindImageDetail(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$FindImageDetail {
  Query$FindImageDetail({this.findImage, this.$__typename = 'Query'});

  factory Query$FindImageDetail.fromJson(Map<String, dynamic> json) {
    final l$findImage = json['findImage'];
    final l$$__typename = json['__typename'];
    return Query$FindImageDetail(
      findImage: l$findImage == null
          ? null
          : Fragment$ImageDetail.fromJson(
              (l$findImage as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$ImageDetail? findImage;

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
    if (other is! Query$FindImageDetail || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$FindImageDetail on Query$FindImageDetail {
  CopyWith$Query$FindImageDetail<Query$FindImageDetail> get copyWith =>
      CopyWith$Query$FindImageDetail(this, (i) => i);
}

abstract class CopyWith$Query$FindImageDetail<TRes> {
  factory CopyWith$Query$FindImageDetail(
    Query$FindImageDetail instance,
    TRes Function(Query$FindImageDetail) then,
  ) = _CopyWithImpl$Query$FindImageDetail;

  factory CopyWith$Query$FindImageDetail.stub(TRes res) =
      _CopyWithStubImpl$Query$FindImageDetail;

  TRes call({Fragment$ImageDetail? findImage, String? $__typename});
  CopyWith$Fragment$ImageDetail<TRes> get findImage;
}

class _CopyWithImpl$Query$FindImageDetail<TRes>
    implements CopyWith$Query$FindImageDetail<TRes> {
  _CopyWithImpl$Query$FindImageDetail(this._instance, this._then);

  final Query$FindImageDetail _instance;

  final TRes Function(Query$FindImageDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findImage = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindImageDetail(
      findImage: findImage == _undefined
          ? _instance.findImage
          : (findImage as Fragment$ImageDetail?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ImageDetail<TRes> get findImage {
    final local$findImage = _instance.findImage;
    return local$findImage == null
        ? CopyWith$Fragment$ImageDetail.stub(_then(_instance))
        : CopyWith$Fragment$ImageDetail(
            local$findImage,
            (e) => call(findImage: e),
          );
  }
}

class _CopyWithStubImpl$Query$FindImageDetail<TRes>
    implements CopyWith$Query$FindImageDetail<TRes> {
  _CopyWithStubImpl$Query$FindImageDetail(this._res);

  TRes _res;

  call({Fragment$ImageDetail? findImage, String? $__typename}) => _res;

  CopyWith$Fragment$ImageDetail<TRes> get findImage =>
      CopyWith$Fragment$ImageDetail.stub(_res);
}

const documentNodeQueryFindImageDetail = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindImageDetail'),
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
                  name: NameNode(value: 'ImageDetail'),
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
    fragmentDefinitionImageDetail,
    fragmentDefinitionImageCard,
    fragmentDefinitionStudioRef,
    fragmentDefinitionImageFileFields,
    fragmentDefinitionFolderFields,
    fragmentDefinitionVideoFileFields,
    fragmentDefinitionGalleryRef,
    fragmentDefinitionPerformerRef,
    fragmentDefinitionTagRef,
  ],
);
Query$FindImageDetail _parserFn$Query$FindImageDetail(
  Map<String, dynamic> data,
) => Query$FindImageDetail.fromJson(data);
typedef OnQueryComplete$Query$FindImageDetail = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindImageDetail?,
);

class Options$Query$FindImageDetail
    extends graphql.QueryOptions<Query$FindImageDetail> {
  Options$Query$FindImageDetail({
    String? operationName,
    required Variables$Query$FindImageDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindImageDetail? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindImageDetail? onComplete,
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
                 data == null ? null : _parserFn$Query$FindImageDetail(data),
               ),
         onError: onError,
         document: documentNodeQueryFindImageDetail,
         parserFn: _parserFn$Query$FindImageDetail,
       );

  final OnQueryComplete$Query$FindImageDetail? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindImageDetail
    extends graphql.WatchQueryOptions<Query$FindImageDetail> {
  WatchOptions$Query$FindImageDetail({
    String? operationName,
    required Variables$Query$FindImageDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindImageDetail? typedOptimisticResult,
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
         document: documentNodeQueryFindImageDetail,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindImageDetail,
       );
}

class FetchMoreOptions$Query$FindImageDetail extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindImageDetail({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FindImageDetail variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFindImageDetail,
       );
}

extension ClientExtension$Query$FindImageDetail on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindImageDetail>> query$FindImageDetail(
    Options$Query$FindImageDetail options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$FindImageDetail> watchQuery$FindImageDetail(
    WatchOptions$Query$FindImageDetail options,
  ) => this.watchQuery(options);

  void writeQuery$FindImageDetail({
    required Query$FindImageDetail data,
    required Variables$Query$FindImageDetail variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindImageDetail),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindImageDetail? readQuery$FindImageDetail({
    required Variables$Query$FindImageDetail variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindImageDetail,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindImageDetail.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindImageDetail> useQuery$FindImageDetail(
  Options$Query$FindImageDetail options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$FindImageDetail> useWatchQuery$FindImageDetail(
  WatchOptions$Query$FindImageDetail options,
) => graphql_flutter.useWatchQuery(options);

class Query$FindImageDetail$Widget
    extends graphql_flutter.Query<Query$FindImageDetail> {
  Query$FindImageDetail$Widget({
    widgets.Key? key,
    required Options$Query$FindImageDetail options,
    required graphql_flutter.QueryBuilder<Query$FindImageDetail> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Mutation$ImageUpdateRating {
  factory Variables$Mutation$ImageUpdateRating({
    required String id,
    int? rating100,
  }) => Variables$Mutation$ImageUpdateRating._({
    r'id': id,
    if (rating100 != null) r'rating100': rating100,
  });

  Variables$Mutation$ImageUpdateRating._(this._$data);

  factory Variables$Mutation$ImageUpdateRating.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    if (data.containsKey('rating100')) {
      final l$rating100 = data['rating100'];
      result$data['rating100'] = (l$rating100 as int?);
    }
    return Variables$Mutation$ImageUpdateRating._(result$data);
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

  CopyWith$Variables$Mutation$ImageUpdateRating<
    Variables$Mutation$ImageUpdateRating
  >
  get copyWith => CopyWith$Variables$Mutation$ImageUpdateRating(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$ImageUpdateRating ||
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

abstract class CopyWith$Variables$Mutation$ImageUpdateRating<TRes> {
  factory CopyWith$Variables$Mutation$ImageUpdateRating(
    Variables$Mutation$ImageUpdateRating instance,
    TRes Function(Variables$Mutation$ImageUpdateRating) then,
  ) = _CopyWithImpl$Variables$Mutation$ImageUpdateRating;

  factory CopyWith$Variables$Mutation$ImageUpdateRating.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$ImageUpdateRating;

  TRes call({String? id, int? rating100});
}

class _CopyWithImpl$Variables$Mutation$ImageUpdateRating<TRes>
    implements CopyWith$Variables$Mutation$ImageUpdateRating<TRes> {
  _CopyWithImpl$Variables$Mutation$ImageUpdateRating(
    this._instance,
    this._then,
  );

  final Variables$Mutation$ImageUpdateRating _instance;

  final TRes Function(Variables$Mutation$ImageUpdateRating) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? rating100 = _undefined}) => _then(
    Variables$Mutation$ImageUpdateRating._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
      if (rating100 != _undefined) 'rating100': (rating100 as int?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$ImageUpdateRating<TRes>
    implements CopyWith$Variables$Mutation$ImageUpdateRating<TRes> {
  _CopyWithStubImpl$Variables$Mutation$ImageUpdateRating(this._res);

  TRes _res;

  call({String? id, int? rating100}) => _res;
}

class Mutation$ImageUpdateRating {
  Mutation$ImageUpdateRating({this.imageUpdate, this.$__typename = 'Mutation'});

  factory Mutation$ImageUpdateRating.fromJson(Map<String, dynamic> json) {
    final l$imageUpdate = json['imageUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$ImageUpdateRating(
      imageUpdate: l$imageUpdate == null
          ? null
          : Mutation$ImageUpdateRating$imageUpdate.fromJson(
              (l$imageUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$ImageUpdateRating$imageUpdate? imageUpdate;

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
    if (other is! Mutation$ImageUpdateRating ||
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

extension UtilityExtension$Mutation$ImageUpdateRating
    on Mutation$ImageUpdateRating {
  CopyWith$Mutation$ImageUpdateRating<Mutation$ImageUpdateRating>
  get copyWith => CopyWith$Mutation$ImageUpdateRating(this, (i) => i);
}

abstract class CopyWith$Mutation$ImageUpdateRating<TRes> {
  factory CopyWith$Mutation$ImageUpdateRating(
    Mutation$ImageUpdateRating instance,
    TRes Function(Mutation$ImageUpdateRating) then,
  ) = _CopyWithImpl$Mutation$ImageUpdateRating;

  factory CopyWith$Mutation$ImageUpdateRating.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ImageUpdateRating;

  TRes call({
    Mutation$ImageUpdateRating$imageUpdate? imageUpdate,
    String? $__typename,
  });
  CopyWith$Mutation$ImageUpdateRating$imageUpdate<TRes> get imageUpdate;
}

class _CopyWithImpl$Mutation$ImageUpdateRating<TRes>
    implements CopyWith$Mutation$ImageUpdateRating<TRes> {
  _CopyWithImpl$Mutation$ImageUpdateRating(this._instance, this._then);

  final Mutation$ImageUpdateRating _instance;

  final TRes Function(Mutation$ImageUpdateRating) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? imageUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ImageUpdateRating(
      imageUpdate: imageUpdate == _undefined
          ? _instance.imageUpdate
          : (imageUpdate as Mutation$ImageUpdateRating$imageUpdate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$ImageUpdateRating$imageUpdate<TRes> get imageUpdate {
    final local$imageUpdate = _instance.imageUpdate;
    return local$imageUpdate == null
        ? CopyWith$Mutation$ImageUpdateRating$imageUpdate.stub(_then(_instance))
        : CopyWith$Mutation$ImageUpdateRating$imageUpdate(
            local$imageUpdate,
            (e) => call(imageUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$ImageUpdateRating<TRes>
    implements CopyWith$Mutation$ImageUpdateRating<TRes> {
  _CopyWithStubImpl$Mutation$ImageUpdateRating(this._res);

  TRes _res;

  call({
    Mutation$ImageUpdateRating$imageUpdate? imageUpdate,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$ImageUpdateRating$imageUpdate<TRes> get imageUpdate =>
      CopyWith$Mutation$ImageUpdateRating$imageUpdate.stub(_res);
}

const documentNodeMutationImageUpdateRating = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'ImageUpdateRating'),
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
            name: NameNode(value: 'imageUpdate'),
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
Mutation$ImageUpdateRating _parserFn$Mutation$ImageUpdateRating(
  Map<String, dynamic> data,
) => Mutation$ImageUpdateRating.fromJson(data);
typedef OnMutationCompleted$Mutation$ImageUpdateRating =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$ImageUpdateRating?);

class Options$Mutation$ImageUpdateRating
    extends graphql.MutationOptions<Mutation$ImageUpdateRating> {
  Options$Mutation$ImageUpdateRating({
    String? operationName,
    required Variables$Mutation$ImageUpdateRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageUpdateRating? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ImageUpdateRating? onCompleted,
    graphql.OnMutationUpdate<Mutation$ImageUpdateRating>? update,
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
                     : _parserFn$Mutation$ImageUpdateRating(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationImageUpdateRating,
         parserFn: _parserFn$Mutation$ImageUpdateRating,
       );

  final OnMutationCompleted$Mutation$ImageUpdateRating? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$ImageUpdateRating
    extends graphql.WatchQueryOptions<Mutation$ImageUpdateRating> {
  WatchOptions$Mutation$ImageUpdateRating({
    String? operationName,
    required Variables$Mutation$ImageUpdateRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageUpdateRating? typedOptimisticResult,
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
         document: documentNodeMutationImageUpdateRating,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$ImageUpdateRating,
       );
}

extension ClientExtension$Mutation$ImageUpdateRating on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$ImageUpdateRating>>
  mutate$ImageUpdateRating(Options$Mutation$ImageUpdateRating options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$ImageUpdateRating>
  watchMutation$ImageUpdateRating(
    WatchOptions$Mutation$ImageUpdateRating options,
  ) => this.watchMutation(options);
}

class Mutation$ImageUpdateRating$HookResult {
  Mutation$ImageUpdateRating$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$ImageUpdateRating runMutation;

  final graphql.QueryResult<Mutation$ImageUpdateRating> result;
}

Mutation$ImageUpdateRating$HookResult useMutation$ImageUpdateRating([
  WidgetOptions$Mutation$ImageUpdateRating? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$ImageUpdateRating(),
  );
  return Mutation$ImageUpdateRating$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$ImageUpdateRating>
useWatchMutation$ImageUpdateRating(
  WatchOptions$Mutation$ImageUpdateRating options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$ImageUpdateRating
    extends graphql.MutationOptions<Mutation$ImageUpdateRating> {
  WidgetOptions$Mutation$ImageUpdateRating({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageUpdateRating? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ImageUpdateRating? onCompleted,
    graphql.OnMutationUpdate<Mutation$ImageUpdateRating>? update,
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
                     : _parserFn$Mutation$ImageUpdateRating(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationImageUpdateRating,
         parserFn: _parserFn$Mutation$ImageUpdateRating,
       );

  final OnMutationCompleted$Mutation$ImageUpdateRating? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$ImageUpdateRating =
    graphql.MultiSourceResult<Mutation$ImageUpdateRating> Function(
      Variables$Mutation$ImageUpdateRating, {
      Object? optimisticResult,
      Mutation$ImageUpdateRating? typedOptimisticResult,
    });
typedef Builder$Mutation$ImageUpdateRating = widgets.Widget Function(
  RunMutation$Mutation$ImageUpdateRating,
  graphql.QueryResult<Mutation$ImageUpdateRating>?,
);

class Mutation$ImageUpdateRating$Widget
    extends graphql_flutter.Mutation<Mutation$ImageUpdateRating> {
  Mutation$ImageUpdateRating$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$ImageUpdateRating? options,
    required Builder$Mutation$ImageUpdateRating builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$ImageUpdateRating(),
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

class Mutation$ImageUpdateRating$imageUpdate {
  Mutation$ImageUpdateRating$imageUpdate({
    required this.id,
    this.rating100,
    this.$__typename = 'Image',
  });

  factory Mutation$ImageUpdateRating$imageUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$rating100 = json['rating100'];
    final l$$__typename = json['__typename'];
    return Mutation$ImageUpdateRating$imageUpdate(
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
    if (other is! Mutation$ImageUpdateRating$imageUpdate ||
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

extension UtilityExtension$Mutation$ImageUpdateRating$imageUpdate
    on Mutation$ImageUpdateRating$imageUpdate {
  CopyWith$Mutation$ImageUpdateRating$imageUpdate<
    Mutation$ImageUpdateRating$imageUpdate
  >
  get copyWith =>
      CopyWith$Mutation$ImageUpdateRating$imageUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$ImageUpdateRating$imageUpdate<TRes> {
  factory CopyWith$Mutation$ImageUpdateRating$imageUpdate(
    Mutation$ImageUpdateRating$imageUpdate instance,
    TRes Function(Mutation$ImageUpdateRating$imageUpdate) then,
  ) = _CopyWithImpl$Mutation$ImageUpdateRating$imageUpdate;

  factory CopyWith$Mutation$ImageUpdateRating$imageUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ImageUpdateRating$imageUpdate;

  TRes call({String? id, int? rating100, String? $__typename});
}

class _CopyWithImpl$Mutation$ImageUpdateRating$imageUpdate<TRes>
    implements CopyWith$Mutation$ImageUpdateRating$imageUpdate<TRes> {
  _CopyWithImpl$Mutation$ImageUpdateRating$imageUpdate(
    this._instance,
    this._then,
  );

  final Mutation$ImageUpdateRating$imageUpdate _instance;

  final TRes Function(Mutation$ImageUpdateRating$imageUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? rating100 = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ImageUpdateRating$imageUpdate(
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

class _CopyWithStubImpl$Mutation$ImageUpdateRating$imageUpdate<TRes>
    implements CopyWith$Mutation$ImageUpdateRating$imageUpdate<TRes> {
  _CopyWithStubImpl$Mutation$ImageUpdateRating$imageUpdate(this._res);

  TRes _res;

  call({String? id, int? rating100, String? $__typename}) => _res;
}

class Variables$Mutation$ImageUpdateTags {
  factory Variables$Mutation$ImageUpdateTags({
    required String id,
    List<String>? tag_ids,
  }) => Variables$Mutation$ImageUpdateTags._({
    r'id': id,
    if (tag_ids != null) r'tag_ids': tag_ids,
  });

  Variables$Mutation$ImageUpdateTags._(this._$data);

  factory Variables$Mutation$ImageUpdateTags.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    if (data.containsKey('tag_ids')) {
      final l$tag_ids = data['tag_ids'];
      result$data['tag_ids'] = (l$tag_ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Mutation$ImageUpdateTags._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  List<String>? get tag_ids => (_$data['tag_ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    if (_$data.containsKey('tag_ids')) {
      final l$tag_ids = tag_ids;
      result$data['tag_ids'] = l$tag_ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Mutation$ImageUpdateTags<
    Variables$Mutation$ImageUpdateTags
  >
  get copyWith => CopyWith$Variables$Mutation$ImageUpdateTags(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$ImageUpdateTags ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$tag_ids = tag_ids;
    final lOther$tag_ids = other.tag_ids;
    if (_$data.containsKey('tag_ids') != other._$data.containsKey('tag_ids')) {
      return false;
    }
    if (l$tag_ids != null && lOther$tag_ids != null) {
      if (l$tag_ids.length != lOther$tag_ids.length) {
        return false;
      }
      for (int i = 0; i < l$tag_ids.length; i++) {
        final l$tag_ids$entry = l$tag_ids[i];
        final lOther$tag_ids$entry = lOther$tag_ids[i];
        if (l$tag_ids$entry != lOther$tag_ids$entry) {
          return false;
        }
      }
    } else if (l$tag_ids != lOther$tag_ids) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$tag_ids = tag_ids;
    return Object.hashAll([
      l$id,
      _$data.containsKey('tag_ids')
          ? l$tag_ids == null
                ? null
                : Object.hashAll(l$tag_ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Mutation$ImageUpdateTags<TRes> {
  factory CopyWith$Variables$Mutation$ImageUpdateTags(
    Variables$Mutation$ImageUpdateTags instance,
    TRes Function(Variables$Mutation$ImageUpdateTags) then,
  ) = _CopyWithImpl$Variables$Mutation$ImageUpdateTags;

  factory CopyWith$Variables$Mutation$ImageUpdateTags.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$ImageUpdateTags;

  TRes call({String? id, List<String>? tag_ids});
}

class _CopyWithImpl$Variables$Mutation$ImageUpdateTags<TRes>
    implements CopyWith$Variables$Mutation$ImageUpdateTags<TRes> {
  _CopyWithImpl$Variables$Mutation$ImageUpdateTags(this._instance, this._then);

  final Variables$Mutation$ImageUpdateTags _instance;

  final TRes Function(Variables$Mutation$ImageUpdateTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? tag_ids = _undefined}) => _then(
    Variables$Mutation$ImageUpdateTags._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
      if (tag_ids != _undefined) 'tag_ids': (tag_ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$ImageUpdateTags<TRes>
    implements CopyWith$Variables$Mutation$ImageUpdateTags<TRes> {
  _CopyWithStubImpl$Variables$Mutation$ImageUpdateTags(this._res);

  TRes _res;

  call({String? id, List<String>? tag_ids}) => _res;
}

class Mutation$ImageUpdateTags {
  Mutation$ImageUpdateTags({this.imageUpdate, this.$__typename = 'Mutation'});

  factory Mutation$ImageUpdateTags.fromJson(Map<String, dynamic> json) {
    final l$imageUpdate = json['imageUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$ImageUpdateTags(
      imageUpdate: l$imageUpdate == null
          ? null
          : Mutation$ImageUpdateTags$imageUpdate.fromJson(
              (l$imageUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$ImageUpdateTags$imageUpdate? imageUpdate;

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
    if (other is! Mutation$ImageUpdateTags ||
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

extension UtilityExtension$Mutation$ImageUpdateTags
    on Mutation$ImageUpdateTags {
  CopyWith$Mutation$ImageUpdateTags<Mutation$ImageUpdateTags> get copyWith =>
      CopyWith$Mutation$ImageUpdateTags(this, (i) => i);
}

abstract class CopyWith$Mutation$ImageUpdateTags<TRes> {
  factory CopyWith$Mutation$ImageUpdateTags(
    Mutation$ImageUpdateTags instance,
    TRes Function(Mutation$ImageUpdateTags) then,
  ) = _CopyWithImpl$Mutation$ImageUpdateTags;

  factory CopyWith$Mutation$ImageUpdateTags.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ImageUpdateTags;

  TRes call({
    Mutation$ImageUpdateTags$imageUpdate? imageUpdate,
    String? $__typename,
  });
  CopyWith$Mutation$ImageUpdateTags$imageUpdate<TRes> get imageUpdate;
}

class _CopyWithImpl$Mutation$ImageUpdateTags<TRes>
    implements CopyWith$Mutation$ImageUpdateTags<TRes> {
  _CopyWithImpl$Mutation$ImageUpdateTags(this._instance, this._then);

  final Mutation$ImageUpdateTags _instance;

  final TRes Function(Mutation$ImageUpdateTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? imageUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ImageUpdateTags(
      imageUpdate: imageUpdate == _undefined
          ? _instance.imageUpdate
          : (imageUpdate as Mutation$ImageUpdateTags$imageUpdate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$ImageUpdateTags$imageUpdate<TRes> get imageUpdate {
    final local$imageUpdate = _instance.imageUpdate;
    return local$imageUpdate == null
        ? CopyWith$Mutation$ImageUpdateTags$imageUpdate.stub(_then(_instance))
        : CopyWith$Mutation$ImageUpdateTags$imageUpdate(
            local$imageUpdate,
            (e) => call(imageUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$ImageUpdateTags<TRes>
    implements CopyWith$Mutation$ImageUpdateTags<TRes> {
  _CopyWithStubImpl$Mutation$ImageUpdateTags(this._res);

  TRes _res;

  call({
    Mutation$ImageUpdateTags$imageUpdate? imageUpdate,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$ImageUpdateTags$imageUpdate<TRes> get imageUpdate =>
      CopyWith$Mutation$ImageUpdateTags$imageUpdate.stub(_res);
}

const documentNodeMutationImageUpdateTags = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'ImageUpdateTags'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'tag_ids')),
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
            name: NameNode(value: 'imageUpdate'),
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
                      name: NameNode(value: 'tag_ids'),
                      value: VariableNode(name: NameNode(value: 'tag_ids')),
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
          ),
          FieldNode(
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
Mutation$ImageUpdateTags _parserFn$Mutation$ImageUpdateTags(
  Map<String, dynamic> data,
) => Mutation$ImageUpdateTags.fromJson(data);
typedef OnMutationCompleted$Mutation$ImageUpdateTags = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$ImageUpdateTags?,
);

class Options$Mutation$ImageUpdateTags
    extends graphql.MutationOptions<Mutation$ImageUpdateTags> {
  Options$Mutation$ImageUpdateTags({
    String? operationName,
    required Variables$Mutation$ImageUpdateTags variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageUpdateTags? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ImageUpdateTags? onCompleted,
    graphql.OnMutationUpdate<Mutation$ImageUpdateTags>? update,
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
                 data == null ? null : _parserFn$Mutation$ImageUpdateTags(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationImageUpdateTags,
         parserFn: _parserFn$Mutation$ImageUpdateTags,
       );

  final OnMutationCompleted$Mutation$ImageUpdateTags? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$ImageUpdateTags
    extends graphql.WatchQueryOptions<Mutation$ImageUpdateTags> {
  WatchOptions$Mutation$ImageUpdateTags({
    String? operationName,
    required Variables$Mutation$ImageUpdateTags variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageUpdateTags? typedOptimisticResult,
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
         document: documentNodeMutationImageUpdateTags,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$ImageUpdateTags,
       );
}

extension ClientExtension$Mutation$ImageUpdateTags on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$ImageUpdateTags>> mutate$ImageUpdateTags(
    Options$Mutation$ImageUpdateTags options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$ImageUpdateTags>
  watchMutation$ImageUpdateTags(
    WatchOptions$Mutation$ImageUpdateTags options,
  ) => this.watchMutation(options);
}

class Mutation$ImageUpdateTags$HookResult {
  Mutation$ImageUpdateTags$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$ImageUpdateTags runMutation;

  final graphql.QueryResult<Mutation$ImageUpdateTags> result;
}

Mutation$ImageUpdateTags$HookResult useMutation$ImageUpdateTags([
  WidgetOptions$Mutation$ImageUpdateTags? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$ImageUpdateTags(),
  );
  return Mutation$ImageUpdateTags$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$ImageUpdateTags>
useWatchMutation$ImageUpdateTags(
  WatchOptions$Mutation$ImageUpdateTags options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$ImageUpdateTags
    extends graphql.MutationOptions<Mutation$ImageUpdateTags> {
  WidgetOptions$Mutation$ImageUpdateTags({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageUpdateTags? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ImageUpdateTags? onCompleted,
    graphql.OnMutationUpdate<Mutation$ImageUpdateTags>? update,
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
                 data == null ? null : _parserFn$Mutation$ImageUpdateTags(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationImageUpdateTags,
         parserFn: _parserFn$Mutation$ImageUpdateTags,
       );

  final OnMutationCompleted$Mutation$ImageUpdateTags? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$ImageUpdateTags =
    graphql.MultiSourceResult<Mutation$ImageUpdateTags> Function(
      Variables$Mutation$ImageUpdateTags, {
      Object? optimisticResult,
      Mutation$ImageUpdateTags? typedOptimisticResult,
    });
typedef Builder$Mutation$ImageUpdateTags = widgets.Widget Function(
  RunMutation$Mutation$ImageUpdateTags,
  graphql.QueryResult<Mutation$ImageUpdateTags>?,
);

class Mutation$ImageUpdateTags$Widget
    extends graphql_flutter.Mutation<Mutation$ImageUpdateTags> {
  Mutation$ImageUpdateTags$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$ImageUpdateTags? options,
    required Builder$Mutation$ImageUpdateTags builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$ImageUpdateTags(),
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

class Mutation$ImageUpdateTags$imageUpdate {
  Mutation$ImageUpdateTags$imageUpdate({
    required this.id,
    required this.tags,
    this.$__typename = 'Image',
  });

  factory Mutation$ImageUpdateTags$imageUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Mutation$ImageUpdateTags$imageUpdate(
      id: (l$id as String),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Mutation$ImageUpdateTags$imageUpdate$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final List<Mutation$ImageUpdateTags$imageUpdate$tags> tags;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$tags = tags;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      Object.hashAll(l$tags.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ImageUpdateTags$imageUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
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

extension UtilityExtension$Mutation$ImageUpdateTags$imageUpdate
    on Mutation$ImageUpdateTags$imageUpdate {
  CopyWith$Mutation$ImageUpdateTags$imageUpdate<
    Mutation$ImageUpdateTags$imageUpdate
  >
  get copyWith => CopyWith$Mutation$ImageUpdateTags$imageUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$ImageUpdateTags$imageUpdate<TRes> {
  factory CopyWith$Mutation$ImageUpdateTags$imageUpdate(
    Mutation$ImageUpdateTags$imageUpdate instance,
    TRes Function(Mutation$ImageUpdateTags$imageUpdate) then,
  ) = _CopyWithImpl$Mutation$ImageUpdateTags$imageUpdate;

  factory CopyWith$Mutation$ImageUpdateTags$imageUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ImageUpdateTags$imageUpdate;

  TRes call({
    String? id,
    List<Mutation$ImageUpdateTags$imageUpdate$tags>? tags,
    String? $__typename,
  });
  TRes tags(
    Iterable<Mutation$ImageUpdateTags$imageUpdate$tags> Function(
      Iterable<
        CopyWith$Mutation$ImageUpdateTags$imageUpdate$tags<
          Mutation$ImageUpdateTags$imageUpdate$tags
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Mutation$ImageUpdateTags$imageUpdate<TRes>
    implements CopyWith$Mutation$ImageUpdateTags$imageUpdate<TRes> {
  _CopyWithImpl$Mutation$ImageUpdateTags$imageUpdate(
    this._instance,
    this._then,
  );

  final Mutation$ImageUpdateTags$imageUpdate _instance;

  final TRes Function(Mutation$ImageUpdateTags$imageUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? tags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ImageUpdateTags$imageUpdate(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Mutation$ImageUpdateTags$imageUpdate$tags>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes tags(
    Iterable<Mutation$ImageUpdateTags$imageUpdate$tags> Function(
      Iterable<
        CopyWith$Mutation$ImageUpdateTags$imageUpdate$tags<
          Mutation$ImageUpdateTags$imageUpdate$tags
        >
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Mutation$ImageUpdateTags$imageUpdate$tags(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Mutation$ImageUpdateTags$imageUpdate<TRes>
    implements CopyWith$Mutation$ImageUpdateTags$imageUpdate<TRes> {
  _CopyWithStubImpl$Mutation$ImageUpdateTags$imageUpdate(this._res);

  TRes _res;

  call({
    String? id,
    List<Mutation$ImageUpdateTags$imageUpdate$tags>? tags,
    String? $__typename,
  }) => _res;

  tags(_fn) => _res;
}

class Mutation$ImageUpdateTags$imageUpdate$tags {
  Mutation$ImageUpdateTags$imageUpdate$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Mutation$ImageUpdateTags$imageUpdate$tags.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Mutation$ImageUpdateTags$imageUpdate$tags(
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
    if (other is! Mutation$ImageUpdateTags$imageUpdate$tags ||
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

extension UtilityExtension$Mutation$ImageUpdateTags$imageUpdate$tags
    on Mutation$ImageUpdateTags$imageUpdate$tags {
  CopyWith$Mutation$ImageUpdateTags$imageUpdate$tags<
    Mutation$ImageUpdateTags$imageUpdate$tags
  >
  get copyWith =>
      CopyWith$Mutation$ImageUpdateTags$imageUpdate$tags(this, (i) => i);
}

abstract class CopyWith$Mutation$ImageUpdateTags$imageUpdate$tags<TRes> {
  factory CopyWith$Mutation$ImageUpdateTags$imageUpdate$tags(
    Mutation$ImageUpdateTags$imageUpdate$tags instance,
    TRes Function(Mutation$ImageUpdateTags$imageUpdate$tags) then,
  ) = _CopyWithImpl$Mutation$ImageUpdateTags$imageUpdate$tags;

  factory CopyWith$Mutation$ImageUpdateTags$imageUpdate$tags.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ImageUpdateTags$imageUpdate$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Mutation$ImageUpdateTags$imageUpdate$tags<TRes>
    implements CopyWith$Mutation$ImageUpdateTags$imageUpdate$tags<TRes> {
  _CopyWithImpl$Mutation$ImageUpdateTags$imageUpdate$tags(
    this._instance,
    this._then,
  );

  final Mutation$ImageUpdateTags$imageUpdate$tags _instance;

  final TRes Function(Mutation$ImageUpdateTags$imageUpdate$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ImageUpdateTags$imageUpdate$tags(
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

class _CopyWithStubImpl$Mutation$ImageUpdateTags$imageUpdate$tags<TRes>
    implements CopyWith$Mutation$ImageUpdateTags$imageUpdate$tags<TRes> {
  _CopyWithStubImpl$Mutation$ImageUpdateTags$imageUpdate$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Variables$Mutation$ImageUpdatePerformers {
  factory Variables$Mutation$ImageUpdatePerformers({
    required String id,
    List<String>? performer_ids,
  }) => Variables$Mutation$ImageUpdatePerformers._({
    r'id': id,
    if (performer_ids != null) r'performer_ids': performer_ids,
  });

  Variables$Mutation$ImageUpdatePerformers._(this._$data);

  factory Variables$Mutation$ImageUpdatePerformers.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    if (data.containsKey('performer_ids')) {
      final l$performer_ids = data['performer_ids'];
      result$data['performer_ids'] = (l$performer_ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Mutation$ImageUpdatePerformers._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  List<String>? get performer_ids => (_$data['performer_ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    if (_$data.containsKey('performer_ids')) {
      final l$performer_ids = performer_ids;
      result$data['performer_ids'] = l$performer_ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Mutation$ImageUpdatePerformers<
    Variables$Mutation$ImageUpdatePerformers
  >
  get copyWith =>
      CopyWith$Variables$Mutation$ImageUpdatePerformers(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$ImageUpdatePerformers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$performer_ids = performer_ids;
    final lOther$performer_ids = other.performer_ids;
    if (_$data.containsKey('performer_ids') !=
        other._$data.containsKey('performer_ids')) {
      return false;
    }
    if (l$performer_ids != null && lOther$performer_ids != null) {
      if (l$performer_ids.length != lOther$performer_ids.length) {
        return false;
      }
      for (int i = 0; i < l$performer_ids.length; i++) {
        final l$performer_ids$entry = l$performer_ids[i];
        final lOther$performer_ids$entry = lOther$performer_ids[i];
        if (l$performer_ids$entry != lOther$performer_ids$entry) {
          return false;
        }
      }
    } else if (l$performer_ids != lOther$performer_ids) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$performer_ids = performer_ids;
    return Object.hashAll([
      l$id,
      _$data.containsKey('performer_ids')
          ? l$performer_ids == null
                ? null
                : Object.hashAll(l$performer_ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Mutation$ImageUpdatePerformers<TRes> {
  factory CopyWith$Variables$Mutation$ImageUpdatePerformers(
    Variables$Mutation$ImageUpdatePerformers instance,
    TRes Function(Variables$Mutation$ImageUpdatePerformers) then,
  ) = _CopyWithImpl$Variables$Mutation$ImageUpdatePerformers;

  factory CopyWith$Variables$Mutation$ImageUpdatePerformers.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$ImageUpdatePerformers;

  TRes call({String? id, List<String>? performer_ids});
}

class _CopyWithImpl$Variables$Mutation$ImageUpdatePerformers<TRes>
    implements CopyWith$Variables$Mutation$ImageUpdatePerformers<TRes> {
  _CopyWithImpl$Variables$Mutation$ImageUpdatePerformers(
    this._instance,
    this._then,
  );

  final Variables$Mutation$ImageUpdatePerformers _instance;

  final TRes Function(Variables$Mutation$ImageUpdatePerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? performer_ids = _undefined}) =>
      _then(
        Variables$Mutation$ImageUpdatePerformers._({
          ..._instance._$data,
          if (id != _undefined && id != null) 'id': (id as String),
          if (performer_ids != _undefined)
            'performer_ids': (performer_ids as List<String>?),
        }),
      );
}

class _CopyWithStubImpl$Variables$Mutation$ImageUpdatePerformers<TRes>
    implements CopyWith$Variables$Mutation$ImageUpdatePerformers<TRes> {
  _CopyWithStubImpl$Variables$Mutation$ImageUpdatePerformers(this._res);

  TRes _res;

  call({String? id, List<String>? performer_ids}) => _res;
}

class Mutation$ImageUpdatePerformers {
  Mutation$ImageUpdatePerformers({
    this.imageUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$ImageUpdatePerformers.fromJson(Map<String, dynamic> json) {
    final l$imageUpdate = json['imageUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$ImageUpdatePerformers(
      imageUpdate: l$imageUpdate == null
          ? null
          : Mutation$ImageUpdatePerformers$imageUpdate.fromJson(
              (l$imageUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$ImageUpdatePerformers$imageUpdate? imageUpdate;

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
    if (other is! Mutation$ImageUpdatePerformers ||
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

extension UtilityExtension$Mutation$ImageUpdatePerformers
    on Mutation$ImageUpdatePerformers {
  CopyWith$Mutation$ImageUpdatePerformers<Mutation$ImageUpdatePerformers>
  get copyWith => CopyWith$Mutation$ImageUpdatePerformers(this, (i) => i);
}

abstract class CopyWith$Mutation$ImageUpdatePerformers<TRes> {
  factory CopyWith$Mutation$ImageUpdatePerformers(
    Mutation$ImageUpdatePerformers instance,
    TRes Function(Mutation$ImageUpdatePerformers) then,
  ) = _CopyWithImpl$Mutation$ImageUpdatePerformers;

  factory CopyWith$Mutation$ImageUpdatePerformers.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ImageUpdatePerformers;

  TRes call({
    Mutation$ImageUpdatePerformers$imageUpdate? imageUpdate,
    String? $__typename,
  });
  CopyWith$Mutation$ImageUpdatePerformers$imageUpdate<TRes> get imageUpdate;
}

class _CopyWithImpl$Mutation$ImageUpdatePerformers<TRes>
    implements CopyWith$Mutation$ImageUpdatePerformers<TRes> {
  _CopyWithImpl$Mutation$ImageUpdatePerformers(this._instance, this._then);

  final Mutation$ImageUpdatePerformers _instance;

  final TRes Function(Mutation$ImageUpdatePerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? imageUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ImageUpdatePerformers(
      imageUpdate: imageUpdate == _undefined
          ? _instance.imageUpdate
          : (imageUpdate as Mutation$ImageUpdatePerformers$imageUpdate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$ImageUpdatePerformers$imageUpdate<TRes> get imageUpdate {
    final local$imageUpdate = _instance.imageUpdate;
    return local$imageUpdate == null
        ? CopyWith$Mutation$ImageUpdatePerformers$imageUpdate.stub(
            _then(_instance),
          )
        : CopyWith$Mutation$ImageUpdatePerformers$imageUpdate(
            local$imageUpdate,
            (e) => call(imageUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$ImageUpdatePerformers<TRes>
    implements CopyWith$Mutation$ImageUpdatePerformers<TRes> {
  _CopyWithStubImpl$Mutation$ImageUpdatePerformers(this._res);

  TRes _res;

  call({
    Mutation$ImageUpdatePerformers$imageUpdate? imageUpdate,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$ImageUpdatePerformers$imageUpdate<TRes> get imageUpdate =>
      CopyWith$Mutation$ImageUpdatePerformers$imageUpdate.stub(_res);
}

const documentNodeMutationImageUpdatePerformers = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'ImageUpdatePerformers'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'performer_ids')),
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
            name: NameNode(value: 'imageUpdate'),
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
                      name: NameNode(value: 'performer_ids'),
                      value: VariableNode(
                        name: NameNode(value: 'performer_ids'),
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
                  name: NameNode(value: 'id'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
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
Mutation$ImageUpdatePerformers _parserFn$Mutation$ImageUpdatePerformers(
  Map<String, dynamic> data,
) => Mutation$ImageUpdatePerformers.fromJson(data);
typedef OnMutationCompleted$Mutation$ImageUpdatePerformers =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$ImageUpdatePerformers?,
    );

class Options$Mutation$ImageUpdatePerformers
    extends graphql.MutationOptions<Mutation$ImageUpdatePerformers> {
  Options$Mutation$ImageUpdatePerformers({
    String? operationName,
    required Variables$Mutation$ImageUpdatePerformers variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageUpdatePerformers? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ImageUpdatePerformers? onCompleted,
    graphql.OnMutationUpdate<Mutation$ImageUpdatePerformers>? update,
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
                     : _parserFn$Mutation$ImageUpdatePerformers(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationImageUpdatePerformers,
         parserFn: _parserFn$Mutation$ImageUpdatePerformers,
       );

  final OnMutationCompleted$Mutation$ImageUpdatePerformers?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$ImageUpdatePerformers
    extends graphql.WatchQueryOptions<Mutation$ImageUpdatePerformers> {
  WatchOptions$Mutation$ImageUpdatePerformers({
    String? operationName,
    required Variables$Mutation$ImageUpdatePerformers variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageUpdatePerformers? typedOptimisticResult,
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
         document: documentNodeMutationImageUpdatePerformers,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$ImageUpdatePerformers,
       );
}

extension ClientExtension$Mutation$ImageUpdatePerformers
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$ImageUpdatePerformers>>
  mutate$ImageUpdatePerformers(
    Options$Mutation$ImageUpdatePerformers options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$ImageUpdatePerformers>
  watchMutation$ImageUpdatePerformers(
    WatchOptions$Mutation$ImageUpdatePerformers options,
  ) => this.watchMutation(options);
}

class Mutation$ImageUpdatePerformers$HookResult {
  Mutation$ImageUpdatePerformers$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$ImageUpdatePerformers runMutation;

  final graphql.QueryResult<Mutation$ImageUpdatePerformers> result;
}

Mutation$ImageUpdatePerformers$HookResult useMutation$ImageUpdatePerformers([
  WidgetOptions$Mutation$ImageUpdatePerformers? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$ImageUpdatePerformers(),
  );
  return Mutation$ImageUpdatePerformers$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$ImageUpdatePerformers>
useWatchMutation$ImageUpdatePerformers(
  WatchOptions$Mutation$ImageUpdatePerformers options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$ImageUpdatePerformers
    extends graphql.MutationOptions<Mutation$ImageUpdatePerformers> {
  WidgetOptions$Mutation$ImageUpdatePerformers({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageUpdatePerformers? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ImageUpdatePerformers? onCompleted,
    graphql.OnMutationUpdate<Mutation$ImageUpdatePerformers>? update,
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
                     : _parserFn$Mutation$ImageUpdatePerformers(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationImageUpdatePerformers,
         parserFn: _parserFn$Mutation$ImageUpdatePerformers,
       );

  final OnMutationCompleted$Mutation$ImageUpdatePerformers?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$ImageUpdatePerformers =
    graphql.MultiSourceResult<Mutation$ImageUpdatePerformers> Function(
      Variables$Mutation$ImageUpdatePerformers, {
      Object? optimisticResult,
      Mutation$ImageUpdatePerformers? typedOptimisticResult,
    });
typedef Builder$Mutation$ImageUpdatePerformers = widgets.Widget Function(
  RunMutation$Mutation$ImageUpdatePerformers,
  graphql.QueryResult<Mutation$ImageUpdatePerformers>?,
);

class Mutation$ImageUpdatePerformers$Widget
    extends graphql_flutter.Mutation<Mutation$ImageUpdatePerformers> {
  Mutation$ImageUpdatePerformers$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$ImageUpdatePerformers? options,
    required Builder$Mutation$ImageUpdatePerformers builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$ImageUpdatePerformers(),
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

class Mutation$ImageUpdatePerformers$imageUpdate {
  Mutation$ImageUpdatePerformers$imageUpdate({
    required this.id,
    required this.performers,
    this.$__typename = 'Image',
  });

  factory Mutation$ImageUpdatePerformers$imageUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$performers = json['performers'];
    final l$$__typename = json['__typename'];
    return Mutation$ImageUpdatePerformers$imageUpdate(
      id: (l$id as String),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) =>
                Mutation$ImageUpdatePerformers$imageUpdate$performers.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final List<Mutation$ImageUpdatePerformers$imageUpdate$performers> performers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$performers = performers;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      Object.hashAll(l$performers.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ImageUpdatePerformers$imageUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$ImageUpdatePerformers$imageUpdate
    on Mutation$ImageUpdatePerformers$imageUpdate {
  CopyWith$Mutation$ImageUpdatePerformers$imageUpdate<
    Mutation$ImageUpdatePerformers$imageUpdate
  >
  get copyWith =>
      CopyWith$Mutation$ImageUpdatePerformers$imageUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$ImageUpdatePerformers$imageUpdate<TRes> {
  factory CopyWith$Mutation$ImageUpdatePerformers$imageUpdate(
    Mutation$ImageUpdatePerformers$imageUpdate instance,
    TRes Function(Mutation$ImageUpdatePerformers$imageUpdate) then,
  ) = _CopyWithImpl$Mutation$ImageUpdatePerformers$imageUpdate;

  factory CopyWith$Mutation$ImageUpdatePerformers$imageUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ImageUpdatePerformers$imageUpdate;

  TRes call({
    String? id,
    List<Mutation$ImageUpdatePerformers$imageUpdate$performers>? performers,
    String? $__typename,
  });
  TRes performers(
    Iterable<Mutation$ImageUpdatePerformers$imageUpdate$performers> Function(
      Iterable<
        CopyWith$Mutation$ImageUpdatePerformers$imageUpdate$performers<
          Mutation$ImageUpdatePerformers$imageUpdate$performers
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Mutation$ImageUpdatePerformers$imageUpdate<TRes>
    implements CopyWith$Mutation$ImageUpdatePerformers$imageUpdate<TRes> {
  _CopyWithImpl$Mutation$ImageUpdatePerformers$imageUpdate(
    this._instance,
    this._then,
  );

  final Mutation$ImageUpdatePerformers$imageUpdate _instance;

  final TRes Function(Mutation$ImageUpdatePerformers$imageUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? performers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ImageUpdatePerformers$imageUpdate(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers
                as List<Mutation$ImageUpdatePerformers$imageUpdate$performers>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes performers(
    Iterable<Mutation$ImageUpdatePerformers$imageUpdate$performers> Function(
      Iterable<
        CopyWith$Mutation$ImageUpdatePerformers$imageUpdate$performers<
          Mutation$ImageUpdatePerformers$imageUpdate$performers
        >
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Mutation$ImageUpdatePerformers$imageUpdate$performers(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Mutation$ImageUpdatePerformers$imageUpdate<TRes>
    implements CopyWith$Mutation$ImageUpdatePerformers$imageUpdate<TRes> {
  _CopyWithStubImpl$Mutation$ImageUpdatePerformers$imageUpdate(this._res);

  TRes _res;

  call({
    String? id,
    List<Mutation$ImageUpdatePerformers$imageUpdate$performers>? performers,
    String? $__typename,
  }) => _res;

  performers(_fn) => _res;
}

class Mutation$ImageUpdatePerformers$imageUpdate$performers {
  Mutation$ImageUpdatePerformers$imageUpdate$performers({
    required this.id,
    required this.name,
    this.$__typename = 'Performer',
  });

  factory Mutation$ImageUpdatePerformers$imageUpdate$performers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Mutation$ImageUpdatePerformers$imageUpdate$performers(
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
    if (other is! Mutation$ImageUpdatePerformers$imageUpdate$performers ||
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

extension UtilityExtension$Mutation$ImageUpdatePerformers$imageUpdate$performers
    on Mutation$ImageUpdatePerformers$imageUpdate$performers {
  CopyWith$Mutation$ImageUpdatePerformers$imageUpdate$performers<
    Mutation$ImageUpdatePerformers$imageUpdate$performers
  >
  get copyWith =>
      CopyWith$Mutation$ImageUpdatePerformers$imageUpdate$performers(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Mutation$ImageUpdatePerformers$imageUpdate$performers<
  TRes
> {
  factory CopyWith$Mutation$ImageUpdatePerformers$imageUpdate$performers(
    Mutation$ImageUpdatePerformers$imageUpdate$performers instance,
    TRes Function(Mutation$ImageUpdatePerformers$imageUpdate$performers) then,
  ) = _CopyWithImpl$Mutation$ImageUpdatePerformers$imageUpdate$performers;

  factory CopyWith$Mutation$ImageUpdatePerformers$imageUpdate$performers.stub(
    TRes res,
  ) = _CopyWithStubImpl$Mutation$ImageUpdatePerformers$imageUpdate$performers;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Mutation$ImageUpdatePerformers$imageUpdate$performers<TRes>
    implements
        CopyWith$Mutation$ImageUpdatePerformers$imageUpdate$performers<TRes> {
  _CopyWithImpl$Mutation$ImageUpdatePerformers$imageUpdate$performers(
    this._instance,
    this._then,
  );

  final Mutation$ImageUpdatePerformers$imageUpdate$performers _instance;

  final TRes Function(Mutation$ImageUpdatePerformers$imageUpdate$performers)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ImageUpdatePerformers$imageUpdate$performers(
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

class _CopyWithStubImpl$Mutation$ImageUpdatePerformers$imageUpdate$performers<
  TRes
>
    implements
        CopyWith$Mutation$ImageUpdatePerformers$imageUpdate$performers<TRes> {
  _CopyWithStubImpl$Mutation$ImageUpdatePerformers$imageUpdate$performers(
    this._res,
  );

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Variables$Mutation$ImageIncrementO {
  factory Variables$Mutation$ImageIncrementO({required String id}) =>
      Variables$Mutation$ImageIncrementO._({r'id': id});

  Variables$Mutation$ImageIncrementO._(this._$data);

  factory Variables$Mutation$ImageIncrementO.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Mutation$ImageIncrementO._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Mutation$ImageIncrementO<
    Variables$Mutation$ImageIncrementO
  >
  get copyWith => CopyWith$Variables$Mutation$ImageIncrementO(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$ImageIncrementO ||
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

abstract class CopyWith$Variables$Mutation$ImageIncrementO<TRes> {
  factory CopyWith$Variables$Mutation$ImageIncrementO(
    Variables$Mutation$ImageIncrementO instance,
    TRes Function(Variables$Mutation$ImageIncrementO) then,
  ) = _CopyWithImpl$Variables$Mutation$ImageIncrementO;

  factory CopyWith$Variables$Mutation$ImageIncrementO.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$ImageIncrementO;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Mutation$ImageIncrementO<TRes>
    implements CopyWith$Variables$Mutation$ImageIncrementO<TRes> {
  _CopyWithImpl$Variables$Mutation$ImageIncrementO(this._instance, this._then);

  final Variables$Mutation$ImageIncrementO _instance;

  final TRes Function(Variables$Mutation$ImageIncrementO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Mutation$ImageIncrementO._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$ImageIncrementO<TRes>
    implements CopyWith$Variables$Mutation$ImageIncrementO<TRes> {
  _CopyWithStubImpl$Variables$Mutation$ImageIncrementO(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Mutation$ImageIncrementO {
  Mutation$ImageIncrementO({
    required this.imageIncrementO,
    this.$__typename = 'Mutation',
  });

  factory Mutation$ImageIncrementO.fromJson(Map<String, dynamic> json) {
    final l$imageIncrementO = json['imageIncrementO'];
    final l$$__typename = json['__typename'];
    return Mutation$ImageIncrementO(
      imageIncrementO: (l$imageIncrementO as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int imageIncrementO;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$imageIncrementO = imageIncrementO;
    _resultData['imageIncrementO'] = l$imageIncrementO;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$imageIncrementO = imageIncrementO;
    final l$$__typename = $__typename;
    return Object.hashAll([l$imageIncrementO, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ImageIncrementO ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$imageIncrementO = imageIncrementO;
    final lOther$imageIncrementO = other.imageIncrementO;
    if (l$imageIncrementO != lOther$imageIncrementO) {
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

extension UtilityExtension$Mutation$ImageIncrementO
    on Mutation$ImageIncrementO {
  CopyWith$Mutation$ImageIncrementO<Mutation$ImageIncrementO> get copyWith =>
      CopyWith$Mutation$ImageIncrementO(this, (i) => i);
}

abstract class CopyWith$Mutation$ImageIncrementO<TRes> {
  factory CopyWith$Mutation$ImageIncrementO(
    Mutation$ImageIncrementO instance,
    TRes Function(Mutation$ImageIncrementO) then,
  ) = _CopyWithImpl$Mutation$ImageIncrementO;

  factory CopyWith$Mutation$ImageIncrementO.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ImageIncrementO;

  TRes call({int? imageIncrementO, String? $__typename});
}

class _CopyWithImpl$Mutation$ImageIncrementO<TRes>
    implements CopyWith$Mutation$ImageIncrementO<TRes> {
  _CopyWithImpl$Mutation$ImageIncrementO(this._instance, this._then);

  final Mutation$ImageIncrementO _instance;

  final TRes Function(Mutation$ImageIncrementO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? imageIncrementO = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ImageIncrementO(
      imageIncrementO: imageIncrementO == _undefined || imageIncrementO == null
          ? _instance.imageIncrementO
          : (imageIncrementO as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$ImageIncrementO<TRes>
    implements CopyWith$Mutation$ImageIncrementO<TRes> {
  _CopyWithStubImpl$Mutation$ImageIncrementO(this._res);

  TRes _res;

  call({int? imageIncrementO, String? $__typename}) => _res;
}

const documentNodeMutationImageIncrementO = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'ImageIncrementO'),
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
            name: NameNode(value: 'imageIncrementO'),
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
Mutation$ImageIncrementO _parserFn$Mutation$ImageIncrementO(
  Map<String, dynamic> data,
) => Mutation$ImageIncrementO.fromJson(data);
typedef OnMutationCompleted$Mutation$ImageIncrementO = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$ImageIncrementO?,
);

class Options$Mutation$ImageIncrementO
    extends graphql.MutationOptions<Mutation$ImageIncrementO> {
  Options$Mutation$ImageIncrementO({
    String? operationName,
    required Variables$Mutation$ImageIncrementO variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageIncrementO? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ImageIncrementO? onCompleted,
    graphql.OnMutationUpdate<Mutation$ImageIncrementO>? update,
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
                 data == null ? null : _parserFn$Mutation$ImageIncrementO(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationImageIncrementO,
         parserFn: _parserFn$Mutation$ImageIncrementO,
       );

  final OnMutationCompleted$Mutation$ImageIncrementO? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$ImageIncrementO
    extends graphql.WatchQueryOptions<Mutation$ImageIncrementO> {
  WatchOptions$Mutation$ImageIncrementO({
    String? operationName,
    required Variables$Mutation$ImageIncrementO variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageIncrementO? typedOptimisticResult,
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
         document: documentNodeMutationImageIncrementO,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$ImageIncrementO,
       );
}

extension ClientExtension$Mutation$ImageIncrementO on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$ImageIncrementO>> mutate$ImageIncrementO(
    Options$Mutation$ImageIncrementO options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$ImageIncrementO>
  watchMutation$ImageIncrementO(
    WatchOptions$Mutation$ImageIncrementO options,
  ) => this.watchMutation(options);
}

class Mutation$ImageIncrementO$HookResult {
  Mutation$ImageIncrementO$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$ImageIncrementO runMutation;

  final graphql.QueryResult<Mutation$ImageIncrementO> result;
}

Mutation$ImageIncrementO$HookResult useMutation$ImageIncrementO([
  WidgetOptions$Mutation$ImageIncrementO? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$ImageIncrementO(),
  );
  return Mutation$ImageIncrementO$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$ImageIncrementO>
useWatchMutation$ImageIncrementO(
  WatchOptions$Mutation$ImageIncrementO options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$ImageIncrementO
    extends graphql.MutationOptions<Mutation$ImageIncrementO> {
  WidgetOptions$Mutation$ImageIncrementO({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageIncrementO? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ImageIncrementO? onCompleted,
    graphql.OnMutationUpdate<Mutation$ImageIncrementO>? update,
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
                 data == null ? null : _parserFn$Mutation$ImageIncrementO(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationImageIncrementO,
         parserFn: _parserFn$Mutation$ImageIncrementO,
       );

  final OnMutationCompleted$Mutation$ImageIncrementO? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$ImageIncrementO =
    graphql.MultiSourceResult<Mutation$ImageIncrementO> Function(
      Variables$Mutation$ImageIncrementO, {
      Object? optimisticResult,
      Mutation$ImageIncrementO? typedOptimisticResult,
    });
typedef Builder$Mutation$ImageIncrementO = widgets.Widget Function(
  RunMutation$Mutation$ImageIncrementO,
  graphql.QueryResult<Mutation$ImageIncrementO>?,
);

class Mutation$ImageIncrementO$Widget
    extends graphql_flutter.Mutation<Mutation$ImageIncrementO> {
  Mutation$ImageIncrementO$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$ImageIncrementO? options,
    required Builder$Mutation$ImageIncrementO builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$ImageIncrementO(),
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

class Variables$Mutation$ImageDecrementO {
  factory Variables$Mutation$ImageDecrementO({required String id}) =>
      Variables$Mutation$ImageDecrementO._({r'id': id});

  Variables$Mutation$ImageDecrementO._(this._$data);

  factory Variables$Mutation$ImageDecrementO.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Mutation$ImageDecrementO._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Mutation$ImageDecrementO<
    Variables$Mutation$ImageDecrementO
  >
  get copyWith => CopyWith$Variables$Mutation$ImageDecrementO(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$ImageDecrementO ||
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

abstract class CopyWith$Variables$Mutation$ImageDecrementO<TRes> {
  factory CopyWith$Variables$Mutation$ImageDecrementO(
    Variables$Mutation$ImageDecrementO instance,
    TRes Function(Variables$Mutation$ImageDecrementO) then,
  ) = _CopyWithImpl$Variables$Mutation$ImageDecrementO;

  factory CopyWith$Variables$Mutation$ImageDecrementO.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$ImageDecrementO;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Mutation$ImageDecrementO<TRes>
    implements CopyWith$Variables$Mutation$ImageDecrementO<TRes> {
  _CopyWithImpl$Variables$Mutation$ImageDecrementO(this._instance, this._then);

  final Variables$Mutation$ImageDecrementO _instance;

  final TRes Function(Variables$Mutation$ImageDecrementO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Mutation$ImageDecrementO._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$ImageDecrementO<TRes>
    implements CopyWith$Variables$Mutation$ImageDecrementO<TRes> {
  _CopyWithStubImpl$Variables$Mutation$ImageDecrementO(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Mutation$ImageDecrementO {
  Mutation$ImageDecrementO({
    required this.imageDecrementO,
    this.$__typename = 'Mutation',
  });

  factory Mutation$ImageDecrementO.fromJson(Map<String, dynamic> json) {
    final l$imageDecrementO = json['imageDecrementO'];
    final l$$__typename = json['__typename'];
    return Mutation$ImageDecrementO(
      imageDecrementO: (l$imageDecrementO as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int imageDecrementO;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$imageDecrementO = imageDecrementO;
    _resultData['imageDecrementO'] = l$imageDecrementO;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$imageDecrementO = imageDecrementO;
    final l$$__typename = $__typename;
    return Object.hashAll([l$imageDecrementO, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ImageDecrementO ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$imageDecrementO = imageDecrementO;
    final lOther$imageDecrementO = other.imageDecrementO;
    if (l$imageDecrementO != lOther$imageDecrementO) {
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

extension UtilityExtension$Mutation$ImageDecrementO
    on Mutation$ImageDecrementO {
  CopyWith$Mutation$ImageDecrementO<Mutation$ImageDecrementO> get copyWith =>
      CopyWith$Mutation$ImageDecrementO(this, (i) => i);
}

abstract class CopyWith$Mutation$ImageDecrementO<TRes> {
  factory CopyWith$Mutation$ImageDecrementO(
    Mutation$ImageDecrementO instance,
    TRes Function(Mutation$ImageDecrementO) then,
  ) = _CopyWithImpl$Mutation$ImageDecrementO;

  factory CopyWith$Mutation$ImageDecrementO.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ImageDecrementO;

  TRes call({int? imageDecrementO, String? $__typename});
}

class _CopyWithImpl$Mutation$ImageDecrementO<TRes>
    implements CopyWith$Mutation$ImageDecrementO<TRes> {
  _CopyWithImpl$Mutation$ImageDecrementO(this._instance, this._then);

  final Mutation$ImageDecrementO _instance;

  final TRes Function(Mutation$ImageDecrementO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? imageDecrementO = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ImageDecrementO(
      imageDecrementO: imageDecrementO == _undefined || imageDecrementO == null
          ? _instance.imageDecrementO
          : (imageDecrementO as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$ImageDecrementO<TRes>
    implements CopyWith$Mutation$ImageDecrementO<TRes> {
  _CopyWithStubImpl$Mutation$ImageDecrementO(this._res);

  TRes _res;

  call({int? imageDecrementO, String? $__typename}) => _res;
}

const documentNodeMutationImageDecrementO = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'ImageDecrementO'),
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
            name: NameNode(value: 'imageDecrementO'),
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
Mutation$ImageDecrementO _parserFn$Mutation$ImageDecrementO(
  Map<String, dynamic> data,
) => Mutation$ImageDecrementO.fromJson(data);
typedef OnMutationCompleted$Mutation$ImageDecrementO = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$ImageDecrementO?,
);

class Options$Mutation$ImageDecrementO
    extends graphql.MutationOptions<Mutation$ImageDecrementO> {
  Options$Mutation$ImageDecrementO({
    String? operationName,
    required Variables$Mutation$ImageDecrementO variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageDecrementO? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ImageDecrementO? onCompleted,
    graphql.OnMutationUpdate<Mutation$ImageDecrementO>? update,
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
                 data == null ? null : _parserFn$Mutation$ImageDecrementO(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationImageDecrementO,
         parserFn: _parserFn$Mutation$ImageDecrementO,
       );

  final OnMutationCompleted$Mutation$ImageDecrementO? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$ImageDecrementO
    extends graphql.WatchQueryOptions<Mutation$ImageDecrementO> {
  WatchOptions$Mutation$ImageDecrementO({
    String? operationName,
    required Variables$Mutation$ImageDecrementO variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageDecrementO? typedOptimisticResult,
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
         document: documentNodeMutationImageDecrementO,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$ImageDecrementO,
       );
}

extension ClientExtension$Mutation$ImageDecrementO on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$ImageDecrementO>> mutate$ImageDecrementO(
    Options$Mutation$ImageDecrementO options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$ImageDecrementO>
  watchMutation$ImageDecrementO(
    WatchOptions$Mutation$ImageDecrementO options,
  ) => this.watchMutation(options);
}

class Mutation$ImageDecrementO$HookResult {
  Mutation$ImageDecrementO$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$ImageDecrementO runMutation;

  final graphql.QueryResult<Mutation$ImageDecrementO> result;
}

Mutation$ImageDecrementO$HookResult useMutation$ImageDecrementO([
  WidgetOptions$Mutation$ImageDecrementO? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$ImageDecrementO(),
  );
  return Mutation$ImageDecrementO$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$ImageDecrementO>
useWatchMutation$ImageDecrementO(
  WatchOptions$Mutation$ImageDecrementO options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$ImageDecrementO
    extends graphql.MutationOptions<Mutation$ImageDecrementO> {
  WidgetOptions$Mutation$ImageDecrementO({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageDecrementO? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ImageDecrementO? onCompleted,
    graphql.OnMutationUpdate<Mutation$ImageDecrementO>? update,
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
                 data == null ? null : _parserFn$Mutation$ImageDecrementO(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationImageDecrementO,
         parserFn: _parserFn$Mutation$ImageDecrementO,
       );

  final OnMutationCompleted$Mutation$ImageDecrementO? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$ImageDecrementO =
    graphql.MultiSourceResult<Mutation$ImageDecrementO> Function(
      Variables$Mutation$ImageDecrementO, {
      Object? optimisticResult,
      Mutation$ImageDecrementO? typedOptimisticResult,
    });
typedef Builder$Mutation$ImageDecrementO = widgets.Widget Function(
  RunMutation$Mutation$ImageDecrementO,
  graphql.QueryResult<Mutation$ImageDecrementO>?,
);

class Mutation$ImageDecrementO$Widget
    extends graphql_flutter.Mutation<Mutation$ImageDecrementO> {
  Mutation$ImageDecrementO$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$ImageDecrementO? options,
    required Builder$Mutation$ImageDecrementO builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$ImageDecrementO(),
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

class Variables$Mutation$ImageResetO {
  factory Variables$Mutation$ImageResetO({required String id}) =>
      Variables$Mutation$ImageResetO._({r'id': id});

  Variables$Mutation$ImageResetO._(this._$data);

  factory Variables$Mutation$ImageResetO.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Mutation$ImageResetO._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Mutation$ImageResetO<Variables$Mutation$ImageResetO>
  get copyWith => CopyWith$Variables$Mutation$ImageResetO(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$ImageResetO ||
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

abstract class CopyWith$Variables$Mutation$ImageResetO<TRes> {
  factory CopyWith$Variables$Mutation$ImageResetO(
    Variables$Mutation$ImageResetO instance,
    TRes Function(Variables$Mutation$ImageResetO) then,
  ) = _CopyWithImpl$Variables$Mutation$ImageResetO;

  factory CopyWith$Variables$Mutation$ImageResetO.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$ImageResetO;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Mutation$ImageResetO<TRes>
    implements CopyWith$Variables$Mutation$ImageResetO<TRes> {
  _CopyWithImpl$Variables$Mutation$ImageResetO(this._instance, this._then);

  final Variables$Mutation$ImageResetO _instance;

  final TRes Function(Variables$Mutation$ImageResetO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Mutation$ImageResetO._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$ImageResetO<TRes>
    implements CopyWith$Variables$Mutation$ImageResetO<TRes> {
  _CopyWithStubImpl$Variables$Mutation$ImageResetO(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Mutation$ImageResetO {
  Mutation$ImageResetO({
    required this.imageResetO,
    this.$__typename = 'Mutation',
  });

  factory Mutation$ImageResetO.fromJson(Map<String, dynamic> json) {
    final l$imageResetO = json['imageResetO'];
    final l$$__typename = json['__typename'];
    return Mutation$ImageResetO(
      imageResetO: (l$imageResetO as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int imageResetO;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$imageResetO = imageResetO;
    _resultData['imageResetO'] = l$imageResetO;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$imageResetO = imageResetO;
    final l$$__typename = $__typename;
    return Object.hashAll([l$imageResetO, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ImageResetO || runtimeType != other.runtimeType) {
      return false;
    }
    final l$imageResetO = imageResetO;
    final lOther$imageResetO = other.imageResetO;
    if (l$imageResetO != lOther$imageResetO) {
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

extension UtilityExtension$Mutation$ImageResetO on Mutation$ImageResetO {
  CopyWith$Mutation$ImageResetO<Mutation$ImageResetO> get copyWith =>
      CopyWith$Mutation$ImageResetO(this, (i) => i);
}

abstract class CopyWith$Mutation$ImageResetO<TRes> {
  factory CopyWith$Mutation$ImageResetO(
    Mutation$ImageResetO instance,
    TRes Function(Mutation$ImageResetO) then,
  ) = _CopyWithImpl$Mutation$ImageResetO;

  factory CopyWith$Mutation$ImageResetO.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ImageResetO;

  TRes call({int? imageResetO, String? $__typename});
}

class _CopyWithImpl$Mutation$ImageResetO<TRes>
    implements CopyWith$Mutation$ImageResetO<TRes> {
  _CopyWithImpl$Mutation$ImageResetO(this._instance, this._then);

  final Mutation$ImageResetO _instance;

  final TRes Function(Mutation$ImageResetO) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? imageResetO = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ImageResetO(
      imageResetO: imageResetO == _undefined || imageResetO == null
          ? _instance.imageResetO
          : (imageResetO as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$ImageResetO<TRes>
    implements CopyWith$Mutation$ImageResetO<TRes> {
  _CopyWithStubImpl$Mutation$ImageResetO(this._res);

  TRes _res;

  call({int? imageResetO, String? $__typename}) => _res;
}

const documentNodeMutationImageResetO = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'ImageResetO'),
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
            name: NameNode(value: 'imageResetO'),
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
Mutation$ImageResetO _parserFn$Mutation$ImageResetO(
  Map<String, dynamic> data,
) => Mutation$ImageResetO.fromJson(data);
typedef OnMutationCompleted$Mutation$ImageResetO = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$ImageResetO?,
);

class Options$Mutation$ImageResetO
    extends graphql.MutationOptions<Mutation$ImageResetO> {
  Options$Mutation$ImageResetO({
    String? operationName,
    required Variables$Mutation$ImageResetO variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageResetO? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ImageResetO? onCompleted,
    graphql.OnMutationUpdate<Mutation$ImageResetO>? update,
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
                 data == null ? null : _parserFn$Mutation$ImageResetO(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationImageResetO,
         parserFn: _parserFn$Mutation$ImageResetO,
       );

  final OnMutationCompleted$Mutation$ImageResetO? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$ImageResetO
    extends graphql.WatchQueryOptions<Mutation$ImageResetO> {
  WatchOptions$Mutation$ImageResetO({
    String? operationName,
    required Variables$Mutation$ImageResetO variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageResetO? typedOptimisticResult,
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
         document: documentNodeMutationImageResetO,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$ImageResetO,
       );
}

extension ClientExtension$Mutation$ImageResetO on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$ImageResetO>> mutate$ImageResetO(
    Options$Mutation$ImageResetO options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$ImageResetO> watchMutation$ImageResetO(
    WatchOptions$Mutation$ImageResetO options,
  ) => this.watchMutation(options);
}

class Mutation$ImageResetO$HookResult {
  Mutation$ImageResetO$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$ImageResetO runMutation;

  final graphql.QueryResult<Mutation$ImageResetO> result;
}

Mutation$ImageResetO$HookResult useMutation$ImageResetO([
  WidgetOptions$Mutation$ImageResetO? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$ImageResetO(),
  );
  return Mutation$ImageResetO$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$ImageResetO> useWatchMutation$ImageResetO(
  WatchOptions$Mutation$ImageResetO options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$ImageResetO
    extends graphql.MutationOptions<Mutation$ImageResetO> {
  WidgetOptions$Mutation$ImageResetO({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ImageResetO? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ImageResetO? onCompleted,
    graphql.OnMutationUpdate<Mutation$ImageResetO>? update,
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
                 data == null ? null : _parserFn$Mutation$ImageResetO(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationImageResetO,
         parserFn: _parserFn$Mutation$ImageResetO,
       );

  final OnMutationCompleted$Mutation$ImageResetO? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$ImageResetO =
    graphql.MultiSourceResult<Mutation$ImageResetO> Function(
      Variables$Mutation$ImageResetO, {
      Object? optimisticResult,
      Mutation$ImageResetO? typedOptimisticResult,
    });
typedef Builder$Mutation$ImageResetO = widgets.Widget Function(
  RunMutation$Mutation$ImageResetO,
  graphql.QueryResult<Mutation$ImageResetO>?,
);

class Mutation$ImageResetO$Widget
    extends graphql_flutter.Mutation<Mutation$ImageResetO> {
  Mutation$ImageResetO$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$ImageResetO? options,
    required Builder$Mutation$ImageResetO builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$ImageResetO(),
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
