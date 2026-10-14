import '../../schema/types/filters.graphql.dart';
import '../../schema/types/performer.graphql.dart';
import 'common.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$PerformerCard {
  Fragment$PerformerCard({
    required this.id,
    required this.name,
    this.disambiguation,
    this.gender,
    required this.favorite,
    this.rating100,
    this.birthdate,
    this.death_date,
    this.country,
    this.image_path,
    this.o_counter,
    required this.scene_count,
    required this.image_count,
    required this.gallery_count,
    required this.group_count,
    required this.performer_count,
    required this.created_at,
    required this.updated_at,
    required this.tags,
    this.$__typename = 'Performer',
  });

  factory Fragment$PerformerCard.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$disambiguation = json['disambiguation'];
    final l$gender = json['gender'];
    final l$favorite = json['favorite'];
    final l$rating100 = json['rating100'];
    final l$birthdate = json['birthdate'];
    final l$death_date = json['death_date'];
    final l$country = json['country'];
    final l$image_path = json['image_path'];
    final l$o_counter = json['o_counter'];
    final l$scene_count = json['scene_count'];
    final l$image_count = json['image_count'];
    final l$gallery_count = json['gallery_count'];
    final l$group_count = json['group_count'];
    final l$performer_count = json['performer_count'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Fragment$PerformerCard(
      id: (l$id as String),
      name: (l$name as String),
      disambiguation: (l$disambiguation as String?),
      gender: l$gender == null
          ? null
          : fromJson$Enum$GenderEnum((l$gender as String)),
      favorite: (l$favorite as bool),
      rating100: (l$rating100 as int?),
      birthdate: (l$birthdate as String?),
      death_date: (l$death_date as String?),
      country: (l$country as String?),
      image_path: (l$image_path as String?),
      o_counter: (l$o_counter as int?),
      scene_count: (l$scene_count as int),
      image_count: (l$image_count as int),
      gallery_count: (l$gallery_count as int),
      group_count: (l$group_count as int),
      performer_count: (l$performer_count as int),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Fragment$PerformerCard$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? disambiguation;

  final Enum$GenderEnum? gender;

  final bool favorite;

  final int? rating100;

  final String? birthdate;

  final String? death_date;

  final String? country;

  final String? image_path;

  final int? o_counter;

  final int scene_count;

  final int image_count;

  final int gallery_count;

  final int group_count;

  final int performer_count;

  final DateTime created_at;

  final DateTime updated_at;

  final List<Fragment$PerformerCard$tags> tags;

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
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$birthdate = birthdate;
    _resultData['birthdate'] = l$birthdate;
    final l$death_date = death_date;
    _resultData['death_date'] = l$death_date;
    final l$country = country;
    _resultData['country'] = l$country;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    final l$o_counter = o_counter;
    _resultData['o_counter'] = l$o_counter;
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$image_count = image_count;
    _resultData['image_count'] = l$image_count;
    final l$gallery_count = gallery_count;
    _resultData['gallery_count'] = l$gallery_count;
    final l$group_count = group_count;
    _resultData['group_count'] = l$group_count;
    final l$performer_count = performer_count;
    _resultData['performer_count'] = l$performer_count;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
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
    final l$rating100 = rating100;
    final l$birthdate = birthdate;
    final l$death_date = death_date;
    final l$country = country;
    final l$image_path = image_path;
    final l$o_counter = o_counter;
    final l$scene_count = scene_count;
    final l$image_count = image_count;
    final l$gallery_count = gallery_count;
    final l$group_count = group_count;
    final l$performer_count = performer_count;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$tags = tags;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$disambiguation,
      l$gender,
      l$favorite,
      l$rating100,
      l$birthdate,
      l$death_date,
      l$country,
      l$image_path,
      l$o_counter,
      l$scene_count,
      l$image_count,
      l$gallery_count,
      l$group_count,
      l$performer_count,
      l$created_at,
      l$updated_at,
      Object.hashAll(l$tags.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$PerformerCard || runtimeType != other.runtimeType) {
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
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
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
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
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
    final l$image_count = image_count;
    final lOther$image_count = other.image_count;
    if (l$image_count != lOther$image_count) {
      return false;
    }
    final l$gallery_count = gallery_count;
    final lOther$gallery_count = other.gallery_count;
    if (l$gallery_count != lOther$gallery_count) {
      return false;
    }
    final l$group_count = group_count;
    final lOther$group_count = other.group_count;
    if (l$group_count != lOther$group_count) {
      return false;
    }
    final l$performer_count = performer_count;
    final lOther$performer_count = other.performer_count;
    if (l$performer_count != lOther$performer_count) {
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

extension UtilityExtension$Fragment$PerformerCard on Fragment$PerformerCard {
  CopyWith$Fragment$PerformerCard<Fragment$PerformerCard> get copyWith =>
      CopyWith$Fragment$PerformerCard(this, (i) => i);
}

abstract class CopyWith$Fragment$PerformerCard<TRes> {
  factory CopyWith$Fragment$PerformerCard(
    Fragment$PerformerCard instance,
    TRes Function(Fragment$PerformerCard) then,
  ) = _CopyWithImpl$Fragment$PerformerCard;

  factory CopyWith$Fragment$PerformerCard.stub(TRes res) =
      _CopyWithStubImpl$Fragment$PerformerCard;

  TRes call({
    String? id,
    String? name,
    String? disambiguation,
    Enum$GenderEnum? gender,
    bool? favorite,
    int? rating100,
    String? birthdate,
    String? death_date,
    String? country,
    String? image_path,
    int? o_counter,
    int? scene_count,
    int? image_count,
    int? gallery_count,
    int? group_count,
    int? performer_count,
    DateTime? created_at,
    DateTime? updated_at,
    List<Fragment$PerformerCard$tags>? tags,
    String? $__typename,
  });
  TRes tags(
    Iterable<Fragment$PerformerCard$tags> Function(
      Iterable<
        CopyWith$Fragment$PerformerCard$tags<Fragment$PerformerCard$tags>
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Fragment$PerformerCard<TRes>
    implements CopyWith$Fragment$PerformerCard<TRes> {
  _CopyWithImpl$Fragment$PerformerCard(this._instance, this._then);

  final Fragment$PerformerCard _instance;

  final TRes Function(Fragment$PerformerCard) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? disambiguation = _undefined,
    Object? gender = _undefined,
    Object? favorite = _undefined,
    Object? rating100 = _undefined,
    Object? birthdate = _undefined,
    Object? death_date = _undefined,
    Object? country = _undefined,
    Object? image_path = _undefined,
    Object? o_counter = _undefined,
    Object? scene_count = _undefined,
    Object? image_count = _undefined,
    Object? gallery_count = _undefined,
    Object? group_count = _undefined,
    Object? performer_count = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? tags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$PerformerCard(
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
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      birthdate: birthdate == _undefined
          ? _instance.birthdate
          : (birthdate as String?),
      death_date: death_date == _undefined
          ? _instance.death_date
          : (death_date as String?),
      country: country == _undefined ? _instance.country : (country as String?),
      image_path: image_path == _undefined
          ? _instance.image_path
          : (image_path as String?),
      o_counter: o_counter == _undefined
          ? _instance.o_counter
          : (o_counter as int?),
      scene_count: scene_count == _undefined || scene_count == null
          ? _instance.scene_count
          : (scene_count as int),
      image_count: image_count == _undefined || image_count == null
          ? _instance.image_count
          : (image_count as int),
      gallery_count: gallery_count == _undefined || gallery_count == null
          ? _instance.gallery_count
          : (gallery_count as int),
      group_count: group_count == _undefined || group_count == null
          ? _instance.group_count
          : (group_count as int),
      performer_count: performer_count == _undefined || performer_count == null
          ? _instance.performer_count
          : (performer_count as int),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$PerformerCard$tags>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes tags(
    Iterable<Fragment$PerformerCard$tags> Function(
      Iterable<
        CopyWith$Fragment$PerformerCard$tags<Fragment$PerformerCard$tags>
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$PerformerCard$tags(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Fragment$PerformerCard<TRes>
    implements CopyWith$Fragment$PerformerCard<TRes> {
  _CopyWithStubImpl$Fragment$PerformerCard(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? disambiguation,
    Enum$GenderEnum? gender,
    bool? favorite,
    int? rating100,
    String? birthdate,
    String? death_date,
    String? country,
    String? image_path,
    int? o_counter,
    int? scene_count,
    int? image_count,
    int? gallery_count,
    int? group_count,
    int? performer_count,
    DateTime? created_at,
    DateTime? updated_at,
    List<Fragment$PerformerCard$tags>? tags,
    String? $__typename,
  }) => _res;

  tags(_fn) => _res;
}

const fragmentDefinitionPerformerCard = FragmentDefinitionNode(
  name: NameNode(value: 'PerformerCard'),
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
        name: NameNode(value: 'rating100'),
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
        name: NameNode(value: 'image_path'),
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
        name: NameNode(value: 'image_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'gallery_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'group_count'),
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
const documentNodeFragmentPerformerCard = DocumentNode(
  definitions: [fragmentDefinitionPerformerCard],
);

extension ClientExtension$Fragment$PerformerCard on graphql.GraphQLClient {
  void writeFragment$PerformerCard({
    required Fragment$PerformerCard data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'PerformerCard',
        document: documentNodeFragmentPerformerCard,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$PerformerCard? readFragment$PerformerCard({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'PerformerCard',
          document: documentNodeFragmentPerformerCard,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$PerformerCard.fromJson(result);
  }
}

class Fragment$PerformerCard$tags {
  Fragment$PerformerCard$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Fragment$PerformerCard$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment$PerformerCard$tags(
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
    if (other is! Fragment$PerformerCard$tags ||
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

extension UtilityExtension$Fragment$PerformerCard$tags
    on Fragment$PerformerCard$tags {
  CopyWith$Fragment$PerformerCard$tags<Fragment$PerformerCard$tags>
  get copyWith => CopyWith$Fragment$PerformerCard$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$PerformerCard$tags<TRes> {
  factory CopyWith$Fragment$PerformerCard$tags(
    Fragment$PerformerCard$tags instance,
    TRes Function(Fragment$PerformerCard$tags) then,
  ) = _CopyWithImpl$Fragment$PerformerCard$tags;

  factory CopyWith$Fragment$PerformerCard$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$PerformerCard$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Fragment$PerformerCard$tags<TRes>
    implements CopyWith$Fragment$PerformerCard$tags<TRes> {
  _CopyWithImpl$Fragment$PerformerCard$tags(this._instance, this._then);

  final Fragment$PerformerCard$tags _instance;

  final TRes Function(Fragment$PerformerCard$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$PerformerCard$tags(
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

class _CopyWithStubImpl$Fragment$PerformerCard$tags<TRes>
    implements CopyWith$Fragment$PerformerCard$tags<TRes> {
  _CopyWithStubImpl$Fragment$PerformerCard$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Fragment$PerformerDetail implements Fragment$PerformerCard {
  Fragment$PerformerDetail({
    required this.id,
    required this.name,
    this.disambiguation,
    this.gender,
    required this.favorite,
    this.rating100,
    this.birthdate,
    this.death_date,
    this.country,
    this.image_path,
    this.o_counter,
    required this.scene_count,
    required this.image_count,
    required this.gallery_count,
    required this.group_count,
    required this.performer_count,
    required this.created_at,
    required this.updated_at,
    required this.tags,
    this.$__typename = 'Performer',
    this.urls,
    required this.alias_list,
    this.ethnicity,
    this.eye_color,
    this.hair_color,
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
    this.details,
    required this.ignore_auto_tag,
    required this.groups,
    required this.stash_ids,
    required this.custom_fields,
  });

  factory Fragment$PerformerDetail.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$disambiguation = json['disambiguation'];
    final l$gender = json['gender'];
    final l$favorite = json['favorite'];
    final l$rating100 = json['rating100'];
    final l$birthdate = json['birthdate'];
    final l$death_date = json['death_date'];
    final l$country = json['country'];
    final l$image_path = json['image_path'];
    final l$o_counter = json['o_counter'];
    final l$scene_count = json['scene_count'];
    final l$image_count = json['image_count'];
    final l$gallery_count = json['gallery_count'];
    final l$group_count = json['group_count'];
    final l$performer_count = json['performer_count'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    final l$urls = json['urls'];
    final l$alias_list = json['alias_list'];
    final l$ethnicity = json['ethnicity'];
    final l$eye_color = json['eye_color'];
    final l$hair_color = json['hair_color'];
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
    final l$details = json['details'];
    final l$ignore_auto_tag = json['ignore_auto_tag'];
    final l$groups = json['groups'];
    final l$stash_ids = json['stash_ids'];
    final l$custom_fields = json['custom_fields'];
    return Fragment$PerformerDetail(
      id: (l$id as String),
      name: (l$name as String),
      disambiguation: (l$disambiguation as String?),
      gender: l$gender == null
          ? null
          : fromJson$Enum$GenderEnum((l$gender as String)),
      favorite: (l$favorite as bool),
      rating100: (l$rating100 as int?),
      birthdate: (l$birthdate as String?),
      death_date: (l$death_date as String?),
      country: (l$country as String?),
      image_path: (l$image_path as String?),
      o_counter: (l$o_counter as int?),
      scene_count: (l$scene_count as int),
      image_count: (l$image_count as int),
      gallery_count: (l$gallery_count as int),
      group_count: (l$group_count as int),
      performer_count: (l$performer_count as int),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Fragment$PerformerDetail$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
      urls: (l$urls as List<dynamic>?)?.map((e) => (e as String)).toList(),
      alias_list: (l$alias_list as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      ethnicity: (l$ethnicity as String?),
      eye_color: (l$eye_color as String?),
      hair_color: (l$hair_color as String?),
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
      details: (l$details as String?),
      ignore_auto_tag: (l$ignore_auto_tag as bool),
      groups: (l$groups as List<dynamic>)
          .map((e) => Fragment$GroupRef.fromJson((e as Map<String, dynamic>)))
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

  final String name;

  final String? disambiguation;

  final Enum$GenderEnum? gender;

  final bool favorite;

  final int? rating100;

  final String? birthdate;

  final String? death_date;

  final String? country;

  final String? image_path;

  final int? o_counter;

  final int scene_count;

  final int image_count;

  final int gallery_count;

  final int group_count;

  final int performer_count;

  final DateTime created_at;

  final DateTime updated_at;

  final List<Fragment$PerformerDetail$tags> tags;

  final String $__typename;

  final List<String>? urls;

  final List<String> alias_list;

  final String? ethnicity;

  final String? eye_color;

  final String? hair_color;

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

  final String? details;

  final bool ignore_auto_tag;

  final List<Fragment$GroupRef> groups;

  final List<Fragment$StashIdFields> stash_ids;

  final Map<String, dynamic> custom_fields;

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
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$birthdate = birthdate;
    _resultData['birthdate'] = l$birthdate;
    final l$death_date = death_date;
    _resultData['death_date'] = l$death_date;
    final l$country = country;
    _resultData['country'] = l$country;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    final l$o_counter = o_counter;
    _resultData['o_counter'] = l$o_counter;
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$image_count = image_count;
    _resultData['image_count'] = l$image_count;
    final l$gallery_count = gallery_count;
    _resultData['gallery_count'] = l$gallery_count;
    final l$group_count = group_count;
    _resultData['group_count'] = l$group_count;
    final l$performer_count = performer_count;
    _resultData['performer_count'] = l$performer_count;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$urls = urls;
    _resultData['urls'] = l$urls?.map((e) => e).toList();
    final l$alias_list = alias_list;
    _resultData['alias_list'] = l$alias_list.map((e) => e).toList();
    final l$ethnicity = ethnicity;
    _resultData['ethnicity'] = l$ethnicity;
    final l$eye_color = eye_color;
    _resultData['eye_color'] = l$eye_color;
    final l$hair_color = hair_color;
    _resultData['hair_color'] = l$hair_color;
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
    final l$details = details;
    _resultData['details'] = l$details;
    final l$ignore_auto_tag = ignore_auto_tag;
    _resultData['ignore_auto_tag'] = l$ignore_auto_tag;
    final l$groups = groups;
    _resultData['groups'] = l$groups.map((e) => e.toJson()).toList();
    final l$stash_ids = stash_ids;
    _resultData['stash_ids'] = l$stash_ids.map((e) => e.toJson()).toList();
    final l$custom_fields = custom_fields;
    _resultData['custom_fields'] = mapToJson(l$custom_fields);
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$disambiguation = disambiguation;
    final l$gender = gender;
    final l$favorite = favorite;
    final l$rating100 = rating100;
    final l$birthdate = birthdate;
    final l$death_date = death_date;
    final l$country = country;
    final l$image_path = image_path;
    final l$o_counter = o_counter;
    final l$scene_count = scene_count;
    final l$image_count = image_count;
    final l$gallery_count = gallery_count;
    final l$group_count = group_count;
    final l$performer_count = performer_count;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$tags = tags;
    final l$$__typename = $__typename;
    final l$urls = urls;
    final l$alias_list = alias_list;
    final l$ethnicity = ethnicity;
    final l$eye_color = eye_color;
    final l$hair_color = hair_color;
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
    final l$details = details;
    final l$ignore_auto_tag = ignore_auto_tag;
    final l$groups = groups;
    final l$stash_ids = stash_ids;
    final l$custom_fields = custom_fields;
    return Object.hashAll([
      l$id,
      l$name,
      l$disambiguation,
      l$gender,
      l$favorite,
      l$rating100,
      l$birthdate,
      l$death_date,
      l$country,
      l$image_path,
      l$o_counter,
      l$scene_count,
      l$image_count,
      l$gallery_count,
      l$group_count,
      l$performer_count,
      l$created_at,
      l$updated_at,
      Object.hashAll(l$tags.map((v) => v)),
      l$$__typename,
      l$urls == null ? null : Object.hashAll(l$urls.map((v) => v)),
      Object.hashAll(l$alias_list.map((v) => v)),
      l$ethnicity,
      l$eye_color,
      l$hair_color,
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
      l$details,
      l$ignore_auto_tag,
      Object.hashAll(l$groups.map((v) => v)),
      Object.hashAll(l$stash_ids.map((v) => v)),
      l$custom_fields,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$PerformerDetail ||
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
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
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
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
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
    final l$image_count = image_count;
    final lOther$image_count = other.image_count;
    if (l$image_count != lOther$image_count) {
      return false;
    }
    final l$gallery_count = gallery_count;
    final lOther$gallery_count = other.gallery_count;
    if (l$gallery_count != lOther$gallery_count) {
      return false;
    }
    final l$group_count = group_count;
    final lOther$group_count = other.group_count;
    if (l$group_count != lOther$group_count) {
      return false;
    }
    final l$performer_count = performer_count;
    final lOther$performer_count = other.performer_count;
    if (l$performer_count != lOther$performer_count) {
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
    final l$ethnicity = ethnicity;
    final lOther$ethnicity = other.ethnicity;
    if (l$ethnicity != lOther$ethnicity) {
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
    final l$details = details;
    final lOther$details = other.details;
    if (l$details != lOther$details) {
      return false;
    }
    final l$ignore_auto_tag = ignore_auto_tag;
    final lOther$ignore_auto_tag = other.ignore_auto_tag;
    if (l$ignore_auto_tag != lOther$ignore_auto_tag) {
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

extension UtilityExtension$Fragment$PerformerDetail
    on Fragment$PerformerDetail {
  CopyWith$Fragment$PerformerDetail<Fragment$PerformerDetail> get copyWith =>
      CopyWith$Fragment$PerformerDetail(this, (i) => i);
}

abstract class CopyWith$Fragment$PerformerDetail<TRes> {
  factory CopyWith$Fragment$PerformerDetail(
    Fragment$PerformerDetail instance,
    TRes Function(Fragment$PerformerDetail) then,
  ) = _CopyWithImpl$Fragment$PerformerDetail;

  factory CopyWith$Fragment$PerformerDetail.stub(TRes res) =
      _CopyWithStubImpl$Fragment$PerformerDetail;

  TRes call({
    String? id,
    String? name,
    String? disambiguation,
    Enum$GenderEnum? gender,
    bool? favorite,
    int? rating100,
    String? birthdate,
    String? death_date,
    String? country,
    String? image_path,
    int? o_counter,
    int? scene_count,
    int? image_count,
    int? gallery_count,
    int? group_count,
    int? performer_count,
    DateTime? created_at,
    DateTime? updated_at,
    List<Fragment$PerformerDetail$tags>? tags,
    String? $__typename,
    List<String>? urls,
    List<String>? alias_list,
    String? ethnicity,
    String? eye_color,
    String? hair_color,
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
    String? details,
    bool? ignore_auto_tag,
    List<Fragment$GroupRef>? groups,
    List<Fragment$StashIdFields>? stash_ids,
    Map<String, dynamic>? custom_fields,
  });
  TRes tags(
    Iterable<Fragment$PerformerDetail$tags> Function(
      Iterable<
        CopyWith$Fragment$PerformerDetail$tags<Fragment$PerformerDetail$tags>
      >,
    )
    _fn,
  );
  TRes groups(
    Iterable<Fragment$GroupRef> Function(
      Iterable<CopyWith$Fragment$GroupRef<Fragment$GroupRef>>,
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

class _CopyWithImpl$Fragment$PerformerDetail<TRes>
    implements CopyWith$Fragment$PerformerDetail<TRes> {
  _CopyWithImpl$Fragment$PerformerDetail(this._instance, this._then);

  final Fragment$PerformerDetail _instance;

  final TRes Function(Fragment$PerformerDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? disambiguation = _undefined,
    Object? gender = _undefined,
    Object? favorite = _undefined,
    Object? rating100 = _undefined,
    Object? birthdate = _undefined,
    Object? death_date = _undefined,
    Object? country = _undefined,
    Object? image_path = _undefined,
    Object? o_counter = _undefined,
    Object? scene_count = _undefined,
    Object? image_count = _undefined,
    Object? gallery_count = _undefined,
    Object? group_count = _undefined,
    Object? performer_count = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? tags = _undefined,
    Object? $__typename = _undefined,
    Object? urls = _undefined,
    Object? alias_list = _undefined,
    Object? ethnicity = _undefined,
    Object? eye_color = _undefined,
    Object? hair_color = _undefined,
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
    Object? details = _undefined,
    Object? ignore_auto_tag = _undefined,
    Object? groups = _undefined,
    Object? stash_ids = _undefined,
    Object? custom_fields = _undefined,
  }) => _then(
    Fragment$PerformerDetail(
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
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      birthdate: birthdate == _undefined
          ? _instance.birthdate
          : (birthdate as String?),
      death_date: death_date == _undefined
          ? _instance.death_date
          : (death_date as String?),
      country: country == _undefined ? _instance.country : (country as String?),
      image_path: image_path == _undefined
          ? _instance.image_path
          : (image_path as String?),
      o_counter: o_counter == _undefined
          ? _instance.o_counter
          : (o_counter as int?),
      scene_count: scene_count == _undefined || scene_count == null
          ? _instance.scene_count
          : (scene_count as int),
      image_count: image_count == _undefined || image_count == null
          ? _instance.image_count
          : (image_count as int),
      gallery_count: gallery_count == _undefined || gallery_count == null
          ? _instance.gallery_count
          : (gallery_count as int),
      group_count: group_count == _undefined || group_count == null
          ? _instance.group_count
          : (group_count as int),
      performer_count: performer_count == _undefined || performer_count == null
          ? _instance.performer_count
          : (performer_count as int),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Fragment$PerformerDetail$tags>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      urls: urls == _undefined ? _instance.urls : (urls as List<String>?),
      alias_list: alias_list == _undefined || alias_list == null
          ? _instance.alias_list
          : (alias_list as List<String>),
      ethnicity: ethnicity == _undefined
          ? _instance.ethnicity
          : (ethnicity as String?),
      eye_color: eye_color == _undefined
          ? _instance.eye_color
          : (eye_color as String?),
      hair_color: hair_color == _undefined
          ? _instance.hair_color
          : (hair_color as String?),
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
      details: details == _undefined ? _instance.details : (details as String?),
      ignore_auto_tag: ignore_auto_tag == _undefined || ignore_auto_tag == null
          ? _instance.ignore_auto_tag
          : (ignore_auto_tag as bool),
      groups: groups == _undefined || groups == null
          ? _instance.groups
          : (groups as List<Fragment$GroupRef>),
      stash_ids: stash_ids == _undefined || stash_ids == null
          ? _instance.stash_ids
          : (stash_ids as List<Fragment$StashIdFields>),
      custom_fields: custom_fields == _undefined || custom_fields == null
          ? _instance.custom_fields
          : (custom_fields as Map<String, dynamic>),
    ),
  );

  TRes tags(
    Iterable<Fragment$PerformerDetail$tags> Function(
      Iterable<
        CopyWith$Fragment$PerformerDetail$tags<Fragment$PerformerDetail$tags>
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Fragment$PerformerDetail$tags(e, (i) => i),
      ),
    ).toList(),
  );

  TRes groups(
    Iterable<Fragment$GroupRef> Function(
      Iterable<CopyWith$Fragment$GroupRef<Fragment$GroupRef>>,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map((e) => CopyWith$Fragment$GroupRef(e, (i) => i)),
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

class _CopyWithStubImpl$Fragment$PerformerDetail<TRes>
    implements CopyWith$Fragment$PerformerDetail<TRes> {
  _CopyWithStubImpl$Fragment$PerformerDetail(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    String? disambiguation,
    Enum$GenderEnum? gender,
    bool? favorite,
    int? rating100,
    String? birthdate,
    String? death_date,
    String? country,
    String? image_path,
    int? o_counter,
    int? scene_count,
    int? image_count,
    int? gallery_count,
    int? group_count,
    int? performer_count,
    DateTime? created_at,
    DateTime? updated_at,
    List<Fragment$PerformerDetail$tags>? tags,
    String? $__typename,
    List<String>? urls,
    List<String>? alias_list,
    String? ethnicity,
    String? eye_color,
    String? hair_color,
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
    String? details,
    bool? ignore_auto_tag,
    List<Fragment$GroupRef>? groups,
    List<Fragment$StashIdFields>? stash_ids,
    Map<String, dynamic>? custom_fields,
  }) => _res;

  tags(_fn) => _res;

  groups(_fn) => _res;

  stash_ids(_fn) => _res;
}

const fragmentDefinitionPerformerDetail = FragmentDefinitionNode(
  name: NameNode(value: 'PerformerDetail'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Performer'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FragmentSpreadNode(
        name: NameNode(value: 'PerformerCard'),
        directives: [],
      ),
      FieldNode(
        name: NameNode(value: 'urls'),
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
        name: NameNode(value: 'ethnicity'),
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
        name: NameNode(value: 'details'),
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
        name: NameNode(value: 'groups'),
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
const documentNodeFragmentPerformerDetail = DocumentNode(
  definitions: [
    fragmentDefinitionPerformerDetail,
    fragmentDefinitionPerformerCard,
    fragmentDefinitionTagRef,
    fragmentDefinitionGroupRef,
    fragmentDefinitionStashIdFields,
  ],
);

extension ClientExtension$Fragment$PerformerDetail on graphql.GraphQLClient {
  void writeFragment$PerformerDetail({
    required Fragment$PerformerDetail data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'PerformerDetail',
        document: documentNodeFragmentPerformerDetail,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$PerformerDetail? readFragment$PerformerDetail({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'PerformerDetail',
          document: documentNodeFragmentPerformerDetail,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$PerformerDetail.fromJson(result);
  }
}

class Fragment$PerformerDetail$tags
    implements Fragment$PerformerCard$tags, Fragment$TagRef {
  Fragment$PerformerDetail$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
    this.image_path,
  });

  factory Fragment$PerformerDetail$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    final l$image_path = json['image_path'];
    return Fragment$PerformerDetail$tags(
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
    if (other is! Fragment$PerformerDetail$tags ||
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

extension UtilityExtension$Fragment$PerformerDetail$tags
    on Fragment$PerformerDetail$tags {
  CopyWith$Fragment$PerformerDetail$tags<Fragment$PerformerDetail$tags>
  get copyWith => CopyWith$Fragment$PerformerDetail$tags(this, (i) => i);
}

abstract class CopyWith$Fragment$PerformerDetail$tags<TRes> {
  factory CopyWith$Fragment$PerformerDetail$tags(
    Fragment$PerformerDetail$tags instance,
    TRes Function(Fragment$PerformerDetail$tags) then,
  ) = _CopyWithImpl$Fragment$PerformerDetail$tags;

  factory CopyWith$Fragment$PerformerDetail$tags.stub(TRes res) =
      _CopyWithStubImpl$Fragment$PerformerDetail$tags;

  TRes call({
    String? id,
    String? name,
    String? $__typename,
    String? image_path,
  });
}

class _CopyWithImpl$Fragment$PerformerDetail$tags<TRes>
    implements CopyWith$Fragment$PerformerDetail$tags<TRes> {
  _CopyWithImpl$Fragment$PerformerDetail$tags(this._instance, this._then);

  final Fragment$PerformerDetail$tags _instance;

  final TRes Function(Fragment$PerformerDetail$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
    Object? image_path = _undefined,
  }) => _then(
    Fragment$PerformerDetail$tags(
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

class _CopyWithStubImpl$Fragment$PerformerDetail$tags<TRes>
    implements CopyWith$Fragment$PerformerDetail$tags<TRes> {
  _CopyWithStubImpl$Fragment$PerformerDetail$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename, String? image_path}) =>
      _res;
}

class Variables$Query$FindPerformersCards {
  factory Variables$Query$FindPerformersCards({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
    List<String>? ids,
  }) => Variables$Query$FindPerformersCards._({
    if (filter != null) r'filter': filter,
    if (performer_filter != null) r'performer_filter': performer_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$FindPerformersCards._(this._$data);

  factory Variables$Query$FindPerformersCards.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('performer_filter')) {
      final l$performer_filter = data['performer_filter'];
      result$data['performer_filter'] = l$performer_filter == null
          ? null
          : Input$PerformerFilterType.fromJson(
              (l$performer_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$FindPerformersCards._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$PerformerFilterType? get performer_filter =>
      (_$data['performer_filter'] as Input$PerformerFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('performer_filter')) {
      final l$performer_filter = performer_filter;
      result$data['performer_filter'] = l$performer_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindPerformersCards<
    Variables$Query$FindPerformersCards
  >
  get copyWith => CopyWith$Variables$Query$FindPerformersCards(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindPerformersCards ||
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
    final l$performer_filter = performer_filter;
    final lOther$performer_filter = other.performer_filter;
    if (_$data.containsKey('performer_filter') !=
        other._$data.containsKey('performer_filter')) {
      return false;
    }
    if (l$performer_filter != lOther$performer_filter) {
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
    final l$performer_filter = performer_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('performer_filter') ? l$performer_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindPerformersCards<TRes> {
  factory CopyWith$Variables$Query$FindPerformersCards(
    Variables$Query$FindPerformersCards instance,
    TRes Function(Variables$Query$FindPerformersCards) then,
  ) = _CopyWithImpl$Variables$Query$FindPerformersCards;

  factory CopyWith$Variables$Query$FindPerformersCards.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindPerformersCards;

  TRes call({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$FindPerformersCards<TRes>
    implements CopyWith$Variables$Query$FindPerformersCards<TRes> {
  _CopyWithImpl$Variables$Query$FindPerformersCards(this._instance, this._then);

  final Variables$Query$FindPerformersCards _instance;

  final TRes Function(Variables$Query$FindPerformersCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? performer_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$FindPerformersCards._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (performer_filter != _undefined)
        'performer_filter': (performer_filter as Input$PerformerFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindPerformersCards<TRes>
    implements CopyWith$Variables$Query$FindPerformersCards<TRes> {
  _CopyWithStubImpl$Variables$Query$FindPerformersCards(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
    List<String>? ids,
  }) => _res;
}

class Query$FindPerformersCards {
  Query$FindPerformersCards({
    required this.findPerformers,
    this.$__typename = 'Query',
  });

  factory Query$FindPerformersCards.fromJson(Map<String, dynamic> json) {
    final l$findPerformers = json['findPerformers'];
    final l$$__typename = json['__typename'];
    return Query$FindPerformersCards(
      findPerformers: Query$FindPerformersCards$findPerformers.fromJson(
        (l$findPerformers as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindPerformersCards$findPerformers findPerformers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findPerformers = findPerformers;
    _resultData['findPerformers'] = l$findPerformers.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findPerformers = findPerformers;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findPerformers, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindPerformersCards ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$findPerformers = findPerformers;
    final lOther$findPerformers = other.findPerformers;
    if (l$findPerformers != lOther$findPerformers) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindPerformersCards
    on Query$FindPerformersCards {
  CopyWith$Query$FindPerformersCards<Query$FindPerformersCards> get copyWith =>
      CopyWith$Query$FindPerformersCards(this, (i) => i);
}

abstract class CopyWith$Query$FindPerformersCards<TRes> {
  factory CopyWith$Query$FindPerformersCards(
    Query$FindPerformersCards instance,
    TRes Function(Query$FindPerformersCards) then,
  ) = _CopyWithImpl$Query$FindPerformersCards;

  factory CopyWith$Query$FindPerformersCards.stub(TRes res) =
      _CopyWithStubImpl$Query$FindPerformersCards;

  TRes call({
    Query$FindPerformersCards$findPerformers? findPerformers,
    String? $__typename,
  });
  CopyWith$Query$FindPerformersCards$findPerformers<TRes> get findPerformers;
}

class _CopyWithImpl$Query$FindPerformersCards<TRes>
    implements CopyWith$Query$FindPerformersCards<TRes> {
  _CopyWithImpl$Query$FindPerformersCards(this._instance, this._then);

  final Query$FindPerformersCards _instance;

  final TRes Function(Query$FindPerformersCards) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findPerformers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindPerformersCards(
      findPerformers: findPerformers == _undefined || findPerformers == null
          ? _instance.findPerformers
          : (findPerformers as Query$FindPerformersCards$findPerformers),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindPerformersCards$findPerformers<TRes> get findPerformers {
    final local$findPerformers = _instance.findPerformers;
    return CopyWith$Query$FindPerformersCards$findPerformers(
      local$findPerformers,
      (e) => call(findPerformers: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindPerformersCards<TRes>
    implements CopyWith$Query$FindPerformersCards<TRes> {
  _CopyWithStubImpl$Query$FindPerformersCards(this._res);

  TRes _res;

  call({
    Query$FindPerformersCards$findPerformers? findPerformers,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FindPerformersCards$findPerformers<TRes> get findPerformers =>
      CopyWith$Query$FindPerformersCards$findPerformers.stub(_res);
}

const documentNodeQueryFindPerformersCards = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindPerformersCards'),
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
          variable: VariableNode(name: NameNode(value: 'performer_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'PerformerFilterType'),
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
            name: NameNode(value: 'findPerformers'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'performer_filter'),
                value: VariableNode(name: NameNode(value: 'performer_filter')),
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
                  name: NameNode(value: 'performers'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'PerformerCard'),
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
    fragmentDefinitionPerformerCard,
  ],
);
Query$FindPerformersCards _parserFn$Query$FindPerformersCards(
  Map<String, dynamic> data,
) => Query$FindPerformersCards.fromJson(data);
typedef OnQueryComplete$Query$FindPerformersCards = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindPerformersCards?,
);

class Options$Query$FindPerformersCards
    extends graphql.QueryOptions<Query$FindPerformersCards> {
  Options$Query$FindPerformersCards({
    String? operationName,
    Variables$Query$FindPerformersCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindPerformersCards? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindPerformersCards? onComplete,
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
                     : _parserFn$Query$FindPerformersCards(data),
               ),
         onError: onError,
         document: documentNodeQueryFindPerformersCards,
         parserFn: _parserFn$Query$FindPerformersCards,
       );

  final OnQueryComplete$Query$FindPerformersCards? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindPerformersCards
    extends graphql.WatchQueryOptions<Query$FindPerformersCards> {
  WatchOptions$Query$FindPerformersCards({
    String? operationName,
    Variables$Query$FindPerformersCards? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindPerformersCards? typedOptimisticResult,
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
         document: documentNodeQueryFindPerformersCards,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindPerformersCards,
       );
}

class FetchMoreOptions$Query$FindPerformersCards
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindPerformersCards({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindPerformersCards? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindPerformersCards,
       );
}

extension ClientExtension$Query$FindPerformersCards on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindPerformersCards>>
  query$FindPerformersCards([
    Options$Query$FindPerformersCards? options,
  ]) async => await this.query(options ?? Options$Query$FindPerformersCards());

  graphql.ObservableQuery<Query$FindPerformersCards>
  watchQuery$FindPerformersCards([
    WatchOptions$Query$FindPerformersCards? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindPerformersCards());

  void writeQuery$FindPerformersCards({
    required Query$FindPerformersCards data,
    Variables$Query$FindPerformersCards? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFindPerformersCards,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindPerformersCards? readQuery$FindPerformersCards({
    Variables$Query$FindPerformersCards? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindPerformersCards,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindPerformersCards.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindPerformersCards>
useQuery$FindPerformersCards([Options$Query$FindPerformersCards? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FindPerformersCards());
graphql.ObservableQuery<Query$FindPerformersCards>
useWatchQuery$FindPerformersCards([
  WatchOptions$Query$FindPerformersCards? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindPerformersCards(),
);

class Query$FindPerformersCards$Widget
    extends graphql_flutter.Query<Query$FindPerformersCards> {
  Query$FindPerformersCards$Widget({
    widgets.Key? key,
    Options$Query$FindPerformersCards? options,
    required graphql_flutter.QueryBuilder<Query$FindPerformersCards> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindPerformersCards(),
         builder: builder,
       );
}

class Query$FindPerformersCards$findPerformers {
  Query$FindPerformersCards$findPerformers({
    required this.performers,
    this.$__typename = 'FindPerformersResultType',
  });

  factory Query$FindPerformersCards$findPerformers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$performers = json['performers'];
    final l$$__typename = json['__typename'];
    return Query$FindPerformersCards$findPerformers(
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Fragment$PerformerCard.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$PerformerCard> performers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performers = performers;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$performers.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindPerformersCards$findPerformers ||
        runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$FindPerformersCards$findPerformers
    on Query$FindPerformersCards$findPerformers {
  CopyWith$Query$FindPerformersCards$findPerformers<
    Query$FindPerformersCards$findPerformers
  >
  get copyWith =>
      CopyWith$Query$FindPerformersCards$findPerformers(this, (i) => i);
}

abstract class CopyWith$Query$FindPerformersCards$findPerformers<TRes> {
  factory CopyWith$Query$FindPerformersCards$findPerformers(
    Query$FindPerformersCards$findPerformers instance,
    TRes Function(Query$FindPerformersCards$findPerformers) then,
  ) = _CopyWithImpl$Query$FindPerformersCards$findPerformers;

  factory CopyWith$Query$FindPerformersCards$findPerformers.stub(TRes res) =
      _CopyWithStubImpl$Query$FindPerformersCards$findPerformers;

  TRes call({List<Fragment$PerformerCard>? performers, String? $__typename});
  TRes performers(
    Iterable<Fragment$PerformerCard> Function(
      Iterable<CopyWith$Fragment$PerformerCard<Fragment$PerformerCard>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindPerformersCards$findPerformers<TRes>
    implements CopyWith$Query$FindPerformersCards$findPerformers<TRes> {
  _CopyWithImpl$Query$FindPerformersCards$findPerformers(
    this._instance,
    this._then,
  );

  final Query$FindPerformersCards$findPerformers _instance;

  final TRes Function(Query$FindPerformersCards$findPerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindPerformersCards$findPerformers(
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers as List<Fragment$PerformerCard>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes performers(
    Iterable<Fragment$PerformerCard> Function(
      Iterable<CopyWith$Fragment$PerformerCard<Fragment$PerformerCard>>,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Fragment$PerformerCard(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindPerformersCards$findPerformers<TRes>
    implements CopyWith$Query$FindPerformersCards$findPerformers<TRes> {
  _CopyWithStubImpl$Query$FindPerformersCards$findPerformers(this._res);

  TRes _res;

  call({List<Fragment$PerformerCard>? performers, String? $__typename}) => _res;

  performers(_fn) => _res;
}

class Variables$Query$CountPerformers {
  factory Variables$Query$CountPerformers({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
    List<String>? ids,
  }) => Variables$Query$CountPerformers._({
    if (filter != null) r'filter': filter,
    if (performer_filter != null) r'performer_filter': performer_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$CountPerformers._(this._$data);

  factory Variables$Query$CountPerformers.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('performer_filter')) {
      final l$performer_filter = data['performer_filter'];
      result$data['performer_filter'] = l$performer_filter == null
          ? null
          : Input$PerformerFilterType.fromJson(
              (l$performer_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$CountPerformers._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$PerformerFilterType? get performer_filter =>
      (_$data['performer_filter'] as Input$PerformerFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('performer_filter')) {
      final l$performer_filter = performer_filter;
      result$data['performer_filter'] = l$performer_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$CountPerformers<Variables$Query$CountPerformers>
  get copyWith => CopyWith$Variables$Query$CountPerformers(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$CountPerformers ||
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
    final l$performer_filter = performer_filter;
    final lOther$performer_filter = other.performer_filter;
    if (_$data.containsKey('performer_filter') !=
        other._$data.containsKey('performer_filter')) {
      return false;
    }
    if (l$performer_filter != lOther$performer_filter) {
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
    final l$performer_filter = performer_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('performer_filter') ? l$performer_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$CountPerformers<TRes> {
  factory CopyWith$Variables$Query$CountPerformers(
    Variables$Query$CountPerformers instance,
    TRes Function(Variables$Query$CountPerformers) then,
  ) = _CopyWithImpl$Variables$Query$CountPerformers;

  factory CopyWith$Variables$Query$CountPerformers.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$CountPerformers;

  TRes call({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$CountPerformers<TRes>
    implements CopyWith$Variables$Query$CountPerformers<TRes> {
  _CopyWithImpl$Variables$Query$CountPerformers(this._instance, this._then);

  final Variables$Query$CountPerformers _instance;

  final TRes Function(Variables$Query$CountPerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? performer_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$CountPerformers._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (performer_filter != _undefined)
        'performer_filter': (performer_filter as Input$PerformerFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$CountPerformers<TRes>
    implements CopyWith$Variables$Query$CountPerformers<TRes> {
  _CopyWithStubImpl$Variables$Query$CountPerformers(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
    List<String>? ids,
  }) => _res;
}

class Query$CountPerformers {
  Query$CountPerformers({
    required this.findPerformers,
    this.$__typename = 'Query',
  });

  factory Query$CountPerformers.fromJson(Map<String, dynamic> json) {
    final l$findPerformers = json['findPerformers'];
    final l$$__typename = json['__typename'];
    return Query$CountPerformers(
      findPerformers: Query$CountPerformers$findPerformers.fromJson(
        (l$findPerformers as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$CountPerformers$findPerformers findPerformers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findPerformers = findPerformers;
    _resultData['findPerformers'] = l$findPerformers.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findPerformers = findPerformers;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findPerformers, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$CountPerformers || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findPerformers = findPerformers;
    final lOther$findPerformers = other.findPerformers;
    if (l$findPerformers != lOther$findPerformers) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$CountPerformers on Query$CountPerformers {
  CopyWith$Query$CountPerformers<Query$CountPerformers> get copyWith =>
      CopyWith$Query$CountPerformers(this, (i) => i);
}

abstract class CopyWith$Query$CountPerformers<TRes> {
  factory CopyWith$Query$CountPerformers(
    Query$CountPerformers instance,
    TRes Function(Query$CountPerformers) then,
  ) = _CopyWithImpl$Query$CountPerformers;

  factory CopyWith$Query$CountPerformers.stub(TRes res) =
      _CopyWithStubImpl$Query$CountPerformers;

  TRes call({
    Query$CountPerformers$findPerformers? findPerformers,
    String? $__typename,
  });
  CopyWith$Query$CountPerformers$findPerformers<TRes> get findPerformers;
}

class _CopyWithImpl$Query$CountPerformers<TRes>
    implements CopyWith$Query$CountPerformers<TRes> {
  _CopyWithImpl$Query$CountPerformers(this._instance, this._then);

  final Query$CountPerformers _instance;

  final TRes Function(Query$CountPerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findPerformers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$CountPerformers(
      findPerformers: findPerformers == _undefined || findPerformers == null
          ? _instance.findPerformers
          : (findPerformers as Query$CountPerformers$findPerformers),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$CountPerformers$findPerformers<TRes> get findPerformers {
    final local$findPerformers = _instance.findPerformers;
    return CopyWith$Query$CountPerformers$findPerformers(
      local$findPerformers,
      (e) => call(findPerformers: e),
    );
  }
}

class _CopyWithStubImpl$Query$CountPerformers<TRes>
    implements CopyWith$Query$CountPerformers<TRes> {
  _CopyWithStubImpl$Query$CountPerformers(this._res);

  TRes _res;

  call({
    Query$CountPerformers$findPerformers? findPerformers,
    String? $__typename,
  }) => _res;

  CopyWith$Query$CountPerformers$findPerformers<TRes> get findPerformers =>
      CopyWith$Query$CountPerformers$findPerformers.stub(_res);
}

const documentNodeQueryCountPerformers = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'CountPerformers'),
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
          variable: VariableNode(name: NameNode(value: 'performer_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'PerformerFilterType'),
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
            name: NameNode(value: 'findPerformers'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'performer_filter'),
                value: VariableNode(name: NameNode(value: 'performer_filter')),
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
Query$CountPerformers _parserFn$Query$CountPerformers(
  Map<String, dynamic> data,
) => Query$CountPerformers.fromJson(data);
typedef OnQueryComplete$Query$CountPerformers = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$CountPerformers?,
);

class Options$Query$CountPerformers
    extends graphql.QueryOptions<Query$CountPerformers> {
  Options$Query$CountPerformers({
    String? operationName,
    Variables$Query$CountPerformers? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountPerformers? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$CountPerformers? onComplete,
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
                 data == null ? null : _parserFn$Query$CountPerformers(data),
               ),
         onError: onError,
         document: documentNodeQueryCountPerformers,
         parserFn: _parserFn$Query$CountPerformers,
       );

  final OnQueryComplete$Query$CountPerformers? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$CountPerformers
    extends graphql.WatchQueryOptions<Query$CountPerformers> {
  WatchOptions$Query$CountPerformers({
    String? operationName,
    Variables$Query$CountPerformers? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CountPerformers? typedOptimisticResult,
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
         document: documentNodeQueryCountPerformers,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$CountPerformers,
       );
}

class FetchMoreOptions$Query$CountPerformers extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$CountPerformers({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$CountPerformers? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryCountPerformers,
       );
}

extension ClientExtension$Query$CountPerformers on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$CountPerformers>> query$CountPerformers([
    Options$Query$CountPerformers? options,
  ]) async => await this.query(options ?? Options$Query$CountPerformers());

  graphql.ObservableQuery<Query$CountPerformers> watchQuery$CountPerformers([
    WatchOptions$Query$CountPerformers? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$CountPerformers());

  void writeQuery$CountPerformers({
    required Query$CountPerformers data,
    Variables$Query$CountPerformers? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryCountPerformers),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$CountPerformers? readQuery$CountPerformers({
    Variables$Query$CountPerformers? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryCountPerformers,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$CountPerformers.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$CountPerformers>
useQuery$CountPerformers([Options$Query$CountPerformers? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$CountPerformers());
graphql.ObservableQuery<Query$CountPerformers> useWatchQuery$CountPerformers([
  WatchOptions$Query$CountPerformers? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$CountPerformers(),
);

class Query$CountPerformers$Widget
    extends graphql_flutter.Query<Query$CountPerformers> {
  Query$CountPerformers$Widget({
    widgets.Key? key,
    Options$Query$CountPerformers? options,
    required graphql_flutter.QueryBuilder<Query$CountPerformers> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$CountPerformers(),
         builder: builder,
       );
}

class Query$CountPerformers$findPerformers {
  Query$CountPerformers$findPerformers({
    required this.count,
    this.$__typename = 'FindPerformersResultType',
  });

  factory Query$CountPerformers$findPerformers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$CountPerformers$findPerformers(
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
    if (other is! Query$CountPerformers$findPerformers ||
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

extension UtilityExtension$Query$CountPerformers$findPerformers
    on Query$CountPerformers$findPerformers {
  CopyWith$Query$CountPerformers$findPerformers<
    Query$CountPerformers$findPerformers
  >
  get copyWith => CopyWith$Query$CountPerformers$findPerformers(this, (i) => i);
}

abstract class CopyWith$Query$CountPerformers$findPerformers<TRes> {
  factory CopyWith$Query$CountPerformers$findPerformers(
    Query$CountPerformers$findPerformers instance,
    TRes Function(Query$CountPerformers$findPerformers) then,
  ) = _CopyWithImpl$Query$CountPerformers$findPerformers;

  factory CopyWith$Query$CountPerformers$findPerformers.stub(TRes res) =
      _CopyWithStubImpl$Query$CountPerformers$findPerformers;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$CountPerformers$findPerformers<TRes>
    implements CopyWith$Query$CountPerformers$findPerformers<TRes> {
  _CopyWithImpl$Query$CountPerformers$findPerformers(
    this._instance,
    this._then,
  );

  final Query$CountPerformers$findPerformers _instance;

  final TRes Function(Query$CountPerformers$findPerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$CountPerformers$findPerformers(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$CountPerformers$findPerformers<TRes>
    implements CopyWith$Query$CountPerformers$findPerformers<TRes> {
  _CopyWithStubImpl$Query$CountPerformers$findPerformers(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Query$FindPerformerDetail {
  factory Variables$Query$FindPerformerDetail({required String id}) =>
      Variables$Query$FindPerformerDetail._({r'id': id});

  Variables$Query$FindPerformerDetail._(this._$data);

  factory Variables$Query$FindPerformerDetail.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$FindPerformerDetail._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$FindPerformerDetail<
    Variables$Query$FindPerformerDetail
  >
  get copyWith => CopyWith$Variables$Query$FindPerformerDetail(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindPerformerDetail ||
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

abstract class CopyWith$Variables$Query$FindPerformerDetail<TRes> {
  factory CopyWith$Variables$Query$FindPerformerDetail(
    Variables$Query$FindPerformerDetail instance,
    TRes Function(Variables$Query$FindPerformerDetail) then,
  ) = _CopyWithImpl$Variables$Query$FindPerformerDetail;

  factory CopyWith$Variables$Query$FindPerformerDetail.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindPerformerDetail;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$FindPerformerDetail<TRes>
    implements CopyWith$Variables$Query$FindPerformerDetail<TRes> {
  _CopyWithImpl$Variables$Query$FindPerformerDetail(this._instance, this._then);

  final Variables$Query$FindPerformerDetail _instance;

  final TRes Function(Variables$Query$FindPerformerDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$FindPerformerDetail._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindPerformerDetail<TRes>
    implements CopyWith$Variables$Query$FindPerformerDetail<TRes> {
  _CopyWithStubImpl$Variables$Query$FindPerformerDetail(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$FindPerformerDetail {
  Query$FindPerformerDetail({this.findPerformer, this.$__typename = 'Query'});

  factory Query$FindPerformerDetail.fromJson(Map<String, dynamic> json) {
    final l$findPerformer = json['findPerformer'];
    final l$$__typename = json['__typename'];
    return Query$FindPerformerDetail(
      findPerformer: l$findPerformer == null
          ? null
          : Fragment$PerformerDetail.fromJson(
              (l$findPerformer as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$PerformerDetail? findPerformer;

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
    if (other is! Query$FindPerformerDetail ||
        runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$FindPerformerDetail
    on Query$FindPerformerDetail {
  CopyWith$Query$FindPerformerDetail<Query$FindPerformerDetail> get copyWith =>
      CopyWith$Query$FindPerformerDetail(this, (i) => i);
}

abstract class CopyWith$Query$FindPerformerDetail<TRes> {
  factory CopyWith$Query$FindPerformerDetail(
    Query$FindPerformerDetail instance,
    TRes Function(Query$FindPerformerDetail) then,
  ) = _CopyWithImpl$Query$FindPerformerDetail;

  factory CopyWith$Query$FindPerformerDetail.stub(TRes res) =
      _CopyWithStubImpl$Query$FindPerformerDetail;

  TRes call({Fragment$PerformerDetail? findPerformer, String? $__typename});
  CopyWith$Fragment$PerformerDetail<TRes> get findPerformer;
}

class _CopyWithImpl$Query$FindPerformerDetail<TRes>
    implements CopyWith$Query$FindPerformerDetail<TRes> {
  _CopyWithImpl$Query$FindPerformerDetail(this._instance, this._then);

  final Query$FindPerformerDetail _instance;

  final TRes Function(Query$FindPerformerDetail) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findPerformer = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindPerformerDetail(
      findPerformer: findPerformer == _undefined
          ? _instance.findPerformer
          : (findPerformer as Fragment$PerformerDetail?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$PerformerDetail<TRes> get findPerformer {
    final local$findPerformer = _instance.findPerformer;
    return local$findPerformer == null
        ? CopyWith$Fragment$PerformerDetail.stub(_then(_instance))
        : CopyWith$Fragment$PerformerDetail(
            local$findPerformer,
            (e) => call(findPerformer: e),
          );
  }
}

class _CopyWithStubImpl$Query$FindPerformerDetail<TRes>
    implements CopyWith$Query$FindPerformerDetail<TRes> {
  _CopyWithStubImpl$Query$FindPerformerDetail(this._res);

  TRes _res;

  call({Fragment$PerformerDetail? findPerformer, String? $__typename}) => _res;

  CopyWith$Fragment$PerformerDetail<TRes> get findPerformer =>
      CopyWith$Fragment$PerformerDetail.stub(_res);
}

const documentNodeQueryFindPerformerDetail = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindPerformerDetail'),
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
                  name: NameNode(value: 'PerformerDetail'),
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
    fragmentDefinitionPerformerDetail,
    fragmentDefinitionPerformerCard,
    fragmentDefinitionTagRef,
    fragmentDefinitionGroupRef,
    fragmentDefinitionStashIdFields,
  ],
);
Query$FindPerformerDetail _parserFn$Query$FindPerformerDetail(
  Map<String, dynamic> data,
) => Query$FindPerformerDetail.fromJson(data);
typedef OnQueryComplete$Query$FindPerformerDetail = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindPerformerDetail?,
);

class Options$Query$FindPerformerDetail
    extends graphql.QueryOptions<Query$FindPerformerDetail> {
  Options$Query$FindPerformerDetail({
    String? operationName,
    required Variables$Query$FindPerformerDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindPerformerDetail? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindPerformerDetail? onComplete,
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
                     : _parserFn$Query$FindPerformerDetail(data),
               ),
         onError: onError,
         document: documentNodeQueryFindPerformerDetail,
         parserFn: _parserFn$Query$FindPerformerDetail,
       );

  final OnQueryComplete$Query$FindPerformerDetail? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindPerformerDetail
    extends graphql.WatchQueryOptions<Query$FindPerformerDetail> {
  WatchOptions$Query$FindPerformerDetail({
    String? operationName,
    required Variables$Query$FindPerformerDetail variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindPerformerDetail? typedOptimisticResult,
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
         document: documentNodeQueryFindPerformerDetail,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindPerformerDetail,
       );
}

class FetchMoreOptions$Query$FindPerformerDetail
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindPerformerDetail({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FindPerformerDetail variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFindPerformerDetail,
       );
}

extension ClientExtension$Query$FindPerformerDetail on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindPerformerDetail>>
  query$FindPerformerDetail(Options$Query$FindPerformerDetail options) async =>
      await this.query(options);

  graphql.ObservableQuery<Query$FindPerformerDetail>
  watchQuery$FindPerformerDetail(
    WatchOptions$Query$FindPerformerDetail options,
  ) => this.watchQuery(options);

  void writeQuery$FindPerformerDetail({
    required Query$FindPerformerDetail data,
    required Variables$Query$FindPerformerDetail variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFindPerformerDetail,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindPerformerDetail? readQuery$FindPerformerDetail({
    required Variables$Query$FindPerformerDetail variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindPerformerDetail,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindPerformerDetail.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindPerformerDetail>
useQuery$FindPerformerDetail(Options$Query$FindPerformerDetail options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$FindPerformerDetail>
useWatchQuery$FindPerformerDetail(
  WatchOptions$Query$FindPerformerDetail options,
) => graphql_flutter.useWatchQuery(options);

class Query$FindPerformerDetail$Widget
    extends graphql_flutter.Query<Query$FindPerformerDetail> {
  Query$FindPerformerDetail$Widget({
    widgets.Key? key,
    required Options$Query$FindPerformerDetail options,
    required graphql_flutter.QueryBuilder<Query$FindPerformerDetail> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Variables$Mutation$PerformerUpdateFavorite {
  factory Variables$Mutation$PerformerUpdateFavorite({
    required String id,
    required bool favorite,
  }) => Variables$Mutation$PerformerUpdateFavorite._({
    r'id': id,
    r'favorite': favorite,
  });

  Variables$Mutation$PerformerUpdateFavorite._(this._$data);

  factory Variables$Mutation$PerformerUpdateFavorite.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    final l$favorite = data['favorite'];
    result$data['favorite'] = (l$favorite as bool);
    return Variables$Mutation$PerformerUpdateFavorite._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  bool get favorite => (_$data['favorite'] as bool);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    final l$favorite = favorite;
    result$data['favorite'] = l$favorite;
    return result$data;
  }

  CopyWith$Variables$Mutation$PerformerUpdateFavorite<
    Variables$Mutation$PerformerUpdateFavorite
  >
  get copyWith =>
      CopyWith$Variables$Mutation$PerformerUpdateFavorite(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$PerformerUpdateFavorite ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$favorite = favorite;
    return Object.hashAll([l$id, l$favorite]);
  }
}

abstract class CopyWith$Variables$Mutation$PerformerUpdateFavorite<TRes> {
  factory CopyWith$Variables$Mutation$PerformerUpdateFavorite(
    Variables$Mutation$PerformerUpdateFavorite instance,
    TRes Function(Variables$Mutation$PerformerUpdateFavorite) then,
  ) = _CopyWithImpl$Variables$Mutation$PerformerUpdateFavorite;

  factory CopyWith$Variables$Mutation$PerformerUpdateFavorite.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$PerformerUpdateFavorite;

  TRes call({String? id, bool? favorite});
}

class _CopyWithImpl$Variables$Mutation$PerformerUpdateFavorite<TRes>
    implements CopyWith$Variables$Mutation$PerformerUpdateFavorite<TRes> {
  _CopyWithImpl$Variables$Mutation$PerformerUpdateFavorite(
    this._instance,
    this._then,
  );

  final Variables$Mutation$PerformerUpdateFavorite _instance;

  final TRes Function(Variables$Mutation$PerformerUpdateFavorite) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? favorite = _undefined}) => _then(
    Variables$Mutation$PerformerUpdateFavorite._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
      if (favorite != _undefined && favorite != null)
        'favorite': (favorite as bool),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$PerformerUpdateFavorite<TRes>
    implements CopyWith$Variables$Mutation$PerformerUpdateFavorite<TRes> {
  _CopyWithStubImpl$Variables$Mutation$PerformerUpdateFavorite(this._res);

  TRes _res;

  call({String? id, bool? favorite}) => _res;
}

class Mutation$PerformerUpdateFavorite {
  Mutation$PerformerUpdateFavorite({
    this.performerUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$PerformerUpdateFavorite.fromJson(Map<String, dynamic> json) {
    final l$performerUpdate = json['performerUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$PerformerUpdateFavorite(
      performerUpdate: l$performerUpdate == null
          ? null
          : Mutation$PerformerUpdateFavorite$performerUpdate.fromJson(
              (l$performerUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$PerformerUpdateFavorite$performerUpdate? performerUpdate;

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
    if (other is! Mutation$PerformerUpdateFavorite ||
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

extension UtilityExtension$Mutation$PerformerUpdateFavorite
    on Mutation$PerformerUpdateFavorite {
  CopyWith$Mutation$PerformerUpdateFavorite<Mutation$PerformerUpdateFavorite>
  get copyWith => CopyWith$Mutation$PerformerUpdateFavorite(this, (i) => i);
}

abstract class CopyWith$Mutation$PerformerUpdateFavorite<TRes> {
  factory CopyWith$Mutation$PerformerUpdateFavorite(
    Mutation$PerformerUpdateFavorite instance,
    TRes Function(Mutation$PerformerUpdateFavorite) then,
  ) = _CopyWithImpl$Mutation$PerformerUpdateFavorite;

  factory CopyWith$Mutation$PerformerUpdateFavorite.stub(TRes res) =
      _CopyWithStubImpl$Mutation$PerformerUpdateFavorite;

  TRes call({
    Mutation$PerformerUpdateFavorite$performerUpdate? performerUpdate,
    String? $__typename,
  });
  CopyWith$Mutation$PerformerUpdateFavorite$performerUpdate<TRes>
  get performerUpdate;
}

class _CopyWithImpl$Mutation$PerformerUpdateFavorite<TRes>
    implements CopyWith$Mutation$PerformerUpdateFavorite<TRes> {
  _CopyWithImpl$Mutation$PerformerUpdateFavorite(this._instance, this._then);

  final Mutation$PerformerUpdateFavorite _instance;

  final TRes Function(Mutation$PerformerUpdateFavorite) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performerUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$PerformerUpdateFavorite(
      performerUpdate: performerUpdate == _undefined
          ? _instance.performerUpdate
          : (performerUpdate
                as Mutation$PerformerUpdateFavorite$performerUpdate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$PerformerUpdateFavorite$performerUpdate<TRes>
  get performerUpdate {
    final local$performerUpdate = _instance.performerUpdate;
    return local$performerUpdate == null
        ? CopyWith$Mutation$PerformerUpdateFavorite$performerUpdate.stub(
            _then(_instance),
          )
        : CopyWith$Mutation$PerformerUpdateFavorite$performerUpdate(
            local$performerUpdate,
            (e) => call(performerUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$PerformerUpdateFavorite<TRes>
    implements CopyWith$Mutation$PerformerUpdateFavorite<TRes> {
  _CopyWithStubImpl$Mutation$PerformerUpdateFavorite(this._res);

  TRes _res;

  call({
    Mutation$PerformerUpdateFavorite$performerUpdate? performerUpdate,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$PerformerUpdateFavorite$performerUpdate<TRes>
  get performerUpdate =>
      CopyWith$Mutation$PerformerUpdateFavorite$performerUpdate.stub(_res);
}

const documentNodeMutationPerformerUpdateFavorite = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'PerformerUpdateFavorite'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'favorite')),
          type: NamedTypeNode(
            name: NameNode(value: 'Boolean'),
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
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'id'),
                      value: VariableNode(name: NameNode(value: 'id')),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'favorite'),
                      value: VariableNode(name: NameNode(value: 'favorite')),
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
                  name: NameNode(value: 'favorite'),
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
Mutation$PerformerUpdateFavorite _parserFn$Mutation$PerformerUpdateFavorite(
  Map<String, dynamic> data,
) => Mutation$PerformerUpdateFavorite.fromJson(data);
typedef OnMutationCompleted$Mutation$PerformerUpdateFavorite =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$PerformerUpdateFavorite?,
    );

class Options$Mutation$PerformerUpdateFavorite
    extends graphql.MutationOptions<Mutation$PerformerUpdateFavorite> {
  Options$Mutation$PerformerUpdateFavorite({
    String? operationName,
    required Variables$Mutation$PerformerUpdateFavorite variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerUpdateFavorite? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PerformerUpdateFavorite? onCompleted,
    graphql.OnMutationUpdate<Mutation$PerformerUpdateFavorite>? update,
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
                     : _parserFn$Mutation$PerformerUpdateFavorite(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPerformerUpdateFavorite,
         parserFn: _parserFn$Mutation$PerformerUpdateFavorite,
       );

  final OnMutationCompleted$Mutation$PerformerUpdateFavorite?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$PerformerUpdateFavorite
    extends graphql.WatchQueryOptions<Mutation$PerformerUpdateFavorite> {
  WatchOptions$Mutation$PerformerUpdateFavorite({
    String? operationName,
    required Variables$Mutation$PerformerUpdateFavorite variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerUpdateFavorite? typedOptimisticResult,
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
         document: documentNodeMutationPerformerUpdateFavorite,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$PerformerUpdateFavorite,
       );
}

extension ClientExtension$Mutation$PerformerUpdateFavorite
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$PerformerUpdateFavorite>>
  mutate$PerformerUpdateFavorite(
    Options$Mutation$PerformerUpdateFavorite options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$PerformerUpdateFavorite>
  watchMutation$PerformerUpdateFavorite(
    WatchOptions$Mutation$PerformerUpdateFavorite options,
  ) => this.watchMutation(options);
}

class Mutation$PerformerUpdateFavorite$HookResult {
  Mutation$PerformerUpdateFavorite$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$PerformerUpdateFavorite runMutation;

  final graphql.QueryResult<Mutation$PerformerUpdateFavorite> result;
}

Mutation$PerformerUpdateFavorite$HookResult
useMutation$PerformerUpdateFavorite([
  WidgetOptions$Mutation$PerformerUpdateFavorite? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$PerformerUpdateFavorite(),
  );
  return Mutation$PerformerUpdateFavorite$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$PerformerUpdateFavorite>
useWatchMutation$PerformerUpdateFavorite(
  WatchOptions$Mutation$PerformerUpdateFavorite options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$PerformerUpdateFavorite
    extends graphql.MutationOptions<Mutation$PerformerUpdateFavorite> {
  WidgetOptions$Mutation$PerformerUpdateFavorite({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerUpdateFavorite? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PerformerUpdateFavorite? onCompleted,
    graphql.OnMutationUpdate<Mutation$PerformerUpdateFavorite>? update,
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
                     : _parserFn$Mutation$PerformerUpdateFavorite(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPerformerUpdateFavorite,
         parserFn: _parserFn$Mutation$PerformerUpdateFavorite,
       );

  final OnMutationCompleted$Mutation$PerformerUpdateFavorite?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$PerformerUpdateFavorite =
    graphql.MultiSourceResult<Mutation$PerformerUpdateFavorite> Function(
      Variables$Mutation$PerformerUpdateFavorite, {
      Object? optimisticResult,
      Mutation$PerformerUpdateFavorite? typedOptimisticResult,
    });
typedef Builder$Mutation$PerformerUpdateFavorite = widgets.Widget Function(
  RunMutation$Mutation$PerformerUpdateFavorite,
  graphql.QueryResult<Mutation$PerformerUpdateFavorite>?,
);

class Mutation$PerformerUpdateFavorite$Widget
    extends graphql_flutter.Mutation<Mutation$PerformerUpdateFavorite> {
  Mutation$PerformerUpdateFavorite$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$PerformerUpdateFavorite? options,
    required Builder$Mutation$PerformerUpdateFavorite builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$PerformerUpdateFavorite(),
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

class Mutation$PerformerUpdateFavorite$performerUpdate {
  Mutation$PerformerUpdateFavorite$performerUpdate({
    required this.id,
    required this.favorite,
    this.$__typename = 'Performer',
  });

  factory Mutation$PerformerUpdateFavorite$performerUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$favorite = json['favorite'];
    final l$$__typename = json['__typename'];
    return Mutation$PerformerUpdateFavorite$performerUpdate(
      id: (l$id as String),
      favorite: (l$favorite as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final bool favorite;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$favorite = favorite;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$favorite, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PerformerUpdateFavorite$performerUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$PerformerUpdateFavorite$performerUpdate
    on Mutation$PerformerUpdateFavorite$performerUpdate {
  CopyWith$Mutation$PerformerUpdateFavorite$performerUpdate<
    Mutation$PerformerUpdateFavorite$performerUpdate
  >
  get copyWith =>
      CopyWith$Mutation$PerformerUpdateFavorite$performerUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$PerformerUpdateFavorite$performerUpdate<TRes> {
  factory CopyWith$Mutation$PerformerUpdateFavorite$performerUpdate(
    Mutation$PerformerUpdateFavorite$performerUpdate instance,
    TRes Function(Mutation$PerformerUpdateFavorite$performerUpdate) then,
  ) = _CopyWithImpl$Mutation$PerformerUpdateFavorite$performerUpdate;

  factory CopyWith$Mutation$PerformerUpdateFavorite$performerUpdate.stub(
    TRes res,
  ) = _CopyWithStubImpl$Mutation$PerformerUpdateFavorite$performerUpdate;

  TRes call({String? id, bool? favorite, String? $__typename});
}

class _CopyWithImpl$Mutation$PerformerUpdateFavorite$performerUpdate<TRes>
    implements CopyWith$Mutation$PerformerUpdateFavorite$performerUpdate<TRes> {
  _CopyWithImpl$Mutation$PerformerUpdateFavorite$performerUpdate(
    this._instance,
    this._then,
  );

  final Mutation$PerformerUpdateFavorite$performerUpdate _instance;

  final TRes Function(Mutation$PerformerUpdateFavorite$performerUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? favorite = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$PerformerUpdateFavorite$performerUpdate(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      favorite: favorite == _undefined || favorite == null
          ? _instance.favorite
          : (favorite as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$PerformerUpdateFavorite$performerUpdate<TRes>
    implements CopyWith$Mutation$PerformerUpdateFavorite$performerUpdate<TRes> {
  _CopyWithStubImpl$Mutation$PerformerUpdateFavorite$performerUpdate(this._res);

  TRes _res;

  call({String? id, bool? favorite, String? $__typename}) => _res;
}

class Variables$Mutation$PerformerUpdateRating {
  factory Variables$Mutation$PerformerUpdateRating({
    required String id,
    int? rating100,
  }) => Variables$Mutation$PerformerUpdateRating._({
    r'id': id,
    if (rating100 != null) r'rating100': rating100,
  });

  Variables$Mutation$PerformerUpdateRating._(this._$data);

  factory Variables$Mutation$PerformerUpdateRating.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    if (data.containsKey('rating100')) {
      final l$rating100 = data['rating100'];
      result$data['rating100'] = (l$rating100 as int?);
    }
    return Variables$Mutation$PerformerUpdateRating._(result$data);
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

  CopyWith$Variables$Mutation$PerformerUpdateRating<
    Variables$Mutation$PerformerUpdateRating
  >
  get copyWith =>
      CopyWith$Variables$Mutation$PerformerUpdateRating(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$PerformerUpdateRating ||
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

abstract class CopyWith$Variables$Mutation$PerformerUpdateRating<TRes> {
  factory CopyWith$Variables$Mutation$PerformerUpdateRating(
    Variables$Mutation$PerformerUpdateRating instance,
    TRes Function(Variables$Mutation$PerformerUpdateRating) then,
  ) = _CopyWithImpl$Variables$Mutation$PerformerUpdateRating;

  factory CopyWith$Variables$Mutation$PerformerUpdateRating.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$PerformerUpdateRating;

  TRes call({String? id, int? rating100});
}

class _CopyWithImpl$Variables$Mutation$PerformerUpdateRating<TRes>
    implements CopyWith$Variables$Mutation$PerformerUpdateRating<TRes> {
  _CopyWithImpl$Variables$Mutation$PerformerUpdateRating(
    this._instance,
    this._then,
  );

  final Variables$Mutation$PerformerUpdateRating _instance;

  final TRes Function(Variables$Mutation$PerformerUpdateRating) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? rating100 = _undefined}) => _then(
    Variables$Mutation$PerformerUpdateRating._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
      if (rating100 != _undefined) 'rating100': (rating100 as int?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$PerformerUpdateRating<TRes>
    implements CopyWith$Variables$Mutation$PerformerUpdateRating<TRes> {
  _CopyWithStubImpl$Variables$Mutation$PerformerUpdateRating(this._res);

  TRes _res;

  call({String? id, int? rating100}) => _res;
}

class Mutation$PerformerUpdateRating {
  Mutation$PerformerUpdateRating({
    this.performerUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$PerformerUpdateRating.fromJson(Map<String, dynamic> json) {
    final l$performerUpdate = json['performerUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$PerformerUpdateRating(
      performerUpdate: l$performerUpdate == null
          ? null
          : Mutation$PerformerUpdateRating$performerUpdate.fromJson(
              (l$performerUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$PerformerUpdateRating$performerUpdate? performerUpdate;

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
    if (other is! Mutation$PerformerUpdateRating ||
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

extension UtilityExtension$Mutation$PerformerUpdateRating
    on Mutation$PerformerUpdateRating {
  CopyWith$Mutation$PerformerUpdateRating<Mutation$PerformerUpdateRating>
  get copyWith => CopyWith$Mutation$PerformerUpdateRating(this, (i) => i);
}

abstract class CopyWith$Mutation$PerformerUpdateRating<TRes> {
  factory CopyWith$Mutation$PerformerUpdateRating(
    Mutation$PerformerUpdateRating instance,
    TRes Function(Mutation$PerformerUpdateRating) then,
  ) = _CopyWithImpl$Mutation$PerformerUpdateRating;

  factory CopyWith$Mutation$PerformerUpdateRating.stub(TRes res) =
      _CopyWithStubImpl$Mutation$PerformerUpdateRating;

  TRes call({
    Mutation$PerformerUpdateRating$performerUpdate? performerUpdate,
    String? $__typename,
  });
  CopyWith$Mutation$PerformerUpdateRating$performerUpdate<TRes>
  get performerUpdate;
}

class _CopyWithImpl$Mutation$PerformerUpdateRating<TRes>
    implements CopyWith$Mutation$PerformerUpdateRating<TRes> {
  _CopyWithImpl$Mutation$PerformerUpdateRating(this._instance, this._then);

  final Mutation$PerformerUpdateRating _instance;

  final TRes Function(Mutation$PerformerUpdateRating) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performerUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$PerformerUpdateRating(
      performerUpdate: performerUpdate == _undefined
          ? _instance.performerUpdate
          : (performerUpdate
                as Mutation$PerformerUpdateRating$performerUpdate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$PerformerUpdateRating$performerUpdate<TRes>
  get performerUpdate {
    final local$performerUpdate = _instance.performerUpdate;
    return local$performerUpdate == null
        ? CopyWith$Mutation$PerformerUpdateRating$performerUpdate.stub(
            _then(_instance),
          )
        : CopyWith$Mutation$PerformerUpdateRating$performerUpdate(
            local$performerUpdate,
            (e) => call(performerUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$PerformerUpdateRating<TRes>
    implements CopyWith$Mutation$PerformerUpdateRating<TRes> {
  _CopyWithStubImpl$Mutation$PerformerUpdateRating(this._res);

  TRes _res;

  call({
    Mutation$PerformerUpdateRating$performerUpdate? performerUpdate,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$PerformerUpdateRating$performerUpdate<TRes>
  get performerUpdate =>
      CopyWith$Mutation$PerformerUpdateRating$performerUpdate.stub(_res);
}

const documentNodeMutationPerformerUpdateRating = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'PerformerUpdateRating'),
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
            name: NameNode(value: 'performerUpdate'),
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
Mutation$PerformerUpdateRating _parserFn$Mutation$PerformerUpdateRating(
  Map<String, dynamic> data,
) => Mutation$PerformerUpdateRating.fromJson(data);
typedef OnMutationCompleted$Mutation$PerformerUpdateRating =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$PerformerUpdateRating?,
    );

class Options$Mutation$PerformerUpdateRating
    extends graphql.MutationOptions<Mutation$PerformerUpdateRating> {
  Options$Mutation$PerformerUpdateRating({
    String? operationName,
    required Variables$Mutation$PerformerUpdateRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerUpdateRating? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PerformerUpdateRating? onCompleted,
    graphql.OnMutationUpdate<Mutation$PerformerUpdateRating>? update,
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
                     : _parserFn$Mutation$PerformerUpdateRating(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPerformerUpdateRating,
         parserFn: _parserFn$Mutation$PerformerUpdateRating,
       );

  final OnMutationCompleted$Mutation$PerformerUpdateRating?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$PerformerUpdateRating
    extends graphql.WatchQueryOptions<Mutation$PerformerUpdateRating> {
  WatchOptions$Mutation$PerformerUpdateRating({
    String? operationName,
    required Variables$Mutation$PerformerUpdateRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerUpdateRating? typedOptimisticResult,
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
         document: documentNodeMutationPerformerUpdateRating,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$PerformerUpdateRating,
       );
}

extension ClientExtension$Mutation$PerformerUpdateRating
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$PerformerUpdateRating>>
  mutate$PerformerUpdateRating(
    Options$Mutation$PerformerUpdateRating options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$PerformerUpdateRating>
  watchMutation$PerformerUpdateRating(
    WatchOptions$Mutation$PerformerUpdateRating options,
  ) => this.watchMutation(options);
}

class Mutation$PerformerUpdateRating$HookResult {
  Mutation$PerformerUpdateRating$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$PerformerUpdateRating runMutation;

  final graphql.QueryResult<Mutation$PerformerUpdateRating> result;
}

Mutation$PerformerUpdateRating$HookResult useMutation$PerformerUpdateRating([
  WidgetOptions$Mutation$PerformerUpdateRating? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$PerformerUpdateRating(),
  );
  return Mutation$PerformerUpdateRating$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$PerformerUpdateRating>
useWatchMutation$PerformerUpdateRating(
  WatchOptions$Mutation$PerformerUpdateRating options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$PerformerUpdateRating
    extends graphql.MutationOptions<Mutation$PerformerUpdateRating> {
  WidgetOptions$Mutation$PerformerUpdateRating({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerUpdateRating? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PerformerUpdateRating? onCompleted,
    graphql.OnMutationUpdate<Mutation$PerformerUpdateRating>? update,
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
                     : _parserFn$Mutation$PerformerUpdateRating(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPerformerUpdateRating,
         parserFn: _parserFn$Mutation$PerformerUpdateRating,
       );

  final OnMutationCompleted$Mutation$PerformerUpdateRating?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$PerformerUpdateRating =
    graphql.MultiSourceResult<Mutation$PerformerUpdateRating> Function(
      Variables$Mutation$PerformerUpdateRating, {
      Object? optimisticResult,
      Mutation$PerformerUpdateRating? typedOptimisticResult,
    });
typedef Builder$Mutation$PerformerUpdateRating = widgets.Widget Function(
  RunMutation$Mutation$PerformerUpdateRating,
  graphql.QueryResult<Mutation$PerformerUpdateRating>?,
);

class Mutation$PerformerUpdateRating$Widget
    extends graphql_flutter.Mutation<Mutation$PerformerUpdateRating> {
  Mutation$PerformerUpdateRating$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$PerformerUpdateRating? options,
    required Builder$Mutation$PerformerUpdateRating builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$PerformerUpdateRating(),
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

class Mutation$PerformerUpdateRating$performerUpdate {
  Mutation$PerformerUpdateRating$performerUpdate({
    required this.id,
    this.rating100,
    this.$__typename = 'Performer',
  });

  factory Mutation$PerformerUpdateRating$performerUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$rating100 = json['rating100'];
    final l$$__typename = json['__typename'];
    return Mutation$PerformerUpdateRating$performerUpdate(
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
    if (other is! Mutation$PerformerUpdateRating$performerUpdate ||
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

extension UtilityExtension$Mutation$PerformerUpdateRating$performerUpdate
    on Mutation$PerformerUpdateRating$performerUpdate {
  CopyWith$Mutation$PerformerUpdateRating$performerUpdate<
    Mutation$PerformerUpdateRating$performerUpdate
  >
  get copyWith =>
      CopyWith$Mutation$PerformerUpdateRating$performerUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$PerformerUpdateRating$performerUpdate<TRes> {
  factory CopyWith$Mutation$PerformerUpdateRating$performerUpdate(
    Mutation$PerformerUpdateRating$performerUpdate instance,
    TRes Function(Mutation$PerformerUpdateRating$performerUpdate) then,
  ) = _CopyWithImpl$Mutation$PerformerUpdateRating$performerUpdate;

  factory CopyWith$Mutation$PerformerUpdateRating$performerUpdate.stub(
    TRes res,
  ) = _CopyWithStubImpl$Mutation$PerformerUpdateRating$performerUpdate;

  TRes call({String? id, int? rating100, String? $__typename});
}

class _CopyWithImpl$Mutation$PerformerUpdateRating$performerUpdate<TRes>
    implements CopyWith$Mutation$PerformerUpdateRating$performerUpdate<TRes> {
  _CopyWithImpl$Mutation$PerformerUpdateRating$performerUpdate(
    this._instance,
    this._then,
  );

  final Mutation$PerformerUpdateRating$performerUpdate _instance;

  final TRes Function(Mutation$PerformerUpdateRating$performerUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? rating100 = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$PerformerUpdateRating$performerUpdate(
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

class _CopyWithStubImpl$Mutation$PerformerUpdateRating$performerUpdate<TRes>
    implements CopyWith$Mutation$PerformerUpdateRating$performerUpdate<TRes> {
  _CopyWithStubImpl$Mutation$PerformerUpdateRating$performerUpdate(this._res);

  TRes _res;

  call({String? id, int? rating100, String? $__typename}) => _res;
}
