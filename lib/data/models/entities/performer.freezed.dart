// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'performer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PerformerCard {

 String get id; String get name; String? get disambiguation;/// Server enum name (`FEMALE`, `MALE`, ...).
 String? get gender; bool get favorite; int? get rating100; PartialDate? get birthdate; PartialDate? get deathDate; String? get country; String? get imageUrl; int get oCounter; int get sceneCount; int get imageCount; int get galleryCount; int get groupCount; int get performerCount; DateTime get createdAt; DateTime get updatedAt; List<EntityRef> get tags;
/// Create a copy of PerformerCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PerformerCardCopyWith<PerformerCard> get copyWith => _$PerformerCardCopyWithImpl<PerformerCard>(this as PerformerCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PerformerCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PerformerCard&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.disambiguation, _this.disambiguation) || other.disambiguation == _this.disambiguation)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite)&&(identical(other.rating100, _this.rating100) || other.rating100 == _this.rating100)&&(identical(other.birthdate, _this.birthdate) || other.birthdate == _this.birthdate)&&(identical(other.deathDate, _this.deathDate) || other.deathDate == _this.deathDate)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.oCounter, _this.oCounter) || other.oCounter == _this.oCounter)&&(identical(other.sceneCount, _this.sceneCount) || other.sceneCount == _this.sceneCount)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.galleryCount, _this.galleryCount) || other.galleryCount == _this.galleryCount)&&(identical(other.groupCount, _this.groupCount) || other.groupCount == _this.groupCount)&&(identical(other.performerCount, _this.performerCount) || other.performerCount == _this.performerCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&const DeepCollectionEquality().equals(other.tags, _this.tags));
}


@override
int get hashCode {
  final _this = this as PerformerCard;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.disambiguation,_this.gender,_this.favorite,_this.rating100,_this.birthdate,_this.deathDate,_this.country,_this.imageUrl,_this.oCounter,_this.sceneCount,_this.imageCount,_this.galleryCount,_this.groupCount,_this.performerCount,_this.createdAt,_this.updatedAt,const DeepCollectionEquality().hash(_this.tags)]);
}

@override
String toString() {
  final _this = this as PerformerCard;
  return 'PerformerCard(id: ${_this.id}, name: ${_this.name}, disambiguation: ${_this.disambiguation}, gender: ${_this.gender}, favorite: ${_this.favorite}, rating100: ${_this.rating100}, birthdate: ${_this.birthdate}, deathDate: ${_this.deathDate}, country: ${_this.country}, imageUrl: ${_this.imageUrl}, oCounter: ${_this.oCounter}, sceneCount: ${_this.sceneCount}, imageCount: ${_this.imageCount}, galleryCount: ${_this.galleryCount}, groupCount: ${_this.groupCount}, performerCount: ${_this.performerCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, tags: ${_this.tags})';
}


}

/// @nodoc
abstract mixin class $PerformerCardCopyWith<$Res>  {
  factory $PerformerCardCopyWith(PerformerCard value, $Res Function(PerformerCard) _then) = _$PerformerCardCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? disambiguation, String? gender, bool favorite, int? rating100, PartialDate? birthdate, PartialDate? deathDate, String? country, String? imageUrl, int oCounter, int sceneCount, int imageCount, int galleryCount, int groupCount, int performerCount, DateTime createdAt, DateTime updatedAt, List<EntityRef> tags
});


$PartialDateCopyWith<$Res>? get birthdate;$PartialDateCopyWith<$Res>? get deathDate;

}
/// @nodoc
class _$PerformerCardCopyWithImpl<$Res>
    implements $PerformerCardCopyWith<$Res> {
  _$PerformerCardCopyWithImpl(this._self, this._then);

  final PerformerCard _self;
  final $Res Function(PerformerCard) _then;

/// Create a copy of PerformerCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? disambiguation = freezed,Object? gender = freezed,Object? favorite = null,Object? rating100 = freezed,Object? birthdate = freezed,Object? deathDate = freezed,Object? country = freezed,Object? imageUrl = freezed,Object? oCounter = null,Object? sceneCount = null,Object? imageCount = null,Object? galleryCount = null,Object? groupCount = null,Object? performerCount = null,Object? createdAt = null,Object? updatedAt = null,Object? tags = null,}) {
  return _then(PerformerCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,disambiguation: freezed == disambiguation ? _self.disambiguation : disambiguation // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,rating100: freezed == rating100 ? _self.rating100 : rating100 // ignore: cast_nullable_to_non_nullable
as int?,birthdate: freezed == birthdate ? _self.birthdate : birthdate // ignore: cast_nullable_to_non_nullable
as PartialDate?,deathDate: freezed == deathDate ? _self.deathDate : deathDate // ignore: cast_nullable_to_non_nullable
as PartialDate?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,oCounter: null == oCounter ? _self.oCounter : oCounter // ignore: cast_nullable_to_non_nullable
as int,sceneCount: null == sceneCount ? _self.sceneCount : sceneCount // ignore: cast_nullable_to_non_nullable
as int,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,galleryCount: null == galleryCount ? _self.galleryCount : galleryCount // ignore: cast_nullable_to_non_nullable
as int,groupCount: null == groupCount ? _self.groupCount : groupCount // ignore: cast_nullable_to_non_nullable
as int,performerCount: null == performerCount ? _self.performerCount : performerCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,
  ));
}
/// Create a copy of PerformerCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartialDateCopyWith<$Res>? get birthdate {
    if (_self.birthdate == null) {
    return null;
  }

  return $PartialDateCopyWith<$Res>(_self.birthdate!, (value) {
    return _then(_self.copyWith(birthdate: value));
  });
}/// Create a copy of PerformerCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartialDateCopyWith<$Res>? get deathDate {
    if (_self.deathDate == null) {
    return null;
  }

  return $PartialDateCopyWith<$Res>(_self.deathDate!, (value) {
    return _then(_self.copyWith(deathDate: value));
  });
}
}


/// Adds pattern-matching-related methods to [PerformerCard].
extension PerformerCardPatterns on PerformerCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PerformerCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PerformerCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PerformerCard value)  $default,){
final _that = this;
switch (_that) {
case _PerformerCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PerformerCard value)?  $default,){
final _that = this;
switch (_that) {
case _PerformerCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? disambiguation,  String? gender,  bool favorite,  int? rating100,  PartialDate? birthdate,  PartialDate? deathDate,  String? country,  String? imageUrl,  int oCounter,  int sceneCount,  int imageCount,  int galleryCount,  int groupCount,  int performerCount,  DateTime createdAt,  DateTime updatedAt,  List<EntityRef> tags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PerformerCard() when $default != null:
return $default(_that.id,_that.name,_that.disambiguation,_that.gender,_that.favorite,_that.rating100,_that.birthdate,_that.deathDate,_that.country,_that.imageUrl,_that.oCounter,_that.sceneCount,_that.imageCount,_that.galleryCount,_that.groupCount,_that.performerCount,_that.createdAt,_that.updatedAt,_that.tags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? disambiguation,  String? gender,  bool favorite,  int? rating100,  PartialDate? birthdate,  PartialDate? deathDate,  String? country,  String? imageUrl,  int oCounter,  int sceneCount,  int imageCount,  int galleryCount,  int groupCount,  int performerCount,  DateTime createdAt,  DateTime updatedAt,  List<EntityRef> tags)  $default,) {final _that = this;
switch (_that) {
case _PerformerCard():
return $default(_that.id,_that.name,_that.disambiguation,_that.gender,_that.favorite,_that.rating100,_that.birthdate,_that.deathDate,_that.country,_that.imageUrl,_that.oCounter,_that.sceneCount,_that.imageCount,_that.galleryCount,_that.groupCount,_that.performerCount,_that.createdAt,_that.updatedAt,_that.tags);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? disambiguation,  String? gender,  bool favorite,  int? rating100,  PartialDate? birthdate,  PartialDate? deathDate,  String? country,  String? imageUrl,  int oCounter,  int sceneCount,  int imageCount,  int galleryCount,  int groupCount,  int performerCount,  DateTime createdAt,  DateTime updatedAt,  List<EntityRef> tags)?  $default,) {final _that = this;
switch (_that) {
case _PerformerCard() when $default != null:
return $default(_that.id,_that.name,_that.disambiguation,_that.gender,_that.favorite,_that.rating100,_that.birthdate,_that.deathDate,_that.country,_that.imageUrl,_that.oCounter,_that.sceneCount,_that.imageCount,_that.galleryCount,_that.groupCount,_that.performerCount,_that.createdAt,_that.updatedAt,_that.tags);case _:
  return null;

}
}

}

/// @nodoc


class _PerformerCard implements PerformerCard {
  const _PerformerCard({required this.id, required this.name, this.disambiguation, this.gender, this.favorite = false, this.rating100, this.birthdate, this.deathDate, this.country, this.imageUrl, this.oCounter = 0, this.sceneCount = 0, this.imageCount = 0, this.galleryCount = 0, this.groupCount = 0, this.performerCount = 0, required this.createdAt, required this.updatedAt,  List<EntityRef> tags = const <EntityRef>[]}): _tags = tags;
  

@override final  String id;
@override final  String name;
@override final  String? disambiguation;
/// Server enum name (`FEMALE`, `MALE`, ...).
@override final  String? gender;
@override@JsonKey() final  bool favorite;
@override final  int? rating100;
@override final  PartialDate? birthdate;
@override final  PartialDate? deathDate;
@override final  String? country;
@override final  String? imageUrl;
@override@JsonKey() final  int oCounter;
@override@JsonKey() final  int sceneCount;
@override@JsonKey() final  int imageCount;
@override@JsonKey() final  int galleryCount;
@override@JsonKey() final  int groupCount;
@override@JsonKey() final  int performerCount;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
 final  List<EntityRef> _tags;
@override@JsonKey() List<EntityRef> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of PerformerCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PerformerCardCopyWith<_PerformerCard> get copyWith => __$PerformerCardCopyWithImpl<_PerformerCard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PerformerCard&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.disambiguation, disambiguation) || other.disambiguation == disambiguation)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.favorite, favorite) || other.favorite == favorite)&&(identical(other.rating100, rating100) || other.rating100 == rating100)&&(identical(other.birthdate, birthdate) || other.birthdate == birthdate)&&(identical(other.deathDate, deathDate) || other.deathDate == deathDate)&&(identical(other.country, country) || other.country == country)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.oCounter, oCounter) || other.oCounter == oCounter)&&(identical(other.sceneCount, sceneCount) || other.sceneCount == sceneCount)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.galleryCount, galleryCount) || other.galleryCount == galleryCount)&&(identical(other.groupCount, groupCount) || other.groupCount == groupCount)&&(identical(other.performerCount, performerCount) || other.performerCount == performerCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.tags, _tags));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,disambiguation,gender,favorite,rating100,birthdate,deathDate,country,imageUrl,oCounter,sceneCount,imageCount,galleryCount,groupCount,performerCount,createdAt,updatedAt,const DeepCollectionEquality().hash(_tags)]);
}

@override
String toString() {
    return 'PerformerCard(id: $id, name: $name, disambiguation: $disambiguation, gender: $gender, favorite: $favorite, rating100: $rating100, birthdate: $birthdate, deathDate: $deathDate, country: $country, imageUrl: $imageUrl, oCounter: $oCounter, sceneCount: $sceneCount, imageCount: $imageCount, galleryCount: $galleryCount, groupCount: $groupCount, performerCount: $performerCount, createdAt: $createdAt, updatedAt: $updatedAt, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$PerformerCardCopyWith<$Res> implements $PerformerCardCopyWith<$Res> {
  factory _$PerformerCardCopyWith(_PerformerCard value, $Res Function(_PerformerCard) _then) = __$PerformerCardCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? disambiguation, String? gender, bool favorite, int? rating100, PartialDate? birthdate, PartialDate? deathDate, String? country, String? imageUrl, int oCounter, int sceneCount, int imageCount, int galleryCount, int groupCount, int performerCount, DateTime createdAt, DateTime updatedAt, List<EntityRef> tags
});


@override $PartialDateCopyWith<$Res>? get birthdate;@override $PartialDateCopyWith<$Res>? get deathDate;

}
/// @nodoc
class __$PerformerCardCopyWithImpl<$Res>
    implements _$PerformerCardCopyWith<$Res> {
  __$PerformerCardCopyWithImpl(this._self, this._then);

  final _PerformerCard _self;
  final $Res Function(_PerformerCard) _then;

/// Create a copy of PerformerCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? disambiguation = freezed,Object? gender = freezed,Object? favorite = null,Object? rating100 = freezed,Object? birthdate = freezed,Object? deathDate = freezed,Object? country = freezed,Object? imageUrl = freezed,Object? oCounter = null,Object? sceneCount = null,Object? imageCount = null,Object? galleryCount = null,Object? groupCount = null,Object? performerCount = null,Object? createdAt = null,Object? updatedAt = null,Object? tags = null,}) {
  return _then(_PerformerCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,disambiguation: freezed == disambiguation ? _self.disambiguation : disambiguation // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,rating100: freezed == rating100 ? _self.rating100 : rating100 // ignore: cast_nullable_to_non_nullable
as int?,birthdate: freezed == birthdate ? _self.birthdate : birthdate // ignore: cast_nullable_to_non_nullable
as PartialDate?,deathDate: freezed == deathDate ? _self.deathDate : deathDate // ignore: cast_nullable_to_non_nullable
as PartialDate?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,oCounter: null == oCounter ? _self.oCounter : oCounter // ignore: cast_nullable_to_non_nullable
as int,sceneCount: null == sceneCount ? _self.sceneCount : sceneCount // ignore: cast_nullable_to_non_nullable
as int,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,galleryCount: null == galleryCount ? _self.galleryCount : galleryCount // ignore: cast_nullable_to_non_nullable
as int,groupCount: null == groupCount ? _self.groupCount : groupCount // ignore: cast_nullable_to_non_nullable
as int,performerCount: null == performerCount ? _self.performerCount : performerCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,
  ));
}

/// Create a copy of PerformerCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartialDateCopyWith<$Res>? get birthdate {
    if (_self.birthdate == null) {
    return null;
  }

  return $PartialDateCopyWith<$Res>(_self.birthdate!, (value) {
    return _then(_self.copyWith(birthdate: value));
  });
}/// Create a copy of PerformerCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartialDateCopyWith<$Res>? get deathDate {
    if (_self.deathDate == null) {
    return null;
  }

  return $PartialDateCopyWith<$Res>(_self.deathDate!, (value) {
    return _then(_self.copyWith(deathDate: value));
  });
}
}

/// @nodoc
mixin _$PerformerDetail {

/// Card fields; on a detail response tags carry images.
 PerformerCard get card; List<String> get urls; List<String> get aliases; String? get ethnicity; String? get eyeColor; String? get hairColor; int? get heightCm; int? get weightKg; String? get measurements; String? get fakeTits; double? get penisLengthCm;/// Server enum name (`CUT` / `UNCUT`).
 String? get circumcised; PartialDate? get careerStart; PartialDate? get careerEnd; String? get tattoos; String? get piercings; String? get details; bool get ignoreAutoTag; List<EntityRef> get groups; List<StashIdLink> get stashIds; Map<String, dynamic> get customFields;
/// Create a copy of PerformerDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PerformerDetailCopyWith<PerformerDetail> get copyWith => _$PerformerDetailCopyWithImpl<PerformerDetail>(this as PerformerDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PerformerDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PerformerDetail&&(identical(other.card, _this.card) || other.card == _this.card)&&const DeepCollectionEquality().equals(other.urls, _this.urls)&&const DeepCollectionEquality().equals(other.aliases, _this.aliases)&&(identical(other.ethnicity, _this.ethnicity) || other.ethnicity == _this.ethnicity)&&(identical(other.eyeColor, _this.eyeColor) || other.eyeColor == _this.eyeColor)&&(identical(other.hairColor, _this.hairColor) || other.hairColor == _this.hairColor)&&(identical(other.heightCm, _this.heightCm) || other.heightCm == _this.heightCm)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.measurements, _this.measurements) || other.measurements == _this.measurements)&&(identical(other.fakeTits, _this.fakeTits) || other.fakeTits == _this.fakeTits)&&(identical(other.penisLengthCm, _this.penisLengthCm) || other.penisLengthCm == _this.penisLengthCm)&&(identical(other.circumcised, _this.circumcised) || other.circumcised == _this.circumcised)&&(identical(other.careerStart, _this.careerStart) || other.careerStart == _this.careerStart)&&(identical(other.careerEnd, _this.careerEnd) || other.careerEnd == _this.careerEnd)&&(identical(other.tattoos, _this.tattoos) || other.tattoos == _this.tattoos)&&(identical(other.piercings, _this.piercings) || other.piercings == _this.piercings)&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.ignoreAutoTag, _this.ignoreAutoTag) || other.ignoreAutoTag == _this.ignoreAutoTag)&&const DeepCollectionEquality().equals(other.groups, _this.groups)&&const DeepCollectionEquality().equals(other.stashIds, _this.stashIds)&&const DeepCollectionEquality().equals(other.customFields, _this.customFields));
}


@override
int get hashCode {
  final _this = this as PerformerDetail;
  return Object.hashAll([runtimeType,_this.card,const DeepCollectionEquality().hash(_this.urls),const DeepCollectionEquality().hash(_this.aliases),_this.ethnicity,_this.eyeColor,_this.hairColor,_this.heightCm,_this.weightKg,_this.measurements,_this.fakeTits,_this.penisLengthCm,_this.circumcised,_this.careerStart,_this.careerEnd,_this.tattoos,_this.piercings,_this.details,_this.ignoreAutoTag,const DeepCollectionEquality().hash(_this.groups),const DeepCollectionEquality().hash(_this.stashIds),const DeepCollectionEquality().hash(_this.customFields)]);
}

@override
String toString() {
  final _this = this as PerformerDetail;
  return 'PerformerDetail(card: ${_this.card}, urls: ${_this.urls}, aliases: ${_this.aliases}, ethnicity: ${_this.ethnicity}, eyeColor: ${_this.eyeColor}, hairColor: ${_this.hairColor}, heightCm: ${_this.heightCm}, weightKg: ${_this.weightKg}, measurements: ${_this.measurements}, fakeTits: ${_this.fakeTits}, penisLengthCm: ${_this.penisLengthCm}, circumcised: ${_this.circumcised}, careerStart: ${_this.careerStart}, careerEnd: ${_this.careerEnd}, tattoos: ${_this.tattoos}, piercings: ${_this.piercings}, details: ${_this.details}, ignoreAutoTag: ${_this.ignoreAutoTag}, groups: ${_this.groups}, stashIds: ${_this.stashIds}, customFields: ${_this.customFields})';
}


}

/// @nodoc
abstract mixin class $PerformerDetailCopyWith<$Res>  {
  factory $PerformerDetailCopyWith(PerformerDetail value, $Res Function(PerformerDetail) _then) = _$PerformerDetailCopyWithImpl;
@useResult
$Res call({
 PerformerCard card, List<String> urls, List<String> aliases, String? ethnicity, String? eyeColor, String? hairColor, int? heightCm, int? weightKg, String? measurements, String? fakeTits, double? penisLengthCm, String? circumcised, PartialDate? careerStart, PartialDate? careerEnd, String? tattoos, String? piercings, String? details, bool ignoreAutoTag, List<EntityRef> groups, List<StashIdLink> stashIds, Map<String, dynamic> customFields
});


$PerformerCardCopyWith<$Res> get card;$PartialDateCopyWith<$Res>? get careerStart;$PartialDateCopyWith<$Res>? get careerEnd;

}
/// @nodoc
class _$PerformerDetailCopyWithImpl<$Res>
    implements $PerformerDetailCopyWith<$Res> {
  _$PerformerDetailCopyWithImpl(this._self, this._then);

  final PerformerDetail _self;
  final $Res Function(PerformerDetail) _then;

/// Create a copy of PerformerDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? card = null,Object? urls = null,Object? aliases = null,Object? ethnicity = freezed,Object? eyeColor = freezed,Object? hairColor = freezed,Object? heightCm = freezed,Object? weightKg = freezed,Object? measurements = freezed,Object? fakeTits = freezed,Object? penisLengthCm = freezed,Object? circumcised = freezed,Object? careerStart = freezed,Object? careerEnd = freezed,Object? tattoos = freezed,Object? piercings = freezed,Object? details = freezed,Object? ignoreAutoTag = null,Object? groups = null,Object? stashIds = null,Object? customFields = null,}) {
  return _then(PerformerDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as PerformerCard,urls: null == urls ? _self.urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,aliases: null == aliases ? _self.aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,ethnicity: freezed == ethnicity ? _self.ethnicity : ethnicity // ignore: cast_nullable_to_non_nullable
as String?,eyeColor: freezed == eyeColor ? _self.eyeColor : eyeColor // ignore: cast_nullable_to_non_nullable
as String?,hairColor: freezed == hairColor ? _self.hairColor : hairColor // ignore: cast_nullable_to_non_nullable
as String?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as int?,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as int?,measurements: freezed == measurements ? _self.measurements : measurements // ignore: cast_nullable_to_non_nullable
as String?,fakeTits: freezed == fakeTits ? _self.fakeTits : fakeTits // ignore: cast_nullable_to_non_nullable
as String?,penisLengthCm: freezed == penisLengthCm ? _self.penisLengthCm : penisLengthCm // ignore: cast_nullable_to_non_nullable
as double?,circumcised: freezed == circumcised ? _self.circumcised : circumcised // ignore: cast_nullable_to_non_nullable
as String?,careerStart: freezed == careerStart ? _self.careerStart : careerStart // ignore: cast_nullable_to_non_nullable
as PartialDate?,careerEnd: freezed == careerEnd ? _self.careerEnd : careerEnd // ignore: cast_nullable_to_non_nullable
as PartialDate?,tattoos: freezed == tattoos ? _self.tattoos : tattoos // ignore: cast_nullable_to_non_nullable
as String?,piercings: freezed == piercings ? _self.piercings : piercings // ignore: cast_nullable_to_non_nullable
as String?,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,ignoreAutoTag: null == ignoreAutoTag ? _self.ignoreAutoTag : ignoreAutoTag // ignore: cast_nullable_to_non_nullable
as bool,groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,stashIds: null == stashIds ? _self.stashIds : stashIds // ignore: cast_nullable_to_non_nullable
as List<StashIdLink>,customFields: null == customFields ? _self.customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}
/// Create a copy of PerformerDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PerformerCardCopyWith<$Res> get card {
  
  return $PerformerCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}/// Create a copy of PerformerDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartialDateCopyWith<$Res>? get careerStart {
    if (_self.careerStart == null) {
    return null;
  }

  return $PartialDateCopyWith<$Res>(_self.careerStart!, (value) {
    return _then(_self.copyWith(careerStart: value));
  });
}/// Create a copy of PerformerDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartialDateCopyWith<$Res>? get careerEnd {
    if (_self.careerEnd == null) {
    return null;
  }

  return $PartialDateCopyWith<$Res>(_self.careerEnd!, (value) {
    return _then(_self.copyWith(careerEnd: value));
  });
}
}


/// Adds pattern-matching-related methods to [PerformerDetail].
extension PerformerDetailPatterns on PerformerDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PerformerDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PerformerDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PerformerDetail value)  $default,){
final _that = this;
switch (_that) {
case _PerformerDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PerformerDetail value)?  $default,){
final _that = this;
switch (_that) {
case _PerformerDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PerformerCard card,  List<String> urls,  List<String> aliases,  String? ethnicity,  String? eyeColor,  String? hairColor,  int? heightCm,  int? weightKg,  String? measurements,  String? fakeTits,  double? penisLengthCm,  String? circumcised,  PartialDate? careerStart,  PartialDate? careerEnd,  String? tattoos,  String? piercings,  String? details,  bool ignoreAutoTag,  List<EntityRef> groups,  List<StashIdLink> stashIds,  Map<String, dynamic> customFields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PerformerDetail() when $default != null:
return $default(_that.card,_that.urls,_that.aliases,_that.ethnicity,_that.eyeColor,_that.hairColor,_that.heightCm,_that.weightKg,_that.measurements,_that.fakeTits,_that.penisLengthCm,_that.circumcised,_that.careerStart,_that.careerEnd,_that.tattoos,_that.piercings,_that.details,_that.ignoreAutoTag,_that.groups,_that.stashIds,_that.customFields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PerformerCard card,  List<String> urls,  List<String> aliases,  String? ethnicity,  String? eyeColor,  String? hairColor,  int? heightCm,  int? weightKg,  String? measurements,  String? fakeTits,  double? penisLengthCm,  String? circumcised,  PartialDate? careerStart,  PartialDate? careerEnd,  String? tattoos,  String? piercings,  String? details,  bool ignoreAutoTag,  List<EntityRef> groups,  List<StashIdLink> stashIds,  Map<String, dynamic> customFields)  $default,) {final _that = this;
switch (_that) {
case _PerformerDetail():
return $default(_that.card,_that.urls,_that.aliases,_that.ethnicity,_that.eyeColor,_that.hairColor,_that.heightCm,_that.weightKg,_that.measurements,_that.fakeTits,_that.penisLengthCm,_that.circumcised,_that.careerStart,_that.careerEnd,_that.tattoos,_that.piercings,_that.details,_that.ignoreAutoTag,_that.groups,_that.stashIds,_that.customFields);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PerformerCard card,  List<String> urls,  List<String> aliases,  String? ethnicity,  String? eyeColor,  String? hairColor,  int? heightCm,  int? weightKg,  String? measurements,  String? fakeTits,  double? penisLengthCm,  String? circumcised,  PartialDate? careerStart,  PartialDate? careerEnd,  String? tattoos,  String? piercings,  String? details,  bool ignoreAutoTag,  List<EntityRef> groups,  List<StashIdLink> stashIds,  Map<String, dynamic> customFields)?  $default,) {final _that = this;
switch (_that) {
case _PerformerDetail() when $default != null:
return $default(_that.card,_that.urls,_that.aliases,_that.ethnicity,_that.eyeColor,_that.hairColor,_that.heightCm,_that.weightKg,_that.measurements,_that.fakeTits,_that.penisLengthCm,_that.circumcised,_that.careerStart,_that.careerEnd,_that.tattoos,_that.piercings,_that.details,_that.ignoreAutoTag,_that.groups,_that.stashIds,_that.customFields);case _:
  return null;

}
}

}

/// @nodoc


class _PerformerDetail implements PerformerDetail {
  const _PerformerDetail({required this.card,  List<String> urls = const <String>[],  List<String> aliases = const <String>[], this.ethnicity, this.eyeColor, this.hairColor, this.heightCm, this.weightKg, this.measurements, this.fakeTits, this.penisLengthCm, this.circumcised, this.careerStart, this.careerEnd, this.tattoos, this.piercings, this.details, this.ignoreAutoTag = false,  List<EntityRef> groups = const <EntityRef>[],  List<StashIdLink> stashIds = const <StashIdLink>[],  Map<String, dynamic> customFields = const <String, dynamic>{}}): _urls = urls,_aliases = aliases,_groups = groups,_stashIds = stashIds,_customFields = customFields;
  

/// Card fields; on a detail response tags carry images.
@override final  PerformerCard card;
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

@override final  String? ethnicity;
@override final  String? eyeColor;
@override final  String? hairColor;
@override final  int? heightCm;
@override final  int? weightKg;
@override final  String? measurements;
@override final  String? fakeTits;
@override final  double? penisLengthCm;
/// Server enum name (`CUT` / `UNCUT`).
@override final  String? circumcised;
@override final  PartialDate? careerStart;
@override final  PartialDate? careerEnd;
@override final  String? tattoos;
@override final  String? piercings;
@override final  String? details;
@override@JsonKey() final  bool ignoreAutoTag;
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


/// Create a copy of PerformerDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PerformerDetailCopyWith<_PerformerDetail> get copyWith => __$PerformerDetailCopyWithImpl<_PerformerDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PerformerDetail&&(identical(other.card, card) || other.card == card)&&const DeepCollectionEquality().equals(other.urls, _urls)&&const DeepCollectionEquality().equals(other.aliases, _aliases)&&(identical(other.ethnicity, ethnicity) || other.ethnicity == ethnicity)&&(identical(other.eyeColor, eyeColor) || other.eyeColor == eyeColor)&&(identical(other.hairColor, hairColor) || other.hairColor == hairColor)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.measurements, measurements) || other.measurements == measurements)&&(identical(other.fakeTits, fakeTits) || other.fakeTits == fakeTits)&&(identical(other.penisLengthCm, penisLengthCm) || other.penisLengthCm == penisLengthCm)&&(identical(other.circumcised, circumcised) || other.circumcised == circumcised)&&(identical(other.careerStart, careerStart) || other.careerStart == careerStart)&&(identical(other.careerEnd, careerEnd) || other.careerEnd == careerEnd)&&(identical(other.tattoos, tattoos) || other.tattoos == tattoos)&&(identical(other.piercings, piercings) || other.piercings == piercings)&&(identical(other.details, details) || other.details == details)&&(identical(other.ignoreAutoTag, ignoreAutoTag) || other.ignoreAutoTag == ignoreAutoTag)&&const DeepCollectionEquality().equals(other.groups, _groups)&&const DeepCollectionEquality().equals(other.stashIds, _stashIds)&&const DeepCollectionEquality().equals(other.customFields, _customFields));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,card,const DeepCollectionEquality().hash(_urls),const DeepCollectionEquality().hash(_aliases),ethnicity,eyeColor,hairColor,heightCm,weightKg,measurements,fakeTits,penisLengthCm,circumcised,careerStart,careerEnd,tattoos,piercings,details,ignoreAutoTag,const DeepCollectionEquality().hash(_groups),const DeepCollectionEquality().hash(_stashIds),const DeepCollectionEquality().hash(_customFields)]);
}

@override
String toString() {
    return 'PerformerDetail(card: $card, urls: $urls, aliases: $aliases, ethnicity: $ethnicity, eyeColor: $eyeColor, hairColor: $hairColor, heightCm: $heightCm, weightKg: $weightKg, measurements: $measurements, fakeTits: $fakeTits, penisLengthCm: $penisLengthCm, circumcised: $circumcised, careerStart: $careerStart, careerEnd: $careerEnd, tattoos: $tattoos, piercings: $piercings, details: $details, ignoreAutoTag: $ignoreAutoTag, groups: $groups, stashIds: $stashIds, customFields: $customFields)';
}


}

/// @nodoc
abstract mixin class _$PerformerDetailCopyWith<$Res> implements $PerformerDetailCopyWith<$Res> {
  factory _$PerformerDetailCopyWith(_PerformerDetail value, $Res Function(_PerformerDetail) _then) = __$PerformerDetailCopyWithImpl;
@override @useResult
$Res call({
 PerformerCard card, List<String> urls, List<String> aliases, String? ethnicity, String? eyeColor, String? hairColor, int? heightCm, int? weightKg, String? measurements, String? fakeTits, double? penisLengthCm, String? circumcised, PartialDate? careerStart, PartialDate? careerEnd, String? tattoos, String? piercings, String? details, bool ignoreAutoTag, List<EntityRef> groups, List<StashIdLink> stashIds, Map<String, dynamic> customFields
});


@override $PerformerCardCopyWith<$Res> get card;@override $PartialDateCopyWith<$Res>? get careerStart;@override $PartialDateCopyWith<$Res>? get careerEnd;

}
/// @nodoc
class __$PerformerDetailCopyWithImpl<$Res>
    implements _$PerformerDetailCopyWith<$Res> {
  __$PerformerDetailCopyWithImpl(this._self, this._then);

  final _PerformerDetail _self;
  final $Res Function(_PerformerDetail) _then;

/// Create a copy of PerformerDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? card = null,Object? urls = null,Object? aliases = null,Object? ethnicity = freezed,Object? eyeColor = freezed,Object? hairColor = freezed,Object? heightCm = freezed,Object? weightKg = freezed,Object? measurements = freezed,Object? fakeTits = freezed,Object? penisLengthCm = freezed,Object? circumcised = freezed,Object? careerStart = freezed,Object? careerEnd = freezed,Object? tattoos = freezed,Object? piercings = freezed,Object? details = freezed,Object? ignoreAutoTag = null,Object? groups = null,Object? stashIds = null,Object? customFields = null,}) {
  return _then(_PerformerDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as PerformerCard,urls: null == urls ? _self._urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,aliases: null == aliases ? _self._aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,ethnicity: freezed == ethnicity ? _self.ethnicity : ethnicity // ignore: cast_nullable_to_non_nullable
as String?,eyeColor: freezed == eyeColor ? _self.eyeColor : eyeColor // ignore: cast_nullable_to_non_nullable
as String?,hairColor: freezed == hairColor ? _self.hairColor : hairColor // ignore: cast_nullable_to_non_nullable
as String?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as int?,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as int?,measurements: freezed == measurements ? _self.measurements : measurements // ignore: cast_nullable_to_non_nullable
as String?,fakeTits: freezed == fakeTits ? _self.fakeTits : fakeTits // ignore: cast_nullable_to_non_nullable
as String?,penisLengthCm: freezed == penisLengthCm ? _self.penisLengthCm : penisLengthCm // ignore: cast_nullable_to_non_nullable
as double?,circumcised: freezed == circumcised ? _self.circumcised : circumcised // ignore: cast_nullable_to_non_nullable
as String?,careerStart: freezed == careerStart ? _self.careerStart : careerStart // ignore: cast_nullable_to_non_nullable
as PartialDate?,careerEnd: freezed == careerEnd ? _self.careerEnd : careerEnd // ignore: cast_nullable_to_non_nullable
as PartialDate?,tattoos: freezed == tattoos ? _self.tattoos : tattoos // ignore: cast_nullable_to_non_nullable
as String?,piercings: freezed == piercings ? _self.piercings : piercings // ignore: cast_nullable_to_non_nullable
as String?,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,ignoreAutoTag: null == ignoreAutoTag ? _self.ignoreAutoTag : ignoreAutoTag // ignore: cast_nullable_to_non_nullable
as bool,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,stashIds: null == stashIds ? _self._stashIds : stashIds // ignore: cast_nullable_to_non_nullable
as List<StashIdLink>,customFields: null == customFields ? _self._customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

/// Create a copy of PerformerDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PerformerCardCopyWith<$Res> get card {
  
  return $PerformerCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}/// Create a copy of PerformerDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartialDateCopyWith<$Res>? get careerStart {
    if (_self.careerStart == null) {
    return null;
  }

  return $PartialDateCopyWith<$Res>(_self.careerStart!, (value) {
    return _then(_self.copyWith(careerStart: value));
  });
}/// Create a copy of PerformerDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartialDateCopyWith<$Res>? get careerEnd {
    if (_self.careerEnd == null) {
    return null;
  }

  return $PartialDateCopyWith<$Res>(_self.careerEnd!, (value) {
    return _then(_self.copyWith(careerEnd: value));
  });
}
}

// dart format on
