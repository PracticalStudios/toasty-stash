// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gallery.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GalleryChapterInfo {

 String get id; String get title;/// 1-based image position the chapter starts at.
 int get imageIndex;
/// Create a copy of GalleryChapterInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GalleryChapterInfoCopyWith<GalleryChapterInfo> get copyWith => _$GalleryChapterInfoCopyWithImpl<GalleryChapterInfo>(this as GalleryChapterInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GalleryChapterInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GalleryChapterInfo&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.imageIndex, _this.imageIndex) || other.imageIndex == _this.imageIndex));
}


@override
int get hashCode {
  final _this = this as GalleryChapterInfo;
  return Object.hash(runtimeType,_this.id,_this.title,_this.imageIndex);
}

@override
String toString() {
  final _this = this as GalleryChapterInfo;
  return 'GalleryChapterInfo(id: ${_this.id}, title: ${_this.title}, imageIndex: ${_this.imageIndex})';
}


}

/// @nodoc
abstract mixin class $GalleryChapterInfoCopyWith<$Res>  {
  factory $GalleryChapterInfoCopyWith(GalleryChapterInfo value, $Res Function(GalleryChapterInfo) _then) = _$GalleryChapterInfoCopyWithImpl;
@useResult
$Res call({
 String id, String title, int imageIndex
});




}
/// @nodoc
class _$GalleryChapterInfoCopyWithImpl<$Res>
    implements $GalleryChapterInfoCopyWith<$Res> {
  _$GalleryChapterInfoCopyWithImpl(this._self, this._then);

  final GalleryChapterInfo _self;
  final $Res Function(GalleryChapterInfo) _then;

/// Create a copy of GalleryChapterInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? imageIndex = null,}) {
  return _then(GalleryChapterInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,imageIndex: null == imageIndex ? _self.imageIndex : imageIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [GalleryChapterInfo].
extension GalleryChapterInfoPatterns on GalleryChapterInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GalleryChapterInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GalleryChapterInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GalleryChapterInfo value)  $default,){
final _that = this;
switch (_that) {
case _GalleryChapterInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GalleryChapterInfo value)?  $default,){
final _that = this;
switch (_that) {
case _GalleryChapterInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  int imageIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GalleryChapterInfo() when $default != null:
return $default(_that.id,_that.title,_that.imageIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  int imageIndex)  $default,) {final _that = this;
switch (_that) {
case _GalleryChapterInfo():
return $default(_that.id,_that.title,_that.imageIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  int imageIndex)?  $default,) {final _that = this;
switch (_that) {
case _GalleryChapterInfo() when $default != null:
return $default(_that.id,_that.title,_that.imageIndex);case _:
  return null;

}
}

}

/// @nodoc


class _GalleryChapterInfo implements GalleryChapterInfo {
  const _GalleryChapterInfo({required this.id, required this.title, required this.imageIndex});
  

@override final  String id;
@override final  String title;
/// 1-based image position the chapter starts at.
@override final  int imageIndex;

/// Create a copy of GalleryChapterInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GalleryChapterInfoCopyWith<_GalleryChapterInfo> get copyWith => __$GalleryChapterInfoCopyWithImpl<_GalleryChapterInfo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GalleryChapterInfo&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.imageIndex, imageIndex) || other.imageIndex == imageIndex));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,imageIndex);
}

@override
String toString() {
    return 'GalleryChapterInfo(id: $id, title: $title, imageIndex: $imageIndex)';
}


}

/// @nodoc
abstract mixin class _$GalleryChapterInfoCopyWith<$Res> implements $GalleryChapterInfoCopyWith<$Res> {
  factory _$GalleryChapterInfoCopyWith(_GalleryChapterInfo value, $Res Function(_GalleryChapterInfo) _then) = __$GalleryChapterInfoCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, int imageIndex
});




}
/// @nodoc
class __$GalleryChapterInfoCopyWithImpl<$Res>
    implements _$GalleryChapterInfoCopyWith<$Res> {
  __$GalleryChapterInfoCopyWithImpl(this._self, this._then);

  final _GalleryChapterInfo _self;
  final $Res Function(_GalleryChapterInfo) _then;

/// Create a copy of GalleryChapterInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? imageIndex = null,}) {
  return _then(_GalleryChapterInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,imageIndex: null == imageIndex ? _self.imageIndex : imageIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$GalleryCoverImage {

 String get id; String? get thumbnailUrl; String? get previewUrl; String? get imageUrl;
/// Create a copy of GalleryCoverImage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GalleryCoverImageCopyWith<GalleryCoverImage> get copyWith => _$GalleryCoverImageCopyWithImpl<GalleryCoverImage>(this as GalleryCoverImage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GalleryCoverImage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GalleryCoverImage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.thumbnailUrl, _this.thumbnailUrl) || other.thumbnailUrl == _this.thumbnailUrl)&&(identical(other.previewUrl, _this.previewUrl) || other.previewUrl == _this.previewUrl)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}


@override
int get hashCode {
  final _this = this as GalleryCoverImage;
  return Object.hash(runtimeType,_this.id,_this.thumbnailUrl,_this.previewUrl,_this.imageUrl);
}

@override
String toString() {
  final _this = this as GalleryCoverImage;
  return 'GalleryCoverImage(id: ${_this.id}, thumbnailUrl: ${_this.thumbnailUrl}, previewUrl: ${_this.previewUrl}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $GalleryCoverImageCopyWith<$Res>  {
  factory $GalleryCoverImageCopyWith(GalleryCoverImage value, $Res Function(GalleryCoverImage) _then) = _$GalleryCoverImageCopyWithImpl;
@useResult
$Res call({
 String id, String? thumbnailUrl, String? previewUrl, String? imageUrl
});




}
/// @nodoc
class _$GalleryCoverImageCopyWithImpl<$Res>
    implements $GalleryCoverImageCopyWith<$Res> {
  _$GalleryCoverImageCopyWithImpl(this._self, this._then);

  final GalleryCoverImage _self;
  final $Res Function(GalleryCoverImage) _then;

/// Create a copy of GalleryCoverImage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? thumbnailUrl = freezed,Object? previewUrl = freezed,Object? imageUrl = freezed,}) {
  return _then(GalleryCoverImage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,previewUrl: freezed == previewUrl ? _self.previewUrl : previewUrl // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GalleryCoverImage].
extension GalleryCoverImagePatterns on GalleryCoverImage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GalleryCoverImage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GalleryCoverImage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GalleryCoverImage value)  $default,){
final _that = this;
switch (_that) {
case _GalleryCoverImage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GalleryCoverImage value)?  $default,){
final _that = this;
switch (_that) {
case _GalleryCoverImage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? thumbnailUrl,  String? previewUrl,  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GalleryCoverImage() when $default != null:
return $default(_that.id,_that.thumbnailUrl,_that.previewUrl,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? thumbnailUrl,  String? previewUrl,  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _GalleryCoverImage():
return $default(_that.id,_that.thumbnailUrl,_that.previewUrl,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? thumbnailUrl,  String? previewUrl,  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _GalleryCoverImage() when $default != null:
return $default(_that.id,_that.thumbnailUrl,_that.previewUrl,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc


class _GalleryCoverImage implements GalleryCoverImage {
  const _GalleryCoverImage({required this.id, this.thumbnailUrl, this.previewUrl, this.imageUrl});
  

@override final  String id;
@override final  String? thumbnailUrl;
@override final  String? previewUrl;
@override final  String? imageUrl;

/// Create a copy of GalleryCoverImage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GalleryCoverImageCopyWith<_GalleryCoverImage> get copyWith => __$GalleryCoverImageCopyWithImpl<_GalleryCoverImage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GalleryCoverImage&&(identical(other.id, id) || other.id == id)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.previewUrl, previewUrl) || other.previewUrl == previewUrl)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,thumbnailUrl,previewUrl,imageUrl);
}

@override
String toString() {
    return 'GalleryCoverImage(id: $id, thumbnailUrl: $thumbnailUrl, previewUrl: $previewUrl, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$GalleryCoverImageCopyWith<$Res> implements $GalleryCoverImageCopyWith<$Res> {
  factory _$GalleryCoverImageCopyWith(_GalleryCoverImage value, $Res Function(_GalleryCoverImage) _then) = __$GalleryCoverImageCopyWithImpl;
@override @useResult
$Res call({
 String id, String? thumbnailUrl, String? previewUrl, String? imageUrl
});




}
/// @nodoc
class __$GalleryCoverImageCopyWithImpl<$Res>
    implements _$GalleryCoverImageCopyWith<$Res> {
  __$GalleryCoverImageCopyWithImpl(this._self, this._then);

  final _GalleryCoverImage _self;
  final $Res Function(_GalleryCoverImage) _then;

/// Create a copy of GalleryCoverImage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? thumbnailUrl = freezed,Object? previewUrl = freezed,Object? imageUrl = freezed,}) {
  return _then(_GalleryCoverImage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,previewUrl: freezed == previewUrl ? _self.previewUrl : previewUrl // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$GalleryCard {

 String get id; String? get title; String? get code; PartialDate? get date; int? get rating100; bool get organized; String? get photographer; int get imageCount; DateTime get createdAt; DateTime get updatedAt; String? get coverUrl;/// The cover's own pixel size (D97.1/D97.2); null while unknown.
 int? get coverWidth; int? get coverHeight; String? get previewUrl; List<GalleryFileInfo> get files; String? get folderPath; EntityRef? get studio; List<PerformerRef> get performers; List<EntityRef> get tags; int get sceneCount;
/// Create a copy of GalleryCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GalleryCardCopyWith<GalleryCard> get copyWith => _$GalleryCardCopyWithImpl<GalleryCard>(this as GalleryCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GalleryCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GalleryCard&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.rating100, _this.rating100) || other.rating100 == _this.rating100)&&(identical(other.organized, _this.organized) || other.organized == _this.organized)&&(identical(other.photographer, _this.photographer) || other.photographer == _this.photographer)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.coverUrl, _this.coverUrl) || other.coverUrl == _this.coverUrl)&&(identical(other.coverWidth, _this.coverWidth) || other.coverWidth == _this.coverWidth)&&(identical(other.coverHeight, _this.coverHeight) || other.coverHeight == _this.coverHeight)&&(identical(other.previewUrl, _this.previewUrl) || other.previewUrl == _this.previewUrl)&&const DeepCollectionEquality().equals(other.files, _this.files)&&(identical(other.folderPath, _this.folderPath) || other.folderPath == _this.folderPath)&&(identical(other.studio, _this.studio) || other.studio == _this.studio)&&const DeepCollectionEquality().equals(other.performers, _this.performers)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.sceneCount, _this.sceneCount) || other.sceneCount == _this.sceneCount));
}


@override
int get hashCode {
  final _this = this as GalleryCard;
  return Object.hashAll([runtimeType,_this.id,_this.title,_this.code,_this.date,_this.rating100,_this.organized,_this.photographer,_this.imageCount,_this.createdAt,_this.updatedAt,_this.coverUrl,_this.coverWidth,_this.coverHeight,_this.previewUrl,const DeepCollectionEquality().hash(_this.files),_this.folderPath,_this.studio,const DeepCollectionEquality().hash(_this.performers),const DeepCollectionEquality().hash(_this.tags),_this.sceneCount]);
}

@override
String toString() {
  final _this = this as GalleryCard;
  return 'GalleryCard(id: ${_this.id}, title: ${_this.title}, code: ${_this.code}, date: ${_this.date}, rating100: ${_this.rating100}, organized: ${_this.organized}, photographer: ${_this.photographer}, imageCount: ${_this.imageCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, coverUrl: ${_this.coverUrl}, coverWidth: ${_this.coverWidth}, coverHeight: ${_this.coverHeight}, previewUrl: ${_this.previewUrl}, files: ${_this.files}, folderPath: ${_this.folderPath}, studio: ${_this.studio}, performers: ${_this.performers}, tags: ${_this.tags}, sceneCount: ${_this.sceneCount})';
}


}

/// @nodoc
abstract mixin class $GalleryCardCopyWith<$Res>  {
  factory $GalleryCardCopyWith(GalleryCard value, $Res Function(GalleryCard) _then) = _$GalleryCardCopyWithImpl;
@useResult
$Res call({
 String id, String? title, String? code, PartialDate? date, int? rating100, bool organized, String? photographer, int imageCount, DateTime createdAt, DateTime updatedAt, String? coverUrl, int? coverWidth, int? coverHeight, String? previewUrl, List<GalleryFileInfo> files, String? folderPath, EntityRef? studio, List<PerformerRef> performers, List<EntityRef> tags, int sceneCount
});


$PartialDateCopyWith<$Res>? get date;$EntityRefCopyWith<$Res>? get studio;

}
/// @nodoc
class _$GalleryCardCopyWithImpl<$Res>
    implements $GalleryCardCopyWith<$Res> {
  _$GalleryCardCopyWithImpl(this._self, this._then);

  final GalleryCard _self;
  final $Res Function(GalleryCard) _then;

/// Create a copy of GalleryCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = freezed,Object? code = freezed,Object? date = freezed,Object? rating100 = freezed,Object? organized = null,Object? photographer = freezed,Object? imageCount = null,Object? createdAt = null,Object? updatedAt = null,Object? coverUrl = freezed,Object? coverWidth = freezed,Object? coverHeight = freezed,Object? previewUrl = freezed,Object? files = null,Object? folderPath = freezed,Object? studio = freezed,Object? performers = null,Object? tags = null,Object? sceneCount = null,}) {
  return _then(GalleryCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as PartialDate?,rating100: freezed == rating100 ? _self.rating100 : rating100 // ignore: cast_nullable_to_non_nullable
as int?,organized: null == organized ? _self.organized : organized // ignore: cast_nullable_to_non_nullable
as bool,photographer: freezed == photographer ? _self.photographer : photographer // ignore: cast_nullable_to_non_nullable
as String?,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,coverWidth: freezed == coverWidth ? _self.coverWidth : coverWidth // ignore: cast_nullable_to_non_nullable
as int?,coverHeight: freezed == coverHeight ? _self.coverHeight : coverHeight // ignore: cast_nullable_to_non_nullable
as int?,previewUrl: freezed == previewUrl ? _self.previewUrl : previewUrl // ignore: cast_nullable_to_non_nullable
as String?,files: null == files ? _self.files : files // ignore: cast_nullable_to_non_nullable
as List<GalleryFileInfo>,folderPath: freezed == folderPath ? _self.folderPath : folderPath // ignore: cast_nullable_to_non_nullable
as String?,studio: freezed == studio ? _self.studio : studio // ignore: cast_nullable_to_non_nullable
as EntityRef?,performers: null == performers ? _self.performers : performers // ignore: cast_nullable_to_non_nullable
as List<PerformerRef>,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,sceneCount: null == sceneCount ? _self.sceneCount : sceneCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of GalleryCard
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
}/// Create a copy of GalleryCard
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


/// Adds pattern-matching-related methods to [GalleryCard].
extension GalleryCardPatterns on GalleryCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GalleryCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GalleryCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GalleryCard value)  $default,){
final _that = this;
switch (_that) {
case _GalleryCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GalleryCard value)?  $default,){
final _that = this;
switch (_that) {
case _GalleryCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? title,  String? code,  PartialDate? date,  int? rating100,  bool organized,  String? photographer,  int imageCount,  DateTime createdAt,  DateTime updatedAt,  String? coverUrl,  int? coverWidth,  int? coverHeight,  String? previewUrl,  List<GalleryFileInfo> files,  String? folderPath,  EntityRef? studio,  List<PerformerRef> performers,  List<EntityRef> tags,  int sceneCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GalleryCard() when $default != null:
return $default(_that.id,_that.title,_that.code,_that.date,_that.rating100,_that.organized,_that.photographer,_that.imageCount,_that.createdAt,_that.updatedAt,_that.coverUrl,_that.coverWidth,_that.coverHeight,_that.previewUrl,_that.files,_that.folderPath,_that.studio,_that.performers,_that.tags,_that.sceneCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? title,  String? code,  PartialDate? date,  int? rating100,  bool organized,  String? photographer,  int imageCount,  DateTime createdAt,  DateTime updatedAt,  String? coverUrl,  int? coverWidth,  int? coverHeight,  String? previewUrl,  List<GalleryFileInfo> files,  String? folderPath,  EntityRef? studio,  List<PerformerRef> performers,  List<EntityRef> tags,  int sceneCount)  $default,) {final _that = this;
switch (_that) {
case _GalleryCard():
return $default(_that.id,_that.title,_that.code,_that.date,_that.rating100,_that.organized,_that.photographer,_that.imageCount,_that.createdAt,_that.updatedAt,_that.coverUrl,_that.coverWidth,_that.coverHeight,_that.previewUrl,_that.files,_that.folderPath,_that.studio,_that.performers,_that.tags,_that.sceneCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? title,  String? code,  PartialDate? date,  int? rating100,  bool organized,  String? photographer,  int imageCount,  DateTime createdAt,  DateTime updatedAt,  String? coverUrl,  int? coverWidth,  int? coverHeight,  String? previewUrl,  List<GalleryFileInfo> files,  String? folderPath,  EntityRef? studio,  List<PerformerRef> performers,  List<EntityRef> tags,  int sceneCount)?  $default,) {final _that = this;
switch (_that) {
case _GalleryCard() when $default != null:
return $default(_that.id,_that.title,_that.code,_that.date,_that.rating100,_that.organized,_that.photographer,_that.imageCount,_that.createdAt,_that.updatedAt,_that.coverUrl,_that.coverWidth,_that.coverHeight,_that.previewUrl,_that.files,_that.folderPath,_that.studio,_that.performers,_that.tags,_that.sceneCount);case _:
  return null;

}
}

}

/// @nodoc


class _GalleryCard extends GalleryCard {
  const _GalleryCard({required this.id, this.title, this.code, this.date, this.rating100, this.organized = false, this.photographer, this.imageCount = 0, required this.createdAt, required this.updatedAt, this.coverUrl, this.coverWidth, this.coverHeight, this.previewUrl,  List<GalleryFileInfo> files = const <GalleryFileInfo>[], this.folderPath, this.studio,  List<PerformerRef> performers = const <PerformerRef>[],  List<EntityRef> tags = const <EntityRef>[], this.sceneCount = 0}): _files = files,_performers = performers,_tags = tags,super._();
  

@override final  String id;
@override final  String? title;
@override final  String? code;
@override final  PartialDate? date;
@override final  int? rating100;
@override@JsonKey() final  bool organized;
@override final  String? photographer;
@override@JsonKey() final  int imageCount;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? coverUrl;
/// The cover's own pixel size (D97.1/D97.2); null while unknown.
@override final  int? coverWidth;
@override final  int? coverHeight;
@override final  String? previewUrl;
 final  List<GalleryFileInfo> _files;
@override@JsonKey() List<GalleryFileInfo> get files {
  if (_files is EqualUnmodifiableListView) return _files;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_files);
}

@override final  String? folderPath;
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

@override@JsonKey() final  int sceneCount;

/// Create a copy of GalleryCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GalleryCardCopyWith<_GalleryCard> get copyWith => __$GalleryCardCopyWithImpl<_GalleryCard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GalleryCard&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.code, code) || other.code == code)&&(identical(other.date, date) || other.date == date)&&(identical(other.rating100, rating100) || other.rating100 == rating100)&&(identical(other.organized, organized) || other.organized == organized)&&(identical(other.photographer, photographer) || other.photographer == photographer)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.coverWidth, coverWidth) || other.coverWidth == coverWidth)&&(identical(other.coverHeight, coverHeight) || other.coverHeight == coverHeight)&&(identical(other.previewUrl, previewUrl) || other.previewUrl == previewUrl)&&const DeepCollectionEquality().equals(other.files, _files)&&(identical(other.folderPath, folderPath) || other.folderPath == folderPath)&&(identical(other.studio, studio) || other.studio == studio)&&const DeepCollectionEquality().equals(other.performers, _performers)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.sceneCount, sceneCount) || other.sceneCount == sceneCount));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,title,code,date,rating100,organized,photographer,imageCount,createdAt,updatedAt,coverUrl,coverWidth,coverHeight,previewUrl,const DeepCollectionEquality().hash(_files),folderPath,studio,const DeepCollectionEquality().hash(_performers),const DeepCollectionEquality().hash(_tags),sceneCount]);
}

@override
String toString() {
    return 'GalleryCard(id: $id, title: $title, code: $code, date: $date, rating100: $rating100, organized: $organized, photographer: $photographer, imageCount: $imageCount, createdAt: $createdAt, updatedAt: $updatedAt, coverUrl: $coverUrl, coverWidth: $coverWidth, coverHeight: $coverHeight, previewUrl: $previewUrl, files: $files, folderPath: $folderPath, studio: $studio, performers: $performers, tags: $tags, sceneCount: $sceneCount)';
}


}

/// @nodoc
abstract mixin class _$GalleryCardCopyWith<$Res> implements $GalleryCardCopyWith<$Res> {
  factory _$GalleryCardCopyWith(_GalleryCard value, $Res Function(_GalleryCard) _then) = __$GalleryCardCopyWithImpl;
@override @useResult
$Res call({
 String id, String? title, String? code, PartialDate? date, int? rating100, bool organized, String? photographer, int imageCount, DateTime createdAt, DateTime updatedAt, String? coverUrl, int? coverWidth, int? coverHeight, String? previewUrl, List<GalleryFileInfo> files, String? folderPath, EntityRef? studio, List<PerformerRef> performers, List<EntityRef> tags, int sceneCount
});


@override $PartialDateCopyWith<$Res>? get date;@override $EntityRefCopyWith<$Res>? get studio;

}
/// @nodoc
class __$GalleryCardCopyWithImpl<$Res>
    implements _$GalleryCardCopyWith<$Res> {
  __$GalleryCardCopyWithImpl(this._self, this._then);

  final _GalleryCard _self;
  final $Res Function(_GalleryCard) _then;

/// Create a copy of GalleryCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = freezed,Object? code = freezed,Object? date = freezed,Object? rating100 = freezed,Object? organized = null,Object? photographer = freezed,Object? imageCount = null,Object? createdAt = null,Object? updatedAt = null,Object? coverUrl = freezed,Object? coverWidth = freezed,Object? coverHeight = freezed,Object? previewUrl = freezed,Object? files = null,Object? folderPath = freezed,Object? studio = freezed,Object? performers = null,Object? tags = null,Object? sceneCount = null,}) {
  return _then(_GalleryCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as PartialDate?,rating100: freezed == rating100 ? _self.rating100 : rating100 // ignore: cast_nullable_to_non_nullable
as int?,organized: null == organized ? _self.organized : organized // ignore: cast_nullable_to_non_nullable
as bool,photographer: freezed == photographer ? _self.photographer : photographer // ignore: cast_nullable_to_non_nullable
as String?,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,coverWidth: freezed == coverWidth ? _self.coverWidth : coverWidth // ignore: cast_nullable_to_non_nullable
as int?,coverHeight: freezed == coverHeight ? _self.coverHeight : coverHeight // ignore: cast_nullable_to_non_nullable
as int?,previewUrl: freezed == previewUrl ? _self.previewUrl : previewUrl // ignore: cast_nullable_to_non_nullable
as String?,files: null == files ? _self._files : files // ignore: cast_nullable_to_non_nullable
as List<GalleryFileInfo>,folderPath: freezed == folderPath ? _self.folderPath : folderPath // ignore: cast_nullable_to_non_nullable
as String?,studio: freezed == studio ? _self.studio : studio // ignore: cast_nullable_to_non_nullable
as EntityRef?,performers: null == performers ? _self._performers : performers // ignore: cast_nullable_to_non_nullable
as List<PerformerRef>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,sceneCount: null == sceneCount ? _self.sceneCount : sceneCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of GalleryCard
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
}/// Create a copy of GalleryCard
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
mixin _$GalleryDetail {

/// Card fields; on a detail response files carry path/size/fingerprints
/// and performers/tags carry images.
 GalleryCard get card; String? get details; List<String> get urls; List<GalleryChapterInfo> get chapters; GalleryCoverImage? get cover;/// Linked scenes (name = display title, image = screenshot).
 List<EntityRef> get scenes; Map<String, dynamic> get customFields;
/// Create a copy of GalleryDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GalleryDetailCopyWith<GalleryDetail> get copyWith => _$GalleryDetailCopyWithImpl<GalleryDetail>(this as GalleryDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GalleryDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GalleryDetail&&(identical(other.card, _this.card) || other.card == _this.card)&&(identical(other.details, _this.details) || other.details == _this.details)&&const DeepCollectionEquality().equals(other.urls, _this.urls)&&const DeepCollectionEquality().equals(other.chapters, _this.chapters)&&(identical(other.cover, _this.cover) || other.cover == _this.cover)&&const DeepCollectionEquality().equals(other.scenes, _this.scenes)&&const DeepCollectionEquality().equals(other.customFields, _this.customFields));
}


@override
int get hashCode {
  final _this = this as GalleryDetail;
  return Object.hash(runtimeType,_this.card,_this.details,const DeepCollectionEquality().hash(_this.urls),const DeepCollectionEquality().hash(_this.chapters),_this.cover,const DeepCollectionEquality().hash(_this.scenes),const DeepCollectionEquality().hash(_this.customFields));
}

@override
String toString() {
  final _this = this as GalleryDetail;
  return 'GalleryDetail(card: ${_this.card}, details: ${_this.details}, urls: ${_this.urls}, chapters: ${_this.chapters}, cover: ${_this.cover}, scenes: ${_this.scenes}, customFields: ${_this.customFields})';
}


}

/// @nodoc
abstract mixin class $GalleryDetailCopyWith<$Res>  {
  factory $GalleryDetailCopyWith(GalleryDetail value, $Res Function(GalleryDetail) _then) = _$GalleryDetailCopyWithImpl;
@useResult
$Res call({
 GalleryCard card, String? details, List<String> urls, List<GalleryChapterInfo> chapters, GalleryCoverImage? cover, List<EntityRef> scenes, Map<String, dynamic> customFields
});


$GalleryCardCopyWith<$Res> get card;$GalleryCoverImageCopyWith<$Res>? get cover;

}
/// @nodoc
class _$GalleryDetailCopyWithImpl<$Res>
    implements $GalleryDetailCopyWith<$Res> {
  _$GalleryDetailCopyWithImpl(this._self, this._then);

  final GalleryDetail _self;
  final $Res Function(GalleryDetail) _then;

/// Create a copy of GalleryDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? card = null,Object? details = freezed,Object? urls = null,Object? chapters = null,Object? cover = freezed,Object? scenes = null,Object? customFields = null,}) {
  return _then(GalleryDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as GalleryCard,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,urls: null == urls ? _self.urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,chapters: null == chapters ? _self.chapters : chapters // ignore: cast_nullable_to_non_nullable
as List<GalleryChapterInfo>,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as GalleryCoverImage?,scenes: null == scenes ? _self.scenes : scenes // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,customFields: null == customFields ? _self.customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}
/// Create a copy of GalleryDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GalleryCardCopyWith<$Res> get card {
  
  return $GalleryCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}/// Create a copy of GalleryDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GalleryCoverImageCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $GalleryCoverImageCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}
}


/// Adds pattern-matching-related methods to [GalleryDetail].
extension GalleryDetailPatterns on GalleryDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GalleryDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GalleryDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GalleryDetail value)  $default,){
final _that = this;
switch (_that) {
case _GalleryDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GalleryDetail value)?  $default,){
final _that = this;
switch (_that) {
case _GalleryDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GalleryCard card,  String? details,  List<String> urls,  List<GalleryChapterInfo> chapters,  GalleryCoverImage? cover,  List<EntityRef> scenes,  Map<String, dynamic> customFields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GalleryDetail() when $default != null:
return $default(_that.card,_that.details,_that.urls,_that.chapters,_that.cover,_that.scenes,_that.customFields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GalleryCard card,  String? details,  List<String> urls,  List<GalleryChapterInfo> chapters,  GalleryCoverImage? cover,  List<EntityRef> scenes,  Map<String, dynamic> customFields)  $default,) {final _that = this;
switch (_that) {
case _GalleryDetail():
return $default(_that.card,_that.details,_that.urls,_that.chapters,_that.cover,_that.scenes,_that.customFields);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GalleryCard card,  String? details,  List<String> urls,  List<GalleryChapterInfo> chapters,  GalleryCoverImage? cover,  List<EntityRef> scenes,  Map<String, dynamic> customFields)?  $default,) {final _that = this;
switch (_that) {
case _GalleryDetail() when $default != null:
return $default(_that.card,_that.details,_that.urls,_that.chapters,_that.cover,_that.scenes,_that.customFields);case _:
  return null;

}
}

}

/// @nodoc


class _GalleryDetail implements GalleryDetail {
  const _GalleryDetail({required this.card, this.details,  List<String> urls = const <String>[],  List<GalleryChapterInfo> chapters = const <GalleryChapterInfo>[], this.cover,  List<EntityRef> scenes = const <EntityRef>[],  Map<String, dynamic> customFields = const <String, dynamic>{}}): _urls = urls,_chapters = chapters,_scenes = scenes,_customFields = customFields;
  

/// Card fields; on a detail response files carry path/size/fingerprints
/// and performers/tags carry images.
@override final  GalleryCard card;
@override final  String? details;
 final  List<String> _urls;
@override@JsonKey() List<String> get urls {
  if (_urls is EqualUnmodifiableListView) return _urls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_urls);
}

 final  List<GalleryChapterInfo> _chapters;
@override@JsonKey() List<GalleryChapterInfo> get chapters {
  if (_chapters is EqualUnmodifiableListView) return _chapters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chapters);
}

@override final  GalleryCoverImage? cover;
/// Linked scenes (name = display title, image = screenshot).
 final  List<EntityRef> _scenes;
/// Linked scenes (name = display title, image = screenshot).
@override@JsonKey() List<EntityRef> get scenes {
  if (_scenes is EqualUnmodifiableListView) return _scenes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scenes);
}

 final  Map<String, dynamic> _customFields;
@override@JsonKey() Map<String, dynamic> get customFields {
  if (_customFields is EqualUnmodifiableMapView) return _customFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_customFields);
}


/// Create a copy of GalleryDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GalleryDetailCopyWith<_GalleryDetail> get copyWith => __$GalleryDetailCopyWithImpl<_GalleryDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GalleryDetail&&(identical(other.card, card) || other.card == card)&&(identical(other.details, details) || other.details == details)&&const DeepCollectionEquality().equals(other.urls, _urls)&&const DeepCollectionEquality().equals(other.chapters, _chapters)&&(identical(other.cover, cover) || other.cover == cover)&&const DeepCollectionEquality().equals(other.scenes, _scenes)&&const DeepCollectionEquality().equals(other.customFields, _customFields));
}


@override
int get hashCode {
    return Object.hash(runtimeType,card,details,const DeepCollectionEquality().hash(_urls),const DeepCollectionEquality().hash(_chapters),cover,const DeepCollectionEquality().hash(_scenes),const DeepCollectionEquality().hash(_customFields));
}

@override
String toString() {
    return 'GalleryDetail(card: $card, details: $details, urls: $urls, chapters: $chapters, cover: $cover, scenes: $scenes, customFields: $customFields)';
}


}

/// @nodoc
abstract mixin class _$GalleryDetailCopyWith<$Res> implements $GalleryDetailCopyWith<$Res> {
  factory _$GalleryDetailCopyWith(_GalleryDetail value, $Res Function(_GalleryDetail) _then) = __$GalleryDetailCopyWithImpl;
@override @useResult
$Res call({
 GalleryCard card, String? details, List<String> urls, List<GalleryChapterInfo> chapters, GalleryCoverImage? cover, List<EntityRef> scenes, Map<String, dynamic> customFields
});


@override $GalleryCardCopyWith<$Res> get card;@override $GalleryCoverImageCopyWith<$Res>? get cover;

}
/// @nodoc
class __$GalleryDetailCopyWithImpl<$Res>
    implements _$GalleryDetailCopyWith<$Res> {
  __$GalleryDetailCopyWithImpl(this._self, this._then);

  final _GalleryDetail _self;
  final $Res Function(_GalleryDetail) _then;

/// Create a copy of GalleryDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? card = null,Object? details = freezed,Object? urls = null,Object? chapters = null,Object? cover = freezed,Object? scenes = null,Object? customFields = null,}) {
  return _then(_GalleryDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as GalleryCard,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,urls: null == urls ? _self._urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,chapters: null == chapters ? _self._chapters : chapters // ignore: cast_nullable_to_non_nullable
as List<GalleryChapterInfo>,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as GalleryCoverImage?,scenes: null == scenes ? _self._scenes : scenes // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,customFields: null == customFields ? _self._customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

/// Create a copy of GalleryDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GalleryCardCopyWith<$Res> get card {
  
  return $GalleryCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}/// Create a copy of GalleryDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GalleryCoverImageCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $GalleryCoverImageCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}
}

// dart format on
