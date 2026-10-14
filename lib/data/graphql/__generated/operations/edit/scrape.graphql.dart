import '../../schema/types/scraper.graphql.dart';

import 'dart:async';

import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$ScrapeSpecData {
  Fragment$ScrapeSpecData({
    this.urls,
    required this.supported_scrapes,
    this.$__typename = 'ScraperSpec',
  });

  factory Fragment$ScrapeSpecData.fromJson(Map<String, dynamic> json) {
    final l$urls = json['urls'];
    final l$supported_scrapes = json['supported_scrapes'];
    final l$$__typename = json['__typename'];
    return Fragment$ScrapeSpecData(
      urls: (l$urls as List<dynamic>?)?.map((e) => (e as String)).toList(),
      supported_scrapes: (l$supported_scrapes as List<dynamic>)
          .map((e) => fromJson$Enum$ScrapeType((e as String)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<String>? urls;

  final List<Enum$ScrapeType> supported_scrapes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$urls = urls;
    _resultData['urls'] = l$urls?.map((e) => e).toList();
    final l$supported_scrapes = supported_scrapes;
    _resultData['supported_scrapes'] = l$supported_scrapes
        .map((e) => toJson$Enum$ScrapeType(e))
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$urls = urls;
    final l$supported_scrapes = supported_scrapes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$urls == null ? null : Object.hashAll(l$urls.map((v) => v)),
      Object.hashAll(l$supported_scrapes.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ScrapeSpecData || runtimeType != other.runtimeType) {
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
    final l$supported_scrapes = supported_scrapes;
    final lOther$supported_scrapes = other.supported_scrapes;
    if (l$supported_scrapes.length != lOther$supported_scrapes.length) {
      return false;
    }
    for (int i = 0; i < l$supported_scrapes.length; i++) {
      final l$supported_scrapes$entry = l$supported_scrapes[i];
      final lOther$supported_scrapes$entry = lOther$supported_scrapes[i];
      if (l$supported_scrapes$entry != lOther$supported_scrapes$entry) {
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

extension UtilityExtension$Fragment$ScrapeSpecData on Fragment$ScrapeSpecData {
  CopyWith$Fragment$ScrapeSpecData<Fragment$ScrapeSpecData> get copyWith =>
      CopyWith$Fragment$ScrapeSpecData(this, (i) => i);
}

abstract class CopyWith$Fragment$ScrapeSpecData<TRes> {
  factory CopyWith$Fragment$ScrapeSpecData(
    Fragment$ScrapeSpecData instance,
    TRes Function(Fragment$ScrapeSpecData) then,
  ) = _CopyWithImpl$Fragment$ScrapeSpecData;

  factory CopyWith$Fragment$ScrapeSpecData.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ScrapeSpecData;

  TRes call({
    List<String>? urls,
    List<Enum$ScrapeType>? supported_scrapes,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$ScrapeSpecData<TRes>
    implements CopyWith$Fragment$ScrapeSpecData<TRes> {
  _CopyWithImpl$Fragment$ScrapeSpecData(this._instance, this._then);

  final Fragment$ScrapeSpecData _instance;

  final TRes Function(Fragment$ScrapeSpecData) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? urls = _undefined,
    Object? supported_scrapes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ScrapeSpecData(
      urls: urls == _undefined ? _instance.urls : (urls as List<String>?),
      supported_scrapes:
          supported_scrapes == _undefined || supported_scrapes == null
          ? _instance.supported_scrapes
          : (supported_scrapes as List<Enum$ScrapeType>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ScrapeSpecData<TRes>
    implements CopyWith$Fragment$ScrapeSpecData<TRes> {
  _CopyWithStubImpl$Fragment$ScrapeSpecData(this._res);

  TRes _res;

  call({
    List<String>? urls,
    List<Enum$ScrapeType>? supported_scrapes,
    String? $__typename,
  }) => _res;
}

const fragmentDefinitionScrapeSpecData = FragmentDefinitionNode(
  name: NameNode(value: 'ScrapeSpecData'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'ScraperSpec'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FieldNode(
        name: NameNode(value: 'urls'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'supported_scrapes'),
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
const documentNodeFragmentScrapeSpecData = DocumentNode(
  definitions: [fragmentDefinitionScrapeSpecData],
);

extension ClientExtension$Fragment$ScrapeSpecData on graphql.GraphQLClient {
  void writeFragment$ScrapeSpecData({
    required Fragment$ScrapeSpecData data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ScrapeSpecData',
        document: documentNodeFragmentScrapeSpecData,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ScrapeSpecData? readFragment$ScrapeSpecData({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ScrapeSpecData',
          document: documentNodeFragmentScrapeSpecData,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ScrapeSpecData.fromJson(result);
  }
}

class Fragment$ScrapedTagRef {
  Fragment$ScrapedTagRef({
    this.stored_id,
    required this.name,
    this.$__typename = 'ScrapedTag',
  });

  factory Fragment$ScrapedTagRef.fromJson(Map<String, dynamic> json) {
    final l$stored_id = json['stored_id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$ScrapedTagRef(
      stored_id: (l$stored_id as String?),
      name: (l$name as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String? stored_id;

  final String name;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stored_id = stored_id;
    _resultData['stored_id'] = l$stored_id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stored_id = stored_id;
    final l$name = name;
    final l$$__typename = $__typename;
    return Object.hashAll([l$stored_id, l$name, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ScrapedTagRef || runtimeType != other.runtimeType) {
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$ScrapedTagRef on Fragment$ScrapedTagRef {
  CopyWith$Fragment$ScrapedTagRef<Fragment$ScrapedTagRef> get copyWith =>
      CopyWith$Fragment$ScrapedTagRef(this, (i) => i);
}

abstract class CopyWith$Fragment$ScrapedTagRef<TRes> {
  factory CopyWith$Fragment$ScrapedTagRef(
    Fragment$ScrapedTagRef instance,
    TRes Function(Fragment$ScrapedTagRef) then,
  ) = _CopyWithImpl$Fragment$ScrapedTagRef;

  factory CopyWith$Fragment$ScrapedTagRef.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ScrapedTagRef;

  TRes call({String? stored_id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$ScrapedTagRef<TRes>
    implements CopyWith$Fragment$ScrapedTagRef<TRes> {
  _CopyWithImpl$Fragment$ScrapedTagRef(this._instance, this._then);

  final Fragment$ScrapedTagRef _instance;

  final TRes Function(Fragment$ScrapedTagRef) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? stored_id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ScrapedTagRef(
      stored_id: stored_id == _undefined
          ? _instance.stored_id
          : (stored_id as String?),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ScrapedTagRef<TRes>
    implements CopyWith$Fragment$ScrapedTagRef<TRes> {
  _CopyWithStubImpl$Fragment$ScrapedTagRef(this._res);

  TRes _res;

  call({String? stored_id, String? name, String? $__typename}) => _res;
}

const fragmentDefinitionScrapedTagRef = FragmentDefinitionNode(
  name: NameNode(value: 'ScrapedTagRef'),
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
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentScrapedTagRef = DocumentNode(
  definitions: [fragmentDefinitionScrapedTagRef],
);

extension ClientExtension$Fragment$ScrapedTagRef on graphql.GraphQLClient {
  void writeFragment$ScrapedTagRef({
    required Fragment$ScrapedTagRef data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ScrapedTagRef',
        document: documentNodeFragmentScrapedTagRef,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ScrapedTagRef? readFragment$ScrapedTagRef({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ScrapedTagRef',
          document: documentNodeFragmentScrapedTagRef,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ScrapedTagRef.fromJson(result);
  }
}

class Fragment$ScrapedStudioRef {
  Fragment$ScrapedStudioRef({
    this.stored_id,
    required this.name,
    this.remote_site_id,
    this.$__typename = 'ScrapedStudio',
  });

  factory Fragment$ScrapedStudioRef.fromJson(Map<String, dynamic> json) {
    final l$stored_id = json['stored_id'];
    final l$name = json['name'];
    final l$remote_site_id = json['remote_site_id'];
    final l$$__typename = json['__typename'];
    return Fragment$ScrapedStudioRef(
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
    if (other is! Fragment$ScrapedStudioRef ||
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

extension UtilityExtension$Fragment$ScrapedStudioRef
    on Fragment$ScrapedStudioRef {
  CopyWith$Fragment$ScrapedStudioRef<Fragment$ScrapedStudioRef> get copyWith =>
      CopyWith$Fragment$ScrapedStudioRef(this, (i) => i);
}

abstract class CopyWith$Fragment$ScrapedStudioRef<TRes> {
  factory CopyWith$Fragment$ScrapedStudioRef(
    Fragment$ScrapedStudioRef instance,
    TRes Function(Fragment$ScrapedStudioRef) then,
  ) = _CopyWithImpl$Fragment$ScrapedStudioRef;

  factory CopyWith$Fragment$ScrapedStudioRef.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ScrapedStudioRef;

  TRes call({
    String? stored_id,
    String? name,
    String? remote_site_id,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$ScrapedStudioRef<TRes>
    implements CopyWith$Fragment$ScrapedStudioRef<TRes> {
  _CopyWithImpl$Fragment$ScrapedStudioRef(this._instance, this._then);

  final Fragment$ScrapedStudioRef _instance;

  final TRes Function(Fragment$ScrapedStudioRef) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? stored_id = _undefined,
    Object? name = _undefined,
    Object? remote_site_id = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ScrapedStudioRef(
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

class _CopyWithStubImpl$Fragment$ScrapedStudioRef<TRes>
    implements CopyWith$Fragment$ScrapedStudioRef<TRes> {
  _CopyWithStubImpl$Fragment$ScrapedStudioRef(this._res);

  TRes _res;

  call({
    String? stored_id,
    String? name,
    String? remote_site_id,
    String? $__typename,
  }) => _res;
}

const fragmentDefinitionScrapedStudioRef = FragmentDefinitionNode(
  name: NameNode(value: 'ScrapedStudioRef'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'ScrapedStudio'), isNonNull: false),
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
);
const documentNodeFragmentScrapedStudioRef = DocumentNode(
  definitions: [fragmentDefinitionScrapedStudioRef],
);

extension ClientExtension$Fragment$ScrapedStudioRef on graphql.GraphQLClient {
  void writeFragment$ScrapedStudioRef({
    required Fragment$ScrapedStudioRef data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ScrapedStudioRef',
        document: documentNodeFragmentScrapedStudioRef,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ScrapedStudioRef? readFragment$ScrapedStudioRef({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ScrapedStudioRef',
          document: documentNodeFragmentScrapedStudioRef,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ScrapedStudioRef.fromJson(result);
  }
}

class Fragment$ScrapedPerformerRef {
  Fragment$ScrapedPerformerRef({
    this.stored_id,
    this.name,
    this.disambiguation,
    this.remote_site_id,
    this.$__typename = 'ScrapedPerformer',
  });

  factory Fragment$ScrapedPerformerRef.fromJson(Map<String, dynamic> json) {
    final l$stored_id = json['stored_id'];
    final l$name = json['name'];
    final l$disambiguation = json['disambiguation'];
    final l$remote_site_id = json['remote_site_id'];
    final l$$__typename = json['__typename'];
    return Fragment$ScrapedPerformerRef(
      stored_id: (l$stored_id as String?),
      name: (l$name as String?),
      disambiguation: (l$disambiguation as String?),
      remote_site_id: (l$remote_site_id as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String? stored_id;

  final String? name;

  final String? disambiguation;

  final String? remote_site_id;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stored_id = stored_id;
    _resultData['stored_id'] = l$stored_id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$disambiguation = disambiguation;
    _resultData['disambiguation'] = l$disambiguation;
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
    final l$disambiguation = disambiguation;
    final l$remote_site_id = remote_site_id;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$stored_id,
      l$name,
      l$disambiguation,
      l$remote_site_id,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ScrapedPerformerRef ||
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
    final l$disambiguation = disambiguation;
    final lOther$disambiguation = other.disambiguation;
    if (l$disambiguation != lOther$disambiguation) {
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

extension UtilityExtension$Fragment$ScrapedPerformerRef
    on Fragment$ScrapedPerformerRef {
  CopyWith$Fragment$ScrapedPerformerRef<Fragment$ScrapedPerformerRef>
  get copyWith => CopyWith$Fragment$ScrapedPerformerRef(this, (i) => i);
}

abstract class CopyWith$Fragment$ScrapedPerformerRef<TRes> {
  factory CopyWith$Fragment$ScrapedPerformerRef(
    Fragment$ScrapedPerformerRef instance,
    TRes Function(Fragment$ScrapedPerformerRef) then,
  ) = _CopyWithImpl$Fragment$ScrapedPerformerRef;

  factory CopyWith$Fragment$ScrapedPerformerRef.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ScrapedPerformerRef;

  TRes call({
    String? stored_id,
    String? name,
    String? disambiguation,
    String? remote_site_id,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$ScrapedPerformerRef<TRes>
    implements CopyWith$Fragment$ScrapedPerformerRef<TRes> {
  _CopyWithImpl$Fragment$ScrapedPerformerRef(this._instance, this._then);

  final Fragment$ScrapedPerformerRef _instance;

  final TRes Function(Fragment$ScrapedPerformerRef) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? stored_id = _undefined,
    Object? name = _undefined,
    Object? disambiguation = _undefined,
    Object? remote_site_id = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ScrapedPerformerRef(
      stored_id: stored_id == _undefined
          ? _instance.stored_id
          : (stored_id as String?),
      name: name == _undefined ? _instance.name : (name as String?),
      disambiguation: disambiguation == _undefined
          ? _instance.disambiguation
          : (disambiguation as String?),
      remote_site_id: remote_site_id == _undefined
          ? _instance.remote_site_id
          : (remote_site_id as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ScrapedPerformerRef<TRes>
    implements CopyWith$Fragment$ScrapedPerformerRef<TRes> {
  _CopyWithStubImpl$Fragment$ScrapedPerformerRef(this._res);

  TRes _res;

  call({
    String? stored_id,
    String? name,
    String? disambiguation,
    String? remote_site_id,
    String? $__typename,
  }) => _res;
}

const fragmentDefinitionScrapedPerformerRef = FragmentDefinitionNode(
  name: NameNode(value: 'ScrapedPerformerRef'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(
      name: NameNode(value: 'ScrapedPerformer'),
      isNonNull: false,
    ),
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
        name: NameNode(value: 'disambiguation'),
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
);
const documentNodeFragmentScrapedPerformerRef = DocumentNode(
  definitions: [fragmentDefinitionScrapedPerformerRef],
);

extension ClientExtension$Fragment$ScrapedPerformerRef
    on graphql.GraphQLClient {
  void writeFragment$ScrapedPerformerRef({
    required Fragment$ScrapedPerformerRef data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ScrapedPerformerRef',
        document: documentNodeFragmentScrapedPerformerRef,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ScrapedPerformerRef? readFragment$ScrapedPerformerRef({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ScrapedPerformerRef',
          document: documentNodeFragmentScrapedPerformerRef,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null
        ? null
        : Fragment$ScrapedPerformerRef.fromJson(result);
  }
}

class Fragment$ScrapedGroupRef {
  Fragment$ScrapedGroupRef({
    this.stored_id,
    this.name,
    this.$__typename = 'ScrapedGroup',
  });

  factory Fragment$ScrapedGroupRef.fromJson(Map<String, dynamic> json) {
    final l$stored_id = json['stored_id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$ScrapedGroupRef(
      stored_id: (l$stored_id as String?),
      name: (l$name as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String? stored_id;

  final String? name;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stored_id = stored_id;
    _resultData['stored_id'] = l$stored_id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stored_id = stored_id;
    final l$name = name;
    final l$$__typename = $__typename;
    return Object.hashAll([l$stored_id, l$name, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ScrapedGroupRef ||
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$ScrapedGroupRef
    on Fragment$ScrapedGroupRef {
  CopyWith$Fragment$ScrapedGroupRef<Fragment$ScrapedGroupRef> get copyWith =>
      CopyWith$Fragment$ScrapedGroupRef(this, (i) => i);
}

abstract class CopyWith$Fragment$ScrapedGroupRef<TRes> {
  factory CopyWith$Fragment$ScrapedGroupRef(
    Fragment$ScrapedGroupRef instance,
    TRes Function(Fragment$ScrapedGroupRef) then,
  ) = _CopyWithImpl$Fragment$ScrapedGroupRef;

  factory CopyWith$Fragment$ScrapedGroupRef.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ScrapedGroupRef;

  TRes call({String? stored_id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$ScrapedGroupRef<TRes>
    implements CopyWith$Fragment$ScrapedGroupRef<TRes> {
  _CopyWithImpl$Fragment$ScrapedGroupRef(this._instance, this._then);

  final Fragment$ScrapedGroupRef _instance;

  final TRes Function(Fragment$ScrapedGroupRef) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? stored_id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ScrapedGroupRef(
      stored_id: stored_id == _undefined
          ? _instance.stored_id
          : (stored_id as String?),
      name: name == _undefined ? _instance.name : (name as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ScrapedGroupRef<TRes>
    implements CopyWith$Fragment$ScrapedGroupRef<TRes> {
  _CopyWithStubImpl$Fragment$ScrapedGroupRef(this._res);

  TRes _res;

  call({String? stored_id, String? name, String? $__typename}) => _res;
}

const fragmentDefinitionScrapedGroupRef = FragmentDefinitionNode(
  name: NameNode(value: 'ScrapedGroupRef'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'ScrapedGroup'), isNonNull: false),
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
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentScrapedGroupRef = DocumentNode(
  definitions: [fragmentDefinitionScrapedGroupRef],
);

extension ClientExtension$Fragment$ScrapedGroupRef on graphql.GraphQLClient {
  void writeFragment$ScrapedGroupRef({
    required Fragment$ScrapedGroupRef data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ScrapedGroupRef',
        document: documentNodeFragmentScrapedGroupRef,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ScrapedGroupRef? readFragment$ScrapedGroupRef({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ScrapedGroupRef',
          document: documentNodeFragmentScrapedGroupRef,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ScrapedGroupRef.fromJson(result);
  }
}

class Fragment$ScrapedSceneData {
  Fragment$ScrapedSceneData({
    this.title,
    this.code,
    this.details,
    this.director,
    this.urls,
    this.date,
    this.image,
    this.duration,
    this.remote_site_id,
    this.studio,
    this.tags,
    this.performers,
    this.groups,
    this.$__typename = 'ScrapedScene',
  });

  factory Fragment$ScrapedSceneData.fromJson(Map<String, dynamic> json) {
    final l$title = json['title'];
    final l$code = json['code'];
    final l$details = json['details'];
    final l$director = json['director'];
    final l$urls = json['urls'];
    final l$date = json['date'];
    final l$image = json['image'];
    final l$duration = json['duration'];
    final l$remote_site_id = json['remote_site_id'];
    final l$studio = json['studio'];
    final l$tags = json['tags'];
    final l$performers = json['performers'];
    final l$groups = json['groups'];
    final l$$__typename = json['__typename'];
    return Fragment$ScrapedSceneData(
      title: (l$title as String?),
      code: (l$code as String?),
      details: (l$details as String?),
      director: (l$director as String?),
      urls: (l$urls as List<dynamic>?)?.map((e) => (e as String)).toList(),
      date: (l$date as String?),
      image: (l$image as String?),
      duration: (l$duration as int?),
      remote_site_id: (l$remote_site_id as String?),
      studio: l$studio == null
          ? null
          : Fragment$ScrapedStudioRef.fromJson(
              (l$studio as Map<String, dynamic>),
            ),
      tags: (l$tags as List<dynamic>?)
          ?.map(
            (e) => Fragment$ScrapedTagRef.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      performers: (l$performers as List<dynamic>?)
          ?.map(
            (e) => Fragment$ScrapedPerformerRef.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      groups: (l$groups as List<dynamic>?)
          ?.map(
            (e) =>
                Fragment$ScrapedGroupRef.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String? title;

  final String? code;

  final String? details;

  final String? director;

  final List<String>? urls;

  final String? date;

  final String? image;

  final int? duration;

  final String? remote_site_id;

  final Fragment$ScrapedStudioRef? studio;

  final List<Fragment$ScrapedTagRef>? tags;

  final List<Fragment$ScrapedPerformerRef>? performers;

  final List<Fragment$ScrapedGroupRef>? groups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$title = title;
    _resultData['title'] = l$title;
    final l$code = code;
    _resultData['code'] = l$code;
    final l$details = details;
    _resultData['details'] = l$details;
    final l$director = director;
    _resultData['director'] = l$director;
    final l$urls = urls;
    _resultData['urls'] = l$urls?.map((e) => e).toList();
    final l$date = date;
    _resultData['date'] = l$date;
    final l$image = image;
    _resultData['image'] = l$image;
    final l$duration = duration;
    _resultData['duration'] = l$duration;
    final l$remote_site_id = remote_site_id;
    _resultData['remote_site_id'] = l$remote_site_id;
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$tags = tags;
    _resultData['tags'] = l$tags?.map((e) => e.toJson()).toList();
    final l$performers = performers;
    _resultData['performers'] = l$performers?.map((e) => e.toJson()).toList();
    final l$groups = groups;
    _resultData['groups'] = l$groups?.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$title = title;
    final l$code = code;
    final l$details = details;
    final l$director = director;
    final l$urls = urls;
    final l$date = date;
    final l$image = image;
    final l$duration = duration;
    final l$remote_site_id = remote_site_id;
    final l$studio = studio;
    final l$tags = tags;
    final l$performers = performers;
    final l$groups = groups;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$title,
      l$code,
      l$details,
      l$director,
      l$urls == null ? null : Object.hashAll(l$urls.map((v) => v)),
      l$date,
      l$image,
      l$duration,
      l$remote_site_id,
      l$studio,
      l$tags == null ? null : Object.hashAll(l$tags.map((v) => v)),
      l$performers == null ? null : Object.hashAll(l$performers.map((v) => v)),
      l$groups == null ? null : Object.hashAll(l$groups.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ScrapedSceneData ||
        runtimeType != other.runtimeType) {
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
    final l$date = date;
    final lOther$date = other.date;
    if (l$date != lOther$date) {
      return false;
    }
    final l$image = image;
    final lOther$image = other.image;
    if (l$image != lOther$image) {
      return false;
    }
    final l$duration = duration;
    final lOther$duration = other.duration;
    if (l$duration != lOther$duration) {
      return false;
    }
    final l$remote_site_id = remote_site_id;
    final lOther$remote_site_id = other.remote_site_id;
    if (l$remote_site_id != lOther$remote_site_id) {
      return false;
    }
    final l$studio = studio;
    final lOther$studio = other.studio;
    if (l$studio != lOther$studio) {
      return false;
    }
    final l$tags = tags;
    final lOther$tags = other.tags;
    if (l$tags != null && lOther$tags != null) {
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
    } else if (l$tags != lOther$tags) {
      return false;
    }
    final l$performers = performers;
    final lOther$performers = other.performers;
    if (l$performers != null && lOther$performers != null) {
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
    } else if (l$performers != lOther$performers) {
      return false;
    }
    final l$groups = groups;
    final lOther$groups = other.groups;
    if (l$groups != null && lOther$groups != null) {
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
    } else if (l$groups != lOther$groups) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$ScrapedSceneData
    on Fragment$ScrapedSceneData {
  CopyWith$Fragment$ScrapedSceneData<Fragment$ScrapedSceneData> get copyWith =>
      CopyWith$Fragment$ScrapedSceneData(this, (i) => i);
}

abstract class CopyWith$Fragment$ScrapedSceneData<TRes> {
  factory CopyWith$Fragment$ScrapedSceneData(
    Fragment$ScrapedSceneData instance,
    TRes Function(Fragment$ScrapedSceneData) then,
  ) = _CopyWithImpl$Fragment$ScrapedSceneData;

  factory CopyWith$Fragment$ScrapedSceneData.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ScrapedSceneData;

  TRes call({
    String? title,
    String? code,
    String? details,
    String? director,
    List<String>? urls,
    String? date,
    String? image,
    int? duration,
    String? remote_site_id,
    Fragment$ScrapedStudioRef? studio,
    List<Fragment$ScrapedTagRef>? tags,
    List<Fragment$ScrapedPerformerRef>? performers,
    List<Fragment$ScrapedGroupRef>? groups,
    String? $__typename,
  });
  CopyWith$Fragment$ScrapedStudioRef<TRes> get studio;
  TRes tags(
    Iterable<Fragment$ScrapedTagRef>? Function(
      Iterable<CopyWith$Fragment$ScrapedTagRef<Fragment$ScrapedTagRef>>?,
    )
    _fn,
  );
  TRes performers(
    Iterable<Fragment$ScrapedPerformerRef>? Function(
      Iterable<
        CopyWith$Fragment$ScrapedPerformerRef<Fragment$ScrapedPerformerRef>
      >?,
    )
    _fn,
  );
  TRes groups(
    Iterable<Fragment$ScrapedGroupRef>? Function(
      Iterable<CopyWith$Fragment$ScrapedGroupRef<Fragment$ScrapedGroupRef>>?,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$ScrapedSceneData<TRes>
    implements CopyWith$Fragment$ScrapedSceneData<TRes> {
  _CopyWithImpl$Fragment$ScrapedSceneData(this._instance, this._then);

  final Fragment$ScrapedSceneData _instance;

  final TRes Function(Fragment$ScrapedSceneData) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? title = _undefined,
    Object? code = _undefined,
    Object? details = _undefined,
    Object? director = _undefined,
    Object? urls = _undefined,
    Object? date = _undefined,
    Object? image = _undefined,
    Object? duration = _undefined,
    Object? remote_site_id = _undefined,
    Object? studio = _undefined,
    Object? tags = _undefined,
    Object? performers = _undefined,
    Object? groups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ScrapedSceneData(
      title: title == _undefined ? _instance.title : (title as String?),
      code: code == _undefined ? _instance.code : (code as String?),
      details: details == _undefined ? _instance.details : (details as String?),
      director: director == _undefined
          ? _instance.director
          : (director as String?),
      urls: urls == _undefined ? _instance.urls : (urls as List<String>?),
      date: date == _undefined ? _instance.date : (date as String?),
      image: image == _undefined ? _instance.image : (image as String?),
      duration: duration == _undefined
          ? _instance.duration
          : (duration as int?),
      remote_site_id: remote_site_id == _undefined
          ? _instance.remote_site_id
          : (remote_site_id as String?),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$ScrapedStudioRef?),
      tags: tags == _undefined
          ? _instance.tags
          : (tags as List<Fragment$ScrapedTagRef>?),
      performers: performers == _undefined
          ? _instance.performers
          : (performers as List<Fragment$ScrapedPerformerRef>?),
      groups: groups == _undefined
          ? _instance.groups
          : (groups as List<Fragment$ScrapedGroupRef>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ScrapedStudioRef<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Fragment$ScrapedStudioRef.stub(_then(_instance))
        : CopyWith$Fragment$ScrapedStudioRef(
            local$studio,
            (e) => call(studio: e),
          );
  }

  TRes tags(
    Iterable<Fragment$ScrapedTagRef>? Function(
      Iterable<CopyWith$Fragment$ScrapedTagRef<Fragment$ScrapedTagRef>>?,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags?.map((e) => CopyWith$Fragment$ScrapedTagRef(e, (i) => i)),
    )?.toList(),
  );

  TRes performers(
    Iterable<Fragment$ScrapedPerformerRef>? Function(
      Iterable<
        CopyWith$Fragment$ScrapedPerformerRef<Fragment$ScrapedPerformerRef>
      >?,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers?.map(
        (e) => CopyWith$Fragment$ScrapedPerformerRef(e, (i) => i),
      ),
    )?.toList(),
  );

  TRes groups(
    Iterable<Fragment$ScrapedGroupRef>? Function(
      Iterable<CopyWith$Fragment$ScrapedGroupRef<Fragment$ScrapedGroupRef>>?,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups?.map(
        (e) => CopyWith$Fragment$ScrapedGroupRef(e, (i) => i),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Fragment$ScrapedSceneData<TRes>
    implements CopyWith$Fragment$ScrapedSceneData<TRes> {
  _CopyWithStubImpl$Fragment$ScrapedSceneData(this._res);

  TRes _res;

  call({
    String? title,
    String? code,
    String? details,
    String? director,
    List<String>? urls,
    String? date,
    String? image,
    int? duration,
    String? remote_site_id,
    Fragment$ScrapedStudioRef? studio,
    List<Fragment$ScrapedTagRef>? tags,
    List<Fragment$ScrapedPerformerRef>? performers,
    List<Fragment$ScrapedGroupRef>? groups,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$ScrapedStudioRef<TRes> get studio =>
      CopyWith$Fragment$ScrapedStudioRef.stub(_res);

  tags(_fn) => _res;

  performers(_fn) => _res;

  groups(_fn) => _res;
}

const fragmentDefinitionScrapedSceneData = FragmentDefinitionNode(
  name: NameNode(value: 'ScrapedSceneData'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'ScrapedScene'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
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
        name: NameNode(value: 'date'),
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
        name: NameNode(value: 'duration'),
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
        name: NameNode(value: 'studio'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'ScrapedStudioRef'),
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
              name: NameNode(value: 'ScrapedTagRef'),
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
              name: NameNode(value: 'ScrapedPerformerRef'),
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
              name: NameNode(value: 'ScrapedGroupRef'),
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
const documentNodeFragmentScrapedSceneData = DocumentNode(
  definitions: [
    fragmentDefinitionScrapedSceneData,
    fragmentDefinitionScrapedStudioRef,
    fragmentDefinitionScrapedTagRef,
    fragmentDefinitionScrapedPerformerRef,
    fragmentDefinitionScrapedGroupRef,
  ],
);

extension ClientExtension$Fragment$ScrapedSceneData on graphql.GraphQLClient {
  void writeFragment$ScrapedSceneData({
    required Fragment$ScrapedSceneData data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ScrapedSceneData',
        document: documentNodeFragmentScrapedSceneData,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ScrapedSceneData? readFragment$ScrapedSceneData({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ScrapedSceneData',
          document: documentNodeFragmentScrapedSceneData,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ScrapedSceneData.fromJson(result);
  }
}

class Fragment$ScrapedPerformerData {
  Fragment$ScrapedPerformerData({
    this.stored_id,
    this.name,
    this.disambiguation,
    this.gender,
    this.urls,
    this.birthdate,
    this.death_date,
    this.ethnicity,
    this.country,
    this.eye_color,
    this.hair_color,
    this.height,
    this.weight,
    this.measurements,
    this.fake_tits,
    this.penis_length,
    this.circumcised,
    this.career_length,
    this.career_start,
    this.career_end,
    this.tattoos,
    this.piercings,
    this.aliases,
    this.details,
    this.images,
    this.remote_site_id,
    this.tags,
    this.$__typename = 'ScrapedPerformer',
  });

  factory Fragment$ScrapedPerformerData.fromJson(Map<String, dynamic> json) {
    final l$stored_id = json['stored_id'];
    final l$name = json['name'];
    final l$disambiguation = json['disambiguation'];
    final l$gender = json['gender'];
    final l$urls = json['urls'];
    final l$birthdate = json['birthdate'];
    final l$death_date = json['death_date'];
    final l$ethnicity = json['ethnicity'];
    final l$country = json['country'];
    final l$eye_color = json['eye_color'];
    final l$hair_color = json['hair_color'];
    final l$height = json['height'];
    final l$weight = json['weight'];
    final l$measurements = json['measurements'];
    final l$fake_tits = json['fake_tits'];
    final l$penis_length = json['penis_length'];
    final l$circumcised = json['circumcised'];
    final l$career_length = json['career_length'];
    final l$career_start = json['career_start'];
    final l$career_end = json['career_end'];
    final l$tattoos = json['tattoos'];
    final l$piercings = json['piercings'];
    final l$aliases = json['aliases'];
    final l$details = json['details'];
    final l$images = json['images'];
    final l$remote_site_id = json['remote_site_id'];
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Fragment$ScrapedPerformerData(
      stored_id: (l$stored_id as String?),
      name: (l$name as String?),
      disambiguation: (l$disambiguation as String?),
      gender: (l$gender as String?),
      urls: (l$urls as List<dynamic>?)?.map((e) => (e as String)).toList(),
      birthdate: (l$birthdate as String?),
      death_date: (l$death_date as String?),
      ethnicity: (l$ethnicity as String?),
      country: (l$country as String?),
      eye_color: (l$eye_color as String?),
      hair_color: (l$hair_color as String?),
      height: (l$height as String?),
      weight: (l$weight as String?),
      measurements: (l$measurements as String?),
      fake_tits: (l$fake_tits as String?),
      penis_length: (l$penis_length as String?),
      circumcised: (l$circumcised as String?),
      career_length: (l$career_length as String?),
      career_start: (l$career_start as String?),
      career_end: (l$career_end as String?),
      tattoos: (l$tattoos as String?),
      piercings: (l$piercings as String?),
      aliases: (l$aliases as String?),
      details: (l$details as String?),
      images: (l$images as List<dynamic>?)?.map((e) => (e as String)).toList(),
      remote_site_id: (l$remote_site_id as String?),
      tags: (l$tags as List<dynamic>?)
          ?.map(
            (e) => Fragment$ScrapedTagRef.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String? stored_id;

  final String? name;

  final String? disambiguation;

  final String? gender;

  final List<String>? urls;

  final String? birthdate;

  final String? death_date;

  final String? ethnicity;

  final String? country;

  final String? eye_color;

  final String? hair_color;

  final String? height;

  final String? weight;

  final String? measurements;

  final String? fake_tits;

  final String? penis_length;

  final String? circumcised;

  @Deprecated('Use career_start and career_end')
  final String? career_length;

  final String? career_start;

  final String? career_end;

  final String? tattoos;

  final String? piercings;

  final String? aliases;

  final String? details;

  final List<String>? images;

  final String? remote_site_id;

  final List<Fragment$ScrapedTagRef>? tags;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stored_id = stored_id;
    _resultData['stored_id'] = l$stored_id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$disambiguation = disambiguation;
    _resultData['disambiguation'] = l$disambiguation;
    final l$gender = gender;
    _resultData['gender'] = l$gender;
    final l$urls = urls;
    _resultData['urls'] = l$urls?.map((e) => e).toList();
    final l$birthdate = birthdate;
    _resultData['birthdate'] = l$birthdate;
    final l$death_date = death_date;
    _resultData['death_date'] = l$death_date;
    final l$ethnicity = ethnicity;
    _resultData['ethnicity'] = l$ethnicity;
    final l$country = country;
    _resultData['country'] = l$country;
    final l$eye_color = eye_color;
    _resultData['eye_color'] = l$eye_color;
    final l$hair_color = hair_color;
    _resultData['hair_color'] = l$hair_color;
    final l$height = height;
    _resultData['height'] = l$height;
    final l$weight = weight;
    _resultData['weight'] = l$weight;
    final l$measurements = measurements;
    _resultData['measurements'] = l$measurements;
    final l$fake_tits = fake_tits;
    _resultData['fake_tits'] = l$fake_tits;
    final l$penis_length = penis_length;
    _resultData['penis_length'] = l$penis_length;
    final l$circumcised = circumcised;
    _resultData['circumcised'] = l$circumcised;
    final l$career_length = career_length;
    _resultData['career_length'] = l$career_length;
    final l$career_start = career_start;
    _resultData['career_start'] = l$career_start;
    final l$career_end = career_end;
    _resultData['career_end'] = l$career_end;
    final l$tattoos = tattoos;
    _resultData['tattoos'] = l$tattoos;
    final l$piercings = piercings;
    _resultData['piercings'] = l$piercings;
    final l$aliases = aliases;
    _resultData['aliases'] = l$aliases;
    final l$details = details;
    _resultData['details'] = l$details;
    final l$images = images;
    _resultData['images'] = l$images?.map((e) => e).toList();
    final l$remote_site_id = remote_site_id;
    _resultData['remote_site_id'] = l$remote_site_id;
    final l$tags = tags;
    _resultData['tags'] = l$tags?.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stored_id = stored_id;
    final l$name = name;
    final l$disambiguation = disambiguation;
    final l$gender = gender;
    final l$urls = urls;
    final l$birthdate = birthdate;
    final l$death_date = death_date;
    final l$ethnicity = ethnicity;
    final l$country = country;
    final l$eye_color = eye_color;
    final l$hair_color = hair_color;
    final l$height = height;
    final l$weight = weight;
    final l$measurements = measurements;
    final l$fake_tits = fake_tits;
    final l$penis_length = penis_length;
    final l$circumcised = circumcised;
    final l$career_length = career_length;
    final l$career_start = career_start;
    final l$career_end = career_end;
    final l$tattoos = tattoos;
    final l$piercings = piercings;
    final l$aliases = aliases;
    final l$details = details;
    final l$images = images;
    final l$remote_site_id = remote_site_id;
    final l$tags = tags;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$stored_id,
      l$name,
      l$disambiguation,
      l$gender,
      l$urls == null ? null : Object.hashAll(l$urls.map((v) => v)),
      l$birthdate,
      l$death_date,
      l$ethnicity,
      l$country,
      l$eye_color,
      l$hair_color,
      l$height,
      l$weight,
      l$measurements,
      l$fake_tits,
      l$penis_length,
      l$circumcised,
      l$career_length,
      l$career_start,
      l$career_end,
      l$tattoos,
      l$piercings,
      l$aliases,
      l$details,
      l$images == null ? null : Object.hashAll(l$images.map((v) => v)),
      l$remote_site_id,
      l$tags == null ? null : Object.hashAll(l$tags.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ScrapedPerformerData ||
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
    final l$ethnicity = ethnicity;
    final lOther$ethnicity = other.ethnicity;
    if (l$ethnicity != lOther$ethnicity) {
      return false;
    }
    final l$country = country;
    final lOther$country = other.country;
    if (l$country != lOther$country) {
      return false;
    }
    final l$eye_color = eye_color;
    final lOther$eye_color = other.eye_color;
    if (l$eye_color != lOther$eye_color) {
      return false;
    }
    final l$hair_color = hair_color;
    final lOther$hair_color = other.hair_color;
    if (l$hair_color != lOther$hair_color) {
      return false;
    }
    final l$height = height;
    final lOther$height = other.height;
    if (l$height != lOther$height) {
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
    final l$career_length = career_length;
    final lOther$career_length = other.career_length;
    if (l$career_length != lOther$career_length) {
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
    final l$aliases = aliases;
    final lOther$aliases = other.aliases;
    if (l$aliases != lOther$aliases) {
      return false;
    }
    final l$details = details;
    final lOther$details = other.details;
    if (l$details != lOther$details) {
      return false;
    }
    final l$images = images;
    final lOther$images = other.images;
    if (l$images != null && lOther$images != null) {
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
    } else if (l$images != lOther$images) {
      return false;
    }
    final l$remote_site_id = remote_site_id;
    final lOther$remote_site_id = other.remote_site_id;
    if (l$remote_site_id != lOther$remote_site_id) {
      return false;
    }
    final l$tags = tags;
    final lOther$tags = other.tags;
    if (l$tags != null && lOther$tags != null) {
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
    } else if (l$tags != lOther$tags) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$ScrapedPerformerData
    on Fragment$ScrapedPerformerData {
  CopyWith$Fragment$ScrapedPerformerData<Fragment$ScrapedPerformerData>
  get copyWith => CopyWith$Fragment$ScrapedPerformerData(this, (i) => i);
}

abstract class CopyWith$Fragment$ScrapedPerformerData<TRes> {
  factory CopyWith$Fragment$ScrapedPerformerData(
    Fragment$ScrapedPerformerData instance,
    TRes Function(Fragment$ScrapedPerformerData) then,
  ) = _CopyWithImpl$Fragment$ScrapedPerformerData;

  factory CopyWith$Fragment$ScrapedPerformerData.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ScrapedPerformerData;

  TRes call({
    String? stored_id,
    String? name,
    String? disambiguation,
    String? gender,
    List<String>? urls,
    String? birthdate,
    String? death_date,
    String? ethnicity,
    String? country,
    String? eye_color,
    String? hair_color,
    String? height,
    String? weight,
    String? measurements,
    String? fake_tits,
    String? penis_length,
    String? circumcised,
    String? career_length,
    String? career_start,
    String? career_end,
    String? tattoos,
    String? piercings,
    String? aliases,
    String? details,
    List<String>? images,
    String? remote_site_id,
    List<Fragment$ScrapedTagRef>? tags,
    String? $__typename,
  });
  TRes tags(
    Iterable<Fragment$ScrapedTagRef>? Function(
      Iterable<CopyWith$Fragment$ScrapedTagRef<Fragment$ScrapedTagRef>>?,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$ScrapedPerformerData<TRes>
    implements CopyWith$Fragment$ScrapedPerformerData<TRes> {
  _CopyWithImpl$Fragment$ScrapedPerformerData(this._instance, this._then);

  final Fragment$ScrapedPerformerData _instance;

  final TRes Function(Fragment$ScrapedPerformerData) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? stored_id = _undefined,
    Object? name = _undefined,
    Object? disambiguation = _undefined,
    Object? gender = _undefined,
    Object? urls = _undefined,
    Object? birthdate = _undefined,
    Object? death_date = _undefined,
    Object? ethnicity = _undefined,
    Object? country = _undefined,
    Object? eye_color = _undefined,
    Object? hair_color = _undefined,
    Object? height = _undefined,
    Object? weight = _undefined,
    Object? measurements = _undefined,
    Object? fake_tits = _undefined,
    Object? penis_length = _undefined,
    Object? circumcised = _undefined,
    Object? career_length = _undefined,
    Object? career_start = _undefined,
    Object? career_end = _undefined,
    Object? tattoos = _undefined,
    Object? piercings = _undefined,
    Object? aliases = _undefined,
    Object? details = _undefined,
    Object? images = _undefined,
    Object? remote_site_id = _undefined,
    Object? tags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ScrapedPerformerData(
      stored_id: stored_id == _undefined
          ? _instance.stored_id
          : (stored_id as String?),
      name: name == _undefined ? _instance.name : (name as String?),
      disambiguation: disambiguation == _undefined
          ? _instance.disambiguation
          : (disambiguation as String?),
      gender: gender == _undefined ? _instance.gender : (gender as String?),
      urls: urls == _undefined ? _instance.urls : (urls as List<String>?),
      birthdate: birthdate == _undefined
          ? _instance.birthdate
          : (birthdate as String?),
      death_date: death_date == _undefined
          ? _instance.death_date
          : (death_date as String?),
      ethnicity: ethnicity == _undefined
          ? _instance.ethnicity
          : (ethnicity as String?),
      country: country == _undefined ? _instance.country : (country as String?),
      eye_color: eye_color == _undefined
          ? _instance.eye_color
          : (eye_color as String?),
      hair_color: hair_color == _undefined
          ? _instance.hair_color
          : (hair_color as String?),
      height: height == _undefined ? _instance.height : (height as String?),
      weight: weight == _undefined ? _instance.weight : (weight as String?),
      measurements: measurements == _undefined
          ? _instance.measurements
          : (measurements as String?),
      fake_tits: fake_tits == _undefined
          ? _instance.fake_tits
          : (fake_tits as String?),
      penis_length: penis_length == _undefined
          ? _instance.penis_length
          : (penis_length as String?),
      circumcised: circumcised == _undefined
          ? _instance.circumcised
          : (circumcised as String?),
      career_length: career_length == _undefined
          ? _instance.career_length
          : (career_length as String?),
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
      aliases: aliases == _undefined ? _instance.aliases : (aliases as String?),
      details: details == _undefined ? _instance.details : (details as String?),
      images: images == _undefined
          ? _instance.images
          : (images as List<String>?),
      remote_site_id: remote_site_id == _undefined
          ? _instance.remote_site_id
          : (remote_site_id as String?),
      tags: tags == _undefined
          ? _instance.tags
          : (tags as List<Fragment$ScrapedTagRef>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes tags(
    Iterable<Fragment$ScrapedTagRef>? Function(
      Iterable<CopyWith$Fragment$ScrapedTagRef<Fragment$ScrapedTagRef>>?,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags?.map((e) => CopyWith$Fragment$ScrapedTagRef(e, (i) => i)),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Fragment$ScrapedPerformerData<TRes>
    implements CopyWith$Fragment$ScrapedPerformerData<TRes> {
  _CopyWithStubImpl$Fragment$ScrapedPerformerData(this._res);

  TRes _res;

  call({
    String? stored_id,
    String? name,
    String? disambiguation,
    String? gender,
    List<String>? urls,
    String? birthdate,
    String? death_date,
    String? ethnicity,
    String? country,
    String? eye_color,
    String? hair_color,
    String? height,
    String? weight,
    String? measurements,
    String? fake_tits,
    String? penis_length,
    String? circumcised,
    String? career_length,
    String? career_start,
    String? career_end,
    String? tattoos,
    String? piercings,
    String? aliases,
    String? details,
    List<String>? images,
    String? remote_site_id,
    List<Fragment$ScrapedTagRef>? tags,
    String? $__typename,
  }) => _res;

  tags(_fn) => _res;
}

const fragmentDefinitionScrapedPerformerData = FragmentDefinitionNode(
  name: NameNode(value: 'ScrapedPerformerData'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(
      name: NameNode(value: 'ScrapedPerformer'),
      isNonNull: false,
    ),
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
        name: NameNode(value: 'urls'),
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
        name: NameNode(value: 'ethnicity'),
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
        name: NameNode(value: 'eye_color'),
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
        name: NameNode(value: 'height'),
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
        name: NameNode(value: 'career_length'),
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
        name: NameNode(value: 'images'),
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
        name: NameNode(value: 'tags'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'ScrapedTagRef'),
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
const documentNodeFragmentScrapedPerformerData = DocumentNode(
  definitions: [
    fragmentDefinitionScrapedPerformerData,
    fragmentDefinitionScrapedTagRef,
  ],
);

extension ClientExtension$Fragment$ScrapedPerformerData
    on graphql.GraphQLClient {
  void writeFragment$ScrapedPerformerData({
    required Fragment$ScrapedPerformerData data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ScrapedPerformerData',
        document: documentNodeFragmentScrapedPerformerData,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ScrapedPerformerData? readFragment$ScrapedPerformerData({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ScrapedPerformerData',
          document: documentNodeFragmentScrapedPerformerData,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null
        ? null
        : Fragment$ScrapedPerformerData.fromJson(result);
  }
}

class Fragment$ScrapedGalleryData {
  Fragment$ScrapedGalleryData({
    this.title,
    this.code,
    this.details,
    this.photographer,
    this.urls,
    this.date,
    this.studio,
    this.tags,
    this.performers,
    this.$__typename = 'ScrapedGallery',
  });

  factory Fragment$ScrapedGalleryData.fromJson(Map<String, dynamic> json) {
    final l$title = json['title'];
    final l$code = json['code'];
    final l$details = json['details'];
    final l$photographer = json['photographer'];
    final l$urls = json['urls'];
    final l$date = json['date'];
    final l$studio = json['studio'];
    final l$tags = json['tags'];
    final l$performers = json['performers'];
    final l$$__typename = json['__typename'];
    return Fragment$ScrapedGalleryData(
      title: (l$title as String?),
      code: (l$code as String?),
      details: (l$details as String?),
      photographer: (l$photographer as String?),
      urls: (l$urls as List<dynamic>?)?.map((e) => (e as String)).toList(),
      date: (l$date as String?),
      studio: l$studio == null
          ? null
          : Fragment$ScrapedStudioRef.fromJson(
              (l$studio as Map<String, dynamic>),
            ),
      tags: (l$tags as List<dynamic>?)
          ?.map(
            (e) => Fragment$ScrapedTagRef.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      performers: (l$performers as List<dynamic>?)
          ?.map(
            (e) => Fragment$ScrapedPerformerRef.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String? title;

  final String? code;

  final String? details;

  final String? photographer;

  final List<String>? urls;

  final String? date;

  final Fragment$ScrapedStudioRef? studio;

  final List<Fragment$ScrapedTagRef>? tags;

  final List<Fragment$ScrapedPerformerRef>? performers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$title = title;
    _resultData['title'] = l$title;
    final l$code = code;
    _resultData['code'] = l$code;
    final l$details = details;
    _resultData['details'] = l$details;
    final l$photographer = photographer;
    _resultData['photographer'] = l$photographer;
    final l$urls = urls;
    _resultData['urls'] = l$urls?.map((e) => e).toList();
    final l$date = date;
    _resultData['date'] = l$date;
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$tags = tags;
    _resultData['tags'] = l$tags?.map((e) => e.toJson()).toList();
    final l$performers = performers;
    _resultData['performers'] = l$performers?.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$title = title;
    final l$code = code;
    final l$details = details;
    final l$photographer = photographer;
    final l$urls = urls;
    final l$date = date;
    final l$studio = studio;
    final l$tags = tags;
    final l$performers = performers;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$title,
      l$code,
      l$details,
      l$photographer,
      l$urls == null ? null : Object.hashAll(l$urls.map((v) => v)),
      l$date,
      l$studio,
      l$tags == null ? null : Object.hashAll(l$tags.map((v) => v)),
      l$performers == null ? null : Object.hashAll(l$performers.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ScrapedGalleryData ||
        runtimeType != other.runtimeType) {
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
    final l$date = date;
    final lOther$date = other.date;
    if (l$date != lOther$date) {
      return false;
    }
    final l$studio = studio;
    final lOther$studio = other.studio;
    if (l$studio != lOther$studio) {
      return false;
    }
    final l$tags = tags;
    final lOther$tags = other.tags;
    if (l$tags != null && lOther$tags != null) {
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
    } else if (l$tags != lOther$tags) {
      return false;
    }
    final l$performers = performers;
    final lOther$performers = other.performers;
    if (l$performers != null && lOther$performers != null) {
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
    } else if (l$performers != lOther$performers) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$ScrapedGalleryData
    on Fragment$ScrapedGalleryData {
  CopyWith$Fragment$ScrapedGalleryData<Fragment$ScrapedGalleryData>
  get copyWith => CopyWith$Fragment$ScrapedGalleryData(this, (i) => i);
}

abstract class CopyWith$Fragment$ScrapedGalleryData<TRes> {
  factory CopyWith$Fragment$ScrapedGalleryData(
    Fragment$ScrapedGalleryData instance,
    TRes Function(Fragment$ScrapedGalleryData) then,
  ) = _CopyWithImpl$Fragment$ScrapedGalleryData;

  factory CopyWith$Fragment$ScrapedGalleryData.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ScrapedGalleryData;

  TRes call({
    String? title,
    String? code,
    String? details,
    String? photographer,
    List<String>? urls,
    String? date,
    Fragment$ScrapedStudioRef? studio,
    List<Fragment$ScrapedTagRef>? tags,
    List<Fragment$ScrapedPerformerRef>? performers,
    String? $__typename,
  });
  CopyWith$Fragment$ScrapedStudioRef<TRes> get studio;
  TRes tags(
    Iterable<Fragment$ScrapedTagRef>? Function(
      Iterable<CopyWith$Fragment$ScrapedTagRef<Fragment$ScrapedTagRef>>?,
    )
    _fn,
  );
  TRes performers(
    Iterable<Fragment$ScrapedPerformerRef>? Function(
      Iterable<
        CopyWith$Fragment$ScrapedPerformerRef<Fragment$ScrapedPerformerRef>
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$ScrapedGalleryData<TRes>
    implements CopyWith$Fragment$ScrapedGalleryData<TRes> {
  _CopyWithImpl$Fragment$ScrapedGalleryData(this._instance, this._then);

  final Fragment$ScrapedGalleryData _instance;

  final TRes Function(Fragment$ScrapedGalleryData) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? title = _undefined,
    Object? code = _undefined,
    Object? details = _undefined,
    Object? photographer = _undefined,
    Object? urls = _undefined,
    Object? date = _undefined,
    Object? studio = _undefined,
    Object? tags = _undefined,
    Object? performers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ScrapedGalleryData(
      title: title == _undefined ? _instance.title : (title as String?),
      code: code == _undefined ? _instance.code : (code as String?),
      details: details == _undefined ? _instance.details : (details as String?),
      photographer: photographer == _undefined
          ? _instance.photographer
          : (photographer as String?),
      urls: urls == _undefined ? _instance.urls : (urls as List<String>?),
      date: date == _undefined ? _instance.date : (date as String?),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$ScrapedStudioRef?),
      tags: tags == _undefined
          ? _instance.tags
          : (tags as List<Fragment$ScrapedTagRef>?),
      performers: performers == _undefined
          ? _instance.performers
          : (performers as List<Fragment$ScrapedPerformerRef>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ScrapedStudioRef<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Fragment$ScrapedStudioRef.stub(_then(_instance))
        : CopyWith$Fragment$ScrapedStudioRef(
            local$studio,
            (e) => call(studio: e),
          );
  }

  TRes tags(
    Iterable<Fragment$ScrapedTagRef>? Function(
      Iterable<CopyWith$Fragment$ScrapedTagRef<Fragment$ScrapedTagRef>>?,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags?.map((e) => CopyWith$Fragment$ScrapedTagRef(e, (i) => i)),
    )?.toList(),
  );

  TRes performers(
    Iterable<Fragment$ScrapedPerformerRef>? Function(
      Iterable<
        CopyWith$Fragment$ScrapedPerformerRef<Fragment$ScrapedPerformerRef>
      >?,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers?.map(
        (e) => CopyWith$Fragment$ScrapedPerformerRef(e, (i) => i),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Fragment$ScrapedGalleryData<TRes>
    implements CopyWith$Fragment$ScrapedGalleryData<TRes> {
  _CopyWithStubImpl$Fragment$ScrapedGalleryData(this._res);

  TRes _res;

  call({
    String? title,
    String? code,
    String? details,
    String? photographer,
    List<String>? urls,
    String? date,
    Fragment$ScrapedStudioRef? studio,
    List<Fragment$ScrapedTagRef>? tags,
    List<Fragment$ScrapedPerformerRef>? performers,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$ScrapedStudioRef<TRes> get studio =>
      CopyWith$Fragment$ScrapedStudioRef.stub(_res);

  tags(_fn) => _res;

  performers(_fn) => _res;
}

const fragmentDefinitionScrapedGalleryData = FragmentDefinitionNode(
  name: NameNode(value: 'ScrapedGalleryData'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(
      name: NameNode(value: 'ScrapedGallery'),
      isNonNull: false,
    ),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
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
        name: NameNode(value: 'date'),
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
              name: NameNode(value: 'ScrapedStudioRef'),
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
              name: NameNode(value: 'ScrapedTagRef'),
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
              name: NameNode(value: 'ScrapedPerformerRef'),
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
const documentNodeFragmentScrapedGalleryData = DocumentNode(
  definitions: [
    fragmentDefinitionScrapedGalleryData,
    fragmentDefinitionScrapedStudioRef,
    fragmentDefinitionScrapedTagRef,
    fragmentDefinitionScrapedPerformerRef,
  ],
);

extension ClientExtension$Fragment$ScrapedGalleryData on graphql.GraphQLClient {
  void writeFragment$ScrapedGalleryData({
    required Fragment$ScrapedGalleryData data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ScrapedGalleryData',
        document: documentNodeFragmentScrapedGalleryData,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ScrapedGalleryData? readFragment$ScrapedGalleryData({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ScrapedGalleryData',
          document: documentNodeFragmentScrapedGalleryData,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ScrapedGalleryData.fromJson(result);
  }
}

class Fragment$ScrapedImageData {
  Fragment$ScrapedImageData({
    this.title,
    this.code,
    this.details,
    this.photographer,
    this.urls,
    this.date,
    this.studio,
    this.tags,
    this.performers,
    this.$__typename = 'ScrapedImage',
  });

  factory Fragment$ScrapedImageData.fromJson(Map<String, dynamic> json) {
    final l$title = json['title'];
    final l$code = json['code'];
    final l$details = json['details'];
    final l$photographer = json['photographer'];
    final l$urls = json['urls'];
    final l$date = json['date'];
    final l$studio = json['studio'];
    final l$tags = json['tags'];
    final l$performers = json['performers'];
    final l$$__typename = json['__typename'];
    return Fragment$ScrapedImageData(
      title: (l$title as String?),
      code: (l$code as String?),
      details: (l$details as String?),
      photographer: (l$photographer as String?),
      urls: (l$urls as List<dynamic>?)?.map((e) => (e as String)).toList(),
      date: (l$date as String?),
      studio: l$studio == null
          ? null
          : Fragment$ScrapedStudioRef.fromJson(
              (l$studio as Map<String, dynamic>),
            ),
      tags: (l$tags as List<dynamic>?)
          ?.map(
            (e) => Fragment$ScrapedTagRef.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      performers: (l$performers as List<dynamic>?)
          ?.map(
            (e) => Fragment$ScrapedPerformerRef.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String? title;

  final String? code;

  final String? details;

  final String? photographer;

  final List<String>? urls;

  final String? date;

  final Fragment$ScrapedStudioRef? studio;

  final List<Fragment$ScrapedTagRef>? tags;

  final List<Fragment$ScrapedPerformerRef>? performers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$title = title;
    _resultData['title'] = l$title;
    final l$code = code;
    _resultData['code'] = l$code;
    final l$details = details;
    _resultData['details'] = l$details;
    final l$photographer = photographer;
    _resultData['photographer'] = l$photographer;
    final l$urls = urls;
    _resultData['urls'] = l$urls?.map((e) => e).toList();
    final l$date = date;
    _resultData['date'] = l$date;
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$tags = tags;
    _resultData['tags'] = l$tags?.map((e) => e.toJson()).toList();
    final l$performers = performers;
    _resultData['performers'] = l$performers?.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$title = title;
    final l$code = code;
    final l$details = details;
    final l$photographer = photographer;
    final l$urls = urls;
    final l$date = date;
    final l$studio = studio;
    final l$tags = tags;
    final l$performers = performers;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$title,
      l$code,
      l$details,
      l$photographer,
      l$urls == null ? null : Object.hashAll(l$urls.map((v) => v)),
      l$date,
      l$studio,
      l$tags == null ? null : Object.hashAll(l$tags.map((v) => v)),
      l$performers == null ? null : Object.hashAll(l$performers.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ScrapedImageData ||
        runtimeType != other.runtimeType) {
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
    final l$date = date;
    final lOther$date = other.date;
    if (l$date != lOther$date) {
      return false;
    }
    final l$studio = studio;
    final lOther$studio = other.studio;
    if (l$studio != lOther$studio) {
      return false;
    }
    final l$tags = tags;
    final lOther$tags = other.tags;
    if (l$tags != null && lOther$tags != null) {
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
    } else if (l$tags != lOther$tags) {
      return false;
    }
    final l$performers = performers;
    final lOther$performers = other.performers;
    if (l$performers != null && lOther$performers != null) {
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
    } else if (l$performers != lOther$performers) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$ScrapedImageData
    on Fragment$ScrapedImageData {
  CopyWith$Fragment$ScrapedImageData<Fragment$ScrapedImageData> get copyWith =>
      CopyWith$Fragment$ScrapedImageData(this, (i) => i);
}

abstract class CopyWith$Fragment$ScrapedImageData<TRes> {
  factory CopyWith$Fragment$ScrapedImageData(
    Fragment$ScrapedImageData instance,
    TRes Function(Fragment$ScrapedImageData) then,
  ) = _CopyWithImpl$Fragment$ScrapedImageData;

  factory CopyWith$Fragment$ScrapedImageData.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ScrapedImageData;

  TRes call({
    String? title,
    String? code,
    String? details,
    String? photographer,
    List<String>? urls,
    String? date,
    Fragment$ScrapedStudioRef? studio,
    List<Fragment$ScrapedTagRef>? tags,
    List<Fragment$ScrapedPerformerRef>? performers,
    String? $__typename,
  });
  CopyWith$Fragment$ScrapedStudioRef<TRes> get studio;
  TRes tags(
    Iterable<Fragment$ScrapedTagRef>? Function(
      Iterable<CopyWith$Fragment$ScrapedTagRef<Fragment$ScrapedTagRef>>?,
    )
    _fn,
  );
  TRes performers(
    Iterable<Fragment$ScrapedPerformerRef>? Function(
      Iterable<
        CopyWith$Fragment$ScrapedPerformerRef<Fragment$ScrapedPerformerRef>
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$ScrapedImageData<TRes>
    implements CopyWith$Fragment$ScrapedImageData<TRes> {
  _CopyWithImpl$Fragment$ScrapedImageData(this._instance, this._then);

  final Fragment$ScrapedImageData _instance;

  final TRes Function(Fragment$ScrapedImageData) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? title = _undefined,
    Object? code = _undefined,
    Object? details = _undefined,
    Object? photographer = _undefined,
    Object? urls = _undefined,
    Object? date = _undefined,
    Object? studio = _undefined,
    Object? tags = _undefined,
    Object? performers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ScrapedImageData(
      title: title == _undefined ? _instance.title : (title as String?),
      code: code == _undefined ? _instance.code : (code as String?),
      details: details == _undefined ? _instance.details : (details as String?),
      photographer: photographer == _undefined
          ? _instance.photographer
          : (photographer as String?),
      urls: urls == _undefined ? _instance.urls : (urls as List<String>?),
      date: date == _undefined ? _instance.date : (date as String?),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$ScrapedStudioRef?),
      tags: tags == _undefined
          ? _instance.tags
          : (tags as List<Fragment$ScrapedTagRef>?),
      performers: performers == _undefined
          ? _instance.performers
          : (performers as List<Fragment$ScrapedPerformerRef>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ScrapedStudioRef<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Fragment$ScrapedStudioRef.stub(_then(_instance))
        : CopyWith$Fragment$ScrapedStudioRef(
            local$studio,
            (e) => call(studio: e),
          );
  }

  TRes tags(
    Iterable<Fragment$ScrapedTagRef>? Function(
      Iterable<CopyWith$Fragment$ScrapedTagRef<Fragment$ScrapedTagRef>>?,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags?.map((e) => CopyWith$Fragment$ScrapedTagRef(e, (i) => i)),
    )?.toList(),
  );

  TRes performers(
    Iterable<Fragment$ScrapedPerformerRef>? Function(
      Iterable<
        CopyWith$Fragment$ScrapedPerformerRef<Fragment$ScrapedPerformerRef>
      >?,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers?.map(
        (e) => CopyWith$Fragment$ScrapedPerformerRef(e, (i) => i),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Fragment$ScrapedImageData<TRes>
    implements CopyWith$Fragment$ScrapedImageData<TRes> {
  _CopyWithStubImpl$Fragment$ScrapedImageData(this._res);

  TRes _res;

  call({
    String? title,
    String? code,
    String? details,
    String? photographer,
    List<String>? urls,
    String? date,
    Fragment$ScrapedStudioRef? studio,
    List<Fragment$ScrapedTagRef>? tags,
    List<Fragment$ScrapedPerformerRef>? performers,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$ScrapedStudioRef<TRes> get studio =>
      CopyWith$Fragment$ScrapedStudioRef.stub(_res);

  tags(_fn) => _res;

  performers(_fn) => _res;
}

const fragmentDefinitionScrapedImageData = FragmentDefinitionNode(
  name: NameNode(value: 'ScrapedImageData'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'ScrapedImage'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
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
        name: NameNode(value: 'date'),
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
              name: NameNode(value: 'ScrapedStudioRef'),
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
              name: NameNode(value: 'ScrapedTagRef'),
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
              name: NameNode(value: 'ScrapedPerformerRef'),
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
const documentNodeFragmentScrapedImageData = DocumentNode(
  definitions: [
    fragmentDefinitionScrapedImageData,
    fragmentDefinitionScrapedStudioRef,
    fragmentDefinitionScrapedTagRef,
    fragmentDefinitionScrapedPerformerRef,
  ],
);

extension ClientExtension$Fragment$ScrapedImageData on graphql.GraphQLClient {
  void writeFragment$ScrapedImageData({
    required Fragment$ScrapedImageData data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ScrapedImageData',
        document: documentNodeFragmentScrapedImageData,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ScrapedImageData? readFragment$ScrapedImageData({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ScrapedImageData',
          document: documentNodeFragmentScrapedImageData,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ScrapedImageData.fromJson(result);
  }
}

class Fragment$ScrapedGroupData {
  Fragment$ScrapedGroupData({
    this.stored_id,
    this.name,
    this.aliases,
    this.duration,
    this.date,
    this.director,
    this.urls,
    this.synopsis,
    this.front_image,
    this.back_image,
    this.studio,
    this.tags,
    this.$__typename = 'ScrapedGroup',
  });

  factory Fragment$ScrapedGroupData.fromJson(Map<String, dynamic> json) {
    final l$stored_id = json['stored_id'];
    final l$name = json['name'];
    final l$aliases = json['aliases'];
    final l$duration = json['duration'];
    final l$date = json['date'];
    final l$director = json['director'];
    final l$urls = json['urls'];
    final l$synopsis = json['synopsis'];
    final l$front_image = json['front_image'];
    final l$back_image = json['back_image'];
    final l$studio = json['studio'];
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Fragment$ScrapedGroupData(
      stored_id: (l$stored_id as String?),
      name: (l$name as String?),
      aliases: (l$aliases as String?),
      duration: (l$duration as String?),
      date: (l$date as String?),
      director: (l$director as String?),
      urls: (l$urls as List<dynamic>?)?.map((e) => (e as String)).toList(),
      synopsis: (l$synopsis as String?),
      front_image: (l$front_image as String?),
      back_image: (l$back_image as String?),
      studio: l$studio == null
          ? null
          : Fragment$ScrapedStudioRef.fromJson(
              (l$studio as Map<String, dynamic>),
            ),
      tags: (l$tags as List<dynamic>?)
          ?.map(
            (e) => Fragment$ScrapedTagRef.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String? stored_id;

  final String? name;

  final String? aliases;

  final String? duration;

  final String? date;

  final String? director;

  final List<String>? urls;

  final String? synopsis;

  final String? front_image;

  final String? back_image;

  final Fragment$ScrapedStudioRef? studio;

  final List<Fragment$ScrapedTagRef>? tags;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stored_id = stored_id;
    _resultData['stored_id'] = l$stored_id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$aliases = aliases;
    _resultData['aliases'] = l$aliases;
    final l$duration = duration;
    _resultData['duration'] = l$duration;
    final l$date = date;
    _resultData['date'] = l$date;
    final l$director = director;
    _resultData['director'] = l$director;
    final l$urls = urls;
    _resultData['urls'] = l$urls?.map((e) => e).toList();
    final l$synopsis = synopsis;
    _resultData['synopsis'] = l$synopsis;
    final l$front_image = front_image;
    _resultData['front_image'] = l$front_image;
    final l$back_image = back_image;
    _resultData['back_image'] = l$back_image;
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$tags = tags;
    _resultData['tags'] = l$tags?.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stored_id = stored_id;
    final l$name = name;
    final l$aliases = aliases;
    final l$duration = duration;
    final l$date = date;
    final l$director = director;
    final l$urls = urls;
    final l$synopsis = synopsis;
    final l$front_image = front_image;
    final l$back_image = back_image;
    final l$studio = studio;
    final l$tags = tags;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$stored_id,
      l$name,
      l$aliases,
      l$duration,
      l$date,
      l$director,
      l$urls == null ? null : Object.hashAll(l$urls.map((v) => v)),
      l$synopsis,
      l$front_image,
      l$back_image,
      l$studio,
      l$tags == null ? null : Object.hashAll(l$tags.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ScrapedGroupData ||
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
    final l$director = director;
    final lOther$director = other.director;
    if (l$director != lOther$director) {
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
    final l$synopsis = synopsis;
    final lOther$synopsis = other.synopsis;
    if (l$synopsis != lOther$synopsis) {
      return false;
    }
    final l$front_image = front_image;
    final lOther$front_image = other.front_image;
    if (l$front_image != lOther$front_image) {
      return false;
    }
    final l$back_image = back_image;
    final lOther$back_image = other.back_image;
    if (l$back_image != lOther$back_image) {
      return false;
    }
    final l$studio = studio;
    final lOther$studio = other.studio;
    if (l$studio != lOther$studio) {
      return false;
    }
    final l$tags = tags;
    final lOther$tags = other.tags;
    if (l$tags != null && lOther$tags != null) {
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
    } else if (l$tags != lOther$tags) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Fragment$ScrapedGroupData
    on Fragment$ScrapedGroupData {
  CopyWith$Fragment$ScrapedGroupData<Fragment$ScrapedGroupData> get copyWith =>
      CopyWith$Fragment$ScrapedGroupData(this, (i) => i);
}

abstract class CopyWith$Fragment$ScrapedGroupData<TRes> {
  factory CopyWith$Fragment$ScrapedGroupData(
    Fragment$ScrapedGroupData instance,
    TRes Function(Fragment$ScrapedGroupData) then,
  ) = _CopyWithImpl$Fragment$ScrapedGroupData;

  factory CopyWith$Fragment$ScrapedGroupData.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ScrapedGroupData;

  TRes call({
    String? stored_id,
    String? name,
    String? aliases,
    String? duration,
    String? date,
    String? director,
    List<String>? urls,
    String? synopsis,
    String? front_image,
    String? back_image,
    Fragment$ScrapedStudioRef? studio,
    List<Fragment$ScrapedTagRef>? tags,
    String? $__typename,
  });
  CopyWith$Fragment$ScrapedStudioRef<TRes> get studio;
  TRes tags(
    Iterable<Fragment$ScrapedTagRef>? Function(
      Iterable<CopyWith$Fragment$ScrapedTagRef<Fragment$ScrapedTagRef>>?,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$ScrapedGroupData<TRes>
    implements CopyWith$Fragment$ScrapedGroupData<TRes> {
  _CopyWithImpl$Fragment$ScrapedGroupData(this._instance, this._then);

  final Fragment$ScrapedGroupData _instance;

  final TRes Function(Fragment$ScrapedGroupData) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? stored_id = _undefined,
    Object? name = _undefined,
    Object? aliases = _undefined,
    Object? duration = _undefined,
    Object? date = _undefined,
    Object? director = _undefined,
    Object? urls = _undefined,
    Object? synopsis = _undefined,
    Object? front_image = _undefined,
    Object? back_image = _undefined,
    Object? studio = _undefined,
    Object? tags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ScrapedGroupData(
      stored_id: stored_id == _undefined
          ? _instance.stored_id
          : (stored_id as String?),
      name: name == _undefined ? _instance.name : (name as String?),
      aliases: aliases == _undefined ? _instance.aliases : (aliases as String?),
      duration: duration == _undefined
          ? _instance.duration
          : (duration as String?),
      date: date == _undefined ? _instance.date : (date as String?),
      director: director == _undefined
          ? _instance.director
          : (director as String?),
      urls: urls == _undefined ? _instance.urls : (urls as List<String>?),
      synopsis: synopsis == _undefined
          ? _instance.synopsis
          : (synopsis as String?),
      front_image: front_image == _undefined
          ? _instance.front_image
          : (front_image as String?),
      back_image: back_image == _undefined
          ? _instance.back_image
          : (back_image as String?),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Fragment$ScrapedStudioRef?),
      tags: tags == _undefined
          ? _instance.tags
          : (tags as List<Fragment$ScrapedTagRef>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ScrapedStudioRef<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Fragment$ScrapedStudioRef.stub(_then(_instance))
        : CopyWith$Fragment$ScrapedStudioRef(
            local$studio,
            (e) => call(studio: e),
          );
  }

  TRes tags(
    Iterable<Fragment$ScrapedTagRef>? Function(
      Iterable<CopyWith$Fragment$ScrapedTagRef<Fragment$ScrapedTagRef>>?,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags?.map((e) => CopyWith$Fragment$ScrapedTagRef(e, (i) => i)),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Fragment$ScrapedGroupData<TRes>
    implements CopyWith$Fragment$ScrapedGroupData<TRes> {
  _CopyWithStubImpl$Fragment$ScrapedGroupData(this._res);

  TRes _res;

  call({
    String? stored_id,
    String? name,
    String? aliases,
    String? duration,
    String? date,
    String? director,
    List<String>? urls,
    String? synopsis,
    String? front_image,
    String? back_image,
    Fragment$ScrapedStudioRef? studio,
    List<Fragment$ScrapedTagRef>? tags,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$ScrapedStudioRef<TRes> get studio =>
      CopyWith$Fragment$ScrapedStudioRef.stub(_res);

  tags(_fn) => _res;
}

const fragmentDefinitionScrapedGroupData = FragmentDefinitionNode(
  name: NameNode(value: 'ScrapedGroupData'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'ScrapedGroup'), isNonNull: false),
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
        name: NameNode(value: 'synopsis'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'front_image'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'back_image'),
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
              name: NameNode(value: 'ScrapedStudioRef'),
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
              name: NameNode(value: 'ScrapedTagRef'),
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
const documentNodeFragmentScrapedGroupData = DocumentNode(
  definitions: [
    fragmentDefinitionScrapedGroupData,
    fragmentDefinitionScrapedStudioRef,
    fragmentDefinitionScrapedTagRef,
  ],
);

extension ClientExtension$Fragment$ScrapedGroupData on graphql.GraphQLClient {
  void writeFragment$ScrapedGroupData({
    required Fragment$ScrapedGroupData data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ScrapedGroupData',
        document: documentNodeFragmentScrapedGroupData,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ScrapedGroupData? readFragment$ScrapedGroupData({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ScrapedGroupData',
          document: documentNodeFragmentScrapedGroupData,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ScrapedGroupData.fromJson(result);
  }
}

class Variables$Query$ScrapeListScrapers {
  factory Variables$Query$ScrapeListScrapers({
    required List<Enum$ScrapeContentType> types,
  }) => Variables$Query$ScrapeListScrapers._({r'types': types});

  Variables$Query$ScrapeListScrapers._(this._$data);

  factory Variables$Query$ScrapeListScrapers.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$types = data['types'];
    result$data['types'] = (l$types as List<dynamic>)
        .map((e) => fromJson$Enum$ScrapeContentType((e as String)))
        .toList();
    return Variables$Query$ScrapeListScrapers._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Enum$ScrapeContentType> get types =>
      (_$data['types'] as List<Enum$ScrapeContentType>);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$types = types;
    result$data['types'] = l$types
        .map((e) => toJson$Enum$ScrapeContentType(e))
        .toList();
    return result$data;
  }

  CopyWith$Variables$Query$ScrapeListScrapers<
    Variables$Query$ScrapeListScrapers
  >
  get copyWith => CopyWith$Variables$Query$ScrapeListScrapers(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ScrapeListScrapers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$types = types;
    final lOther$types = other.types;
    if (l$types.length != lOther$types.length) {
      return false;
    }
    for (int i = 0; i < l$types.length; i++) {
      final l$types$entry = l$types[i];
      final lOther$types$entry = lOther$types[i];
      if (l$types$entry != lOther$types$entry) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode {
    final l$types = types;
    return Object.hashAll([Object.hashAll(l$types.map((v) => v))]);
  }
}

abstract class CopyWith$Variables$Query$ScrapeListScrapers<TRes> {
  factory CopyWith$Variables$Query$ScrapeListScrapers(
    Variables$Query$ScrapeListScrapers instance,
    TRes Function(Variables$Query$ScrapeListScrapers) then,
  ) = _CopyWithImpl$Variables$Query$ScrapeListScrapers;

  factory CopyWith$Variables$Query$ScrapeListScrapers.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ScrapeListScrapers;

  TRes call({List<Enum$ScrapeContentType>? types});
}

class _CopyWithImpl$Variables$Query$ScrapeListScrapers<TRes>
    implements CopyWith$Variables$Query$ScrapeListScrapers<TRes> {
  _CopyWithImpl$Variables$Query$ScrapeListScrapers(this._instance, this._then);

  final Variables$Query$ScrapeListScrapers _instance;

  final TRes Function(Variables$Query$ScrapeListScrapers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? types = _undefined}) => _then(
    Variables$Query$ScrapeListScrapers._({
      ..._instance._$data,
      if (types != _undefined && types != null)
        'types': (types as List<Enum$ScrapeContentType>),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ScrapeListScrapers<TRes>
    implements CopyWith$Variables$Query$ScrapeListScrapers<TRes> {
  _CopyWithStubImpl$Variables$Query$ScrapeListScrapers(this._res);

  TRes _res;

  call({List<Enum$ScrapeContentType>? types}) => _res;
}

class Query$ScrapeListScrapers {
  Query$ScrapeListScrapers({
    required this.listScrapers,
    this.$__typename = 'Query',
  });

  factory Query$ScrapeListScrapers.fromJson(Map<String, dynamic> json) {
    final l$listScrapers = json['listScrapers'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeListScrapers(
      listScrapers: (l$listScrapers as List<dynamic>)
          .map(
            (e) => Query$ScrapeListScrapers$listScrapers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$ScrapeListScrapers$listScrapers> listScrapers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$listScrapers = listScrapers;
    _resultData['listScrapers'] = l$listScrapers
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$listScrapers = listScrapers;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$listScrapers.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeListScrapers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$listScrapers = listScrapers;
    final lOther$listScrapers = other.listScrapers;
    if (l$listScrapers.length != lOther$listScrapers.length) {
      return false;
    }
    for (int i = 0; i < l$listScrapers.length; i++) {
      final l$listScrapers$entry = l$listScrapers[i];
      final lOther$listScrapers$entry = lOther$listScrapers[i];
      if (l$listScrapers$entry != lOther$listScrapers$entry) {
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

extension UtilityExtension$Query$ScrapeListScrapers
    on Query$ScrapeListScrapers {
  CopyWith$Query$ScrapeListScrapers<Query$ScrapeListScrapers> get copyWith =>
      CopyWith$Query$ScrapeListScrapers(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeListScrapers<TRes> {
  factory CopyWith$Query$ScrapeListScrapers(
    Query$ScrapeListScrapers instance,
    TRes Function(Query$ScrapeListScrapers) then,
  ) = _CopyWithImpl$Query$ScrapeListScrapers;

  factory CopyWith$Query$ScrapeListScrapers.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeListScrapers;

  TRes call({
    List<Query$ScrapeListScrapers$listScrapers>? listScrapers,
    String? $__typename,
  });
  TRes listScrapers(
    Iterable<Query$ScrapeListScrapers$listScrapers> Function(
      Iterable<
        CopyWith$Query$ScrapeListScrapers$listScrapers<
          Query$ScrapeListScrapers$listScrapers
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$ScrapeListScrapers<TRes>
    implements CopyWith$Query$ScrapeListScrapers<TRes> {
  _CopyWithImpl$Query$ScrapeListScrapers(this._instance, this._then);

  final Query$ScrapeListScrapers _instance;

  final TRes Function(Query$ScrapeListScrapers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? listScrapers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeListScrapers(
      listScrapers: listScrapers == _undefined || listScrapers == null
          ? _instance.listScrapers
          : (listScrapers as List<Query$ScrapeListScrapers$listScrapers>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes listScrapers(
    Iterable<Query$ScrapeListScrapers$listScrapers> Function(
      Iterable<
        CopyWith$Query$ScrapeListScrapers$listScrapers<
          Query$ScrapeListScrapers$listScrapers
        >
      >,
    )
    _fn,
  ) => call(
    listScrapers: _fn(
      _instance.listScrapers.map(
        (e) => CopyWith$Query$ScrapeListScrapers$listScrapers(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$ScrapeListScrapers<TRes>
    implements CopyWith$Query$ScrapeListScrapers<TRes> {
  _CopyWithStubImpl$Query$ScrapeListScrapers(this._res);

  TRes _res;

  call({
    List<Query$ScrapeListScrapers$listScrapers>? listScrapers,
    String? $__typename,
  }) => _res;

  listScrapers(_fn) => _res;
}

const documentNodeQueryScrapeListScrapers = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ScrapeListScrapers'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'types')),
          type: ListTypeNode(
            type: NamedTypeNode(
              name: NameNode(value: 'ScrapeContentType'),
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
            name: NameNode(value: 'listScrapers'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'types'),
                value: VariableNode(name: NameNode(value: 'types')),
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
                  name: NameNode(value: 'scene'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'ScrapeSpecData'),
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
                  name: NameNode(value: 'performer'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'ScrapeSpecData'),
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
                  name: NameNode(value: 'gallery'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'ScrapeSpecData'),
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
                  name: NameNode(value: 'image'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'ScrapeSpecData'),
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
                  name: NameNode(value: 'group'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'ScrapeSpecData'),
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
    fragmentDefinitionScrapeSpecData,
  ],
);
Query$ScrapeListScrapers _parserFn$Query$ScrapeListScrapers(
  Map<String, dynamic> data,
) => Query$ScrapeListScrapers.fromJson(data);
typedef OnQueryComplete$Query$ScrapeListScrapers = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ScrapeListScrapers?,
);

class Options$Query$ScrapeListScrapers
    extends graphql.QueryOptions<Query$ScrapeListScrapers> {
  Options$Query$ScrapeListScrapers({
    String? operationName,
    required Variables$Query$ScrapeListScrapers variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeListScrapers? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ScrapeListScrapers? onComplete,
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
                 data == null ? null : _parserFn$Query$ScrapeListScrapers(data),
               ),
         onError: onError,
         document: documentNodeQueryScrapeListScrapers,
         parserFn: _parserFn$Query$ScrapeListScrapers,
       );

  final OnQueryComplete$Query$ScrapeListScrapers? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ScrapeListScrapers
    extends graphql.WatchQueryOptions<Query$ScrapeListScrapers> {
  WatchOptions$Query$ScrapeListScrapers({
    String? operationName,
    required Variables$Query$ScrapeListScrapers variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeListScrapers? typedOptimisticResult,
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
         document: documentNodeQueryScrapeListScrapers,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ScrapeListScrapers,
       );
}

class FetchMoreOptions$Query$ScrapeListScrapers
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ScrapeListScrapers({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$ScrapeListScrapers variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryScrapeListScrapers,
       );
}

extension ClientExtension$Query$ScrapeListScrapers on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ScrapeListScrapers>>
  query$ScrapeListScrapers(Options$Query$ScrapeListScrapers options) async =>
      await this.query(options);

  graphql.ObservableQuery<Query$ScrapeListScrapers>
  watchQuery$ScrapeListScrapers(
    WatchOptions$Query$ScrapeListScrapers options,
  ) => this.watchQuery(options);

  void writeQuery$ScrapeListScrapers({
    required Query$ScrapeListScrapers data,
    required Variables$Query$ScrapeListScrapers variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryScrapeListScrapers,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ScrapeListScrapers? readQuery$ScrapeListScrapers({
    required Variables$Query$ScrapeListScrapers variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryScrapeListScrapers,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ScrapeListScrapers.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ScrapeListScrapers>
useQuery$ScrapeListScrapers(Options$Query$ScrapeListScrapers options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$ScrapeListScrapers>
useWatchQuery$ScrapeListScrapers(
  WatchOptions$Query$ScrapeListScrapers options,
) => graphql_flutter.useWatchQuery(options);

class Query$ScrapeListScrapers$Widget
    extends graphql_flutter.Query<Query$ScrapeListScrapers> {
  Query$ScrapeListScrapers$Widget({
    widgets.Key? key,
    required Options$Query$ScrapeListScrapers options,
    required graphql_flutter.QueryBuilder<Query$ScrapeListScrapers> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Query$ScrapeListScrapers$listScrapers {
  Query$ScrapeListScrapers$listScrapers({
    required this.id,
    required this.name,
    this.scene,
    this.performer,
    this.gallery,
    this.image,
    this.group,
    this.$__typename = 'Scraper',
  });

  factory Query$ScrapeListScrapers$listScrapers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$scene = json['scene'];
    final l$performer = json['performer'];
    final l$gallery = json['gallery'];
    final l$image = json['image'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeListScrapers$listScrapers(
      id: (l$id as String),
      name: (l$name as String),
      scene: l$scene == null
          ? null
          : Fragment$ScrapeSpecData.fromJson((l$scene as Map<String, dynamic>)),
      performer: l$performer == null
          ? null
          : Fragment$ScrapeSpecData.fromJson(
              (l$performer as Map<String, dynamic>),
            ),
      gallery: l$gallery == null
          ? null
          : Fragment$ScrapeSpecData.fromJson(
              (l$gallery as Map<String, dynamic>),
            ),
      image: l$image == null
          ? null
          : Fragment$ScrapeSpecData.fromJson((l$image as Map<String, dynamic>)),
      group: l$group == null
          ? null
          : Fragment$ScrapeSpecData.fromJson((l$group as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final Fragment$ScrapeSpecData? scene;

  final Fragment$ScrapeSpecData? performer;

  final Fragment$ScrapeSpecData? gallery;

  final Fragment$ScrapeSpecData? image;

  final Fragment$ScrapeSpecData? group;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$scene = scene;
    _resultData['scene'] = l$scene?.toJson();
    final l$performer = performer;
    _resultData['performer'] = l$performer?.toJson();
    final l$gallery = gallery;
    _resultData['gallery'] = l$gallery?.toJson();
    final l$image = image;
    _resultData['image'] = l$image?.toJson();
    final l$group = group;
    _resultData['group'] = l$group?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$scene = scene;
    final l$performer = performer;
    final l$gallery = gallery;
    final l$image = image;
    final l$group = group;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$scene,
      l$performer,
      l$gallery,
      l$image,
      l$group,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeListScrapers$listScrapers ||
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
    final l$scene = scene;
    final lOther$scene = other.scene;
    if (l$scene != lOther$scene) {
      return false;
    }
    final l$performer = performer;
    final lOther$performer = other.performer;
    if (l$performer != lOther$performer) {
      return false;
    }
    final l$gallery = gallery;
    final lOther$gallery = other.gallery;
    if (l$gallery != lOther$gallery) {
      return false;
    }
    final l$image = image;
    final lOther$image = other.image;
    if (l$image != lOther$image) {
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

extension UtilityExtension$Query$ScrapeListScrapers$listScrapers
    on Query$ScrapeListScrapers$listScrapers {
  CopyWith$Query$ScrapeListScrapers$listScrapers<
    Query$ScrapeListScrapers$listScrapers
  >
  get copyWith =>
      CopyWith$Query$ScrapeListScrapers$listScrapers(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeListScrapers$listScrapers<TRes> {
  factory CopyWith$Query$ScrapeListScrapers$listScrapers(
    Query$ScrapeListScrapers$listScrapers instance,
    TRes Function(Query$ScrapeListScrapers$listScrapers) then,
  ) = _CopyWithImpl$Query$ScrapeListScrapers$listScrapers;

  factory CopyWith$Query$ScrapeListScrapers$listScrapers.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeListScrapers$listScrapers;

  TRes call({
    String? id,
    String? name,
    Fragment$ScrapeSpecData? scene,
    Fragment$ScrapeSpecData? performer,
    Fragment$ScrapeSpecData? gallery,
    Fragment$ScrapeSpecData? image,
    Fragment$ScrapeSpecData? group,
    String? $__typename,
  });
  CopyWith$Fragment$ScrapeSpecData<TRes> get scene;
  CopyWith$Fragment$ScrapeSpecData<TRes> get performer;
  CopyWith$Fragment$ScrapeSpecData<TRes> get gallery;
  CopyWith$Fragment$ScrapeSpecData<TRes> get image;
  CopyWith$Fragment$ScrapeSpecData<TRes> get group;
}

class _CopyWithImpl$Query$ScrapeListScrapers$listScrapers<TRes>
    implements CopyWith$Query$ScrapeListScrapers$listScrapers<TRes> {
  _CopyWithImpl$Query$ScrapeListScrapers$listScrapers(
    this._instance,
    this._then,
  );

  final Query$ScrapeListScrapers$listScrapers _instance;

  final TRes Function(Query$ScrapeListScrapers$listScrapers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? scene = _undefined,
    Object? performer = _undefined,
    Object? gallery = _undefined,
    Object? image = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeListScrapers$listScrapers(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      scene: scene == _undefined
          ? _instance.scene
          : (scene as Fragment$ScrapeSpecData?),
      performer: performer == _undefined
          ? _instance.performer
          : (performer as Fragment$ScrapeSpecData?),
      gallery: gallery == _undefined
          ? _instance.gallery
          : (gallery as Fragment$ScrapeSpecData?),
      image: image == _undefined
          ? _instance.image
          : (image as Fragment$ScrapeSpecData?),
      group: group == _undefined
          ? _instance.group
          : (group as Fragment$ScrapeSpecData?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ScrapeSpecData<TRes> get scene {
    final local$scene = _instance.scene;
    return local$scene == null
        ? CopyWith$Fragment$ScrapeSpecData.stub(_then(_instance))
        : CopyWith$Fragment$ScrapeSpecData(local$scene, (e) => call(scene: e));
  }

  CopyWith$Fragment$ScrapeSpecData<TRes> get performer {
    final local$performer = _instance.performer;
    return local$performer == null
        ? CopyWith$Fragment$ScrapeSpecData.stub(_then(_instance))
        : CopyWith$Fragment$ScrapeSpecData(
            local$performer,
            (e) => call(performer: e),
          );
  }

  CopyWith$Fragment$ScrapeSpecData<TRes> get gallery {
    final local$gallery = _instance.gallery;
    return local$gallery == null
        ? CopyWith$Fragment$ScrapeSpecData.stub(_then(_instance))
        : CopyWith$Fragment$ScrapeSpecData(
            local$gallery,
            (e) => call(gallery: e),
          );
  }

  CopyWith$Fragment$ScrapeSpecData<TRes> get image {
    final local$image = _instance.image;
    return local$image == null
        ? CopyWith$Fragment$ScrapeSpecData.stub(_then(_instance))
        : CopyWith$Fragment$ScrapeSpecData(local$image, (e) => call(image: e));
  }

  CopyWith$Fragment$ScrapeSpecData<TRes> get group {
    final local$group = _instance.group;
    return local$group == null
        ? CopyWith$Fragment$ScrapeSpecData.stub(_then(_instance))
        : CopyWith$Fragment$ScrapeSpecData(local$group, (e) => call(group: e));
  }
}

class _CopyWithStubImpl$Query$ScrapeListScrapers$listScrapers<TRes>
    implements CopyWith$Query$ScrapeListScrapers$listScrapers<TRes> {
  _CopyWithStubImpl$Query$ScrapeListScrapers$listScrapers(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    Fragment$ScrapeSpecData? scene,
    Fragment$ScrapeSpecData? performer,
    Fragment$ScrapeSpecData? gallery,
    Fragment$ScrapeSpecData? image,
    Fragment$ScrapeSpecData? group,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$ScrapeSpecData<TRes> get scene =>
      CopyWith$Fragment$ScrapeSpecData.stub(_res);

  CopyWith$Fragment$ScrapeSpecData<TRes> get performer =>
      CopyWith$Fragment$ScrapeSpecData.stub(_res);

  CopyWith$Fragment$ScrapeSpecData<TRes> get gallery =>
      CopyWith$Fragment$ScrapeSpecData.stub(_res);

  CopyWith$Fragment$ScrapeSpecData<TRes> get image =>
      CopyWith$Fragment$ScrapeSpecData.stub(_res);

  CopyWith$Fragment$ScrapeSpecData<TRes> get group =>
      CopyWith$Fragment$ScrapeSpecData.stub(_res);
}

class Query$ScrapeStashBoxes {
  Query$ScrapeStashBoxes({
    required this.configuration,
    this.$__typename = 'Query',
  });

  factory Query$ScrapeStashBoxes.fromJson(Map<String, dynamic> json) {
    final l$configuration = json['configuration'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeStashBoxes(
      configuration: Query$ScrapeStashBoxes$configuration.fromJson(
        (l$configuration as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$ScrapeStashBoxes$configuration configuration;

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
    if (other is! Query$ScrapeStashBoxes || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$ScrapeStashBoxes on Query$ScrapeStashBoxes {
  CopyWith$Query$ScrapeStashBoxes<Query$ScrapeStashBoxes> get copyWith =>
      CopyWith$Query$ScrapeStashBoxes(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeStashBoxes<TRes> {
  factory CopyWith$Query$ScrapeStashBoxes(
    Query$ScrapeStashBoxes instance,
    TRes Function(Query$ScrapeStashBoxes) then,
  ) = _CopyWithImpl$Query$ScrapeStashBoxes;

  factory CopyWith$Query$ScrapeStashBoxes.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeStashBoxes;

  TRes call({
    Query$ScrapeStashBoxes$configuration? configuration,
    String? $__typename,
  });
  CopyWith$Query$ScrapeStashBoxes$configuration<TRes> get configuration;
}

class _CopyWithImpl$Query$ScrapeStashBoxes<TRes>
    implements CopyWith$Query$ScrapeStashBoxes<TRes> {
  _CopyWithImpl$Query$ScrapeStashBoxes(this._instance, this._then);

  final Query$ScrapeStashBoxes _instance;

  final TRes Function(Query$ScrapeStashBoxes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configuration = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeStashBoxes(
      configuration: configuration == _undefined || configuration == null
          ? _instance.configuration
          : (configuration as Query$ScrapeStashBoxes$configuration),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$ScrapeStashBoxes$configuration<TRes> get configuration {
    final local$configuration = _instance.configuration;
    return CopyWith$Query$ScrapeStashBoxes$configuration(
      local$configuration,
      (e) => call(configuration: e),
    );
  }
}

class _CopyWithStubImpl$Query$ScrapeStashBoxes<TRes>
    implements CopyWith$Query$ScrapeStashBoxes<TRes> {
  _CopyWithStubImpl$Query$ScrapeStashBoxes(this._res);

  TRes _res;

  call({
    Query$ScrapeStashBoxes$configuration? configuration,
    String? $__typename,
  }) => _res;

  CopyWith$Query$ScrapeStashBoxes$configuration<TRes> get configuration =>
      CopyWith$Query$ScrapeStashBoxes$configuration.stub(_res);
}

const documentNodeQueryScrapeStashBoxes = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ScrapeStashBoxes'),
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
                        name: NameNode(value: 'stashBoxes'),
                        alias: null,
                        arguments: [],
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
          FieldNode(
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
Query$ScrapeStashBoxes _parserFn$Query$ScrapeStashBoxes(
  Map<String, dynamic> data,
) => Query$ScrapeStashBoxes.fromJson(data);
typedef OnQueryComplete$Query$ScrapeStashBoxes = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ScrapeStashBoxes?,
);

class Options$Query$ScrapeStashBoxes
    extends graphql.QueryOptions<Query$ScrapeStashBoxes> {
  Options$Query$ScrapeStashBoxes({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeStashBoxes? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ScrapeStashBoxes? onComplete,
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
                 data == null ? null : _parserFn$Query$ScrapeStashBoxes(data),
               ),
         onError: onError,
         document: documentNodeQueryScrapeStashBoxes,
         parserFn: _parserFn$Query$ScrapeStashBoxes,
       );

  final OnQueryComplete$Query$ScrapeStashBoxes? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ScrapeStashBoxes
    extends graphql.WatchQueryOptions<Query$ScrapeStashBoxes> {
  WatchOptions$Query$ScrapeStashBoxes({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeStashBoxes? typedOptimisticResult,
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
         document: documentNodeQueryScrapeStashBoxes,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ScrapeStashBoxes,
       );
}

class FetchMoreOptions$Query$ScrapeStashBoxes extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ScrapeStashBoxes({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQueryScrapeStashBoxes,
       );
}

extension ClientExtension$Query$ScrapeStashBoxes on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ScrapeStashBoxes>> query$ScrapeStashBoxes([
    Options$Query$ScrapeStashBoxes? options,
  ]) async => await this.query(options ?? Options$Query$ScrapeStashBoxes());

  graphql.ObservableQuery<Query$ScrapeStashBoxes> watchQuery$ScrapeStashBoxes([
    WatchOptions$Query$ScrapeStashBoxes? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$ScrapeStashBoxes());

  void writeQuery$ScrapeStashBoxes({
    required Query$ScrapeStashBoxes data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryScrapeStashBoxes),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ScrapeStashBoxes? readQuery$ScrapeStashBoxes({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryScrapeStashBoxes,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ScrapeStashBoxes.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ScrapeStashBoxes>
useQuery$ScrapeStashBoxes([Options$Query$ScrapeStashBoxes? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$ScrapeStashBoxes());
graphql.ObservableQuery<Query$ScrapeStashBoxes> useWatchQuery$ScrapeStashBoxes([
  WatchOptions$Query$ScrapeStashBoxes? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$ScrapeStashBoxes(),
);

class Query$ScrapeStashBoxes$Widget
    extends graphql_flutter.Query<Query$ScrapeStashBoxes> {
  Query$ScrapeStashBoxes$Widget({
    widgets.Key? key,
    Options$Query$ScrapeStashBoxes? options,
    required graphql_flutter.QueryBuilder<Query$ScrapeStashBoxes> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$ScrapeStashBoxes(),
         builder: builder,
       );
}

class Query$ScrapeStashBoxes$configuration {
  Query$ScrapeStashBoxes$configuration({
    required this.general,
    this.$__typename = 'ConfigResult',
  });

  factory Query$ScrapeStashBoxes$configuration.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$general = json['general'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeStashBoxes$configuration(
      general: Query$ScrapeStashBoxes$configuration$general.fromJson(
        (l$general as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$ScrapeStashBoxes$configuration$general general;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$general = general;
    _resultData['general'] = l$general.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$general = general;
    final l$$__typename = $__typename;
    return Object.hashAll([l$general, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeStashBoxes$configuration ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$general = general;
    final lOther$general = other.general;
    if (l$general != lOther$general) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$ScrapeStashBoxes$configuration
    on Query$ScrapeStashBoxes$configuration {
  CopyWith$Query$ScrapeStashBoxes$configuration<
    Query$ScrapeStashBoxes$configuration
  >
  get copyWith => CopyWith$Query$ScrapeStashBoxes$configuration(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeStashBoxes$configuration<TRes> {
  factory CopyWith$Query$ScrapeStashBoxes$configuration(
    Query$ScrapeStashBoxes$configuration instance,
    TRes Function(Query$ScrapeStashBoxes$configuration) then,
  ) = _CopyWithImpl$Query$ScrapeStashBoxes$configuration;

  factory CopyWith$Query$ScrapeStashBoxes$configuration.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeStashBoxes$configuration;

  TRes call({
    Query$ScrapeStashBoxes$configuration$general? general,
    String? $__typename,
  });
  CopyWith$Query$ScrapeStashBoxes$configuration$general<TRes> get general;
}

class _CopyWithImpl$Query$ScrapeStashBoxes$configuration<TRes>
    implements CopyWith$Query$ScrapeStashBoxes$configuration<TRes> {
  _CopyWithImpl$Query$ScrapeStashBoxes$configuration(
    this._instance,
    this._then,
  );

  final Query$ScrapeStashBoxes$configuration _instance;

  final TRes Function(Query$ScrapeStashBoxes$configuration) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? general = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$ScrapeStashBoxes$configuration(
          general: general == _undefined || general == null
              ? _instance.general
              : (general as Query$ScrapeStashBoxes$configuration$general),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Query$ScrapeStashBoxes$configuration$general<TRes> get general {
    final local$general = _instance.general;
    return CopyWith$Query$ScrapeStashBoxes$configuration$general(
      local$general,
      (e) => call(general: e),
    );
  }
}

class _CopyWithStubImpl$Query$ScrapeStashBoxes$configuration<TRes>
    implements CopyWith$Query$ScrapeStashBoxes$configuration<TRes> {
  _CopyWithStubImpl$Query$ScrapeStashBoxes$configuration(this._res);

  TRes _res;

  call({
    Query$ScrapeStashBoxes$configuration$general? general,
    String? $__typename,
  }) => _res;

  CopyWith$Query$ScrapeStashBoxes$configuration$general<TRes> get general =>
      CopyWith$Query$ScrapeStashBoxes$configuration$general.stub(_res);
}

class Query$ScrapeStashBoxes$configuration$general {
  Query$ScrapeStashBoxes$configuration$general({
    required this.stashBoxes,
    this.$__typename = 'ConfigGeneralResult',
  });

  factory Query$ScrapeStashBoxes$configuration$general.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$stashBoxes = json['stashBoxes'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeStashBoxes$configuration$general(
      stashBoxes: (l$stashBoxes as List<dynamic>)
          .map(
            (e) =>
                Query$ScrapeStashBoxes$configuration$general$stashBoxes.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$ScrapeStashBoxes$configuration$general$stashBoxes>
  stashBoxes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stashBoxes = stashBoxes;
    _resultData['stashBoxes'] = l$stashBoxes.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stashBoxes = stashBoxes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$stashBoxes.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeStashBoxes$configuration$general ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$stashBoxes = stashBoxes;
    final lOther$stashBoxes = other.stashBoxes;
    if (l$stashBoxes.length != lOther$stashBoxes.length) {
      return false;
    }
    for (int i = 0; i < l$stashBoxes.length; i++) {
      final l$stashBoxes$entry = l$stashBoxes[i];
      final lOther$stashBoxes$entry = lOther$stashBoxes[i];
      if (l$stashBoxes$entry != lOther$stashBoxes$entry) {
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

extension UtilityExtension$Query$ScrapeStashBoxes$configuration$general
    on Query$ScrapeStashBoxes$configuration$general {
  CopyWith$Query$ScrapeStashBoxes$configuration$general<
    Query$ScrapeStashBoxes$configuration$general
  >
  get copyWith =>
      CopyWith$Query$ScrapeStashBoxes$configuration$general(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeStashBoxes$configuration$general<TRes> {
  factory CopyWith$Query$ScrapeStashBoxes$configuration$general(
    Query$ScrapeStashBoxes$configuration$general instance,
    TRes Function(Query$ScrapeStashBoxes$configuration$general) then,
  ) = _CopyWithImpl$Query$ScrapeStashBoxes$configuration$general;

  factory CopyWith$Query$ScrapeStashBoxes$configuration$general.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeStashBoxes$configuration$general;

  TRes call({
    List<Query$ScrapeStashBoxes$configuration$general$stashBoxes>? stashBoxes,
    String? $__typename,
  });
  TRes stashBoxes(
    Iterable<Query$ScrapeStashBoxes$configuration$general$stashBoxes> Function(
      Iterable<
        CopyWith$Query$ScrapeStashBoxes$configuration$general$stashBoxes<
          Query$ScrapeStashBoxes$configuration$general$stashBoxes
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$ScrapeStashBoxes$configuration$general<TRes>
    implements CopyWith$Query$ScrapeStashBoxes$configuration$general<TRes> {
  _CopyWithImpl$Query$ScrapeStashBoxes$configuration$general(
    this._instance,
    this._then,
  );

  final Query$ScrapeStashBoxes$configuration$general _instance;

  final TRes Function(Query$ScrapeStashBoxes$configuration$general) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? stashBoxes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeStashBoxes$configuration$general(
      stashBoxes: stashBoxes == _undefined || stashBoxes == null
          ? _instance.stashBoxes
          : (stashBoxes
                as List<
                  Query$ScrapeStashBoxes$configuration$general$stashBoxes
                >),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes stashBoxes(
    Iterable<Query$ScrapeStashBoxes$configuration$general$stashBoxes> Function(
      Iterable<
        CopyWith$Query$ScrapeStashBoxes$configuration$general$stashBoxes<
          Query$ScrapeStashBoxes$configuration$general$stashBoxes
        >
      >,
    )
    _fn,
  ) => call(
    stashBoxes: _fn(
      _instance.stashBoxes.map(
        (e) => CopyWith$Query$ScrapeStashBoxes$configuration$general$stashBoxes(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$ScrapeStashBoxes$configuration$general<TRes>
    implements CopyWith$Query$ScrapeStashBoxes$configuration$general<TRes> {
  _CopyWithStubImpl$Query$ScrapeStashBoxes$configuration$general(this._res);

  TRes _res;

  call({
    List<Query$ScrapeStashBoxes$configuration$general$stashBoxes>? stashBoxes,
    String? $__typename,
  }) => _res;

  stashBoxes(_fn) => _res;
}

class Query$ScrapeStashBoxes$configuration$general$stashBoxes {
  Query$ScrapeStashBoxes$configuration$general$stashBoxes({
    required this.endpoint,
    required this.name,
    this.$__typename = 'StashBox',
  });

  factory Query$ScrapeStashBoxes$configuration$general$stashBoxes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$endpoint = json['endpoint'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeStashBoxes$configuration$general$stashBoxes(
      endpoint: (l$endpoint as String),
      name: (l$name as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String endpoint;

  final String name;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$endpoint = endpoint;
    _resultData['endpoint'] = l$endpoint;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$endpoint = endpoint;
    final l$name = name;
    final l$$__typename = $__typename;
    return Object.hashAll([l$endpoint, l$name, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeStashBoxes$configuration$general$stashBoxes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$endpoint = endpoint;
    final lOther$endpoint = other.endpoint;
    if (l$endpoint != lOther$endpoint) {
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

extension UtilityExtension$Query$ScrapeStashBoxes$configuration$general$stashBoxes
    on Query$ScrapeStashBoxes$configuration$general$stashBoxes {
  CopyWith$Query$ScrapeStashBoxes$configuration$general$stashBoxes<
    Query$ScrapeStashBoxes$configuration$general$stashBoxes
  >
  get copyWith =>
      CopyWith$Query$ScrapeStashBoxes$configuration$general$stashBoxes(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$ScrapeStashBoxes$configuration$general$stashBoxes<
  TRes
> {
  factory CopyWith$Query$ScrapeStashBoxes$configuration$general$stashBoxes(
    Query$ScrapeStashBoxes$configuration$general$stashBoxes instance,
    TRes Function(Query$ScrapeStashBoxes$configuration$general$stashBoxes) then,
  ) = _CopyWithImpl$Query$ScrapeStashBoxes$configuration$general$stashBoxes;

  factory CopyWith$Query$ScrapeStashBoxes$configuration$general$stashBoxes.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$ScrapeStashBoxes$configuration$general$stashBoxes;

  TRes call({String? endpoint, String? name, String? $__typename});
}

class _CopyWithImpl$Query$ScrapeStashBoxes$configuration$general$stashBoxes<
  TRes
>
    implements
        CopyWith$Query$ScrapeStashBoxes$configuration$general$stashBoxes<TRes> {
  _CopyWithImpl$Query$ScrapeStashBoxes$configuration$general$stashBoxes(
    this._instance,
    this._then,
  );

  final Query$ScrapeStashBoxes$configuration$general$stashBoxes _instance;

  final TRes Function(Query$ScrapeStashBoxes$configuration$general$stashBoxes)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? endpoint = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeStashBoxes$configuration$general$stashBoxes(
      endpoint: endpoint == _undefined || endpoint == null
          ? _instance.endpoint
          : (endpoint as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$ScrapeStashBoxes$configuration$general$stashBoxes<
  TRes
>
    implements
        CopyWith$Query$ScrapeStashBoxes$configuration$general$stashBoxes<TRes> {
  _CopyWithStubImpl$Query$ScrapeStashBoxes$configuration$general$stashBoxes(
    this._res,
  );

  TRes _res;

  call({String? endpoint, String? name, String? $__typename}) => _res;
}

class Variables$Query$ScrapeSingleScene {
  factory Variables$Query$ScrapeSingleScene({
    required Input$ScraperSourceInput source,
    required Input$ScrapeSingleSceneInput input,
  }) =>
      Variables$Query$ScrapeSingleScene._({r'source': source, r'input': input});

  Variables$Query$ScrapeSingleScene._(this._$data);

  factory Variables$Query$ScrapeSingleScene.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$source = data['source'];
    result$data['source'] = Input$ScraperSourceInput.fromJson(
      (l$source as Map<String, dynamic>),
    );
    final l$input = data['input'];
    result$data['input'] = Input$ScrapeSingleSceneInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Query$ScrapeSingleScene._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ScraperSourceInput get source =>
      (_$data['source'] as Input$ScraperSourceInput);

  Input$ScrapeSingleSceneInput get input =>
      (_$data['input'] as Input$ScrapeSingleSceneInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$source = source;
    result$data['source'] = l$source.toJson();
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Query$ScrapeSingleScene<Variables$Query$ScrapeSingleScene>
  get copyWith => CopyWith$Variables$Query$ScrapeSingleScene(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ScrapeSingleScene ||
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

abstract class CopyWith$Variables$Query$ScrapeSingleScene<TRes> {
  factory CopyWith$Variables$Query$ScrapeSingleScene(
    Variables$Query$ScrapeSingleScene instance,
    TRes Function(Variables$Query$ScrapeSingleScene) then,
  ) = _CopyWithImpl$Variables$Query$ScrapeSingleScene;

  factory CopyWith$Variables$Query$ScrapeSingleScene.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ScrapeSingleScene;

  TRes call({
    Input$ScraperSourceInput? source,
    Input$ScrapeSingleSceneInput? input,
  });
}

class _CopyWithImpl$Variables$Query$ScrapeSingleScene<TRes>
    implements CopyWith$Variables$Query$ScrapeSingleScene<TRes> {
  _CopyWithImpl$Variables$Query$ScrapeSingleScene(this._instance, this._then);

  final Variables$Query$ScrapeSingleScene _instance;

  final TRes Function(Variables$Query$ScrapeSingleScene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? source = _undefined, Object? input = _undefined}) => _then(
    Variables$Query$ScrapeSingleScene._({
      ..._instance._$data,
      if (source != _undefined && source != null)
        'source': (source as Input$ScraperSourceInput),
      if (input != _undefined && input != null)
        'input': (input as Input$ScrapeSingleSceneInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ScrapeSingleScene<TRes>
    implements CopyWith$Variables$Query$ScrapeSingleScene<TRes> {
  _CopyWithStubImpl$Variables$Query$ScrapeSingleScene(this._res);

  TRes _res;

  call({
    Input$ScraperSourceInput? source,
    Input$ScrapeSingleSceneInput? input,
  }) => _res;
}

class Query$ScrapeSingleScene {
  Query$ScrapeSingleScene({
    required this.scrapeSingleScene,
    this.$__typename = 'Query',
  });

  factory Query$ScrapeSingleScene.fromJson(Map<String, dynamic> json) {
    final l$scrapeSingleScene = json['scrapeSingleScene'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeSingleScene(
      scrapeSingleScene: (l$scrapeSingleScene as List<dynamic>)
          .map(
            (e) =>
                Fragment$ScrapedSceneData.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$ScrapedSceneData> scrapeSingleScene;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scrapeSingleScene = scrapeSingleScene;
    _resultData['scrapeSingleScene'] = l$scrapeSingleScene
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scrapeSingleScene = scrapeSingleScene;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$scrapeSingleScene.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeSingleScene || runtimeType != other.runtimeType) {
      return false;
    }
    final l$scrapeSingleScene = scrapeSingleScene;
    final lOther$scrapeSingleScene = other.scrapeSingleScene;
    if (l$scrapeSingleScene.length != lOther$scrapeSingleScene.length) {
      return false;
    }
    for (int i = 0; i < l$scrapeSingleScene.length; i++) {
      final l$scrapeSingleScene$entry = l$scrapeSingleScene[i];
      final lOther$scrapeSingleScene$entry = lOther$scrapeSingleScene[i];
      if (l$scrapeSingleScene$entry != lOther$scrapeSingleScene$entry) {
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

extension UtilityExtension$Query$ScrapeSingleScene on Query$ScrapeSingleScene {
  CopyWith$Query$ScrapeSingleScene<Query$ScrapeSingleScene> get copyWith =>
      CopyWith$Query$ScrapeSingleScene(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeSingleScene<TRes> {
  factory CopyWith$Query$ScrapeSingleScene(
    Query$ScrapeSingleScene instance,
    TRes Function(Query$ScrapeSingleScene) then,
  ) = _CopyWithImpl$Query$ScrapeSingleScene;

  factory CopyWith$Query$ScrapeSingleScene.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeSingleScene;

  TRes call({
    List<Fragment$ScrapedSceneData>? scrapeSingleScene,
    String? $__typename,
  });
  TRes scrapeSingleScene(
    Iterable<Fragment$ScrapedSceneData> Function(
      Iterable<CopyWith$Fragment$ScrapedSceneData<Fragment$ScrapedSceneData>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$ScrapeSingleScene<TRes>
    implements CopyWith$Query$ScrapeSingleScene<TRes> {
  _CopyWithImpl$Query$ScrapeSingleScene(this._instance, this._then);

  final Query$ScrapeSingleScene _instance;

  final TRes Function(Query$ScrapeSingleScene) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scrapeSingleScene = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeSingleScene(
      scrapeSingleScene:
          scrapeSingleScene == _undefined || scrapeSingleScene == null
          ? _instance.scrapeSingleScene
          : (scrapeSingleScene as List<Fragment$ScrapedSceneData>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scrapeSingleScene(
    Iterable<Fragment$ScrapedSceneData> Function(
      Iterable<CopyWith$Fragment$ScrapedSceneData<Fragment$ScrapedSceneData>>,
    )
    _fn,
  ) => call(
    scrapeSingleScene: _fn(
      _instance.scrapeSingleScene.map(
        (e) => CopyWith$Fragment$ScrapedSceneData(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$ScrapeSingleScene<TRes>
    implements CopyWith$Query$ScrapeSingleScene<TRes> {
  _CopyWithStubImpl$Query$ScrapeSingleScene(this._res);

  TRes _res;

  call({
    List<Fragment$ScrapedSceneData>? scrapeSingleScene,
    String? $__typename,
  }) => _res;

  scrapeSingleScene(_fn) => _res;
}

const documentNodeQueryScrapeSingleScene = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ScrapeSingleScene'),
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
            name: NameNode(value: 'ScrapeSingleSceneInput'),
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
            name: NameNode(value: 'scrapeSingleScene'),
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
Query$ScrapeSingleScene _parserFn$Query$ScrapeSingleScene(
  Map<String, dynamic> data,
) => Query$ScrapeSingleScene.fromJson(data);
typedef OnQueryComplete$Query$ScrapeSingleScene = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ScrapeSingleScene?,
);

class Options$Query$ScrapeSingleScene
    extends graphql.QueryOptions<Query$ScrapeSingleScene> {
  Options$Query$ScrapeSingleScene({
    String? operationName,
    required Variables$Query$ScrapeSingleScene variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeSingleScene? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ScrapeSingleScene? onComplete,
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
                 data == null ? null : _parserFn$Query$ScrapeSingleScene(data),
               ),
         onError: onError,
         document: documentNodeQueryScrapeSingleScene,
         parserFn: _parserFn$Query$ScrapeSingleScene,
       );

  final OnQueryComplete$Query$ScrapeSingleScene? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ScrapeSingleScene
    extends graphql.WatchQueryOptions<Query$ScrapeSingleScene> {
  WatchOptions$Query$ScrapeSingleScene({
    String? operationName,
    required Variables$Query$ScrapeSingleScene variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeSingleScene? typedOptimisticResult,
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
         document: documentNodeQueryScrapeSingleScene,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ScrapeSingleScene,
       );
}

class FetchMoreOptions$Query$ScrapeSingleScene
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ScrapeSingleScene({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$ScrapeSingleScene variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryScrapeSingleScene,
       );
}

extension ClientExtension$Query$ScrapeSingleScene on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ScrapeSingleScene>> query$ScrapeSingleScene(
    Options$Query$ScrapeSingleScene options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$ScrapeSingleScene> watchQuery$ScrapeSingleScene(
    WatchOptions$Query$ScrapeSingleScene options,
  ) => this.watchQuery(options);

  void writeQuery$ScrapeSingleScene({
    required Query$ScrapeSingleScene data,
    required Variables$Query$ScrapeSingleScene variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryScrapeSingleScene,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ScrapeSingleScene? readQuery$ScrapeSingleScene({
    required Variables$Query$ScrapeSingleScene variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryScrapeSingleScene,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ScrapeSingleScene.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ScrapeSingleScene>
useQuery$ScrapeSingleScene(Options$Query$ScrapeSingleScene options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$ScrapeSingleScene>
useWatchQuery$ScrapeSingleScene(WatchOptions$Query$ScrapeSingleScene options) =>
    graphql_flutter.useWatchQuery(options);

class Query$ScrapeSingleScene$Widget
    extends graphql_flutter.Query<Query$ScrapeSingleScene> {
  Query$ScrapeSingleScene$Widget({
    widgets.Key? key,
    required Options$Query$ScrapeSingleScene options,
    required graphql_flutter.QueryBuilder<Query$ScrapeSingleScene> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$ScrapeSinglePerformer {
  factory Variables$Query$ScrapeSinglePerformer({
    required Input$ScraperSourceInput source,
    required Input$ScrapeSinglePerformerInput input,
  }) => Variables$Query$ScrapeSinglePerformer._({
    r'source': source,
    r'input': input,
  });

  Variables$Query$ScrapeSinglePerformer._(this._$data);

  factory Variables$Query$ScrapeSinglePerformer.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$source = data['source'];
    result$data['source'] = Input$ScraperSourceInput.fromJson(
      (l$source as Map<String, dynamic>),
    );
    final l$input = data['input'];
    result$data['input'] = Input$ScrapeSinglePerformerInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Query$ScrapeSinglePerformer._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ScraperSourceInput get source =>
      (_$data['source'] as Input$ScraperSourceInput);

  Input$ScrapeSinglePerformerInput get input =>
      (_$data['input'] as Input$ScrapeSinglePerformerInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$source = source;
    result$data['source'] = l$source.toJson();
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Query$ScrapeSinglePerformer<
    Variables$Query$ScrapeSinglePerformer
  >
  get copyWith =>
      CopyWith$Variables$Query$ScrapeSinglePerformer(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ScrapeSinglePerformer ||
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

abstract class CopyWith$Variables$Query$ScrapeSinglePerformer<TRes> {
  factory CopyWith$Variables$Query$ScrapeSinglePerformer(
    Variables$Query$ScrapeSinglePerformer instance,
    TRes Function(Variables$Query$ScrapeSinglePerformer) then,
  ) = _CopyWithImpl$Variables$Query$ScrapeSinglePerformer;

  factory CopyWith$Variables$Query$ScrapeSinglePerformer.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ScrapeSinglePerformer;

  TRes call({
    Input$ScraperSourceInput? source,
    Input$ScrapeSinglePerformerInput? input,
  });
}

class _CopyWithImpl$Variables$Query$ScrapeSinglePerformer<TRes>
    implements CopyWith$Variables$Query$ScrapeSinglePerformer<TRes> {
  _CopyWithImpl$Variables$Query$ScrapeSinglePerformer(
    this._instance,
    this._then,
  );

  final Variables$Query$ScrapeSinglePerformer _instance;

  final TRes Function(Variables$Query$ScrapeSinglePerformer) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? source = _undefined, Object? input = _undefined}) => _then(
    Variables$Query$ScrapeSinglePerformer._({
      ..._instance._$data,
      if (source != _undefined && source != null)
        'source': (source as Input$ScraperSourceInput),
      if (input != _undefined && input != null)
        'input': (input as Input$ScrapeSinglePerformerInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ScrapeSinglePerformer<TRes>
    implements CopyWith$Variables$Query$ScrapeSinglePerformer<TRes> {
  _CopyWithStubImpl$Variables$Query$ScrapeSinglePerformer(this._res);

  TRes _res;

  call({
    Input$ScraperSourceInput? source,
    Input$ScrapeSinglePerformerInput? input,
  }) => _res;
}

class Query$ScrapeSinglePerformer {
  Query$ScrapeSinglePerformer({
    required this.scrapeSinglePerformer,
    this.$__typename = 'Query',
  });

  factory Query$ScrapeSinglePerformer.fromJson(Map<String, dynamic> json) {
    final l$scrapeSinglePerformer = json['scrapeSinglePerformer'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeSinglePerformer(
      scrapeSinglePerformer: (l$scrapeSinglePerformer as List<dynamic>)
          .map(
            (e) => Fragment$ScrapedPerformerData.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$ScrapedPerformerData> scrapeSinglePerformer;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scrapeSinglePerformer = scrapeSinglePerformer;
    _resultData['scrapeSinglePerformer'] = l$scrapeSinglePerformer
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scrapeSinglePerformer = scrapeSinglePerformer;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$scrapeSinglePerformer.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeSinglePerformer ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scrapeSinglePerformer = scrapeSinglePerformer;
    final lOther$scrapeSinglePerformer = other.scrapeSinglePerformer;
    if (l$scrapeSinglePerformer.length != lOther$scrapeSinglePerformer.length) {
      return false;
    }
    for (int i = 0; i < l$scrapeSinglePerformer.length; i++) {
      final l$scrapeSinglePerformer$entry = l$scrapeSinglePerformer[i];
      final lOther$scrapeSinglePerformer$entry =
          lOther$scrapeSinglePerformer[i];
      if (l$scrapeSinglePerformer$entry != lOther$scrapeSinglePerformer$entry) {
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

extension UtilityExtension$Query$ScrapeSinglePerformer
    on Query$ScrapeSinglePerformer {
  CopyWith$Query$ScrapeSinglePerformer<Query$ScrapeSinglePerformer>
  get copyWith => CopyWith$Query$ScrapeSinglePerformer(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeSinglePerformer<TRes> {
  factory CopyWith$Query$ScrapeSinglePerformer(
    Query$ScrapeSinglePerformer instance,
    TRes Function(Query$ScrapeSinglePerformer) then,
  ) = _CopyWithImpl$Query$ScrapeSinglePerformer;

  factory CopyWith$Query$ScrapeSinglePerformer.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeSinglePerformer;

  TRes call({
    List<Fragment$ScrapedPerformerData>? scrapeSinglePerformer,
    String? $__typename,
  });
  TRes scrapeSinglePerformer(
    Iterable<Fragment$ScrapedPerformerData> Function(
      Iterable<
        CopyWith$Fragment$ScrapedPerformerData<Fragment$ScrapedPerformerData>
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$ScrapeSinglePerformer<TRes>
    implements CopyWith$Query$ScrapeSinglePerformer<TRes> {
  _CopyWithImpl$Query$ScrapeSinglePerformer(this._instance, this._then);

  final Query$ScrapeSinglePerformer _instance;

  final TRes Function(Query$ScrapeSinglePerformer) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scrapeSinglePerformer = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeSinglePerformer(
      scrapeSinglePerformer:
          scrapeSinglePerformer == _undefined || scrapeSinglePerformer == null
          ? _instance.scrapeSinglePerformer
          : (scrapeSinglePerformer as List<Fragment$ScrapedPerformerData>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scrapeSinglePerformer(
    Iterable<Fragment$ScrapedPerformerData> Function(
      Iterable<
        CopyWith$Fragment$ScrapedPerformerData<Fragment$ScrapedPerformerData>
      >,
    )
    _fn,
  ) => call(
    scrapeSinglePerformer: _fn(
      _instance.scrapeSinglePerformer.map(
        (e) => CopyWith$Fragment$ScrapedPerformerData(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$ScrapeSinglePerformer<TRes>
    implements CopyWith$Query$ScrapeSinglePerformer<TRes> {
  _CopyWithStubImpl$Query$ScrapeSinglePerformer(this._res);

  TRes _res;

  call({
    List<Fragment$ScrapedPerformerData>? scrapeSinglePerformer,
    String? $__typename,
  }) => _res;

  scrapeSinglePerformer(_fn) => _res;
}

const documentNodeQueryScrapeSinglePerformer = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ScrapeSinglePerformer'),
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
            name: NameNode(value: 'ScrapeSinglePerformerInput'),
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
            name: NameNode(value: 'scrapeSinglePerformer'),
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
                  name: NameNode(value: 'ScrapedPerformerData'),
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
    fragmentDefinitionScrapedPerformerData,
    fragmentDefinitionScrapedTagRef,
  ],
);
Query$ScrapeSinglePerformer _parserFn$Query$ScrapeSinglePerformer(
  Map<String, dynamic> data,
) => Query$ScrapeSinglePerformer.fromJson(data);
typedef OnQueryComplete$Query$ScrapeSinglePerformer = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ScrapeSinglePerformer?,
);

class Options$Query$ScrapeSinglePerformer
    extends graphql.QueryOptions<Query$ScrapeSinglePerformer> {
  Options$Query$ScrapeSinglePerformer({
    String? operationName,
    required Variables$Query$ScrapeSinglePerformer variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeSinglePerformer? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ScrapeSinglePerformer? onComplete,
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
                     : _parserFn$Query$ScrapeSinglePerformer(data),
               ),
         onError: onError,
         document: documentNodeQueryScrapeSinglePerformer,
         parserFn: _parserFn$Query$ScrapeSinglePerformer,
       );

  final OnQueryComplete$Query$ScrapeSinglePerformer? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ScrapeSinglePerformer
    extends graphql.WatchQueryOptions<Query$ScrapeSinglePerformer> {
  WatchOptions$Query$ScrapeSinglePerformer({
    String? operationName,
    required Variables$Query$ScrapeSinglePerformer variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeSinglePerformer? typedOptimisticResult,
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
         document: documentNodeQueryScrapeSinglePerformer,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ScrapeSinglePerformer,
       );
}

class FetchMoreOptions$Query$ScrapeSinglePerformer
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ScrapeSinglePerformer({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$ScrapeSinglePerformer variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryScrapeSinglePerformer,
       );
}

extension ClientExtension$Query$ScrapeSinglePerformer on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ScrapeSinglePerformer>>
  query$ScrapeSinglePerformer(
    Options$Query$ScrapeSinglePerformer options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$ScrapeSinglePerformer>
  watchQuery$ScrapeSinglePerformer(
    WatchOptions$Query$ScrapeSinglePerformer options,
  ) => this.watchQuery(options);

  void writeQuery$ScrapeSinglePerformer({
    required Query$ScrapeSinglePerformer data,
    required Variables$Query$ScrapeSinglePerformer variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryScrapeSinglePerformer,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ScrapeSinglePerformer? readQuery$ScrapeSinglePerformer({
    required Variables$Query$ScrapeSinglePerformer variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryScrapeSinglePerformer,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ScrapeSinglePerformer.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ScrapeSinglePerformer>
useQuery$ScrapeSinglePerformer(Options$Query$ScrapeSinglePerformer options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$ScrapeSinglePerformer>
useWatchQuery$ScrapeSinglePerformer(
  WatchOptions$Query$ScrapeSinglePerformer options,
) => graphql_flutter.useWatchQuery(options);

class Query$ScrapeSinglePerformer$Widget
    extends graphql_flutter.Query<Query$ScrapeSinglePerformer> {
  Query$ScrapeSinglePerformer$Widget({
    widgets.Key? key,
    required Options$Query$ScrapeSinglePerformer options,
    required graphql_flutter.QueryBuilder<Query$ScrapeSinglePerformer> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$ScrapeSingleGallery {
  factory Variables$Query$ScrapeSingleGallery({
    required Input$ScraperSourceInput source,
    required Input$ScrapeSingleGalleryInput input,
  }) => Variables$Query$ScrapeSingleGallery._({
    r'source': source,
    r'input': input,
  });

  Variables$Query$ScrapeSingleGallery._(this._$data);

  factory Variables$Query$ScrapeSingleGallery.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$source = data['source'];
    result$data['source'] = Input$ScraperSourceInput.fromJson(
      (l$source as Map<String, dynamic>),
    );
    final l$input = data['input'];
    result$data['input'] = Input$ScrapeSingleGalleryInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Query$ScrapeSingleGallery._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ScraperSourceInput get source =>
      (_$data['source'] as Input$ScraperSourceInput);

  Input$ScrapeSingleGalleryInput get input =>
      (_$data['input'] as Input$ScrapeSingleGalleryInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$source = source;
    result$data['source'] = l$source.toJson();
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Query$ScrapeSingleGallery<
    Variables$Query$ScrapeSingleGallery
  >
  get copyWith => CopyWith$Variables$Query$ScrapeSingleGallery(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ScrapeSingleGallery ||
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

abstract class CopyWith$Variables$Query$ScrapeSingleGallery<TRes> {
  factory CopyWith$Variables$Query$ScrapeSingleGallery(
    Variables$Query$ScrapeSingleGallery instance,
    TRes Function(Variables$Query$ScrapeSingleGallery) then,
  ) = _CopyWithImpl$Variables$Query$ScrapeSingleGallery;

  factory CopyWith$Variables$Query$ScrapeSingleGallery.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ScrapeSingleGallery;

  TRes call({
    Input$ScraperSourceInput? source,
    Input$ScrapeSingleGalleryInput? input,
  });
}

class _CopyWithImpl$Variables$Query$ScrapeSingleGallery<TRes>
    implements CopyWith$Variables$Query$ScrapeSingleGallery<TRes> {
  _CopyWithImpl$Variables$Query$ScrapeSingleGallery(this._instance, this._then);

  final Variables$Query$ScrapeSingleGallery _instance;

  final TRes Function(Variables$Query$ScrapeSingleGallery) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? source = _undefined, Object? input = _undefined}) => _then(
    Variables$Query$ScrapeSingleGallery._({
      ..._instance._$data,
      if (source != _undefined && source != null)
        'source': (source as Input$ScraperSourceInput),
      if (input != _undefined && input != null)
        'input': (input as Input$ScrapeSingleGalleryInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ScrapeSingleGallery<TRes>
    implements CopyWith$Variables$Query$ScrapeSingleGallery<TRes> {
  _CopyWithStubImpl$Variables$Query$ScrapeSingleGallery(this._res);

  TRes _res;

  call({
    Input$ScraperSourceInput? source,
    Input$ScrapeSingleGalleryInput? input,
  }) => _res;
}

class Query$ScrapeSingleGallery {
  Query$ScrapeSingleGallery({
    required this.scrapeSingleGallery,
    this.$__typename = 'Query',
  });

  factory Query$ScrapeSingleGallery.fromJson(Map<String, dynamic> json) {
    final l$scrapeSingleGallery = json['scrapeSingleGallery'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeSingleGallery(
      scrapeSingleGallery: (l$scrapeSingleGallery as List<dynamic>)
          .map(
            (e) => Fragment$ScrapedGalleryData.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$ScrapedGalleryData> scrapeSingleGallery;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scrapeSingleGallery = scrapeSingleGallery;
    _resultData['scrapeSingleGallery'] = l$scrapeSingleGallery
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scrapeSingleGallery = scrapeSingleGallery;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$scrapeSingleGallery.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeSingleGallery ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scrapeSingleGallery = scrapeSingleGallery;
    final lOther$scrapeSingleGallery = other.scrapeSingleGallery;
    if (l$scrapeSingleGallery.length != lOther$scrapeSingleGallery.length) {
      return false;
    }
    for (int i = 0; i < l$scrapeSingleGallery.length; i++) {
      final l$scrapeSingleGallery$entry = l$scrapeSingleGallery[i];
      final lOther$scrapeSingleGallery$entry = lOther$scrapeSingleGallery[i];
      if (l$scrapeSingleGallery$entry != lOther$scrapeSingleGallery$entry) {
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

extension UtilityExtension$Query$ScrapeSingleGallery
    on Query$ScrapeSingleGallery {
  CopyWith$Query$ScrapeSingleGallery<Query$ScrapeSingleGallery> get copyWith =>
      CopyWith$Query$ScrapeSingleGallery(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeSingleGallery<TRes> {
  factory CopyWith$Query$ScrapeSingleGallery(
    Query$ScrapeSingleGallery instance,
    TRes Function(Query$ScrapeSingleGallery) then,
  ) = _CopyWithImpl$Query$ScrapeSingleGallery;

  factory CopyWith$Query$ScrapeSingleGallery.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeSingleGallery;

  TRes call({
    List<Fragment$ScrapedGalleryData>? scrapeSingleGallery,
    String? $__typename,
  });
  TRes scrapeSingleGallery(
    Iterable<Fragment$ScrapedGalleryData> Function(
      Iterable<
        CopyWith$Fragment$ScrapedGalleryData<Fragment$ScrapedGalleryData>
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$ScrapeSingleGallery<TRes>
    implements CopyWith$Query$ScrapeSingleGallery<TRes> {
  _CopyWithImpl$Query$ScrapeSingleGallery(this._instance, this._then);

  final Query$ScrapeSingleGallery _instance;

  final TRes Function(Query$ScrapeSingleGallery) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scrapeSingleGallery = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeSingleGallery(
      scrapeSingleGallery:
          scrapeSingleGallery == _undefined || scrapeSingleGallery == null
          ? _instance.scrapeSingleGallery
          : (scrapeSingleGallery as List<Fragment$ScrapedGalleryData>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scrapeSingleGallery(
    Iterable<Fragment$ScrapedGalleryData> Function(
      Iterable<
        CopyWith$Fragment$ScrapedGalleryData<Fragment$ScrapedGalleryData>
      >,
    )
    _fn,
  ) => call(
    scrapeSingleGallery: _fn(
      _instance.scrapeSingleGallery.map(
        (e) => CopyWith$Fragment$ScrapedGalleryData(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$ScrapeSingleGallery<TRes>
    implements CopyWith$Query$ScrapeSingleGallery<TRes> {
  _CopyWithStubImpl$Query$ScrapeSingleGallery(this._res);

  TRes _res;

  call({
    List<Fragment$ScrapedGalleryData>? scrapeSingleGallery,
    String? $__typename,
  }) => _res;

  scrapeSingleGallery(_fn) => _res;
}

const documentNodeQueryScrapeSingleGallery = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ScrapeSingleGallery'),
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
            name: NameNode(value: 'ScrapeSingleGalleryInput'),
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
            name: NameNode(value: 'scrapeSingleGallery'),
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
                  name: NameNode(value: 'ScrapedGalleryData'),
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
    fragmentDefinitionScrapedGalleryData,
    fragmentDefinitionScrapedStudioRef,
    fragmentDefinitionScrapedTagRef,
    fragmentDefinitionScrapedPerformerRef,
  ],
);
Query$ScrapeSingleGallery _parserFn$Query$ScrapeSingleGallery(
  Map<String, dynamic> data,
) => Query$ScrapeSingleGallery.fromJson(data);
typedef OnQueryComplete$Query$ScrapeSingleGallery = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ScrapeSingleGallery?,
);

class Options$Query$ScrapeSingleGallery
    extends graphql.QueryOptions<Query$ScrapeSingleGallery> {
  Options$Query$ScrapeSingleGallery({
    String? operationName,
    required Variables$Query$ScrapeSingleGallery variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeSingleGallery? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ScrapeSingleGallery? onComplete,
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
                     : _parserFn$Query$ScrapeSingleGallery(data),
               ),
         onError: onError,
         document: documentNodeQueryScrapeSingleGallery,
         parserFn: _parserFn$Query$ScrapeSingleGallery,
       );

  final OnQueryComplete$Query$ScrapeSingleGallery? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ScrapeSingleGallery
    extends graphql.WatchQueryOptions<Query$ScrapeSingleGallery> {
  WatchOptions$Query$ScrapeSingleGallery({
    String? operationName,
    required Variables$Query$ScrapeSingleGallery variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeSingleGallery? typedOptimisticResult,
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
         document: documentNodeQueryScrapeSingleGallery,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ScrapeSingleGallery,
       );
}

class FetchMoreOptions$Query$ScrapeSingleGallery
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ScrapeSingleGallery({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$ScrapeSingleGallery variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryScrapeSingleGallery,
       );
}

extension ClientExtension$Query$ScrapeSingleGallery on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ScrapeSingleGallery>>
  query$ScrapeSingleGallery(Options$Query$ScrapeSingleGallery options) async =>
      await this.query(options);

  graphql.ObservableQuery<Query$ScrapeSingleGallery>
  watchQuery$ScrapeSingleGallery(
    WatchOptions$Query$ScrapeSingleGallery options,
  ) => this.watchQuery(options);

  void writeQuery$ScrapeSingleGallery({
    required Query$ScrapeSingleGallery data,
    required Variables$Query$ScrapeSingleGallery variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryScrapeSingleGallery,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ScrapeSingleGallery? readQuery$ScrapeSingleGallery({
    required Variables$Query$ScrapeSingleGallery variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryScrapeSingleGallery,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ScrapeSingleGallery.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ScrapeSingleGallery>
useQuery$ScrapeSingleGallery(Options$Query$ScrapeSingleGallery options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$ScrapeSingleGallery>
useWatchQuery$ScrapeSingleGallery(
  WatchOptions$Query$ScrapeSingleGallery options,
) => graphql_flutter.useWatchQuery(options);

class Query$ScrapeSingleGallery$Widget
    extends graphql_flutter.Query<Query$ScrapeSingleGallery> {
  Query$ScrapeSingleGallery$Widget({
    widgets.Key? key,
    required Options$Query$ScrapeSingleGallery options,
    required graphql_flutter.QueryBuilder<Query$ScrapeSingleGallery> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$ScrapeSingleImage {
  factory Variables$Query$ScrapeSingleImage({
    required Input$ScraperSourceInput source,
    required Input$ScrapeSingleImageInput input,
  }) =>
      Variables$Query$ScrapeSingleImage._({r'source': source, r'input': input});

  Variables$Query$ScrapeSingleImage._(this._$data);

  factory Variables$Query$ScrapeSingleImage.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$source = data['source'];
    result$data['source'] = Input$ScraperSourceInput.fromJson(
      (l$source as Map<String, dynamic>),
    );
    final l$input = data['input'];
    result$data['input'] = Input$ScrapeSingleImageInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Query$ScrapeSingleImage._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ScraperSourceInput get source =>
      (_$data['source'] as Input$ScraperSourceInput);

  Input$ScrapeSingleImageInput get input =>
      (_$data['input'] as Input$ScrapeSingleImageInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$source = source;
    result$data['source'] = l$source.toJson();
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Query$ScrapeSingleImage<Variables$Query$ScrapeSingleImage>
  get copyWith => CopyWith$Variables$Query$ScrapeSingleImage(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ScrapeSingleImage ||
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

abstract class CopyWith$Variables$Query$ScrapeSingleImage<TRes> {
  factory CopyWith$Variables$Query$ScrapeSingleImage(
    Variables$Query$ScrapeSingleImage instance,
    TRes Function(Variables$Query$ScrapeSingleImage) then,
  ) = _CopyWithImpl$Variables$Query$ScrapeSingleImage;

  factory CopyWith$Variables$Query$ScrapeSingleImage.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ScrapeSingleImage;

  TRes call({
    Input$ScraperSourceInput? source,
    Input$ScrapeSingleImageInput? input,
  });
}

class _CopyWithImpl$Variables$Query$ScrapeSingleImage<TRes>
    implements CopyWith$Variables$Query$ScrapeSingleImage<TRes> {
  _CopyWithImpl$Variables$Query$ScrapeSingleImage(this._instance, this._then);

  final Variables$Query$ScrapeSingleImage _instance;

  final TRes Function(Variables$Query$ScrapeSingleImage) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? source = _undefined, Object? input = _undefined}) => _then(
    Variables$Query$ScrapeSingleImage._({
      ..._instance._$data,
      if (source != _undefined && source != null)
        'source': (source as Input$ScraperSourceInput),
      if (input != _undefined && input != null)
        'input': (input as Input$ScrapeSingleImageInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ScrapeSingleImage<TRes>
    implements CopyWith$Variables$Query$ScrapeSingleImage<TRes> {
  _CopyWithStubImpl$Variables$Query$ScrapeSingleImage(this._res);

  TRes _res;

  call({
    Input$ScraperSourceInput? source,
    Input$ScrapeSingleImageInput? input,
  }) => _res;
}

class Query$ScrapeSingleImage {
  Query$ScrapeSingleImage({
    required this.scrapeSingleImage,
    this.$__typename = 'Query',
  });

  factory Query$ScrapeSingleImage.fromJson(Map<String, dynamic> json) {
    final l$scrapeSingleImage = json['scrapeSingleImage'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeSingleImage(
      scrapeSingleImage: (l$scrapeSingleImage as List<dynamic>)
          .map(
            (e) =>
                Fragment$ScrapedImageData.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$ScrapedImageData> scrapeSingleImage;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scrapeSingleImage = scrapeSingleImage;
    _resultData['scrapeSingleImage'] = l$scrapeSingleImage
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scrapeSingleImage = scrapeSingleImage;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$scrapeSingleImage.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeSingleImage || runtimeType != other.runtimeType) {
      return false;
    }
    final l$scrapeSingleImage = scrapeSingleImage;
    final lOther$scrapeSingleImage = other.scrapeSingleImage;
    if (l$scrapeSingleImage.length != lOther$scrapeSingleImage.length) {
      return false;
    }
    for (int i = 0; i < l$scrapeSingleImage.length; i++) {
      final l$scrapeSingleImage$entry = l$scrapeSingleImage[i];
      final lOther$scrapeSingleImage$entry = lOther$scrapeSingleImage[i];
      if (l$scrapeSingleImage$entry != lOther$scrapeSingleImage$entry) {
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

extension UtilityExtension$Query$ScrapeSingleImage on Query$ScrapeSingleImage {
  CopyWith$Query$ScrapeSingleImage<Query$ScrapeSingleImage> get copyWith =>
      CopyWith$Query$ScrapeSingleImage(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeSingleImage<TRes> {
  factory CopyWith$Query$ScrapeSingleImage(
    Query$ScrapeSingleImage instance,
    TRes Function(Query$ScrapeSingleImage) then,
  ) = _CopyWithImpl$Query$ScrapeSingleImage;

  factory CopyWith$Query$ScrapeSingleImage.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeSingleImage;

  TRes call({
    List<Fragment$ScrapedImageData>? scrapeSingleImage,
    String? $__typename,
  });
  TRes scrapeSingleImage(
    Iterable<Fragment$ScrapedImageData> Function(
      Iterable<CopyWith$Fragment$ScrapedImageData<Fragment$ScrapedImageData>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$ScrapeSingleImage<TRes>
    implements CopyWith$Query$ScrapeSingleImage<TRes> {
  _CopyWithImpl$Query$ScrapeSingleImage(this._instance, this._then);

  final Query$ScrapeSingleImage _instance;

  final TRes Function(Query$ScrapeSingleImage) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scrapeSingleImage = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeSingleImage(
      scrapeSingleImage:
          scrapeSingleImage == _undefined || scrapeSingleImage == null
          ? _instance.scrapeSingleImage
          : (scrapeSingleImage as List<Fragment$ScrapedImageData>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scrapeSingleImage(
    Iterable<Fragment$ScrapedImageData> Function(
      Iterable<CopyWith$Fragment$ScrapedImageData<Fragment$ScrapedImageData>>,
    )
    _fn,
  ) => call(
    scrapeSingleImage: _fn(
      _instance.scrapeSingleImage.map(
        (e) => CopyWith$Fragment$ScrapedImageData(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$ScrapeSingleImage<TRes>
    implements CopyWith$Query$ScrapeSingleImage<TRes> {
  _CopyWithStubImpl$Query$ScrapeSingleImage(this._res);

  TRes _res;

  call({
    List<Fragment$ScrapedImageData>? scrapeSingleImage,
    String? $__typename,
  }) => _res;

  scrapeSingleImage(_fn) => _res;
}

const documentNodeQueryScrapeSingleImage = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ScrapeSingleImage'),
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
            name: NameNode(value: 'ScrapeSingleImageInput'),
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
            name: NameNode(value: 'scrapeSingleImage'),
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
                  name: NameNode(value: 'ScrapedImageData'),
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
    fragmentDefinitionScrapedImageData,
    fragmentDefinitionScrapedStudioRef,
    fragmentDefinitionScrapedTagRef,
    fragmentDefinitionScrapedPerformerRef,
  ],
);
Query$ScrapeSingleImage _parserFn$Query$ScrapeSingleImage(
  Map<String, dynamic> data,
) => Query$ScrapeSingleImage.fromJson(data);
typedef OnQueryComplete$Query$ScrapeSingleImage = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ScrapeSingleImage?,
);

class Options$Query$ScrapeSingleImage
    extends graphql.QueryOptions<Query$ScrapeSingleImage> {
  Options$Query$ScrapeSingleImage({
    String? operationName,
    required Variables$Query$ScrapeSingleImage variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeSingleImage? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ScrapeSingleImage? onComplete,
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
                 data == null ? null : _parserFn$Query$ScrapeSingleImage(data),
               ),
         onError: onError,
         document: documentNodeQueryScrapeSingleImage,
         parserFn: _parserFn$Query$ScrapeSingleImage,
       );

  final OnQueryComplete$Query$ScrapeSingleImage? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ScrapeSingleImage
    extends graphql.WatchQueryOptions<Query$ScrapeSingleImage> {
  WatchOptions$Query$ScrapeSingleImage({
    String? operationName,
    required Variables$Query$ScrapeSingleImage variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeSingleImage? typedOptimisticResult,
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
         document: documentNodeQueryScrapeSingleImage,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ScrapeSingleImage,
       );
}

class FetchMoreOptions$Query$ScrapeSingleImage
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ScrapeSingleImage({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$ScrapeSingleImage variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryScrapeSingleImage,
       );
}

extension ClientExtension$Query$ScrapeSingleImage on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ScrapeSingleImage>> query$ScrapeSingleImage(
    Options$Query$ScrapeSingleImage options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$ScrapeSingleImage> watchQuery$ScrapeSingleImage(
    WatchOptions$Query$ScrapeSingleImage options,
  ) => this.watchQuery(options);

  void writeQuery$ScrapeSingleImage({
    required Query$ScrapeSingleImage data,
    required Variables$Query$ScrapeSingleImage variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryScrapeSingleImage,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ScrapeSingleImage? readQuery$ScrapeSingleImage({
    required Variables$Query$ScrapeSingleImage variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryScrapeSingleImage,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ScrapeSingleImage.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ScrapeSingleImage>
useQuery$ScrapeSingleImage(Options$Query$ScrapeSingleImage options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$ScrapeSingleImage>
useWatchQuery$ScrapeSingleImage(WatchOptions$Query$ScrapeSingleImage options) =>
    graphql_flutter.useWatchQuery(options);

class Query$ScrapeSingleImage$Widget
    extends graphql_flutter.Query<Query$ScrapeSingleImage> {
  Query$ScrapeSingleImage$Widget({
    widgets.Key? key,
    required Options$Query$ScrapeSingleImage options,
    required graphql_flutter.QueryBuilder<Query$ScrapeSingleImage> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$ScrapeSceneFromUrl {
  factory Variables$Query$ScrapeSceneFromUrl({required String url}) =>
      Variables$Query$ScrapeSceneFromUrl._({r'url': url});

  Variables$Query$ScrapeSceneFromUrl._(this._$data);

  factory Variables$Query$ScrapeSceneFromUrl.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$url = data['url'];
    result$data['url'] = (l$url as String);
    return Variables$Query$ScrapeSceneFromUrl._(result$data);
  }

  Map<String, dynamic> _$data;

  String get url => (_$data['url'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$url = url;
    result$data['url'] = l$url;
    return result$data;
  }

  CopyWith$Variables$Query$ScrapeSceneFromUrl<
    Variables$Query$ScrapeSceneFromUrl
  >
  get copyWith => CopyWith$Variables$Query$ScrapeSceneFromUrl(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ScrapeSceneFromUrl ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$url = url;
    final lOther$url = other.url;
    if (l$url != lOther$url) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$url = url;
    return Object.hashAll([l$url]);
  }
}

abstract class CopyWith$Variables$Query$ScrapeSceneFromUrl<TRes> {
  factory CopyWith$Variables$Query$ScrapeSceneFromUrl(
    Variables$Query$ScrapeSceneFromUrl instance,
    TRes Function(Variables$Query$ScrapeSceneFromUrl) then,
  ) = _CopyWithImpl$Variables$Query$ScrapeSceneFromUrl;

  factory CopyWith$Variables$Query$ScrapeSceneFromUrl.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ScrapeSceneFromUrl;

  TRes call({String? url});
}

class _CopyWithImpl$Variables$Query$ScrapeSceneFromUrl<TRes>
    implements CopyWith$Variables$Query$ScrapeSceneFromUrl<TRes> {
  _CopyWithImpl$Variables$Query$ScrapeSceneFromUrl(this._instance, this._then);

  final Variables$Query$ScrapeSceneFromUrl _instance;

  final TRes Function(Variables$Query$ScrapeSceneFromUrl) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? url = _undefined}) => _then(
    Variables$Query$ScrapeSceneFromUrl._({
      ..._instance._$data,
      if (url != _undefined && url != null) 'url': (url as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ScrapeSceneFromUrl<TRes>
    implements CopyWith$Variables$Query$ScrapeSceneFromUrl<TRes> {
  _CopyWithStubImpl$Variables$Query$ScrapeSceneFromUrl(this._res);

  TRes _res;

  call({String? url}) => _res;
}

class Query$ScrapeSceneFromUrl {
  Query$ScrapeSceneFromUrl({this.scrapeSceneURL, this.$__typename = 'Query'});

  factory Query$ScrapeSceneFromUrl.fromJson(Map<String, dynamic> json) {
    final l$scrapeSceneURL = json['scrapeSceneURL'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeSceneFromUrl(
      scrapeSceneURL: l$scrapeSceneURL == null
          ? null
          : Fragment$ScrapedSceneData.fromJson(
              (l$scrapeSceneURL as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$ScrapedSceneData? scrapeSceneURL;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scrapeSceneURL = scrapeSceneURL;
    _resultData['scrapeSceneURL'] = l$scrapeSceneURL?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scrapeSceneURL = scrapeSceneURL;
    final l$$__typename = $__typename;
    return Object.hashAll([l$scrapeSceneURL, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeSceneFromUrl ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scrapeSceneURL = scrapeSceneURL;
    final lOther$scrapeSceneURL = other.scrapeSceneURL;
    if (l$scrapeSceneURL != lOther$scrapeSceneURL) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$ScrapeSceneFromUrl
    on Query$ScrapeSceneFromUrl {
  CopyWith$Query$ScrapeSceneFromUrl<Query$ScrapeSceneFromUrl> get copyWith =>
      CopyWith$Query$ScrapeSceneFromUrl(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeSceneFromUrl<TRes> {
  factory CopyWith$Query$ScrapeSceneFromUrl(
    Query$ScrapeSceneFromUrl instance,
    TRes Function(Query$ScrapeSceneFromUrl) then,
  ) = _CopyWithImpl$Query$ScrapeSceneFromUrl;

  factory CopyWith$Query$ScrapeSceneFromUrl.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeSceneFromUrl;

  TRes call({Fragment$ScrapedSceneData? scrapeSceneURL, String? $__typename});
  CopyWith$Fragment$ScrapedSceneData<TRes> get scrapeSceneURL;
}

class _CopyWithImpl$Query$ScrapeSceneFromUrl<TRes>
    implements CopyWith$Query$ScrapeSceneFromUrl<TRes> {
  _CopyWithImpl$Query$ScrapeSceneFromUrl(this._instance, this._then);

  final Query$ScrapeSceneFromUrl _instance;

  final TRes Function(Query$ScrapeSceneFromUrl) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scrapeSceneURL = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeSceneFromUrl(
      scrapeSceneURL: scrapeSceneURL == _undefined
          ? _instance.scrapeSceneURL
          : (scrapeSceneURL as Fragment$ScrapedSceneData?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ScrapedSceneData<TRes> get scrapeSceneURL {
    final local$scrapeSceneURL = _instance.scrapeSceneURL;
    return local$scrapeSceneURL == null
        ? CopyWith$Fragment$ScrapedSceneData.stub(_then(_instance))
        : CopyWith$Fragment$ScrapedSceneData(
            local$scrapeSceneURL,
            (e) => call(scrapeSceneURL: e),
          );
  }
}

class _CopyWithStubImpl$Query$ScrapeSceneFromUrl<TRes>
    implements CopyWith$Query$ScrapeSceneFromUrl<TRes> {
  _CopyWithStubImpl$Query$ScrapeSceneFromUrl(this._res);

  TRes _res;

  call({Fragment$ScrapedSceneData? scrapeSceneURL, String? $__typename}) =>
      _res;

  CopyWith$Fragment$ScrapedSceneData<TRes> get scrapeSceneURL =>
      CopyWith$Fragment$ScrapedSceneData.stub(_res);
}

const documentNodeQueryScrapeSceneFromUrl = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ScrapeSceneFromUrl'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'url')),
          type: NamedTypeNode(name: NameNode(value: 'String'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'scrapeSceneURL'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'url'),
                value: VariableNode(name: NameNode(value: 'url')),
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
Query$ScrapeSceneFromUrl _parserFn$Query$ScrapeSceneFromUrl(
  Map<String, dynamic> data,
) => Query$ScrapeSceneFromUrl.fromJson(data);
typedef OnQueryComplete$Query$ScrapeSceneFromUrl = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ScrapeSceneFromUrl?,
);

class Options$Query$ScrapeSceneFromUrl
    extends graphql.QueryOptions<Query$ScrapeSceneFromUrl> {
  Options$Query$ScrapeSceneFromUrl({
    String? operationName,
    required Variables$Query$ScrapeSceneFromUrl variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeSceneFromUrl? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ScrapeSceneFromUrl? onComplete,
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
                 data == null ? null : _parserFn$Query$ScrapeSceneFromUrl(data),
               ),
         onError: onError,
         document: documentNodeQueryScrapeSceneFromUrl,
         parserFn: _parserFn$Query$ScrapeSceneFromUrl,
       );

  final OnQueryComplete$Query$ScrapeSceneFromUrl? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ScrapeSceneFromUrl
    extends graphql.WatchQueryOptions<Query$ScrapeSceneFromUrl> {
  WatchOptions$Query$ScrapeSceneFromUrl({
    String? operationName,
    required Variables$Query$ScrapeSceneFromUrl variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeSceneFromUrl? typedOptimisticResult,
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
         document: documentNodeQueryScrapeSceneFromUrl,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ScrapeSceneFromUrl,
       );
}

class FetchMoreOptions$Query$ScrapeSceneFromUrl
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ScrapeSceneFromUrl({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$ScrapeSceneFromUrl variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryScrapeSceneFromUrl,
       );
}

extension ClientExtension$Query$ScrapeSceneFromUrl on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ScrapeSceneFromUrl>>
  query$ScrapeSceneFromUrl(Options$Query$ScrapeSceneFromUrl options) async =>
      await this.query(options);

  graphql.ObservableQuery<Query$ScrapeSceneFromUrl>
  watchQuery$ScrapeSceneFromUrl(
    WatchOptions$Query$ScrapeSceneFromUrl options,
  ) => this.watchQuery(options);

  void writeQuery$ScrapeSceneFromUrl({
    required Query$ScrapeSceneFromUrl data,
    required Variables$Query$ScrapeSceneFromUrl variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryScrapeSceneFromUrl,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ScrapeSceneFromUrl? readQuery$ScrapeSceneFromUrl({
    required Variables$Query$ScrapeSceneFromUrl variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryScrapeSceneFromUrl,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ScrapeSceneFromUrl.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ScrapeSceneFromUrl>
useQuery$ScrapeSceneFromUrl(Options$Query$ScrapeSceneFromUrl options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$ScrapeSceneFromUrl>
useWatchQuery$ScrapeSceneFromUrl(
  WatchOptions$Query$ScrapeSceneFromUrl options,
) => graphql_flutter.useWatchQuery(options);

class Query$ScrapeSceneFromUrl$Widget
    extends graphql_flutter.Query<Query$ScrapeSceneFromUrl> {
  Query$ScrapeSceneFromUrl$Widget({
    widgets.Key? key,
    required Options$Query$ScrapeSceneFromUrl options,
    required graphql_flutter.QueryBuilder<Query$ScrapeSceneFromUrl> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$ScrapePerformerFromUrl {
  factory Variables$Query$ScrapePerformerFromUrl({required String url}) =>
      Variables$Query$ScrapePerformerFromUrl._({r'url': url});

  Variables$Query$ScrapePerformerFromUrl._(this._$data);

  factory Variables$Query$ScrapePerformerFromUrl.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$url = data['url'];
    result$data['url'] = (l$url as String);
    return Variables$Query$ScrapePerformerFromUrl._(result$data);
  }

  Map<String, dynamic> _$data;

  String get url => (_$data['url'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$url = url;
    result$data['url'] = l$url;
    return result$data;
  }

  CopyWith$Variables$Query$ScrapePerformerFromUrl<
    Variables$Query$ScrapePerformerFromUrl
  >
  get copyWith =>
      CopyWith$Variables$Query$ScrapePerformerFromUrl(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ScrapePerformerFromUrl ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$url = url;
    final lOther$url = other.url;
    if (l$url != lOther$url) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$url = url;
    return Object.hashAll([l$url]);
  }
}

abstract class CopyWith$Variables$Query$ScrapePerformerFromUrl<TRes> {
  factory CopyWith$Variables$Query$ScrapePerformerFromUrl(
    Variables$Query$ScrapePerformerFromUrl instance,
    TRes Function(Variables$Query$ScrapePerformerFromUrl) then,
  ) = _CopyWithImpl$Variables$Query$ScrapePerformerFromUrl;

  factory CopyWith$Variables$Query$ScrapePerformerFromUrl.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ScrapePerformerFromUrl;

  TRes call({String? url});
}

class _CopyWithImpl$Variables$Query$ScrapePerformerFromUrl<TRes>
    implements CopyWith$Variables$Query$ScrapePerformerFromUrl<TRes> {
  _CopyWithImpl$Variables$Query$ScrapePerformerFromUrl(
    this._instance,
    this._then,
  );

  final Variables$Query$ScrapePerformerFromUrl _instance;

  final TRes Function(Variables$Query$ScrapePerformerFromUrl) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? url = _undefined}) => _then(
    Variables$Query$ScrapePerformerFromUrl._({
      ..._instance._$data,
      if (url != _undefined && url != null) 'url': (url as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ScrapePerformerFromUrl<TRes>
    implements CopyWith$Variables$Query$ScrapePerformerFromUrl<TRes> {
  _CopyWithStubImpl$Variables$Query$ScrapePerformerFromUrl(this._res);

  TRes _res;

  call({String? url}) => _res;
}

class Query$ScrapePerformerFromUrl {
  Query$ScrapePerformerFromUrl({
    this.scrapePerformerURL,
    this.$__typename = 'Query',
  });

  factory Query$ScrapePerformerFromUrl.fromJson(Map<String, dynamic> json) {
    final l$scrapePerformerURL = json['scrapePerformerURL'];
    final l$$__typename = json['__typename'];
    return Query$ScrapePerformerFromUrl(
      scrapePerformerURL: l$scrapePerformerURL == null
          ? null
          : Fragment$ScrapedPerformerData.fromJson(
              (l$scrapePerformerURL as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$ScrapedPerformerData? scrapePerformerURL;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scrapePerformerURL = scrapePerformerURL;
    _resultData['scrapePerformerURL'] = l$scrapePerformerURL?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scrapePerformerURL = scrapePerformerURL;
    final l$$__typename = $__typename;
    return Object.hashAll([l$scrapePerformerURL, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapePerformerFromUrl ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scrapePerformerURL = scrapePerformerURL;
    final lOther$scrapePerformerURL = other.scrapePerformerURL;
    if (l$scrapePerformerURL != lOther$scrapePerformerURL) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$ScrapePerformerFromUrl
    on Query$ScrapePerformerFromUrl {
  CopyWith$Query$ScrapePerformerFromUrl<Query$ScrapePerformerFromUrl>
  get copyWith => CopyWith$Query$ScrapePerformerFromUrl(this, (i) => i);
}

abstract class CopyWith$Query$ScrapePerformerFromUrl<TRes> {
  factory CopyWith$Query$ScrapePerformerFromUrl(
    Query$ScrapePerformerFromUrl instance,
    TRes Function(Query$ScrapePerformerFromUrl) then,
  ) = _CopyWithImpl$Query$ScrapePerformerFromUrl;

  factory CopyWith$Query$ScrapePerformerFromUrl.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapePerformerFromUrl;

  TRes call({
    Fragment$ScrapedPerformerData? scrapePerformerURL,
    String? $__typename,
  });
  CopyWith$Fragment$ScrapedPerformerData<TRes> get scrapePerformerURL;
}

class _CopyWithImpl$Query$ScrapePerformerFromUrl<TRes>
    implements CopyWith$Query$ScrapePerformerFromUrl<TRes> {
  _CopyWithImpl$Query$ScrapePerformerFromUrl(this._instance, this._then);

  final Query$ScrapePerformerFromUrl _instance;

  final TRes Function(Query$ScrapePerformerFromUrl) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scrapePerformerURL = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapePerformerFromUrl(
      scrapePerformerURL: scrapePerformerURL == _undefined
          ? _instance.scrapePerformerURL
          : (scrapePerformerURL as Fragment$ScrapedPerformerData?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ScrapedPerformerData<TRes> get scrapePerformerURL {
    final local$scrapePerformerURL = _instance.scrapePerformerURL;
    return local$scrapePerformerURL == null
        ? CopyWith$Fragment$ScrapedPerformerData.stub(_then(_instance))
        : CopyWith$Fragment$ScrapedPerformerData(
            local$scrapePerformerURL,
            (e) => call(scrapePerformerURL: e),
          );
  }
}

class _CopyWithStubImpl$Query$ScrapePerformerFromUrl<TRes>
    implements CopyWith$Query$ScrapePerformerFromUrl<TRes> {
  _CopyWithStubImpl$Query$ScrapePerformerFromUrl(this._res);

  TRes _res;

  call({
    Fragment$ScrapedPerformerData? scrapePerformerURL,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$ScrapedPerformerData<TRes> get scrapePerformerURL =>
      CopyWith$Fragment$ScrapedPerformerData.stub(_res);
}

const documentNodeQueryScrapePerformerFromUrl = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ScrapePerformerFromUrl'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'url')),
          type: NamedTypeNode(name: NameNode(value: 'String'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'scrapePerformerURL'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'url'),
                value: VariableNode(name: NameNode(value: 'url')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'ScrapedPerformerData'),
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
    fragmentDefinitionScrapedPerformerData,
    fragmentDefinitionScrapedTagRef,
  ],
);
Query$ScrapePerformerFromUrl _parserFn$Query$ScrapePerformerFromUrl(
  Map<String, dynamic> data,
) => Query$ScrapePerformerFromUrl.fromJson(data);
typedef OnQueryComplete$Query$ScrapePerformerFromUrl = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ScrapePerformerFromUrl?,
);

class Options$Query$ScrapePerformerFromUrl
    extends graphql.QueryOptions<Query$ScrapePerformerFromUrl> {
  Options$Query$ScrapePerformerFromUrl({
    String? operationName,
    required Variables$Query$ScrapePerformerFromUrl variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapePerformerFromUrl? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ScrapePerformerFromUrl? onComplete,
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
                     : _parserFn$Query$ScrapePerformerFromUrl(data),
               ),
         onError: onError,
         document: documentNodeQueryScrapePerformerFromUrl,
         parserFn: _parserFn$Query$ScrapePerformerFromUrl,
       );

  final OnQueryComplete$Query$ScrapePerformerFromUrl? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ScrapePerformerFromUrl
    extends graphql.WatchQueryOptions<Query$ScrapePerformerFromUrl> {
  WatchOptions$Query$ScrapePerformerFromUrl({
    String? operationName,
    required Variables$Query$ScrapePerformerFromUrl variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapePerformerFromUrl? typedOptimisticResult,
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
         document: documentNodeQueryScrapePerformerFromUrl,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ScrapePerformerFromUrl,
       );
}

class FetchMoreOptions$Query$ScrapePerformerFromUrl
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ScrapePerformerFromUrl({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$ScrapePerformerFromUrl variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryScrapePerformerFromUrl,
       );
}

extension ClientExtension$Query$ScrapePerformerFromUrl
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ScrapePerformerFromUrl>>
  query$ScrapePerformerFromUrl(
    Options$Query$ScrapePerformerFromUrl options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$ScrapePerformerFromUrl>
  watchQuery$ScrapePerformerFromUrl(
    WatchOptions$Query$ScrapePerformerFromUrl options,
  ) => this.watchQuery(options);

  void writeQuery$ScrapePerformerFromUrl({
    required Query$ScrapePerformerFromUrl data,
    required Variables$Query$ScrapePerformerFromUrl variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryScrapePerformerFromUrl,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ScrapePerformerFromUrl? readQuery$ScrapePerformerFromUrl({
    required Variables$Query$ScrapePerformerFromUrl variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryScrapePerformerFromUrl,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null
        ? null
        : Query$ScrapePerformerFromUrl.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ScrapePerformerFromUrl>
useQuery$ScrapePerformerFromUrl(Options$Query$ScrapePerformerFromUrl options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$ScrapePerformerFromUrl>
useWatchQuery$ScrapePerformerFromUrl(
  WatchOptions$Query$ScrapePerformerFromUrl options,
) => graphql_flutter.useWatchQuery(options);

class Query$ScrapePerformerFromUrl$Widget
    extends graphql_flutter.Query<Query$ScrapePerformerFromUrl> {
  Query$ScrapePerformerFromUrl$Widget({
    widgets.Key? key,
    required Options$Query$ScrapePerformerFromUrl options,
    required graphql_flutter.QueryBuilder<Query$ScrapePerformerFromUrl> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$ScrapeGalleryFromUrl {
  factory Variables$Query$ScrapeGalleryFromUrl({required String url}) =>
      Variables$Query$ScrapeGalleryFromUrl._({r'url': url});

  Variables$Query$ScrapeGalleryFromUrl._(this._$data);

  factory Variables$Query$ScrapeGalleryFromUrl.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$url = data['url'];
    result$data['url'] = (l$url as String);
    return Variables$Query$ScrapeGalleryFromUrl._(result$data);
  }

  Map<String, dynamic> _$data;

  String get url => (_$data['url'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$url = url;
    result$data['url'] = l$url;
    return result$data;
  }

  CopyWith$Variables$Query$ScrapeGalleryFromUrl<
    Variables$Query$ScrapeGalleryFromUrl
  >
  get copyWith => CopyWith$Variables$Query$ScrapeGalleryFromUrl(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ScrapeGalleryFromUrl ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$url = url;
    final lOther$url = other.url;
    if (l$url != lOther$url) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$url = url;
    return Object.hashAll([l$url]);
  }
}

abstract class CopyWith$Variables$Query$ScrapeGalleryFromUrl<TRes> {
  factory CopyWith$Variables$Query$ScrapeGalleryFromUrl(
    Variables$Query$ScrapeGalleryFromUrl instance,
    TRes Function(Variables$Query$ScrapeGalleryFromUrl) then,
  ) = _CopyWithImpl$Variables$Query$ScrapeGalleryFromUrl;

  factory CopyWith$Variables$Query$ScrapeGalleryFromUrl.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ScrapeGalleryFromUrl;

  TRes call({String? url});
}

class _CopyWithImpl$Variables$Query$ScrapeGalleryFromUrl<TRes>
    implements CopyWith$Variables$Query$ScrapeGalleryFromUrl<TRes> {
  _CopyWithImpl$Variables$Query$ScrapeGalleryFromUrl(
    this._instance,
    this._then,
  );

  final Variables$Query$ScrapeGalleryFromUrl _instance;

  final TRes Function(Variables$Query$ScrapeGalleryFromUrl) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? url = _undefined}) => _then(
    Variables$Query$ScrapeGalleryFromUrl._({
      ..._instance._$data,
      if (url != _undefined && url != null) 'url': (url as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ScrapeGalleryFromUrl<TRes>
    implements CopyWith$Variables$Query$ScrapeGalleryFromUrl<TRes> {
  _CopyWithStubImpl$Variables$Query$ScrapeGalleryFromUrl(this._res);

  TRes _res;

  call({String? url}) => _res;
}

class Query$ScrapeGalleryFromUrl {
  Query$ScrapeGalleryFromUrl({
    this.scrapeGalleryURL,
    this.$__typename = 'Query',
  });

  factory Query$ScrapeGalleryFromUrl.fromJson(Map<String, dynamic> json) {
    final l$scrapeGalleryURL = json['scrapeGalleryURL'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeGalleryFromUrl(
      scrapeGalleryURL: l$scrapeGalleryURL == null
          ? null
          : Fragment$ScrapedGalleryData.fromJson(
              (l$scrapeGalleryURL as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$ScrapedGalleryData? scrapeGalleryURL;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scrapeGalleryURL = scrapeGalleryURL;
    _resultData['scrapeGalleryURL'] = l$scrapeGalleryURL?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scrapeGalleryURL = scrapeGalleryURL;
    final l$$__typename = $__typename;
    return Object.hashAll([l$scrapeGalleryURL, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeGalleryFromUrl ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scrapeGalleryURL = scrapeGalleryURL;
    final lOther$scrapeGalleryURL = other.scrapeGalleryURL;
    if (l$scrapeGalleryURL != lOther$scrapeGalleryURL) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$ScrapeGalleryFromUrl
    on Query$ScrapeGalleryFromUrl {
  CopyWith$Query$ScrapeGalleryFromUrl<Query$ScrapeGalleryFromUrl>
  get copyWith => CopyWith$Query$ScrapeGalleryFromUrl(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeGalleryFromUrl<TRes> {
  factory CopyWith$Query$ScrapeGalleryFromUrl(
    Query$ScrapeGalleryFromUrl instance,
    TRes Function(Query$ScrapeGalleryFromUrl) then,
  ) = _CopyWithImpl$Query$ScrapeGalleryFromUrl;

  factory CopyWith$Query$ScrapeGalleryFromUrl.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeGalleryFromUrl;

  TRes call({
    Fragment$ScrapedGalleryData? scrapeGalleryURL,
    String? $__typename,
  });
  CopyWith$Fragment$ScrapedGalleryData<TRes> get scrapeGalleryURL;
}

class _CopyWithImpl$Query$ScrapeGalleryFromUrl<TRes>
    implements CopyWith$Query$ScrapeGalleryFromUrl<TRes> {
  _CopyWithImpl$Query$ScrapeGalleryFromUrl(this._instance, this._then);

  final Query$ScrapeGalleryFromUrl _instance;

  final TRes Function(Query$ScrapeGalleryFromUrl) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scrapeGalleryURL = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeGalleryFromUrl(
      scrapeGalleryURL: scrapeGalleryURL == _undefined
          ? _instance.scrapeGalleryURL
          : (scrapeGalleryURL as Fragment$ScrapedGalleryData?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ScrapedGalleryData<TRes> get scrapeGalleryURL {
    final local$scrapeGalleryURL = _instance.scrapeGalleryURL;
    return local$scrapeGalleryURL == null
        ? CopyWith$Fragment$ScrapedGalleryData.stub(_then(_instance))
        : CopyWith$Fragment$ScrapedGalleryData(
            local$scrapeGalleryURL,
            (e) => call(scrapeGalleryURL: e),
          );
  }
}

class _CopyWithStubImpl$Query$ScrapeGalleryFromUrl<TRes>
    implements CopyWith$Query$ScrapeGalleryFromUrl<TRes> {
  _CopyWithStubImpl$Query$ScrapeGalleryFromUrl(this._res);

  TRes _res;

  call({Fragment$ScrapedGalleryData? scrapeGalleryURL, String? $__typename}) =>
      _res;

  CopyWith$Fragment$ScrapedGalleryData<TRes> get scrapeGalleryURL =>
      CopyWith$Fragment$ScrapedGalleryData.stub(_res);
}

const documentNodeQueryScrapeGalleryFromUrl = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ScrapeGalleryFromUrl'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'url')),
          type: NamedTypeNode(name: NameNode(value: 'String'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'scrapeGalleryURL'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'url'),
                value: VariableNode(name: NameNode(value: 'url')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'ScrapedGalleryData'),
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
    fragmentDefinitionScrapedGalleryData,
    fragmentDefinitionScrapedStudioRef,
    fragmentDefinitionScrapedTagRef,
    fragmentDefinitionScrapedPerformerRef,
  ],
);
Query$ScrapeGalleryFromUrl _parserFn$Query$ScrapeGalleryFromUrl(
  Map<String, dynamic> data,
) => Query$ScrapeGalleryFromUrl.fromJson(data);
typedef OnQueryComplete$Query$ScrapeGalleryFromUrl = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ScrapeGalleryFromUrl?,
);

class Options$Query$ScrapeGalleryFromUrl
    extends graphql.QueryOptions<Query$ScrapeGalleryFromUrl> {
  Options$Query$ScrapeGalleryFromUrl({
    String? operationName,
    required Variables$Query$ScrapeGalleryFromUrl variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeGalleryFromUrl? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ScrapeGalleryFromUrl? onComplete,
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
                     : _parserFn$Query$ScrapeGalleryFromUrl(data),
               ),
         onError: onError,
         document: documentNodeQueryScrapeGalleryFromUrl,
         parserFn: _parserFn$Query$ScrapeGalleryFromUrl,
       );

  final OnQueryComplete$Query$ScrapeGalleryFromUrl? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ScrapeGalleryFromUrl
    extends graphql.WatchQueryOptions<Query$ScrapeGalleryFromUrl> {
  WatchOptions$Query$ScrapeGalleryFromUrl({
    String? operationName,
    required Variables$Query$ScrapeGalleryFromUrl variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeGalleryFromUrl? typedOptimisticResult,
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
         document: documentNodeQueryScrapeGalleryFromUrl,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ScrapeGalleryFromUrl,
       );
}

class FetchMoreOptions$Query$ScrapeGalleryFromUrl
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ScrapeGalleryFromUrl({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$ScrapeGalleryFromUrl variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryScrapeGalleryFromUrl,
       );
}

extension ClientExtension$Query$ScrapeGalleryFromUrl on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ScrapeGalleryFromUrl>>
  query$ScrapeGalleryFromUrl(
    Options$Query$ScrapeGalleryFromUrl options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$ScrapeGalleryFromUrl>
  watchQuery$ScrapeGalleryFromUrl(
    WatchOptions$Query$ScrapeGalleryFromUrl options,
  ) => this.watchQuery(options);

  void writeQuery$ScrapeGalleryFromUrl({
    required Query$ScrapeGalleryFromUrl data,
    required Variables$Query$ScrapeGalleryFromUrl variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryScrapeGalleryFromUrl,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ScrapeGalleryFromUrl? readQuery$ScrapeGalleryFromUrl({
    required Variables$Query$ScrapeGalleryFromUrl variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryScrapeGalleryFromUrl,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ScrapeGalleryFromUrl.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ScrapeGalleryFromUrl>
useQuery$ScrapeGalleryFromUrl(Options$Query$ScrapeGalleryFromUrl options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$ScrapeGalleryFromUrl>
useWatchQuery$ScrapeGalleryFromUrl(
  WatchOptions$Query$ScrapeGalleryFromUrl options,
) => graphql_flutter.useWatchQuery(options);

class Query$ScrapeGalleryFromUrl$Widget
    extends graphql_flutter.Query<Query$ScrapeGalleryFromUrl> {
  Query$ScrapeGalleryFromUrl$Widget({
    widgets.Key? key,
    required Options$Query$ScrapeGalleryFromUrl options,
    required graphql_flutter.QueryBuilder<Query$ScrapeGalleryFromUrl> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$ScrapeImageFromUrl {
  factory Variables$Query$ScrapeImageFromUrl({required String url}) =>
      Variables$Query$ScrapeImageFromUrl._({r'url': url});

  Variables$Query$ScrapeImageFromUrl._(this._$data);

  factory Variables$Query$ScrapeImageFromUrl.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$url = data['url'];
    result$data['url'] = (l$url as String);
    return Variables$Query$ScrapeImageFromUrl._(result$data);
  }

  Map<String, dynamic> _$data;

  String get url => (_$data['url'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$url = url;
    result$data['url'] = l$url;
    return result$data;
  }

  CopyWith$Variables$Query$ScrapeImageFromUrl<
    Variables$Query$ScrapeImageFromUrl
  >
  get copyWith => CopyWith$Variables$Query$ScrapeImageFromUrl(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ScrapeImageFromUrl ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$url = url;
    final lOther$url = other.url;
    if (l$url != lOther$url) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$url = url;
    return Object.hashAll([l$url]);
  }
}

abstract class CopyWith$Variables$Query$ScrapeImageFromUrl<TRes> {
  factory CopyWith$Variables$Query$ScrapeImageFromUrl(
    Variables$Query$ScrapeImageFromUrl instance,
    TRes Function(Variables$Query$ScrapeImageFromUrl) then,
  ) = _CopyWithImpl$Variables$Query$ScrapeImageFromUrl;

  factory CopyWith$Variables$Query$ScrapeImageFromUrl.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ScrapeImageFromUrl;

  TRes call({String? url});
}

class _CopyWithImpl$Variables$Query$ScrapeImageFromUrl<TRes>
    implements CopyWith$Variables$Query$ScrapeImageFromUrl<TRes> {
  _CopyWithImpl$Variables$Query$ScrapeImageFromUrl(this._instance, this._then);

  final Variables$Query$ScrapeImageFromUrl _instance;

  final TRes Function(Variables$Query$ScrapeImageFromUrl) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? url = _undefined}) => _then(
    Variables$Query$ScrapeImageFromUrl._({
      ..._instance._$data,
      if (url != _undefined && url != null) 'url': (url as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ScrapeImageFromUrl<TRes>
    implements CopyWith$Variables$Query$ScrapeImageFromUrl<TRes> {
  _CopyWithStubImpl$Variables$Query$ScrapeImageFromUrl(this._res);

  TRes _res;

  call({String? url}) => _res;
}

class Query$ScrapeImageFromUrl {
  Query$ScrapeImageFromUrl({this.scrapeImageURL, this.$__typename = 'Query'});

  factory Query$ScrapeImageFromUrl.fromJson(Map<String, dynamic> json) {
    final l$scrapeImageURL = json['scrapeImageURL'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeImageFromUrl(
      scrapeImageURL: l$scrapeImageURL == null
          ? null
          : Fragment$ScrapedImageData.fromJson(
              (l$scrapeImageURL as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$ScrapedImageData? scrapeImageURL;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scrapeImageURL = scrapeImageURL;
    _resultData['scrapeImageURL'] = l$scrapeImageURL?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scrapeImageURL = scrapeImageURL;
    final l$$__typename = $__typename;
    return Object.hashAll([l$scrapeImageURL, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeImageFromUrl ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scrapeImageURL = scrapeImageURL;
    final lOther$scrapeImageURL = other.scrapeImageURL;
    if (l$scrapeImageURL != lOther$scrapeImageURL) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$ScrapeImageFromUrl
    on Query$ScrapeImageFromUrl {
  CopyWith$Query$ScrapeImageFromUrl<Query$ScrapeImageFromUrl> get copyWith =>
      CopyWith$Query$ScrapeImageFromUrl(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeImageFromUrl<TRes> {
  factory CopyWith$Query$ScrapeImageFromUrl(
    Query$ScrapeImageFromUrl instance,
    TRes Function(Query$ScrapeImageFromUrl) then,
  ) = _CopyWithImpl$Query$ScrapeImageFromUrl;

  factory CopyWith$Query$ScrapeImageFromUrl.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeImageFromUrl;

  TRes call({Fragment$ScrapedImageData? scrapeImageURL, String? $__typename});
  CopyWith$Fragment$ScrapedImageData<TRes> get scrapeImageURL;
}

class _CopyWithImpl$Query$ScrapeImageFromUrl<TRes>
    implements CopyWith$Query$ScrapeImageFromUrl<TRes> {
  _CopyWithImpl$Query$ScrapeImageFromUrl(this._instance, this._then);

  final Query$ScrapeImageFromUrl _instance;

  final TRes Function(Query$ScrapeImageFromUrl) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scrapeImageURL = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeImageFromUrl(
      scrapeImageURL: scrapeImageURL == _undefined
          ? _instance.scrapeImageURL
          : (scrapeImageURL as Fragment$ScrapedImageData?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ScrapedImageData<TRes> get scrapeImageURL {
    final local$scrapeImageURL = _instance.scrapeImageURL;
    return local$scrapeImageURL == null
        ? CopyWith$Fragment$ScrapedImageData.stub(_then(_instance))
        : CopyWith$Fragment$ScrapedImageData(
            local$scrapeImageURL,
            (e) => call(scrapeImageURL: e),
          );
  }
}

class _CopyWithStubImpl$Query$ScrapeImageFromUrl<TRes>
    implements CopyWith$Query$ScrapeImageFromUrl<TRes> {
  _CopyWithStubImpl$Query$ScrapeImageFromUrl(this._res);

  TRes _res;

  call({Fragment$ScrapedImageData? scrapeImageURL, String? $__typename}) =>
      _res;

  CopyWith$Fragment$ScrapedImageData<TRes> get scrapeImageURL =>
      CopyWith$Fragment$ScrapedImageData.stub(_res);
}

const documentNodeQueryScrapeImageFromUrl = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ScrapeImageFromUrl'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'url')),
          type: NamedTypeNode(name: NameNode(value: 'String'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'scrapeImageURL'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'url'),
                value: VariableNode(name: NameNode(value: 'url')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'ScrapedImageData'),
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
    fragmentDefinitionScrapedImageData,
    fragmentDefinitionScrapedStudioRef,
    fragmentDefinitionScrapedTagRef,
    fragmentDefinitionScrapedPerformerRef,
  ],
);
Query$ScrapeImageFromUrl _parserFn$Query$ScrapeImageFromUrl(
  Map<String, dynamic> data,
) => Query$ScrapeImageFromUrl.fromJson(data);
typedef OnQueryComplete$Query$ScrapeImageFromUrl = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ScrapeImageFromUrl?,
);

class Options$Query$ScrapeImageFromUrl
    extends graphql.QueryOptions<Query$ScrapeImageFromUrl> {
  Options$Query$ScrapeImageFromUrl({
    String? operationName,
    required Variables$Query$ScrapeImageFromUrl variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeImageFromUrl? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ScrapeImageFromUrl? onComplete,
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
                 data == null ? null : _parserFn$Query$ScrapeImageFromUrl(data),
               ),
         onError: onError,
         document: documentNodeQueryScrapeImageFromUrl,
         parserFn: _parserFn$Query$ScrapeImageFromUrl,
       );

  final OnQueryComplete$Query$ScrapeImageFromUrl? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ScrapeImageFromUrl
    extends graphql.WatchQueryOptions<Query$ScrapeImageFromUrl> {
  WatchOptions$Query$ScrapeImageFromUrl({
    String? operationName,
    required Variables$Query$ScrapeImageFromUrl variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeImageFromUrl? typedOptimisticResult,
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
         document: documentNodeQueryScrapeImageFromUrl,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ScrapeImageFromUrl,
       );
}

class FetchMoreOptions$Query$ScrapeImageFromUrl
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ScrapeImageFromUrl({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$ScrapeImageFromUrl variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryScrapeImageFromUrl,
       );
}

extension ClientExtension$Query$ScrapeImageFromUrl on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ScrapeImageFromUrl>>
  query$ScrapeImageFromUrl(Options$Query$ScrapeImageFromUrl options) async =>
      await this.query(options);

  graphql.ObservableQuery<Query$ScrapeImageFromUrl>
  watchQuery$ScrapeImageFromUrl(
    WatchOptions$Query$ScrapeImageFromUrl options,
  ) => this.watchQuery(options);

  void writeQuery$ScrapeImageFromUrl({
    required Query$ScrapeImageFromUrl data,
    required Variables$Query$ScrapeImageFromUrl variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryScrapeImageFromUrl,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ScrapeImageFromUrl? readQuery$ScrapeImageFromUrl({
    required Variables$Query$ScrapeImageFromUrl variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryScrapeImageFromUrl,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ScrapeImageFromUrl.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ScrapeImageFromUrl>
useQuery$ScrapeImageFromUrl(Options$Query$ScrapeImageFromUrl options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$ScrapeImageFromUrl>
useWatchQuery$ScrapeImageFromUrl(
  WatchOptions$Query$ScrapeImageFromUrl options,
) => graphql_flutter.useWatchQuery(options);

class Query$ScrapeImageFromUrl$Widget
    extends graphql_flutter.Query<Query$ScrapeImageFromUrl> {
  Query$ScrapeImageFromUrl$Widget({
    widgets.Key? key,
    required Options$Query$ScrapeImageFromUrl options,
    required graphql_flutter.QueryBuilder<Query$ScrapeImageFromUrl> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Query$ScrapeGroupFromUrl {
  factory Variables$Query$ScrapeGroupFromUrl({required String url}) =>
      Variables$Query$ScrapeGroupFromUrl._({r'url': url});

  Variables$Query$ScrapeGroupFromUrl._(this._$data);

  factory Variables$Query$ScrapeGroupFromUrl.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$url = data['url'];
    result$data['url'] = (l$url as String);
    return Variables$Query$ScrapeGroupFromUrl._(result$data);
  }

  Map<String, dynamic> _$data;

  String get url => (_$data['url'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$url = url;
    result$data['url'] = l$url;
    return result$data;
  }

  CopyWith$Variables$Query$ScrapeGroupFromUrl<
    Variables$Query$ScrapeGroupFromUrl
  >
  get copyWith => CopyWith$Variables$Query$ScrapeGroupFromUrl(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ScrapeGroupFromUrl ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$url = url;
    final lOther$url = other.url;
    if (l$url != lOther$url) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$url = url;
    return Object.hashAll([l$url]);
  }
}

abstract class CopyWith$Variables$Query$ScrapeGroupFromUrl<TRes> {
  factory CopyWith$Variables$Query$ScrapeGroupFromUrl(
    Variables$Query$ScrapeGroupFromUrl instance,
    TRes Function(Variables$Query$ScrapeGroupFromUrl) then,
  ) = _CopyWithImpl$Variables$Query$ScrapeGroupFromUrl;

  factory CopyWith$Variables$Query$ScrapeGroupFromUrl.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ScrapeGroupFromUrl;

  TRes call({String? url});
}

class _CopyWithImpl$Variables$Query$ScrapeGroupFromUrl<TRes>
    implements CopyWith$Variables$Query$ScrapeGroupFromUrl<TRes> {
  _CopyWithImpl$Variables$Query$ScrapeGroupFromUrl(this._instance, this._then);

  final Variables$Query$ScrapeGroupFromUrl _instance;

  final TRes Function(Variables$Query$ScrapeGroupFromUrl) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? url = _undefined}) => _then(
    Variables$Query$ScrapeGroupFromUrl._({
      ..._instance._$data,
      if (url != _undefined && url != null) 'url': (url as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ScrapeGroupFromUrl<TRes>
    implements CopyWith$Variables$Query$ScrapeGroupFromUrl<TRes> {
  _CopyWithStubImpl$Variables$Query$ScrapeGroupFromUrl(this._res);

  TRes _res;

  call({String? url}) => _res;
}

class Query$ScrapeGroupFromUrl {
  Query$ScrapeGroupFromUrl({this.scrapeGroupURL, this.$__typename = 'Query'});

  factory Query$ScrapeGroupFromUrl.fromJson(Map<String, dynamic> json) {
    final l$scrapeGroupURL = json['scrapeGroupURL'];
    final l$$__typename = json['__typename'];
    return Query$ScrapeGroupFromUrl(
      scrapeGroupURL: l$scrapeGroupURL == null
          ? null
          : Fragment$ScrapedGroupData.fromJson(
              (l$scrapeGroupURL as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$ScrapedGroupData? scrapeGroupURL;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scrapeGroupURL = scrapeGroupURL;
    _resultData['scrapeGroupURL'] = l$scrapeGroupURL?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scrapeGroupURL = scrapeGroupURL;
    final l$$__typename = $__typename;
    return Object.hashAll([l$scrapeGroupURL, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ScrapeGroupFromUrl ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scrapeGroupURL = scrapeGroupURL;
    final lOther$scrapeGroupURL = other.scrapeGroupURL;
    if (l$scrapeGroupURL != lOther$scrapeGroupURL) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$ScrapeGroupFromUrl
    on Query$ScrapeGroupFromUrl {
  CopyWith$Query$ScrapeGroupFromUrl<Query$ScrapeGroupFromUrl> get copyWith =>
      CopyWith$Query$ScrapeGroupFromUrl(this, (i) => i);
}

abstract class CopyWith$Query$ScrapeGroupFromUrl<TRes> {
  factory CopyWith$Query$ScrapeGroupFromUrl(
    Query$ScrapeGroupFromUrl instance,
    TRes Function(Query$ScrapeGroupFromUrl) then,
  ) = _CopyWithImpl$Query$ScrapeGroupFromUrl;

  factory CopyWith$Query$ScrapeGroupFromUrl.stub(TRes res) =
      _CopyWithStubImpl$Query$ScrapeGroupFromUrl;

  TRes call({Fragment$ScrapedGroupData? scrapeGroupURL, String? $__typename});
  CopyWith$Fragment$ScrapedGroupData<TRes> get scrapeGroupURL;
}

class _CopyWithImpl$Query$ScrapeGroupFromUrl<TRes>
    implements CopyWith$Query$ScrapeGroupFromUrl<TRes> {
  _CopyWithImpl$Query$ScrapeGroupFromUrl(this._instance, this._then);

  final Query$ScrapeGroupFromUrl _instance;

  final TRes Function(Query$ScrapeGroupFromUrl) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scrapeGroupURL = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ScrapeGroupFromUrl(
      scrapeGroupURL: scrapeGroupURL == _undefined
          ? _instance.scrapeGroupURL
          : (scrapeGroupURL as Fragment$ScrapedGroupData?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ScrapedGroupData<TRes> get scrapeGroupURL {
    final local$scrapeGroupURL = _instance.scrapeGroupURL;
    return local$scrapeGroupURL == null
        ? CopyWith$Fragment$ScrapedGroupData.stub(_then(_instance))
        : CopyWith$Fragment$ScrapedGroupData(
            local$scrapeGroupURL,
            (e) => call(scrapeGroupURL: e),
          );
  }
}

class _CopyWithStubImpl$Query$ScrapeGroupFromUrl<TRes>
    implements CopyWith$Query$ScrapeGroupFromUrl<TRes> {
  _CopyWithStubImpl$Query$ScrapeGroupFromUrl(this._res);

  TRes _res;

  call({Fragment$ScrapedGroupData? scrapeGroupURL, String? $__typename}) =>
      _res;

  CopyWith$Fragment$ScrapedGroupData<TRes> get scrapeGroupURL =>
      CopyWith$Fragment$ScrapedGroupData.stub(_res);
}

const documentNodeQueryScrapeGroupFromUrl = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ScrapeGroupFromUrl'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'url')),
          type: NamedTypeNode(name: NameNode(value: 'String'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'scrapeGroupURL'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'url'),
                value: VariableNode(name: NameNode(value: 'url')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'ScrapedGroupData'),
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
    fragmentDefinitionScrapedGroupData,
    fragmentDefinitionScrapedStudioRef,
    fragmentDefinitionScrapedTagRef,
  ],
);
Query$ScrapeGroupFromUrl _parserFn$Query$ScrapeGroupFromUrl(
  Map<String, dynamic> data,
) => Query$ScrapeGroupFromUrl.fromJson(data);
typedef OnQueryComplete$Query$ScrapeGroupFromUrl = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ScrapeGroupFromUrl?,
);

class Options$Query$ScrapeGroupFromUrl
    extends graphql.QueryOptions<Query$ScrapeGroupFromUrl> {
  Options$Query$ScrapeGroupFromUrl({
    String? operationName,
    required Variables$Query$ScrapeGroupFromUrl variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeGroupFromUrl? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ScrapeGroupFromUrl? onComplete,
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
                 data == null ? null : _parserFn$Query$ScrapeGroupFromUrl(data),
               ),
         onError: onError,
         document: documentNodeQueryScrapeGroupFromUrl,
         parserFn: _parserFn$Query$ScrapeGroupFromUrl,
       );

  final OnQueryComplete$Query$ScrapeGroupFromUrl? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ScrapeGroupFromUrl
    extends graphql.WatchQueryOptions<Query$ScrapeGroupFromUrl> {
  WatchOptions$Query$ScrapeGroupFromUrl({
    String? operationName,
    required Variables$Query$ScrapeGroupFromUrl variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ScrapeGroupFromUrl? typedOptimisticResult,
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
         document: documentNodeQueryScrapeGroupFromUrl,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ScrapeGroupFromUrl,
       );
}

class FetchMoreOptions$Query$ScrapeGroupFromUrl
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ScrapeGroupFromUrl({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$ScrapeGroupFromUrl variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryScrapeGroupFromUrl,
       );
}

extension ClientExtension$Query$ScrapeGroupFromUrl on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ScrapeGroupFromUrl>>
  query$ScrapeGroupFromUrl(Options$Query$ScrapeGroupFromUrl options) async =>
      await this.query(options);

  graphql.ObservableQuery<Query$ScrapeGroupFromUrl>
  watchQuery$ScrapeGroupFromUrl(
    WatchOptions$Query$ScrapeGroupFromUrl options,
  ) => this.watchQuery(options);

  void writeQuery$ScrapeGroupFromUrl({
    required Query$ScrapeGroupFromUrl data,
    required Variables$Query$ScrapeGroupFromUrl variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryScrapeGroupFromUrl,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ScrapeGroupFromUrl? readQuery$ScrapeGroupFromUrl({
    required Variables$Query$ScrapeGroupFromUrl variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryScrapeGroupFromUrl,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ScrapeGroupFromUrl.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ScrapeGroupFromUrl>
useQuery$ScrapeGroupFromUrl(Options$Query$ScrapeGroupFromUrl options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$ScrapeGroupFromUrl>
useWatchQuery$ScrapeGroupFromUrl(
  WatchOptions$Query$ScrapeGroupFromUrl options,
) => graphql_flutter.useWatchQuery(options);

class Query$ScrapeGroupFromUrl$Widget
    extends graphql_flutter.Query<Query$ScrapeGroupFromUrl> {
  Query$ScrapeGroupFromUrl$Widget({
    widgets.Key? key,
    required Options$Query$ScrapeGroupFromUrl options,
    required graphql_flutter.QueryBuilder<Query$ScrapeGroupFromUrl> builder,
  }) : super(key: key, options: options, builder: builder);
}
