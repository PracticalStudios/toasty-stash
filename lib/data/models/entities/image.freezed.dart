// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'image.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ImageCard {

 String get id; String? get title; String? get code; PartialDate? get date; int? get rating100; int get oCounter; bool get organized; DateTime get createdAt; DateTime get updatedAt; String? get thumbnailUrl; String? get previewUrl; String? get imageUrl;/// `visual_files`: still images and/or video clips.
 List<MediaFileInfo> get files; List<EntityRef> get galleries; EntityRef? get studio; List<PerformerRef> get performers; List<EntityRef> get tags;
/// Create a copy of ImageCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageCardCopyWith<ImageCard> get copyWith => _$ImageCardCopyWithImpl<ImageCard>(this as ImageCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImageCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageCard&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.rating100, _this.rating100) || other.rating100 == _this.rating100)&&(identical(other.oCounter, _this.oCounter) || other.oCounter == _this.oCounter)&&(identical(other.organized, _this.organized) || other.organized == _this.organized)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.thumbnailUrl, _this.thumbnailUrl) || other.thumbnailUrl == _this.thumbnailUrl)&&(identical(other.previewUrl, _this.previewUrl) || other.previewUrl == _this.previewUrl)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&const DeepCollectionEquality().equals(other.files, _this.files)&&const DeepCollectionEquality().equals(other.galleries, _this.galleries)&&(identical(other.studio, _this.studio) || other.studio == _this.studio)&&const DeepCollectionEquality().equals(other.performers, _this.performers)&&const DeepCollectionEquality().equals(other.tags, _this.tags));
}


@override
int get hashCode {
  final _this = this as ImageCard;
  return Object.hash(runtimeType,_this.id,_this.title,_this.code,_this.date,_this.rating100,_this.oCounter,_this.organized,_this.createdAt,_this.updatedAt,_this.thumbnailUrl,_this.previewUrl,_this.imageUrl,const DeepCollectionEquality().hash(_this.files),const DeepCollectionEquality().hash(_this.galleries),_this.studio,const DeepCollectionEquality().hash(_this.performers),const DeepCollectionEquality().hash(_this.tags));
}

@override
String toString() {
  final _this = this as ImageCard;
  return 'ImageCard(id: ${_this.id}, title: ${_this.title}, code: ${_this.code}, date: ${_this.date}, rating100: ${_this.rating100}, oCounter: ${_this.oCounter}, organized: ${_this.organized}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, thumbnailUrl: ${_this.thumbnailUrl}, previewUrl: ${_this.previewUrl}, imageUrl: ${_this.imageUrl}, files: ${_this.files}, galleries: ${_this.galleries}, studio: ${_this.studio}, performers: ${_this.performers}, tags: ${_this.tags})';
}


}

/// @nodoc
abstract mixin class $ImageCardCopyWith<$Res>  {
  factory $ImageCardCopyWith(ImageCard value, $Res Function(ImageCard) _then) = _$ImageCardCopyWithImpl;
@useResult
$Res call({
 String id, String? title, String? code, PartialDate? date, int? rating100, int oCounter, bool organized, DateTime createdAt, DateTime updatedAt, String? thumbnailUrl, String? previewUrl, String? imageUrl, List<MediaFileInfo> files, List<EntityRef> galleries, EntityRef? studio, List<PerformerRef> performers, List<EntityRef> tags
});


$PartialDateCopyWith<$Res>? get date;$EntityRefCopyWith<$Res>? get studio;

}
/// @nodoc
class _$ImageCardCopyWithImpl<$Res>
    implements $ImageCardCopyWith<$Res> {
  _$ImageCardCopyWithImpl(this._self, this._then);

  final ImageCard _self;
  final $Res Function(ImageCard) _then;

/// Create a copy of ImageCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = freezed,Object? code = freezed,Object? date = freezed,Object? rating100 = freezed,Object? oCounter = null,Object? organized = null,Object? createdAt = null,Object? updatedAt = null,Object? thumbnailUrl = freezed,Object? previewUrl = freezed,Object? imageUrl = freezed,Object? files = null,Object? galleries = null,Object? studio = freezed,Object? performers = null,Object? tags = null,}) {
  return _then(ImageCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as PartialDate?,rating100: freezed == rating100 ? _self.rating100 : rating100 // ignore: cast_nullable_to_non_nullable
as int?,oCounter: null == oCounter ? _self.oCounter : oCounter // ignore: cast_nullable_to_non_nullable
as int,organized: null == organized ? _self.organized : organized // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,previewUrl: freezed == previewUrl ? _self.previewUrl : previewUrl // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,files: null == files ? _self.files : files // ignore: cast_nullable_to_non_nullable
as List<MediaFileInfo>,galleries: null == galleries ? _self.galleries : galleries // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,studio: freezed == studio ? _self.studio : studio // ignore: cast_nullable_to_non_nullable
as EntityRef?,performers: null == performers ? _self.performers : performers // ignore: cast_nullable_to_non_nullable
as List<PerformerRef>,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,
  ));
}
/// Create a copy of ImageCard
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
}/// Create a copy of ImageCard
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


/// Adds pattern-matching-related methods to [ImageCard].
extension ImageCardPatterns on ImageCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageCard value)  $default,){
final _that = this;
switch (_that) {
case _ImageCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageCard value)?  $default,){
final _that = this;
switch (_that) {
case _ImageCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? title,  String? code,  PartialDate? date,  int? rating100,  int oCounter,  bool organized,  DateTime createdAt,  DateTime updatedAt,  String? thumbnailUrl,  String? previewUrl,  String? imageUrl,  List<MediaFileInfo> files,  List<EntityRef> galleries,  EntityRef? studio,  List<PerformerRef> performers,  List<EntityRef> tags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageCard() when $default != null:
return $default(_that.id,_that.title,_that.code,_that.date,_that.rating100,_that.oCounter,_that.organized,_that.createdAt,_that.updatedAt,_that.thumbnailUrl,_that.previewUrl,_that.imageUrl,_that.files,_that.galleries,_that.studio,_that.performers,_that.tags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? title,  String? code,  PartialDate? date,  int? rating100,  int oCounter,  bool organized,  DateTime createdAt,  DateTime updatedAt,  String? thumbnailUrl,  String? previewUrl,  String? imageUrl,  List<MediaFileInfo> files,  List<EntityRef> galleries,  EntityRef? studio,  List<PerformerRef> performers,  List<EntityRef> tags)  $default,) {final _that = this;
switch (_that) {
case _ImageCard():
return $default(_that.id,_that.title,_that.code,_that.date,_that.rating100,_that.oCounter,_that.organized,_that.createdAt,_that.updatedAt,_that.thumbnailUrl,_that.previewUrl,_that.imageUrl,_that.files,_that.galleries,_that.studio,_that.performers,_that.tags);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? title,  String? code,  PartialDate? date,  int? rating100,  int oCounter,  bool organized,  DateTime createdAt,  DateTime updatedAt,  String? thumbnailUrl,  String? previewUrl,  String? imageUrl,  List<MediaFileInfo> files,  List<EntityRef> galleries,  EntityRef? studio,  List<PerformerRef> performers,  List<EntityRef> tags)?  $default,) {final _that = this;
switch (_that) {
case _ImageCard() when $default != null:
return $default(_that.id,_that.title,_that.code,_that.date,_that.rating100,_that.oCounter,_that.organized,_that.createdAt,_that.updatedAt,_that.thumbnailUrl,_that.previewUrl,_that.imageUrl,_that.files,_that.galleries,_that.studio,_that.performers,_that.tags);case _:
  return null;

}
}

}

/// @nodoc


class _ImageCard extends ImageCard {
  const _ImageCard({required this.id, this.title, this.code, this.date, this.rating100, this.oCounter = 0, this.organized = false, required this.createdAt, required this.updatedAt, this.thumbnailUrl, this.previewUrl, this.imageUrl,  List<MediaFileInfo> files = const <MediaFileInfo>[],  List<EntityRef> galleries = const <EntityRef>[], this.studio,  List<PerformerRef> performers = const <PerformerRef>[],  List<EntityRef> tags = const <EntityRef>[]}): _files = files,_galleries = galleries,_performers = performers,_tags = tags,super._();
  

@override final  String id;
@override final  String? title;
@override final  String? code;
@override final  PartialDate? date;
@override final  int? rating100;
@override@JsonKey() final  int oCounter;
@override@JsonKey() final  bool organized;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? thumbnailUrl;
@override final  String? previewUrl;
@override final  String? imageUrl;
/// `visual_files`: still images and/or video clips.
 final  List<MediaFileInfo> _files;
/// `visual_files`: still images and/or video clips.
@override@JsonKey() List<MediaFileInfo> get files {
  if (_files is EqualUnmodifiableListView) return _files;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_files);
}

 final  List<EntityRef> _galleries;
@override@JsonKey() List<EntityRef> get galleries {
  if (_galleries is EqualUnmodifiableListView) return _galleries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_galleries);
}

@override final  EntityRef? studio;
 final  List<PerformerRef> _performers;
@override@JsonKey() List<PerformerRef> get performers {
  if (_performers is EqualUnmodifiableListView) return _performers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_performers);
}

 final  List<EntityRef> _tags;
@override@JsonKey() List<EntityRef> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of ImageCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageCardCopyWith<_ImageCard> get copyWith => __$ImageCardCopyWithImpl<_ImageCard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageCard&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.code, code) || other.code == code)&&(identical(other.date, date) || other.date == date)&&(identical(other.rating100, rating100) || other.rating100 == rating100)&&(identical(other.oCounter, oCounter) || other.oCounter == oCounter)&&(identical(other.organized, organized) || other.organized == organized)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.previewUrl, previewUrl) || other.previewUrl == previewUrl)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&const DeepCollectionEquality().equals(other.files, _files)&&const DeepCollectionEquality().equals(other.galleries, _galleries)&&(identical(other.studio, studio) || other.studio == studio)&&const DeepCollectionEquality().equals(other.performers, _performers)&&const DeepCollectionEquality().equals(other.tags, _tags));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,code,date,rating100,oCounter,organized,createdAt,updatedAt,thumbnailUrl,previewUrl,imageUrl,const DeepCollectionEquality().hash(_files),const DeepCollectionEquality().hash(_galleries),studio,const DeepCollectionEquality().hash(_performers),const DeepCollectionEquality().hash(_tags));
}

@override
String toString() {
    return 'ImageCard(id: $id, title: $title, code: $code, date: $date, rating100: $rating100, oCounter: $oCounter, organized: $organized, createdAt: $createdAt, updatedAt: $updatedAt, thumbnailUrl: $thumbnailUrl, previewUrl: $previewUrl, imageUrl: $imageUrl, files: $files, galleries: $galleries, studio: $studio, performers: $performers, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$ImageCardCopyWith<$Res> implements $ImageCardCopyWith<$Res> {
  factory _$ImageCardCopyWith(_ImageCard value, $Res Function(_ImageCard) _then) = __$ImageCardCopyWithImpl;
@override @useResult
$Res call({
 String id, String? title, String? code, PartialDate? date, int? rating100, int oCounter, bool organized, DateTime createdAt, DateTime updatedAt, String? thumbnailUrl, String? previewUrl, String? imageUrl, List<MediaFileInfo> files, List<EntityRef> galleries, EntityRef? studio, List<PerformerRef> performers, List<EntityRef> tags
});


@override $PartialDateCopyWith<$Res>? get date;@override $EntityRefCopyWith<$Res>? get studio;

}
/// @nodoc
class __$ImageCardCopyWithImpl<$Res>
    implements _$ImageCardCopyWith<$Res> {
  __$ImageCardCopyWithImpl(this._self, this._then);

  final _ImageCard _self;
  final $Res Function(_ImageCard) _then;

/// Create a copy of ImageCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = freezed,Object? code = freezed,Object? date = freezed,Object? rating100 = freezed,Object? oCounter = null,Object? organized = null,Object? createdAt = null,Object? updatedAt = null,Object? thumbnailUrl = freezed,Object? previewUrl = freezed,Object? imageUrl = freezed,Object? files = null,Object? galleries = null,Object? studio = freezed,Object? performers = null,Object? tags = null,}) {
  return _then(_ImageCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as PartialDate?,rating100: freezed == rating100 ? _self.rating100 : rating100 // ignore: cast_nullable_to_non_nullable
as int?,oCounter: null == oCounter ? _self.oCounter : oCounter // ignore: cast_nullable_to_non_nullable
as int,organized: null == organized ? _self.organized : organized // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,previewUrl: freezed == previewUrl ? _self.previewUrl : previewUrl // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,files: null == files ? _self._files : files // ignore: cast_nullable_to_non_nullable
as List<MediaFileInfo>,galleries: null == galleries ? _self._galleries : galleries // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,studio: freezed == studio ? _self.studio : studio // ignore: cast_nullable_to_non_nullable
as EntityRef?,performers: null == performers ? _self._performers : performers // ignore: cast_nullable_to_non_nullable
as List<PerformerRef>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,
  ));
}

/// Create a copy of ImageCard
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
}/// Create a copy of ImageCard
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
mixin _$ImageDetail {

/// Card fields; on a detail response files carry full file fields and
/// galleries/performers/tags carry images.
 ImageCard get card; String? get details; String? get photographer; List<String> get urls; Map<String, dynamic> get customFields;
/// Create a copy of ImageDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageDetailCopyWith<ImageDetail> get copyWith => _$ImageDetailCopyWithImpl<ImageDetail>(this as ImageDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImageDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageDetail&&(identical(other.card, _this.card) || other.card == _this.card)&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.photographer, _this.photographer) || other.photographer == _this.photographer)&&const DeepCollectionEquality().equals(other.urls, _this.urls)&&const DeepCollectionEquality().equals(other.customFields, _this.customFields));
}


@override
int get hashCode {
  final _this = this as ImageDetail;
  return Object.hash(runtimeType,_this.card,_this.details,_this.photographer,const DeepCollectionEquality().hash(_this.urls),const DeepCollectionEquality().hash(_this.customFields));
}

@override
String toString() {
  final _this = this as ImageDetail;
  return 'ImageDetail(card: ${_this.card}, details: ${_this.details}, photographer: ${_this.photographer}, urls: ${_this.urls}, customFields: ${_this.customFields})';
}


}

/// @nodoc
abstract mixin class $ImageDetailCopyWith<$Res>  {
  factory $ImageDetailCopyWith(ImageDetail value, $Res Function(ImageDetail) _then) = _$ImageDetailCopyWithImpl;
@useResult
$Res call({
 ImageCard card, String? details, String? photographer, List<String> urls, Map<String, dynamic> customFields
});


$ImageCardCopyWith<$Res> get card;

}
/// @nodoc
class _$ImageDetailCopyWithImpl<$Res>
    implements $ImageDetailCopyWith<$Res> {
  _$ImageDetailCopyWithImpl(this._self, this._then);

  final ImageDetail _self;
  final $Res Function(ImageDetail) _then;

/// Create a copy of ImageDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? card = null,Object? details = freezed,Object? photographer = freezed,Object? urls = null,Object? customFields = null,}) {
  return _then(ImageDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as ImageCard,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,photographer: freezed == photographer ? _self.photographer : photographer // ignore: cast_nullable_to_non_nullable
as String?,urls: null == urls ? _self.urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,customFields: null == customFields ? _self.customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}
/// Create a copy of ImageDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageCardCopyWith<$Res> get card {
  
  return $ImageCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}


/// Adds pattern-matching-related methods to [ImageDetail].
extension ImageDetailPatterns on ImageDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageDetail value)  $default,){
final _that = this;
switch (_that) {
case _ImageDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageDetail value)?  $default,){
final _that = this;
switch (_that) {
case _ImageDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ImageCard card,  String? details,  String? photographer,  List<String> urls,  Map<String, dynamic> customFields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageDetail() when $default != null:
return $default(_that.card,_that.details,_that.photographer,_that.urls,_that.customFields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ImageCard card,  String? details,  String? photographer,  List<String> urls,  Map<String, dynamic> customFields)  $default,) {final _that = this;
switch (_that) {
case _ImageDetail():
return $default(_that.card,_that.details,_that.photographer,_that.urls,_that.customFields);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ImageCard card,  String? details,  String? photographer,  List<String> urls,  Map<String, dynamic> customFields)?  $default,) {final _that = this;
switch (_that) {
case _ImageDetail() when $default != null:
return $default(_that.card,_that.details,_that.photographer,_that.urls,_that.customFields);case _:
  return null;

}
}

}

/// @nodoc


class _ImageDetail implements ImageDetail {
  const _ImageDetail({required this.card, this.details, this.photographer,  List<String> urls = const <String>[],  Map<String, dynamic> customFields = const <String, dynamic>{}}): _urls = urls,_customFields = customFields;
  

/// Card fields; on a detail response files carry full file fields and
/// galleries/performers/tags carry images.
@override final  ImageCard card;
@override final  String? details;
@override final  String? photographer;
 final  List<String> _urls;
@override@JsonKey() List<String> get urls {
  if (_urls is EqualUnmodifiableListView) return _urls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_urls);
}

 final  Map<String, dynamic> _customFields;
@override@JsonKey() Map<String, dynamic> get customFields {
  if (_customFields is EqualUnmodifiableMapView) return _customFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_customFields);
}


/// Create a copy of ImageDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageDetailCopyWith<_ImageDetail> get copyWith => __$ImageDetailCopyWithImpl<_ImageDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageDetail&&(identical(other.card, card) || other.card == card)&&(identical(other.details, details) || other.details == details)&&(identical(other.photographer, photographer) || other.photographer == photographer)&&const DeepCollectionEquality().equals(other.urls, _urls)&&const DeepCollectionEquality().equals(other.customFields, _customFields));
}


@override
int get hashCode {
    return Object.hash(runtimeType,card,details,photographer,const DeepCollectionEquality().hash(_urls),const DeepCollectionEquality().hash(_customFields));
}

@override
String toString() {
    return 'ImageDetail(card: $card, details: $details, photographer: $photographer, urls: $urls, customFields: $customFields)';
}


}

/// @nodoc
abstract mixin class _$ImageDetailCopyWith<$Res> implements $ImageDetailCopyWith<$Res> {
  factory _$ImageDetailCopyWith(_ImageDetail value, $Res Function(_ImageDetail) _then) = __$ImageDetailCopyWithImpl;
@override @useResult
$Res call({
 ImageCard card, String? details, String? photographer, List<String> urls, Map<String, dynamic> customFields
});


@override $ImageCardCopyWith<$Res> get card;

}
/// @nodoc
class __$ImageDetailCopyWithImpl<$Res>
    implements _$ImageDetailCopyWith<$Res> {
  __$ImageDetailCopyWithImpl(this._self, this._then);

  final _ImageDetail _self;
  final $Res Function(_ImageDetail) _then;

/// Create a copy of ImageDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? card = null,Object? details = freezed,Object? photographer = freezed,Object? urls = null,Object? customFields = null,}) {
  return _then(_ImageDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as ImageCard,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,photographer: freezed == photographer ? _self.photographer : photographer // ignore: cast_nullable_to_non_nullable
as String?,urls: null == urls ? _self._urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,customFields: null == customFields ? _self._customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

/// Create a copy of ImageDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageCardCopyWith<$Res> get card {
  
  return $ImageCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}

// dart format on
