// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'studio.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StudioCard {

 String get id; String get name; String? get imageUrl; bool get favorite; int? get rating100; bool get organized; int get oCounter; DateTime get createdAt; DateTime get updatedAt; int get sceneCount; int get imageCount; int get galleryCount; int get performerCount; int get groupCount; EntityRef? get parent; int get childCount; List<EntityRef> get tags;
/// Create a copy of StudioCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudioCardCopyWith<StudioCard> get copyWith => _$StudioCardCopyWithImpl<StudioCard>(this as StudioCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudioCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudioCard&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite)&&(identical(other.rating100, _this.rating100) || other.rating100 == _this.rating100)&&(identical(other.organized, _this.organized) || other.organized == _this.organized)&&(identical(other.oCounter, _this.oCounter) || other.oCounter == _this.oCounter)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.sceneCount, _this.sceneCount) || other.sceneCount == _this.sceneCount)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.galleryCount, _this.galleryCount) || other.galleryCount == _this.galleryCount)&&(identical(other.performerCount, _this.performerCount) || other.performerCount == _this.performerCount)&&(identical(other.groupCount, _this.groupCount) || other.groupCount == _this.groupCount)&&(identical(other.parent, _this.parent) || other.parent == _this.parent)&&(identical(other.childCount, _this.childCount) || other.childCount == _this.childCount)&&const DeepCollectionEquality().equals(other.tags, _this.tags));
}


@override
int get hashCode {
  final _this = this as StudioCard;
  return Object.hash(runtimeType,_this.id,_this.name,_this.imageUrl,_this.favorite,_this.rating100,_this.organized,_this.oCounter,_this.createdAt,_this.updatedAt,_this.sceneCount,_this.imageCount,_this.galleryCount,_this.performerCount,_this.groupCount,_this.parent,_this.childCount,const DeepCollectionEquality().hash(_this.tags));
}

@override
String toString() {
  final _this = this as StudioCard;
  return 'StudioCard(id: ${_this.id}, name: ${_this.name}, imageUrl: ${_this.imageUrl}, favorite: ${_this.favorite}, rating100: ${_this.rating100}, organized: ${_this.organized}, oCounter: ${_this.oCounter}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, sceneCount: ${_this.sceneCount}, imageCount: ${_this.imageCount}, galleryCount: ${_this.galleryCount}, performerCount: ${_this.performerCount}, groupCount: ${_this.groupCount}, parent: ${_this.parent}, childCount: ${_this.childCount}, tags: ${_this.tags})';
}


}

/// @nodoc
abstract mixin class $StudioCardCopyWith<$Res>  {
  factory $StudioCardCopyWith(StudioCard value, $Res Function(StudioCard) _then) = _$StudioCardCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? imageUrl, bool favorite, int? rating100, bool organized, int oCounter, DateTime createdAt, DateTime updatedAt, int sceneCount, int imageCount, int galleryCount, int performerCount, int groupCount, EntityRef? parent, int childCount, List<EntityRef> tags
});


$EntityRefCopyWith<$Res>? get parent;

}
/// @nodoc
class _$StudioCardCopyWithImpl<$Res>
    implements $StudioCardCopyWith<$Res> {
  _$StudioCardCopyWithImpl(this._self, this._then);

  final StudioCard _self;
  final $Res Function(StudioCard) _then;

/// Create a copy of StudioCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? imageUrl = freezed,Object? favorite = null,Object? rating100 = freezed,Object? organized = null,Object? oCounter = null,Object? createdAt = null,Object? updatedAt = null,Object? sceneCount = null,Object? imageCount = null,Object? galleryCount = null,Object? performerCount = null,Object? groupCount = null,Object? parent = freezed,Object? childCount = null,Object? tags = null,}) {
  return _then(StudioCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,rating100: freezed == rating100 ? _self.rating100 : rating100 // ignore: cast_nullable_to_non_nullable
as int?,organized: null == organized ? _self.organized : organized // ignore: cast_nullable_to_non_nullable
as bool,oCounter: null == oCounter ? _self.oCounter : oCounter // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sceneCount: null == sceneCount ? _self.sceneCount : sceneCount // ignore: cast_nullable_to_non_nullable
as int,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,galleryCount: null == galleryCount ? _self.galleryCount : galleryCount // ignore: cast_nullable_to_non_nullable
as int,performerCount: null == performerCount ? _self.performerCount : performerCount // ignore: cast_nullable_to_non_nullable
as int,groupCount: null == groupCount ? _self.groupCount : groupCount // ignore: cast_nullable_to_non_nullable
as int,parent: freezed == parent ? _self.parent : parent // ignore: cast_nullable_to_non_nullable
as EntityRef?,childCount: null == childCount ? _self.childCount : childCount // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,
  ));
}
/// Create a copy of StudioCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntityRefCopyWith<$Res>? get parent {
    if (_self.parent == null) {
    return null;
  }

  return $EntityRefCopyWith<$Res>(_self.parent!, (value) {
    return _then(_self.copyWith(parent: value));
  });
}
}


/// Adds pattern-matching-related methods to [StudioCard].
extension StudioCardPatterns on StudioCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudioCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudioCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudioCard value)  $default,){
final _that = this;
switch (_that) {
case _StudioCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudioCard value)?  $default,){
final _that = this;
switch (_that) {
case _StudioCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? imageUrl,  bool favorite,  int? rating100,  bool organized,  int oCounter,  DateTime createdAt,  DateTime updatedAt,  int sceneCount,  int imageCount,  int galleryCount,  int performerCount,  int groupCount,  EntityRef? parent,  int childCount,  List<EntityRef> tags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudioCard() when $default != null:
return $default(_that.id,_that.name,_that.imageUrl,_that.favorite,_that.rating100,_that.organized,_that.oCounter,_that.createdAt,_that.updatedAt,_that.sceneCount,_that.imageCount,_that.galleryCount,_that.performerCount,_that.groupCount,_that.parent,_that.childCount,_that.tags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? imageUrl,  bool favorite,  int? rating100,  bool organized,  int oCounter,  DateTime createdAt,  DateTime updatedAt,  int sceneCount,  int imageCount,  int galleryCount,  int performerCount,  int groupCount,  EntityRef? parent,  int childCount,  List<EntityRef> tags)  $default,) {final _that = this;
switch (_that) {
case _StudioCard():
return $default(_that.id,_that.name,_that.imageUrl,_that.favorite,_that.rating100,_that.organized,_that.oCounter,_that.createdAt,_that.updatedAt,_that.sceneCount,_that.imageCount,_that.galleryCount,_that.performerCount,_that.groupCount,_that.parent,_that.childCount,_that.tags);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? imageUrl,  bool favorite,  int? rating100,  bool organized,  int oCounter,  DateTime createdAt,  DateTime updatedAt,  int sceneCount,  int imageCount,  int galleryCount,  int performerCount,  int groupCount,  EntityRef? parent,  int childCount,  List<EntityRef> tags)?  $default,) {final _that = this;
switch (_that) {
case _StudioCard() when $default != null:
return $default(_that.id,_that.name,_that.imageUrl,_that.favorite,_that.rating100,_that.organized,_that.oCounter,_that.createdAt,_that.updatedAt,_that.sceneCount,_that.imageCount,_that.galleryCount,_that.performerCount,_that.groupCount,_that.parent,_that.childCount,_that.tags);case _:
  return null;

}
}

}

/// @nodoc


class _StudioCard implements StudioCard {
  const _StudioCard({required this.id, required this.name, this.imageUrl, this.favorite = false, this.rating100, this.organized = false, this.oCounter = 0, required this.createdAt, required this.updatedAt, this.sceneCount = 0, this.imageCount = 0, this.galleryCount = 0, this.performerCount = 0, this.groupCount = 0, this.parent, this.childCount = 0,  List<EntityRef> tags = const <EntityRef>[]}): _tags = tags;
  

@override final  String id;
@override final  String name;
@override final  String? imageUrl;
@override@JsonKey() final  bool favorite;
@override final  int? rating100;
@override@JsonKey() final  bool organized;
@override@JsonKey() final  int oCounter;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override@JsonKey() final  int sceneCount;
@override@JsonKey() final  int imageCount;
@override@JsonKey() final  int galleryCount;
@override@JsonKey() final  int performerCount;
@override@JsonKey() final  int groupCount;
@override final  EntityRef? parent;
@override@JsonKey() final  int childCount;
 final  List<EntityRef> _tags;
@override@JsonKey() List<EntityRef> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of StudioCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudioCardCopyWith<_StudioCard> get copyWith => __$StudioCardCopyWithImpl<_StudioCard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudioCard&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.favorite, favorite) || other.favorite == favorite)&&(identical(other.rating100, rating100) || other.rating100 == rating100)&&(identical(other.organized, organized) || other.organized == organized)&&(identical(other.oCounter, oCounter) || other.oCounter == oCounter)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.sceneCount, sceneCount) || other.sceneCount == sceneCount)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.galleryCount, galleryCount) || other.galleryCount == galleryCount)&&(identical(other.performerCount, performerCount) || other.performerCount == performerCount)&&(identical(other.groupCount, groupCount) || other.groupCount == groupCount)&&(identical(other.parent, parent) || other.parent == parent)&&(identical(other.childCount, childCount) || other.childCount == childCount)&&const DeepCollectionEquality().equals(other.tags, _tags));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,imageUrl,favorite,rating100,organized,oCounter,createdAt,updatedAt,sceneCount,imageCount,galleryCount,performerCount,groupCount,parent,childCount,const DeepCollectionEquality().hash(_tags));
}

@override
String toString() {
    return 'StudioCard(id: $id, name: $name, imageUrl: $imageUrl, favorite: $favorite, rating100: $rating100, organized: $organized, oCounter: $oCounter, createdAt: $createdAt, updatedAt: $updatedAt, sceneCount: $sceneCount, imageCount: $imageCount, galleryCount: $galleryCount, performerCount: $performerCount, groupCount: $groupCount, parent: $parent, childCount: $childCount, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$StudioCardCopyWith<$Res> implements $StudioCardCopyWith<$Res> {
  factory _$StudioCardCopyWith(_StudioCard value, $Res Function(_StudioCard) _then) = __$StudioCardCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? imageUrl, bool favorite, int? rating100, bool organized, int oCounter, DateTime createdAt, DateTime updatedAt, int sceneCount, int imageCount, int galleryCount, int performerCount, int groupCount, EntityRef? parent, int childCount, List<EntityRef> tags
});


@override $EntityRefCopyWith<$Res>? get parent;

}
/// @nodoc
class __$StudioCardCopyWithImpl<$Res>
    implements _$StudioCardCopyWith<$Res> {
  __$StudioCardCopyWithImpl(this._self, this._then);

  final _StudioCard _self;
  final $Res Function(_StudioCard) _then;

/// Create a copy of StudioCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? imageUrl = freezed,Object? favorite = null,Object? rating100 = freezed,Object? organized = null,Object? oCounter = null,Object? createdAt = null,Object? updatedAt = null,Object? sceneCount = null,Object? imageCount = null,Object? galleryCount = null,Object? performerCount = null,Object? groupCount = null,Object? parent = freezed,Object? childCount = null,Object? tags = null,}) {
  return _then(_StudioCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,rating100: freezed == rating100 ? _self.rating100 : rating100 // ignore: cast_nullable_to_non_nullable
as int?,organized: null == organized ? _self.organized : organized // ignore: cast_nullable_to_non_nullable
as bool,oCounter: null == oCounter ? _self.oCounter : oCounter // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sceneCount: null == sceneCount ? _self.sceneCount : sceneCount // ignore: cast_nullable_to_non_nullable
as int,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,galleryCount: null == galleryCount ? _self.galleryCount : galleryCount // ignore: cast_nullable_to_non_nullable
as int,performerCount: null == performerCount ? _self.performerCount : performerCount // ignore: cast_nullable_to_non_nullable
as int,groupCount: null == groupCount ? _self.groupCount : groupCount // ignore: cast_nullable_to_non_nullable
as int,parent: freezed == parent ? _self.parent : parent // ignore: cast_nullable_to_non_nullable
as EntityRef?,childCount: null == childCount ? _self.childCount : childCount // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,
  ));
}

/// Create a copy of StudioCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntityRefCopyWith<$Res>? get parent {
    if (_self.parent == null) {
    return null;
  }

  return $EntityRefCopyWith<$Res>(_self.parent!, (value) {
    return _then(_self.copyWith(parent: value));
  });
}
}

/// @nodoc
mixin _$StudioDetail {

/// Card fields; on a detail response parent/tags carry images.
 StudioCard get card; List<String> get urls; List<String> get aliases; String? get details; bool get ignoreAutoTag; int get sceneCountAll; int get imageCountAll; int get galleryCountAll; int get performerCountAll; int get groupCountAll; List<EntityRef> get children; List<EntityRef> get groups; List<StashIdLink> get stashIds; Map<String, dynamic> get customFields;
/// Create a copy of StudioDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudioDetailCopyWith<StudioDetail> get copyWith => _$StudioDetailCopyWithImpl<StudioDetail>(this as StudioDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudioDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudioDetail&&(identical(other.card, _this.card) || other.card == _this.card)&&const DeepCollectionEquality().equals(other.urls, _this.urls)&&const DeepCollectionEquality().equals(other.aliases, _this.aliases)&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.ignoreAutoTag, _this.ignoreAutoTag) || other.ignoreAutoTag == _this.ignoreAutoTag)&&(identical(other.sceneCountAll, _this.sceneCountAll) || other.sceneCountAll == _this.sceneCountAll)&&(identical(other.imageCountAll, _this.imageCountAll) || other.imageCountAll == _this.imageCountAll)&&(identical(other.galleryCountAll, _this.galleryCountAll) || other.galleryCountAll == _this.galleryCountAll)&&(identical(other.performerCountAll, _this.performerCountAll) || other.performerCountAll == _this.performerCountAll)&&(identical(other.groupCountAll, _this.groupCountAll) || other.groupCountAll == _this.groupCountAll)&&const DeepCollectionEquality().equals(other.children, _this.children)&&const DeepCollectionEquality().equals(other.groups, _this.groups)&&const DeepCollectionEquality().equals(other.stashIds, _this.stashIds)&&const DeepCollectionEquality().equals(other.customFields, _this.customFields));
}


@override
int get hashCode {
  final _this = this as StudioDetail;
  return Object.hash(runtimeType,_this.card,const DeepCollectionEquality().hash(_this.urls),const DeepCollectionEquality().hash(_this.aliases),_this.details,_this.ignoreAutoTag,_this.sceneCountAll,_this.imageCountAll,_this.galleryCountAll,_this.performerCountAll,_this.groupCountAll,const DeepCollectionEquality().hash(_this.children),const DeepCollectionEquality().hash(_this.groups),const DeepCollectionEquality().hash(_this.stashIds),const DeepCollectionEquality().hash(_this.customFields));
}

@override
String toString() {
  final _this = this as StudioDetail;
  return 'StudioDetail(card: ${_this.card}, urls: ${_this.urls}, aliases: ${_this.aliases}, details: ${_this.details}, ignoreAutoTag: ${_this.ignoreAutoTag}, sceneCountAll: ${_this.sceneCountAll}, imageCountAll: ${_this.imageCountAll}, galleryCountAll: ${_this.galleryCountAll}, performerCountAll: ${_this.performerCountAll}, groupCountAll: ${_this.groupCountAll}, children: ${_this.children}, groups: ${_this.groups}, stashIds: ${_this.stashIds}, customFields: ${_this.customFields})';
}


}

/// @nodoc
abstract mixin class $StudioDetailCopyWith<$Res>  {
  factory $StudioDetailCopyWith(StudioDetail value, $Res Function(StudioDetail) _then) = _$StudioDetailCopyWithImpl;
@useResult
$Res call({
 StudioCard card, List<String> urls, List<String> aliases, String? details, bool ignoreAutoTag, int sceneCountAll, int imageCountAll, int galleryCountAll, int performerCountAll, int groupCountAll, List<EntityRef> children, List<EntityRef> groups, List<StashIdLink> stashIds, Map<String, dynamic> customFields
});


$StudioCardCopyWith<$Res> get card;

}
/// @nodoc
class _$StudioDetailCopyWithImpl<$Res>
    implements $StudioDetailCopyWith<$Res> {
  _$StudioDetailCopyWithImpl(this._self, this._then);

  final StudioDetail _self;
  final $Res Function(StudioDetail) _then;

/// Create a copy of StudioDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? card = null,Object? urls = null,Object? aliases = null,Object? details = freezed,Object? ignoreAutoTag = null,Object? sceneCountAll = null,Object? imageCountAll = null,Object? galleryCountAll = null,Object? performerCountAll = null,Object? groupCountAll = null,Object? children = null,Object? groups = null,Object? stashIds = null,Object? customFields = null,}) {
  return _then(StudioDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as StudioCard,urls: null == urls ? _self.urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,aliases: null == aliases ? _self.aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,ignoreAutoTag: null == ignoreAutoTag ? _self.ignoreAutoTag : ignoreAutoTag // ignore: cast_nullable_to_non_nullable
as bool,sceneCountAll: null == sceneCountAll ? _self.sceneCountAll : sceneCountAll // ignore: cast_nullable_to_non_nullable
as int,imageCountAll: null == imageCountAll ? _self.imageCountAll : imageCountAll // ignore: cast_nullable_to_non_nullable
as int,galleryCountAll: null == galleryCountAll ? _self.galleryCountAll : galleryCountAll // ignore: cast_nullable_to_non_nullable
as int,performerCountAll: null == performerCountAll ? _self.performerCountAll : performerCountAll // ignore: cast_nullable_to_non_nullable
as int,groupCountAll: null == groupCountAll ? _self.groupCountAll : groupCountAll // ignore: cast_nullable_to_non_nullable
as int,children: null == children ? _self.children : children // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,stashIds: null == stashIds ? _self.stashIds : stashIds // ignore: cast_nullable_to_non_nullable
as List<StashIdLink>,customFields: null == customFields ? _self.customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}
/// Create a copy of StudioDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StudioCardCopyWith<$Res> get card {
  
  return $StudioCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}


/// Adds pattern-matching-related methods to [StudioDetail].
extension StudioDetailPatterns on StudioDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudioDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudioDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudioDetail value)  $default,){
final _that = this;
switch (_that) {
case _StudioDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudioDetail value)?  $default,){
final _that = this;
switch (_that) {
case _StudioDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StudioCard card,  List<String> urls,  List<String> aliases,  String? details,  bool ignoreAutoTag,  int sceneCountAll,  int imageCountAll,  int galleryCountAll,  int performerCountAll,  int groupCountAll,  List<EntityRef> children,  List<EntityRef> groups,  List<StashIdLink> stashIds,  Map<String, dynamic> customFields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudioDetail() when $default != null:
return $default(_that.card,_that.urls,_that.aliases,_that.details,_that.ignoreAutoTag,_that.sceneCountAll,_that.imageCountAll,_that.galleryCountAll,_that.performerCountAll,_that.groupCountAll,_that.children,_that.groups,_that.stashIds,_that.customFields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StudioCard card,  List<String> urls,  List<String> aliases,  String? details,  bool ignoreAutoTag,  int sceneCountAll,  int imageCountAll,  int galleryCountAll,  int performerCountAll,  int groupCountAll,  List<EntityRef> children,  List<EntityRef> groups,  List<StashIdLink> stashIds,  Map<String, dynamic> customFields)  $default,) {final _that = this;
switch (_that) {
case _StudioDetail():
return $default(_that.card,_that.urls,_that.aliases,_that.details,_that.ignoreAutoTag,_that.sceneCountAll,_that.imageCountAll,_that.galleryCountAll,_that.performerCountAll,_that.groupCountAll,_that.children,_that.groups,_that.stashIds,_that.customFields);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StudioCard card,  List<String> urls,  List<String> aliases,  String? details,  bool ignoreAutoTag,  int sceneCountAll,  int imageCountAll,  int galleryCountAll,  int performerCountAll,  int groupCountAll,  List<EntityRef> children,  List<EntityRef> groups,  List<StashIdLink> stashIds,  Map<String, dynamic> customFields)?  $default,) {final _that = this;
switch (_that) {
case _StudioDetail() when $default != null:
return $default(_that.card,_that.urls,_that.aliases,_that.details,_that.ignoreAutoTag,_that.sceneCountAll,_that.imageCountAll,_that.galleryCountAll,_that.performerCountAll,_that.groupCountAll,_that.children,_that.groups,_that.stashIds,_that.customFields);case _:
  return null;

}
}

}

/// @nodoc


class _StudioDetail implements StudioDetail {
  const _StudioDetail({required this.card,  List<String> urls = const <String>[],  List<String> aliases = const <String>[], this.details, this.ignoreAutoTag = false, this.sceneCountAll = 0, this.imageCountAll = 0, this.galleryCountAll = 0, this.performerCountAll = 0, this.groupCountAll = 0,  List<EntityRef> children = const <EntityRef>[],  List<EntityRef> groups = const <EntityRef>[],  List<StashIdLink> stashIds = const <StashIdLink>[],  Map<String, dynamic> customFields = const <String, dynamic>{}}): _urls = urls,_aliases = aliases,_children = children,_groups = groups,_stashIds = stashIds,_customFields = customFields;
  

/// Card fields; on a detail response parent/tags carry images.
@override final  StudioCard card;
 final  List<String> _urls;
@override@JsonKey() List<String> get urls {
  if (_urls is EqualUnmodifiableListView) return _urls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_urls);
}

 final  List<String> _aliases;
@override@JsonKey() List<String> get aliases {
  if (_aliases is EqualUnmodifiableListView) return _aliases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aliases);
}

@override final  String? details;
@override@JsonKey() final  bool ignoreAutoTag;
@override@JsonKey() final  int sceneCountAll;
@override@JsonKey() final  int imageCountAll;
@override@JsonKey() final  int galleryCountAll;
@override@JsonKey() final  int performerCountAll;
@override@JsonKey() final  int groupCountAll;
 final  List<EntityRef> _children;
@override@JsonKey() List<EntityRef> get children {
  if (_children is EqualUnmodifiableListView) return _children;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_children);
}

 final  List<EntityRef> _groups;
@override@JsonKey() List<EntityRef> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}

 final  List<StashIdLink> _stashIds;
@override@JsonKey() List<StashIdLink> get stashIds {
  if (_stashIds is EqualUnmodifiableListView) return _stashIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stashIds);
}

 final  Map<String, dynamic> _customFields;
@override@JsonKey() Map<String, dynamic> get customFields {
  if (_customFields is EqualUnmodifiableMapView) return _customFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_customFields);
}


/// Create a copy of StudioDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudioDetailCopyWith<_StudioDetail> get copyWith => __$StudioDetailCopyWithImpl<_StudioDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudioDetail&&(identical(other.card, card) || other.card == card)&&const DeepCollectionEquality().equals(other.urls, _urls)&&const DeepCollectionEquality().equals(other.aliases, _aliases)&&(identical(other.details, details) || other.details == details)&&(identical(other.ignoreAutoTag, ignoreAutoTag) || other.ignoreAutoTag == ignoreAutoTag)&&(identical(other.sceneCountAll, sceneCountAll) || other.sceneCountAll == sceneCountAll)&&(identical(other.imageCountAll, imageCountAll) || other.imageCountAll == imageCountAll)&&(identical(other.galleryCountAll, galleryCountAll) || other.galleryCountAll == galleryCountAll)&&(identical(other.performerCountAll, performerCountAll) || other.performerCountAll == performerCountAll)&&(identical(other.groupCountAll, groupCountAll) || other.groupCountAll == groupCountAll)&&const DeepCollectionEquality().equals(other.children, _children)&&const DeepCollectionEquality().equals(other.groups, _groups)&&const DeepCollectionEquality().equals(other.stashIds, _stashIds)&&const DeepCollectionEquality().equals(other.customFields, _customFields));
}


@override
int get hashCode {
    return Object.hash(runtimeType,card,const DeepCollectionEquality().hash(_urls),const DeepCollectionEquality().hash(_aliases),details,ignoreAutoTag,sceneCountAll,imageCountAll,galleryCountAll,performerCountAll,groupCountAll,const DeepCollectionEquality().hash(_children),const DeepCollectionEquality().hash(_groups),const DeepCollectionEquality().hash(_stashIds),const DeepCollectionEquality().hash(_customFields));
}

@override
String toString() {
    return 'StudioDetail(card: $card, urls: $urls, aliases: $aliases, details: $details, ignoreAutoTag: $ignoreAutoTag, sceneCountAll: $sceneCountAll, imageCountAll: $imageCountAll, galleryCountAll: $galleryCountAll, performerCountAll: $performerCountAll, groupCountAll: $groupCountAll, children: $children, groups: $groups, stashIds: $stashIds, customFields: $customFields)';
}


}

/// @nodoc
abstract mixin class _$StudioDetailCopyWith<$Res> implements $StudioDetailCopyWith<$Res> {
  factory _$StudioDetailCopyWith(_StudioDetail value, $Res Function(_StudioDetail) _then) = __$StudioDetailCopyWithImpl;
@override @useResult
$Res call({
 StudioCard card, List<String> urls, List<String> aliases, String? details, bool ignoreAutoTag, int sceneCountAll, int imageCountAll, int galleryCountAll, int performerCountAll, int groupCountAll, List<EntityRef> children, List<EntityRef> groups, List<StashIdLink> stashIds, Map<String, dynamic> customFields
});


@override $StudioCardCopyWith<$Res> get card;

}
/// @nodoc
class __$StudioDetailCopyWithImpl<$Res>
    implements _$StudioDetailCopyWith<$Res> {
  __$StudioDetailCopyWithImpl(this._self, this._then);

  final _StudioDetail _self;
  final $Res Function(_StudioDetail) _then;

/// Create a copy of StudioDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? card = null,Object? urls = null,Object? aliases = null,Object? details = freezed,Object? ignoreAutoTag = null,Object? sceneCountAll = null,Object? imageCountAll = null,Object? galleryCountAll = null,Object? performerCountAll = null,Object? groupCountAll = null,Object? children = null,Object? groups = null,Object? stashIds = null,Object? customFields = null,}) {
  return _then(_StudioDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as StudioCard,urls: null == urls ? _self._urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,aliases: null == aliases ? _self._aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,ignoreAutoTag: null == ignoreAutoTag ? _self.ignoreAutoTag : ignoreAutoTag // ignore: cast_nullable_to_non_nullable
as bool,sceneCountAll: null == sceneCountAll ? _self.sceneCountAll : sceneCountAll // ignore: cast_nullable_to_non_nullable
as int,imageCountAll: null == imageCountAll ? _self.imageCountAll : imageCountAll // ignore: cast_nullable_to_non_nullable
as int,galleryCountAll: null == galleryCountAll ? _self.galleryCountAll : galleryCountAll // ignore: cast_nullable_to_non_nullable
as int,performerCountAll: null == performerCountAll ? _self.performerCountAll : performerCountAll // ignore: cast_nullable_to_non_nullable
as int,groupCountAll: null == groupCountAll ? _self.groupCountAll : groupCountAll // ignore: cast_nullable_to_non_nullable
as int,children: null == children ? _self._children : children // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,stashIds: null == stashIds ? _self._stashIds : stashIds // ignore: cast_nullable_to_non_nullable
as List<StashIdLink>,customFields: null == customFields ? _self._customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

/// Create a copy of StudioDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StudioCardCopyWith<$Res> get card {
  
  return $StudioCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}

// dart format on
