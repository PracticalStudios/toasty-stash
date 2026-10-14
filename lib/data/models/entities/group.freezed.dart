// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupCard {

 String get id; String get name;/// Free text as stored (Stash keeps group aliases as one string).
 String? get aliases; int? get durationSeconds; PartialDate? get date; int? get rating100; String? get director; String? get frontImageUrl; String? get backImageUrl; int get oCounter; int get sceneCount; int get performerCount; int get subGroupCount; DateTime get createdAt; DateTime get updatedAt; EntityRef? get studio; List<EntityRef> get tags; List<GroupRelation> get containingGroups;
/// Create a copy of GroupCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupCardCopyWith<GroupCard> get copyWith => _$GroupCardCopyWithImpl<GroupCard>(this as GroupCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupCard&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.aliases, _this.aliases) || other.aliases == _this.aliases)&&(identical(other.durationSeconds, _this.durationSeconds) || other.durationSeconds == _this.durationSeconds)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.rating100, _this.rating100) || other.rating100 == _this.rating100)&&(identical(other.director, _this.director) || other.director == _this.director)&&(identical(other.frontImageUrl, _this.frontImageUrl) || other.frontImageUrl == _this.frontImageUrl)&&(identical(other.backImageUrl, _this.backImageUrl) || other.backImageUrl == _this.backImageUrl)&&(identical(other.oCounter, _this.oCounter) || other.oCounter == _this.oCounter)&&(identical(other.sceneCount, _this.sceneCount) || other.sceneCount == _this.sceneCount)&&(identical(other.performerCount, _this.performerCount) || other.performerCount == _this.performerCount)&&(identical(other.subGroupCount, _this.subGroupCount) || other.subGroupCount == _this.subGroupCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.studio, _this.studio) || other.studio == _this.studio)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&const DeepCollectionEquality().equals(other.containingGroups, _this.containingGroups));
}


@override
int get hashCode {
  final _this = this as GroupCard;
  return Object.hash(runtimeType,_this.id,_this.name,_this.aliases,_this.durationSeconds,_this.date,_this.rating100,_this.director,_this.frontImageUrl,_this.backImageUrl,_this.oCounter,_this.sceneCount,_this.performerCount,_this.subGroupCount,_this.createdAt,_this.updatedAt,_this.studio,const DeepCollectionEquality().hash(_this.tags),const DeepCollectionEquality().hash(_this.containingGroups));
}

@override
String toString() {
  final _this = this as GroupCard;
  return 'GroupCard(id: ${_this.id}, name: ${_this.name}, aliases: ${_this.aliases}, durationSeconds: ${_this.durationSeconds}, date: ${_this.date}, rating100: ${_this.rating100}, director: ${_this.director}, frontImageUrl: ${_this.frontImageUrl}, backImageUrl: ${_this.backImageUrl}, oCounter: ${_this.oCounter}, sceneCount: ${_this.sceneCount}, performerCount: ${_this.performerCount}, subGroupCount: ${_this.subGroupCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, studio: ${_this.studio}, tags: ${_this.tags}, containingGroups: ${_this.containingGroups})';
}


}

/// @nodoc
abstract mixin class $GroupCardCopyWith<$Res>  {
  factory $GroupCardCopyWith(GroupCard value, $Res Function(GroupCard) _then) = _$GroupCardCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? aliases, int? durationSeconds, PartialDate? date, int? rating100, String? director, String? frontImageUrl, String? backImageUrl, int oCounter, int sceneCount, int performerCount, int subGroupCount, DateTime createdAt, DateTime updatedAt, EntityRef? studio, List<EntityRef> tags, List<GroupRelation> containingGroups
});


$PartialDateCopyWith<$Res>? get date;$EntityRefCopyWith<$Res>? get studio;

}
/// @nodoc
class _$GroupCardCopyWithImpl<$Res>
    implements $GroupCardCopyWith<$Res> {
  _$GroupCardCopyWithImpl(this._self, this._then);

  final GroupCard _self;
  final $Res Function(GroupCard) _then;

/// Create a copy of GroupCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? aliases = freezed,Object? durationSeconds = freezed,Object? date = freezed,Object? rating100 = freezed,Object? director = freezed,Object? frontImageUrl = freezed,Object? backImageUrl = freezed,Object? oCounter = null,Object? sceneCount = null,Object? performerCount = null,Object? subGroupCount = null,Object? createdAt = null,Object? updatedAt = null,Object? studio = freezed,Object? tags = null,Object? containingGroups = null,}) {
  return _then(GroupCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,aliases: freezed == aliases ? _self.aliases : aliases // ignore: cast_nullable_to_non_nullable
as String?,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as PartialDate?,rating100: freezed == rating100 ? _self.rating100 : rating100 // ignore: cast_nullable_to_non_nullable
as int?,director: freezed == director ? _self.director : director // ignore: cast_nullable_to_non_nullable
as String?,frontImageUrl: freezed == frontImageUrl ? _self.frontImageUrl : frontImageUrl // ignore: cast_nullable_to_non_nullable
as String?,backImageUrl: freezed == backImageUrl ? _self.backImageUrl : backImageUrl // ignore: cast_nullable_to_non_nullable
as String?,oCounter: null == oCounter ? _self.oCounter : oCounter // ignore: cast_nullable_to_non_nullable
as int,sceneCount: null == sceneCount ? _self.sceneCount : sceneCount // ignore: cast_nullable_to_non_nullable
as int,performerCount: null == performerCount ? _self.performerCount : performerCount // ignore: cast_nullable_to_non_nullable
as int,subGroupCount: null == subGroupCount ? _self.subGroupCount : subGroupCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,studio: freezed == studio ? _self.studio : studio // ignore: cast_nullable_to_non_nullable
as EntityRef?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,containingGroups: null == containingGroups ? _self.containingGroups : containingGroups // ignore: cast_nullable_to_non_nullable
as List<GroupRelation>,
  ));
}
/// Create a copy of GroupCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartialDateCopyWith<$Res>? get date {
    if (_self.date == null) {
    return null;
  }

  return $PartialDateCopyWith<$Res>(_self.date!, (value) {
    return _then(_self.copyWith(date: value));
  });
}/// Create a copy of GroupCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntityRefCopyWith<$Res>? get studio {
    if (_self.studio == null) {
    return null;
  }

  return $EntityRefCopyWith<$Res>(_self.studio!, (value) {
    return _then(_self.copyWith(studio: value));
  });
}
}


/// Adds pattern-matching-related methods to [GroupCard].
extension GroupCardPatterns on GroupCard {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupCard() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupCard value)  $default,){
final _that = this;
switch (_that) {
case _GroupCard():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupCard value)?  $default,){
final _that = this;
switch (_that) {
case _GroupCard() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? aliases,  int? durationSeconds,  PartialDate? date,  int? rating100,  String? director,  String? frontImageUrl,  String? backImageUrl,  int oCounter,  int sceneCount,  int performerCount,  int subGroupCount,  DateTime createdAt,  DateTime updatedAt,  EntityRef? studio,  List<EntityRef> tags,  List<GroupRelation> containingGroups)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupCard() when $default != null:
return $default(_that.id,_that.name,_that.aliases,_that.durationSeconds,_that.date,_that.rating100,_that.director,_that.frontImageUrl,_that.backImageUrl,_that.oCounter,_that.sceneCount,_that.performerCount,_that.subGroupCount,_that.createdAt,_that.updatedAt,_that.studio,_that.tags,_that.containingGroups);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? aliases,  int? durationSeconds,  PartialDate? date,  int? rating100,  String? director,  String? frontImageUrl,  String? backImageUrl,  int oCounter,  int sceneCount,  int performerCount,  int subGroupCount,  DateTime createdAt,  DateTime updatedAt,  EntityRef? studio,  List<EntityRef> tags,  List<GroupRelation> containingGroups)  $default,) {final _that = this;
switch (_that) {
case _GroupCard():
return $default(_that.id,_that.name,_that.aliases,_that.durationSeconds,_that.date,_that.rating100,_that.director,_that.frontImageUrl,_that.backImageUrl,_that.oCounter,_that.sceneCount,_that.performerCount,_that.subGroupCount,_that.createdAt,_that.updatedAt,_that.studio,_that.tags,_that.containingGroups);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? aliases,  int? durationSeconds,  PartialDate? date,  int? rating100,  String? director,  String? frontImageUrl,  String? backImageUrl,  int oCounter,  int sceneCount,  int performerCount,  int subGroupCount,  DateTime createdAt,  DateTime updatedAt,  EntityRef? studio,  List<EntityRef> tags,  List<GroupRelation> containingGroups)?  $default,) {final _that = this;
switch (_that) {
case _GroupCard() when $default != null:
return $default(_that.id,_that.name,_that.aliases,_that.durationSeconds,_that.date,_that.rating100,_that.director,_that.frontImageUrl,_that.backImageUrl,_that.oCounter,_that.sceneCount,_that.performerCount,_that.subGroupCount,_that.createdAt,_that.updatedAt,_that.studio,_that.tags,_that.containingGroups);case _:
  return null;

}
}

}

/// @nodoc


class _GroupCard implements GroupCard {
  const _GroupCard({required this.id, required this.name, this.aliases, this.durationSeconds, this.date, this.rating100, this.director, this.frontImageUrl, this.backImageUrl, this.oCounter = 0, this.sceneCount = 0, this.performerCount = 0, this.subGroupCount = 0, required this.createdAt, required this.updatedAt, this.studio,  List<EntityRef> tags = const <EntityRef>[],  List<GroupRelation> containingGroups = const <GroupRelation>[]}): _tags = tags,_containingGroups = containingGroups;
  

@override final  String id;
@override final  String name;
/// Free text as stored (Stash keeps group aliases as one string).
@override final  String? aliases;
@override final  int? durationSeconds;
@override final  PartialDate? date;
@override final  int? rating100;
@override final  String? director;
@override final  String? frontImageUrl;
@override final  String? backImageUrl;
@override@JsonKey() final  int oCounter;
@override@JsonKey() final  int sceneCount;
@override@JsonKey() final  int performerCount;
@override@JsonKey() final  int subGroupCount;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  EntityRef? studio;
 final  List<EntityRef> _tags;
@override@JsonKey() List<EntityRef> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

 final  List<GroupRelation> _containingGroups;
@override@JsonKey() List<GroupRelation> get containingGroups {
  if (_containingGroups is EqualUnmodifiableListView) return _containingGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_containingGroups);
}


/// Create a copy of GroupCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupCardCopyWith<_GroupCard> get copyWith => __$GroupCardCopyWithImpl<_GroupCard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupCard&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.aliases, aliases) || other.aliases == aliases)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.date, date) || other.date == date)&&(identical(other.rating100, rating100) || other.rating100 == rating100)&&(identical(other.director, director) || other.director == director)&&(identical(other.frontImageUrl, frontImageUrl) || other.frontImageUrl == frontImageUrl)&&(identical(other.backImageUrl, backImageUrl) || other.backImageUrl == backImageUrl)&&(identical(other.oCounter, oCounter) || other.oCounter == oCounter)&&(identical(other.sceneCount, sceneCount) || other.sceneCount == sceneCount)&&(identical(other.performerCount, performerCount) || other.performerCount == performerCount)&&(identical(other.subGroupCount, subGroupCount) || other.subGroupCount == subGroupCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.studio, studio) || other.studio == studio)&&const DeepCollectionEquality().equals(other.tags, _tags)&&const DeepCollectionEquality().equals(other.containingGroups, _containingGroups));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,aliases,durationSeconds,date,rating100,director,frontImageUrl,backImageUrl,oCounter,sceneCount,performerCount,subGroupCount,createdAt,updatedAt,studio,const DeepCollectionEquality().hash(_tags),const DeepCollectionEquality().hash(_containingGroups));
}

@override
String toString() {
    return 'GroupCard(id: $id, name: $name, aliases: $aliases, durationSeconds: $durationSeconds, date: $date, rating100: $rating100, director: $director, frontImageUrl: $frontImageUrl, backImageUrl: $backImageUrl, oCounter: $oCounter, sceneCount: $sceneCount, performerCount: $performerCount, subGroupCount: $subGroupCount, createdAt: $createdAt, updatedAt: $updatedAt, studio: $studio, tags: $tags, containingGroups: $containingGroups)';
}


}

/// @nodoc
abstract mixin class _$GroupCardCopyWith<$Res> implements $GroupCardCopyWith<$Res> {
  factory _$GroupCardCopyWith(_GroupCard value, $Res Function(_GroupCard) _then) = __$GroupCardCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? aliases, int? durationSeconds, PartialDate? date, int? rating100, String? director, String? frontImageUrl, String? backImageUrl, int oCounter, int sceneCount, int performerCount, int subGroupCount, DateTime createdAt, DateTime updatedAt, EntityRef? studio, List<EntityRef> tags, List<GroupRelation> containingGroups
});


@override $PartialDateCopyWith<$Res>? get date;@override $EntityRefCopyWith<$Res>? get studio;

}
/// @nodoc
class __$GroupCardCopyWithImpl<$Res>
    implements _$GroupCardCopyWith<$Res> {
  __$GroupCardCopyWithImpl(this._self, this._then);

  final _GroupCard _self;
  final $Res Function(_GroupCard) _then;

/// Create a copy of GroupCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? aliases = freezed,Object? durationSeconds = freezed,Object? date = freezed,Object? rating100 = freezed,Object? director = freezed,Object? frontImageUrl = freezed,Object? backImageUrl = freezed,Object? oCounter = null,Object? sceneCount = null,Object? performerCount = null,Object? subGroupCount = null,Object? createdAt = null,Object? updatedAt = null,Object? studio = freezed,Object? tags = null,Object? containingGroups = null,}) {
  return _then(_GroupCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,aliases: freezed == aliases ? _self.aliases : aliases // ignore: cast_nullable_to_non_nullable
as String?,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as PartialDate?,rating100: freezed == rating100 ? _self.rating100 : rating100 // ignore: cast_nullable_to_non_nullable
as int?,director: freezed == director ? _self.director : director // ignore: cast_nullable_to_non_nullable
as String?,frontImageUrl: freezed == frontImageUrl ? _self.frontImageUrl : frontImageUrl // ignore: cast_nullable_to_non_nullable
as String?,backImageUrl: freezed == backImageUrl ? _self.backImageUrl : backImageUrl // ignore: cast_nullable_to_non_nullable
as String?,oCounter: null == oCounter ? _self.oCounter : oCounter // ignore: cast_nullable_to_non_nullable
as int,sceneCount: null == sceneCount ? _self.sceneCount : sceneCount // ignore: cast_nullable_to_non_nullable
as int,performerCount: null == performerCount ? _self.performerCount : performerCount // ignore: cast_nullable_to_non_nullable
as int,subGroupCount: null == subGroupCount ? _self.subGroupCount : subGroupCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,studio: freezed == studio ? _self.studio : studio // ignore: cast_nullable_to_non_nullable
as EntityRef?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,containingGroups: null == containingGroups ? _self._containingGroups : containingGroups // ignore: cast_nullable_to_non_nullable
as List<GroupRelation>,
  ));
}

/// Create a copy of GroupCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartialDateCopyWith<$Res>? get date {
    if (_self.date == null) {
    return null;
  }

  return $PartialDateCopyWith<$Res>(_self.date!, (value) {
    return _then(_self.copyWith(date: value));
  });
}/// Create a copy of GroupCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntityRefCopyWith<$Res>? get studio {
    if (_self.studio == null) {
    return null;
  }

  return $EntityRefCopyWith<$Res>(_self.studio!, (value) {
    return _then(_self.copyWith(studio: value));
  });
}
}

/// @nodoc
mixin _$GroupDetail {

/// Card fields; on a detail response containing groups/tags carry
/// images.
 GroupCard get card; String? get synopsis; List<String> get urls; int get sceneCountAll; int get performerCountAll; int get subGroupCountAll; List<GroupRelation> get subGroups; Map<String, dynamic> get customFields;
/// Create a copy of GroupDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupDetailCopyWith<GroupDetail> get copyWith => _$GroupDetailCopyWithImpl<GroupDetail>(this as GroupDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupDetail&&(identical(other.card, _this.card) || other.card == _this.card)&&(identical(other.synopsis, _this.synopsis) || other.synopsis == _this.synopsis)&&const DeepCollectionEquality().equals(other.urls, _this.urls)&&(identical(other.sceneCountAll, _this.sceneCountAll) || other.sceneCountAll == _this.sceneCountAll)&&(identical(other.performerCountAll, _this.performerCountAll) || other.performerCountAll == _this.performerCountAll)&&(identical(other.subGroupCountAll, _this.subGroupCountAll) || other.subGroupCountAll == _this.subGroupCountAll)&&const DeepCollectionEquality().equals(other.subGroups, _this.subGroups)&&const DeepCollectionEquality().equals(other.customFields, _this.customFields));
}


@override
int get hashCode {
  final _this = this as GroupDetail;
  return Object.hash(runtimeType,_this.card,_this.synopsis,const DeepCollectionEquality().hash(_this.urls),_this.sceneCountAll,_this.performerCountAll,_this.subGroupCountAll,const DeepCollectionEquality().hash(_this.subGroups),const DeepCollectionEquality().hash(_this.customFields));
}

@override
String toString() {
  final _this = this as GroupDetail;
  return 'GroupDetail(card: ${_this.card}, synopsis: ${_this.synopsis}, urls: ${_this.urls}, sceneCountAll: ${_this.sceneCountAll}, performerCountAll: ${_this.performerCountAll}, subGroupCountAll: ${_this.subGroupCountAll}, subGroups: ${_this.subGroups}, customFields: ${_this.customFields})';
}


}

/// @nodoc
abstract mixin class $GroupDetailCopyWith<$Res>  {
  factory $GroupDetailCopyWith(GroupDetail value, $Res Function(GroupDetail) _then) = _$GroupDetailCopyWithImpl;
@useResult
$Res call({
 GroupCard card, String? synopsis, List<String> urls, int sceneCountAll, int performerCountAll, int subGroupCountAll, List<GroupRelation> subGroups, Map<String, dynamic> customFields
});


$GroupCardCopyWith<$Res> get card;

}
/// @nodoc
class _$GroupDetailCopyWithImpl<$Res>
    implements $GroupDetailCopyWith<$Res> {
  _$GroupDetailCopyWithImpl(this._self, this._then);

  final GroupDetail _self;
  final $Res Function(GroupDetail) _then;

/// Create a copy of GroupDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? card = null,Object? synopsis = freezed,Object? urls = null,Object? sceneCountAll = null,Object? performerCountAll = null,Object? subGroupCountAll = null,Object? subGroups = null,Object? customFields = null,}) {
  return _then(GroupDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as GroupCard,synopsis: freezed == synopsis ? _self.synopsis : synopsis // ignore: cast_nullable_to_non_nullable
as String?,urls: null == urls ? _self.urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,sceneCountAll: null == sceneCountAll ? _self.sceneCountAll : sceneCountAll // ignore: cast_nullable_to_non_nullable
as int,performerCountAll: null == performerCountAll ? _self.performerCountAll : performerCountAll // ignore: cast_nullable_to_non_nullable
as int,subGroupCountAll: null == subGroupCountAll ? _self.subGroupCountAll : subGroupCountAll // ignore: cast_nullable_to_non_nullable
as int,subGroups: null == subGroups ? _self.subGroups : subGroups // ignore: cast_nullable_to_non_nullable
as List<GroupRelation>,customFields: null == customFields ? _self.customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}
/// Create a copy of GroupDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupCardCopyWith<$Res> get card {
  
  return $GroupCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}


/// Adds pattern-matching-related methods to [GroupDetail].
extension GroupDetailPatterns on GroupDetail {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupDetail() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupDetail value)  $default,){
final _that = this;
switch (_that) {
case _GroupDetail():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupDetail value)?  $default,){
final _that = this;
switch (_that) {
case _GroupDetail() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GroupCard card,  String? synopsis,  List<String> urls,  int sceneCountAll,  int performerCountAll,  int subGroupCountAll,  List<GroupRelation> subGroups,  Map<String, dynamic> customFields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupDetail() when $default != null:
return $default(_that.card,_that.synopsis,_that.urls,_that.sceneCountAll,_that.performerCountAll,_that.subGroupCountAll,_that.subGroups,_that.customFields);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GroupCard card,  String? synopsis,  List<String> urls,  int sceneCountAll,  int performerCountAll,  int subGroupCountAll,  List<GroupRelation> subGroups,  Map<String, dynamic> customFields)  $default,) {final _that = this;
switch (_that) {
case _GroupDetail():
return $default(_that.card,_that.synopsis,_that.urls,_that.sceneCountAll,_that.performerCountAll,_that.subGroupCountAll,_that.subGroups,_that.customFields);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GroupCard card,  String? synopsis,  List<String> urls,  int sceneCountAll,  int performerCountAll,  int subGroupCountAll,  List<GroupRelation> subGroups,  Map<String, dynamic> customFields)?  $default,) {final _that = this;
switch (_that) {
case _GroupDetail() when $default != null:
return $default(_that.card,_that.synopsis,_that.urls,_that.sceneCountAll,_that.performerCountAll,_that.subGroupCountAll,_that.subGroups,_that.customFields);case _:
  return null;

}
}

}

/// @nodoc


class _GroupDetail implements GroupDetail {
  const _GroupDetail({required this.card, this.synopsis,  List<String> urls = const <String>[], this.sceneCountAll = 0, this.performerCountAll = 0, this.subGroupCountAll = 0,  List<GroupRelation> subGroups = const <GroupRelation>[],  Map<String, dynamic> customFields = const <String, dynamic>{}}): _urls = urls,_subGroups = subGroups,_customFields = customFields;
  

/// Card fields; on a detail response containing groups/tags carry
/// images.
@override final  GroupCard card;
@override final  String? synopsis;
 final  List<String> _urls;
@override@JsonKey() List<String> get urls {
  if (_urls is EqualUnmodifiableListView) return _urls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_urls);
}

@override@JsonKey() final  int sceneCountAll;
@override@JsonKey() final  int performerCountAll;
@override@JsonKey() final  int subGroupCountAll;
 final  List<GroupRelation> _subGroups;
@override@JsonKey() List<GroupRelation> get subGroups {
  if (_subGroups is EqualUnmodifiableListView) return _subGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subGroups);
}

 final  Map<String, dynamic> _customFields;
@override@JsonKey() Map<String, dynamic> get customFields {
  if (_customFields is EqualUnmodifiableMapView) return _customFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_customFields);
}


/// Create a copy of GroupDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupDetailCopyWith<_GroupDetail> get copyWith => __$GroupDetailCopyWithImpl<_GroupDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupDetail&&(identical(other.card, card) || other.card == card)&&(identical(other.synopsis, synopsis) || other.synopsis == synopsis)&&const DeepCollectionEquality().equals(other.urls, _urls)&&(identical(other.sceneCountAll, sceneCountAll) || other.sceneCountAll == sceneCountAll)&&(identical(other.performerCountAll, performerCountAll) || other.performerCountAll == performerCountAll)&&(identical(other.subGroupCountAll, subGroupCountAll) || other.subGroupCountAll == subGroupCountAll)&&const DeepCollectionEquality().equals(other.subGroups, _subGroups)&&const DeepCollectionEquality().equals(other.customFields, _customFields));
}


@override
int get hashCode {
    return Object.hash(runtimeType,card,synopsis,const DeepCollectionEquality().hash(_urls),sceneCountAll,performerCountAll,subGroupCountAll,const DeepCollectionEquality().hash(_subGroups),const DeepCollectionEquality().hash(_customFields));
}

@override
String toString() {
    return 'GroupDetail(card: $card, synopsis: $synopsis, urls: $urls, sceneCountAll: $sceneCountAll, performerCountAll: $performerCountAll, subGroupCountAll: $subGroupCountAll, subGroups: $subGroups, customFields: $customFields)';
}


}

/// @nodoc
abstract mixin class _$GroupDetailCopyWith<$Res> implements $GroupDetailCopyWith<$Res> {
  factory _$GroupDetailCopyWith(_GroupDetail value, $Res Function(_GroupDetail) _then) = __$GroupDetailCopyWithImpl;
@override @useResult
$Res call({
 GroupCard card, String? synopsis, List<String> urls, int sceneCountAll, int performerCountAll, int subGroupCountAll, List<GroupRelation> subGroups, Map<String, dynamic> customFields
});


@override $GroupCardCopyWith<$Res> get card;

}
/// @nodoc
class __$GroupDetailCopyWithImpl<$Res>
    implements _$GroupDetailCopyWith<$Res> {
  __$GroupDetailCopyWithImpl(this._self, this._then);

  final _GroupDetail _self;
  final $Res Function(_GroupDetail) _then;

/// Create a copy of GroupDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? card = null,Object? synopsis = freezed,Object? urls = null,Object? sceneCountAll = null,Object? performerCountAll = null,Object? subGroupCountAll = null,Object? subGroups = null,Object? customFields = null,}) {
  return _then(_GroupDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as GroupCard,synopsis: freezed == synopsis ? _self.synopsis : synopsis // ignore: cast_nullable_to_non_nullable
as String?,urls: null == urls ? _self._urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,sceneCountAll: null == sceneCountAll ? _self.sceneCountAll : sceneCountAll // ignore: cast_nullable_to_non_nullable
as int,performerCountAll: null == performerCountAll ? _self.performerCountAll : performerCountAll // ignore: cast_nullable_to_non_nullable
as int,subGroupCountAll: null == subGroupCountAll ? _self.subGroupCountAll : subGroupCountAll // ignore: cast_nullable_to_non_nullable
as int,subGroups: null == subGroups ? _self._subGroups : subGroups // ignore: cast_nullable_to_non_nullable
as List<GroupRelation>,customFields: null == customFields ? _self._customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

/// Create a copy of GroupDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupCardCopyWith<$Res> get card {
  
  return $GroupCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}

// dart format on
