// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tag.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TagCard {

 String get id; String get name;/// Overrides [name] for sorting only.
 String? get sortName; String? get description; bool get favorite; String? get imageUrl; DateTime get createdAt; DateTime get updatedAt; int get sceneCount; int get sceneMarkerCount; int get imageCount; int get galleryCount; int get performerCount; int get studioCount; int get groupCount; int get parentCount; int get childCount;/// Parent tags (the row's "Part of" line, D102.1); up to a few.
 List<EntityRef> get parents;
/// Create a copy of TagCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TagCardCopyWith<TagCard> get copyWith => _$TagCardCopyWithImpl<TagCard>(this as TagCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TagCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TagCard&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.sortName, _this.sortName) || other.sortName == _this.sortName)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.sceneCount, _this.sceneCount) || other.sceneCount == _this.sceneCount)&&(identical(other.sceneMarkerCount, _this.sceneMarkerCount) || other.sceneMarkerCount == _this.sceneMarkerCount)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.galleryCount, _this.galleryCount) || other.galleryCount == _this.galleryCount)&&(identical(other.performerCount, _this.performerCount) || other.performerCount == _this.performerCount)&&(identical(other.studioCount, _this.studioCount) || other.studioCount == _this.studioCount)&&(identical(other.groupCount, _this.groupCount) || other.groupCount == _this.groupCount)&&(identical(other.parentCount, _this.parentCount) || other.parentCount == _this.parentCount)&&(identical(other.childCount, _this.childCount) || other.childCount == _this.childCount)&&const DeepCollectionEquality().equals(other.parents, _this.parents));
}


@override
int get hashCode {
  final _this = this as TagCard;
  return Object.hash(runtimeType,_this.id,_this.name,_this.sortName,_this.description,_this.favorite,_this.imageUrl,_this.createdAt,_this.updatedAt,_this.sceneCount,_this.sceneMarkerCount,_this.imageCount,_this.galleryCount,_this.performerCount,_this.studioCount,_this.groupCount,_this.parentCount,_this.childCount,const DeepCollectionEquality().hash(_this.parents));
}

@override
String toString() {
  final _this = this as TagCard;
  return 'TagCard(id: ${_this.id}, name: ${_this.name}, sortName: ${_this.sortName}, description: ${_this.description}, favorite: ${_this.favorite}, imageUrl: ${_this.imageUrl}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, sceneCount: ${_this.sceneCount}, sceneMarkerCount: ${_this.sceneMarkerCount}, imageCount: ${_this.imageCount}, galleryCount: ${_this.galleryCount}, performerCount: ${_this.performerCount}, studioCount: ${_this.studioCount}, groupCount: ${_this.groupCount}, parentCount: ${_this.parentCount}, childCount: ${_this.childCount}, parents: ${_this.parents})';
}


}

/// @nodoc
abstract mixin class $TagCardCopyWith<$Res>  {
  factory $TagCardCopyWith(TagCard value, $Res Function(TagCard) _then) = _$TagCardCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? sortName, String? description, bool favorite, String? imageUrl, DateTime createdAt, DateTime updatedAt, int sceneCount, int sceneMarkerCount, int imageCount, int galleryCount, int performerCount, int studioCount, int groupCount, int parentCount, int childCount, List<EntityRef> parents
});




}
/// @nodoc
class _$TagCardCopyWithImpl<$Res>
    implements $TagCardCopyWith<$Res> {
  _$TagCardCopyWithImpl(this._self, this._then);

  final TagCard _self;
  final $Res Function(TagCard) _then;

/// Create a copy of TagCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? sortName = freezed,Object? description = freezed,Object? favorite = null,Object? imageUrl = freezed,Object? createdAt = null,Object? updatedAt = null,Object? sceneCount = null,Object? sceneMarkerCount = null,Object? imageCount = null,Object? galleryCount = null,Object? performerCount = null,Object? studioCount = null,Object? groupCount = null,Object? parentCount = null,Object? childCount = null,Object? parents = null,}) {
  return _then(TagCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sortName: freezed == sortName ? _self.sortName : sortName // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sceneCount: null == sceneCount ? _self.sceneCount : sceneCount // ignore: cast_nullable_to_non_nullable
as int,sceneMarkerCount: null == sceneMarkerCount ? _self.sceneMarkerCount : sceneMarkerCount // ignore: cast_nullable_to_non_nullable
as int,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,galleryCount: null == galleryCount ? _self.galleryCount : galleryCount // ignore: cast_nullable_to_non_nullable
as int,performerCount: null == performerCount ? _self.performerCount : performerCount // ignore: cast_nullable_to_non_nullable
as int,studioCount: null == studioCount ? _self.studioCount : studioCount // ignore: cast_nullable_to_non_nullable
as int,groupCount: null == groupCount ? _self.groupCount : groupCount // ignore: cast_nullable_to_non_nullable
as int,parentCount: null == parentCount ? _self.parentCount : parentCount // ignore: cast_nullable_to_non_nullable
as int,childCount: null == childCount ? _self.childCount : childCount // ignore: cast_nullable_to_non_nullable
as int,parents: null == parents ? _self.parents : parents // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,
  ));
}

}


/// Adds pattern-matching-related methods to [TagCard].
extension TagCardPatterns on TagCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TagCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TagCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TagCard value)  $default,){
final _that = this;
switch (_that) {
case _TagCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TagCard value)?  $default,){
final _that = this;
switch (_that) {
case _TagCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? sortName,  String? description,  bool favorite,  String? imageUrl,  DateTime createdAt,  DateTime updatedAt,  int sceneCount,  int sceneMarkerCount,  int imageCount,  int galleryCount,  int performerCount,  int studioCount,  int groupCount,  int parentCount,  int childCount,  List<EntityRef> parents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TagCard() when $default != null:
return $default(_that.id,_that.name,_that.sortName,_that.description,_that.favorite,_that.imageUrl,_that.createdAt,_that.updatedAt,_that.sceneCount,_that.sceneMarkerCount,_that.imageCount,_that.galleryCount,_that.performerCount,_that.studioCount,_that.groupCount,_that.parentCount,_that.childCount,_that.parents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? sortName,  String? description,  bool favorite,  String? imageUrl,  DateTime createdAt,  DateTime updatedAt,  int sceneCount,  int sceneMarkerCount,  int imageCount,  int galleryCount,  int performerCount,  int studioCount,  int groupCount,  int parentCount,  int childCount,  List<EntityRef> parents)  $default,) {final _that = this;
switch (_that) {
case _TagCard():
return $default(_that.id,_that.name,_that.sortName,_that.description,_that.favorite,_that.imageUrl,_that.createdAt,_that.updatedAt,_that.sceneCount,_that.sceneMarkerCount,_that.imageCount,_that.galleryCount,_that.performerCount,_that.studioCount,_that.groupCount,_that.parentCount,_that.childCount,_that.parents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? sortName,  String? description,  bool favorite,  String? imageUrl,  DateTime createdAt,  DateTime updatedAt,  int sceneCount,  int sceneMarkerCount,  int imageCount,  int galleryCount,  int performerCount,  int studioCount,  int groupCount,  int parentCount,  int childCount,  List<EntityRef> parents)?  $default,) {final _that = this;
switch (_that) {
case _TagCard() when $default != null:
return $default(_that.id,_that.name,_that.sortName,_that.description,_that.favorite,_that.imageUrl,_that.createdAt,_that.updatedAt,_that.sceneCount,_that.sceneMarkerCount,_that.imageCount,_that.galleryCount,_that.performerCount,_that.studioCount,_that.groupCount,_that.parentCount,_that.childCount,_that.parents);case _:
  return null;

}
}

}

/// @nodoc


class _TagCard implements TagCard {
  const _TagCard({required this.id, required this.name, this.sortName, this.description, this.favorite = false, this.imageUrl, required this.createdAt, required this.updatedAt, this.sceneCount = 0, this.sceneMarkerCount = 0, this.imageCount = 0, this.galleryCount = 0, this.performerCount = 0, this.studioCount = 0, this.groupCount = 0, this.parentCount = 0, this.childCount = 0,  List<EntityRef> parents = const <EntityRef>[]}): _parents = parents;
  

@override final  String id;
@override final  String name;
/// Overrides [name] for sorting only.
@override final  String? sortName;
@override final  String? description;
@override@JsonKey() final  bool favorite;
@override final  String? imageUrl;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override@JsonKey() final  int sceneCount;
@override@JsonKey() final  int sceneMarkerCount;
@override@JsonKey() final  int imageCount;
@override@JsonKey() final  int galleryCount;
@override@JsonKey() final  int performerCount;
@override@JsonKey() final  int studioCount;
@override@JsonKey() final  int groupCount;
@override@JsonKey() final  int parentCount;
@override@JsonKey() final  int childCount;
/// Parent tags (the row's "Part of" line, D102.1); up to a few.
 final  List<EntityRef> _parents;
/// Parent tags (the row's "Part of" line, D102.1); up to a few.
@override@JsonKey() List<EntityRef> get parents {
  if (_parents is EqualUnmodifiableListView) return _parents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_parents);
}


/// Create a copy of TagCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TagCardCopyWith<_TagCard> get copyWith => __$TagCardCopyWithImpl<_TagCard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TagCard&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.sortName, sortName) || other.sortName == sortName)&&(identical(other.description, description) || other.description == description)&&(identical(other.favorite, favorite) || other.favorite == favorite)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.sceneCount, sceneCount) || other.sceneCount == sceneCount)&&(identical(other.sceneMarkerCount, sceneMarkerCount) || other.sceneMarkerCount == sceneMarkerCount)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.galleryCount, galleryCount) || other.galleryCount == galleryCount)&&(identical(other.performerCount, performerCount) || other.performerCount == performerCount)&&(identical(other.studioCount, studioCount) || other.studioCount == studioCount)&&(identical(other.groupCount, groupCount) || other.groupCount == groupCount)&&(identical(other.parentCount, parentCount) || other.parentCount == parentCount)&&(identical(other.childCount, childCount) || other.childCount == childCount)&&const DeepCollectionEquality().equals(other.parents, _parents));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,sortName,description,favorite,imageUrl,createdAt,updatedAt,sceneCount,sceneMarkerCount,imageCount,galleryCount,performerCount,studioCount,groupCount,parentCount,childCount,const DeepCollectionEquality().hash(_parents));
}

@override
String toString() {
    return 'TagCard(id: $id, name: $name, sortName: $sortName, description: $description, favorite: $favorite, imageUrl: $imageUrl, createdAt: $createdAt, updatedAt: $updatedAt, sceneCount: $sceneCount, sceneMarkerCount: $sceneMarkerCount, imageCount: $imageCount, galleryCount: $galleryCount, performerCount: $performerCount, studioCount: $studioCount, groupCount: $groupCount, parentCount: $parentCount, childCount: $childCount, parents: $parents)';
}


}

/// @nodoc
abstract mixin class _$TagCardCopyWith<$Res> implements $TagCardCopyWith<$Res> {
  factory _$TagCardCopyWith(_TagCard value, $Res Function(_TagCard) _then) = __$TagCardCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? sortName, String? description, bool favorite, String? imageUrl, DateTime createdAt, DateTime updatedAt, int sceneCount, int sceneMarkerCount, int imageCount, int galleryCount, int performerCount, int studioCount, int groupCount, int parentCount, int childCount, List<EntityRef> parents
});




}
/// @nodoc
class __$TagCardCopyWithImpl<$Res>
    implements _$TagCardCopyWith<$Res> {
  __$TagCardCopyWithImpl(this._self, this._then);

  final _TagCard _self;
  final $Res Function(_TagCard) _then;

/// Create a copy of TagCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? sortName = freezed,Object? description = freezed,Object? favorite = null,Object? imageUrl = freezed,Object? createdAt = null,Object? updatedAt = null,Object? sceneCount = null,Object? sceneMarkerCount = null,Object? imageCount = null,Object? galleryCount = null,Object? performerCount = null,Object? studioCount = null,Object? groupCount = null,Object? parentCount = null,Object? childCount = null,Object? parents = null,}) {
  return _then(_TagCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sortName: freezed == sortName ? _self.sortName : sortName // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sceneCount: null == sceneCount ? _self.sceneCount : sceneCount // ignore: cast_nullable_to_non_nullable
as int,sceneMarkerCount: null == sceneMarkerCount ? _self.sceneMarkerCount : sceneMarkerCount // ignore: cast_nullable_to_non_nullable
as int,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,galleryCount: null == galleryCount ? _self.galleryCount : galleryCount // ignore: cast_nullable_to_non_nullable
as int,performerCount: null == performerCount ? _self.performerCount : performerCount // ignore: cast_nullable_to_non_nullable
as int,studioCount: null == studioCount ? _self.studioCount : studioCount // ignore: cast_nullable_to_non_nullable
as int,groupCount: null == groupCount ? _self.groupCount : groupCount // ignore: cast_nullable_to_non_nullable
as int,parentCount: null == parentCount ? _self.parentCount : parentCount // ignore: cast_nullable_to_non_nullable
as int,childCount: null == childCount ? _self.childCount : childCount // ignore: cast_nullable_to_non_nullable
as int,parents: null == parents ? _self._parents : parents // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,
  ));
}


}

/// @nodoc
mixin _$TagDetail {

 TagCard get card; List<String> get aliases; bool get ignoreAutoTag; int get sceneCountAll; int get sceneMarkerCountAll; int get imageCountAll; int get galleryCountAll; int get performerCountAll; int get studioCountAll; int get groupCountAll; List<EntityRef> get parents; List<EntityRef> get children; List<StashIdLink> get stashIds; Map<String, dynamic> get customFields;
/// Create a copy of TagDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TagDetailCopyWith<TagDetail> get copyWith => _$TagDetailCopyWithImpl<TagDetail>(this as TagDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TagDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TagDetail&&(identical(other.card, _this.card) || other.card == _this.card)&&const DeepCollectionEquality().equals(other.aliases, _this.aliases)&&(identical(other.ignoreAutoTag, _this.ignoreAutoTag) || other.ignoreAutoTag == _this.ignoreAutoTag)&&(identical(other.sceneCountAll, _this.sceneCountAll) || other.sceneCountAll == _this.sceneCountAll)&&(identical(other.sceneMarkerCountAll, _this.sceneMarkerCountAll) || other.sceneMarkerCountAll == _this.sceneMarkerCountAll)&&(identical(other.imageCountAll, _this.imageCountAll) || other.imageCountAll == _this.imageCountAll)&&(identical(other.galleryCountAll, _this.galleryCountAll) || other.galleryCountAll == _this.galleryCountAll)&&(identical(other.performerCountAll, _this.performerCountAll) || other.performerCountAll == _this.performerCountAll)&&(identical(other.studioCountAll, _this.studioCountAll) || other.studioCountAll == _this.studioCountAll)&&(identical(other.groupCountAll, _this.groupCountAll) || other.groupCountAll == _this.groupCountAll)&&const DeepCollectionEquality().equals(other.parents, _this.parents)&&const DeepCollectionEquality().equals(other.children, _this.children)&&const DeepCollectionEquality().equals(other.stashIds, _this.stashIds)&&const DeepCollectionEquality().equals(other.customFields, _this.customFields));
}


@override
int get hashCode {
  final _this = this as TagDetail;
  return Object.hash(runtimeType,_this.card,const DeepCollectionEquality().hash(_this.aliases),_this.ignoreAutoTag,_this.sceneCountAll,_this.sceneMarkerCountAll,_this.imageCountAll,_this.galleryCountAll,_this.performerCountAll,_this.studioCountAll,_this.groupCountAll,const DeepCollectionEquality().hash(_this.parents),const DeepCollectionEquality().hash(_this.children),const DeepCollectionEquality().hash(_this.stashIds),const DeepCollectionEquality().hash(_this.customFields));
}

@override
String toString() {
  final _this = this as TagDetail;
  return 'TagDetail(card: ${_this.card}, aliases: ${_this.aliases}, ignoreAutoTag: ${_this.ignoreAutoTag}, sceneCountAll: ${_this.sceneCountAll}, sceneMarkerCountAll: ${_this.sceneMarkerCountAll}, imageCountAll: ${_this.imageCountAll}, galleryCountAll: ${_this.galleryCountAll}, performerCountAll: ${_this.performerCountAll}, studioCountAll: ${_this.studioCountAll}, groupCountAll: ${_this.groupCountAll}, parents: ${_this.parents}, children: ${_this.children}, stashIds: ${_this.stashIds}, customFields: ${_this.customFields})';
}


}

/// @nodoc
abstract mixin class $TagDetailCopyWith<$Res>  {
  factory $TagDetailCopyWith(TagDetail value, $Res Function(TagDetail) _then) = _$TagDetailCopyWithImpl;
@useResult
$Res call({
 TagCard card, List<String> aliases, bool ignoreAutoTag, int sceneCountAll, int sceneMarkerCountAll, int imageCountAll, int galleryCountAll, int performerCountAll, int studioCountAll, int groupCountAll, List<EntityRef> parents, List<EntityRef> children, List<StashIdLink> stashIds, Map<String, dynamic> customFields
});


$TagCardCopyWith<$Res> get card;

}
/// @nodoc
class _$TagDetailCopyWithImpl<$Res>
    implements $TagDetailCopyWith<$Res> {
  _$TagDetailCopyWithImpl(this._self, this._then);

  final TagDetail _self;
  final $Res Function(TagDetail) _then;

/// Create a copy of TagDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? card = null,Object? aliases = null,Object? ignoreAutoTag = null,Object? sceneCountAll = null,Object? sceneMarkerCountAll = null,Object? imageCountAll = null,Object? galleryCountAll = null,Object? performerCountAll = null,Object? studioCountAll = null,Object? groupCountAll = null,Object? parents = null,Object? children = null,Object? stashIds = null,Object? customFields = null,}) {
  return _then(TagDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as TagCard,aliases: null == aliases ? _self.aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,ignoreAutoTag: null == ignoreAutoTag ? _self.ignoreAutoTag : ignoreAutoTag // ignore: cast_nullable_to_non_nullable
as bool,sceneCountAll: null == sceneCountAll ? _self.sceneCountAll : sceneCountAll // ignore: cast_nullable_to_non_nullable
as int,sceneMarkerCountAll: null == sceneMarkerCountAll ? _self.sceneMarkerCountAll : sceneMarkerCountAll // ignore: cast_nullable_to_non_nullable
as int,imageCountAll: null == imageCountAll ? _self.imageCountAll : imageCountAll // ignore: cast_nullable_to_non_nullable
as int,galleryCountAll: null == galleryCountAll ? _self.galleryCountAll : galleryCountAll // ignore: cast_nullable_to_non_nullable
as int,performerCountAll: null == performerCountAll ? _self.performerCountAll : performerCountAll // ignore: cast_nullable_to_non_nullable
as int,studioCountAll: null == studioCountAll ? _self.studioCountAll : studioCountAll // ignore: cast_nullable_to_non_nullable
as int,groupCountAll: null == groupCountAll ? _self.groupCountAll : groupCountAll // ignore: cast_nullable_to_non_nullable
as int,parents: null == parents ? _self.parents : parents // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,children: null == children ? _self.children : children // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,stashIds: null == stashIds ? _self.stashIds : stashIds // ignore: cast_nullable_to_non_nullable
as List<StashIdLink>,customFields: null == customFields ? _self.customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}
/// Create a copy of TagDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TagCardCopyWith<$Res> get card {
  
  return $TagCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}


/// Adds pattern-matching-related methods to [TagDetail].
extension TagDetailPatterns on TagDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TagDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TagDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TagDetail value)  $default,){
final _that = this;
switch (_that) {
case _TagDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TagDetail value)?  $default,){
final _that = this;
switch (_that) {
case _TagDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TagCard card,  List<String> aliases,  bool ignoreAutoTag,  int sceneCountAll,  int sceneMarkerCountAll,  int imageCountAll,  int galleryCountAll,  int performerCountAll,  int studioCountAll,  int groupCountAll,  List<EntityRef> parents,  List<EntityRef> children,  List<StashIdLink> stashIds,  Map<String, dynamic> customFields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TagDetail() when $default != null:
return $default(_that.card,_that.aliases,_that.ignoreAutoTag,_that.sceneCountAll,_that.sceneMarkerCountAll,_that.imageCountAll,_that.galleryCountAll,_that.performerCountAll,_that.studioCountAll,_that.groupCountAll,_that.parents,_that.children,_that.stashIds,_that.customFields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TagCard card,  List<String> aliases,  bool ignoreAutoTag,  int sceneCountAll,  int sceneMarkerCountAll,  int imageCountAll,  int galleryCountAll,  int performerCountAll,  int studioCountAll,  int groupCountAll,  List<EntityRef> parents,  List<EntityRef> children,  List<StashIdLink> stashIds,  Map<String, dynamic> customFields)  $default,) {final _that = this;
switch (_that) {
case _TagDetail():
return $default(_that.card,_that.aliases,_that.ignoreAutoTag,_that.sceneCountAll,_that.sceneMarkerCountAll,_that.imageCountAll,_that.galleryCountAll,_that.performerCountAll,_that.studioCountAll,_that.groupCountAll,_that.parents,_that.children,_that.stashIds,_that.customFields);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TagCard card,  List<String> aliases,  bool ignoreAutoTag,  int sceneCountAll,  int sceneMarkerCountAll,  int imageCountAll,  int galleryCountAll,  int performerCountAll,  int studioCountAll,  int groupCountAll,  List<EntityRef> parents,  List<EntityRef> children,  List<StashIdLink> stashIds,  Map<String, dynamic> customFields)?  $default,) {final _that = this;
switch (_that) {
case _TagDetail() when $default != null:
return $default(_that.card,_that.aliases,_that.ignoreAutoTag,_that.sceneCountAll,_that.sceneMarkerCountAll,_that.imageCountAll,_that.galleryCountAll,_that.performerCountAll,_that.studioCountAll,_that.groupCountAll,_that.parents,_that.children,_that.stashIds,_that.customFields);case _:
  return null;

}
}

}

/// @nodoc


class _TagDetail implements TagDetail {
  const _TagDetail({required this.card,  List<String> aliases = const <String>[], this.ignoreAutoTag = false, this.sceneCountAll = 0, this.sceneMarkerCountAll = 0, this.imageCountAll = 0, this.galleryCountAll = 0, this.performerCountAll = 0, this.studioCountAll = 0, this.groupCountAll = 0,  List<EntityRef> parents = const <EntityRef>[],  List<EntityRef> children = const <EntityRef>[],  List<StashIdLink> stashIds = const <StashIdLink>[],  Map<String, dynamic> customFields = const <String, dynamic>{}}): _aliases = aliases,_parents = parents,_children = children,_stashIds = stashIds,_customFields = customFields;
  

@override final  TagCard card;
 final  List<String> _aliases;
@override@JsonKey() List<String> get aliases {
  if (_aliases is EqualUnmodifiableListView) return _aliases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aliases);
}

@override@JsonKey() final  bool ignoreAutoTag;
@override@JsonKey() final  int sceneCountAll;
@override@JsonKey() final  int sceneMarkerCountAll;
@override@JsonKey() final  int imageCountAll;
@override@JsonKey() final  int galleryCountAll;
@override@JsonKey() final  int performerCountAll;
@override@JsonKey() final  int studioCountAll;
@override@JsonKey() final  int groupCountAll;
 final  List<EntityRef> _parents;
@override@JsonKey() List<EntityRef> get parents {
  if (_parents is EqualUnmodifiableListView) return _parents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_parents);
}

 final  List<EntityRef> _children;
@override@JsonKey() List<EntityRef> get children {
  if (_children is EqualUnmodifiableListView) return _children;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_children);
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


/// Create a copy of TagDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TagDetailCopyWith<_TagDetail> get copyWith => __$TagDetailCopyWithImpl<_TagDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TagDetail&&(identical(other.card, card) || other.card == card)&&const DeepCollectionEquality().equals(other.aliases, _aliases)&&(identical(other.ignoreAutoTag, ignoreAutoTag) || other.ignoreAutoTag == ignoreAutoTag)&&(identical(other.sceneCountAll, sceneCountAll) || other.sceneCountAll == sceneCountAll)&&(identical(other.sceneMarkerCountAll, sceneMarkerCountAll) || other.sceneMarkerCountAll == sceneMarkerCountAll)&&(identical(other.imageCountAll, imageCountAll) || other.imageCountAll == imageCountAll)&&(identical(other.galleryCountAll, galleryCountAll) || other.galleryCountAll == galleryCountAll)&&(identical(other.performerCountAll, performerCountAll) || other.performerCountAll == performerCountAll)&&(identical(other.studioCountAll, studioCountAll) || other.studioCountAll == studioCountAll)&&(identical(other.groupCountAll, groupCountAll) || other.groupCountAll == groupCountAll)&&const DeepCollectionEquality().equals(other.parents, _parents)&&const DeepCollectionEquality().equals(other.children, _children)&&const DeepCollectionEquality().equals(other.stashIds, _stashIds)&&const DeepCollectionEquality().equals(other.customFields, _customFields));
}


@override
int get hashCode {
    return Object.hash(runtimeType,card,const DeepCollectionEquality().hash(_aliases),ignoreAutoTag,sceneCountAll,sceneMarkerCountAll,imageCountAll,galleryCountAll,performerCountAll,studioCountAll,groupCountAll,const DeepCollectionEquality().hash(_parents),const DeepCollectionEquality().hash(_children),const DeepCollectionEquality().hash(_stashIds),const DeepCollectionEquality().hash(_customFields));
}

@override
String toString() {
    return 'TagDetail(card: $card, aliases: $aliases, ignoreAutoTag: $ignoreAutoTag, sceneCountAll: $sceneCountAll, sceneMarkerCountAll: $sceneMarkerCountAll, imageCountAll: $imageCountAll, galleryCountAll: $galleryCountAll, performerCountAll: $performerCountAll, studioCountAll: $studioCountAll, groupCountAll: $groupCountAll, parents: $parents, children: $children, stashIds: $stashIds, customFields: $customFields)';
}


}

/// @nodoc
abstract mixin class _$TagDetailCopyWith<$Res> implements $TagDetailCopyWith<$Res> {
  factory _$TagDetailCopyWith(_TagDetail value, $Res Function(_TagDetail) _then) = __$TagDetailCopyWithImpl;
@override @useResult
$Res call({
 TagCard card, List<String> aliases, bool ignoreAutoTag, int sceneCountAll, int sceneMarkerCountAll, int imageCountAll, int galleryCountAll, int performerCountAll, int studioCountAll, int groupCountAll, List<EntityRef> parents, List<EntityRef> children, List<StashIdLink> stashIds, Map<String, dynamic> customFields
});


@override $TagCardCopyWith<$Res> get card;

}
/// @nodoc
class __$TagDetailCopyWithImpl<$Res>
    implements _$TagDetailCopyWith<$Res> {
  __$TagDetailCopyWithImpl(this._self, this._then);

  final _TagDetail _self;
  final $Res Function(_TagDetail) _then;

/// Create a copy of TagDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? card = null,Object? aliases = null,Object? ignoreAutoTag = null,Object? sceneCountAll = null,Object? sceneMarkerCountAll = null,Object? imageCountAll = null,Object? galleryCountAll = null,Object? performerCountAll = null,Object? studioCountAll = null,Object? groupCountAll = null,Object? parents = null,Object? children = null,Object? stashIds = null,Object? customFields = null,}) {
  return _then(_TagDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as TagCard,aliases: null == aliases ? _self._aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,ignoreAutoTag: null == ignoreAutoTag ? _self.ignoreAutoTag : ignoreAutoTag // ignore: cast_nullable_to_non_nullable
as bool,sceneCountAll: null == sceneCountAll ? _self.sceneCountAll : sceneCountAll // ignore: cast_nullable_to_non_nullable
as int,sceneMarkerCountAll: null == sceneMarkerCountAll ? _self.sceneMarkerCountAll : sceneMarkerCountAll // ignore: cast_nullable_to_non_nullable
as int,imageCountAll: null == imageCountAll ? _self.imageCountAll : imageCountAll // ignore: cast_nullable_to_non_nullable
as int,galleryCountAll: null == galleryCountAll ? _self.galleryCountAll : galleryCountAll // ignore: cast_nullable_to_non_nullable
as int,performerCountAll: null == performerCountAll ? _self.performerCountAll : performerCountAll // ignore: cast_nullable_to_non_nullable
as int,studioCountAll: null == studioCountAll ? _self.studioCountAll : studioCountAll // ignore: cast_nullable_to_non_nullable
as int,groupCountAll: null == groupCountAll ? _self.groupCountAll : groupCountAll // ignore: cast_nullable_to_non_nullable
as int,parents: null == parents ? _self._parents : parents // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,children: null == children ? _self._children : children // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,stashIds: null == stashIds ? _self._stashIds : stashIds // ignore: cast_nullable_to_non_nullable
as List<StashIdLink>,customFields: null == customFields ? _self._customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

/// Create a copy of TagDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TagCardCopyWith<$Res> get card {
  
  return $TagCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}

// dart format on
