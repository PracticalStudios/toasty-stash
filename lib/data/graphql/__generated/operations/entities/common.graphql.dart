import '../../schema/types/filters.graphql.dart';
import '../../schema/types/performer.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$TagRef {
  Fragment$TagRef({
    required this.id,
    required this.name,
    this.image_path,
    this.$__typename = 'Tag',
  });

  factory Fragment$TagRef.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$image_path = json['image_path'];
    final l$$__typename = json['__typename'];
    return Fragment$TagRef(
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
    if (other is! Fragment$TagRef || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$TagRef on Fragment$TagRef {
  CopyWith$Fragment$TagRef<Fragment$TagRef> get copyWith =>
      CopyWith$Fragment$TagRef(this, (i) => i);
}

abstract class CopyWith$Fragment$TagRef<TRes> {
  factory CopyWith$Fragment$TagRef(
    Fragment$TagRef instance,
    TRes Function(Fragment$TagRef) then,
  ) = _CopyWithImpl$Fragment$TagRef;

  factory CopyWith$Fragment$TagRef.stub(TRes res) =
      _CopyWithStubImpl$Fragment$TagRef;

  TRes call({
    String? id,
    String? name,
    String? image_path,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$TagRef<TRes>
    implements CopyWith$Fragment$TagRef<TRes> {
  _CopyWithImpl$Fragment$TagRef(this._instance, this._then);

  final Fragment$TagRef _instance;

  final TRes Function(Fragment$TagRef) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? image_path = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$TagRef(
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

class _CopyWithStubImpl$Fragment$TagRef<TRes>
    implements CopyWith$Fragment$TagRef<TRes> {
  _CopyWithStubImpl$Fragment$TagRef(this._res);

  TRes _res;

  call({String? id, String? name, String? image_path, String? $__typename}) =>
      _res;
}

const fragmentDefinitionTagRef = FragmentDefinitionNode(
  name: NameNode(value: 'TagRef'),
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
);
const documentNodeFragmentTagRef = DocumentNode(
  definitions: [fragmentDefinitionTagRef],
);

extension ClientExtension$Fragment$TagRef on graphql.GraphQLClient {
  void writeFragment$TagRef({
    required Fragment$TagRef data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'TagRef',
        document: documentNodeFragmentTagRef,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$TagRef? readFragment$TagRef({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'TagRef',
          document: documentNodeFragmentTagRef,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$TagRef.fromJson(result);
  }
}

class Fragment$StudioRef {
  Fragment$StudioRef({
    required this.id,
    required this.name,
    this.image_path,
    this.$__typename = 'Studio',
  });

  factory Fragment$StudioRef.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$image_path = json['image_path'];
    final l$$__typename = json['__typename'];
    return Fragment$StudioRef(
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
    if (other is! Fragment$StudioRef || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$StudioRef on Fragment$StudioRef {
  CopyWith$Fragment$StudioRef<Fragment$StudioRef> get copyWith =>
      CopyWith$Fragment$StudioRef(this, (i) => i);
}

abstract class CopyWith$Fragment$StudioRef<TRes> {
  factory CopyWith$Fragment$StudioRef(
    Fragment$StudioRef instance,
    TRes Function(Fragment$StudioRef) then,
  ) = _CopyWithImpl$Fragment$StudioRef;

  factory CopyWith$Fragment$StudioRef.stub(TRes res) =
      _CopyWithStubImpl$Fragment$StudioRef;

  TRes call({
    String? id,
    String? name,
    String? image_path,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$StudioRef<TRes>
    implements CopyWith$Fragment$StudioRef<TRes> {
  _CopyWithImpl$Fragment$StudioRef(this._instance, this._then);

  final Fragment$StudioRef _instance;

  final TRes Function(Fragment$StudioRef) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? image_path = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$StudioRef(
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

class _CopyWithStubImpl$Fragment$StudioRef<TRes>
    implements CopyWith$Fragment$StudioRef<TRes> {
  _CopyWithStubImpl$Fragment$StudioRef(this._res);

  TRes _res;

  call({String? id, String? name, String? image_path, String? $__typename}) =>
      _res;
}

const fragmentDefinitionStudioRef = FragmentDefinitionNode(
  name: NameNode(value: 'StudioRef'),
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
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentStudioRef = DocumentNode(
  definitions: [fragmentDefinitionStudioRef],
);

extension ClientExtension$Fragment$StudioRef on graphql.GraphQLClient {
  void writeFragment$StudioRef({
    required Fragment$StudioRef data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'StudioRef',
        document: documentNodeFragmentStudioRef,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$StudioRef? readFragment$StudioRef({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'StudioRef',
          document: documentNodeFragmentStudioRef,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$StudioRef.fromJson(result);
  }
}

class Fragment$PerformerRef {
  Fragment$PerformerRef({
    required this.id,
    required this.name,
    this.disambiguation,
    this.gender,
    required this.favorite,
    this.image_path,
    this.$__typename = 'Performer',
  });

  factory Fragment$PerformerRef.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$disambiguation = json['disambiguation'];
    final l$gender = json['gender'];
    final l$favorite = json['favorite'];
    final l$image_path = json['image_path'];
    final l$$__typename = json['__typename'];
    return Fragment$PerformerRef(
      id: (l$id as String),
      name: (l$name as String),
      disambiguation: (l$disambiguation as String?),
      gender: l$gender == null
          ? null
          : fromJson$Enum$GenderEnum((l$gender as String)),
      favorite: (l$favorite as bool),
      image_path: (l$image_path as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? disambiguation;

  final Enum$GenderEnum? gender;

  final bool favorite;

  final String? image_path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$disambiguation = disambiguation;
    _resultData['disambiguation'] = l$disambiguation;
    final l$gender = gender;
    _resultData['gender'] = l$gender == null
        ? null
        : toJson$Enum$GenderEnum(l$gender);
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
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
    final l$disambiguation = disambiguation;
    final l$gender = gender;
    final l$favorite = favorite;
    final l$image_path = image_path;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$disambiguation,
      l$gender,
      l$favorite,
      l$image_path,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$PerformerRef || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$PerformerRef on Fragment$PerformerRef {
  CopyWith$Fragment$PerformerRef<Fragment$PerformerRef> get copyWith =>
      CopyWith$Fragment$PerformerRef(this, (i) => i);
}

abstract class CopyWith$Fragment$PerformerRef<TRes> {
  factory CopyWith$Fragment$PerformerRef(
    Fragment$PerformerRef instance,
    TRes Function(Fragment$PerformerRef) then,
  ) = _CopyWithImpl$Fragment$PerformerRef;

  factory CopyWith$Fragment$PerformerRef.stub(TRes res) =
      _CopyWithStubImpl$Fragment$PerformerRef;

  TRes call({
    String? id,
    String? name,
    String? disambiguation,
    Enum$GenderEnum? gender,
    bool? favorite,
    String? image_path,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$PerformerRef<TRes>
    implements CopyWith$Fragment$PerformerRef<TRes> {
  _CopyWithImpl$Fragment$PerformerRef(this._instance, this._then);

  final Fragment$PerformerRef _instance;

  final TRes Function(Fragment$PerformerRef) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? disambiguation = _undefined,
    Object? gender = _undefined,
    Object? favorite = _undefined,
    Object? image_path = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$PerformerRef(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      disambiguation: disambiguation == _undefined
          ? _instance.disambiguation
          : (disambiguation as String?),
      gender: gender == _undefined
          ? _instance.gender
          : (gender as Enum$GenderEnum?),
      favorite: favorite == _undefined || favorite == null
          ? _instance.favorite
          : (favorite as bool),
      image_path: image_path == _undefined
          ? _instance.image_path
          : (image_path as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$PerformerRef<TRes>
    implements CopyWith$Fragment$PerformerRef<TRes> {
  _CopyWithStubImpl$Fragment$PerformerRef(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? disambiguation,
    Enum$GenderEnum? gender,
    bool? favorite,
    String? image_path,
    String? $__typename,
  }) => _res;
}

const fragmentDefinitionPerformerRef = FragmentDefinitionNode(
  name: NameNode(value: 'PerformerRef'),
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
        name: NameNode(value: 'gender'),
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
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentPerformerRef = DocumentNode(
  definitions: [fragmentDefinitionPerformerRef],
);

extension ClientExtension$Fragment$PerformerRef on graphql.GraphQLClient {
  void writeFragment$PerformerRef({
    required Fragment$PerformerRef data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'PerformerRef',
        document: documentNodeFragmentPerformerRef,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$PerformerRef? readFragment$PerformerRef({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'PerformerRef',
          document: documentNodeFragmentPerformerRef,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$PerformerRef.fromJson(result);
  }
}

class Fragment$GalleryRef {
  Fragment$GalleryRef({
    required this.id,
    this.title,
    required this.paths,
    required this.files,
    this.folder,
    this.$__typename = 'Gallery',
  });

  factory Fragment$GalleryRef.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$paths = json['paths'];
    final l$files = json['files'];
    final l$folder = json['folder'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryRef(
      id: (l$id as String),
      title: (l$title as String?),
      paths: Fragment$GalleryRef$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      files: (l$files as List<dynamic>)
          .map(
            (e) =>
                Fragment$GalleryRef$files.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      folder: l$folder == null
          ? null
          : Fragment$GalleryRef$folder.fromJson(
              (l$folder as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final Fragment$GalleryRef$paths paths;

  final List<Fragment$GalleryRef$files> files;

  final Fragment$GalleryRef$folder? folder;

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
    final l$paths = paths;
    final l$files = files;
    final l$folder = folder;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$paths,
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
    if (other is! Fragment$GalleryRef || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$GalleryRef on Fragment$GalleryRef {
  CopyWith$Fragment$GalleryRef<Fragment$GalleryRef> get copyWith =>
      CopyWith$Fragment$GalleryRef(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryRef<TRes> {
  factory CopyWith$Fragment$GalleryRef(
    Fragment$GalleryRef instance,
    TRes Function(Fragment$GalleryRef) then,
  ) = _CopyWithImpl$Fragment$GalleryRef;

  factory CopyWith$Fragment$GalleryRef.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryRef;

  TRes call({
    String? id,
    String? title,
    Fragment$GalleryRef$paths? paths,
    List<Fragment$GalleryRef$files>? files,
    Fragment$GalleryRef$folder? folder,
    String? $__typename,
  });
  CopyWith$Fragment$GalleryRef$paths<TRes> get paths;
  TRes files(
    Iterable<Fragment$GalleryRef$files> Function(
      Iterable<CopyWith$Fragment$GalleryRef$files<Fragment$GalleryRef$files>>,
    )
    _fn,
  );
  CopyWith$Fragment$GalleryRef$folder<TRes> get folder;
}

class _CopyWithImpl$Fragment$GalleryRef<TRes>
    implements CopyWith$Fragment$GalleryRef<TRes> {
  _CopyWithImpl$Fragment$GalleryRef(this._instance, this._then);

  final Fragment$GalleryRef _instance;

  final TRes Function(Fragment$GalleryRef) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? paths = _undefined,
    Object? files = _undefined,
    Object? folder = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryRef(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Fragment$GalleryRef$paths),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Fragment$GalleryRef$files>),
      folder: folder == _undefined
          ? _instance.folder
          : (folder as Fragment$GalleryRef$folder?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$GalleryRef$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Fragment$GalleryRef$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  TRes files(
    Iterable<Fragment$GalleryRef$files> Function(
      Iterable<CopyWith$Fragment$GalleryRef$files<Fragment$GalleryRef$files>>,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Fragment$GalleryRef$files(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Fragment$GalleryRef$folder<TRes> get folder {
    final local$folder = _instance.folder;
    return local$folder == null
        ? CopyWith$Fragment$GalleryRef$folder.stub(_then(_instance))
        : CopyWith$Fragment$GalleryRef$folder(
            local$folder,
            (e) => call(folder: e),
          );
  }
}

class _CopyWithStubImpl$Fragment$GalleryRef<TRes>
    implements CopyWith$Fragment$GalleryRef<TRes> {
  _CopyWithStubImpl$Fragment$GalleryRef(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    Fragment$GalleryRef$paths? paths,
    List<Fragment$GalleryRef$files>? files,
    Fragment$GalleryRef$folder? folder,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$GalleryRef$paths<TRes> get paths =>
      CopyWith$Fragment$GalleryRef$paths.stub(_res);

  files(_fn) => _res;

  CopyWith$Fragment$GalleryRef$folder<TRes> get folder =>
      CopyWith$Fragment$GalleryRef$folder.stub(_res);
}

const fragmentDefinitionGalleryRef = FragmentDefinitionNode(
  name: NameNode(value: 'GalleryRef'),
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
const documentNodeFragmentGalleryRef = DocumentNode(
  definitions: [fragmentDefinitionGalleryRef],
);

extension ClientExtension$Fragment$GalleryRef on graphql.GraphQLClient {
  void writeFragment$GalleryRef({
    required Fragment$GalleryRef data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'GalleryRef',
        document: documentNodeFragmentGalleryRef,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$GalleryRef? readFragment$GalleryRef({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'GalleryRef',
          document: documentNodeFragmentGalleryRef,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$GalleryRef.fromJson(result);
  }
}

class Fragment$GalleryRef$paths {
  Fragment$GalleryRef$paths({
    required this.cover,
    this.$__typename = 'GalleryPathsType',
  });

  factory Fragment$GalleryRef$paths.fromJson(Map<String, dynamic> json) {
    final l$cover = json['cover'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryRef$paths(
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
    if (other is! Fragment$GalleryRef$paths ||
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

extension UtilityExtension$Fragment$GalleryRef$paths
    on Fragment$GalleryRef$paths {
  CopyWith$Fragment$GalleryRef$paths<Fragment$GalleryRef$paths> get copyWith =>
      CopyWith$Fragment$GalleryRef$paths(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryRef$paths<TRes> {
  factory CopyWith$Fragment$GalleryRef$paths(
    Fragment$GalleryRef$paths instance,
    TRes Function(Fragment$GalleryRef$paths) then,
  ) = _CopyWithImpl$Fragment$GalleryRef$paths;

  factory CopyWith$Fragment$GalleryRef$paths.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryRef$paths;

  TRes call({String? cover, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryRef$paths<TRes>
    implements CopyWith$Fragment$GalleryRef$paths<TRes> {
  _CopyWithImpl$Fragment$GalleryRef$paths(this._instance, this._then);

  final Fragment$GalleryRef$paths _instance;

  final TRes Function(Fragment$GalleryRef$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? cover = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$GalleryRef$paths(
          cover: cover == _undefined || cover == null
              ? _instance.cover
              : (cover as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$GalleryRef$paths<TRes>
    implements CopyWith$Fragment$GalleryRef$paths<TRes> {
  _CopyWithStubImpl$Fragment$GalleryRef$paths(this._res);

  TRes _res;

  call({String? cover, String? $__typename}) => _res;
}

class Fragment$GalleryRef$files {
  Fragment$GalleryRef$files({
    required this.basename,
    this.$__typename = 'GalleryFile',
  });

  factory Fragment$GalleryRef$files.fromJson(Map<String, dynamic> json) {
    final l$basename = json['basename'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryRef$files(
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
    if (other is! Fragment$GalleryRef$files ||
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

extension UtilityExtension$Fragment$GalleryRef$files
    on Fragment$GalleryRef$files {
  CopyWith$Fragment$GalleryRef$files<Fragment$GalleryRef$files> get copyWith =>
      CopyWith$Fragment$GalleryRef$files(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryRef$files<TRes> {
  factory CopyWith$Fragment$GalleryRef$files(
    Fragment$GalleryRef$files instance,
    TRes Function(Fragment$GalleryRef$files) then,
  ) = _CopyWithImpl$Fragment$GalleryRef$files;

  factory CopyWith$Fragment$GalleryRef$files.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryRef$files;

  TRes call({String? basename, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryRef$files<TRes>
    implements CopyWith$Fragment$GalleryRef$files<TRes> {
  _CopyWithImpl$Fragment$GalleryRef$files(this._instance, this._then);

  final Fragment$GalleryRef$files _instance;

  final TRes Function(Fragment$GalleryRef$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? basename = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GalleryRef$files(
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GalleryRef$files<TRes>
    implements CopyWith$Fragment$GalleryRef$files<TRes> {
  _CopyWithStubImpl$Fragment$GalleryRef$files(this._res);

  TRes _res;

  call({String? basename, String? $__typename}) => _res;
}

class Fragment$GalleryRef$folder {
  Fragment$GalleryRef$folder({required this.path, this.$__typename = 'Folder'});

  factory Fragment$GalleryRef$folder.fromJson(Map<String, dynamic> json) {
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryRef$folder(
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
    if (other is! Fragment$GalleryRef$folder ||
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

extension UtilityExtension$Fragment$GalleryRef$folder
    on Fragment$GalleryRef$folder {
  CopyWith$Fragment$GalleryRef$folder<Fragment$GalleryRef$folder>
  get copyWith => CopyWith$Fragment$GalleryRef$folder(this, (i) => i);
}

abstract class CopyWith$Fragment$GalleryRef$folder<TRes> {
  factory CopyWith$Fragment$GalleryRef$folder(
    Fragment$GalleryRef$folder instance,
    TRes Function(Fragment$GalleryRef$folder) then,
  ) = _CopyWithImpl$Fragment$GalleryRef$folder;

  factory CopyWith$Fragment$GalleryRef$folder.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GalleryRef$folder;

  TRes call({String? path, String? $__typename});
}

class _CopyWithImpl$Fragment$GalleryRef$folder<TRes>
    implements CopyWith$Fragment$GalleryRef$folder<TRes> {
  _CopyWithImpl$Fragment$GalleryRef$folder(this._instance, this._then);

  final Fragment$GalleryRef$folder _instance;

  final TRes Function(Fragment$GalleryRef$folder) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$GalleryRef$folder(
          path: path == _undefined || path == null
              ? _instance.path
              : (path as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$GalleryRef$folder<TRes>
    implements CopyWith$Fragment$GalleryRef$folder<TRes> {
  _CopyWithStubImpl$Fragment$GalleryRef$folder(this._res);

  TRes _res;

  call({String? path, String? $__typename}) => _res;
}

class Fragment$GroupRef {
  Fragment$GroupRef({
    required this.id,
    required this.name,
    this.front_image_path,
    this.$__typename = 'Group',
  });

  factory Fragment$GroupRef.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$front_image_path = json['front_image_path'];
    final l$$__typename = json['__typename'];
    return Fragment$GroupRef(
      id: (l$id as String),
      name: (l$name as String),
      front_image_path: (l$front_image_path as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? front_image_path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$front_image_path = front_image_path;
    _resultData['front_image_path'] = l$front_image_path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$front_image_path = front_image_path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$front_image_path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GroupRef || runtimeType != other.runtimeType) {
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
    final l$front_image_path = front_image_path;
    final lOther$front_image_path = other.front_image_path;
    if (l$front_image_path != lOther$front_image_path) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$GroupRef on Fragment$GroupRef {
  CopyWith$Fragment$GroupRef<Fragment$GroupRef> get copyWith =>
      CopyWith$Fragment$GroupRef(this, (i) => i);
}

abstract class CopyWith$Fragment$GroupRef<TRes> {
  factory CopyWith$Fragment$GroupRef(
    Fragment$GroupRef instance,
    TRes Function(Fragment$GroupRef) then,
  ) = _CopyWithImpl$Fragment$GroupRef;

  factory CopyWith$Fragment$GroupRef.stub(TRes res) =
      _CopyWithStubImpl$Fragment$GroupRef;

  TRes call({
    String? id,
    String? name,
    String? front_image_path,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$GroupRef<TRes>
    implements CopyWith$Fragment$GroupRef<TRes> {
  _CopyWithImpl$Fragment$GroupRef(this._instance, this._then);

  final Fragment$GroupRef _instance;

  final TRes Function(Fragment$GroupRef) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? front_image_path = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$GroupRef(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      front_image_path: front_image_path == _undefined
          ? _instance.front_image_path
          : (front_image_path as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$GroupRef<TRes>
    implements CopyWith$Fragment$GroupRef<TRes> {
  _CopyWithStubImpl$Fragment$GroupRef(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? front_image_path,
    String? $__typename,
  }) => _res;
}

const fragmentDefinitionGroupRef = FragmentDefinitionNode(
  name: NameNode(value: 'GroupRef'),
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
        name: NameNode(value: 'front_image_path'),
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
const documentNodeFragmentGroupRef = DocumentNode(
  definitions: [fragmentDefinitionGroupRef],
);

extension ClientExtension$Fragment$GroupRef on graphql.GraphQLClient {
  void writeFragment$GroupRef({
    required Fragment$GroupRef data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'GroupRef',
        document: documentNodeFragmentGroupRef,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$GroupRef? readFragment$GroupRef({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'GroupRef',
          document: documentNodeFragmentGroupRef,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$GroupRef.fromJson(result);
  }
}

class Fragment$StashIdFields {
  Fragment$StashIdFields({
    required this.endpoint,
    required this.stash_id,
    required this.updated_at,
    this.$__typename = 'StashID',
  });

  factory Fragment$StashIdFields.fromJson(Map<String, dynamic> json) {
    final l$endpoint = json['endpoint'];
    final l$stash_id = json['stash_id'];
    final l$updated_at = json['updated_at'];
    final l$$__typename = json['__typename'];
    return Fragment$StashIdFields(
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
    if (other is! Fragment$StashIdFields || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$StashIdFields on Fragment$StashIdFields {
  CopyWith$Fragment$StashIdFields<Fragment$StashIdFields> get copyWith =>
      CopyWith$Fragment$StashIdFields(this, (i) => i);
}

abstract class CopyWith$Fragment$StashIdFields<TRes> {
  factory CopyWith$Fragment$StashIdFields(
    Fragment$StashIdFields instance,
    TRes Function(Fragment$StashIdFields) then,
  ) = _CopyWithImpl$Fragment$StashIdFields;

  factory CopyWith$Fragment$StashIdFields.stub(TRes res) =
      _CopyWithStubImpl$Fragment$StashIdFields;

  TRes call({
    String? endpoint,
    String? stash_id,
    DateTime? updated_at,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$StashIdFields<TRes>
    implements CopyWith$Fragment$StashIdFields<TRes> {
  _CopyWithImpl$Fragment$StashIdFields(this._instance, this._then);

  final Fragment$StashIdFields _instance;

  final TRes Function(Fragment$StashIdFields) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? endpoint = _undefined,
    Object? stash_id = _undefined,
    Object? updated_at = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$StashIdFields(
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

class _CopyWithStubImpl$Fragment$StashIdFields<TRes>
    implements CopyWith$Fragment$StashIdFields<TRes> {
  _CopyWithStubImpl$Fragment$StashIdFields(this._res);

  TRes _res;

  call({
    String? endpoint,
    String? stash_id,
    DateTime? updated_at,
    String? $__typename,
  }) => _res;
}

const fragmentDefinitionStashIdFields = FragmentDefinitionNode(
  name: NameNode(value: 'StashIdFields'),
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
const documentNodeFragmentStashIdFields = DocumentNode(
  definitions: [fragmentDefinitionStashIdFields],
);

extension ClientExtension$Fragment$StashIdFields on graphql.GraphQLClient {
  void writeFragment$StashIdFields({
    required Fragment$StashIdFields data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'StashIdFields',
        document: documentNodeFragmentStashIdFields,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$StashIdFields? readFragment$StashIdFields({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'StashIdFields',
          document: documentNodeFragmentStashIdFields,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$StashIdFields.fromJson(result);
  }
}

class Fragment$FolderFields {
  Fragment$FolderFields({
    required this.id,
    required this.path,
    this.$__typename = 'Folder',
  });

  factory Fragment$FolderFields.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$FolderFields(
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
    if (other is! Fragment$FolderFields || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Fragment$FolderFields on Fragment$FolderFields {
  CopyWith$Fragment$FolderFields<Fragment$FolderFields> get copyWith =>
      CopyWith$Fragment$FolderFields(this, (i) => i);
}

abstract class CopyWith$Fragment$FolderFields<TRes> {
  factory CopyWith$Fragment$FolderFields(
    Fragment$FolderFields instance,
    TRes Function(Fragment$FolderFields) then,
  ) = _CopyWithImpl$Fragment$FolderFields;

  factory CopyWith$Fragment$FolderFields.stub(TRes res) =
      _CopyWithStubImpl$Fragment$FolderFields;

  TRes call({String? id, String? path, String? $__typename});
}

class _CopyWithImpl$Fragment$FolderFields<TRes>
    implements CopyWith$Fragment$FolderFields<TRes> {
  _CopyWithImpl$Fragment$FolderFields(this._instance, this._then);

  final Fragment$FolderFields _instance;

  final TRes Function(Fragment$FolderFields) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? path = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$FolderFields(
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

class _CopyWithStubImpl$Fragment$FolderFields<TRes>
    implements CopyWith$Fragment$FolderFields<TRes> {
  _CopyWithStubImpl$Fragment$FolderFields(this._res);

  TRes _res;

  call({String? id, String? path, String? $__typename}) => _res;
}

const fragmentDefinitionFolderFields = FragmentDefinitionNode(
  name: NameNode(value: 'FolderFields'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Folder'), isNonNull: false),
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
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentFolderFields = DocumentNode(
  definitions: [fragmentDefinitionFolderFields],
);

extension ClientExtension$Fragment$FolderFields on graphql.GraphQLClient {
  void writeFragment$FolderFields({
    required Fragment$FolderFields data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'FolderFields',
        document: documentNodeFragmentFolderFields,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$FolderFields? readFragment$FolderFields({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'FolderFields',
          document: documentNodeFragmentFolderFields,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$FolderFields.fromJson(result);
  }
}

class Fragment$VideoFileFields {
  Fragment$VideoFileFields({
    required this.id,
    required this.path,
    required this.basename,
    required this.format,
    required this.width,
    required this.height,
    required this.duration,
    required this.video_codec,
    required this.audio_codec,
    required this.frame_rate,
    required this.bit_rate,
    required this.size,
    required this.mod_time,
    required this.fingerprints,
    required this.parent_folder,
    this.$__typename = 'VideoFile',
  });

  factory Fragment$VideoFileFields.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$path = json['path'];
    final l$basename = json['basename'];
    final l$format = json['format'];
    final l$width = json['width'];
    final l$height = json['height'];
    final l$duration = json['duration'];
    final l$video_codec = json['video_codec'];
    final l$audio_codec = json['audio_codec'];
    final l$frame_rate = json['frame_rate'];
    final l$bit_rate = json['bit_rate'];
    final l$size = json['size'];
    final l$mod_time = json['mod_time'];
    final l$fingerprints = json['fingerprints'];
    final l$parent_folder = json['parent_folder'];
    final l$$__typename = json['__typename'];
    return Fragment$VideoFileFields(
      id: (l$id as String),
      path: (l$path as String),
      basename: (l$basename as String),
      format: (l$format as String),
      width: (l$width as int),
      height: (l$height as int),
      duration: (l$duration as num).toDouble(),
      video_codec: (l$video_codec as String),
      audio_codec: (l$audio_codec as String),
      frame_rate: (l$frame_rate as num).toDouble(),
      bit_rate: (l$bit_rate as int),
      size: int64FromJson(l$size),
      mod_time: timeFromJson(l$mod_time),
      fingerprints: (l$fingerprints as List<dynamic>)
          .map(
            (e) => Fragment$VideoFileFields$fingerprints.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      parent_folder: Fragment$FolderFields.fromJson(
        (l$parent_folder as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String path;

  final String basename;

  final String format;

  final int width;

  final int height;

  final double duration;

  final String video_codec;

  final String audio_codec;

  final double frame_rate;

  final int bit_rate;

  final int size;

  final DateTime mod_time;

  final List<Fragment$VideoFileFields$fingerprints> fingerprints;

  final Fragment$FolderFields parent_folder;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$path = path;
    _resultData['path'] = l$path;
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$format = format;
    _resultData['format'] = l$format;
    final l$width = width;
    _resultData['width'] = l$width;
    final l$height = height;
    _resultData['height'] = l$height;
    final l$duration = duration;
    _resultData['duration'] = l$duration;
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
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$path = path;
    final l$basename = basename;
    final l$format = format;
    final l$width = width;
    final l$height = height;
    final l$duration = duration;
    final l$video_codec = video_codec;
    final l$audio_codec = audio_codec;
    final l$frame_rate = frame_rate;
    final l$bit_rate = bit_rate;
    final l$size = size;
    final l$mod_time = mod_time;
    final l$fingerprints = fingerprints;
    final l$parent_folder = parent_folder;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$path,
      l$basename,
      l$format,
      l$width,
      l$height,
      l$duration,
      l$video_codec,
      l$audio_codec,
      l$frame_rate,
      l$bit_rate,
      l$size,
      l$mod_time,
      Object.hashAll(l$fingerprints.map((v) => v)),
      l$parent_folder,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$VideoFileFields ||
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
    final l$basename = basename;
    final lOther$basename = other.basename;
    if (l$basename != lOther$basename) {
      return false;
    }
    final l$format = format;
    final lOther$format = other.format;
    if (l$format != lOther$format) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$VideoFileFields
    on Fragment$VideoFileFields {
  CopyWith$Fragment$VideoFileFields<Fragment$VideoFileFields> get copyWith =>
      CopyWith$Fragment$VideoFileFields(this, (i) => i);
}

abstract class CopyWith$Fragment$VideoFileFields<TRes> {
  factory CopyWith$Fragment$VideoFileFields(
    Fragment$VideoFileFields instance,
    TRes Function(Fragment$VideoFileFields) then,
  ) = _CopyWithImpl$Fragment$VideoFileFields;

  factory CopyWith$Fragment$VideoFileFields.stub(TRes res) =
      _CopyWithStubImpl$Fragment$VideoFileFields;

  TRes call({
    String? id,
    String? path,
    String? basename,
    String? format,
    int? width,
    int? height,
    double? duration,
    String? video_codec,
    String? audio_codec,
    double? frame_rate,
    int? bit_rate,
    int? size,
    DateTime? mod_time,
    List<Fragment$VideoFileFields$fingerprints>? fingerprints,
    Fragment$FolderFields? parent_folder,
    String? $__typename,
  });
  TRes fingerprints(
    Iterable<Fragment$VideoFileFields$fingerprints> Function(
      Iterable<
        CopyWith$Fragment$VideoFileFields$fingerprints<
          Fragment$VideoFileFields$fingerprints
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$FolderFields<TRes> get parent_folder;
}

class _CopyWithImpl$Fragment$VideoFileFields<TRes>
    implements CopyWith$Fragment$VideoFileFields<TRes> {
  _CopyWithImpl$Fragment$VideoFileFields(this._instance, this._then);

  final Fragment$VideoFileFields _instance;

  final TRes Function(Fragment$VideoFileFields) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? path = _undefined,
    Object? basename = _undefined,
    Object? format = _undefined,
    Object? width = _undefined,
    Object? height = _undefined,
    Object? duration = _undefined,
    Object? video_codec = _undefined,
    Object? audio_codec = _undefined,
    Object? frame_rate = _undefined,
    Object? bit_rate = _undefined,
    Object? size = _undefined,
    Object? mod_time = _undefined,
    Object? fingerprints = _undefined,
    Object? parent_folder = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$VideoFileFields(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      format: format == _undefined || format == null
          ? _instance.format
          : (format as String),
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
          : (fingerprints as List<Fragment$VideoFileFields$fingerprints>),
      parent_folder: parent_folder == _undefined || parent_folder == null
          ? _instance.parent_folder
          : (parent_folder as Fragment$FolderFields),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes fingerprints(
    Iterable<Fragment$VideoFileFields$fingerprints> Function(
      Iterable<
        CopyWith$Fragment$VideoFileFields$fingerprints<
          Fragment$VideoFileFields$fingerprints
        >
      >,
    )
    _fn,
  ) => call(
    fingerprints: _fn(
      _instance.fingerprints.map(
        (e) => CopyWith$Fragment$VideoFileFields$fingerprints(e, (i) => i),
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

class _CopyWithStubImpl$Fragment$VideoFileFields<TRes>
    implements CopyWith$Fragment$VideoFileFields<TRes> {
  _CopyWithStubImpl$Fragment$VideoFileFields(this._res);

  TRes _res;

  call({
    String? id,
    String? path,
    String? basename,
    String? format,
    int? width,
    int? height,
    double? duration,
    String? video_codec,
    String? audio_codec,
    double? frame_rate,
    int? bit_rate,
    int? size,
    DateTime? mod_time,
    List<Fragment$VideoFileFields$fingerprints>? fingerprints,
    Fragment$FolderFields? parent_folder,
    String? $__typename,
  }) => _res;

  fingerprints(_fn) => _res;

  CopyWith$Fragment$FolderFields<TRes> get parent_folder =>
      CopyWith$Fragment$FolderFields.stub(_res);
}

const fragmentDefinitionVideoFileFields = FragmentDefinitionNode(
  name: NameNode(value: 'VideoFileFields'),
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
        name: NameNode(value: 'basename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'format'),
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
        name: NameNode(value: 'audio_codec'),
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
        name: NameNode(value: 'bit_rate'),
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
);
const documentNodeFragmentVideoFileFields = DocumentNode(
  definitions: [
    fragmentDefinitionVideoFileFields,
    fragmentDefinitionFolderFields,
  ],
);

extension ClientExtension$Fragment$VideoFileFields on graphql.GraphQLClient {
  void writeFragment$VideoFileFields({
    required Fragment$VideoFileFields data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'VideoFileFields',
        document: documentNodeFragmentVideoFileFields,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$VideoFileFields? readFragment$VideoFileFields({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'VideoFileFields',
          document: documentNodeFragmentVideoFileFields,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$VideoFileFields.fromJson(result);
  }
}

class Fragment$VideoFileFields$fingerprints {
  Fragment$VideoFileFields$fingerprints({
    required this.type,
    required this.value,
    this.$__typename = 'Fingerprint',
  });

  factory Fragment$VideoFileFields$fingerprints.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$type = json['type'];
    final l$value = json['value'];
    final l$$__typename = json['__typename'];
    return Fragment$VideoFileFields$fingerprints(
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
    if (other is! Fragment$VideoFileFields$fingerprints ||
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

extension UtilityExtension$Fragment$VideoFileFields$fingerprints
    on Fragment$VideoFileFields$fingerprints {
  CopyWith$Fragment$VideoFileFields$fingerprints<
    Fragment$VideoFileFields$fingerprints
  >
  get copyWith =>
      CopyWith$Fragment$VideoFileFields$fingerprints(this, (i) => i);
}

abstract class CopyWith$Fragment$VideoFileFields$fingerprints<TRes> {
  factory CopyWith$Fragment$VideoFileFields$fingerprints(
    Fragment$VideoFileFields$fingerprints instance,
    TRes Function(Fragment$VideoFileFields$fingerprints) then,
  ) = _CopyWithImpl$Fragment$VideoFileFields$fingerprints;

  factory CopyWith$Fragment$VideoFileFields$fingerprints.stub(TRes res) =
      _CopyWithStubImpl$Fragment$VideoFileFields$fingerprints;

  TRes call({String? type, String? value, String? $__typename});
}

class _CopyWithImpl$Fragment$VideoFileFields$fingerprints<TRes>
    implements CopyWith$Fragment$VideoFileFields$fingerprints<TRes> {
  _CopyWithImpl$Fragment$VideoFileFields$fingerprints(
    this._instance,
    this._then,
  );

  final Fragment$VideoFileFields$fingerprints _instance;

  final TRes Function(Fragment$VideoFileFields$fingerprints) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? type = _undefined,
    Object? value = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$VideoFileFields$fingerprints(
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

class _CopyWithStubImpl$Fragment$VideoFileFields$fingerprints<TRes>
    implements CopyWith$Fragment$VideoFileFields$fingerprints<TRes> {
  _CopyWithStubImpl$Fragment$VideoFileFields$fingerprints(this._res);

  TRes _res;

  call({String? type, String? value, String? $__typename}) => _res;
}

class Fragment$ImageFileFields {
  Fragment$ImageFileFields({
    required this.id,
    required this.path,
    required this.basename,
    required this.format,
    required this.width,
    required this.height,
    required this.size,
    required this.mod_time,
    required this.fingerprints,
    required this.parent_folder,
    this.$__typename = 'ImageFile',
  });

  factory Fragment$ImageFileFields.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$path = json['path'];
    final l$basename = json['basename'];
    final l$format = json['format'];
    final l$width = json['width'];
    final l$height = json['height'];
    final l$size = json['size'];
    final l$mod_time = json['mod_time'];
    final l$fingerprints = json['fingerprints'];
    final l$parent_folder = json['parent_folder'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageFileFields(
      id: (l$id as String),
      path: (l$path as String),
      basename: (l$basename as String),
      format: (l$format as String),
      width: (l$width as int),
      height: (l$height as int),
      size: int64FromJson(l$size),
      mod_time: timeFromJson(l$mod_time),
      fingerprints: (l$fingerprints as List<dynamic>)
          .map(
            (e) => Fragment$ImageFileFields$fingerprints.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      parent_folder: Fragment$FolderFields.fromJson(
        (l$parent_folder as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String path;

  final String basename;

  final String format;

  final int width;

  final int height;

  final int size;

  final DateTime mod_time;

  final List<Fragment$ImageFileFields$fingerprints> fingerprints;

  final Fragment$FolderFields parent_folder;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$path = path;
    _resultData['path'] = l$path;
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$format = format;
    _resultData['format'] = l$format;
    final l$width = width;
    _resultData['width'] = l$width;
    final l$height = height;
    _resultData['height'] = l$height;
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
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$path = path;
    final l$basename = basename;
    final l$format = format;
    final l$width = width;
    final l$height = height;
    final l$size = size;
    final l$mod_time = mod_time;
    final l$fingerprints = fingerprints;
    final l$parent_folder = parent_folder;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$path,
      l$basename,
      l$format,
      l$width,
      l$height,
      l$size,
      l$mod_time,
      Object.hashAll(l$fingerprints.map((v) => v)),
      l$parent_folder,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ImageFileFields ||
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
    final l$basename = basename;
    final lOther$basename = other.basename;
    if (l$basename != lOther$basename) {
      return false;
    }
    final l$format = format;
    final lOther$format = other.format;
    if (l$format != lOther$format) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$ImageFileFields
    on Fragment$ImageFileFields {
  CopyWith$Fragment$ImageFileFields<Fragment$ImageFileFields> get copyWith =>
      CopyWith$Fragment$ImageFileFields(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageFileFields<TRes> {
  factory CopyWith$Fragment$ImageFileFields(
    Fragment$ImageFileFields instance,
    TRes Function(Fragment$ImageFileFields) then,
  ) = _CopyWithImpl$Fragment$ImageFileFields;

  factory CopyWith$Fragment$ImageFileFields.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageFileFields;

  TRes call({
    String? id,
    String? path,
    String? basename,
    String? format,
    int? width,
    int? height,
    int? size,
    DateTime? mod_time,
    List<Fragment$ImageFileFields$fingerprints>? fingerprints,
    Fragment$FolderFields? parent_folder,
    String? $__typename,
  });
  TRes fingerprints(
    Iterable<Fragment$ImageFileFields$fingerprints> Function(
      Iterable<
        CopyWith$Fragment$ImageFileFields$fingerprints<
          Fragment$ImageFileFields$fingerprints
        >
      >,
    )
    _fn,
  );
  CopyWith$Fragment$FolderFields<TRes> get parent_folder;
}

class _CopyWithImpl$Fragment$ImageFileFields<TRes>
    implements CopyWith$Fragment$ImageFileFields<TRes> {
  _CopyWithImpl$Fragment$ImageFileFields(this._instance, this._then);

  final Fragment$ImageFileFields _instance;

  final TRes Function(Fragment$ImageFileFields) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? path = _undefined,
    Object? basename = _undefined,
    Object? format = _undefined,
    Object? width = _undefined,
    Object? height = _undefined,
    Object? size = _undefined,
    Object? mod_time = _undefined,
    Object? fingerprints = _undefined,
    Object? parent_folder = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageFileFields(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      format: format == _undefined || format == null
          ? _instance.format
          : (format as String),
      width: width == _undefined || width == null
          ? _instance.width
          : (width as int),
      height: height == _undefined || height == null
          ? _instance.height
          : (height as int),
      size: size == _undefined || size == null ? _instance.size : (size as int),
      mod_time: mod_time == _undefined || mod_time == null
          ? _instance.mod_time
          : (mod_time as DateTime),
      fingerprints: fingerprints == _undefined || fingerprints == null
          ? _instance.fingerprints
          : (fingerprints as List<Fragment$ImageFileFields$fingerprints>),
      parent_folder: parent_folder == _undefined || parent_folder == null
          ? _instance.parent_folder
          : (parent_folder as Fragment$FolderFields),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes fingerprints(
    Iterable<Fragment$ImageFileFields$fingerprints> Function(
      Iterable<
        CopyWith$Fragment$ImageFileFields$fingerprints<
          Fragment$ImageFileFields$fingerprints
        >
      >,
    )
    _fn,
  ) => call(
    fingerprints: _fn(
      _instance.fingerprints.map(
        (e) => CopyWith$Fragment$ImageFileFields$fingerprints(e, (i) => i),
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

class _CopyWithStubImpl$Fragment$ImageFileFields<TRes>
    implements CopyWith$Fragment$ImageFileFields<TRes> {
  _CopyWithStubImpl$Fragment$ImageFileFields(this._res);

  TRes _res;

  call({
    String? id,
    String? path,
    String? basename,
    String? format,
    int? width,
    int? height,
    int? size,
    DateTime? mod_time,
    List<Fragment$ImageFileFields$fingerprints>? fingerprints,
    Fragment$FolderFields? parent_folder,
    String? $__typename,
  }) => _res;

  fingerprints(_fn) => _res;

  CopyWith$Fragment$FolderFields<TRes> get parent_folder =>
      CopyWith$Fragment$FolderFields.stub(_res);
}

const fragmentDefinitionImageFileFields = FragmentDefinitionNode(
  name: NameNode(value: 'ImageFileFields'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'ImageFile'), isNonNull: false),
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
        name: NameNode(value: 'basename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'format'),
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
);
const documentNodeFragmentImageFileFields = DocumentNode(
  definitions: [
    fragmentDefinitionImageFileFields,
    fragmentDefinitionFolderFields,
  ],
);

extension ClientExtension$Fragment$ImageFileFields on graphql.GraphQLClient {
  void writeFragment$ImageFileFields({
    required Fragment$ImageFileFields data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ImageFileFields',
        document: documentNodeFragmentImageFileFields,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ImageFileFields? readFragment$ImageFileFields({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ImageFileFields',
          document: documentNodeFragmentImageFileFields,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ImageFileFields.fromJson(result);
  }
}

class Fragment$ImageFileFields$fingerprints {
  Fragment$ImageFileFields$fingerprints({
    required this.type,
    required this.value,
    this.$__typename = 'Fingerprint',
  });

  factory Fragment$ImageFileFields$fingerprints.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$type = json['type'];
    final l$value = json['value'];
    final l$$__typename = json['__typename'];
    return Fragment$ImageFileFields$fingerprints(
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
    if (other is! Fragment$ImageFileFields$fingerprints ||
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

extension UtilityExtension$Fragment$ImageFileFields$fingerprints
    on Fragment$ImageFileFields$fingerprints {
  CopyWith$Fragment$ImageFileFields$fingerprints<
    Fragment$ImageFileFields$fingerprints
  >
  get copyWith =>
      CopyWith$Fragment$ImageFileFields$fingerprints(this, (i) => i);
}

abstract class CopyWith$Fragment$ImageFileFields$fingerprints<TRes> {
  factory CopyWith$Fragment$ImageFileFields$fingerprints(
    Fragment$ImageFileFields$fingerprints instance,
    TRes Function(Fragment$ImageFileFields$fingerprints) then,
  ) = _CopyWithImpl$Fragment$ImageFileFields$fingerprints;

  factory CopyWith$Fragment$ImageFileFields$fingerprints.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ImageFileFields$fingerprints;

  TRes call({String? type, String? value, String? $__typename});
}

class _CopyWithImpl$Fragment$ImageFileFields$fingerprints<TRes>
    implements CopyWith$Fragment$ImageFileFields$fingerprints<TRes> {
  _CopyWithImpl$Fragment$ImageFileFields$fingerprints(
    this._instance,
    this._then,
  );

  final Fragment$ImageFileFields$fingerprints _instance;

  final TRes Function(Fragment$ImageFileFields$fingerprints) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? type = _undefined,
    Object? value = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ImageFileFields$fingerprints(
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

class _CopyWithStubImpl$Fragment$ImageFileFields$fingerprints<TRes>
    implements CopyWith$Fragment$ImageFileFields$fingerprints<TRes> {
  _CopyWithStubImpl$Fragment$ImageFileFields$fingerprints(this._res);

  TRes _res;

  call({String? type, String? value, String? $__typename}) => _res;
}

class Fragment$SavedFilterFields {
  Fragment$SavedFilterFields({
    required this.id,
    required this.mode,
    required this.name,
    this.find_filter,
    this.object_filter,
    this.ui_options,
    this.$__typename = 'SavedFilter',
  });

  factory Fragment$SavedFilterFields.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$mode = json['mode'];
    final l$name = json['name'];
    final l$find_filter = json['find_filter'];
    final l$object_filter = json['object_filter'];
    final l$ui_options = json['ui_options'];
    final l$$__typename = json['__typename'];
    return Fragment$SavedFilterFields(
      id: (l$id as String),
      mode: fromJson$Enum$FilterMode((l$mode as String)),
      name: (l$name as String),
      find_filter: l$find_filter == null
          ? null
          : Fragment$SavedFilterFields$find_filter.fromJson(
              (l$find_filter as Map<String, dynamic>),
            ),
      object_filter: l$object_filter == null
          ? null
          : mapFromJson(l$object_filter),
      ui_options: l$ui_options == null ? null : mapFromJson(l$ui_options),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final Enum$FilterMode mode;

  final String name;

  final Fragment$SavedFilterFields$find_filter? find_filter;

  final Map<String, dynamic>? object_filter;

  final Map<String, dynamic>? ui_options;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$mode = mode;
    _resultData['mode'] = toJson$Enum$FilterMode(l$mode);
    final l$name = name;
    _resultData['name'] = l$name;
    final l$find_filter = find_filter;
    _resultData['find_filter'] = l$find_filter?.toJson();
    final l$object_filter = object_filter;
    _resultData['object_filter'] = l$object_filter == null
        ? null
        : mapToJson(l$object_filter);
    final l$ui_options = ui_options;
    _resultData['ui_options'] = l$ui_options == null
        ? null
        : mapToJson(l$ui_options);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$mode = mode;
    final l$name = name;
    final l$find_filter = find_filter;
    final l$object_filter = object_filter;
    final l$ui_options = ui_options;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$mode,
      l$name,
      l$find_filter,
      l$object_filter,
      l$ui_options,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SavedFilterFields ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$mode = mode;
    final lOther$mode = other.mode;
    if (l$mode != lOther$mode) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    final l$find_filter = find_filter;
    final lOther$find_filter = other.find_filter;
    if (l$find_filter != lOther$find_filter) {
      return false;
    }
    final l$object_filter = object_filter;
    final lOther$object_filter = other.object_filter;
    if (l$object_filter != lOther$object_filter) {
      return false;
    }
    final l$ui_options = ui_options;
    final lOther$ui_options = other.ui_options;
    if (l$ui_options != lOther$ui_options) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$SavedFilterFields
    on Fragment$SavedFilterFields {
  CopyWith$Fragment$SavedFilterFields<Fragment$SavedFilterFields>
  get copyWith => CopyWith$Fragment$SavedFilterFields(this, (i) => i);
}

abstract class CopyWith$Fragment$SavedFilterFields<TRes> {
  factory CopyWith$Fragment$SavedFilterFields(
    Fragment$SavedFilterFields instance,
    TRes Function(Fragment$SavedFilterFields) then,
  ) = _CopyWithImpl$Fragment$SavedFilterFields;

  factory CopyWith$Fragment$SavedFilterFields.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SavedFilterFields;

  TRes call({
    String? id,
    Enum$FilterMode? mode,
    String? name,
    Fragment$SavedFilterFields$find_filter? find_filter,
    Map<String, dynamic>? object_filter,
    Map<String, dynamic>? ui_options,
    String? $__typename,
  });
  CopyWith$Fragment$SavedFilterFields$find_filter<TRes> get find_filter;
}

class _CopyWithImpl$Fragment$SavedFilterFields<TRes>
    implements CopyWith$Fragment$SavedFilterFields<TRes> {
  _CopyWithImpl$Fragment$SavedFilterFields(this._instance, this._then);

  final Fragment$SavedFilterFields _instance;

  final TRes Function(Fragment$SavedFilterFields) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? mode = _undefined,
    Object? name = _undefined,
    Object? find_filter = _undefined,
    Object? object_filter = _undefined,
    Object? ui_options = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SavedFilterFields(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      mode: mode == _undefined || mode == null
          ? _instance.mode
          : (mode as Enum$FilterMode),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      find_filter: find_filter == _undefined
          ? _instance.find_filter
          : (find_filter as Fragment$SavedFilterFields$find_filter?),
      object_filter: object_filter == _undefined
          ? _instance.object_filter
          : (object_filter as Map<String, dynamic>?),
      ui_options: ui_options == _undefined
          ? _instance.ui_options
          : (ui_options as Map<String, dynamic>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SavedFilterFields$find_filter<TRes> get find_filter {
    final local$find_filter = _instance.find_filter;
    return local$find_filter == null
        ? CopyWith$Fragment$SavedFilterFields$find_filter.stub(_then(_instance))
        : CopyWith$Fragment$SavedFilterFields$find_filter(
            local$find_filter,
            (e) => call(find_filter: e),
          );
  }
}

class _CopyWithStubImpl$Fragment$SavedFilterFields<TRes>
    implements CopyWith$Fragment$SavedFilterFields<TRes> {
  _CopyWithStubImpl$Fragment$SavedFilterFields(this._res);

  TRes _res;

  call({
    String? id,
    Enum$FilterMode? mode,
    String? name,
    Fragment$SavedFilterFields$find_filter? find_filter,
    Map<String, dynamic>? object_filter,
    Map<String, dynamic>? ui_options,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$SavedFilterFields$find_filter<TRes> get find_filter =>
      CopyWith$Fragment$SavedFilterFields$find_filter.stub(_res);
}

const fragmentDefinitionSavedFilterFields = FragmentDefinitionNode(
  name: NameNode(value: 'SavedFilterFields'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'SavedFilter'), isNonNull: false),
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
        name: NameNode(value: 'mode'),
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
        name: NameNode(value: 'find_filter'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: 'q'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'page'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'per_page'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'sort'),
              alias: null,
              arguments: [],
              directives: [],
              selectionSet: null,
            ),
            FieldNode(
              name: NameNode(value: 'direction'),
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
        name: NameNode(value: 'object_filter'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'ui_options'),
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
const documentNodeFragmentSavedFilterFields = DocumentNode(
  definitions: [fragmentDefinitionSavedFilterFields],
);

extension ClientExtension$Fragment$SavedFilterFields on graphql.GraphQLClient {
  void writeFragment$SavedFilterFields({
    required Fragment$SavedFilterFields data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'SavedFilterFields',
        document: documentNodeFragmentSavedFilterFields,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$SavedFilterFields? readFragment$SavedFilterFields({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'SavedFilterFields',
          document: documentNodeFragmentSavedFilterFields,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$SavedFilterFields.fromJson(result);
  }
}

class Fragment$SavedFilterFields$find_filter {
  Fragment$SavedFilterFields$find_filter({
    this.q,
    this.page,
    this.per_page,
    this.sort,
    this.direction,
    this.$__typename = 'SavedFindFilterType',
  });

  factory Fragment$SavedFilterFields$find_filter.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$q = json['q'];
    final l$page = json['page'];
    final l$per_page = json['per_page'];
    final l$sort = json['sort'];
    final l$direction = json['direction'];
    final l$$__typename = json['__typename'];
    return Fragment$SavedFilterFields$find_filter(
      q: (l$q as String?),
      page: (l$page as int?),
      per_page: (l$per_page as int?),
      sort: (l$sort as String?),
      direction: l$direction == null
          ? null
          : fromJson$Enum$SortDirectionEnum((l$direction as String)),
      $__typename: (l$$__typename as String),
    );
  }

  final String? q;

  final int? page;

  final int? per_page;

  final String? sort;

  final Enum$SortDirectionEnum? direction;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$q = q;
    _resultData['q'] = l$q;
    final l$page = page;
    _resultData['page'] = l$page;
    final l$per_page = per_page;
    _resultData['per_page'] = l$per_page;
    final l$sort = sort;
    _resultData['sort'] = l$sort;
    final l$direction = direction;
    _resultData['direction'] = l$direction == null
        ? null
        : toJson$Enum$SortDirectionEnum(l$direction);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$q = q;
    final l$page = page;
    final l$per_page = per_page;
    final l$sort = sort;
    final l$direction = direction;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$q,
      l$page,
      l$per_page,
      l$sort,
      l$direction,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$SavedFilterFields$find_filter ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$q = q;
    final lOther$q = other.q;
    if (l$q != lOther$q) {
      return false;
    }
    final l$page = page;
    final lOther$page = other.page;
    if (l$page != lOther$page) {
      return false;
    }
    final l$per_page = per_page;
    final lOther$per_page = other.per_page;
    if (l$per_page != lOther$per_page) {
      return false;
    }
    final l$sort = sort;
    final lOther$sort = other.sort;
    if (l$sort != lOther$sort) {
      return false;
    }
    final l$direction = direction;
    final lOther$direction = other.direction;
    if (l$direction != lOther$direction) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$SavedFilterFields$find_filter
    on Fragment$SavedFilterFields$find_filter {
  CopyWith$Fragment$SavedFilterFields$find_filter<
    Fragment$SavedFilterFields$find_filter
  >
  get copyWith =>
      CopyWith$Fragment$SavedFilterFields$find_filter(this, (i) => i);
}

abstract class CopyWith$Fragment$SavedFilterFields$find_filter<TRes> {
  factory CopyWith$Fragment$SavedFilterFields$find_filter(
    Fragment$SavedFilterFields$find_filter instance,
    TRes Function(Fragment$SavedFilterFields$find_filter) then,
  ) = _CopyWithImpl$Fragment$SavedFilterFields$find_filter;

  factory CopyWith$Fragment$SavedFilterFields$find_filter.stub(TRes res) =
      _CopyWithStubImpl$Fragment$SavedFilterFields$find_filter;

  TRes call({
    String? q,
    int? page,
    int? per_page,
    String? sort,
    Enum$SortDirectionEnum? direction,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$SavedFilterFields$find_filter<TRes>
    implements CopyWith$Fragment$SavedFilterFields$find_filter<TRes> {
  _CopyWithImpl$Fragment$SavedFilterFields$find_filter(
    this._instance,
    this._then,
  );

  final Fragment$SavedFilterFields$find_filter _instance;

  final TRes Function(Fragment$SavedFilterFields$find_filter) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? q = _undefined,
    Object? page = _undefined,
    Object? per_page = _undefined,
    Object? sort = _undefined,
    Object? direction = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$SavedFilterFields$find_filter(
      q: q == _undefined ? _instance.q : (q as String?),
      page: page == _undefined ? _instance.page : (page as int?),
      per_page: per_page == _undefined
          ? _instance.per_page
          : (per_page as int?),
      sort: sort == _undefined ? _instance.sort : (sort as String?),
      direction: direction == _undefined
          ? _instance.direction
          : (direction as Enum$SortDirectionEnum?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$SavedFilterFields$find_filter<TRes>
    implements CopyWith$Fragment$SavedFilterFields$find_filter<TRes> {
  _CopyWithStubImpl$Fragment$SavedFilterFields$find_filter(this._res);

  TRes _res;

  call({
    String? q,
    int? page,
    int? per_page,
    String? sort,
    Enum$SortDirectionEnum? direction,
    String? $__typename,
  }) => _res;
}

class Variables$Query$FindSavedFilters {
  factory Variables$Query$FindSavedFilters({Enum$FilterMode? mode}) =>
      Variables$Query$FindSavedFilters._({if (mode != null) r'mode': mode});

  Variables$Query$FindSavedFilters._(this._$data);

  factory Variables$Query$FindSavedFilters.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('mode')) {
      final l$mode = data['mode'];
      result$data['mode'] = l$mode == null
          ? null
          : fromJson$Enum$FilterMode((l$mode as String));
    }
    return Variables$Query$FindSavedFilters._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum$FilterMode? get mode => (_$data['mode'] as Enum$FilterMode?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('mode')) {
      final l$mode = mode;
      result$data['mode'] = l$mode == null
          ? null
          : toJson$Enum$FilterMode(l$mode);
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindSavedFilters<Variables$Query$FindSavedFilters>
  get copyWith => CopyWith$Variables$Query$FindSavedFilters(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindSavedFilters ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$mode = mode;
    final lOther$mode = other.mode;
    if (_$data.containsKey('mode') != other._$data.containsKey('mode')) {
      return false;
    }
    if (l$mode != lOther$mode) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$mode = mode;
    return Object.hashAll([_$data.containsKey('mode') ? l$mode : const {}]);
  }
}

abstract class CopyWith$Variables$Query$FindSavedFilters<TRes> {
  factory CopyWith$Variables$Query$FindSavedFilters(
    Variables$Query$FindSavedFilters instance,
    TRes Function(Variables$Query$FindSavedFilters) then,
  ) = _CopyWithImpl$Variables$Query$FindSavedFilters;

  factory CopyWith$Variables$Query$FindSavedFilters.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindSavedFilters;

  TRes call({Enum$FilterMode? mode});
}

class _CopyWithImpl$Variables$Query$FindSavedFilters<TRes>
    implements CopyWith$Variables$Query$FindSavedFilters<TRes> {
  _CopyWithImpl$Variables$Query$FindSavedFilters(this._instance, this._then);

  final Variables$Query$FindSavedFilters _instance;

  final TRes Function(Variables$Query$FindSavedFilters) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? mode = _undefined}) => _then(
    Variables$Query$FindSavedFilters._({
      ..._instance._$data,
      if (mode != _undefined) 'mode': (mode as Enum$FilterMode?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindSavedFilters<TRes>
    implements CopyWith$Variables$Query$FindSavedFilters<TRes> {
  _CopyWithStubImpl$Variables$Query$FindSavedFilters(this._res);

  TRes _res;

  call({Enum$FilterMode? mode}) => _res;
}

class Query$FindSavedFilters {
  Query$FindSavedFilters({
    required this.findSavedFilters,
    this.$__typename = 'Query',
  });

  factory Query$FindSavedFilters.fromJson(Map<String, dynamic> json) {
    final l$findSavedFilters = json['findSavedFilters'];
    final l$$__typename = json['__typename'];
    return Query$FindSavedFilters(
      findSavedFilters: (l$findSavedFilters as List<dynamic>)
          .map(
            (e) => Fragment$SavedFilterFields.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$SavedFilterFields> findSavedFilters;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findSavedFilters = findSavedFilters;
    _resultData['findSavedFilters'] = l$findSavedFilters
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findSavedFilters = findSavedFilters;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$findSavedFilters.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindSavedFilters || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findSavedFilters = findSavedFilters;
    final lOther$findSavedFilters = other.findSavedFilters;
    if (l$findSavedFilters.length != lOther$findSavedFilters.length) {
      return false;
    }
    for (int i = 0; i < l$findSavedFilters.length; i++) {
      final l$findSavedFilters$entry = l$findSavedFilters[i];
      final lOther$findSavedFilters$entry = lOther$findSavedFilters[i];
      if (l$findSavedFilters$entry != lOther$findSavedFilters$entry) {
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

extension UtilityExtension$Query$FindSavedFilters on Query$FindSavedFilters {
  CopyWith$Query$FindSavedFilters<Query$FindSavedFilters> get copyWith =>
      CopyWith$Query$FindSavedFilters(this, (i) => i);
}

abstract class CopyWith$Query$FindSavedFilters<TRes> {
  factory CopyWith$Query$FindSavedFilters(
    Query$FindSavedFilters instance,
    TRes Function(Query$FindSavedFilters) then,
  ) = _CopyWithImpl$Query$FindSavedFilters;

  factory CopyWith$Query$FindSavedFilters.stub(TRes res) =
      _CopyWithStubImpl$Query$FindSavedFilters;

  TRes call({
    List<Fragment$SavedFilterFields>? findSavedFilters,
    String? $__typename,
  });
  TRes findSavedFilters(
    Iterable<Fragment$SavedFilterFields> Function(
      Iterable<CopyWith$Fragment$SavedFilterFields<Fragment$SavedFilterFields>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindSavedFilters<TRes>
    implements CopyWith$Query$FindSavedFilters<TRes> {
  _CopyWithImpl$Query$FindSavedFilters(this._instance, this._then);

  final Query$FindSavedFilters _instance;

  final TRes Function(Query$FindSavedFilters) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findSavedFilters = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindSavedFilters(
      findSavedFilters:
          findSavedFilters == _undefined || findSavedFilters == null
          ? _instance.findSavedFilters
          : (findSavedFilters as List<Fragment$SavedFilterFields>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes findSavedFilters(
    Iterable<Fragment$SavedFilterFields> Function(
      Iterable<CopyWith$Fragment$SavedFilterFields<Fragment$SavedFilterFields>>,
    )
    _fn,
  ) => call(
    findSavedFilters: _fn(
      _instance.findSavedFilters.map(
        (e) => CopyWith$Fragment$SavedFilterFields(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindSavedFilters<TRes>
    implements CopyWith$Query$FindSavedFilters<TRes> {
  _CopyWithStubImpl$Query$FindSavedFilters(this._res);

  TRes _res;

  call({
    List<Fragment$SavedFilterFields>? findSavedFilters,
    String? $__typename,
  }) => _res;

  findSavedFilters(_fn) => _res;
}

const documentNodeQueryFindSavedFilters = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindSavedFilters'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'mode')),
          type: NamedTypeNode(
            name: NameNode(value: 'FilterMode'),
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
            name: NameNode(value: 'findSavedFilters'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'mode'),
                value: VariableNode(name: NameNode(value: 'mode')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'SavedFilterFields'),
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
    fragmentDefinitionSavedFilterFields,
  ],
);
Query$FindSavedFilters _parserFn$Query$FindSavedFilters(
  Map<String, dynamic> data,
) => Query$FindSavedFilters.fromJson(data);
typedef OnQueryComplete$Query$FindSavedFilters = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindSavedFilters?,
);

class Options$Query$FindSavedFilters
    extends graphql.QueryOptions<Query$FindSavedFilters> {
  Options$Query$FindSavedFilters({
    String? operationName,
    Variables$Query$FindSavedFilters? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindSavedFilters? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindSavedFilters? onComplete,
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
                 data == null ? null : _parserFn$Query$FindSavedFilters(data),
               ),
         onError: onError,
         document: documentNodeQueryFindSavedFilters,
         parserFn: _parserFn$Query$FindSavedFilters,
       );

  final OnQueryComplete$Query$FindSavedFilters? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindSavedFilters
    extends graphql.WatchQueryOptions<Query$FindSavedFilters> {
  WatchOptions$Query$FindSavedFilters({
    String? operationName,
    Variables$Query$FindSavedFilters? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindSavedFilters? typedOptimisticResult,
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
         document: documentNodeQueryFindSavedFilters,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindSavedFilters,
       );
}

class FetchMoreOptions$Query$FindSavedFilters extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindSavedFilters({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindSavedFilters? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindSavedFilters,
       );
}

extension ClientExtension$Query$FindSavedFilters on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindSavedFilters>> query$FindSavedFilters([
    Options$Query$FindSavedFilters? options,
  ]) async => await this.query(options ?? Options$Query$FindSavedFilters());

  graphql.ObservableQuery<Query$FindSavedFilters> watchQuery$FindSavedFilters([
    WatchOptions$Query$FindSavedFilters? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindSavedFilters());

  void writeQuery$FindSavedFilters({
    required Query$FindSavedFilters data,
    Variables$Query$FindSavedFilters? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindSavedFilters),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindSavedFilters? readQuery$FindSavedFilters({
    Variables$Query$FindSavedFilters? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindSavedFilters,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindSavedFilters.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindSavedFilters>
useQuery$FindSavedFilters([Options$Query$FindSavedFilters? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FindSavedFilters());
graphql.ObservableQuery<Query$FindSavedFilters> useWatchQuery$FindSavedFilters([
  WatchOptions$Query$FindSavedFilters? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindSavedFilters(),
);

class Query$FindSavedFilters$Widget
    extends graphql_flutter.Query<Query$FindSavedFilters> {
  Query$FindSavedFilters$Widget({
    widgets.Key? key,
    Options$Query$FindSavedFilters? options,
    required graphql_flutter.QueryBuilder<Query$FindSavedFilters> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindSavedFilters(),
         builder: builder,
       );
}

class Variables$Query$FindSavedFilter {
  factory Variables$Query$FindSavedFilter({required String id}) =>
      Variables$Query$FindSavedFilter._({r'id': id});

  Variables$Query$FindSavedFilter._(this._$data);

  factory Variables$Query$FindSavedFilter.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$FindSavedFilter._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$FindSavedFilter<Variables$Query$FindSavedFilter>
  get copyWith => CopyWith$Variables$Query$FindSavedFilter(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindSavedFilter ||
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

abstract class CopyWith$Variables$Query$FindSavedFilter<TRes> {
  factory CopyWith$Variables$Query$FindSavedFilter(
    Variables$Query$FindSavedFilter instance,
    TRes Function(Variables$Query$FindSavedFilter) then,
  ) = _CopyWithImpl$Variables$Query$FindSavedFilter;

  factory CopyWith$Variables$Query$FindSavedFilter.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindSavedFilter;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$FindSavedFilter<TRes>
    implements CopyWith$Variables$Query$FindSavedFilter<TRes> {
  _CopyWithImpl$Variables$Query$FindSavedFilter(this._instance, this._then);

  final Variables$Query$FindSavedFilter _instance;

  final TRes Function(Variables$Query$FindSavedFilter) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$FindSavedFilter._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindSavedFilter<TRes>
    implements CopyWith$Variables$Query$FindSavedFilter<TRes> {
  _CopyWithStubImpl$Variables$Query$FindSavedFilter(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$FindSavedFilter {
  Query$FindSavedFilter({this.findSavedFilter, this.$__typename = 'Query'});

  factory Query$FindSavedFilter.fromJson(Map<String, dynamic> json) {
    final l$findSavedFilter = json['findSavedFilter'];
    final l$$__typename = json['__typename'];
    return Query$FindSavedFilter(
      findSavedFilter: l$findSavedFilter == null
          ? null
          : Fragment$SavedFilterFields.fromJson(
              (l$findSavedFilter as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$SavedFilterFields? findSavedFilter;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findSavedFilter = findSavedFilter;
    _resultData['findSavedFilter'] = l$findSavedFilter?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findSavedFilter = findSavedFilter;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findSavedFilter, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindSavedFilter || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findSavedFilter = findSavedFilter;
    final lOther$findSavedFilter = other.findSavedFilter;
    if (l$findSavedFilter != lOther$findSavedFilter) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindSavedFilter on Query$FindSavedFilter {
  CopyWith$Query$FindSavedFilter<Query$FindSavedFilter> get copyWith =>
      CopyWith$Query$FindSavedFilter(this, (i) => i);
}

abstract class CopyWith$Query$FindSavedFilter<TRes> {
  factory CopyWith$Query$FindSavedFilter(
    Query$FindSavedFilter instance,
    TRes Function(Query$FindSavedFilter) then,
  ) = _CopyWithImpl$Query$FindSavedFilter;

  factory CopyWith$Query$FindSavedFilter.stub(TRes res) =
      _CopyWithStubImpl$Query$FindSavedFilter;

  TRes call({Fragment$SavedFilterFields? findSavedFilter, String? $__typename});
  CopyWith$Fragment$SavedFilterFields<TRes> get findSavedFilter;
}

class _CopyWithImpl$Query$FindSavedFilter<TRes>
    implements CopyWith$Query$FindSavedFilter<TRes> {
  _CopyWithImpl$Query$FindSavedFilter(this._instance, this._then);

  final Query$FindSavedFilter _instance;

  final TRes Function(Query$FindSavedFilter) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findSavedFilter = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindSavedFilter(
      findSavedFilter: findSavedFilter == _undefined
          ? _instance.findSavedFilter
          : (findSavedFilter as Fragment$SavedFilterFields?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SavedFilterFields<TRes> get findSavedFilter {
    final local$findSavedFilter = _instance.findSavedFilter;
    return local$findSavedFilter == null
        ? CopyWith$Fragment$SavedFilterFields.stub(_then(_instance))
        : CopyWith$Fragment$SavedFilterFields(
            local$findSavedFilter,
            (e) => call(findSavedFilter: e),
          );
  }
}

class _CopyWithStubImpl$Query$FindSavedFilter<TRes>
    implements CopyWith$Query$FindSavedFilter<TRes> {
  _CopyWithStubImpl$Query$FindSavedFilter(this._res);

  TRes _res;

  call({Fragment$SavedFilterFields? findSavedFilter, String? $__typename}) =>
      _res;

  CopyWith$Fragment$SavedFilterFields<TRes> get findSavedFilter =>
      CopyWith$Fragment$SavedFilterFields.stub(_res);
}

const documentNodeQueryFindSavedFilter = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindSavedFilter'),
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
            name: NameNode(value: 'findSavedFilter'),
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
                  name: NameNode(value: 'SavedFilterFields'),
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
    fragmentDefinitionSavedFilterFields,
  ],
);
Query$FindSavedFilter _parserFn$Query$FindSavedFilter(
  Map<String, dynamic> data,
) => Query$FindSavedFilter.fromJson(data);
typedef OnQueryComplete$Query$FindSavedFilter = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindSavedFilter?,
);

class Options$Query$FindSavedFilter
    extends graphql.QueryOptions<Query$FindSavedFilter> {
  Options$Query$FindSavedFilter({
    String? operationName,
    required Variables$Query$FindSavedFilter variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindSavedFilter? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindSavedFilter? onComplete,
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
                 data == null ? null : _parserFn$Query$FindSavedFilter(data),
               ),
         onError: onError,
         document: documentNodeQueryFindSavedFilter,
         parserFn: _parserFn$Query$FindSavedFilter,
       );

  final OnQueryComplete$Query$FindSavedFilter? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindSavedFilter
    extends graphql.WatchQueryOptions<Query$FindSavedFilter> {
  WatchOptions$Query$FindSavedFilter({
    String? operationName,
    required Variables$Query$FindSavedFilter variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindSavedFilter? typedOptimisticResult,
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
         document: documentNodeQueryFindSavedFilter,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindSavedFilter,
       );
}

class FetchMoreOptions$Query$FindSavedFilter extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindSavedFilter({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FindSavedFilter variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFindSavedFilter,
       );
}

extension ClientExtension$Query$FindSavedFilter on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindSavedFilter>> query$FindSavedFilter(
    Options$Query$FindSavedFilter options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$FindSavedFilter> watchQuery$FindSavedFilter(
    WatchOptions$Query$FindSavedFilter options,
  ) => this.watchQuery(options);

  void writeQuery$FindSavedFilter({
    required Query$FindSavedFilter data,
    required Variables$Query$FindSavedFilter variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindSavedFilter),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindSavedFilter? readQuery$FindSavedFilter({
    required Variables$Query$FindSavedFilter variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindSavedFilter,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindSavedFilter.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindSavedFilter> useQuery$FindSavedFilter(
  Options$Query$FindSavedFilter options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$FindSavedFilter> useWatchQuery$FindSavedFilter(
  WatchOptions$Query$FindSavedFilter options,
) => graphql_flutter.useWatchQuery(options);

class Query$FindSavedFilter$Widget
    extends graphql_flutter.Query<Query$FindSavedFilter> {
  Query$FindSavedFilter$Widget({
    widgets.Key? key,
    required Options$Query$FindSavedFilter options,
    required graphql_flutter.QueryBuilder<Query$FindSavedFilter> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$FindDefaultFilter {
  factory Variables$Query$FindDefaultFilter({required Enum$FilterMode mode}) =>
      Variables$Query$FindDefaultFilter._({r'mode': mode});

  Variables$Query$FindDefaultFilter._(this._$data);

  factory Variables$Query$FindDefaultFilter.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$mode = data['mode'];
    result$data['mode'] = fromJson$Enum$FilterMode((l$mode as String));
    return Variables$Query$FindDefaultFilter._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum$FilterMode get mode => (_$data['mode'] as Enum$FilterMode);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$mode = mode;
    result$data['mode'] = toJson$Enum$FilterMode(l$mode);
    return result$data;
  }

  CopyWith$Variables$Query$FindDefaultFilter<Variables$Query$FindDefaultFilter>
  get copyWith => CopyWith$Variables$Query$FindDefaultFilter(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindDefaultFilter ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$mode = mode;
    final lOther$mode = other.mode;
    if (l$mode != lOther$mode) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$mode = mode;
    return Object.hashAll([l$mode]);
  }
}

abstract class CopyWith$Variables$Query$FindDefaultFilter<TRes> {
  factory CopyWith$Variables$Query$FindDefaultFilter(
    Variables$Query$FindDefaultFilter instance,
    TRes Function(Variables$Query$FindDefaultFilter) then,
  ) = _CopyWithImpl$Variables$Query$FindDefaultFilter;

  factory CopyWith$Variables$Query$FindDefaultFilter.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindDefaultFilter;

  TRes call({Enum$FilterMode? mode});
}

class _CopyWithImpl$Variables$Query$FindDefaultFilter<TRes>
    implements CopyWith$Variables$Query$FindDefaultFilter<TRes> {
  _CopyWithImpl$Variables$Query$FindDefaultFilter(this._instance, this._then);

  final Variables$Query$FindDefaultFilter _instance;

  final TRes Function(Variables$Query$FindDefaultFilter) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? mode = _undefined}) => _then(
    Variables$Query$FindDefaultFilter._({
      ..._instance._$data,
      if (mode != _undefined && mode != null) 'mode': (mode as Enum$FilterMode),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindDefaultFilter<TRes>
    implements CopyWith$Variables$Query$FindDefaultFilter<TRes> {
  _CopyWithStubImpl$Variables$Query$FindDefaultFilter(this._res);

  TRes _res;

  call({Enum$FilterMode? mode}) => _res;
}

class Query$FindDefaultFilter {
  Query$FindDefaultFilter({this.findDefaultFilter, this.$__typename = 'Query'});

  factory Query$FindDefaultFilter.fromJson(Map<String, dynamic> json) {
    final l$findDefaultFilter = json['findDefaultFilter'];
    final l$$__typename = json['__typename'];
    return Query$FindDefaultFilter(
      findDefaultFilter: l$findDefaultFilter == null
          ? null
          : Fragment$SavedFilterFields.fromJson(
              (l$findDefaultFilter as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  @Deprecated('default filter now stored in UI config')
  final Fragment$SavedFilterFields? findDefaultFilter;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findDefaultFilter = findDefaultFilter;
    _resultData['findDefaultFilter'] = l$findDefaultFilter?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findDefaultFilter = findDefaultFilter;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findDefaultFilter, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindDefaultFilter || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findDefaultFilter = findDefaultFilter;
    final lOther$findDefaultFilter = other.findDefaultFilter;
    if (l$findDefaultFilter != lOther$findDefaultFilter) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindDefaultFilter on Query$FindDefaultFilter {
  CopyWith$Query$FindDefaultFilter<Query$FindDefaultFilter> get copyWith =>
      CopyWith$Query$FindDefaultFilter(this, (i) => i);
}

abstract class CopyWith$Query$FindDefaultFilter<TRes> {
  factory CopyWith$Query$FindDefaultFilter(
    Query$FindDefaultFilter instance,
    TRes Function(Query$FindDefaultFilter) then,
  ) = _CopyWithImpl$Query$FindDefaultFilter;

  factory CopyWith$Query$FindDefaultFilter.stub(TRes res) =
      _CopyWithStubImpl$Query$FindDefaultFilter;

  TRes call({
    Fragment$SavedFilterFields? findDefaultFilter,
    String? $__typename,
  });
  CopyWith$Fragment$SavedFilterFields<TRes> get findDefaultFilter;
}

class _CopyWithImpl$Query$FindDefaultFilter<TRes>
    implements CopyWith$Query$FindDefaultFilter<TRes> {
  _CopyWithImpl$Query$FindDefaultFilter(this._instance, this._then);

  final Query$FindDefaultFilter _instance;

  final TRes Function(Query$FindDefaultFilter) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findDefaultFilter = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindDefaultFilter(
      findDefaultFilter: findDefaultFilter == _undefined
          ? _instance.findDefaultFilter
          : (findDefaultFilter as Fragment$SavedFilterFields?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SavedFilterFields<TRes> get findDefaultFilter {
    final local$findDefaultFilter = _instance.findDefaultFilter;
    return local$findDefaultFilter == null
        ? CopyWith$Fragment$SavedFilterFields.stub(_then(_instance))
        : CopyWith$Fragment$SavedFilterFields(
            local$findDefaultFilter,
            (e) => call(findDefaultFilter: e),
          );
  }
}

class _CopyWithStubImpl$Query$FindDefaultFilter<TRes>
    implements CopyWith$Query$FindDefaultFilter<TRes> {
  _CopyWithStubImpl$Query$FindDefaultFilter(this._res);

  TRes _res;

  call({Fragment$SavedFilterFields? findDefaultFilter, String? $__typename}) =>
      _res;

  CopyWith$Fragment$SavedFilterFields<TRes> get findDefaultFilter =>
      CopyWith$Fragment$SavedFilterFields.stub(_res);
}

const documentNodeQueryFindDefaultFilter = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindDefaultFilter'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'mode')),
          type: NamedTypeNode(
            name: NameNode(value: 'FilterMode'),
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
            name: NameNode(value: 'findDefaultFilter'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'mode'),
                value: VariableNode(name: NameNode(value: 'mode')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'SavedFilterFields'),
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
    fragmentDefinitionSavedFilterFields,
  ],
);
Query$FindDefaultFilter _parserFn$Query$FindDefaultFilter(
  Map<String, dynamic> data,
) => Query$FindDefaultFilter.fromJson(data);
typedef OnQueryComplete$Query$FindDefaultFilter = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindDefaultFilter?,
);

class Options$Query$FindDefaultFilter
    extends graphql.QueryOptions<Query$FindDefaultFilter> {
  Options$Query$FindDefaultFilter({
    String? operationName,
    required Variables$Query$FindDefaultFilter variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindDefaultFilter? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindDefaultFilter? onComplete,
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
                 data == null ? null : _parserFn$Query$FindDefaultFilter(data),
               ),
         onError: onError,
         document: documentNodeQueryFindDefaultFilter,
         parserFn: _parserFn$Query$FindDefaultFilter,
       );

  final OnQueryComplete$Query$FindDefaultFilter? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindDefaultFilter
    extends graphql.WatchQueryOptions<Query$FindDefaultFilter> {
  WatchOptions$Query$FindDefaultFilter({
    String? operationName,
    required Variables$Query$FindDefaultFilter variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindDefaultFilter? typedOptimisticResult,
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
         document: documentNodeQueryFindDefaultFilter,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindDefaultFilter,
       );
}

class FetchMoreOptions$Query$FindDefaultFilter
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindDefaultFilter({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FindDefaultFilter variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFindDefaultFilter,
       );
}

extension ClientExtension$Query$FindDefaultFilter on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindDefaultFilter>> query$FindDefaultFilter(
    Options$Query$FindDefaultFilter options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$FindDefaultFilter> watchQuery$FindDefaultFilter(
    WatchOptions$Query$FindDefaultFilter options,
  ) => this.watchQuery(options);

  void writeQuery$FindDefaultFilter({
    required Query$FindDefaultFilter data,
    required Variables$Query$FindDefaultFilter variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFindDefaultFilter,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindDefaultFilter? readQuery$FindDefaultFilter({
    required Variables$Query$FindDefaultFilter variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindDefaultFilter,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindDefaultFilter.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindDefaultFilter>
useQuery$FindDefaultFilter(Options$Query$FindDefaultFilter options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$FindDefaultFilter>
useWatchQuery$FindDefaultFilter(WatchOptions$Query$FindDefaultFilter options) =>
    graphql_flutter.useWatchQuery(options);

class Query$FindDefaultFilter$Widget
    extends graphql_flutter.Query<Query$FindDefaultFilter> {
  Query$FindDefaultFilter$Widget({
    widgets.Key? key,
    required Options$Query$FindDefaultFilter options,
    required graphql_flutter.QueryBuilder<Query$FindDefaultFilter> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Mutation$SaveFilter {
  factory Variables$Mutation$SaveFilter({
    required Input$SaveFilterInput input,
  }) => Variables$Mutation$SaveFilter._({r'input': input});

  Variables$Mutation$SaveFilter._(this._$data);

  factory Variables$Mutation$SaveFilter.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$SaveFilterInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$SaveFilter._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$SaveFilterInput get input => (_$data['input'] as Input$SaveFilterInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$SaveFilter<Variables$Mutation$SaveFilter>
  get copyWith => CopyWith$Variables$Mutation$SaveFilter(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SaveFilter ||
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

abstract class CopyWith$Variables$Mutation$SaveFilter<TRes> {
  factory CopyWith$Variables$Mutation$SaveFilter(
    Variables$Mutation$SaveFilter instance,
    TRes Function(Variables$Mutation$SaveFilter) then,
  ) = _CopyWithImpl$Variables$Mutation$SaveFilter;

  factory CopyWith$Variables$Mutation$SaveFilter.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$SaveFilter;

  TRes call({Input$SaveFilterInput? input});
}

class _CopyWithImpl$Variables$Mutation$SaveFilter<TRes>
    implements CopyWith$Variables$Mutation$SaveFilter<TRes> {
  _CopyWithImpl$Variables$Mutation$SaveFilter(this._instance, this._then);

  final Variables$Mutation$SaveFilter _instance;

  final TRes Function(Variables$Mutation$SaveFilter) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$SaveFilter._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$SaveFilterInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SaveFilter<TRes>
    implements CopyWith$Variables$Mutation$SaveFilter<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SaveFilter(this._res);

  TRes _res;

  call({Input$SaveFilterInput? input}) => _res;
}

class Mutation$SaveFilter {
  Mutation$SaveFilter({
    required this.saveFilter,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SaveFilter.fromJson(Map<String, dynamic> json) {
    final l$saveFilter = json['saveFilter'];
    final l$$__typename = json['__typename'];
    return Mutation$SaveFilter(
      saveFilter: Fragment$SavedFilterFields.fromJson(
        (l$saveFilter as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$SavedFilterFields saveFilter;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$saveFilter = saveFilter;
    _resultData['saveFilter'] = l$saveFilter.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$saveFilter = saveFilter;
    final l$$__typename = $__typename;
    return Object.hashAll([l$saveFilter, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SaveFilter || runtimeType != other.runtimeType) {
      return false;
    }
    final l$saveFilter = saveFilter;
    final lOther$saveFilter = other.saveFilter;
    if (l$saveFilter != lOther$saveFilter) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$SaveFilter on Mutation$SaveFilter {
  CopyWith$Mutation$SaveFilter<Mutation$SaveFilter> get copyWith =>
      CopyWith$Mutation$SaveFilter(this, (i) => i);
}

abstract class CopyWith$Mutation$SaveFilter<TRes> {
  factory CopyWith$Mutation$SaveFilter(
    Mutation$SaveFilter instance,
    TRes Function(Mutation$SaveFilter) then,
  ) = _CopyWithImpl$Mutation$SaveFilter;

  factory CopyWith$Mutation$SaveFilter.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SaveFilter;

  TRes call({Fragment$SavedFilterFields? saveFilter, String? $__typename});
  CopyWith$Fragment$SavedFilterFields<TRes> get saveFilter;
}

class _CopyWithImpl$Mutation$SaveFilter<TRes>
    implements CopyWith$Mutation$SaveFilter<TRes> {
  _CopyWithImpl$Mutation$SaveFilter(this._instance, this._then);

  final Mutation$SaveFilter _instance;

  final TRes Function(Mutation$SaveFilter) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? saveFilter = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SaveFilter(
      saveFilter: saveFilter == _undefined || saveFilter == null
          ? _instance.saveFilter
          : (saveFilter as Fragment$SavedFilterFields),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$SavedFilterFields<TRes> get saveFilter {
    final local$saveFilter = _instance.saveFilter;
    return CopyWith$Fragment$SavedFilterFields(
      local$saveFilter,
      (e) => call(saveFilter: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$SaveFilter<TRes>
    implements CopyWith$Mutation$SaveFilter<TRes> {
  _CopyWithStubImpl$Mutation$SaveFilter(this._res);

  TRes _res;

  call({Fragment$SavedFilterFields? saveFilter, String? $__typename}) => _res;

  CopyWith$Fragment$SavedFilterFields<TRes> get saveFilter =>
      CopyWith$Fragment$SavedFilterFields.stub(_res);
}

const documentNodeMutationSaveFilter = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SaveFilter'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'SaveFilterInput'),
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
            name: NameNode(value: 'saveFilter'),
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
                  name: NameNode(value: 'SavedFilterFields'),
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
    fragmentDefinitionSavedFilterFields,
  ],
);
Mutation$SaveFilter _parserFn$Mutation$SaveFilter(Map<String, dynamic> data) =>
    Mutation$SaveFilter.fromJson(data);
typedef OnMutationCompleted$Mutation$SaveFilter = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$SaveFilter?,
);

class Options$Mutation$SaveFilter
    extends graphql.MutationOptions<Mutation$SaveFilter> {
  Options$Mutation$SaveFilter({
    String? operationName,
    required Variables$Mutation$SaveFilter variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SaveFilter? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SaveFilter? onCompleted,
    graphql.OnMutationUpdate<Mutation$SaveFilter>? update,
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
                 data == null ? null : _parserFn$Mutation$SaveFilter(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSaveFilter,
         parserFn: _parserFn$Mutation$SaveFilter,
       );

  final OnMutationCompleted$Mutation$SaveFilter? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SaveFilter
    extends graphql.WatchQueryOptions<Mutation$SaveFilter> {
  WatchOptions$Mutation$SaveFilter({
    String? operationName,
    required Variables$Mutation$SaveFilter variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SaveFilter? typedOptimisticResult,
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
         document: documentNodeMutationSaveFilter,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SaveFilter,
       );
}

extension ClientExtension$Mutation$SaveFilter on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SaveFilter>> mutate$SaveFilter(
    Options$Mutation$SaveFilter options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SaveFilter> watchMutation$SaveFilter(
    WatchOptions$Mutation$SaveFilter options,
  ) => this.watchMutation(options);
}

class Mutation$SaveFilter$HookResult {
  Mutation$SaveFilter$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SaveFilter runMutation;

  final graphql.QueryResult<Mutation$SaveFilter> result;
}

Mutation$SaveFilter$HookResult useMutation$SaveFilter([
  WidgetOptions$Mutation$SaveFilter? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SaveFilter(),
  );
  return Mutation$SaveFilter$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SaveFilter> useWatchMutation$SaveFilter(
  WatchOptions$Mutation$SaveFilter options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SaveFilter
    extends graphql.MutationOptions<Mutation$SaveFilter> {
  WidgetOptions$Mutation$SaveFilter({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SaveFilter? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SaveFilter? onCompleted,
    graphql.OnMutationUpdate<Mutation$SaveFilter>? update,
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
                 data == null ? null : _parserFn$Mutation$SaveFilter(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSaveFilter,
         parserFn: _parserFn$Mutation$SaveFilter,
       );

  final OnMutationCompleted$Mutation$SaveFilter? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SaveFilter =
    graphql.MultiSourceResult<Mutation$SaveFilter> Function(
      Variables$Mutation$SaveFilter, {
      Object? optimisticResult,
      Mutation$SaveFilter? typedOptimisticResult,
    });
typedef Builder$Mutation$SaveFilter = widgets.Widget Function(
  RunMutation$Mutation$SaveFilter,
  graphql.QueryResult<Mutation$SaveFilter>?,
);

class Mutation$SaveFilter$Widget
    extends graphql_flutter.Mutation<Mutation$SaveFilter> {
  Mutation$SaveFilter$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SaveFilter? options,
    required Builder$Mutation$SaveFilter builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$SaveFilter(),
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

class Variables$Mutation$DestroySavedFilter {
  factory Variables$Mutation$DestroySavedFilter({
    required Input$DestroyFilterInput input,
  }) => Variables$Mutation$DestroySavedFilter._({r'input': input});

  Variables$Mutation$DestroySavedFilter._(this._$data);

  factory Variables$Mutation$DestroySavedFilter.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$DestroyFilterInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$DestroySavedFilter._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$DestroyFilterInput get input =>
      (_$data['input'] as Input$DestroyFilterInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$DestroySavedFilter<
    Variables$Mutation$DestroySavedFilter
  >
  get copyWith =>
      CopyWith$Variables$Mutation$DestroySavedFilter(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$DestroySavedFilter ||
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

abstract class CopyWith$Variables$Mutation$DestroySavedFilter<TRes> {
  factory CopyWith$Variables$Mutation$DestroySavedFilter(
    Variables$Mutation$DestroySavedFilter instance,
    TRes Function(Variables$Mutation$DestroySavedFilter) then,
  ) = _CopyWithImpl$Variables$Mutation$DestroySavedFilter;

  factory CopyWith$Variables$Mutation$DestroySavedFilter.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$DestroySavedFilter;

  TRes call({Input$DestroyFilterInput? input});
}

class _CopyWithImpl$Variables$Mutation$DestroySavedFilter<TRes>
    implements CopyWith$Variables$Mutation$DestroySavedFilter<TRes> {
  _CopyWithImpl$Variables$Mutation$DestroySavedFilter(
    this._instance,
    this._then,
  );

  final Variables$Mutation$DestroySavedFilter _instance;

  final TRes Function(Variables$Mutation$DestroySavedFilter) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$DestroySavedFilter._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$DestroyFilterInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$DestroySavedFilter<TRes>
    implements CopyWith$Variables$Mutation$DestroySavedFilter<TRes> {
  _CopyWithStubImpl$Variables$Mutation$DestroySavedFilter(this._res);

  TRes _res;

  call({Input$DestroyFilterInput? input}) => _res;
}

class Mutation$DestroySavedFilter {
  Mutation$DestroySavedFilter({
    required this.destroySavedFilter,
    this.$__typename = 'Mutation',
  });

  factory Mutation$DestroySavedFilter.fromJson(Map<String, dynamic> json) {
    final l$destroySavedFilter = json['destroySavedFilter'];
    final l$$__typename = json['__typename'];
    return Mutation$DestroySavedFilter(
      destroySavedFilter: (l$destroySavedFilter as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool destroySavedFilter;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$destroySavedFilter = destroySavedFilter;
    _resultData['destroySavedFilter'] = l$destroySavedFilter;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$destroySavedFilter = destroySavedFilter;
    final l$$__typename = $__typename;
    return Object.hashAll([l$destroySavedFilter, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$DestroySavedFilter ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$destroySavedFilter = destroySavedFilter;
    final lOther$destroySavedFilter = other.destroySavedFilter;
    if (l$destroySavedFilter != lOther$destroySavedFilter) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$DestroySavedFilter
    on Mutation$DestroySavedFilter {
  CopyWith$Mutation$DestroySavedFilter<Mutation$DestroySavedFilter>
  get copyWith => CopyWith$Mutation$DestroySavedFilter(this, (i) => i);
}

abstract class CopyWith$Mutation$DestroySavedFilter<TRes> {
  factory CopyWith$Mutation$DestroySavedFilter(
    Mutation$DestroySavedFilter instance,
    TRes Function(Mutation$DestroySavedFilter) then,
  ) = _CopyWithImpl$Mutation$DestroySavedFilter;

  factory CopyWith$Mutation$DestroySavedFilter.stub(TRes res) =
      _CopyWithStubImpl$Mutation$DestroySavedFilter;

  TRes call({bool? destroySavedFilter, String? $__typename});
}

class _CopyWithImpl$Mutation$DestroySavedFilter<TRes>
    implements CopyWith$Mutation$DestroySavedFilter<TRes> {
  _CopyWithImpl$Mutation$DestroySavedFilter(this._instance, this._then);

  final Mutation$DestroySavedFilter _instance;

  final TRes Function(Mutation$DestroySavedFilter) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? destroySavedFilter = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$DestroySavedFilter(
      destroySavedFilter:
          destroySavedFilter == _undefined || destroySavedFilter == null
          ? _instance.destroySavedFilter
          : (destroySavedFilter as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$DestroySavedFilter<TRes>
    implements CopyWith$Mutation$DestroySavedFilter<TRes> {
  _CopyWithStubImpl$Mutation$DestroySavedFilter(this._res);

  TRes _res;

  call({bool? destroySavedFilter, String? $__typename}) => _res;
}

const documentNodeMutationDestroySavedFilter = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'DestroySavedFilter'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'DestroyFilterInput'),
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
            name: NameNode(value: 'destroySavedFilter'),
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
Mutation$DestroySavedFilter _parserFn$Mutation$DestroySavedFilter(
  Map<String, dynamic> data,
) => Mutation$DestroySavedFilter.fromJson(data);
typedef OnMutationCompleted$Mutation$DestroySavedFilter =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$DestroySavedFilter?,
    );

class Options$Mutation$DestroySavedFilter
    extends graphql.MutationOptions<Mutation$DestroySavedFilter> {
  Options$Mutation$DestroySavedFilter({
    String? operationName,
    required Variables$Mutation$DestroySavedFilter variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$DestroySavedFilter? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$DestroySavedFilter? onCompleted,
    graphql.OnMutationUpdate<Mutation$DestroySavedFilter>? update,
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
                     : _parserFn$Mutation$DestroySavedFilter(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationDestroySavedFilter,
         parserFn: _parserFn$Mutation$DestroySavedFilter,
       );

  final OnMutationCompleted$Mutation$DestroySavedFilter? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$DestroySavedFilter
    extends graphql.WatchQueryOptions<Mutation$DestroySavedFilter> {
  WatchOptions$Mutation$DestroySavedFilter({
    String? operationName,
    required Variables$Mutation$DestroySavedFilter variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$DestroySavedFilter? typedOptimisticResult,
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
         document: documentNodeMutationDestroySavedFilter,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$DestroySavedFilter,
       );
}

extension ClientExtension$Mutation$DestroySavedFilter on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$DestroySavedFilter>>
  mutate$DestroySavedFilter(
    Options$Mutation$DestroySavedFilter options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$DestroySavedFilter>
  watchMutation$DestroySavedFilter(
    WatchOptions$Mutation$DestroySavedFilter options,
  ) => this.watchMutation(options);
}

class Mutation$DestroySavedFilter$HookResult {
  Mutation$DestroySavedFilter$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$DestroySavedFilter runMutation;

  final graphql.QueryResult<Mutation$DestroySavedFilter> result;
}

Mutation$DestroySavedFilter$HookResult useMutation$DestroySavedFilter([
  WidgetOptions$Mutation$DestroySavedFilter? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$DestroySavedFilter(),
  );
  return Mutation$DestroySavedFilter$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$DestroySavedFilter>
useWatchMutation$DestroySavedFilter(
  WatchOptions$Mutation$DestroySavedFilter options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$DestroySavedFilter
    extends graphql.MutationOptions<Mutation$DestroySavedFilter> {
  WidgetOptions$Mutation$DestroySavedFilter({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$DestroySavedFilter? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$DestroySavedFilter? onCompleted,
    graphql.OnMutationUpdate<Mutation$DestroySavedFilter>? update,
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
                     : _parserFn$Mutation$DestroySavedFilter(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationDestroySavedFilter,
         parserFn: _parserFn$Mutation$DestroySavedFilter,
       );

  final OnMutationCompleted$Mutation$DestroySavedFilter? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$DestroySavedFilter =
    graphql.MultiSourceResult<Mutation$DestroySavedFilter> Function(
      Variables$Mutation$DestroySavedFilter, {
      Object? optimisticResult,
      Mutation$DestroySavedFilter? typedOptimisticResult,
    });
typedef Builder$Mutation$DestroySavedFilter = widgets.Widget Function(
  RunMutation$Mutation$DestroySavedFilter,
  graphql.QueryResult<Mutation$DestroySavedFilter>?,
);

class Mutation$DestroySavedFilter$Widget
    extends graphql_flutter.Mutation<Mutation$DestroySavedFilter> {
  Mutation$DestroySavedFilter$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$DestroySavedFilter? options,
    required Builder$Mutation$DestroySavedFilter builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$DestroySavedFilter(),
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
