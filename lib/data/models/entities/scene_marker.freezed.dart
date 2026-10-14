// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scene_marker.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SceneMarkerCard {

 String get id; String get title; double get seconds; double? get endSeconds; String? get streamUrl; String? get previewUrl; String? get screenshotUrl; EntityRef get primaryTag; List<EntityRef> get tags; DateTime? get createdAt; DateTime? get updatedAt; String get sceneId;/// Scene title, else its first file name.
 String get sceneTitle; String? get sceneScreenshotUrl; double? get sceneDurationSeconds;
/// Create a copy of SceneMarkerCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SceneMarkerCardCopyWith<SceneMarkerCard> get copyWith => _$SceneMarkerCardCopyWithImpl<SceneMarkerCard>(this as SceneMarkerCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SceneMarkerCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SceneMarkerCard&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.seconds, _this.seconds) || other.seconds == _this.seconds)&&(identical(other.endSeconds, _this.endSeconds) || other.endSeconds == _this.endSeconds)&&(identical(other.streamUrl, _this.streamUrl) || other.streamUrl == _this.streamUrl)&&(identical(other.previewUrl, _this.previewUrl) || other.previewUrl == _this.previewUrl)&&(identical(other.screenshotUrl, _this.screenshotUrl) || other.screenshotUrl == _this.screenshotUrl)&&(identical(other.primaryTag, _this.primaryTag) || other.primaryTag == _this.primaryTag)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.sceneId, _this.sceneId) || other.sceneId == _this.sceneId)&&(identical(other.sceneTitle, _this.sceneTitle) || other.sceneTitle == _this.sceneTitle)&&(identical(other.sceneScreenshotUrl, _this.sceneScreenshotUrl) || other.sceneScreenshotUrl == _this.sceneScreenshotUrl)&&(identical(other.sceneDurationSeconds, _this.sceneDurationSeconds) || other.sceneDurationSeconds == _this.sceneDurationSeconds));
}


@override
int get hashCode {
  final _this = this as SceneMarkerCard;
  return Object.hash(runtimeType,_this.id,_this.title,_this.seconds,_this.endSeconds,_this.streamUrl,_this.previewUrl,_this.screenshotUrl,_this.primaryTag,const DeepCollectionEquality().hash(_this.tags),_this.createdAt,_this.updatedAt,_this.sceneId,_this.sceneTitle,_this.sceneScreenshotUrl,_this.sceneDurationSeconds);
}

@override
String toString() {
  final _this = this as SceneMarkerCard;
  return 'SceneMarkerCard(id: ${_this.id}, title: ${_this.title}, seconds: ${_this.seconds}, endSeconds: ${_this.endSeconds}, streamUrl: ${_this.streamUrl}, previewUrl: ${_this.previewUrl}, screenshotUrl: ${_this.screenshotUrl}, primaryTag: ${_this.primaryTag}, tags: ${_this.tags}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, sceneId: ${_this.sceneId}, sceneTitle: ${_this.sceneTitle}, sceneScreenshotUrl: ${_this.sceneScreenshotUrl}, sceneDurationSeconds: ${_this.sceneDurationSeconds})';
}


}

/// @nodoc
abstract mixin class $SceneMarkerCardCopyWith<$Res>  {
  factory $SceneMarkerCardCopyWith(SceneMarkerCard value, $Res Function(SceneMarkerCard) _then) = _$SceneMarkerCardCopyWithImpl;
@useResult
$Res call({
 String id, String title, double seconds, double? endSeconds, String? streamUrl, String? previewUrl, String? screenshotUrl, EntityRef primaryTag, List<EntityRef> tags, DateTime? createdAt, DateTime? updatedAt, String sceneId, String sceneTitle, String? sceneScreenshotUrl, double? sceneDurationSeconds
});


$EntityRefCopyWith<$Res> get primaryTag;

}
/// @nodoc
class _$SceneMarkerCardCopyWithImpl<$Res>
    implements $SceneMarkerCardCopyWith<$Res> {
  _$SceneMarkerCardCopyWithImpl(this._self, this._then);

  final SceneMarkerCard _self;
  final $Res Function(SceneMarkerCard) _then;

/// Create a copy of SceneMarkerCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? seconds = null,Object? endSeconds = freezed,Object? streamUrl = freezed,Object? previewUrl = freezed,Object? screenshotUrl = freezed,Object? primaryTag = null,Object? tags = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? sceneId = null,Object? sceneTitle = null,Object? sceneScreenshotUrl = freezed,Object? sceneDurationSeconds = freezed,}) {
  return _then(SceneMarkerCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,seconds: null == seconds ? _self.seconds : seconds // ignore: cast_nullable_to_non_nullable
as double,endSeconds: freezed == endSeconds ? _self.endSeconds : endSeconds // ignore: cast_nullable_to_non_nullable
as double?,streamUrl: freezed == streamUrl ? _self.streamUrl : streamUrl // ignore: cast_nullable_to_non_nullable
as String?,previewUrl: freezed == previewUrl ? _self.previewUrl : previewUrl // ignore: cast_nullable_to_non_nullable
as String?,screenshotUrl: freezed == screenshotUrl ? _self.screenshotUrl : screenshotUrl // ignore: cast_nullable_to_non_nullable
as String?,primaryTag: null == primaryTag ? _self.primaryTag : primaryTag // ignore: cast_nullable_to_non_nullable
as EntityRef,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,sceneId: null == sceneId ? _self.sceneId : sceneId // ignore: cast_nullable_to_non_nullable
as String,sceneTitle: null == sceneTitle ? _self.sceneTitle : sceneTitle // ignore: cast_nullable_to_non_nullable
as String,sceneScreenshotUrl: freezed == sceneScreenshotUrl ? _self.sceneScreenshotUrl : sceneScreenshotUrl // ignore: cast_nullable_to_non_nullable
as String?,sceneDurationSeconds: freezed == sceneDurationSeconds ? _self.sceneDurationSeconds : sceneDurationSeconds // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}
/// Create a copy of SceneMarkerCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntityRefCopyWith<$Res> get primaryTag {
  
  return $EntityRefCopyWith<$Res>(_self.primaryTag, (value) {
    return _then(_self.copyWith(primaryTag: value));
  });
}
}


/// Adds pattern-matching-related methods to [SceneMarkerCard].
extension SceneMarkerCardPatterns on SceneMarkerCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SceneMarkerCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SceneMarkerCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SceneMarkerCard value)  $default,){
final _that = this;
switch (_that) {
case _SceneMarkerCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SceneMarkerCard value)?  $default,){
final _that = this;
switch (_that) {
case _SceneMarkerCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  double seconds,  double? endSeconds,  String? streamUrl,  String? previewUrl,  String? screenshotUrl,  EntityRef primaryTag,  List<EntityRef> tags,  DateTime? createdAt,  DateTime? updatedAt,  String sceneId,  String sceneTitle,  String? sceneScreenshotUrl,  double? sceneDurationSeconds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SceneMarkerCard() when $default != null:
return $default(_that.id,_that.title,_that.seconds,_that.endSeconds,_that.streamUrl,_that.previewUrl,_that.screenshotUrl,_that.primaryTag,_that.tags,_that.createdAt,_that.updatedAt,_that.sceneId,_that.sceneTitle,_that.sceneScreenshotUrl,_that.sceneDurationSeconds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  double seconds,  double? endSeconds,  String? streamUrl,  String? previewUrl,  String? screenshotUrl,  EntityRef primaryTag,  List<EntityRef> tags,  DateTime? createdAt,  DateTime? updatedAt,  String sceneId,  String sceneTitle,  String? sceneScreenshotUrl,  double? sceneDurationSeconds)  $default,) {final _that = this;
switch (_that) {
case _SceneMarkerCard():
return $default(_that.id,_that.title,_that.seconds,_that.endSeconds,_that.streamUrl,_that.previewUrl,_that.screenshotUrl,_that.primaryTag,_that.tags,_that.createdAt,_that.updatedAt,_that.sceneId,_that.sceneTitle,_that.sceneScreenshotUrl,_that.sceneDurationSeconds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  double seconds,  double? endSeconds,  String? streamUrl,  String? previewUrl,  String? screenshotUrl,  EntityRef primaryTag,  List<EntityRef> tags,  DateTime? createdAt,  DateTime? updatedAt,  String sceneId,  String sceneTitle,  String? sceneScreenshotUrl,  double? sceneDurationSeconds)?  $default,) {final _that = this;
switch (_that) {
case _SceneMarkerCard() when $default != null:
return $default(_that.id,_that.title,_that.seconds,_that.endSeconds,_that.streamUrl,_that.previewUrl,_that.screenshotUrl,_that.primaryTag,_that.tags,_that.createdAt,_that.updatedAt,_that.sceneId,_that.sceneTitle,_that.sceneScreenshotUrl,_that.sceneDurationSeconds);case _:
  return null;

}
}

}

/// @nodoc


class _SceneMarkerCard extends SceneMarkerCard {
  const _SceneMarkerCard({required this.id, required this.title, required this.seconds, this.endSeconds, this.streamUrl, this.previewUrl, this.screenshotUrl, required this.primaryTag,  List<EntityRef> tags = const <EntityRef>[], this.createdAt, this.updatedAt, required this.sceneId, this.sceneTitle = '', this.sceneScreenshotUrl, this.sceneDurationSeconds}): _tags = tags,super._();
  

@override final  String id;
@override final  String title;
@override final  double seconds;
@override final  double? endSeconds;
@override final  String? streamUrl;
@override final  String? previewUrl;
@override final  String? screenshotUrl;
@override final  EntityRef primaryTag;
 final  List<EntityRef> _tags;
@override@JsonKey() List<EntityRef> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;
@override final  String sceneId;
/// Scene title, else its first file name.
@override@JsonKey() final  String sceneTitle;
@override final  String? sceneScreenshotUrl;
@override final  double? sceneDurationSeconds;

/// Create a copy of SceneMarkerCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SceneMarkerCardCopyWith<_SceneMarkerCard> get copyWith => __$SceneMarkerCardCopyWithImpl<_SceneMarkerCard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SceneMarkerCard&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.seconds, seconds) || other.seconds == seconds)&&(identical(other.endSeconds, endSeconds) || other.endSeconds == endSeconds)&&(identical(other.streamUrl, streamUrl) || other.streamUrl == streamUrl)&&(identical(other.previewUrl, previewUrl) || other.previewUrl == previewUrl)&&(identical(other.screenshotUrl, screenshotUrl) || other.screenshotUrl == screenshotUrl)&&(identical(other.primaryTag, primaryTag) || other.primaryTag == primaryTag)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.sceneId, sceneId) || other.sceneId == sceneId)&&(identical(other.sceneTitle, sceneTitle) || other.sceneTitle == sceneTitle)&&(identical(other.sceneScreenshotUrl, sceneScreenshotUrl) || other.sceneScreenshotUrl == sceneScreenshotUrl)&&(identical(other.sceneDurationSeconds, sceneDurationSeconds) || other.sceneDurationSeconds == sceneDurationSeconds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,seconds,endSeconds,streamUrl,previewUrl,screenshotUrl,primaryTag,const DeepCollectionEquality().hash(_tags),createdAt,updatedAt,sceneId,sceneTitle,sceneScreenshotUrl,sceneDurationSeconds);
}

@override
String toString() {
    return 'SceneMarkerCard(id: $id, title: $title, seconds: $seconds, endSeconds: $endSeconds, streamUrl: $streamUrl, previewUrl: $previewUrl, screenshotUrl: $screenshotUrl, primaryTag: $primaryTag, tags: $tags, createdAt: $createdAt, updatedAt: $updatedAt, sceneId: $sceneId, sceneTitle: $sceneTitle, sceneScreenshotUrl: $sceneScreenshotUrl, sceneDurationSeconds: $sceneDurationSeconds)';
}


}

/// @nodoc
abstract mixin class _$SceneMarkerCardCopyWith<$Res> implements $SceneMarkerCardCopyWith<$Res> {
  factory _$SceneMarkerCardCopyWith(_SceneMarkerCard value, $Res Function(_SceneMarkerCard) _then) = __$SceneMarkerCardCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, double seconds, double? endSeconds, String? streamUrl, String? previewUrl, String? screenshotUrl, EntityRef primaryTag, List<EntityRef> tags, DateTime? createdAt, DateTime? updatedAt, String sceneId, String sceneTitle, String? sceneScreenshotUrl, double? sceneDurationSeconds
});


@override $EntityRefCopyWith<$Res> get primaryTag;

}
/// @nodoc
class __$SceneMarkerCardCopyWithImpl<$Res>
    implements _$SceneMarkerCardCopyWith<$Res> {
  __$SceneMarkerCardCopyWithImpl(this._self, this._then);

  final _SceneMarkerCard _self;
  final $Res Function(_SceneMarkerCard) _then;

/// Create a copy of SceneMarkerCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? seconds = null,Object? endSeconds = freezed,Object? streamUrl = freezed,Object? previewUrl = freezed,Object? screenshotUrl = freezed,Object? primaryTag = null,Object? tags = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? sceneId = null,Object? sceneTitle = null,Object? sceneScreenshotUrl = freezed,Object? sceneDurationSeconds = freezed,}) {
  return _then(_SceneMarkerCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,seconds: null == seconds ? _self.seconds : seconds // ignore: cast_nullable_to_non_nullable
as double,endSeconds: freezed == endSeconds ? _self.endSeconds : endSeconds // ignore: cast_nullable_to_non_nullable
as double?,streamUrl: freezed == streamUrl ? _self.streamUrl : streamUrl // ignore: cast_nullable_to_non_nullable
as String?,previewUrl: freezed == previewUrl ? _self.previewUrl : previewUrl // ignore: cast_nullable_to_non_nullable
as String?,screenshotUrl: freezed == screenshotUrl ? _self.screenshotUrl : screenshotUrl // ignore: cast_nullable_to_non_nullable
as String?,primaryTag: null == primaryTag ? _self.primaryTag : primaryTag // ignore: cast_nullable_to_non_nullable
as EntityRef,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,sceneId: null == sceneId ? _self.sceneId : sceneId // ignore: cast_nullable_to_non_nullable
as String,sceneTitle: null == sceneTitle ? _self.sceneTitle : sceneTitle // ignore: cast_nullable_to_non_nullable
as String,sceneScreenshotUrl: freezed == sceneScreenshotUrl ? _self.sceneScreenshotUrl : sceneScreenshotUrl // ignore: cast_nullable_to_non_nullable
as String?,sceneDurationSeconds: freezed == sceneDurationSeconds ? _self.sceneDurationSeconds : sceneDurationSeconds // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

/// Create a copy of SceneMarkerCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntityRefCopyWith<$Res> get primaryTag {
  
  return $EntityRefCopyWith<$Res>(_self.primaryTag, (value) {
    return _then(_self.copyWith(primaryTag: value));
  });
}
}

/// @nodoc
mixin _$SceneMarkerDetail {

 SceneMarkerCard get card; SceneCard get scene;
/// Create a copy of SceneMarkerDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SceneMarkerDetailCopyWith<SceneMarkerDetail> get copyWith => _$SceneMarkerDetailCopyWithImpl<SceneMarkerDetail>(this as SceneMarkerDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SceneMarkerDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SceneMarkerDetail&&(identical(other.card, _this.card) || other.card == _this.card)&&(identical(other.scene, _this.scene) || other.scene == _this.scene));
}


@override
int get hashCode {
  final _this = this as SceneMarkerDetail;
  return Object.hash(runtimeType,_this.card,_this.scene);
}

@override
String toString() {
  final _this = this as SceneMarkerDetail;
  return 'SceneMarkerDetail(card: ${_this.card}, scene: ${_this.scene})';
}


}

/// @nodoc
abstract mixin class $SceneMarkerDetailCopyWith<$Res>  {
  factory $SceneMarkerDetailCopyWith(SceneMarkerDetail value, $Res Function(SceneMarkerDetail) _then) = _$SceneMarkerDetailCopyWithImpl;
@useResult
$Res call({
 SceneMarkerCard card, SceneCard scene
});


$SceneMarkerCardCopyWith<$Res> get card;$SceneCardCopyWith<$Res> get scene;

}
/// @nodoc
class _$SceneMarkerDetailCopyWithImpl<$Res>
    implements $SceneMarkerDetailCopyWith<$Res> {
  _$SceneMarkerDetailCopyWithImpl(this._self, this._then);

  final SceneMarkerDetail _self;
  final $Res Function(SceneMarkerDetail) _then;

/// Create a copy of SceneMarkerDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? card = null,Object? scene = null,}) {
  return _then(SceneMarkerDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as SceneMarkerCard,scene: null == scene ? _self.scene : scene // ignore: cast_nullable_to_non_nullable
as SceneCard,
  ));
}
/// Create a copy of SceneMarkerDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SceneMarkerCardCopyWith<$Res> get card {
  
  return $SceneMarkerCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}/// Create a copy of SceneMarkerDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SceneCardCopyWith<$Res> get scene {
  
  return $SceneCardCopyWith<$Res>(_self.scene, (value) {
    return _then(_self.copyWith(scene: value));
  });
}
}


/// Adds pattern-matching-related methods to [SceneMarkerDetail].
extension SceneMarkerDetailPatterns on SceneMarkerDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SceneMarkerDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SceneMarkerDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SceneMarkerDetail value)  $default,){
final _that = this;
switch (_that) {
case _SceneMarkerDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SceneMarkerDetail value)?  $default,){
final _that = this;
switch (_that) {
case _SceneMarkerDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SceneMarkerCard card,  SceneCard scene)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SceneMarkerDetail() when $default != null:
return $default(_that.card,_that.scene);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SceneMarkerCard card,  SceneCard scene)  $default,) {final _that = this;
switch (_that) {
case _SceneMarkerDetail():
return $default(_that.card,_that.scene);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SceneMarkerCard card,  SceneCard scene)?  $default,) {final _that = this;
switch (_that) {
case _SceneMarkerDetail() when $default != null:
return $default(_that.card,_that.scene);case _:
  return null;

}
}

}

/// @nodoc


class _SceneMarkerDetail implements SceneMarkerDetail {
  const _SceneMarkerDetail({required this.card, required this.scene});
  

@override final  SceneMarkerCard card;
@override final  SceneCard scene;

/// Create a copy of SceneMarkerDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SceneMarkerDetailCopyWith<_SceneMarkerDetail> get copyWith => __$SceneMarkerDetailCopyWithImpl<_SceneMarkerDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SceneMarkerDetail&&(identical(other.card, card) || other.card == card)&&(identical(other.scene, scene) || other.scene == scene));
}


@override
int get hashCode {
    return Object.hash(runtimeType,card,scene);
}

@override
String toString() {
    return 'SceneMarkerDetail(card: $card, scene: $scene)';
}


}

/// @nodoc
abstract mixin class _$SceneMarkerDetailCopyWith<$Res> implements $SceneMarkerDetailCopyWith<$Res> {
  factory _$SceneMarkerDetailCopyWith(_SceneMarkerDetail value, $Res Function(_SceneMarkerDetail) _then) = __$SceneMarkerDetailCopyWithImpl;
@override @useResult
$Res call({
 SceneMarkerCard card, SceneCard scene
});


@override $SceneMarkerCardCopyWith<$Res> get card;@override $SceneCardCopyWith<$Res> get scene;

}
/// @nodoc
class __$SceneMarkerDetailCopyWithImpl<$Res>
    implements _$SceneMarkerDetailCopyWith<$Res> {
  __$SceneMarkerDetailCopyWithImpl(this._self, this._then);

  final _SceneMarkerDetail _self;
  final $Res Function(_SceneMarkerDetail) _then;

/// Create a copy of SceneMarkerDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? card = null,Object? scene = null,}) {
  return _then(_SceneMarkerDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as SceneMarkerCard,scene: null == scene ? _self.scene : scene // ignore: cast_nullable_to_non_nullable
as SceneCard,
  ));
}

/// Create a copy of SceneMarkerDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SceneMarkerCardCopyWith<$Res> get card {
  
  return $SceneMarkerCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}/// Create a copy of SceneMarkerDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SceneCardCopyWith<$Res> get scene {
  
  return $SceneCardCopyWith<$Res>(_self.scene, (value) {
    return _then(_self.copyWith(scene: value));
  });
}
}

// dart format on
